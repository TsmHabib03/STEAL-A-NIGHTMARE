--!strict
-- Install as a separate Script in the disposable Edit DataModel only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and game.PlaceId == 0, "Local Studio test only")
local service = require(game.ServerScriptService.NightmareServer.CreatureAnimationService)
local config = require(game.ServerScriptService.NightmareServer.CreatureAnimationConfig)
local output = Instance.new("StringValue")
output.Name = "Assignment00610Runtime"
output.Parent = ReplicatedStorage
local result: any = {Status="WaitingForPlacement",Cases={},Loads={},FadeSamples={}}
local function save() output.Value=game.HttpService:JSONEncode(result) end
local function check(name: string, condition: boolean, detail: any?)
    table.insert(result.Cases,{Name=name,Passed=condition,Detail=detail})
    save()
end
local function await(predicate: ()->boolean, seconds: number): boolean
    local deadline=os.clock()+seconds
    repeat
        if predicate() then return true end
        RunService.Heartbeat:Wait()
    until os.clock()>=deadline
    return predicate()
end
save()
local ok, failure=pcall(function()
    local display: Model? = nil
    assert(await(function()
        for _,o in workspace:GetChildren() do
            if o:IsA("Model") and string.match(o.Name,"^Displayed_") then display=o return true end
        end
        return false
    end,90), "No normal gameplay placement within 90 seconds")
    local m=display :: Model
    assert(await(function() return m:GetAttribute("TuckletIdleState")=="Playing" end,6), "Spawn startup failed")
    local animator=m:FindFirstChildWhichIsA("Animator",true) :: Animator
    local original=animator:GetPlayingAnimationTracks()[1]
    local duplicates=true
    for _=1,20 do local accepted,reason=service.Start(m) duplicates=duplicates and accepted and reason=="Already initialized" end
    check("Twenty repeated starts preserve the original track",duplicates and #animator:GetPlayingAnimationTracks()==1 and animator:GetPlayingAnimationTracks()[1]==original)
    check("Automatic four-second looping Idle playback",original.IsPlaying and original.Looped and math.abs(original.Length-4)<0.001 and original.Priority==Enum.AnimationPriority.Idle)
    table.insert(result.Loads,m:GetAttribute("TuckletIdleLoadSeconds"))
    result.Status="Observing" save()
    assert(await(function() return output:GetAttribute("Continue")==true end,60), "Client observation barrier timed out")
    local template=game.ServerStorage.NightmareAssets.Creatures.NM001_Tucklet_v003
    local function clone(name: string): Model
        local c=template:Clone() c.Name=name c:SetAttribute("SpeciesId","NM001") c:SetAttribute("CreatureId",name)
        for _,p in c:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false end end
        c:PivotTo(m:GetPivot()*CFrame.new(7,0,0)) c.Parent=workspace return c
    end
    local phases={}
    for i=1,6 do
        local c=clone("Assignment00610Cycle"..i)
        local a=c:FindFirstChildWhichIsA("Animator",true) :: Animator
        local started=service.Start(c)
        assert(await(function() return c:GetAttribute("TuckletIdleState")~="Loading" end,6))
        local tracks=a:GetPlayingAnimationTracks()
        check("Repeated spawn "..i,started and #tracks==1 and c:GetAttribute("TuckletIdleState")=="Playing")
        table.insert(result.Loads,c:GetAttribute("TuckletIdleLoadSeconds"))
        table.insert(phases,c:GetAttribute("TuckletIdlePhaseSeconds"))
        local track=tracks[1]
        if i==1 then
            local start=os.clock()
            repeat table.insert(result.FadeSamples,{Elapsed=os.clock()-start,Weight=track.WeightCurrent}) RunService.Heartbeat:Wait() until os.clock()-start>=0.25
        end
        if i%2==0 then c.Parent=nil else service.Stop(c) end
        RunService.Heartbeat:Wait()
        -- Removed Animators can return a frozen list containing stopped tracks.
        -- The production owner explicitly stops before destroying its display.
        local stopped=not track.IsPlaying and c:GetAttribute("TuckletIdleState")=="Stopped"
        check("Despawn releases track "..i,stopped and (i%2==0 or #a:GetPlayingAnimationTracks()==0),
            {Playing=track.IsPlaying,RetainedQueryCount=#a:GetPlayingAnimationTracks(),State=c:GetAttribute("TuckletIdleState")})
        if i%2==0 then
            c.Parent=workspace service.Start(c)
            assert(await(function() return c:GetAttribute("TuckletIdleState")~="Loading" end,6))
            check("Reparent restarts one active track "..i,#a:GetPlayingAnimationTracks()==1)
            service.Stop(c)
        end
        c:Destroy()
    end
    check("Stable creature IDs stagger playback",phases[1]~=phases[2] and phases[2]~=phases[3],phases)
    local canceled=clone("Assignment00610Canceled")
    local ca=canceled:FindFirstChildWhichIsA("Animator",true) :: Animator
    service.Start(canceled) service.Stop(canceled) RunService.Heartbeat:Wait()
    check("Stop before deferred load owns no track",#ca:GetPlayingAnimationTracks()==0 and canceled:GetAttribute("TuckletIdleState")=="Stopped")
    service.Stop(canceled)
    check("Repeated Stop is safe",#ca:GetPlayingAnimationTracks()==0)
    canceled:Destroy()
    local wrong=clone("Assignment00610WrongRig")
    wrong:FindFirstChild("Puff",true):Destroy()
    local accepted=service.Start(wrong)
    check("Missing bone fails safely",not accepted and wrong:GetAttribute("TuckletIdleState")=="Failed") wrong:Destroy()
    local scale=clone("Assignment00610WrongScale") scale:ScaleTo(1)
    accepted=service.Start(scale)
    check("Wrong canonical scale fails safely",not accepted and scale:GetAttribute("TuckletIdleState")=="Failed") scale:Destroy()
    local assets=game.ServerStorage.NightmareAnimations
    assets.Name="Assignment00610HiddenAnimations"
    local missing=clone("Assignment00610MissingClip") service.Start(missing)
    assert(await(function() return missing:GetAttribute("TuckletIdleState")~="Loading" end,6))
    check("Missing clip fails without blocking gameplay",missing:GetAttribute("TuckletIdleState")=="Failed" and #missing:FindFirstChildWhichIsA("Animator",true):GetPlayingAnimationTracks()==0)
    assets.Name="NightmareAnimations" missing:Destroy()
    local recovered=clone("Assignment00610Recovery") service.Start(recovered)
    assert(await(function() return recovered:GetAttribute("TuckletIdleState")~="Loading" end,6))
    check("Subsequent spawn recovers after missing clip",recovered:GetAttribute("TuckletIdleState")=="Playing") recovered:Destroy()
    check("Original display survives unrelated failures",original.IsPlaying and #animator:GetPlayingAnimationTracks()==1)
    local variants=game.ServerStorage:FindFirstChild("Assignment00610FailureVariants")
    assert(variants,"Failure fixture modules required")
    for _,folder in variants:GetChildren() do
        local variant=require(folder.CreatureAnimationService)
        local c=clone("Assignment00610"..folder.Name)
        variant.Start(c)
        assert(await(function() return c:GetAttribute("TuckletIdleState")=="Failed" end,2),folder.Name.." did not fail")
        local a=c:FindFirstChildWhichIsA("Animator",true) :: Animator
        local start=os.clock()
        while os.clock()-start<0.2 do RunService.Heartbeat:Wait() end
        check("Injected failure cleanup "..folder.Name,c:GetAttribute("TuckletIdleState")=="Failed" and #a:GetPlayingAnimationTracks()==0,c:GetAttribute("TuckletIdleError"))
        c:Destroy()
    end
    result.Config=config result.Status="Complete" save()
end)
if not ok then result.Status="Failed" result.Error=tostring(failure) save() end
