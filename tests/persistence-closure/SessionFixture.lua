--!strict
local root = script.Parent
local Registry = require(root.StoreRegistry)
local Fixture = {}
local nextId = 0

function Fixture.new(t: any, subject: string): any
	nextId += 1
	local storeId, adapter = Registry.create()
	local f: any = {subject = subject, storeId = storeId, adapter = adapter,
		player = {UserId = -630000 - nextId}, sessions = {}, workers = {}}
	function f:session(): any
		local folder = root.SessionTemplates[self.subject]:Clone()
		folder.Name = "Session" .. self.storeId .. "_" .. tostring(#self.sessions + 1)
		folder:SetAttribute("StoreId", self.storeId)
		folder.Parent = root
		local service = require(folder.ProfileService)
		table.insert(self.sessions, {folder = folder, service = service})
		return service
	end
	function f:load(service: any?, player: any?): any
		local target = service or self.service
		local who = player or self.player
		local ok, err = target.Load(who)
		assert(ok, "load failed " .. tostring(err))
		return target.Get(who)
	end
	function f:plan(label: string, outcome: string?, held: boolean?, method: string?): any
		return self.adapter:plan(label, outcome or "Committed", held, method)
	end
	function f:failWrites(label: string, held: boolean?)
		for index = 1, 4 do self:plan(label .. tostring(index), "Unavailable", held and index == 1) end
	end
	function f:start(label: string, fn: () -> ...any): any
		local job: any = {label = label, done = false}
		table.insert(self.workers, job)
		job.thread = task.spawn(function()
			job.result = table.pack(xpcall(fn, debug.traceback))
			job.done = true
		end)
		return job
	end
	function f:await(job: any): ...any
		local deadline = os.clock() + 3
		while not job.done do
			assert(os.clock() < deadline, "worker deadline " .. job.label)
			task.wait()
		end
		assert(job.result[1], tostring(job.result[2]))
		return table.unpack(job.result, 2, job.result.n)
	end
	function f:handoff()
		-- Explicit administrative expiry is a simulation boundary. No timer,
		-- real lease-expiration or real server restart is being tested here.
		self.adapter.leases[self.player.UserId] = nil
		local record = self.adapter.records[self.player.UserId]
		if record and record.Writer then record.Writer.LeaseExpiresAt = 0 end
	end
	t.cleanup(function()
		adapter:cancel()
		-- Let cancelled barrier calls execute their protected active-count cleanup
		-- before task.cancel. Cancelling their coroutine first skips that unwind.
		local deadline = os.clock() + 2
		while adapter.active > 0 and os.clock() < deadline do task.wait() end
		assert(adapter.active == 0, "adapter did not drain after cancellation")
		for _, job in f.workers do
			if coroutine.status(job.thread) ~= "dead" then pcall(task.cancel, job.thread) end
		end
		for index = #f.sessions, 1, -1 do
			-- Stop checkpoint loops. A failed contract can retain a closing
			-- profile, which is discarded with this case and fresh Play.
			pcall(f.sessions[index].service.Shutdown)
			f.sessions[index].folder:Destroy()
		end
		Registry.retire(storeId)
		assert(adapter.active == 0, "active adapter operation at teardown")
	end)
	t.diagnostics(function()
		local sessions = {}
		for _, entry in f.sessions do table.insert(sessions, entry.service.Get(f.player) or {closed = true}) end
		return {subject = subject, playerId = f.player.UserId, liveSessions = sessions,
			stored = adapter:record(f.player.UserId), adapter = adapter:diagnostics()}
	end)
	f.service = f:session()
	return f
end
return Fixture
