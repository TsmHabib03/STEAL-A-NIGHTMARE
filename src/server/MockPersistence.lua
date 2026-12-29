--!strict
-- Volatile mock using the same adapter callbacks. Nothing here is durable.
local DataStoreAdapter = require(script.Parent.DataStoreAdapter)
local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = clone(item) end
	return result
end
local records: any = {}
local store: any = {}
function store:UpdateAsync(key: string, callback: (any, any) -> ...any): any
	local old = records[key]
	local info = if old then {
		GetUserIds = function() return clone(old.Users) end,
		GetMetadata = function() return clone(old.Metadata) end,
	} else nil
	local value, users, metadata = callback(old and clone(old.Value), info)
	if value == nil then return nil end
	records[key] = {Value = clone(value), Users = clone(users), Metadata = clone(metadata)}
	return clone(value)
end
local adapter = DataStoreAdapter.new("VOLATILE_ONLY", "User_", 120, {Store = store})
function adapter:record(userId: number): any
	local entry = records["User_" .. tostring(userId)]
	return entry and clone(entry.Value)
end
return adapter
