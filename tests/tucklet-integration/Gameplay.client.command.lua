--!strict
-- Fresh single-player Client Play Command Bar. Exercises ordinary gameplay.
local r=game.ReplicatedStorage:WaitForChild("NightmareRemotes",5):WaitForChild("Request",5) :: RemoteFunction
local config=require(game.ReplicatedStorage.NightmareShared.GameConfig)
local initial=r:InvokeServer({Action="GetState"})
local hatch=r:InvokeServer({Action="HatchStarter",OperationId="00610-verified-starter"})
assert(hatch.Ok,hatch.Message)
local deadline=os.clock()+config.RequestCooldownSeconds
repeat game.RunService.Heartbeat:Wait() until os.clock()>deadline
local start=os.clock()
local placed=r:InvokeServer({Action="Place",CreatureId=hatch.State.Creatures[1].Id,Slot=1})
assert(placed.Ok,placed.Message)
shared.Assignment00610Gameplay={Initial=initial,Hatch=hatch,Placement=placed,PlacementSeconds=os.clock()-start}
return shared.Assignment00610Gameplay
