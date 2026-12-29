--!strict
-- Implemented adapter. It is intentionally not selected by StorageConfig and no call is made in this milestone.
local DataStoreAdapter = {}

export type Adapter = {
	Acquire: (self: Adapter, userId: number, token: string, generation: number, leaseSeconds: number) -> (string, any?),
	Update: (self: Adapter, userId: number, token: string, generation: number, expectedRevision: number, nextRecord: any) -> (string, any?),
	Release: (self: Adapter, userId: number, token: string, generation: number) -> string,
}

function DataStoreAdapter.new(storeName: string, keyPrefix: string, leaseSeconds: number): Adapter
	local store: any = nil
	local self = {} :: any
	function self:Connect()
		if store then return end
		store = game:GetService("DataStoreService"):GetDataStore(storeName)
	end

	local function key(userId: number): string
		return keyPrefix .. tostring(userId)
	end

	function self:Acquire(userId: number, token: string, generation: number, leaseSeconds: number): (string, any?)
		self:Connect()
		local result: any = nil
		local ok, err = pcall(function()
			result = store:UpdateAsync(key(userId), function(old)
				local now = DateTime.now().UnixTimestamp
				if old and not old.Writer and old.LeaseToken and old.LeaseToken ~= token and (old.LeaseExpiresAt or 0) > now then return nil end
				if old and old.Writer and old.Writer.Token ~= token and (old.Writer.LeaseExpiresAt or 0) > now then return nil end
				local record = old or {
					SchemaVersion = 1, Revision = 0, Coins = 100, StarterEggAvailable = true,
					StarterHatched = false, Creatures = {}, Placements = {}, Receipts = {},
				}
			if old and old.Writer and (old.Writer.Generation or 0) >= generation and old.Writer.Token ~= token then return nil end
			if old and not old.Writer and (old.Generation or 0) >= generation and old.LeaseToken ~= token then return nil end
			record.Writer = {Token = token, Generation = generation, LeaseExpiresAt = now + leaseSeconds}
			return record
			end)
		end)
		if not ok then return "Unavailable", tostring(err) end
		if result == nil then return "Conflict", nil end
		return "Committed", result
	end

	function self:Update(userId: number, token: string, generation: number, expectedRevision: number, nextRecord: any): (string, any?)
		self:Connect()
		local result: any = nil
		local ok, err = pcall(function()
			result = store:UpdateAsync(key(userId), function(old)
				if not old or not old.Writer or old.Writer.Token ~= token or old.Writer.Generation ~= generation then return nil end
				if old.Revision ~= expectedRevision then return nil end
				local record = table.clone(nextRecord)
				record.Writer = nil
				record.LeaseToken = token
				record.Generation = generation
				record.LeaseExpiresAt = DateTime.now().UnixTimestamp + leaseSeconds
				record.Revision = expectedRevision + 1
				return record
			end)
		end)
		if not ok then return "Unknown", tostring(err) end
		if result == nil then
			local readOk, current = pcall(function() return store:GetAsync(key(userId)) end)
			if readOk and current and current.Writer and current.Writer.Token == token and current.Writer.Generation == generation then return "Unknown", current end
			return "Conflict", nil
		end
		return "Committed", result
	end

	function self:Release(userId: number, token: string, generation: number): string
		self:Connect()
		local result: any = nil
		local ok = pcall(function()
			result = store:UpdateAsync(key(userId), function(old)
				if not old or not old.Writer or old.Writer.Token ~= token or old.Writer.Generation ~= generation then return nil end
				local record = table.clone(old)
				record.Writer = nil
				record.LeaseToken = token
				record.Generation = generation
				record.LeaseExpiresAt = 0
				return record
			end)
		end)
		if not ok then return "Unknown" end
		return if result then "Committed" else "Conflict"
	end

	return self
end

return DataStoreAdapter
