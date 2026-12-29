--!strict
-- Roblox fallback unit harness with cancellation, structured evidence and an
-- asynchronous command boundary. Deadlines only guard waits, never order work.
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Runner: any = {}
local state: any = {status = "Idle"}

local function runBounded(fn: () -> (), timeout: number): (string, any)
	local done, ok, message = false, false, nil
	local thread = task.spawn(function()
		ok, message = xpcall(fn, debug.traceback)
		done = true
	end)
	local deadline = os.clock() + timeout
	while not done and os.clock() < deadline do task.wait() end
	if not done then
		local cancelled, cancelError = pcall(task.cancel, thread)
		return "timeout", {message = "bounded wait expired", cancelled = cancelled, cancelError = tostring(cancelError)}
	end
	return if ok then "pass" else "fail", message
end

local expect: any = {}
function expect.equal(actual: any, expected: any)
	assert(actual == expected, string.format("expected %s, got %s", tostring(expected), tostring(actual)))
end
function expect.truthy(value: any) assert(value, "expected truthy") end
function expect.falsy(value: any) assert(not value, "expected falsy") end

function Runner.start(filter: string?): any
	assert(RunService:IsStudio() and RunService:IsServer() and RunService:IsRunning(), "server Play only")
	assert(game.PlaceId == 0 and game.GameId == 0, "unpublished local harness only")
	assert(state.status ~= "Running", "suite already running")
	state = {status = "Running", filter = filter or "", run = 0, passed = 0, failed = 0, timeouts = 0, cases = {}}
	local thisRun = state
	-- defer lets the MCP command return before any case waits on a barrier.
	task.defer(function()
		local t: any = {expect = expect, runBounded = runBounded}
		function t.test(name: string, fn: () -> ())
			if filter and not string.find(name, filter, 1, true) then return end
			local cleanups, notes, diagnostics = {}, {}, {}
			thisRun.currentCase = name
			t.cleanup = function(cleanup: () -> ()) table.insert(cleanups, cleanup) end
			t.note = function(note: string) table.insert(notes, note) end
			t.diagnostics = function(get: () -> any) table.insert(diagnostics, get) end
			local status, message = runBounded(fn, 8)
			local snapshots = {}
			for _, get in ipairs(diagnostics) do
				local ok, value = pcall(get)
				table.insert(snapshots, if ok then value else tostring(value))
			end
			for index = #cleanups, 1, -1 do
				local cleanupStatus, cleanupError = runBounded(cleanups[index], 3)
				if cleanupStatus ~= "pass" then
					status = "fail"
					message = tostring(message) .. " cleanup " .. tostring(cleanupError)
				end
			end
			thisRun.run += 1
			if status == "pass" then thisRun.passed += 1 else thisRun.failed += 1 end
			if status == "timeout" then thisRun.timeouts += 1 end
			local record = {name = name, status = status, message = message, notes = notes, diagnostics = snapshots}
			table.insert(thisRun.cases, record)
			local line = string.format("[%s] %s | %s", string.upper(status), name, table.concat(notes, " | "))
			if status == "pass" then print(line) else warn(line .. " | " .. tostring(message)) end
		end
		local ok, err = xpcall(function() require(script.Parent.Cases.ProfileService_Test)(t) end, debug.traceback)
		if not ok then thisRun.fatal = tostring(err) end
		thisRun.currentCase = nil
		thisRun.status = if ok then "Complete" else "Error"
		print(string.format("[SUMMARY] %d run, %d passed, %d failed, %d timeouts", thisRun.run, thisRun.passed, thisRun.failed, thisRun.timeouts))
	end)
	return {status = "Started", filter = filter or "", maxCaseSeconds = 8, maxCleanupSeconds = 3}
end

function Runner.poll(): any
	-- Serialization returns a detached snapshot, with no references to live state.
	return HttpService:JSONDecode(HttpService:JSONEncode(state))
end

return Runner
