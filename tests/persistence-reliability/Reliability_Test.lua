--!strict
-- Targeted 006.4 cases for lifecycle, queue and adapter recovery.
local SessionFixture = require(script.Parent.Parent.SessionFixture)
local Fixture = require(script.Parent.Parent.Fixture)
return function(t: any)
	local expect = t.expect
	local function ok(value: boolean, err: string?) assert(value, tostring(err)) end
	local function fresh(): any
		local f = SessionFixture.new(t, "Reliability0064")
		f:load()
		return f
	end

	-- One confirmed debit changes live and stored balance once.
	t.test("R01 successful debit persists exactly once", function()
		local f = fresh()
		f:plan("debit", "Committed")
		ok(f.service.Mutate(f.player, function(data: any) data.Coins -= 100 return true, nil, "debit" end))
		expect.equal(f.service.Get(f.player).Coins, 0)
		expect.equal(f.adapter:record(f.player.UserId).Coins, 0)
		expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
	end)

	-- Post-snapshot income survives a yielding mutation.
	t.test("R02 income during yielding commit remains live and flushable", function()
		local f = fresh()
		f:plan("debit", "Committed", true)
		local job = f:start("debit", function() return f.service.Mutate(f.player, function(data: any) data.Coins -= 10 return true end) end)
		f.adapter:awaitEntered("debit")
		ok(f.service.AddIncome(f.player, 7))
		f.adapter:release("debit")
		ok(f:await(job))
		expect.equal(f.service.Get(f.player).Coins, 97)
		f:plan("income", "Committed")
		ok(f.service.Flush(f.player))
		expect.equal(f.adapter:record(f.player.UserId).Coins, 97)
	end)

	-- Failed checkpoints preserve earnings for a later write.
	t.test("R03 failed Flush retains all income for retry", function()
		local f = fresh()
		ok(f.service.AddIncome(f.player, 13))
		f:failWrites("fail")
		expect.falsy(f.service.Flush(f.player))
		expect.equal(f.service.Get(f.player).Coins, 113)
		f:plan("retry", "Committed")
		ok(f.service.Flush(f.player))
		expect.equal(f.adapter:record(f.player.UserId).Coins, 113)
	end)

	-- Clean Flush calls cannot issue another revision.
	t.test("R04 repeated Flush does not create a duplicate revision", function()
		local f = fresh()
		ok(f.service.AddIncome(f.player, 4)) f:plan("first", "Committed")
		ok(f.service.Flush(f.player)) ok(f.service.Flush(f.player))
		expect.equal(f.service.Get(f.player).Revision, 1)
		expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
	end)

	-- Transform failure cannot retain queue ownership.
	t.test("R05 transform exception releases queue for a later mutation", function()
		local f = fresh()
		local raised = pcall(function() f.service.Mutate(f.player, function() error("transform fault") end) end)
		expect.truthy(raised)
		f:plan("later", "Committed")
		ok(f.service.Mutate(f.player, function(data: any) data.Coins -= 1 return true end))
		expect.equal(f.service.Get(f.player).Coins, 99)
	end)

	-- Exhausted adapter exceptions leave the queue usable.
	t.test("R06 adapter exception releases queue for a later mutation", function()
		local f = fresh()
		f:plan("fault", "Throw")
		for index = 2, 4 do f:plan("fault" .. index, "Throw") end
		local success = f.service.Mutate(f.player, function(data: any) data.Coins -= 1 return true end)
		expect.falsy(success)
		f:plan("later", "Committed")
		ok(f.service.Mutate(f.player, function(data: any) data.Coins -= 1 return true end))
		expect.equal(f.service.Get(f.player).Coins, 99)
	end)

	-- Incomplete acquisitions keep shutdown pending until cleanup finishes.
	t.test("R07 shutdown fences a pending acquisition", function()
		local f = SessionFixture.new(t, "Reliability0064")
		f:plan("load", "Committed", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("load")
		local shutdown, shutdownError = f.service.Shutdown()
		expect.falsy(shutdown) expect.equal(shutdownError, "PendingLoads")
		f.adapter:release("load")
		local loaded, errorMessage = f:await(job)
		expect.falsy(loaded)
		expect.equal(errorMessage, "Closing")
		expect.equal(f.service.Get(f.player), nil)
		expect.equal(f.adapter.leases[f.player.UserId], nil)
		ok(f.service.Shutdown())
	end)

	-- Checkpoint callbacks preserve key associations.
	t.test("R08 native adapter preserves user IDs and metadata", function()
		local f = Fixture.new(t, "NativeTemplate")
		local key = "Review_" .. tostring(f.player.UserId)
		f.adapter.reviewStore.users[key] = {12345}
		f.adapter.reviewStore.metadata[key] = {ReviewMarker = "keep"}
		ok(f.service.AddIncome(f.player, 1)) ok(f.service.Flush(f.player))
		expect.equal(#f.adapter.reviewStore.users[key], 1)
		expect.equal(f.adapter.reviewStore.metadata[key].ReviewMarker, "keep")
	end)

	-- Each acquisition is fenced even when a second Load targets the same player.
	t.test("R09 duplicate Load returns Loading while first acquisition is held", function()
		local f = SessionFixture.new(t, "Reliability0064")
		f:plan("load", "Committed", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("load")
		local loaded, err = f.service.Load(f.player)
		expect.falsy(loaded) expect.equal(err, "Loading")
		f.adapter:release("load") ok(f:await(job))
	end)

	-- Departure cancels installation and owns cleanup after Acquire returns.
	t.test("R10 Close during Load reports pending and prevents publication", function()
		local f = SessionFixture.new(t, "Reliability0064")
		f:plan("load", "Committed", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("load")
		local closed, err = f.service.Close(f.player)
		expect.falsy(closed) expect.equal(err, "PendingLoad")
		f.adapter:release("load") expect.falsy(f:await(job))
		expect.equal(f.service.Get(f.player), nil)
		expect.equal(f.adapter.leases[f.player.UserId], nil)
		ok(f.service.Close(f.player))
	end)

	-- A failed cancellation Release remains tracked for an explicit retry.
	t.test("R11 failed pending-load cleanup survives repeated shutdown", function()
		local f = SessionFixture.new(t, "Reliability0064")
		f:plan("load", "Committed", true, "Acquire")
		f:plan("cleanup", "Unavailable", false, "Release")
		local job = f:start("load", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("load") expect.falsy(f.service.Shutdown())
		f.adapter:release("load") expect.falsy(f:await(job))
		expect.truthy(f.adapter.leases[f.player.UserId])
		ok(f.service.Shutdown())
		expect.equal(f.adapter.leases[f.player.UserId], nil)
		ok(f.service.Shutdown())
	end)

	-- Shutdown drains a mutation before releasing its lease.
	t.test("R12 shutdown during a write preserves committed debit and income", function()
		local f = fresh()
		f:plan("write", "Committed", true)
		local write = f:start("write", function() return f.service.Mutate(f.player, function(data: any) data.Coins -= 10 return true end) end)
		f.adapter:awaitEntered("write") ok(f.service.AddIncome(f.player, 7))
		f:plan("final", "Committed")
		local shutdown = f:start("shutdown", f.service.Shutdown)
		expect.falsy(shutdown.done)
		expect.falsy(f.service.AddIncome(f.player, 1))
		f.adapter:release("write") ok(f:await(write)) ok(f:await(shutdown))
		expect.equal(f.adapter:record(f.player.UserId).Coins, 97)
		expect.equal(f.adapter.leases[f.player.UserId], nil)
	end)

	-- Failed shutdown writes retain state and ownership until a successful retry.
	t.test("R13 failed shutdown save retries without losing earnings", function()
		local f = fresh()
		ok(f.service.AddIncome(f.player, 9)) f:failWrites("save")
		expect.falsy(f.service.Shutdown())
		expect.equal(f.service.Get(f.player).Coins, 109)
		expect.truthy(f.adapter.leases[f.player.UserId])
		f:plan("retry", "Committed") ok(f.service.Shutdown())
		expect.equal(f.adapter:record(f.player.UserId).Coins, 109)
		ok(f.service.Shutdown())
	end)

	-- Separate keys can finish acquisition independently during shutdown.
	t.test("R14 shutdown tracks multiple held acquisitions", function()
		local f = SessionFixture.new(t, "Reliability0064")
		local second = {UserId = f.player.UserId - 100000}
		f:plan("one", "Committed", true, "Acquire") f:plan("two", "Committed", true, "Acquire")
		local one = f:start("one", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("one")
		local two = f:start("two", function() return f.service.Load(second) end)
		f.adapter:awaitEntered("two") expect.falsy(f.service.Shutdown())
		f.adapter:release("two") expect.falsy(f:await(two)) expect.falsy(f.service.Shutdown())
		f.adapter:release("one") expect.falsy(f:await(one)) ok(f.service.Shutdown())
		expect.equal(next(f.adapter.leases), nil)
	end)

	-- Exceptions after lease acquisition are also fenced by shutdown.
	t.test("R15 shutdown cleans up ambiguous acquisition side effect", function()
		local f = SessionFixture.new(t, "Reliability0064")
		f:plan("load", "ThrowAfterCommit", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("load") expect.falsy(f.service.Shutdown())
		f.adapter:release("load") expect.falsy(f:await(job))
		expect.equal(f.service.Get(f.player), nil)
		expect.equal(f.adapter.leases[f.player.UserId], nil)
		ok(f.service.Shutdown())
	end)

	local function native(): any
		local f = Fixture.new(t, "NativeTemplate")
		f.store = f.adapter.reviewStore
		f.key = "Review_" .. tostring(f.player.UserId)
		return f
	end
	-- A replayed UpdateAsync callback must increment revision only once.
	t.test("R16 callback replay commits one debit and one revision", function()
		local f = native() f.store.replayNext = true
		ok(f:debit())
		expect.equal(f.adapter:record(f.player.UserId).Coins, 0)
		expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
		expect.equal(f.store.calls[#f.store.calls].callbacks, 2)
	end)
	-- A replay on a changed revision cancels instead of overwriting.
	t.test("R17 callback replay observes a revision conflict", function()
		local f = native() f.store.replayNext = true
		f.store.beforeReplay = function(store: any, key: string) store.records[key].Revision = 1 store.records[key].Coins = 130 end
		local success, err = f:debit()
		expect.falsy(success) expect.equal(err, "Conflict")
		expect.equal(f.adapter:record(f.player.UserId).Coins, 130)
		f.abandoned = true
	end)
	-- A committed write with a lost response is reconciled without cached reads.
	t.test("R18 native ambiguous update reconciles after a prior revision", function()
		local f = native()
		ok(f.service.AddIncome(f.player, 10)) ok(f.service.Flush(f.player))
		f.store.throwAfterNext = true ok(f:debit())
		expect.equal(f.service.Get(f.player).Coins, 10)
		expect.equal(f.service.Get(f.player).Revision, 2)
		ok(f.service.Reconcile(f.player)) ok(f.service.Reconcile(f.player))
		expect.equal(f.adapter:record(f.player.UserId).Revision, 2)
	end)
	-- No side effect before an exception allows a guarded retry.
	t.test("R19 native exception before update permits subsequent success", function()
		local f = native() f.store.throwBeforeNext = true
		ok(f:debit()) expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
	end)
	-- Release tombstones are retry-safe and cannot be used to write.
	t.test("R20 release retry succeeds and released Update is rejected", function()
		local f = native() local old = f.adapter:record(f.player.UserId)
		local token, generation = old.Writer.Token, old.Writer.Generation
		expect.equal(f.adapter:Release(f.player.UserId, token, generation), "Committed")
		expect.equal(f.adapter:Release(f.player.UserId, token, generation), "Committed")
		expect.equal(f.adapter:Update(f.player.UserId, token, generation, 0, old), "Conflict")
		expect.equal(f.adapter:Acquire(f.player.UserId, token, generation, 120), "Conflict")
	end)
	-- An expired token loses authority after another server takes ownership.
	t.test("R21 expired writer is fenced by fresh token generation one", function()
		local f = native() local old = f.adapter:record(f.player.UserId)
		f.store.Now += 121
		expect.equal(f.adapter:Update(f.player.UserId, old.Writer.Token, 1, 0, old), "Conflict")
		expect.equal(f.adapter:Acquire(f.player.UserId, "FRESH_TEST_TOKEN", 1, 120), "Committed")
		expect.equal(f.adapter:Acquire(f.player.UserId, old.Writer.Token, 1, 120), "Conflict")
		expect.equal(f.adapter:Release(f.player.UserId, old.Writer.Token, 1), "Conflict")
		f.abandoned = true
	end)
	-- Existing root ownership fields migrate without changing gameplay state.
	t.test("R22 released legacy envelope migrates without gameplay loss", function()
		local f = native() local record = f.store.records[f.key]
		record.Writer = nil record.LeaseToken = "LEGACY_TEST_TOKEN" record.Generation = 30 record.LeaseExpiresAt = 0
		record.Coins, record.Revision = 337, 12 record.Receipts.OLD = "kept"
		local status, data = f.adapter:Acquire(f.player.UserId, "FRESH_TEST_TOKEN", 1, 120)
		expect.equal(status, "Committed") expect.equal(data.Coins, 337) expect.equal(data.Revision, 12)
		expect.equal(data.Receipts.OLD, "kept") expect.equal(data.LeaseToken, nil)
		f.abandoned = true
	end)
	-- Every successful callback preserves associated data across the lifecycle.
	t.test("R23 Update and Release retain metadata through response loss", function()
		local f = native() f.store.users[f.key] = {12345} f.store.metadata[f.key] = {keep = true}
		ok(f.service.AddIncome(f.player, 1)) ok(f.service.Flush(f.player))
		f.store.throwAfterNext = true expect.falsy(f.service.Close(f.player)) ok(f.service.Close(f.player))
		expect.equal(f.store.users[f.key][1], 12345) expect.equal(f.store.metadata[f.key].keep, true)
	end)
	-- An operation fingerprint conflict never invokes the supplied transform.
	t.test("R24 native receipt replay after later write remains idempotent", function()
		local f = native() local operation = {Id = "NATIVE_RECEIPT", Fingerprint = "debit100:v1"}
		ok(f:debit(operation)) ok(f.service.AddIncome(f.player, 7)) ok(f.service.Flush(f.player))
		local called = false
		local success, err, result = f.service.Mutate(f.player, function() called = true return false end, operation)
		ok(success, err) expect.falsy(called) expect.equal(result, "TEST_ONLY_NM001")
		expect.equal(f.service.Get(f.player).Coins, 7) expect.equal(f.service.Get(f.player).Revision, 2)
	end)
	-- Legacy strings cannot authenticate arbitrary new structured operations.
	t.test("R25 unproven legacy receipt fingerprint fails closed", function()
		local f = native()
		ok(f.service.Mutate(f.player, function(data: any) data.Receipts.LEGACY = "saved-result" return true end))
		local called = false
		local success, err = f.service.Mutate(f.player, function() called = true return true end,
			{Id = "LEGACY", Fingerprint = "different-purchase"})
		expect.falsy(success) expect.equal(err, "ReceiptConflict") expect.falsy(called)
	end)
end
