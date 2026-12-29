--!strict
local root = script.Parent.Parent
local Scheduler = require(root.IncomeSchedulerService)
local Budget = require(root.PersistenceBudget)
local SessionFixture = require(root.SessionFixture)
local Fixture = require(root.Fixture)
return function(t: any)
	local expect = t.expect
	local function ok(success: boolean, reason: string?) assert(success, tostring(reason)) end
	local function fixture(): any
		local f: any = {Now = 0, Queue = {}, Coins = 100, Total = 0, Sequence = 0, Calls = 0,
			Credits = 0, Checkpoints = 0, Closes = 0, Mode = "Success", Pending = nil}
		f.Player = {UserId = -660001}
		local service: any = {}
		function service.GetIncomeStatus(_player: any): any
			return {Total = f.Total, Sequence = f.Sequence, PendingSequence = f.Pending and f.Sequence + 1,
				PendingAmount = f.Pending, Closing = false, Busy = false}
		end
		local function apply(): (boolean, string?)
			if f.Mode == "Unavailable" then return false, "UnknownIncome" end
			if f.Pending then f.Total += f.Pending f.Coins += f.Pending f.Sequence += 1 f.Pending = nil f.Credits += 1 end
			return true, nil
		end
		function service.AddIncome(_player: any, amount: number): (boolean, string?)
			f.Calls += 1
			if f.Mode == "ThrowBefore" then error("injected before grant") end
			f.Pending = amount
			local success, reason = apply()
			if f.Mode == "LostResponse" then return false, "UnknownIncome" end
			return success, reason
		end
		function service.ReconcileIncome(_player: any): (boolean, string?) f.Calls += 1 return apply() end
		function service.Checkpoint(_player: any): (boolean, string?) f.Checkpoints += 1 return true, nil end
		function service.Close(_player: any): (boolean, string?)
			f.Closes += 1
			if f.Mode == "CloseFailed" then return false, "Deferred" end
			return true, nil
		end
		f.Policy = {BatchSeconds = 15, CheckpointSeconds = 45, MaxProfiles = 6, MaxWorkers = 2,
			MaxAttempts = 4, RetryBaseSeconds = 2, RetryMaxSeconds = 30, MaxPendingCoins = 1000000, MaxRate = 3}
		f.Service = service
		f.Scheduler = Scheduler.new(service, {Now = function() return f.Now end,
			Spawn = function(work: () -> ()) table.insert(f.Queue, work) end}, f.Policy)
		function f:run() local work = table.remove(self.Queue, 1) assert(work, "missing dispatched worker") work() end
		function f:entry(): any return self.Scheduler:Status().Entries[1] end
		function f:track(rate: number?) ok(self.Scheduler:Track(self.Player, rate or 1)) end
		t.diagnostics(function() return {scheduler = f.Scheduler:Status(), coins = f.Coins, total = f.Total,
			calls = f.Calls, credits = f.Credits, checkpoints = f.Checkpoints, queuedWorkers = #f.Queue} end)
		return f
	end
	-- A one-second accrual tick performs no persistence request.
	t.test("N01 income ticks stay pending before batch deadline", function()
		local f = fixture() f:track()
		for second = 1, 14 do f.Now = second f.Scheduler:Pump() end
		expect.equal(f.Calls, 0) expect.equal(#f.Queue, 0) expect.equal(f.Coins, 100) expect.equal(f:entry().Pending, 14)
	end)
	-- Confirmed batches become spendable exactly once.
	t.test("N02 fifteen seconds acknowledge one fifteen coin batch", function()
		local f = fixture() f:track() f.Now = 15 f.Scheduler:Pump()
		expect.equal(f.Coins, 100) f:run()
		expect.equal(f.Coins, 115) expect.equal(f.Calls, 1) expect.equal(f:entry().Pending, 0)
	end)
	-- Elapsed time preserves earnings across delayed scheduler ticks.
	t.test("N03 delayed tick uses elapsed server time", function()
		local f = fixture() f:track() f.Now = 37 f.Scheduler:Pump() f:run()
		expect.equal(f.Coins, 137) expect.equal(f.Credits, 1)
	end)
	-- SetRate settles the prior rate before installing the new rate.
	t.test("N04 rate change preserves both elapsed intervals", function()
		local f = fixture() f:track() f.Now = 5 ok(f.Scheduler:SetRate(f.Player, 3))
		f.Now = 15 f.Scheduler:Pump() f:run() expect.equal(f.Coins, 135)
	end)
	-- Fractional scheduler intervals carry until whole coins can be acknowledged.
	t.test("N05 fractional elapsed amounts carry forward", function()
		local f = fixture() f:track() f.Now = 15.5 f.Scheduler:Pump() f:run()
		expect.equal(f.Coins, 115) expect.equal(f:entry().Pending, 0.5)
		f.Now = 30.5 f.Scheduler:Pump() f:run() expect.equal(f.Coins, 130) expect.equal(f:entry().Pending, 0.5)
	end)
	-- New accrual never modifies the amount of an in-flight batch.
	t.test("N06 earnings during a held worker remain separate", function()
		local f = fixture() f:track() f.Now = 15 f.Scheduler:Pump()
		f.Now = 20 f.Scheduler:Pump() expect.equal(f:entry().BatchAmount, 15) expect.equal(#f.Queue, 1)
		f:run() expect.equal(f.Coins, 115) expect.equal(f:entry().Pending, 5)
	end)
	-- Lost acknowledgement cannot create a second batch grant.
	t.test("N07 lost response with applied cursor acknowledges once", function()
		local f = fixture() f:track() f.Mode = "LostResponse" f.Now = 15 f.Scheduler:Pump() f:run()
		f.Scheduler:Pump() expect.equal(f.Credits, 1) expect.equal(f:entry().Pending, 0) expect.equal(#f.Queue, 0)
	end)
	-- Unknown writes retain one batch and reconcile it without resubmission.
	t.test("N08 ambiguous pending income reconciles the same batch", function()
		local f = fixture() f:track() f.Mode = "Unavailable" f.Now = 15 f.Scheduler:Pump() f:run()
		expect.equal(f:entry().Pending, 15) expect.equal(f.Coins, 100)
		f.Mode = "Success" f.Now = 17 f.Scheduler:Pump() f:run()
		expect.equal(f.Coins, 115) expect.equal(f:entry().Pending, 2) expect.equal(f.Credits, 1)
	end)
	-- Retry deadlines suppress per-frame request storms.
	t.test("N09 backoff prevents work before its deadline", function()
		local f = fixture() f:track() f.Mode = "Unavailable" f.Now = 15 f.Scheduler:Pump() f:run()
		for _ = 1, 100 do f.Scheduler:Pump() end
		expect.equal(f.Calls, 1) expect.equal(#f.Queue, 0) expect.equal(f:entry().NextAttempt, 17)
	end)
	-- Exhausted retries preserve the amount behind an explicit circuit breaker.
	t.test("N10 four failed attempts stop automatic retry", function()
		local f = fixture() f:track() f.Mode = "Unavailable"
		for _, second in {15, 17, 21, 29} do f.Now = second f.Scheduler:Pump() f:run() end
		f.Now = 100 f.Scheduler:Pump()
		expect.equal(f.Calls, 4) expect.truthy(f:entry().CircuitOpen) expect.equal(f:entry().BatchAmount, 15)
		expect.equal(f:entry().Pending, 100) expect.equal(#f.Queue, 0)
	end)
	-- An explicit resume continues the preserved identity.
	t.test("N11 circuit resume settles retained income once", function()
		local f = fixture() f:track() f.Mode = "Unavailable"
		for _, second in {15, 17, 21, 29} do f.Now = second f.Scheduler:Pump() f:run() end
		f.Mode = "Success" ok(f.Scheduler:Resume(f.Player)) f.Scheduler:Pump() f:run()
		expect.equal(f.Credits, 1) expect.equal(f.Coins, 115) expect.equal(f:entry().Pending, 14)
	end)
	-- Worker exceptions release ownership while retaining unpaid accrual.
	t.test("N12 exception before grant permits safe later retry", function()
		local f = fixture() f:track() f.Mode = "ThrowBefore" f.Now = 15 f.Scheduler:Pump() f:run()
		expect.falsy(f:entry().Busy) f.Mode = "Success" f.Now = 17 f.Scheduler:Pump() f:run()
		expect.equal(f.Coins, 115) expect.equal(f.Credits, 1)
	end)
	-- A different income owner is fenced before any new grant.
	t.test("N13 external income cursor change fails closed", function()
		local f = fixture() f:track() f.Now = 15 f.Scheduler:Pump()
		f.Total, f.Sequence = 1, 1 f:run()
		expect.equal(f:entry().Error, "IncomeOwnershipConflict") expect.equal(f:entry().Pending, 15)
		expect.equal(f.Calls, 0)
	end)
	-- Worker admission caps concurrent work and permits progress by later players.
	t.test("N14 six players use at most two dispatched workers", function()
		local f = fixture() local players = {}
		for index = 1, 6 do local player = {UserId = -660010 - index} table.insert(players, player) ok(f.Scheduler:Track(player, 1)) end
		f.Now = 15 f.Scheduler:Pump() expect.equal(#f.Queue, 2)
		f.Scheduler:Pump() expect.equal(#f.Queue, 2)
		f:run() f.Scheduler:Pump() expect.equal(#f.Queue, 2)
		expect.equal(f.Scheduler:Status().ActiveWorkers, 2)
	end)
	-- Fixed profile admission bounds the number of retained batch slots.
	t.test("N15 seventh tracked profile is rejected", function()
		local f = fixture() for index = 1, 6 do ok(f.Scheduler:Track({UserId = -660100 - index}, 0)) end
		expect.falsy(f.Scheduler:Track({UserId = -660107}, 0)) expect.equal(f.Scheduler:Status().Profiles, 6)
	end)
	-- A due checkpoint has priority over continuous income batches.
	t.test("N16 continuous income cannot starve checkpoint renewal", function()
		local f = fixture() f:track()
		for _, second in {15, 30, 45} do f.Now = second f.Scheduler:Pump() f:run() end
		expect.equal(f.Checkpoints, 1) expect.equal(f.Credits, 2) expect.equal(f:entry().Pending, 15)
	end)
	-- Idle ownership still receives scheduled lease maintenance.
	t.test("N17 zero income profiles receive checkpoints", function()
		local f = fixture() f:track(0) f.Now = 45 f.Scheduler:Pump() f:run()
		expect.equal(f.Checkpoints, 1) expect.equal(f.Calls, 0)
	end)
	-- Shutdown first captures elapsed earnings and then stops further accrual.
	t.test("N18 shutdown drains income before closing profile", function()
		local f = fixture() f:track() f.Now = 7 ok(f.Scheduler:BeginShutdown())
		f.Scheduler:Pump() f:run() expect.equal(f.Coins, 107) expect.equal(f.Closes, 0)
		f.Now = 20 f.Scheduler:Pump() f:run()
		expect.equal(f.Closes, 1) expect.truthy(f.Scheduler:Status().Completed) expect.equal(f:entry().Pending, 0)
	end)
	-- Accepted shutdown cannot report completed while a batch is unresolved.
	t.test("N19 shutdown retains unresolved batch and does not release profile", function()
		local f = fixture() f:track() f.Mode = "Unavailable" f.Now = 7 ok(f.Scheduler:BeginShutdown())
		f.Scheduler:Pump() f:run()
		expect.truthy(f.Scheduler:Status().Accepted) expect.falsy(f.Scheduler:Status().Completed)
		expect.equal(f.Closes, 0) expect.equal(f:entry().Pending, 7)
	end)
	-- A failed final Close retains ownership for a bounded retry.
	t.test("N20 failed profile Close stays incomplete until retry", function()
		local f = fixture() f:track(0) f.Mode = "CloseFailed" ok(f.Scheduler:BeginShutdown())
		f.Scheduler:Pump() f:run() expect.falsy(f.Scheduler:Status().Completed)
		f.Mode = "Success" f.Now = 2 f.Scheduler:Pump() f:run() expect.truthy(f.Scheduler:Status().Completed)
	end)
	-- Only fully closed scheduler entries can be forgotten.
	t.test("N21 profile retention requires completed cleanup", function()
		local f = fixture() f:track(0) expect.falsy(f.Scheduler:Forget(f.Player))
		ok(f.Scheduler:BeginClose(f.Player)) f.Scheduler:Pump() f:run() ok(f.Scheduler:Forget(f.Player))
		expect.equal(f.Scheduler:Status().Profiles, 0)
	end)
	-- Capacity overflow is explicit and never creates spendable currency.
	t.test("N22 accrual capacity fails without acknowledging excess", function()
		local f = fixture() f:track() f.Now = 1000001 f.Scheduler:Pump()
		expect.equal(f:entry().Error, "AccrualCapacity") expect.equal(f.Coins, 100) expect.equal(#f.Queue, 0)
	end)
	-- Invalid time and rate inputs cannot mutate the pending balance.
	t.test("N23 invalid rates and reversed time are rejected", function()
		local f = fixture() f:track() expect.falsy(f.Scheduler:SetRate(f.Player, math.huge))
		f.Now = -1 expect.falsy(f.Scheduler:SetRate(f.Player, 2)) expect.equal(f:entry().Pending, 0)
	end)
	-- One shared gate reserves both budgets and locally limits bursts.
	t.test("N24 gate enforces reserve and same frame burst cap", function()
		local now, reads, writes = 0, 20, 20
		local gate = Budget.new({Now = function() return now end, ReadBudget = function() return reads end,
			WriteBudget = function() return writes end}, {RequestsPerMinute = 60, Burst = 2, Reserve = 10})
		ok(gate:TryAcquire()) ok(gate:TryAcquire()) expect.falsy(gate:TryAcquire())
		now = 1 reads = 10 expect.falsy(gate:TryAcquire()) reads = 20 writes = 10 expect.falsy(gate:TryAcquire())
		writes = 20 ok(gate:TryAcquire()) expect.equal(gate.Admitted, 3)
	end)
	-- Unreadable budgets fail closed before obtaining a store handle.
	t.test("N25 gate rejects provider failures", function()
		local gate = Budget.new({Now = function() return 0 end, ReadBudget = function() error("unavailable") end,
			WriteBudget = function() return 100 end}, {RequestsPerMinute = 60, Burst = 2, Reserve = 10})
		expect.falsy(gate:TryAcquire()) expect.equal(gate.Admitted, 0)
	end)
	-- Actual adapter attempts are individually gated, including Acquire and Release.
	t.test("N26 adapter deferral performs no store request", function()
		local f = Fixture.new(t, "NativeTemplate")
		local adapterModule = require(f.folder.DataStoreAdapter)
		local store = f.adapter.reviewStore local before = #store.calls
		local adapter = adapterModule.new("LOCAL_ONLY", "Never_", 120, {Store = store, Permit = function() return false end})
		expect.equal(adapter:Acquire(-1, "TEST", 1, 120), "Deferred")
		expect.equal(adapter:Release(-1, "TEST", 1), "Deferred") expect.equal(#store.calls, before)
	end)
	-- Checkpoint uses the native callback even when gameplay is clean.
	t.test("N27 clean checkpoint renews an idle writer lease", function()
		local f = Fixture.new(t, "NativeTemplate") local store = f.adapter.reviewStore
		store.Now = 1045 ok(f.service.Checkpoint(f.player))
		expect.equal(f.adapter:record(f.player.UserId).Writer.LeaseExpiresAt, 1165)
		expect.equal(f.service.Get(f.player).Revision, 0)
	end)
	-- Reconciliation of no pending income is a no-op and cannot grant currency.
	t.test("N28 income reconciliation cannot create a new grant", function()
		local f = SessionFixture.new(t, "Readiness0066") f:load()
		ok(f.service.AddIncome(f.player, 13)) ok(f.service.ReconcileIncome(f.player)) ok(f.service.ReconcileIncome(f.player))
		expect.equal(f.service.Get(f.player).Coins, 113) expect.equal(f.service.GetIncomeStatus(f.player).Sequence, 1)
	end)
	-- Historical malformed J06 must preserve its string and reject a hatch replay.
	t.test("N29 historical J06 unproven receipt remains quarantined", function()
		local f = SessionFixture.new(t, "Readiness0066") f:load() f:plan("legacy")
		ok(f.service.Mutate(f.player, function(data: any) data.Coins -= 10 data.Receipts.LEGACY = "saved-result" return true end))
		local invoked = false
		local success, reason = f.service.Mutate(f.player, function() invoked = true return true end, {Id = "LEGACY", Fingerprint = "HatchStarter:v1"})
		expect.falsy(success) expect.equal(reason, "ReceiptConflict") expect.falsy(invoked)
		expect.equal(f.service.Get(f.player).Receipts.LEGACY, "saved-result") expect.equal(f.service.Get(f.player).Coins, 90)
	end)
	-- P10 completion remains false until the held acquisition has been retired.
	t.test("N30 historical P10 completion waits for owned lease cleanup", function()
		local f = SessionFixture.new(t, "Readiness0066") f:plan("load", "Committed", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end) f.adapter:awaitEntered("load")
		local complete, _, status = f.service.Shutdown()
		expect.falsy(complete) expect.truthy(status.Accepted) expect.falsy(status.Completed)
		f.adapter:release("load") expect.falsy(f:await(job)) ok(f.service.AwaitShutdown(1))
		expect.equal(f.adapter.leases[f.player.UserId], nil)
	end)
	-- Actual service deferral leaves an unacknowledged batch for later reconciliation.
	t.test("N31 scheduled native batch survives budget deferral", function()
		local f = Fixture.new(t, "NativeTemplate") local now, admitted, queue = 0, false, {}
		local policy = fixture().Policy
		f.adapter.reviewStore.Permit = function() return admitted end
		local scheduler = Scheduler.new(f.service, {Now = function() return now end, Spawn = function(work: any) table.insert(queue, work) end}, policy)
		ok(scheduler:Track(f.player, 1)) now = 15 scheduler:Pump()
		local before = #f.adapter.reviewStore.calls table.remove(queue, 1)()
		expect.equal(#f.adapter.reviewStore.calls, before) expect.equal(f.service.Get(f.player).Coins, 100)
		expect.equal(scheduler:Status().Entries[1].BatchAmount, 15)
		admitted = true now = 17 scheduler:Pump() table.remove(queue, 1)()
		expect.equal(f.service.Get(f.player).Coins, 115) expect.equal(f.service.GetIncomeStatus(f.player).Sequence, 1)
		expect.equal(scheduler:Status().Entries[1].Pending, 2)
	end)
	-- A held actual credit permits new pending accrual without modifying its sequence.
	t.test("N32 scheduled income during held native shaped journal credit", function()
		local f = SessionFixture.new(t, "Readiness0066") f:load()
		local now = 0 local policy = fixture().Policy
		local scheduler = Scheduler.new(f.service, {Now = function() return now end, Spawn = task.spawn}, policy)
		ok(scheduler:Track(f.player, 1)) f:plan("credit", "Committed", true, "CreditIncome")
		now = 15 scheduler:Pump() f.adapter:awaitEntered("credit")
		now = 20 scheduler:Pump() expect.equal(scheduler:Status().Entries[1].Pending, 20)
		expect.equal(f.service.Get(f.player).Coins, 100) f.adapter:release("credit")
		local deadline = os.clock() + 1
		while scheduler:Status().ActiveWorkers > 0 do assert(os.clock() < deadline, "scheduled credit completion") task.wait() end
		expect.equal(f.service.Get(f.player).Coins, 115) expect.equal(scheduler:Status().Entries[1].Pending, 5)
	end)
	-- Sustained six-player load uses bounded requests while income remains conserved.
	t.test("N33 six native profiles budget gate conserves six minute income", function()
		local f = Fixture.new(t, "NativeTemplate") local store = f.adapter.reviewStore
		local now, queue = 0, {} local policy = fixture().Policy
		local gate = Budget.new({Now = function() return now end, ReadBudget = function() return 100 end,
			WriteBudget = function() return 100 end}, {RequestsPerMinute = 60, Burst = 2, Reserve = 10})
		store.Permit = function() return gate:TryAcquire() end
		local scheduler = Scheduler.new(f.service, {Now = function() return now end, Spawn = function(work: any) table.insert(queue, work) end}, policy)
		local players = {f.player}
		-- Load through the same gated adapter, with one virtual second per additional player.
		for index = 2, 6 do
			now = index local player = {UserId = f.player.UserId - index * 10000} ok(f.service.Load(player)) table.insert(players, player)
		end
		for _, player in players do ok(scheduler:Track(player, 1)) end
		local requestsBefore = #store.calls local started = now
		for second = 1, 360 do
			now = started + second store.Now = 1000 + now
			scheduler:Pump() while #queue > 0 do table.remove(queue, 1)() end
		end
		ok(scheduler:BeginShutdown())
		for second = 1, 28 do
			now += 1 store.Now = 1000 + now scheduler:Pump() while #queue > 0 do table.remove(queue, 1)() end
			if scheduler:Status().Completed then break end
		end
		expect.truthy(scheduler:Status().Completed)
		for _, player in players do
			local record = f.adapter:record(player.UserId)
			expect.equal(record.Coins, 460) expect.equal(record.IncomeLedger.Total, 360)
			expect.equal(record.IncomeLedger.Applied, 360) expect.truthy(record.Writer.Released)
		end
		expect.truthy(#store.calls - requestsBefore < 240)
		t.note(string.format("six profiles, 360 seconds, %d UpdateAsync calls including drain, %d admitted total", #store.calls - requestsBefore, gate.Admitted))
		store.Permit = nil
	end)
end
