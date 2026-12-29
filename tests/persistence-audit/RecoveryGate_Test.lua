--!strict
-- Unresolved acceptance gates remain failing on Root and passing on Readiness0066.
local Fixture = require(script.Parent.Parent.Fixture)
return function(t: any)
	local expect = t.expect
	local function ok(success: boolean, err: string?) assert(success, tostring(err)) end
	for _, subject in {"ProductionTemplate", "ProposalTemplate"} do
		local function test(name: string, fn: (any) -> (), options: any?, native: boolean?)
			t.test(subject .. " " .. name, function()
				local template = if native then (if subject == "ProductionTemplate" then "RootNativeTemplate" else "NativeTemplate") else subject
				local f = Fixture.new(t, template, options)
				local success, err = xpcall(function() fn(f) end, debug.traceback)
				if not success then f.abandoned = true error(err, 0) end
			end)
		end
		test("B01 transform exception permits a subsequent save", function(f)
			pcall(f.service.Mutate, f.player, function(data)
				data.Coins = 0 error("audit transform exception")
			end)
			ok(f.service.AddIncome(f.player, 1)) f.adapter:plan("followup", "Committed")
			local job = f:start("save after transform exception", function() return f.service.Flush(f.player) end)
			ok(f:await(job, 0.2)) f:check(101, 101, 1)
		end)
		test("B02 adapter exception after commit permits exactly one debit", function(f)
			f.adapter:plan("exception", "ThrowAfterCommit") pcall(function() f:debit() end)
			ok(f.service.AddIncome(f.player, 1)) f.adapter:plan("followup", "Committed")
			local job = f:start("save after adapter exception", function() return f.service.Flush(f.player) end)
			ok(f:await(job, 0.2)) f:check(1, 1, 2)
		end)
		test("B03 acquisition response exception retains session identity", function(f)
			pcall(f.service.Load, f.player)
			ok(f.service.Load(f.player)) f:check(100, 100, 0)
		end, {skipLoad = true, configure = function(adapter)
			adapter:plan("acquire", "ThrowAfterCommit", false, "Acquire")
		end})
		test("B04 clean ambiguous transaction resolves before Flush success", function(f)
			f.adapter:plan("unknown", "UnknownCommittedUnreadable")
			local success, err = f:debit() expect.falsy(success) expect.equal(err, "Unknown")
			ok(f.service.Flush(f.player)) f:check(0, 0, 1)
		end)
		test("B05 transform cannot persist an invalid negative balance", function(f)
			-- Planning is conditional so the corrected service can reject before Update.
			local update = f.adapter.Update
			function f.adapter:Update(...)
				self:plan("invalid", "Committed") return update(self, ...)
			end
			local success = f.service.Mutate(f.player, function(data) data.Coins = -1 return true end)
			expect.falsy(success) f:check(100, 100, 0)
		end)
		test("B06 native adapter supports a second write after a debit", function(f)
			ok(f:debit()) ok(f.service.AddIncome(f.player, 1))
			ok(f.service.Flush(f.player)) f:check(1, 1, 2)
		end, nil, true)
	end
end
