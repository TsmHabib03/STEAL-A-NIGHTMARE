--!strict
local Fixture = require(script.Parent.Parent.Fixture)
local SessionFixture = require(script.Parent.Parent.SessionFixture)
return function(t: any)
    local expect = t.expect
    local function ok(value: boolean, reason: string?) assert(value, tostring(reason)) end
    local function fixture(): any return Fixture.new(t, "ProductionTemplate") end
    local operation = {Id="REPAIR_PURCHASE", Fingerprint="Purchase:NM001:10:v1"}
    -- A lost committed response preserves one result and never runs the retry transform.
    t.test("D01 pending receipt reconciles and replays exactly once", function()
        local f=fixture() f.adapter:plan("unknown","UnknownCommittedUnreadable")
        local success=f.service.Mutate(f.player,function(data) data.Coins-=10 return true,nil,"reward" end,operation)
        expect.falsy(success)
        local invoked=false
        ok(f.service.Mutate(f.player,function() invoked=true return true end,operation))
        expect.falsy(invoked) f:check(90,90,1)
        ok(f.service.Reconcile(f.player)) ok(f.service.Reconcile(f.player)) f:check(90,90,1)
    end)
    -- A stale revision with different gameplay must stay fenced during reconciliation.
    t.test("D02 same revision payload disagreement stays pending", function()
        local f=fixture() f.adapter:plan("unknown","UnknownUnresolved")
        expect.falsy(f.service.Mutate(f.player,function(data) data.Coins-=10 return true end))
        f.adapter.records[f.player.UserId].Coins=101
        local success,reason=f.service.Reconcile(f.player)
        expect.falsy(success) expect.equal(reason,"Conflict")
        expect.equal(f.adapter:record(f.player.UserId).Coins,101) f.abandoned=true
    end)
    -- Receipts committed at an earlier revision cannot be modified by a later transform.
    t.test("D03 prior receipt is immutable", function()
        local f=fixture() f.adapter:plan("purchase","Committed")
        ok(f.service.Mutate(f.player,function(data) data.Coins-=10 return true,nil,"reward" end,operation))
        local success=f.service.Mutate(f.player,function(data) data.Receipts.REPAIR_PURCHASE=nil return true end)
        expect.falsy(success) f:check(90,90,1)
    end)
    -- Capacity must fail closed without evicting receipts or applying the 65th debit.
    t.test("D04 receipt capacity preserves all prior outcomes", function()
        local f=fixture()
        for index=1,64 do
            f.adapter:plan("write"..index,"Committed")
            ok(f.service.Mutate(f.player,function() return true,nil,index end,{Id="OP"..index,Fingerprint="Noop:v1"}))
        end
        local success,reason=f.service.Mutate(f.player,function(data) data.Coins-=1 return true end,{Id="OP65",Fingerprint="Noop:v1"})
        expect.falsy(success) expect.equal(reason,"ReceiptLimit") f:check(100,100,64)
        local invoked=false
        local replay,_,result=f.service.Mutate(f.player,function() invoked=true return true end,{Id="OP1",Fingerprint="Noop:v1"})
        ok(replay) expect.falsy(invoked) expect.equal(result,1)
    end)
    -- Invalid headers must not publish a usable loaded profile.
    t.test("D05 invalid stored revision rejects Load", function()
        local f=SessionFixture.new(t,"Game") f:load() ok(f.service.Close(f.player))
        f.adapter.records[f.player.UserId].Revision=-1
        local fresh=f:session() expect.falsy(fresh.Load(f.player)) expect.equal(fresh.Get(f.player),nil)
    end)
    -- A release exception after its side effect retains a retryable identity.
    t.test("D06 Release exception permits explicit Close retry", function()
        local f=fixture() f.adapter:plan("release","ThrowAfterCommit",false,"Release")
        expect.falsy(f.service.Close(f.player)) ok(f.service.Close(f.player))
        expect.equal(f.service.Get(f.player),nil)
    end)
    -- Different profiles must continue while one unresolved transaction is fenced.
    t.test("D07 unresolved outcome does not block another player", function()
        local f=fixture() local second={UserId=f.player.UserId-100000}
        ok(f.service.Load(second)) f.adapter:plan("unknown","UnknownCommittedUnreadable")
        expect.falsy(f.service.Mutate(f.player,function(data) data.Coins-=10 return true end,operation))
        f.adapter:plan("second","Committed")
        ok(f.service.Mutate(second,function(data) data.Coins-=3 return true end))
        expect.equal(f.service.Get(second).Coins,97) ok(f.service.Reconcile(f.player))
    end)
    -- Fresh service identity recovers a committed receipt and income after simulated expiry.
    t.test("D08 fresh service restores receipt and journal without replay", function()
        local f=SessionFixture.new(t,"Game") f:load() f:plan("purchase")
        ok(f.service.Mutate(f.player,function(data) data.Coins-=10 return true,nil,"reward" end,operation))
        ok(f.service.AddIncome(f.player,13)) f:handoff()
        local fresh=f:session() f:load(fresh)
        local invoked=false
        ok(fresh.Mutate(f.player,function() invoked=true return true end,operation))
        expect.falsy(invoked) expect.equal(fresh.Get(f.player).Coins,103)
    end)
end
