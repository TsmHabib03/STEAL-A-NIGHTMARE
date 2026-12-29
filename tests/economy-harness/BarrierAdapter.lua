--!strict
-- Test-only adapter. Entry and release are separate, latched predicates.
local BarrierAdapter = {}

local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = clone(item) end
	return result
end

function BarrierAdapter.new(): any
	local self: any = {records = {}, steps = {}, byLabel = {}, calls = {}, nextStep = 0, closed = false}
	function self:diagnostics(): any
		return clone({steps = self.steps, calls = self.calls, nextStep = self.nextStep, closed = self.closed})
	end
	function self:plan(label: string, outcome: string, hold: boolean?): any
		assert(not self.byLabel[label], "duplicate barrier " .. label)
		local step = {label = label, outcome = outcome, entered = false, released = hold ~= true, completed = false}
		table.insert(self.steps, step)
		self.byLabel[label] = step
		return step
	end
	function self:release(label: string)
		assert(self.byLabel[label], "unknown barrier " .. label).released = true
	end
	function self:awaitEntered(label: string, seconds: number?)
		local deadline = os.clock() + (seconds or 2)
		while not self.byLabel[label].entered do
			assert(os.clock() < deadline, "barrier entry timeout " .. label)
			task.wait()
		end
	end
	function self:record(userId: number): any
		return clone(self.records[userId])
	end
	function self:Acquire(userId: number, token: string, generation: number, leaseSeconds: number): (string, any?)
		table.insert(self.calls, {kind = "Acquire", userId = userId})
		if self.unavailableRead then self.unavailableRead = false return "Unavailable", nil end
		local record = self.records[userId]
		if not record then
			record = {SchemaVersion = 1, Revision = 0, Coins = 100, StarterEggAvailable = true,
				StarterHatched = false, Creatures = {}, Placements = {}, Receipts = {}}
		end
		if record.Writer and (record.Writer.Token ~= token or record.Writer.Generation ~= generation) then
			return "Conflict", nil
		end
		-- Fixed lease marker. Lease timing is outside these accounting tests.
		record.Writer = {Token = token, Generation = generation, LeaseExpiresAt = leaseSeconds}
		self.records[userId] = clone(record)
		return "Committed", clone(record)
	end
	function self:Update(userId: number, token: string, generation: number, expected: number, proposed: any): (string, any?)
		self.nextStep += 1
		local step = assert(self.steps[self.nextStep], "unexpected Update without a planned outcome")
		step.userId = userId
		step.expectedRevision = expected
		step.proposed = clone(proposed)
		step.entered = true
		table.insert(self.calls, {kind = "Update", label = step.label, expectedRevision = expected, coins = proposed.Coins})
		local deadline = os.clock() + 2
		while not step.released do
			assert(not self.closed, "adapter cancelled at " .. step.label)
			assert(os.clock() < deadline, "adapter release timeout " .. step.label)
			task.wait()
		end
		local record = self.records[userId]
		assert(record and record.Writer, "missing test lease")
		if record.Writer.Token ~= token or record.Writer.Generation ~= generation or record.Revision ~= expected then
			step.completed = true
			return "Conflict", nil
		end
		if step.outcome == "Throw" then error("injected adapter exception " .. step.label) end
		if step.outcome == "Unavailable" then step.completed = true return "Unavailable", nil end
		if step.outcome == "UnknownNotCommitted" then step.completed = true return "Unknown", nil end
		if step.outcome == "UnknownUnresolved" then
			self.unavailableRead = true
			step.completed = true
			return "Unknown", nil
		end
		assert(step.outcome == "Committed" or step.outcome == "UnknownCommitted", "invalid outcome " .. step.outcome)
		local saved = clone(proposed)
		saved.Revision = expected + 1
		saved.Writer = clone(record.Writer)
		self.records[userId] = clone(saved)
		step.completed = true
		if step.outcome == "UnknownCommitted" then return "Unknown", nil end
		return "Committed", clone(saved)
	end
	function self:Release(userId: number, token: string, generation: number): string
		local record = self.records[userId]
		assert(record and record.Writer.Token == token and record.Writer.Generation == generation, "release fence")
		table.insert(self.calls, {kind = "Release", userId = userId})
		return "Committed"
	end
	function self:cancel()
		self.closed = true
		for _, step in ipairs(self.steps) do step.released = true end
	end
	return self
end

return BarrierAdapter
