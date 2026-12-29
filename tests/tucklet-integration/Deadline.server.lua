--!strict
-- Test-only service clone injects a 5.2-second load using the real five-second config.
local RunService=game:GetService("RunService")
assert(RunService:IsStudio() and game.PlaceId==0)
local service=require(game.ServerStorage.Assignment00610Deadline.CreatureAnimationService)
local output=Instance.new("StringValue") output.Name="Assignment00610Deadline" output.Parent=game.ReplicatedStorage
local m=game.ServerStorage.NightmareAssets.Creatures.NM001_Tucklet_v003:Clone()
m.Name="Assignment00610DeadlineModel" m:SetAttribute("SpeciesId","NM001")
for _,p in m:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false end end
m.Parent=workspace
local start=os.clock()
service.Start(m)
local failedAt: number? = nil
local deadline=start+7
repeat
    RunService.Heartbeat:Wait()
    if not failedAt and m:GetAttribute("TuckletIdleState")=="Failed" then failedAt=os.clock()-start end
until m:GetAttribute("Assignment00610TestLoadReturned") or os.clock()>=deadline
RunService.Heartbeat:Wait()
local animator=m:FindFirstChildWhichIsA("Animator",true) :: Animator
local result={FailedAt=failedAt,LoadReturned=m:GetAttribute("Assignment00610TestLoadReturned")==true,
    FinishedAt=os.clock()-start,State=m:GetAttribute("TuckletIdleState"),Tracks=#animator:GetPlayingAnimationTracks()}
output.Value=game.HttpService:JSONEncode(result)
m:Destroy()
