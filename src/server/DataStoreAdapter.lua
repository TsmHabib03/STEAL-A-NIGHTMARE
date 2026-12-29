--!strict
-- Guarded single-key adapter. Connect stays lazy and StorageConfig selects Mock.
-- Dependencies provide local store and clock implementations for contract tests.
local DataStoreAdapter = {}
local Journal = require(script.Parent.IncomeJournal)
local Budget = require(script.Parent.PersistenceBudget)
local Policy = require(script.Parent.PersistencePolicy)
local sharedBudget: any = nil

local function defaultPermit(): (boolean, string?)
	if not sharedBudget then
		local service = game:GetService("DataStoreService")
		sharedBudget = Budget.new({Now = os.clock,
			ReadBudget = function() return service:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.StandardRead) end,
			WriteBudget = function() return service:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.StandardWrite) end}, Policy)
	end
	return sharedBudget:TryAcquire()
end

local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = clone(item) end
	return result
end

local function writerOf(record: any): any
	if not record then return nil end
	if record.Writer then return record.Writer end
	if record.LeaseToken then
		return {Token = record.LeaseToken, Generation = record.Generation,
			LeaseExpiresAt = record.LeaseExpiresAt or 0}
	end
	return nil
end

local function identity(writer: any, token: string, generation: number): boolean
	return writer ~= nil and writer.Token == token and writer.Generation == generation
end

local function envelope(record: any, writer: any): any
	local result = clone(record)
	result.LeaseToken, result.Generation, result.LeaseExpiresAt = nil, nil, nil
	result.Writer = clone(writer)
	return result
end

local function associations(info: any, userId: number): (any, any)
	-- Existing associations must survive every successful callback, including
	-- no-gameplay lease renewals and repeated Release. Test IDs are negative.
	if info then return info:GetUserIds(), info:GetMetadata() end
	return if userId > 0 then {userId} else {}, {}
end

function DataStoreAdapter.new(storeName: string, keyPrefix: string, leaseSeconds: number, dependencies: any?): any
	local store: any = dependencies and dependencies.Store
	local now = if dependencies and dependencies.Now then dependencies.Now else os.time
	-- Injected stores are local models. Real adapters share one conservative gate.
	local permit = if dependencies and dependencies.Permit then dependencies.Permit else if store then nil else defaultPermit
	local self: any = {}
	function self:Connect()
		if not store then store = game:GetService("DataStoreService"):GetDataStore(storeName) end
	end

	local function update(userId: number, callback: (any, any) -> ...any): (string, any?)
		if permit then
			local ok, admitted = pcall(permit)
			if not ok or not admitted then return "Deferred", nil end
		end
		local ok, result = pcall(function()
			self:Connect()
			return store:UpdateAsync(keyPrefix .. tostring(userId), callback)
		end)
		-- An exception is never proof that storage did not change. ProfileService
		-- reconciles through another guarded UpdateAsync acquisition, not GetAsync.
		if not ok then return "Unknown", tostring(result) end
		return if result ~= nil then "Committed" else "Conflict", result
	end

	function self:Acquire(userId: number, token: string, generation: number, duration: number): (string, any?)
		return update(userId, function(old: any, info: any)
			local writer = writerOf(old)
			local time = now()
			if writer then
				if writer.Token == token then
					if not identity(writer, token, generation) or writer.Released or writer.LeaseExpiresAt == 0 then return nil end
				elseif (writer.LeaseExpiresAt or 0) > time then return nil end
			end
			-- Generation is scoped to a unique token, not a cross-server counter.
			-- Atomic token replacement after expiry fences the previous identity.
			local record = old or {SchemaVersion = 1, Revision = 0, Coins = 100,
				StarterEggAvailable = true, StarterHatched = false, Creatures = {}, Placements = {}, Receipts = {}}
			local result = envelope(record, {Token = token, Generation = generation, LeaseExpiresAt = time + duration})
			local users, metadata = associations(info, userId)
			return result, users, metadata
		end)
	end

	function self:Update(userId: number, token: string, generation: number, expected: number, proposed: any, incomeSnapshot: number?): (string, any?)
		return update(userId, function(old: any, info: any)
			local writer = writerOf(old)
			local time = now()
			if not identity(writer, token, generation) or writer.Released or (writer.LeaseExpiresAt or 0) <= time then return nil end
			if old.Revision ~= expected then return nil end
			local merged = Journal.merge(old, proposed, incomeSnapshot)
			if not merged then return nil end
			local result = envelope(merged, {Token = token, Generation = generation, LeaseExpiresAt = time + leaseSeconds})
			result.Revision = expected + 1
			local users, metadata = associations(info, userId)
			return result, users, metadata
		end)
	end

	function self:CreditIncome(userId: number, token: string, generation: number, sequence: number, amount: number): (string, any?)
		return update(userId, function(old: any, info: any)
			local writer = writerOf(old)
			if not identity(writer, token, generation) or writer.Released or (writer.LeaseExpiresAt or 0) <= now() then return nil end
			local result = Journal.credit(old, token, generation, sequence, amount)
			if not result then return nil end
			local users, metadata = associations(info, userId)
			return result, users, metadata
		end)
	end

	function self:Release(userId: number, token: string, generation: number): string
		local status = update(userId, function(old: any, info: any)
			local writer = writerOf(old)
			if not identity(writer, token, generation) then return nil end
			-- Keep a tombstone until the next owner acquires. A lost Release
			-- response can then be retried without reviving the previous writer.
			local result = envelope(old, {Token = token, Generation = generation, LeaseExpiresAt = 0, Released = true})
			local users, metadata = associations(info, userId)
			return result, users, metadata
		end)
		return status
	end
	return self
end
return DataStoreAdapter
