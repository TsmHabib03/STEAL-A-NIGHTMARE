--!strict
-- Client Play Command Bar. Samples real Animator output without writing bones.
local creatureId=shared.Assignment00610Gameplay.Hatch.State.Creatures[1].Id
local m=workspace:WaitForChild("Displayed_"..creatureId,5) :: Model
local a=m:FindFirstChildWhichIsA("Animator",true) :: Animator
local track=a:GetPlayingAnimationTracks()[1]
assert(track and track.Length==4,"Automatic Candidate01 track required")
local initial=m:GetPivot()
local result: any={Samples=0,Wraps=0,MaximumPivotDelta=0,BoneMaximumDelta={},MinimumTracks=100,MaximumTracks=0,Seams={},PhaseSamples={},InitialPivot={initial:GetComponents()},Length=track.Length,Priority=tostring(track.Priority),Looped=track.Looped}
local baseline={}
for _,b in m:GetDescendants() do if b:IsA("Bone") then baseline[b.Name]=b.Transform result.BoneMaximumDelta[b.Name]=0 end end
local function delta(x: CFrame,y: CFrame): number
    local maximum=0 local u,v={x:GetComponents()},{y:GetComponents()}
    for i,n in u do maximum=math.max(maximum,math.abs(n-v[i])) end
    return maximum
end
local last=track.TimePosition
local start=os.clock()
local connection: RBXScriptConnection
connection=game.RunService.PreSimulation:Connect(function()
    if not m.Parent then connection:Disconnect() result.Status="Despawned" return end
    result.Samples+=1 local count=#a:GetPlayingAnimationTracks()
    result.MinimumTracks=math.min(result.MinimumTracks,count) result.MaximumTracks=math.max(result.MaximumTracks,count)
    result.MaximumPivotDelta=math.max(result.MaximumPivotDelta,delta(initial,m:GetPivot()))
    for _,b in m:GetDescendants() do
        if b:IsA("Bone") then result.BoneMaximumDelta[b.Name]=math.max(result.BoneMaximumDelta[b.Name],delta(b.Transform,baseline[b.Name])) end
    end
    local t=track.TimePosition
    if t<last then result.Wraps+=1 table.insert(result.Seams,{Time=t,Puff={m:FindFirstChild("Puff",true).Transform:GetComponents()}}) end
    if result.Samples%24==0 then table.insert(result.PhaseSamples,{Time=t,Puff={m:FindFirstChild("Puff",true).Transform:GetComponents()},Weight=track.WeightCurrent}) end
    last=t
    if result.Wraps>=3 or os.clock()-start>14 then
        connection:Disconnect() result.Status=if result.Wraps>=3 then "Complete" else "Timeout" result.Elapsed=os.clock()-start
    end
end)
shared.Assignment00610Observation=result
return {Observation="Started",Tracks=#a:GetPlayingAnimationTracks(),Length=track.Length,State=m:GetAttribute("TuckletIdleState")}
