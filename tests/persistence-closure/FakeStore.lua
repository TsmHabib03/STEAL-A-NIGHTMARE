--!strict
-- Local storage contract model. No cloud APIs. The first callback invocation
-- can be discarded to model UpdateAsync replay. All committed values are cloned.
local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = clone(item) end
	return result
end
local store: any = {records = {}, users = {}, metadata = {}, calls = {},
	throwAfterNext = false, throwBeforeNext = false, replayNext = false, Now = 1000}
function store:UpdateAsync(key: string, callback: (any, any) -> ...any): any
	local call = {method = "UpdateAsync", key = key, callbacks = 0}
	table.insert(self.calls, call)
	if self.throwBeforeNext then self.throwBeforeNext = false error("contract fault before callback") end
	local function invoke(): ...any
		call.callbacks += 1
		local info = if self.records[key] then {
			GetUserIds = function() return clone(self.users[key] or {}) end,
			GetMetadata = function() return clone(self.metadata[key] or {}) end,
		} else nil
		return callback(clone(self.records[key]), info)
	end
	if self.replayNext then
		self.replayNext = false
		invoke() -- Discard the first candidate, with no storage side effect.
		if self.beforeReplay then local change = self.beforeReplay self.beforeReplay = nil change(self, key) end
	end
	local value, users, metadata = invoke()
	if value == nil then return nil end
	self.records[key], self.users[key], self.metadata[key] = clone(value), clone(users or {}), clone(metadata or {})
	if self.throwAfterNext then self.throwAfterNext = false error("contract fault after storage side effect") end
	return clone(value)
end
function store:GetAsync(_key: string): any error("cached GetAsync forbidden in contract tests") end
function store:record(key: string): any return clone(self.records[key]) end
function store:diagnostics(): any return clone({records = self.records, users = self.users, metadata = self.metadata, calls = self.calls}) end
return {instance = store}
