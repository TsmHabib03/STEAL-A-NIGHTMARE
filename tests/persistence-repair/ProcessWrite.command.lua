-- Local generated harness only. Intentionally leave the last response unresolved.
assert(game.PlaceId == 0 and game.GameId == 0 and game.RunService:IsRunning())
local root = game.ServerStorage.UnitTest
local folder = root.NativeTemplate:Clone()
folder.Name = "ProcessWriter"
folder.Parent = root
local store = require(folder.FakeStore).instance
local profile = require(folder.ProfileService)
local player = {UserId = -612500}
assert(profile.Load(player))
assert(profile.AddIncome(player, 13))
assert(profile.Flush(player))
local original = store.UpdateAsync
local blocked = false
function store:UpdateAsync(key, callback)
    if blocked then error("Injected process loss of response and reconciliation") end
    local result = original(self, key, callback)
    if result and result.Revision == 2 then
        blocked = true
        error("Injected lost response after storage side effect")
    end
    return result
end
local success, reason = profile.Mutate(player, function(data)
    data.Coins -= 10
    data.Creatures.PROCESS_REWARD = {SpeciesId = "NM001", Bound = false}
    return true, nil, "PROCESS_REWARD"
end, {Id = "PROCESS_OPERATION", Fingerprint = "ProcessPurchase:v1"})
local stored = store:record("Review_-612500")
assert(not success and reason == "Unknown")
assert(profile.Get(player).Revision == 1 and stored.Revision == 2)
assert(stored.Coins == 103 and stored.Receipts.PROCESS_OPERATION.Result == "PROCESS_REWARD")
return {Status = "Exported", Record = stored, LocalRevision = profile.Get(player).Revision,
    WriteAccepted = success, WriteReason = reason, SimulatedStore = true}
