--!strict
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").NightmareShared.GameConfig)
local StorageConfig = require(script.Parent.StorageConfig)
local MockPersistence = require(script.Parent.MockPersistence)
local DataStoreAdapter = require(script.Parent.DataStoreAdapter)

local Journal = require(script.Parent.IncomeJournal)
local ReceiptMigration = require(script.Parent.ReceiptMigration)
local ProfileService = {}
local shutdownRunning = false
local shutdownStatus: any = {Accepted = false, State = "Open", Completed = false}
local profiles: {[Player]: any} = {}
local queues: {[Player]: thread} = {}
local loading: {[Player]: boolean} = {}
local acquisitions: {[Player]: any} = {}
local generations: {[number]: number} = {}
local adapter: any = if StorageConfig.Adapter == "Mock" then MockPersistence else DataStoreAdapter.new(StorageConfig.DataStoreName, StorageConfig.KeyPrefix, StorageConfig.LeaseSeconds)
local closing = false
local admissionClosed = false

local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[clone(key)] = clone(item) end
	return result
end

local function sameValue(a: any, b: any): boolean
	if type(a) ~= type(b) then return false end
	if type(a) ~= "table" then return a == b end
	for key, value in pairs(a) do if not sameValue(value, b[key]) then return false end end
	for key in pairs(b) do if a[key] == nil then return false end end
	return true
end

local function defaultProfile(): any
	return {SchemaVersion = 1, Revision = 0, Coins = Config.StartingCoins, StarterEggAvailable = true, StarterHatched = false, Creatures = {}, Placements = {}, Receipts = {}, Dirty = false, LastCheckpoint = os.clock()}
end

local function valid(data: any): boolean
	if type(data) ~= "table" or data.SchemaVersion ~= 1 or not Journal.integer(data.Revision) then return false end
	if not Journal.integer(data.Coins) then return false end
	if type(data.Receipts) ~= "table" then return false end
	if type(data.StarterEggAvailable) ~= "boolean" or type(data.StarterHatched) ~= "boolean" or data.StarterEggAvailable and data.StarterHatched then return false end
	if type(data.Creatures) ~= "table" or type(data.Placements) ~= "table" then return false end
	local ids, count, bound = {}, 0, 0
	for id, creature in pairs(data.Creatures) do
		if type(id) ~= "string" or type(creature) ~= "table" or creature.SpeciesId ~= "NM001" then return false end
		count += 1
		if creature.Bound then bound += 1; if not data.StarterHatched then return false end end
	end
	if count > Config.MaxOwnedCreatures or bound > 1 then return false end
	for slot, id in pairs(data.Placements) do
		if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > 3 or type(id) ~= "string" or not data.Creatures[id] or ids[id] then return false end
		ids[id] = true
	end
	for id, creature in pairs(data.Creatures) do if creature.Bound and data.Placements[1] ~= nil and data.Placements[1] ~= id then return false end end
	return true
end

-- Storage ownership stays outside gameplay data on every load and commit.
local function canonical(data: any): any
	local result = clone(data)
	result.Writer = nil
	result.IncomeLedger = nil
	return result
end

-- Update and Release exceptions may occur after the storage side effect.
-- Classify them as Unknown and reconcile before another independent write.
local function callAdapter(method: string, ...: any): (string, any?)
	local args = table.pack(...)
	local ok, status, result = pcall(function()
		return adapter[method](adapter, table.unpack(args, 1, args.n))
	end)
	if not ok then
		warn("[ProfileService] " .. method .. " exception " .. tostring(status))
		return if method == "Acquire" then "Unavailable" else "Unknown", nil
	end
	return status, result
end

local function pause(attempt: number)
	if attempt < StorageConfig.RetryLimit then
		task.wait(StorageConfig.RetryBaseSeconds * (2 ^ (attempt - 1)) + math.random() * 0.1)
	end
end

local function owns(state: any, data: any): boolean
	return type(data) == "table" and type(data.Writer) == "table"
		and data.Writer.Token == state.Token and data.Writer.Generation == state.Generation
end

local function withQueue(player: Player, allowClosing: boolean, callback: () -> ...any): ...any
	local owner = coroutine.running()
	local deadline = os.clock() + (StorageConfig.QueueTimeoutSeconds or 5)
	while queues[player] do
		if queues[player] == owner then return false, "ReentrantMutation", nil end
		if os.clock() >= deadline then return false, "Busy", nil end
		task.wait()
	end
	if not profiles[player] or (profiles[player].Closing and not allowClosing) then
		return false, "NotReady", nil
	end
	queues[player] = owner
	local outcome = table.pack(xpcall(callback, debug.traceback))
	-- This is the sole queue cleanup path for normal returns and exceptions.
	queues[player] = nil
	if not outcome[1] then
		warn("[ProfileService] queued operation exception " .. tostring(outcome[2]))
		return false, "InternalError", nil
	end
	return table.unpack(outcome, 2, outcome.n)
end

local function applyCommitted(state: any, pending: any, current: any)
	assert(state.Pending == pending and state.Data.Revision == pending.Expected, "revision application fence")
	local remainingIncome = (state.IncomeSinceCheckpoint or 0) - pending.IncomeAtSnapshot
	assert(remainingIncome >= 0, "income counter moved backwards")
	state.Data = canonical(current)
	state.Data.Coins += remainingIncome
	state.IncomeSinceCheckpoint = remainingIncome
	state.Dirty = remainingIncome > 0
	state.LastPersistedCoins = current.Coins
	state.LastCheckpoint = os.clock()
	state.Pending = nil
end

local function matchesPending(state: any, pending: any, current: any): boolean
	if not owns(state, current) or not valid(current) then return false end
	local wanted = canonical(pending.Proposed)
	wanted.Revision = pending.Expected + 1
	return sameValue(canonical(current), wanted)
end

local function resolvePending(player: Player): (boolean, string?, string?)
	local state = profiles[player]
	local pending = state.Pending
	if not pending then return true, nil, "Idle" end
	local status, current = callAdapter("Acquire", player.UserId, state.Token, state.Generation, StorageConfig.LeaseSeconds)
	if status ~= "Committed" then return false, if status == "Conflict" then "Conflict" else "Unknown", nil end
	if not owns(state, current) then return false, "Conflict", nil end
	if matchesPending(state, pending, current) then
		applyCommitted(state, pending, current)
		return true, nil, "Committed"
	end
	if current.Revision == pending.Expected and sameValue(canonical(current), pending.Before) then
		-- The adapter contract guarantees a returned Update has finished. A fresh
		-- guarded read of its old revision therefore confirms no commit occurred.
		state.Pending = nil
		return true, nil, "NotCommitted"
	end
	-- Keep the descriptor. A mismatched revision must never authorize a blind
	-- retry or a partial application of the staged gameplay fields.
	return false, "Conflict", nil
end

local function commit(player: Player, proposed: any, incomeAtSnapshot: number?): (boolean, string?)
	local state = profiles[player]
	assert(not state.Pending, "pending write must be resolved first")
	-- The stored gameplay balance excludes income still held in the journal.
	local before = canonical(state.Data)
	before.Coins -= state.IncomeSinceCheckpoint or 0
	local pending = {Expected = state.Data.Revision, Before = before, Proposed = canonical(proposed),
		IncomeAtSnapshot = incomeAtSnapshot or state.IncomeSinceCheckpoint or 0, IncomeCursor = state.IncomeCursor}
	for attempt = 1, StorageConfig.RetryLimit do
		state.Pending = pending
		local status, result = callAdapter("Update", player.UserId, state.Token, state.Generation, pending.Expected, pending.Proposed, pending.IncomeCursor)
		if status == "Committed" and matchesPending(state, pending, result) then
			applyCommitted(state, pending, result)
			return true, nil
		end
		local resolved, err, outcome = resolvePending(player)
		if not resolved then return false, err end
		if outcome == "Committed" then return true, nil end
		if status == "Conflict" then return false, "Conflict" end
		pause(attempt)
	end
	-- All returned calls were followed by a confirmed unchanged revision.
	-- Retain live earnings and leave the staged gameplay change unapplied.
	return false, "Unavailable"
end

-- Only retire an identity after its last Acquire has returned. Releasing while
-- Acquire is still yielding would let that call acquire a lease after cleanup.
local function retireAcquisition(player: Player, state: any): boolean
	local status = callAdapter("Release", player.UserId, state.Token, state.Generation)
	if status == "Committed" or status == "Conflict" then
		if acquisitions[player] == state then acquisitions[player] = nil end
		return true
	end
	state.CleanupError = status
	return false
end

local function acquire(player: Player): (boolean, string?)
	if profiles[player] then return true, nil end
	local state = acquisitions[player]
	if not state then
		local generation = (generations[player.UserId] or 0) + 1
		generations[player.UserId] = generation
		state = {Token = HttpService:GenerateGUID(false), Generation = generation}
		acquisitions[player] = state
	end
	if state.Cancelled then
		retireAcquisition(player, state)
		return false, "Closing"
	end
	-- A failed response may have acquired this very lease. Keep its identity
	-- across Load retries instead of conflicting with our own abandoned token.
	local generation = state.Generation
	local status, data
	for attempt = 1, StorageConfig.RetryLimit do
		status, data = callAdapter("Acquire", player.UserId, state.Token, generation, StorageConfig.LeaseSeconds)
		-- Both global shutdown and per-player departure fence publication after
		-- the adapter yields, including failures with an acquired lease.
		if closing or admissionClosed or state.Cancelled then
			state.Cancelled = true
			retireAcquisition(player, state)
			return false, "Closing"
		end
		if status == "Committed" or status == "Conflict" then break end
		pause(attempt)
		if closing or admissionClosed or state.Cancelled then
			state.Cancelled = true
			retireAcquisition(player, state)
			return false, "Closing"
		end
	end
	if status ~= "Committed" then return false, status end
	if not owns(state, data) then return false, "Conflict" end
	if data.Receipts == nil then data.Receipts = {} end
	if not valid(data) or ReceiptMigration.plan(data) == nil then
		state.Cancelled = true
		retireAcquisition(player, state)
		return false, "InvalidRecord"
	end
	local ledger = Journal.read(data)
	local gameplay = canonical(data)
	gameplay.Coins += ledger.Total - ledger.Applied
	profiles[player] = {Data = gameplay, IncomeCursor = ledger.Total,
		IncomeSequence = if ledger.Token == state.Token and ledger.Generation == generation then ledger.Sequence else 0, Token = state.Token, Generation = generation,
		Dirty = ledger.Total > ledger.Applied, Closing = false, LastCheckpoint = os.clock(), LastPersistedCoins = data.Coins,
		IncomeSinceCheckpoint = ledger.Total - ledger.Applied}
	acquisitions[player] = nil
	return true, nil
end

-- Fence new and in-flight loads while the income owner drains existing profiles.
function ProfileService.StopLoading()
	admissionClosed = true
	for _, acquisition in pairs(acquisitions) do acquisition.Cancelled = true end
end

function ProfileService.Load(player: Player): (boolean, string?)
	if closing or admissionClosed then return false, "Closing" end
	if loading[player] then return false, "Loading" end
	loading[player] = true
	local result = table.pack(xpcall(function() return acquire(player) end, debug.traceback))
	loading[player] = nil
	if not result[1] then warn(tostring(result[2])) return false, "InternalError" end
	return table.unpack(result, 2, result.n)
end

function ProfileService.Get(player: Player): any?
	local state = profiles[player]
	return state and state.Data
end

function ProfileService.PrepareMockProfile(_player: Player): boolean
	return StorageConfig.Adapter == "Mock"
end

local function migrateReceiptsNow(player: Player): (boolean, string?)
	local state = profiles[player]
	local proposed, count, reason = ReceiptMigration.plan(state.Data)
	if not proposed then return false, reason end
	if count == 0 then return true, nil end
	return commit(player, proposed)
end

function ProfileService.MigrateReceipts(player: Player): (boolean, string?)
	return withQueue(player, false, function()
		local ready, reason = resolvePending(player)
		if not ready then return false, reason end
		return migrateReceiptsNow(player)
	end)
end

function ProfileService.Mutate(player: Player, transform: (any) -> (boolean, string?, any?), operation: any?): (boolean, string?, any?)
	return withQueue(player, false, function()
		local ready, recoveryError = resolvePending(player)
		if not ready then return false, recoveryError, nil end
		local state = profiles[player]
		if operation ~= nil then
			if type(operation) ~= "table" or type(operation.Id) ~= "string" or #operation.Id == 0 or #operation.Id > 80
				or type(operation.Fingerprint) ~= "string" or #operation.Fingerprint == 0 or #operation.Fingerprint > 256 then
				return false, "InvalidOperation", nil
			end
			local receipt = state.Data.Receipts[operation.Id]
			if type(receipt) == "string" then
				if operation.Fingerprint ~= "HatchStarter:v1" then return false, "ReceiptConflict", nil end
				local migrated = migrateReceiptsNow(player)
				if not migrated then return false, "ReceiptConflict", nil end
				receipt = state.Data.Receipts[operation.Id]
			end
			if receipt ~= nil then
				if not ReceiptMigration.replayable(state.Data, receipt, operation.Fingerprint) then
					return false, "ReceiptConflict", nil
				end
				return true, nil, clone(receipt.Result)
			end
		end
		local incomeAtSnapshot = state.IncomeSinceCheckpoint or 0
		local nextData = canonical(state.Data)
		local allowed, reason, result = transform(nextData)
		if not allowed then return false, reason, nil end
		nextData.Revision = state.Data.Revision
		if not valid(nextData) then return false, "InvalidRecord", nil end
		for id, receipt in pairs(state.Data.Receipts) do
			if not sameValue(nextData.Receipts[id], receipt) then return false, "ReceiptConflict", nil end
		end
		if operation ~= nil then
			if nextData.Receipts[operation.Id] ~= nil then return false, "ReceiptConflict", nil end
			local count = 0
			for _ in pairs(nextData.Receipts) do count += 1 end
			if count >= 64 then return false, "ReceiptLimit", nil end
			nextData.Receipts[operation.Id] = {Fingerprint = operation.Fingerprint,
				Revision = state.Data.Revision + 1, Result = clone(result)}
		end
		local ok, err = commit(player, nextData, incomeAtSnapshot)
		return ok, err, if ok then result else nil
	end)
end

-- A true acknowledgement follows durable journal confirmation.
local function settleIncome(player: Player): (boolean, string?)
	local state = profiles[player]
	local pending = state.PendingIncome
	if not pending then return true, nil end
	for attempt = 1, StorageConfig.RetryLimit do
		local status, current = callAdapter("CreditIncome", player.UserId, state.Token, state.Generation, pending.Sequence, pending.Amount)
		if status == "Deferred" then return false, "Deferred" end
		if status ~= "Committed" then status, current = callAdapter("Acquire", player.UserId, state.Token, state.Generation, StorageConfig.LeaseSeconds) end
		if status == "Committed" and owns(state, current) then
			local ledger = Journal.read(current)
			if ledger.Token == state.Token and ledger.Generation == state.Generation and ledger.Sequence == pending.Sequence
				and ledger.Amount == pending.Amount and ledger.Total == state.IncomeCursor + pending.Amount then
				state.Data.Coins += pending.Amount state.IncomeSinceCheckpoint += pending.Amount
				state.IncomeCursor = ledger.Total state.IncomeSequence = pending.Sequence
				state.Dirty = true state.PendingIncome = nil
				return true, nil
			end
		end
		pause(attempt)
	end
	return false, "UnknownIncome"
end

function ProfileService.AddIncome(player: Player, amount: number): (boolean, string?)
	if not Journal.integer(amount) or amount < 1 then return false, "InvalidIncome" end
	local state = profiles[player]
	if closing or not state or state.Closing then return false, "Closing" end
	if state.IncomeBusy then return false, "BusyIncome" end
	state.IncomeBusy = true
	local result = table.pack(xpcall(function()
		local ready, err = settleIncome(player)
		if not ready then return false, err end
		state.PendingIncome = {Sequence = state.IncomeSequence + 1, Amount = amount}
		return settleIncome(player)
	end, debug.traceback))
	state.IncomeBusy = false
	if not result[1] then return false, "InternalError" end
	return table.unpack(result, 2, result.n)
end

-- Scheduler reconciliation must never create a second income grant.
function ProfileService.ReconcileIncome(player: Player): (boolean, string?)
	local state = profiles[player]
	if not state then return false, "NotReady" end
	if state.IncomeBusy then return false, "BusyIncome" end
	state.IncomeBusy = true
	local result = table.pack(xpcall(function() return settleIncome(player) end, debug.traceback))
	state.IncomeBusy = false
	if not result[1] then return false, "InternalError" end
	return table.unpack(result, 2, result.n)
end

function ProfileService.GetIncomeStatus(player: Player): any?
	local state = profiles[player]
	if not state then return nil end
	return {Total = state.IncomeCursor, Sequence = state.IncomeSequence,
		PendingSequence = state.PendingIncome and state.PendingIncome.Sequence,
		PendingAmount = state.PendingIncome and state.PendingIncome.Amount,
		Busy = state.IncomeBusy == true, Closing = state.Closing == true}
end

-- A scheduled checkpoint also renews an idle profile's lease.
function ProfileService.Checkpoint(player: Player): (boolean, string?)
	return withQueue(player, false, function()
		local state = profiles[player]
		if state.IncomeBusy or state.PendingIncome then return false, "PendingIncome" end
		local ready, reason = resolvePending(player)
		if not ready then return false, reason end
		if state.Dirty then return commit(player, canonical(state.Data)) end
		local status, current = callAdapter("Acquire", player.UserId, state.Token, state.Generation, StorageConfig.LeaseSeconds)
		if status ~= "Committed" then return false, status end
		if not owns(state, current) or current.Revision ~= state.Data.Revision then return false, "Conflict" end
		return true, nil
	end)
end

function ProfileService.Reconcile(player: Player): (boolean, string?, string?)
	return withQueue(player, true, function() return resolvePending(player) end)
end

function ProfileService.Flush(player: Player): (boolean, string?)
	if not profiles[player] then return true, nil end
	return withQueue(player, false, function()
		local ready, err = resolvePending(player)
		if not ready then return false, err end
		local state = profiles[player]
		-- Check after queue acquisition. An earlier Flush may have saved it.
		if not state.Dirty then return true, nil end
		return commit(player, canonical(state.Data))
	end)
end

function ProfileService.Close(player: Player): (boolean, string?)
	local acquisition = acquisitions[player]
	if acquisition then
		acquisition.Cancelled = true
		if loading[player] then return false, "PendingLoad" end
		if not retireAcquisition(player, acquisition) then return false, "Unknown" end
	end
	local state = profiles[player]
	if not state then return true, nil end
	state.Closing = true
	if state.IncomeBusy then return false, "PendingIncome" end
	local incomeReady, incomeError = settleIncome(player)
	if not incomeReady then return false, incomeError end
	return withQueue(player, true, function()
		local ready, err = resolvePending(player)
		if not ready then return false, err end
		if state.Dirty then
			local ok, writeError = commit(player, canonical(state.Data))
			if not ok then return false, writeError end
		end
		local status = callAdapter("Release", player.UserId, state.Token, state.Generation)
		if status ~= "Committed" then return false, status end
		profiles[player] = nil
		return true, nil
	end)
end

local function drainShutdown(): (boolean, string?)
	closing = true
	local allOk = true
	local failure: string? = nil
	-- Fence first, then drain. A caller can retry once pending Acquire calls
	-- finish. A true result always means all tracked resources were released.
	for _, acquisition in pairs(acquisitions) do acquisition.Cancelled = true end
	local closingPlayers = {}
	for player, state in pairs(profiles) do
		state.Closing = true
		table.insert(closingPlayers, player)
	end
	for _, player in ipairs(closingPlayers) do
		local completed, reason = ProfileService.Close(player)
		if not completed then allOk = false failure = reason end
	end
	for player, acquisition in pairs(acquisitions) do
		if not loading[player] and not retireAcquisition(player, acquisition) then allOk = false failure = "CleanupFailed" end
	end
	if failure then return false, failure end
	if next(loading) or next(acquisitions) then return false, "PendingLoads" end
	return allOk, if allOk then nil else "PendingProfiles"
end

-- First result means completed. Acceptance and pending cleanup remain explicit.
function ProfileService.GetShutdownStatus(): any return clone(shutdownStatus) end
function ProfileService.Shutdown(): (boolean, string?, any)
	closing = true shutdownStatus.Accepted = true
	if shutdownRunning then return false, "CleanupPending", ProfileService.GetShutdownStatus() end
	shutdownRunning = true shutdownStatus.State = "CleanupPending"
	local result = table.pack(xpcall(drainShutdown, debug.traceback))
	shutdownRunning = false
	local completed = result[1] and result[2] == true
	local reason = if result[1] then result[3] else "CleanupFailed"
	shutdownStatus.Completed = completed shutdownStatus.Reason = reason
	shutdownStatus.State = if completed then "Completed" else if reason == "PendingLoads" or reason == "PendingIncome" then "CleanupPending"
		else if reason == "Busy" then "Incomplete" else "CleanupFailed"
	return completed, reason, ProfileService.GetShutdownStatus()
end

function ProfileService.AwaitShutdown(seconds: number): (boolean, string?, any)
	if type(seconds) ~= "number" or seconds < 0 or seconds >= math.huge or seconds ~= seconds then
		return false, "InvalidTimeout", ProfileService.GetShutdownStatus()
	end
	local deadline = os.clock() + math.max(0, seconds)
	repeat
		-- Keep a yielding adapter outside the waiting caller's deadline. A timeout
		-- reports incomplete cleanup and leaves the original drain running.
		if not shutdownRunning then task.spawn(ProfileService.Shutdown) end
		if shutdownStatus.Completed then return true, nil, ProfileService.GetShutdownStatus() end
		if os.clock() >= deadline then
			shutdownStatus.State = "Incomplete"
			shutdownStatus.Reason = "Timeout"
			return false, "Timeout", ProfileService.GetShutdownStatus()
		end
		task.wait()
	until false
end

function ProfileService.MarkDirty(player: Player): boolean
	local state = profiles[player]
	if not state or state.Closing then return false end
	state.Dirty = true
	return true
end

task.spawn(function()
	while not closing do
		task.wait(StorageConfig.SaveDebounceSeconds)
		for player, state in pairs(profiles) do
			if state.Dirty and not state.Closing and os.clock() - state.LastCheckpoint >= StorageConfig.CheckpointSeconds then
				task.spawn(ProfileService.Flush, player)
			end
		end
	end
end)

return ProfileService
