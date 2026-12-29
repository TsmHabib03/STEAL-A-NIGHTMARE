--!strict
-- Contract assertions remain failing when inspected subjects violate them.
local Fixture = require(script.Parent.Parent.SessionFixture)
return function(t: any)
	local expect = t.expect
	local function ok(success: boolean, err: string?) assert(success, tostring(err)) end
	for _, subject in {"Candidate", "Root"} do
		local function test(name: string, fn: (any) -> ())
			t.test(subject .. " " .. name, function() fn(Fixture.new(t, subject)) end)
		end
		local function save(f: any, amount: number, label: string?)
			ok(f.service.AddIncome(f.player, amount))
			f:plan(label or "save")
			ok(f.service.Flush(f.player))
		end
		local function reload(f: any): any
			ok(f.service.Close(f.player))
			return f:load(f:session())
		end
		local function charge(f: any, operation: any?): (boolean, string?, any?)
			return f.service.Mutate(f.player, function(data: any)
				data.Coins -= 10
				return true, nil, "reward"
			end, operation)
		end
		local operation = {Id = "TEST_ONLY_PURCHASE_1", Fingerprint = "Purchase:NM001:10:v1"}

		-- A new key receives the configured starter balance once.
		test("P01 new profile", function(f)
			local data = f:load()
			expect.equal(data.Coins, 100) expect.equal(data.Revision, 0)
			expect.truthy(data.StarterEggAvailable)
		end)
		-- Loading an existing record must preserve its balance and revision.
		test("P02 existing profile", function(f)
			f:load() ok(f.service.Close(f.player))
			local record = f.adapter.records[f.player.UserId]
			record.Coins, record.Revision = 337, 12
			local data = f:load(f:session())
			expect.equal(data.Coins, 337) expect.equal(data.Revision, 12)
		end)
		-- A successful checkpoint is recovered by a fresh service module.
		test("P03 successful save and reload", function(f)
			f:load() save(f, 13)
			local data = reload(f)
			expect.equal(data.Coins, 113) expect.equal(data.Revision, 1)
		end)
		-- An exhausted failed save cannot discard accepted income.
		test("P04 failed save retains income", function(f)
			f:load() ok(f.service.AddIncome(f.player, 13)) f:failWrites("failed")
			expect.falsy(f.service.Flush(f.player))
			t.note("live=" .. f.service.Get(f.player).Coins .. " stored=" .. f.adapter:record(f.player.UserId).Coins)
			expect.equal(f.service.Get(f.player).Coins, 113)
			expect.equal(f.adapter:record(f.player.UserId).Coins, 100)
		end)
		-- Retrying a failed save persists the original earnings exactly once.
		test("P05 retry after failed save and reload", function(f)
			f:load() ok(f.service.AddIncome(f.player, 13)) f:failWrites("failed")
			expect.falsy(f.service.Flush(f.player)) f:plan("retry")
			ok(f.service.Flush(f.player))
			expect.equal(reload(f).Coins, 113)
		end)
		-- Departure saves dirty income before releasing the session.
		test("P06 player departure saves before reload", function(f)
			f:load() ok(f.service.AddIncome(f.player, 13)) f:plan("departure")
			expect.equal(reload(f).Coins, 113)
		end)
		-- A failed departure keeps a closing profile for an explicit retry.
		test("P07 departure failure then successful retry", function(f)
			f:load() ok(f.service.AddIncome(f.player, 15)) f:failWrites("failed")
			expect.falsy(f.service.Close(f.player))
			expect.equal(f.service.Get(f.player).Coins, 115)
			expect.falsy(f.service.AddIncome(f.player, 1))
			f:plan("retry") ok(f.service.Close(f.player))
			expect.equal(f:load(f:session()).Coins, 115)
		end)
		-- Shutdown flushes two loaded profiles without mixing their balances.
		test("P08 shutdown saves loaded profiles", function(f)
			f:load() local second = {UserId = f.player.UserId - 100000}
			f:load(f.service, second)
			ok(f.service.AddIncome(f.player, 7)) ok(f.service.AddIncome(second, 11))
			f:plan("shutdown1") f:plan("shutdown2") ok(f.service.Shutdown())
			local fresh = f:session()
			expect.equal(f:load(fresh).Coins, 107)
			expect.equal(f:load(fresh, second).Coins, 111)
		end)
		-- A shut-down service must refuse a new acquisition.
		test("P09 shutdown rejects later Load", function(f)
			ok(f.service.Shutdown())
			expect.falsy(f.service.Load(f.player))
			expect.equal(f.service.Get(f.player), nil)
		end)
		-- A Load already at its barrier must also be fenced by shutdown.
		test("P10 shutdown fences pending Load", function(f)
			f:plan("load", "Committed", true, "Acquire")
			local job = f:start("load", function() return f.service.Load(f.player) end)
			f.adapter:awaitEntered("load") ok(f.service.Shutdown())
			f.adapter:release("load") local loaded = f:await(job)
			t.note("Load completed after Shutdown=" .. tostring(loaded))
			expect.falsy(loaded)
		end)
		-- Departure waits for a held transaction and retains post-snapshot income.
		test("P11 departure during held transaction", function(f)
			f:load() f:plan("transaction", "Committed", true)
			local write = f:start("transaction", function() return charge(f) end)
			f.adapter:awaitEntered("transaction") ok(f.service.AddIncome(f.player, 7))
			f:plan("departure")
			local close = f:start("close", function() return f.service.Close(f.player) end)
			expect.falsy(close.done) f.adapter:release("transaction")
			ok(f:await(write)) ok(f:await(close))
			expect.equal(f:load(f:session()).Coins, 97)
		end)
		-- A committed-but-unreadable write is visible to a simulated next session.
		test("P12 interrupted committed transaction reloads", function(f)
			f:load() f:plan("unknown", "UnknownCommittedUnreadable")
			local success, err = charge(f)
			expect.falsy(success) expect.equal(err, "Unknown")
			f:handoff() local data = f:load(f:session())
			expect.equal(data.Coins, 90) expect.equal(data.Revision, 1)
		end)
		-- An interrupted non-write cannot partially debit a profile.
		test("P13 interrupted uncommitted transaction reloads", function(f)
			f:load() f:plan("unknown", "UnknownUnresolved")
			expect.falsy(charge(f)) f:handoff()
			local data = f:load(f:session())
			expect.equal(data.Coins, 100) expect.equal(data.Revision, 0)
		end)
		-- A receipt must survive Close/Load and prevent replaying its transform.
		test("P14 duplicate receipt after reload", function(f)
			f:load() f:plan("purchase") ok(charge(f, operation))
			f:plan("close-if-dirty")
			ok(f.service.Close(f.player)) local fresh = f:session() f:load(fresh)
			local called = false
			local success, err, result = fresh.Mutate(f.player, function(_data)
				called = true return false, "UnexpectedReplay", nil
			end, operation)
			ok(success, err) expect.equal(result, "reward") expect.falsy(called)
			expect.equal(fresh.Get(f.player).Coins, 90)
		end)
		-- Later revisions cannot erase a prior committed receipt.
		test("P15 receipt after later revision and reload", function(f)
			f:load() f:plan("purchase") ok(charge(f, operation)) save(f, 6)
			ok(f.service.Close(f.player)) local fresh = f:session() f:load(fresh)
			local success, err = fresh.Mutate(f.player, function(_data)
				return false, "UnexpectedReplay", nil
			end, operation)
			ok(success, err) expect.equal(fresh.Get(f.player).Revision, 2)
			expect.equal(fresh.Get(f.player).Coins, 96)
		end)
		-- Reusing an ID with changed parameters must fail before transformation.
		test("P16 receipt fingerprint mismatch", function(f)
			f:load() f:plan("purchase") ok(charge(f, operation))
			local called = false
			local success, err = f.service.Mutate(f.player, function(_data)
				called = true return false, "UnexpectedTransform", nil
			end, {Id = operation.Id, Fingerprint = "different"})
			expect.falsy(success) expect.equal(err, "ReceiptConflict") expect.falsy(called)
		end)
		-- A conflicting persisted revision must never be overwritten by stale data.
		test("P17 conflicting revision fences stale write", function(f)
			f:load() local stored = f.adapter.records[f.player.UserId]
			stored.Revision, stored.Coins = 1, 130
			f:plan("conflict") local success, err = charge(f)
			expect.falsy(success) expect.equal(err, "Conflict")
			expect.equal(f.adapter:record(f.player.UserId).Coins, 130)
			expect.equal(f.adapter:record(f.player.UserId).Revision, 1)
		end)
		-- A held player write must not prevent another player from committing.
		test("P18 concurrent players remain independent", function(f)
			f:load() local second = {UserId = f.player.UserId - 100000}
			f:load(f.service, second) f:plan("first", "Committed", true)
			local first = f:start("first", function() return charge(f) end)
			f.adapter:awaitEntered("first") f:plan("second")
			ok(f.service.Mutate(second, function(data) data.Coins -= 2 return true end))
			f.adapter:release("first") ok(f:await(first))
			expect.equal(f.service.Get(f.player).Coins, 90)
			expect.equal(f.service.Get(second).Coins, 98)
		end)
		-- An active foreign writer prevents a second session loading its key.
		test("P19 active session ownership conflict", function(f)
			f:load() local fresh = f:session()
			local success, err = fresh.Load(f.player)
			expect.falsy(success) expect.equal(err, "Conflict")
			expect.equal(f.service.Get(f.player).Coins, 100)
		end)
		-- The barrier backend must reject a released token after a new acquisition.
		test("P20 stale writer after explicit handoff", function(f)
			f:load() local old = f.adapter:record(f.player.UserId)
			ok(f.service.Close(f.player)) f:load(f:session())
			f:plan("stale")
			local status = f.adapter:Update(f.player.UserId, old.Writer.Token,
				old.Writer.Generation, old.Revision, old)
			expect.equal(status, "Conflict")
		end)
		-- Failed Flush cannot roll back income arriving after its held snapshot.
		test("P21 failed Flush with concurrent income", function(f)
			f:load() ok(f.service.AddIncome(f.player, 10)) f:failWrites("failed", true)
			local flush = f:start("flush", function() return f.service.Flush(f.player) end)
			f.adapter:awaitEntered("failed1") ok(f.service.AddIncome(f.player, 3))
			f.adapter:release("failed1") expect.falsy(f:await(flush))
			expect.equal(f.service.Get(f.player).Coins, 113)
		end)
		-- Repeated reconciliation/checkpoints cannot duplicate concurrent income.
		test("P22 repeated Flush and income are conserved", function(f)
			f:load() save(f, 10) ok(f.service.AddIncome(f.player, 2))
			f:plan("held", "Committed", true)
			local flush = f:start("held", function() return f.service.Flush(f.player) end)
			f.adapter:awaitEntered("held") ok(f.service.AddIncome(f.player, 3))
			f.adapter:release("held") ok(f:await(flush))
			f:plan("remaining") ok(f.service.Flush(f.player)) ok(f.service.Flush(f.player))
			expect.equal(reload(f).Coins, 115)
		end)
		-- A successful debit is reflected in both live and stored state.
		test("P23 successful 100 coin debit", function(f)
			f:load() f:plan("debit")
			ok(f.service.Mutate(f.player, function(data) data.Coins -= 100 return true end))
			t.note("live=" .. f.service.Get(f.player).Coins .. " stored=" .. f.adapter:record(f.player.UserId).Coins)
			expect.equal(f.service.Get(f.player).Coins, 0)
			expect.equal(f.adapter:record(f.player.UserId).Coins, 0)
		end)
		-- The user's acknowledged-income requirement includes an interrupted session.
		test("P24 acknowledged income survives interruption", function(f)
			f:load() ok(f.service.AddIncome(f.player, 13))
			f:handoff() local fresh = f:load(f:session())
			t.note("acceptedIncome=13 reloaded=" .. fresh.Coins .. " expected=113")
			expect.equal(fresh.Coins, 113)
		end)
		-- This explicit boundary diagnostic demonstrates a fresh volatile store reset.
		test("P25 boundary fresh mock has no durability", function(f)
			f:load() save(f, 13)
			local other = Fixture.new(t, subject)
			expect.equal(other:load().Coins, 100)
			t.note("BOUNDARY distinct mock instance resets the committed 113 balance to new-profile 100")
		end)
	end
end
