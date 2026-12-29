--!strict
local root = script.Parent
local Fixture = {}
local nextId = 0

function Fixture.new(t: any, templateName: string?, options: any?): any
	nextId += 1
	local folder = root[templateName or "ProposalTemplate"]:Clone()
	folder.Name = "Case" .. nextId
	folder.Parent = root
	local fixture: any = {folder = folder, workers = {}, player = {UserId = -610000 - nextId}, abandoned = false}
	-- Register cleanup before require so a failed module load cannot skip it.
	t.cleanup(function()
		if fixture.adapter and fixture.adapter.cancel then fixture.adapter:cancel() end
		for _, worker in ipairs(fixture.workers) do
			if coroutine.status(worker.thread) ~= "dead" then
				local ok, err = pcall(task.cancel, worker.thread)
				assert(ok, "worker cancellation failed " .. tostring(err))
			end
		end
		-- A deliberately wedged queue cannot be drained. Stop Play disposes its
		-- scheduler. Never reset a shared adapter to recover a poisoned fixture.
		if fixture.service and not fixture.abandoned then
			assert(fixture.service.Shutdown(), "fixture shutdown failed")
			if fixture.adapter.allPlansCompleted then
				assert(fixture.adapter:allPlansCompleted(), "unused or active adapter plans")
			end
		end
		folder:Destroy()
	end)
	fixture.adapter = require(folder.MockPersistence)
	if options and options.configure then options.configure(fixture.adapter) end
	fixture.service = require(folder.ProfileService)
	if not (options and options.skipLoad) then assert(fixture.service.Load(fixture.player), "fixture load failed") end
	function fixture:start(label: string, fn: () -> ...any): any
		local job: any = {label = label, done = false}
		table.insert(self.workers, job)
		job.thread = task.spawn(function()
			job.result = table.pack(xpcall(fn, debug.traceback))
			job.done = true
		end)
		return job
	end
	function fixture:await(job: any, seconds: number?): ...any
		local deadline = os.clock() + (seconds or 3)
		while not job.done do
			assert(os.clock() < deadline, "operation timeout " .. job.label)
			task.wait()
		end
		assert(job.result[1], tostring(job.result[2]))
		return table.unpack(job.result, 2, job.result.n)
	end
	function fixture:check(liveCoins: number, storedCoins: number, revision: number)
		local live = self.service.Get(self.player)
		local stored = if self.adapter.record then self.adapter:record(self.player.UserId) else self.adapter.TestRecord(self.player.UserId)
		t.expect.equal(live.Coins, liveCoins)
		t.expect.equal(stored.Coins, storedCoins)
		t.expect.equal(live.Revision, revision)
		t.expect.equal(stored.Revision, revision)
		t.note(string.format("live=%d stored=%d revision=%d", live.Coins, stored.Coins, live.Revision))
	end
	function fixture:debit(operation: any?): (boolean, string?, any?)
		return self.service.Mutate(self.player, function(data: any)
			if data.Coins < 100 then return false, "InsufficientCoins", nil end
			data.Coins -= 100
			data.StarterEggAvailable = false
			data.StarterHatched = true
			data.Creatures.TEST_ONLY_NM001 = {SpeciesId = "NM001", Bound = true}
			data.Receipts.TEST_ONLY_DEBIT = "TEST_ONLY_NM001"
			return true, nil, "TEST_ONLY_NM001"
		end, operation)
	end
	t.diagnostics(function()
		return {template = templateName or "ProposalTemplate", playerId = fixture.player.UserId,
			live = fixture.service.Get(fixture.player),
			stored = if fixture.adapter.record then fixture.adapter:record(fixture.player.UserId) else fixture.adapter.TestRecord(fixture.player.UserId),
			adapter = fixture.adapter.diagnostics and fixture.adapter:diagnostics() or "legacy"}
	end)
	return fixture
end

return Fixture
