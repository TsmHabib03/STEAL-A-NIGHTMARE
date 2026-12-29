--!strict
-- Active-root accounting acceptance. Barriers establish each interleaving.
local Fixture = require(script.Parent.Parent.Fixture)
return function(t: any)
	local expect = t.expect
	local function ok(success: boolean, err: string?) assert(success, tostring(err)) end
	local function test(name: string, fn: (any) -> ())
		t.test(name, function()
			local f = Fixture.new(t, "ProductionTemplate")
			local success, err = xpcall(function() fn(f) end, debug.traceback)
			-- A failing root may own a poisoned queue. Preserve diagnostics and
			-- discard only this fixture. Fresh Play clears its scheduler.
			if not success then f.abandoned = true error(err, 0) end
		end)
	end
	local function planFailures(f: any, label: string, hold: boolean?)
		for index = 1, 4 do f.adapter:plan(label .. index, "Unavailable", hold and index == 1) end
	end
	local function debit(f: any, amount: number): ...any
		return f.service.Mutate(f.player, function(data) data.Coins -= amount return true end)
	end
	test("A01 successful debit has matching live and stored balances", function(f)
		f.adapter:plan("debit", "Committed") ok(debit(f, 100)) f:check(0, 0, 1)
	end)
	test("A02 commit preserves income after its snapshot", function(f)
		f.adapter:plan("debit", "Committed", true)
		local job = f:start("debit", function() return debit(f, 100) end)
		f.adapter:awaitEntered("debit") ok(f.service.AddIncome(f.player, 7))
		f.adapter:release("debit") ok(f:await(job)) f:check(7, 0, 1)
		f.adapter:plan("flush", "Committed") ok(f.service.Flush(f.player)) f:check(7, 7, 2)
	end)
	test("A03 income during yielding transform survives staging", function(f)
		local entered, released = false, false
		f.adapter:plan("debit", "Committed")
		local job = f:start("staging", function()
			return f.service.Mutate(f.player, function(data)
				entered = true
				local deadline = os.clock() + 2
				while not released do assert(os.clock() < deadline, "staging release deadline") task.wait() end
				data.Coins -= 10 return true
			end)
		end)
		local deadline = os.clock() + 2
		while not entered do assert(os.clock() < deadline, "staging entry deadline") task.wait() end
		ok(f.service.AddIncome(f.player, 5)) released = true
		ok(f:await(job)) f:check(95, 90, 1)
		f.adapter:plan("flush", "Committed") ok(f.service.Flush(f.player)) f:check(95, 95, 2)
	end)
	test("A04 failed Flush retains its original income", function(f)
		ok(f.service.AddIncome(f.player, 10)) planFailures(f, "fail")
		expect.falsy(f.service.Flush(f.player)) f:check(110, 100, 0)
		f.adapter:plan("retry", "Committed") ok(f.service.Flush(f.player)) f:check(110, 110, 1)
	end)
	test("A05 failed Flush retains concurrent income", function(f)
		ok(f.service.AddIncome(f.player, 10)) planFailures(f, "fail", true)
		local job = f:start("flush", function() return f.service.Flush(f.player) end)
		f.adapter:awaitEntered("fail1") ok(f.service.AddIncome(f.player, 3))
		f.adapter:release("fail1") expect.falsy(f:await(job)) f:check(113, 100, 0)
		f.adapter:plan("retry", "Committed") ok(f.service.Flush(f.player)) f:check(113, 113, 1)
	end)
	test("A06 repeated clean Flush does not advance revision", function(f)
		ok(f.service.AddIncome(f.player, 10)) f.adapter:plan("flush", "Committed")
		ok(f.service.Flush(f.player)) ok(f.service.Flush(f.player)) f:check(110, 110, 1)
	end)
	test("A07 queued Flush rechecks clean state under queue ownership", function(f)
		local update, calls = f.adapter.Update, 0
		function f.adapter:Update(...)
			calls += 1
			if calls == 2 then self:plan("redundant", "Committed") end
			return update(self, ...)
		end
		ok(f.service.AddIncome(f.player, 10)) f.adapter:plan("first", "Committed", true)
		local first = f:start("first", function() return f.service.Flush(f.player) end)
		f.adapter:awaitEntered("first")
		local second = f:start("second", function() return f.service.Flush(f.player) end)
		f.adapter:release("first") ok(f:await(first)) ok(f:await(second)) f:check(110, 110, 1)
	end)
	test("A08 success preserves only income newer than the Flush snapshot", function(f)
		ok(f.service.AddIncome(f.player, 10)) f.adapter:plan("first", "Committed", true)
		local first = f:start("flush", function() return f.service.Flush(f.player) end)
		f.adapter:awaitEntered("first") ok(f.service.AddIncome(f.player, 3))
		f.adapter:release("first") ok(f:await(first)) f:check(113, 110, 1)
		planFailures(f, "fail") expect.falsy(f.service.Flush(f.player)) f:check(113, 110, 1)
		f.adapter:plan("retry", "Committed") ok(f.service.Flush(f.player)) f:check(113, 113, 2)
	end)
	test("A09 failed final save retains income for explicit Close retry", function(f)
		ok(f.service.AddIncome(f.player, 12)) planFailures(f, "fail")
		expect.falsy(f.service.Close(f.player)) f:check(112, 100, 0)
		f.adapter:plan("retry", "Committed") ok(f.service.Close(f.player))
		expect.equal(f.adapter:record(f.player.UserId).Coins, 112)
	end)
	test("A10 failed mutation leaves no partial debit or creature", function(f)
		planFailures(f, "fail") expect.falsy(f:debit()) f:check(100, 100, 0)
		expect.equal(next(f.service.Get(f.player).Creatures), nil)
		expect.equal(next(f.adapter:record(f.player.UserId).Receipts), nil)
		f.adapter:plan("retry", "Committed") ok(f:debit()) f:check(0, 0, 1)
	end)
	test("A11 ambiguous committed debit after prior revision reconciles", function(f)
		f.adapter:plan("first", "Committed") ok(debit(f, 10))
		f.adapter:plan("unknown", "UnknownCommitted") ok(debit(f, 20)) f:check(70, 70, 2)
	end)
	test("A12 ambiguous committed Flush after prior revision reconciles", function(f)
		ok(f.service.AddIncome(f.player, 10)) f.adapter:plan("first", "Committed") ok(f.service.Flush(f.player))
		ok(f.service.AddIncome(f.player, 3)) f.adapter:plan("unknown", "UnknownCommitted")
		ok(f.service.Flush(f.player)) f:check(113, 113, 2)
	end)
	test("A13 ambiguous absent write retries the same revision", function(f)
		f.adapter:plan("unknown", "UnknownNotCommitted") f.adapter:plan("retry", "Committed")
		ok(debit(f, 10)) f:check(90, 90, 1)
	end)
	test("A14 failed Flush followed by mutation retains all earnings", function(f)
		ok(f.service.AddIncome(f.player, 10)) planFailures(f, "fail")
		expect.falsy(f.service.Flush(f.player))
		f.adapter:plan("debit", "Committed") ok(debit(f, 100)) f:check(10, 10, 1)
	end)
	test("A15 invalid income never changes live or persisted balance", function(f)
		for _, amount in {0, -1, 0.5, math.huge, -math.huge, 0/0, "7"} do
			local returned, accepted = pcall(f.service.AddIncome, f.player, amount)
			expect.truthy(returned) expect.falsy(accepted)
		end
		f:check(100, 100, 0)
	end)
	test("A16 normal legacy hatch receipt and safe integer income remain supported", function(f)
		f.adapter:plan("debit", "Committed") ok(f:debit())
		expect.equal(f.service.Get(f.player).Receipts.TEST_ONLY_DEBIT, "TEST_ONLY_NM001")
		ok(f.service.AddIncome(f.player, 7)) f.adapter:plan("flush", "Committed")
		ok(f.service.Flush(f.player)) f:check(7, 7, 2)
	end)
end
