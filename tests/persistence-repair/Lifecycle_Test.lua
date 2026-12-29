--!strict
local Lifecycle = require(script.Parent.Parent.PersistenceLifecycleService)
return function(t: any)
    local expect=t.expect
    local function ok(value: boolean, reason: string?) assert(value,tostring(reason)) end
    local function fixture(): any
        local f: any={Now=0,Total=0,Sequence=0,Closes=0,Grants=0,Stopped=false,Mode="Success"}
        f.Player={UserId=-612001}
        local profile: any={}
        function profile.GetIncomeStatus(_player) return {Total=f.Total,Sequence=f.Sequence,PendingSequence=f.Pending and f.Sequence+1,Busy=false,Closing=false} end
        function profile.AddIncome(_player,amount)
            f.Pending=amount
            if f.Mode=="Unavailable" then return false,"UnknownIncome" end
            f.Total+=amount f.Sequence+=1 f.Grants+=1 f.Pending=nil return true
        end
        function profile.ReconcileIncome(_player)
            if f.Mode=="Unavailable" then return false,"UnknownIncome" end
            if f.Pending then f.Total+=f.Pending f.Sequence+=1 f.Grants+=1 f.Pending=nil end
            return true
        end
        function profile.Checkpoint(_player) return true end
        function profile.Close(_player)
            if f.Mode=="CloseFailed" then return false,"Unknown" end
            f.Closes+=1 return true
        end
        function profile.StopLoading() f.Stopped=true end
        function profile.AwaitShutdown(_seconds) f.FinalDrain=true return true end
        f.Service=Lifecycle.new(profile,{Now=function() return f.Now end,Spawn=function(work) work() end,Wait=function() f.Now+=1 end},
            {BatchSeconds=15,CheckpointSeconds=45,MaxProfiles=6,MaxWorkers=2,MaxAttempts=4,RetryBaseSeconds=2,RetryMaxSeconds=30,MaxPendingCoins=1000000,MaxRate=3})
        return f
    end
    -- Shutdown acknowledges the final earned batch before releasing the profile.
    t.test("E01 lifecycle shutdown drains whole earned coins",function()
        local f=fixture() ok(f.Service:Track(f.Player,1)) f.Now=7
        ok(f.Service:Shutdown(5)) expect.equal(f.Total,7) expect.equal(f.Grants,1)
        expect.equal(f.Closes,1) expect.truthy(f.Stopped) expect.truthy(f.FinalDrain)
    end)
    -- An unresolved batch must remain pending after the shutdown deadline.
    t.test("E02 unavailable income keeps shutdown incomplete",function()
        local f=fixture() ok(f.Service:Track(f.Player,1)) f.Now=7 f.Mode="Unavailable"
        local complete,reason=f.Service:Shutdown(0)
        expect.falsy(complete) expect.equal(reason,"IncomeDrainIncomplete") expect.equal(f.Closes,0)
        expect.equal(f.Service:GetStatus(f.Player).Pending,7) expect.falsy(f.FinalDrain)
    end)
    -- A retry after the fault resolves retains the original batch and ends once.
    t.test("E03 shutdown retry reconciles one retained batch",function()
        local f=fixture() ok(f.Service:Track(f.Player,1)) f.Now=7 f.Mode="Unavailable"
        expect.falsy(f.Service:Shutdown(0)) f.Mode="Success" f.Now=9
        ok(f.Service:Shutdown(5)) expect.equal(f.Total,7) expect.equal(f.Grants,1) expect.equal(f.Closes,1)
    end)
    -- Completed entries release scheduler capacity for later joins.
    t.test("E04 departed profile frees scheduler capacity",function()
        local f=fixture() ok(f.Service:Track(f.Player,0)) ok(f.Service:BeginClose(f.Player))
        f.Service:Pump() expect.equal(f.Service:GetStatus(f.Player),nil)
        ok(f.Service:Track({UserId=-612002},0))
    end)
    -- Failed close does not disappear from the lifecycle's retained state.
    t.test("E05 failed departure stays retained for retry",function()
        local f=fixture() ok(f.Service:Track(f.Player,0)) f.Mode="CloseFailed"
        ok(f.Service:BeginClose(f.Player)) f.Service:Pump()
        expect.falsy(f.Service:GetStatus(f.Player).Closed) f.Mode="Success" f.Now=2 f.Service:Pump()
        expect.equal(f.Service:GetStatus(f.Player),nil) expect.equal(f.Closes,1)
    end)
end
