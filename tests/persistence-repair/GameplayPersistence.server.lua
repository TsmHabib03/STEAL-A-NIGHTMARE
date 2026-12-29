--!strict
-- Normal server Script in the disposable gameplay copy. No live backend is used.
assert(game.PlaceId == 0 and game.GameId == 0 and game.RunService:IsStudio())
local folder = game.ServerScriptService.NightmareServer
assert(require(folder.StorageConfig).Adapter == "Mock")
local service = require(folder.ProfileService)
local output = Instance.new("StringValue")
output.Name = "Assignment00612GameplayPersistence"
output.Parent = game.ReplicatedStorage
local result: any = {Status = "Waiting"}
local function save() output.Value = game.HttpService:JSONEncode(result) end
save()
local ok, failure = pcall(function()
    local player: Player? = nil
    local deadline = os.clock() + 90
    repeat
        player = game.Players:GetPlayers()[1]
        local data = player and service.Get(player)
        if data and data.StarterHatched and next(data.Placements) ~= nil then break end
        assert(os.clock() < deadline, "Gameplay hatch and placement deadline")
        game.RunService.Heartbeat:Wait()
    until false
    local p = player :: Player
    deadline = os.clock() + 25
    repeat
        local data = service.Get(p)
        if data and data.Coins > 0 then break end
        assert(os.clock() < deadline, "Income acknowledgement deadline")
        game.RunService.Heartbeat:Wait()
    until false
    local before = service.Get(p)
    result.BeforeCoins, result.BeforeRevision = before.Coins, before.Revision
    local checkpoint, reason
    deadline = os.clock() + 5
    repeat
        checkpoint, reason = service.Checkpoint(p)
        if checkpoint then break end
        assert(os.clock() < deadline, "Checkpoint did not settle " .. tostring(reason))
        game.RunService.Heartbeat:Wait()
    until false
    local after = service.Get(p)
    local count = 0
    for _ in after.Creatures do count += 1 end
    assert(after.Coins >= result.BeforeCoins and count == 1)
    result.AfterCoins, result.AfterRevision = after.Coins, after.Revision
    result.Checkpoint, result.CreatureCount, result.Status = checkpoint, count, "Complete"
end)
if not ok then result.Status, result.Error = "Failed", tostring(failure) end
save()
