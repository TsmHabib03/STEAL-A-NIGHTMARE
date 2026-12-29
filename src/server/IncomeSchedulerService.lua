--!strict
-- Server accrual stays unacknowledged until the owning profile confirms a batch.
-- Injected clock and dispatcher permit barrier-driven tests without wall-clock sleeps.
local Scheduler = {}
local function finite(value: any): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end
function Scheduler.new(service: any, dependencies: any, policy: any): any
	assert(policy.BatchSeconds > 0 and policy.CheckpointSeconds > 0 and policy.MaxAttempts >= 1
		and policy.MaxProfiles >= 1 and policy.MaxWorkers >= 1 and policy.RetryBaseSeconds > 0
		and policy.RetryMaxSeconds >= policy.RetryBaseSeconds and policy.MaxPendingCoins >= 1, "InvalidSchedulerPolicy")
	local states, order = {}, {}
	local cursor, active, closing = 0, 0, false
	local self: any = {}
	local function accrue(state: any, now: number): (boolean, string?)
		if not finite(now) or now < state.Last then return false, "InvalidClock" end
		local amount = state.Pending + (now - state.Last) * state.Rate
		if not finite(amount) or amount > policy.MaxPendingCoins then
			state.Error = "AccrualCapacity" return false, state.Error
		end
		state.Pending, state.Last = amount, now
		return true, nil
	end
	function self:Track(player: any, rate: number): (boolean, string?)
		if closing then return false, "Closing" end
		if states[player] then return false, "AlreadyTracked" end
		if not finite(rate) or rate < 0 or rate > policy.MaxRate then return false, "InvalidRate" end
		if #order >= policy.MaxProfiles then return false, "ProfileCapacity" end
		local status = service.GetIncomeStatus(player)
		if not status or status.Closing or status.Busy or status.PendingSequence then return false, "ProfileNotReady" end
		local now = dependencies.Now()
		if not finite(now) then return false, "InvalidClock" end
		states[player] = {Last = now, Rate = rate, Pending = 0, Next = now + policy.BatchSeconds,
			Checkpoint = now + policy.CheckpointSeconds, Attempts = 0, Busy = false, Closing = false, Closed = false}
		table.insert(order, player)
		return true, nil
	end
	function self:SetRate(player: any, rate: number): (boolean, string?)
		local state = states[player]
		if not state then return false, "NotTracked" end
		if closing or state.Closing then return false, "Closing" end
		if not finite(rate) or rate < 0 or rate > policy.MaxRate then return false, "InvalidRate" end
		local ok, reason = accrue(state, dependencies.Now())
		if ok then state.Rate = rate end
		return ok, reason
	end
	function self:BeginClose(player: any): (boolean, string?)
		local state = states[player]
		if not state then return false, "NotTracked" end
		if state.Closing then return true, nil end
		local ok, reason = accrue(state, dependencies.Now())
		if not ok then return false, reason end
		state.Rate, state.Closing = 0, true
		state.Next = dependencies.Now()
		return true, nil
	end
	function self:BeginShutdown(): (boolean, string?)
		closing = true
		for _, player in order do
			local ok, reason = self:BeginClose(player)
			if not ok then return false, reason end
		end
		return true, nil
	end
	local function attempt(player: any, state: any): (boolean, string?)
		local batch = state.Batch
		if batch then
			local ok, reason
			if batch.Started then ok, reason = service.ReconcileIncome(player)
			else
				local before = service.GetIncomeStatus(player)
				if not before or before.Total ~= batch.Total - batch.Amount or before.Sequence ~= batch.Sequence - 1
					or before.PendingSequence or before.Busy or before.Closing then return false, "IncomeOwnershipConflict" end
				batch.Started = true ok, reason = service.AddIncome(player, batch.Amount)
			end
			local status = service.GetIncomeStatus(player)
			if not status then return false, "ProfileMissing" end
			if status.Total == batch.Total and status.Sequence == batch.Sequence then
				-- The profile applies these counters only after durable confirmation.
				state.Pending -= batch.Amount state.Batch = nil
				return true, nil
			end
			if status.Total ~= batch.Total - batch.Amount or status.Sequence ~= batch.Sequence - 1 then
				return false, "IncomeOwnershipConflict"
			end
			if not status.PendingSequence then batch.Started = false end
			return false, reason or (if ok then "UnconfirmedIncome" else "IncomeUnavailable")
		end
		if state.Closing then
			local ok, reason = service.Close(player)
			if ok then state.Closed = true end
			return ok, reason
		end
		return service.Checkpoint(player)
	end
	local function launch(player: any, state: any, now: number): boolean
		local amount = math.floor(state.Pending)
		local checkpoint = not state.Closing and not state.Batch and now >= state.Checkpoint
		state.Operation = if checkpoint then "Checkpoint" else "IncomeOrClose"
		if not checkpoint and not state.Batch and amount > 0 and (now >= state.Next or state.Closing) then
			local status = service.GetIncomeStatus(player)
			if not status or status.Busy or status.PendingSequence then state.Error = "IncomeOwnershipConflict" return false end
			state.Batch = {Amount = amount, Total = status.Total + amount, Sequence = status.Sequence + 1, Started = false}
		end
		state.Busy = true active += 1
		local dispatched, dispatchError = pcall(dependencies.Spawn, function()
			local result = table.pack(xpcall(function() return attempt(player, state) end, debug.traceback))
			state.Busy = false active -= 1
			if not result[1] and state.Batch then
				local read, status = pcall(service.GetIncomeStatus, player)
				local batch = state.Batch
				if read and status then
					if status.Total == batch.Total and status.Sequence == batch.Sequence then
						state.Pending -= batch.Amount state.Batch = nil result = table.pack(true, true, nil)
					elseif status.Total == batch.Total - batch.Amount and status.Sequence == batch.Sequence - 1 and not status.PendingSequence then
						batch.Started = false
					end
				end
			end
			if result[1] and result[2] then
				state.Attempts, state.Error = 0, nil
				state.Next = dependencies.Now() + (if state.Closing then 0 else policy.BatchSeconds)
				if not state.Batch then state.Checkpoint = math.min(state.Checkpoint, dependencies.Now() + policy.CheckpointSeconds) end
				if state.Operation == "Checkpoint" then state.Checkpoint = dependencies.Now() + policy.CheckpointSeconds end
			else
				state.Attempts += 1
				state.Error = if result[1] then result[3] else "WorkerException"
				state.Next = dependencies.Now() + math.min(policy.RetryMaxSeconds, policy.RetryBaseSeconds * 2 ^ (state.Attempts - 1))
				if state.Attempts >= policy.MaxAttempts then state.CircuitOpen = true end
			end
		end)
		if not dispatched then
			state.Busy = false active -= 1 state.Error = "DispatchFailed" state.CircuitOpen = true
			return false
		end
		return true
	end
	function self:Pump(): any
		local now = dependencies.Now()
		if not finite(now) then return {Error = "InvalidClock"} end
		for _, player in order do
			local state = states[player]
			if not state.Closed then accrue(state, now) end
		end
		local scanned = 0
		while scanned < #order and active < policy.MaxWorkers do
			cursor = cursor % #order + 1 scanned += 1
			local player = order[cursor] local state = states[player]
			if not state.Closed and not state.Busy and not state.CircuitOpen and state.Error ~= "AccrualCapacity"
				and now >= state.Next and (state.Batch or math.floor(state.Pending) > 0 or state.Closing or now >= state.Checkpoint) then
				launch(player, state, now)
			end
		end
		return self:Status()
	end
	function self:Resume(player: any): (boolean, string?)
		local state = states[player]
		if not state or state.Busy then return false, "NotIdle" end
		state.CircuitOpen, state.Attempts, state.Error, state.Next = false, 0, nil, dependencies.Now()
		return true, nil
	end
	function self:Forget(player: any): (boolean, string?)
		local state = states[player]
		if not state or not state.Closed or state.Busy then return false, "CleanupIncomplete" end
		states[player] = nil
		local index = table.find(order, player) if index then table.remove(order, index) end
		return true, nil
	end
	function self:Status(): any
		local result: any = {Accepted = closing, Completed = closing, ActiveWorkers = active, Profiles = #order, Entries = {}}
		for _, player in order do
			local state = states[player]
			if not state.Closed then result.Completed = false end
			table.insert(result.Entries, {UserId = player.UserId, Pending = state.Pending, Busy = state.Busy,
				BatchAmount = state.Batch and state.Batch.Amount, Attempts = state.Attempts,
				NextAttempt = state.Next, CircuitOpen = state.CircuitOpen == true, Error = state.Error,
				Closed = state.Closed, Closing = state.Closing})
		end
		return result
	end
	return self
end
return Scheduler
