--!strict
local Fixture = require(script.Parent.Parent.Fixture)
return function(t: any)
	local expect = t.expect
	local function fresh(options: any?): any return Fixture.new(t, nil, options) end
	local function assertOk(ok: boolean, err: string?) assert(ok, tostring(err)) end
	local function operation(id: string?): any return {Id = id or "debit-1", Fingerprint = "Starter100-NM001"} end
	local function fails(f: any)
		for index = 1, 4 do f.adapter:plan("fail" .. index, "Unavailable") end
	end
	local function mutation(f: any, delta: number, op: any?): ...any
		return f.service.Mutate(f.player, function(data: any) data.Coins += delta return true, nil, "result" end, op)
	end

	-- Acquire exceptions before side effects are retried without loading defaults twice.
	t.test("Acquire exception retries safely", function()
		local f = fresh({skipLoad = true, configure = function(adapter: any) adapter:plan("acquire-throw", "Throw", false, "Acquire") end})
		assertOk(f.service.Load(f.player))
		f:check(100, 100, 0)
		expect.truthy(f.adapter.byLabel["acquire-throw"].raised)
		expect.equal(f.adapter.nextStep, 0)
	end)

	-- Exhausted acquisition errors leave no loaded profile and allow another Load.
	t.test("Acquire exhausted exceptions permit a later Load", function()
		local f = fresh({skipLoad = true, configure = function(adapter: any)
			for index = 1, 4 do adapter:plan("acquire" .. index, "Throw", false, "Acquire") end
		end})
		local ok, err = f.service.Load(f.player)
		expect.falsy(ok)
		expect.equal(err, "Unavailable")
		expect.equal(f.service.Get(f.player), nil)
		assertOk(f.service.Load(f.player))
		f:check(100, 100, 0)
	end)

	-- A lease acquired before an exception is retried with the same session token.
	t.test("Acquire exception after lease acquisition reuses the session", function()
		local f = fresh({skipLoad = true, configure = function(adapter: any) adapter:plan("lease-throw", "ThrowAfterCommit", false, "Acquire") end})
		assertOk(f.service.Load(f.player))
		f:check(100, 100, 0)
		expect.equal(f.adapter:record(f.player.UserId).Writer.Generation, 1)
	end)

	-- Update exceptions can be confirmed absent and retried once.
	t.test("Update exception before side effect permits successful retry", function()
		local f = fresh()
		f.adapter:plan("throw", "Throw")
		f.adapter:plan("success", "Committed")
		assertOk(f:debit(operation()))
		f:check(0, 0, 1)
		expect.equal(f.adapter.nextStep, 2)
		expect.equal(f.adapter:record(f.player.UserId).Receipts["debit-1"].Revision, 1)
	end)

	-- An exception after Update's side effect is reconciled without replaying it.
	t.test("Update exception after commit applies exactly once", function()
		local f = fresh()
		f.adapter:plan("committed-throw", "ThrowAfterCommit")
		assertOk(f:debit(operation()))
		f:check(0, 0, 1)
		expect.equal(f.adapter.nextStep, 1)
		assertOk(f.service.Reconcile(f.player))
		f:check(0, 0, 1)
	end)

	-- A read exception retains the pending proposal until a later guarded read.
	t.test("Reconciliation acquire exception retains outcome and income", function()
		local f = fresh({configure = function(adapter: any)
			adapter:plan("initial-load", "Committed", false, "Acquire")
			adapter:plan("read-throw", "Throw", false, "Acquire")
		end})
		f.adapter:plan("unknown", "UnknownCommitted")
		local ok, err = f:debit(operation())
		expect.falsy(ok)
		expect.equal(err, "Unknown")
		expect.equal(f.service.Get(f.player).Coins, 100)
		expect.equal(f.adapter:record(f.player.UserId).Coins, 0)
		f.service.AddIncome(f.player, 7)
		local resolved, reason, outcome = f.service.Reconcile(f.player)
		assertOk(resolved, reason)
		expect.equal(outcome, "Committed")
		f:check(7, 0, 1)
		f.adapter:plan("income", "Committed")
		assertOk(f.service.Flush(f.player))
		f:check(7, 7, 2)
	end)

	-- Release errors retain a closing profile whose queue can be acquired again.
	t.test("Release exception permits idempotent Close retry", function()
		local f = fresh()
		f.adapter:plan("release-throw", "Throw", false, "Release")
		local ok, err = f.service.Close(f.player)
		expect.falsy(ok)
		expect.equal(err, "Unknown")
		expect.truthy(f.service.Get(f.player))
		assertOk(f.service.Close(f.player))
		expect.equal(f.service.Get(f.player), nil)
		expect.equal(f.adapter.nextStep, 0)
	end)

	-- A release that finished before throwing also tolerates a repeated Close.
	t.test("Release exception after side effect is safely repeatable", function()
		local f = fresh()
		f.adapter:plan("release-after", "ThrowAfterCommit", false, "Release")
		local ok, err = f.service.Close(f.player)
		expect.falsy(ok)
		expect.equal(err, "Unknown")
		expect.equal(f.adapter.leases[f.player.UserId], nil)
		assertOk(f.service.Close(f.player))
		expect.equal(f.service.Get(f.player), nil)
	end)

	-- Close retries retain income and never save the same checkpoint twice.
	t.test("Close retry after failed final Flush retains earnings", function()
		local f = fresh()
		f.service.AddIncome(f.player, 10)
		fails(f)
		local ok, err = f.service.Close(f.player)
		expect.falsy(ok)
		expect.equal(err, "Unavailable")
		f:check(110, 100, 0)
		expect.falsy(f.service.AddIncome(f.player, 1))
		f.adapter:plan("retry", "Committed")
		assertOk(f.service.Close(f.player))
		expect.equal(f.adapter:record(f.player.UserId).Coins, 110)
		expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
		assertOk(f.service.Close(f.player))
	end)

	-- A throwing transform cannot expose its partially staged debit and grant.
	t.test("Transform exception discards partial changes and releases queue", function()
		local f = fresh()
		local ok, err = f.service.Mutate(f.player, function(data: any)
			data.Coins = 0
			data.Creatures.PARTIAL = {SpeciesId = "NM001", Bound = false}
			data.Receipts.PARTIAL = "partial"
			error("intentional transform fault")
		end)
		expect.falsy(ok)
		expect.equal(err, "InternalError")
		f:check(100, 100, 0)
		expect.equal(f.service.Get(f.player).Creatures.PARTIAL, nil)
		expect.equal(f.service.Get(f.player).Receipts.PARTIAL, nil)
		f.adapter:plan("next", "Committed")
		assertOk(f:debit())
		f:check(0, 0, 1)
	end)

	-- A rejected transform also leaves its staged fields unobservable.
	t.test("Rejected mutation leaves no partial receipt or debit", function()
		local f = fresh()
		local ok, err = f.service.Mutate(f.player, function(data: any)
			data.Coins -= 100 data.Receipts.PARTIAL = "partial" return false, "Rejected", nil
		end)
		expect.falsy(ok)
		expect.equal(err, "Rejected")
		f:check(100, 100, 0)
		expect.equal(f.adapter.nextStep, 0)
		f.adapter:plan("next", "Committed")
		assertOk(f:debit())
	end)

	-- Replaying an operation resolves its pending committed revision before looking up the receipt.
	t.test("Pending ambiguous transaction replay and repeated reconciliation are idempotent", function()
		local f = fresh()
		local calls = 0
		local function transform(data: any): ...any calls += 1 data.Coins -= 10 return true, nil, "stable-result" end
		local op = operation("spend-10")
		f.adapter:plan("unknown", "UnknownCommittedUnreadable")
		local ok, err = f.service.Mutate(f.player, transform, op)
		expect.falsy(ok)
		expect.equal(err, "Unknown")
		f.service.AddIncome(f.player, 5)
		local replay, replayError, result = f.service.Mutate(f.player, transform, op)
		assertOk(replay, replayError)
		expect.equal(result, "stable-result")
		expect.equal(calls, 1)
		f:check(95, 90, 1)
		for _ = 1, 3 do
			local reconciled, reason, outcome = f.service.Reconcile(f.player)
			assertOk(reconciled, reason)
			expect.equal(outcome, "Idle")
		end
		f:check(95, 90, 1)
		expect.equal(f.adapter.nextStep, 1)
		f.adapter:plan("income", "Committed")
		assertOk(f.service.Flush(f.player))
		f:check(95, 95, 2)
	end)

	-- A receipt remains replayable after a later revision without running the transform again.
	t.test("Receipt replay after later revision does not debit or grant twice", function()
		local f = fresh()
		local op = operation()
		f.adapter:plan("first", "Committed")
		assertOk(f:debit(op))
		f.service.AddIncome(f.player, 20)
		f.adapter:plan("income", "Committed")
		assertOk(f.service.Flush(f.player))
		local ok, err, result = f:debit(op)
		assertOk(ok, err)
		expect.equal(result, "TEST_ONLY_NM001")
		f:check(20, 20, 2)
		expect.equal(f.adapter.nextStep, 2)
		expect.equal(f.adapter:record(f.player.UserId).Receipts[op.Id].Revision, 1)
		local count = 0 for _ in pairs(f.service.Get(f.player).Creatures) do count += 1 end
		expect.equal(count, 1)
	end)

	-- Reusing an operation ID for a different request cannot borrow its receipt.
	t.test("Receipt fingerprint mismatch rejects transaction reuse", function()
		local f = fresh()
		f.adapter:plan("first", "Committed")
		assertOk(f:debit(operation()))
		local ok, err = f:debit({Id = "debit-1", Fingerprint = "different-request"})
		expect.falsy(ok)
		expect.equal(err, "ReceiptConflict")
		f:check(0, 0, 1)
		expect.equal(f.adapter.nextStep, 1)
	end)

	-- Later transforms cannot rewrite an acknowledged transaction receipt.
	t.test("Committed receipt cannot be mutated by a later transaction", function()
		local f = fresh()
		f.adapter:plan("first", "Committed")
		assertOk(f:debit(operation()))
		local ok, err = f.service.Mutate(f.player, function(data: any)
			data.Receipts["debit-1"].Result = "changed" data.Coins += 1 return true, nil, nil
		end)
		expect.falsy(ok)
		expect.equal(err, "ReceiptConflict")
		f:check(0, 0, 1)
		f.adapter:plan("next", "Committed")
		assertOk(mutation(f, 1))
		f:check(1, 1, 2)
		expect.equal(f.adapter:record(f.player.UserId).Receipts["debit-1"].Result, "TEST_ONLY_NM001")
	end)

	-- Concurrent copies of one stable operation commit exactly one revision.
	t.test("Concurrent replayed transaction shares one committed receipt", function()
		local f = fresh()
		local op = operation()
		f.adapter:plan("first", "Committed", true)
		local first = f:start("first debit", function() return f:debit(op) end)
		f.adapter:awaitEntered("first")
		local second = f:start("replayed debit", function() return f:debit(op) end)
		expect.falsy(second.done)
		f.adapter:release("first")
		local firstOk, firstError, firstId = f:await(first)
		local secondOk, secondError, secondId = f:await(second)
		assertOk(firstOk, firstError) assertOk(secondOk, secondError)
		expect.equal(firstId, secondId)
		f:check(0, 0, 1)
		expect.equal(f.adapter.nextStep, 1)
	end)

	-- The second queued Flush rechecks dirty state and avoids a redundant revision.
	t.test("Concurrent Flush calls checkpoint one dirty snapshot once", function()
		local f = fresh()
		f.service.AddIncome(f.player, 10)
		f.adapter:plan("first", "Committed", true)
		local first = f:start("first flush", function() return f.service.Flush(f.player) end)
		f.adapter:awaitEntered("first")
		local second = f:start("second flush", function() return f.service.Flush(f.player) end)
		f.adapter:release("first")
		assertOk(f:await(first)) assertOk(f:await(second))
		f:check(110, 110, 1)
		expect.equal(f.adapter.nextStep, 1)
	end)

	-- Income added during the final failed attempt survives a subsequent discrete mutation.
	t.test("Failed Flush last retry preserves all income for next mutation", function()
		local f = fresh()
		f.service.AddIncome(f.player, 10)
		for index = 1, 4 do f.adapter:plan("failure" .. index, "Unavailable", index == 4) end
		local job = f:start("failed flush", function() return f.service.Flush(f.player) end)
		f.adapter:awaitEntered("failure4")
		f.service.AddIncome(f.player, 3)
		f.adapter:release("failure4")
		local ok, err = f:await(job)
		expect.falsy(ok) expect.equal(err, "Unavailable")
		f:check(113, 100, 0)
		f.adapter:plan("next", "Committed")
		assertOk(mutation(f, 1))
		f:check(114, 114, 1)
		assertOk(f.service.Flush(f.player))
		expect.equal(f.adapter.nextStep, 5)
	end)

	-- Multiple ambiguous revisions preserve the sum of every separately earned coin.
	t.test("Successive ambiguous revisions conserve concurrent income", function()
		local f = fresh()
		for index = 1, 3 do
			local label = "revision" .. index
			f.adapter:plan(label, "UnknownCommitted", true)
			local job = f:start(label, function() return mutation(f, -10, operation(label)) end)
			f.adapter:awaitEntered(label)
			f.service.AddIncome(f.player, index)
			f.adapter:release(label)
			assertOk(f:await(job))
			expect.equal(f.service.Get(f.player).Revision, index)
			expect.equal(f.adapter.byLabel[label].expectedRevision, index - 1)
		end
		f:check(76, 73, 3)
		f.adapter:plan("income", "Committed")
		assertOk(f.service.Flush(f.player))
		f:check(76, 76, 4)
	end)

	-- A definite failure stores neither its grant nor its idempotency receipt.
	t.test("Failed transaction has no partial receipt and later retry succeeds", function()
		local f = fresh()
		fails(f)
		local op = operation()
		local ok, err = f:debit(op)
		expect.falsy(ok) expect.equal(err, "Unavailable")
		f:check(100, 100, 0)
		expect.equal(f.adapter:record(f.player.UserId).Receipts[op.Id], nil)
		expect.equal(next(f.adapter:record(f.player.UserId).Creatures), nil)
		f.adapter:plan("retry", "Committed")
		assertOk(f:debit(op))
		f:check(0, 0, 1)
		expect.equal(f.adapter:record(f.player.UserId).Receipts[op.Id].Revision, 1)
	end)

	-- Reset cannot invalidate a leased session and rejects handles from its old generation.
	t.test("Reset after Close fences stale barrier handles", function()
		local f = fresh()
		local handle = f.adapter:plan("old", "Committed")
		assertOk(f:debit())
		local reset, err = f.adapter:reset()
		expect.falsy(reset) expect.equal(err, "Busy")
		assertOk(f.service.Close(f.player))
		assertOk(f.adapter:reset())
		local oldRelease = pcall(function() f.adapter:release(handle) end)
		expect.falsy(oldRelease)
		assertOk(f.service.Load(f.player))
		f.adapter:plan("new", "Committed")
		assertOk(f:debit())
		f:check(0, 0, 1)
	end)

	-- Repeated unresolved reads preserve the pending descriptor and do not reissue Update.
	t.test("Repeated unresolved reconciliation eventually applies only one revision", function()
		local f = fresh()
		f.adapter:plan("unknown", "UnknownCommitted")
		f.adapter.unavailableReads = 3
		local ok, err = f:debit(operation())
		expect.falsy(ok) expect.equal(err, "Unknown")
		f.service.AddIncome(f.player, 6)
		for _ = 1, 2 do
			local ready, reason = f.service.Reconcile(f.player)
			expect.falsy(ready) expect.equal(reason, "Unknown")
			expect.equal(f.service.Get(f.player).Revision, 0)
		end
		assertOk(f.service.Reconcile(f.player))
		f:check(6, 0, 1)
		assertOk(f:debit(operation()))
		expect.equal(f.adapter.nextStep, 1)
		f.adapter:plan("income", "Committed")
		assertOk(f.service.Flush(f.player))
		f:check(6, 6, 2)
	end)

	-- A bounded queue waiter does not clear the active owner's lock.
	t.test("Busy queue waiter leaves owner intact and later work succeeds", function()
		local f = fresh()
		f.adapter:plan("first", "Committed", true)
		local first = f:start("held mutation", function() return mutation(f, -10) end)
		f.adapter:awaitEntered("first")
		local ok, err = mutation(f, -10)
		expect.falsy(ok) expect.equal(err, "Busy")
		expect.falsy(first.done)
		f.adapter:release("first")
		assertOk(f:await(first))
		f.adapter:plan("next", "Committed")
		assertOk(mutation(f, -10))
		f:check(80, 80, 2)
	end)

	-- Nested mutation is rejected before waiting for its own queue ownership.
	t.test("Reentrant mutation rejects safely without queue corruption", function()
		local f = fresh()
		local ok, err = f.service.Mutate(f.player, function(_data: any)
			local nested, reason = mutation(f, -10)
			expect.falsy(nested) expect.equal(reason, "ReentrantMutation")
			return false, "Rejected", nil
		end)
		expect.falsy(ok) expect.equal(err, "Rejected")
		f.adapter:plan("next", "Committed")
		assertOk(f:debit())
		f:check(0, 0, 1)
	end)

	-- The income boundary is the cloned transaction snapshot, before a yielding transform.
	t.test("Income during transaction staging remains pending after commit", function()
		local f = fresh()
		local barrier = {entered = false, released = false}
		f.adapter:plan("commit", "Committed")
		local job = f:start("staging", function()
			return f.service.Mutate(f.player, function(data: any)
				data.Coins -= 10
				barrier.entered = true
				local deadline = os.clock() + 2
				while not barrier.released do assert(os.clock() < deadline, "staging barrier deadline") task.wait() end
				return true, nil, nil
			end)
		end)
		local deadline = os.clock() + 2
		while not barrier.entered do assert(os.clock() < deadline, "staging entry deadline") task.wait() end
		f.service.AddIncome(f.player, 7)
		barrier.released = true
		assertOk(f:await(job))
		f:check(97, 90, 1)
		f.adapter:plan("income", "Committed")
		assertOk(f.service.Flush(f.player))
		f:check(97, 97, 2)
	end)

	-- Receipt lookup also remains idempotent after a mock session closes and reloads.
	t.test("Receipt replay survives Close and Load in the mock session", function()
		local f = fresh()
		local op = operation()
		f.adapter:plan("first", "Committed")
		assertOk(f:debit(op))
		assertOk(f.service.Close(f.player))
		assertOk(f.service.Load(f.player))
		assertOk(f:debit(op))
		f:check(0, 0, 1)
		expect.equal(f.adapter:record(f.player.UserId).Writer.Generation, 2)
		expect.equal(f.adapter.nextStep, 1)
	end)

	-- Normalizing Writer never bypasses the independent token/generation fence.
	t.test("Reconciliation rejects matching gameplay with a foreign Writer", function()
		local f = fresh()
		local op = operation()
		f.adapter:plan("unknown", "UnknownCommittedUnreadable")
		local ok, err = f:debit(op)
		expect.falsy(ok) expect.equal(err, "Unknown")
		local stored = f.adapter.records[f.player.UserId]
		local token = stored.Writer.Token
		stored.Writer.Token = "FOREIGN_TEST_WRITER"
		local ready, reason = f.service.Reconcile(f.player)
		expect.falsy(ready) expect.equal(reason, "Conflict")
		local nextOk, nextError = mutation(f, 1)
		expect.falsy(nextOk) expect.equal(nextError, "Conflict")
		expect.equal(f.adapter.nextStep, 1)
		expect.equal(f.service.Get(f.player).Revision, 0)
		stored.Writer.Token = token
		assertOk(f.service.Reconcile(f.player))
		assertOk(f:debit(op))
		f.adapter:plan("next", "Committed")
		assertOk(mutation(f, 1))
		f:check(1, 1, 2)
	end)

	-- Capacity rejection cannot mutate currency and does not prevent a receipt replay.
	t.test("Receipt capacity rejects a new operation while replay remains valid", function()
		local f = fresh()
		local op = operation("capacity")
		local function transform(data: any): ...any
			for index = 1, 63 do data.Receipts["legacy" .. index] = "legacy" end
			data.Coins -= 10
			return true, nil, "saved"
		end
		f.adapter:plan("first", "Committed")
		assertOk(f.service.Mutate(f.player, transform, op))
		assertOk(f.service.Mutate(f.player, transform, op))
		local ok, err = mutation(f, -10, operation("overflow"))
		expect.falsy(ok) expect.equal(err, "ReceiptLimit")
		f:check(90, 90, 1)
		expect.equal(f.adapter.nextStep, 1)
	end)

	-- An exhausted series of ambiguous lease acquisitions preserves the identity for retry.
	t.test("Exhausted Acquire exceptions after side effects retain lease identity", function()
		local f = fresh({skipLoad = true, configure = function(adapter: any)
			for index = 1, 4 do adapter:plan("lease" .. index, "ThrowAfterCommit", false, "Acquire") end
		end})
		local ok, err = f.service.Load(f.player)
		expect.falsy(ok) expect.equal(err, "Unavailable")
		expect.equal(f.service.Get(f.player), nil)
		assertOk(f.service.Load(f.player))
		f:check(100, 100, 0)
		expect.equal(f.adapter:record(f.player.UserId).Writer.Generation, 1)
	end)
end
