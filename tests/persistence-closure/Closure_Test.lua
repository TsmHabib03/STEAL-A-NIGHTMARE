--!strict
local SessionFixture = require(script.Parent.Parent.SessionFixture)
local Fixture = require(script.Parent.Parent.Fixture)
return function(t: any)
	local expect = t.expect
	local function ok(value: boolean, reason: string?) assert(value, tostring(reason)) end
	local function fresh(): any local f = SessionFixture.new(t, "Closure0065") f:load() return f end
	local function native(): any local f = Fixture.new(t, "NativeTemplate") f.store = f.adapter.reviewStore return f end
	local function reload(f: any): any f:handoff() return f:load(f:session()) end
	local function effective(f: any): number
		local record = f.adapter:record(f.player.UserId)
		local ledger = record.IncomeLedger
		return record.Coins + (if ledger then ledger.Total - ledger.Applied else 0)
	end
	local function legacy(f: any)
		f:plan("hatch")
		ok(f.service.Mutate(f.player, function(data: any)
			data.Coins -= 100 data.StarterEggAvailable = false data.StarterHatched = true
			data.Creatures.HATCHED = {SpeciesId = "NM001", Bound = true}
			data.Receipts.LEGACY = "HATCHED" return true, nil, "HATCHED"
		end))
	end
	local function replay(f: any)
		local invoked = false
		local success, reason, result = f.service.Mutate(f.player, function() invoked = true return false end,
			{Id = "LEGACY", Fingerprint = "HatchStarter:v1"})
		ok(success, reason) expect.falsy(invoked) expect.equal(result, "HATCHED")
	end
	-- Acknowledged income survives loss of the service without Flush.
	t.test("C01 acknowledged income reloads without Flush", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 13))
		expect.equal(effective(f), 113) expect.equal(reload(f).Coins, 113)
	end)
	-- No live credit or acknowledgement precedes durable storage.
	t.test("C02 income acknowledgement follows its storage barrier", function()
		local f = fresh() f:plan("income", "Committed", true, "CreditIncome")
		local job = f:start("income", function() return f.service.AddIncome(f.player, 13) end)
		f.adapter:awaitEntered("income") expect.falsy(job.done)
		expect.equal(effective(f), 100) expect.equal(f.service.Get(f.player).Coins, 100)
		f.adapter:release("income") ok(f:await(job)) expect.equal(reload(f).Coins, 113)
	end)
	-- Definite absence permits retrying the same journal sequence.
	t.test("C03 uncommitted income response retries once", function()
		local f = fresh() f:plan("income", "UnknownNotCommitted", false, "CreditIncome")
		ok(f.service.AddIncome(f.player, 13)) expect.equal(effective(f), 113)
		expect.equal(f.adapter:record(f.player.UserId).IncomeLedger.Sequence, 1)
	end)
	-- A thrown response cannot cause the durable event to be credited twice.
	t.test("C04 income response lost after commit reconciles once", function()
		local f = fresh() f:plan("income", "ThrowAfterCommit", false, "CreditIncome")
		ok(f.service.AddIncome(f.player, 13)) expect.equal(effective(f), 113)
		expect.equal(reload(f).Coins, 113)
	end)
	-- An unavailable reconciliation read leaves the same sequence retryable.
	t.test("C05 unreadable committed income retries idempotently", function()
		local f = fresh() f:plan("income", "UnknownCommittedUnreadable", false, "CreditIncome")
		ok(f.service.AddIncome(f.player, 13)) expect.equal(effective(f), 113)
		expect.equal(f.adapter:record(f.player.UserId).IncomeLedger.Total, 13)
	end)
	-- Journal data remains independent of a gameplay snapshot already in flight.
	t.test("C06 income during held commit survives reload", function()
		local f = fresh() f:plan("debit", "Committed", true)
		local job = f:start("debit", function() return f.service.Mutate(f.player, function(data: any) data.Coins -= 10 return true end) end)
		f.adapter:awaitEntered("debit") ok(f.service.AddIncome(f.player, 13))
		f.adapter:release("debit") ok(f:await(job))
		expect.equal(effective(f), 103) expect.equal(reload(f).Coins, 103)
	end)
	-- An earlier Flush cannot mark later earnings as already included.
	t.test("C07 yielding Flush applies only its income watermark", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 5)) f:plan("flush", "Committed", true)
		local job = f:start("flush", function() return f.service.Flush(f.player) end)
		f.adapter:awaitEntered("flush") ok(f.service.AddIncome(f.player, 7))
		f.adapter:release("flush") ok(f:await(job))
		expect.equal(effective(f), 112) expect.equal(reload(f).Coins, 112)
	end)
	-- A failed checkpoint cannot erase the independently acknowledged journal.
	t.test("C08 failed Flush income survives interruption", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 13)) f:failWrites("fail")
		expect.falsy(f.service.Flush(f.player)) expect.equal(reload(f).Coins, 113)
	end)
	-- A later successful gameplay write includes income exactly once.
	t.test("C09 debit includes acknowledged income once", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 13)) f:plan("debit")
		ok(f.service.Mutate(f.player, function(data: any) data.Coins -= 100 return true end))
		expect.equal(effective(f), 13) expect.equal(reload(f).Coins, 13)
	end)
	-- Changing an amount while replaying a sequence must conflict.
	t.test("C10 changed income replay conflicts", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 13)) local r = f.adapter:record(f.player.UserId)
		expect.equal(f.adapter:CreditIncome(f.player.UserId, r.Writer.Token, r.Writer.Generation, 1, 99), "Conflict")
		expect.equal(effective(f), 113)
	end)
	-- An older sequence cannot be revived after later earnings.
	t.test("C11 old income sequence is fenced", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 13)) ok(f.service.AddIncome(f.player, 7))
		local r = f.adapter:record(f.player.UserId)
		expect.equal(f.adapter:CreditIncome(f.player.UserId, r.Writer.Token, r.Writer.Generation, 1, 13), "Conflict")
		expect.equal(effective(f), 120)
	end)
	-- Native-shaped income callbacks retain associations and tolerate response loss.
	t.test("C12 native journal callback replay preserves metadata", function()
		local f = native() local key = "Review_" .. tostring(f.player.UserId)
		f.store.users[key] = {12345} f.store.metadata[key] = {keep = true}
		f.store.replayNext = true f.store.throwAfterNext = true
		ok(f.service.AddIncome(f.player, 13)) expect.equal(f.service.Get(f.player).Coins, 113)
		expect.equal(f.store.records[key].IncomeLedger.Total, 13)
		expect.equal(f.store.users[key][1], 12345) expect.truthy(f.store.metadata[key].keep)
	end)
	-- Income writes require a current lease even when no gameplay revision changes.
	t.test("C13 expired income writer cannot grant", function()
		local f = native() local r = f.adapter:record(f.player.UserId) f.store.Now += 121
		expect.equal(f.adapter:CreditIncome(f.player.UserId, r.Writer.Token, r.Writer.Generation, 1, 13), "Conflict")
		expect.equal(f.adapter:record(f.player.UserId).IncomeLedger, nil) f.abandoned = true
	end)
	-- Real legacy hatch evidence establishes the preserved historical identity.
	t.test("C14 proven legacy hatch migrates and replays", function()
		local f = fresh() legacy(f) f:plan("migration") replay(f)
		local r = f.adapter:record(f.player.UserId).Receipts.LEGACY
		expect.equal(r.Legacy.Value, "HATCHED") expect.equal(r.MigrationRevision, 2)
		expect.equal(f.service.Get(f.player).Coins, 0)
	end)
	-- Running migration repeatedly cannot create revisions or new rewards.
	t.test("C15 repeated migration is idempotent", function()
		local f = fresh() legacy(f) f:plan("migration") ok(f.service.MigrateReceipts(f.player))
		ok(f.service.MigrateReceipts(f.player)) replay(f)
		expect.equal(f.service.Get(f.player).Revision, 2)
	end)
	-- Structured operations coexist with migrated historical hatch receipts.
	t.test("C16 mixed legacy and current receipts retain both histories", function()
		local f = fresh() legacy(f) f:plan("current")
		ok(f.service.Mutate(f.player, function() return true, nil, "current-result" end, {Id = "CURRENT", Fingerprint = "Other:v1"}))
		f:plan("migration") ok(f.service.MigrateReceipts(f.player))
		expect.equal(f.service.Get(f.player).Receipts.CURRENT.Result, "current-result") replay(f)
	end)
	-- Missing hatch evidence must not be invented during loading.
	t.test("C17 ambiguous legacy receipt rejects Load", function()
		local f = fresh() f.adapter.records[f.player.UserId].Receipts.LEGACY = "missing-creature" f:handoff()
		local nextService = f:session() expect.falsy(nextService.Load(f.player)) expect.equal(nextService.Get(f.player), nil)
		expect.equal(f.adapter:record(f.player.UserId).Receipts.LEGACY, "missing-creature")
	end)
	-- A valid legacy operation never authorizes an unrelated fingerprint.
	t.test("C18 legacy fingerprint mismatch never executes transform", function()
		local f = fresh() legacy(f) local invoked = false
		local success = f.service.Mutate(f.player, function() invoked = true return true end, {Id = "LEGACY", Fingerprint = "Other:v1"})
		expect.falsy(success) expect.falsy(invoked) expect.equal(f.service.Get(f.player).Revision, 1)
	end)
	-- A migrated response lost after commit is confirmed without repeating migration.
	t.test("C19 interrupted migration reconciles once", function()
		local f = fresh() legacy(f) f:plan("migration", "UnknownCommittedUnreadable")
		expect.falsy(f.service.MigrateReceipts(f.player)) ok(f.service.Reconcile(f.player))
		ok(f.service.MigrateReceipts(f.player)) expect.equal(f.service.Get(f.player).Revision, 2) replay(f)
	end)
	-- Definite migration failure leaves historical receipts unchanged.
	t.test("C20 failed migration preserves original history", function()
		local f = fresh() legacy(f) f:failWrites("migration") expect.falsy(f.service.MigrateReceipts(f.player))
		expect.equal(f.service.Get(f.player).Receipts.LEGACY, "HATCHED")
		expect.equal(f.adapter:record(f.player.UserId).Receipts.LEGACY, "HATCHED")
	end)
	-- Migrated receipts remain verifiable over repeated new service instances.
	t.test("C21 migration survives repeated loading", function()
		local f = fresh() legacy(f) f:plan("migration") ok(f.service.MigrateReceipts(f.player))
		local first = reload(f) expect.equal(first.Receipts.LEGACY.Legacy.Value, "HATCHED")
		local second = reload(f) expect.equal(second.Revision, 2)
	end)
	-- A partially invalid batch is rejected atomically.
	t.test("C22 malformed partial migration changes no receipt", function()
		local f = fresh() legacy(f) f.service.Get(f.player).Receipts.BAD = {SchemaVersion = 2}
		expect.falsy(f.service.MigrateReceipts(f.player))
		expect.equal(f.service.Get(f.player).Receipts.LEGACY, "HATCHED")
		expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
	end)
	-- Completion requires all tracked resources to be released.
	t.test("C23 empty shutdown is accepted and completed", function()
		local f = SessionFixture.new(t, "Closure0065") local completed, reason, status = f.service.Shutdown()
		ok(completed, reason) expect.truthy(status.Accepted) expect.truthy(status.Completed) expect.equal(status.State, "Completed")
		ok(f.service.Shutdown())
	end)
	-- A pending Load remains distinct from completed cleanup.
	t.test("C24 pending Load reports accepted with incomplete cleanup", function()
		local f = SessionFixture.new(t, "Closure0065") f:plan("load", "Committed", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end) f.adapter:awaitEntered("load")
		local done, _, status = f.service.Shutdown() expect.falsy(done) expect.truthy(status.Accepted)
		expect.falsy(status.Completed) expect.equal(status.State, "CleanupPending")
		f.adapter:release("load") expect.falsy(f:await(job)) ok(f.service.Shutdown())
		expect.equal(f.service.GetShutdownStatus().State, "Completed")
	end)
	-- Concurrent shutdown requests observe the active drain and cannot release early.
	t.test("C25 concurrent shutdown reports active cleanup", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 9)) f:plan("save", "Committed", true)
		local first = f:start("shutdown", f.service.Shutdown) f.adapter:awaitEntered("save")
		local done, reason = f.service.Shutdown() expect.falsy(done) expect.equal(reason, "CleanupPending")
		f.adapter:release("save") ok(f:await(first)) ok(f.service.Shutdown()) expect.equal(effective(f), 109)
	end)
	-- A failed final save is explicitly failed until a successful retry completes.
	t.test("C26 failed shutdown save reports failure and recovers", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 9)) f:failWrites("fail")
		local done, _, status = f.service.Shutdown() expect.falsy(done) expect.equal(status.State, "CleanupFailed")
		f:plan("retry") ok(f.service.Shutdown()) expect.equal(f.service.GetShutdownStatus().State, "Completed")
	end)
	-- A bounded waiter cannot equate timeout with persistence completion.
	t.test("C27 shutdown timeout stays incomplete", function()
		local f = SessionFixture.new(t, "Closure0065") f:plan("load", "Committed", true, "Acquire")
		local job = f:start("load", function() return f.service.Load(f.player) end) f.adapter:awaitEntered("load")
		local done, reason, status = f.service.AwaitShutdown(0)
		expect.falsy(done) expect.equal(reason, "Timeout") expect.equal(status.State, "Incomplete") expect.falsy(status.Completed)
		f.adapter:release("load") expect.falsy(f:await(job)) ok(f.service.Shutdown())
	end)
	-- A credit already in flight keeps ownership until its result is reconciled.
	t.test("C28 shutdown during income retains lease until retry", function()
		local f = fresh() f:plan("income", "Committed", true, "CreditIncome")
		local job = f:start("income", function() return f.service.AddIncome(f.player, 9) end)
		f.adapter:awaitEntered("income") expect.falsy(f.service.Shutdown()) expect.truthy(f.adapter.leases[f.player.UserId])
		f.adapter:release("income") ok(f:await(job)) f:plan("save") ok(f.service.Shutdown()) expect.equal(effective(f), 109)
	end)
	-- Unsafe integer values cannot create a journal entry.
	t.test("C29 invalid income is rejected without credit", function()
		local f = fresh() for _, amount in {0, -1, 0/0, math.huge, 9007199254740992} do expect.falsy(f.service.AddIncome(f.player, amount)) end
		expect.equal(effective(f), 100) expect.equal(f.adapter:record(f.player.UserId).IncomeLedger, nil)
	end)
	-- A confirmed absent migration can retry its exact proposed revision.
	t.test("C30 migration retry before commit preserves identity", function()
		local f = fresh() legacy(f) f:plan("absent", "UnknownNotCommitted") f:plan("migration")
		ok(f.service.MigrateReceipts(f.player)) expect.equal(f.service.Get(f.player).Revision, 2) replay(f)
	end)
	-- Returned acquisition-cleanup failures remain distinguishable from waiting.
	t.test("C31 failed Load cleanup reports failure until retried", function()
		local f = SessionFixture.new(t, "Closure0065") f:plan("load", "Committed", true, "Acquire")
		f:plan("release1", "Unavailable", false, "Release") f:plan("release2", "Unavailable", false, "Release")
		local job = f:start("load", function() return f.service.Load(f.player) end) f.adapter:awaitEntered("load")
		expect.falsy(f.service.Shutdown()) f.adapter:release("load") expect.falsy(f:await(job))
		local done, _, status = f.service.Shutdown() expect.falsy(done) expect.equal(status.State, "CleanupFailed")
		ok(f.service.Shutdown()) expect.equal(f.adapter.leases[f.player.UserId], nil)
	end)
	-- Recovery sees storage committed before the original response is delivered.
	t.test("C32 reload between income commit and acknowledgement", function()
		local f = fresh() local barrier = f:plan("income", "CommitThenHold", false, "CreditIncome")
		local job = f:start("income", function() return f.service.AddIncome(f.player, 13) end)
		local deadline = os.clock() + 1
		while not barrier.committed do assert(os.clock() < deadline, "income commit barrier") task.wait() end
		expect.falsy(job.done) expect.equal(f.service.Get(f.player).Coins, 100)
		expect.equal(reload(f).Coins, 113)
		f.adapter:releaseCommitted("income") ok(f:await(job)) expect.equal(effective(f), 113)
	end)
	-- A corrupted watermark cannot be exposed as spendable income.
	t.test("C33 malformed income ledger rejects Load", function()
		local f = fresh() f.adapter.records[f.player.UserId].IncomeLedger = {Total = 1, Applied = 2}
		f:handoff() local nextService = f:session()
		expect.falsy(nextService.Load(f.player)) expect.equal(nextService.Get(f.player), nil)
	end)
	-- A native-shaped callback can save a reconciled income grant exactly once.
	t.test("C34 native income then Flush retains one grant", function()
		local f = native() f.store.throwAfterNext = true ok(f.service.AddIncome(f.player, 13))
		ok(f.service.Flush(f.player)) ok(f.service.Flush(f.player))
		local r = f.adapter:record(f.player.UserId)
		expect.equal(r.Coins, 113) expect.equal(r.IncomeLedger.Total, 13)
		expect.equal(r.IncomeLedger.Applied, 13) expect.equal(r.Revision, 1)
	end)
	t.test("C35 AwaitShutdown deadline survives a yielding save", function()
		local f = fresh() ok(f.service.AddIncome(f.player, 1))
		f:plan("held-save", "Committed", true)
		local job = f:start("bounded-await", function() return f.service.AwaitShutdown(0) end)
		f.adapter:awaitEntered("held-save")
		local completed, reason, status = f:await(job)
		expect.falsy(completed) expect.equal(reason, "Timeout") expect.equal(status.State, "Incomplete")
		expect.truthy(status.Accepted) expect.falsy(status.Completed)
		f.adapter:release("held-save")
		ok(f.service.AwaitShutdown(1)) expect.equal(f.service.GetShutdownStatus().State, "Completed")
		expect.equal(f.adapter.leases[f.player.UserId], nil)
	end)
end
