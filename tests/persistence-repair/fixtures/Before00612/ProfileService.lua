--!strict
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").NightmareShared.GameConfig)
local StorageConfig = require(script.Parent.StorageConfig)
local MockPersistence = require(script.Parent.MockPersistence)
local DataStoreAdapter = require(script.Parent.DataStoreAdapter)

local ProfileService = {}
local profiles: {[Player]: any} = {}
local queues: {[Player]: boolean} = {}
local generations: {[number]: number} = {}
local adapter: any = if StorageConfig.Adapter == "Mock" then MockPersistence else DataStoreAdapter.new(StorageConfig.DataStoreName, StorageConfig.KeyPrefix, StorageConfig.LeaseSeconds)
local closing = false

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
	if type(data) ~= "table" or data.SchemaVersion ~= 1 or type(data.Revision) ~= "number" then return false end
	if type(data.Coins) ~= "number" or data.Coins < 0 or data.Coins % 1 ~= 0 then return false end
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

local function acquire(player: Player, forceNewGeneration: boolean?): (boolean, string?)
	local existing = profiles[player]
	if existing then return true, nil end
	local generation = (generations[player.UserId] or 0) + 1
	generations[player.UserId] = generation
	local token = HttpService:GenerateGUID(false)
	local status, data
	for attempt = 1, StorageConfig.RetryLimit do
		status, data = adapter:Acquire(player.UserId, token, generation, StorageConfig.LeaseSeconds)
		if status == "Committed" or status == "Conflict" then break end
		task.wait(StorageConfig.RetryBaseSeconds * (2 ^ (attempt - 1)) + math.random() * 0.1)
	end
	if status ~= "Committed" then return false, status end
	if data.Receipts == nil then data.Receipts = {} end
	if data.Writer then data.Writer = nil end
	if not valid(data) then return false, "InvalidRecord" end
	profiles[player] = {Data = clone(data), Token = token, Generation = generation, Dirty = false, Closing = false, LastCheckpoint = os.clock(), LastPersistedCoins = data.Coins}
	return true, nil
end

local function enterQueue(player: Player): boolean
	while queues[player] do task.wait() end
	if not profiles[player] or profiles[player].Closing then return false end
	queues[player] = true
	return true
end

local function leaveQueue(player: Player) queues[player] = nil end

local function commit(player: Player, proposed: any, incomeAtSnapshot: number): (boolean, string?)
	local state = profiles[player]
	if not state then return false, "NotLoaded" end
	local expected = state.Data.Revision
	local function applyCommitted(current: any)
		-- Debit deltas are not income. Consume only earnings already represented
		-- by the staged snapshot and retain newer earnings for the next save.
		local accrued = (state.IncomeSinceCheckpoint or 0) - incomeAtSnapshot
		assert(accrued >= 0, "income watermark moved backwards")
		state.Data = clone(current)
		state.Data.Writer = nil
		state.Data.Coins += accrued
		state.IncomeSinceCheckpoint = accrued
		state.Dirty = accrued > 0
		state.LastPersistedCoins = current.Coins
		state.LastCheckpoint = os.clock()
	end
	local status, result
	local attempts = 0
	for attempt = 1, StorageConfig.RetryLimit do
		attempts = attempt
		status, result = adapter:Update(player.UserId, state.Token, state.Generation, expected, proposed)
		if status == "Committed" then
			applyCommitted(result)
			return true, nil
		end
		if status == "Unknown" then
			local checkStatus, current = adapter:Acquire(player.UserId, state.Token, state.Generation, StorageConfig.LeaseSeconds)
			local wanted = clone(proposed); wanted.Writer = nil; wanted.Revision = expected + 1
			if checkStatus == "Committed" and current.Revision == expected + 1 then
				local actual = clone(current); actual.Writer = nil
				if sameValue(actual, wanted) then
					applyCommitted(current)
					return true, nil
				end
			end
			if checkStatus == "Committed" and current.Revision == expected then status = "Unavailable" else return false, "Unknown" end
		end
		if status == "Conflict" then return false, "Conflict" end
		task.wait(StorageConfig.RetryBaseSeconds * (2 ^ (attempt - 1)) + math.random() * 0.1)
	end
	if attempts > 0 then
		local checkStatus, current = adapter:Acquire(player.UserId, state.Token, state.Generation, StorageConfig.LeaseSeconds)
		if checkStatus == "Committed" and current.Revision == expected then return false, "Unavailable" end
	end
	return false, status
end

function ProfileService.Load(player: Player): (boolean, string?)
	return acquire(player)
end

function ProfileService.Get(player: Player): any? local state = profiles[player]; return state and state.Data end

function ProfileService.PrepareMockProfile(_player: Player): boolean
	return StorageConfig.Adapter == "Mock"
end

function ProfileService.Mutate(player: Player, transform: (any) -> (boolean, string?, any?)): (boolean, string?, any?)
	if not enterQueue(player) then return false, "NotReady", nil end
	local current = profiles[player].Data
	local incomeAtSnapshot = profiles[player].IncomeSinceCheckpoint or 0
	local nextData = clone(current)
	-- A transform has not submitted storage work. Its exception can discard the
	-- staged clone and release ownership without guessing an adapter outcome.
	local transformed, allowed, reason, result = pcall(transform, nextData)
	if not transformed then
		leaveQueue(player)
		warn("[ProfileService] transform exception " .. tostring(allowed))
		return false, "InternalError", nil
	end
	if not allowed then leaveQueue(player); return false, reason, nil end
	nextData.Revision = current.Revision
	if not valid(nextData) then leaveQueue(player); return false, "InvalidMutation", nil end
	local ok, err = commit(player, nextData, incomeAtSnapshot)
	leaveQueue(player)
	return ok, err, if ok then result else nil
end

function ProfileService.AddIncome(player: Player, amount: number): boolean
	if type(amount) ~= "number" or amount <= 0 or amount % 1 ~= 0 then return false end
	local state = profiles[player]
	if not state or state.Closing then return false end
	-- Luau numbers must remain in the exact integer range for coin arithmetic.
	if amount > 9007199254740991 - state.Data.Coins then return false end
	state.Data.Coins += amount
	state.Dirty = true
	state.IncomeSinceCheckpoint = (state.IncomeSinceCheckpoint or 0) + amount
	return true
end

function ProfileService.Flush(player: Player): (boolean, string?)
	local state = profiles[player]
	if not state then return true, nil end
	if not state.Dirty then return true, nil end
	if not enterQueue(player) then return false, "NotReady" end
	-- A preceding queued write may already have checkpointed this profile.
	if not state.Dirty then leaveQueue(player); return true, nil end
	local incomeAtSnapshot = state.IncomeSinceCheckpoint or 0
	local proposed = clone(state.Data)
	-- Failure leaves the live balance, dirty flag and income watermark intact.
	local ok, err = commit(player, proposed, incomeAtSnapshot)
	leaveQueue(player)
	return ok, err
end

function ProfileService.Close(player: Player): (boolean, string?)
	local state = profiles[player]
	if not state then return true, nil end
	state.Closing = true
	while queues[player] do task.wait() end
	local ok, err = true, nil
	if state.Dirty then
		queues[player] = true
		ok, err = commit(player, clone(state.Data), state.IncomeSinceCheckpoint or 0)
		queues[player] = nil
	end
	if ok then
		local status = adapter:Release(player.UserId, state.Token, state.Generation)
		if status ~= "Committed" then return false, status end
		profiles[player] = nil
	end
	return ok, err
end

function ProfileService.Shutdown(): boolean
	closing = true
	local allOk = true
	local closingPlayers = {}
	for player in pairs(profiles) do table.insert(closingPlayers, player) end
	for _, player in ipairs(closingPlayers) do local ok = ProfileService.Close(player); if not ok then allOk = false end end
	return allOk
end

function ProfileService.MarkDirty(player: Player): boolean
	local state = profiles[player]
	if not state then return false end
	state.Dirty = true
	return true
end

task.spawn(function()
	while not closing do
		task.wait(StorageConfig.SaveDebounceSeconds)
		for player, state in pairs(profiles) do
			if state.Dirty and not state.Closing and os.clock() - state.LastCheckpoint >= StorageConfig.CheckpointSeconds then task.spawn(ProfileService.Flush, player) end
		end
	end
end)

return ProfileService
