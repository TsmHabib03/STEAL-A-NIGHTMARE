--!strict
-- Review-only storage boundary. This never obtains DataStoreService.
local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local copy = {}
	for key, item in pairs(value) do copy[key] = clone(item) end
	return copy
end
local store: any = {records = {}, users = {}, metadata = {}, calls = {}, throwAfterNext = false}
function store:UpdateAsync(key: string, callback: (any, any) -> ...any): any
	table.insert(self.calls, {method = "UpdateAsync", key = key})
	local info = {
		GetUserIds = function() return clone(self.users[key] or {}) end,
		GetMetadata = function() return clone(self.metadata[key] or {}) end,
	}
	local value, users, metadata = callback(clone(self.records[key]), info)
	if value == nil then return nil end
	self.records[key], self.users[key], self.metadata[key] = clone(value), clone(users or {}), clone(metadata or {})
	if self.throwAfterNext then self.throwAfterNext = false error("review fault after storage side effect") end
	return clone(value)
end
function store:GetAsync(key: string): any
	table.insert(self.calls, {method = "GetAsync", key = key})
	return clone(self.records[key])
end
function store:record(key: string): any return clone(self.records[key]) end
function store:diagnostics(): any return clone({records = self.records, users = self.users, metadata = self.metadata, calls = self.calls}) end
return {instance = store}
