--!strict
-- Test-only storage with operation-scoped, generation-fenced barriers.
local BarrierAdapter = {}
local Journal = require(script.Parent.IncomeJournal)
local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = clone(item) end
	return result
end

function BarrierAdapter.new(): any
	local self: any = {records = {}, steps = {}, byLabel = {}, retiredLabels = {}, calls = {}, nextStep = 0,
		closed = false, epoch = 1, active = 0, leases = {}, unavailableReads = 0,
		plans = {Acquire = {}, Update = {}, Release = {}, CreditIncome = {}}, cursors = {Acquire = 0, Update = 0, Release = 0, CreditIncome = 0}}
	function self:diagnostics(): any
		return clone({steps = self.steps, calls = self.calls, nextStep = self.nextStep,
			closed = self.closed, epoch = self.epoch, active = self.active, leases = self.leases})
	end
	function self:plan(label: string, outcome: string, hold: boolean?, method: string?): any
		assert(not self.byLabel[label] and not self.retiredLabels[label], "duplicate barrier " .. label)
		local kind = method or "Update"
		assert(self.plans[kind], "unknown adapter method")
		local step = {label = label, outcome = outcome, kind = kind, epoch = self.epoch,
			entered = false, released = hold ~= true, completed = false}
		table.insert(self.steps, step)
		table.insert(self.plans[kind], step)
		self.byLabel[label] = step
		return step
	end
	function self:release(handle: any)
		local step = if type(handle) == "string" then self.byLabel[handle] else handle
		assert(step and step.epoch == self.epoch and self.byLabel[step.label] == step, "stale or unknown barrier")
		step.released = true
	end
	function self:awaitEntered(label: string, seconds: number?)
		local step = assert(self.byLabel[label], "unknown barrier")
		local deadline = os.clock() + (seconds or 2)
		while not step.entered do
			assert(step.epoch == self.epoch and os.clock() < deadline, "barrier entry timeout " .. label)
			task.wait()
		end
	end
	function self:record(userId: number): any return clone(self.records[userId]) end
	function self:releaseCommitted(label: string)
		assert(self.byLabel[label] and self.byLabel[label].committed, "income has not committed")
		self.byLabel[label].responseReleased = true
	end
	function self:allPlansCompleted(): boolean
		for _, step in ipairs(self.steps) do if not step.completed then return false end end
		return self.active == 0
	end
	function self:reset(): (boolean, string?)
		if self.active > 0 or next(self.leases) ~= nil then return false, "Busy" end
		for label in pairs(self.byLabel) do self.retiredLabels[label] = true end
		self.epoch += 1
		self.records, self.steps, self.byLabel, self.calls = {}, {}, {}, {}
		self.plans = {Acquire = {}, Update = {}, Release = {}, CreditIncome = {}}
		self.cursors = {Acquire = 0, Update = 0, Release = 0, CreditIncome = 0}
		self.nextStep, self.unavailableReads, self.closed = 0, 0, false
		return true, nil
	end
	local function runOperation(kind: string, userId: number, details: any, action: (any) -> ...any): ...any
		if kind == "Update" then self.nextStep += 1 end
		local index = self.cursors[kind] + 1
		local step = self.plans[kind][index]
		assert(step or kind ~= "Update", "unexpected Update without a planned outcome")
		if step then self.cursors[kind] = index end
		local call = clone(details)
		call.kind, call.userId, call.label = kind, userId, step and step.label
		table.insert(self.calls, call)
		self.active += 1
		local result = table.pack(xpcall(function()
			if step then
				step.userId, step.expectedRevision, step.proposed = userId, details.expectedRevision, clone(details.proposed)
				step.entered = true
				local deadline = os.clock() + 2
				while not step.released do
					assert(not self.closed, "adapter cancelled at " .. step.label)
					assert(os.clock() < deadline, "adapter release timeout " .. step.label)
					task.wait()
				end
				assert(step.epoch == self.epoch, "stale adapter operation")
			end
			assert(kind == "Release" or not self.closed, "adapter cancelled before storage side effect")
			if step and step.outcome == "Throw" then error("injected adapter exception " .. step.label) end
			if step and (step.outcome == "Unavailable" or step.outcome == "Conflict") then return step.outcome, nil end
			return action(step)
		end, debug.traceback))
		self.active -= 1
		if step then step.completed = true step.raised = not result[1] end
		if not result[1] then error(result[2], 0) end
		return table.unpack(result, 2, result.n)
	end
	function self:Acquire(userId: number, token: string, generation: number, leaseSeconds: number): (string, any?)
		return runOperation("Acquire", userId, {}, function(step: any)
			if self.unavailableReads > 0 then self.unavailableReads -= 1 return "Unavailable", nil end
			local record = self.records[userId]
			if not record then record = {SchemaVersion = 1, Revision = 0, Coins = 100, StarterEggAvailable = true,
				StarterHatched = false, Creatures = {}, Placements = {}, Receipts = {}} end
			if self.leases[userId] and (record.Writer.Token ~= token or record.Writer.Generation ~= generation) then
				return "Conflict", nil
			end
			record.Writer = {Token = token, Generation = generation, LeaseExpiresAt = leaseSeconds}
			self.records[userId], self.leases[userId] = clone(record), true
			if step and step.outcome == "ThrowAfterCommit" then error("injected acquire exception after side effect") end
			return "Committed", clone(record)
		end)
	end
	function self:Update(userId: number, token: string, generation: number, expected: number, proposed: any, snapshot: number?): (string, any?)
		return runOperation("Update", userId, {expectedRevision = expected, proposed = proposed, coins = proposed.Coins}, function(step: any)
			local record = self.records[userId]
			assert(record and record.Writer, "missing test lease")
			if not self.leases[userId] or record.Writer.Token ~= token or record.Writer.Generation ~= generation or record.Revision ~= expected then
				return "Conflict", nil
			end
			if step.outcome == "UnknownNotCommitted" then return "Unknown", nil end
			if step.outcome == "UnknownUnresolved" then self.unavailableReads += 1 return "Unknown", nil end
			assert(step.outcome == "Committed" or step.outcome == "UnknownCommitted"
				or step.outcome == "UnknownCommittedUnreadable" or step.outcome == "ThrowAfterCommit", "unknown outcome")
			local saved = if snapshot ~= nil then Journal.merge(record, proposed, snapshot) else clone(proposed)
			if not saved then return "Conflict", nil end
			saved.Revision, saved.Writer = expected + 1, clone(record.Writer)
			self.records[userId] = clone(saved)
			if step.outcome == "ThrowAfterCommit" then error("injected update exception after side effect") end
			if step.outcome == "UnknownCommittedUnreadable" then self.unavailableReads += 1 return "Unknown", nil end
			if step.outcome == "UnknownCommitted" then return "Unknown", nil end
			return "Committed", clone(saved)
		end)
	end
	function self:CreditIncome(userId: number, token: string, generation: number, sequence: number, amount: number): (string, any?)
		return runOperation("CreditIncome", userId, {sequence = sequence, amount = amount}, function(step: any)
			local record = self.records[userId]
			if not record or not self.leases[userId] or record.Writer.Token ~= token or record.Writer.Generation ~= generation then return "Conflict", nil end
			if step and step.outcome == "UnknownNotCommitted" then return "Unknown", nil end
			if step and step.outcome == "UnknownUnresolved" then self.unavailableReads += 1 return "Unknown", nil end
			local result = Journal.credit(record, token, generation, sequence, amount)
			if not result then return "Conflict", nil end
			self.records[userId] = clone(result)
			if step and step.outcome == "CommitThenHold" then
				step.committed = true
				local deadline = os.clock() + 2
				while not step.responseReleased do
					assert(not self.closed and os.clock() < deadline, "income response barrier expired")
					task.wait()
				end
			end
			if step and step.outcome == "ThrowAfterCommit" then error("income response lost after commit") end
			if step and step.outcome == "UnknownCommittedUnreadable" then self.unavailableReads += 1 return "Unknown", nil end
			if step and step.outcome == "UnknownCommitted" then return "Unknown", nil end
			return "Committed", clone(result)
		end)
	end

	function self:Release(userId: number, token: string, generation: number): string
		return runOperation("Release", userId, {}, function(step: any)
			local record = self.records[userId]
			assert(record and record.Writer.Token == token and record.Writer.Generation == generation, "release fence")
			self.leases[userId] = nil
			record.Writer.LeaseExpiresAt = 0
			if step and step.outcome == "ThrowAfterCommit" then error("injected release exception after side effect") end
			return "Committed"
		end)
	end
	function self:cancel()
		self.closed = true
		for _, step in ipairs(self.steps) do step.released = true end
	end
	return self
end
return BarrierAdapter
