-- Install a ModuleScript named ProcessSeed under UnitTest before Play.
-- Its return value is the exact Record exported by ProcessWrite through JSON.
assert(game.PlaceId == 0 and game.GameId == 0 and game.RunService:IsRunning())
local root = game.ServerStorage.UnitTest
local folder = root.NativeTemplate:Clone()
folder.Name = "ProcessReader"
folder.Parent = root
local store = require(folder.FakeStore).instance
store.records["Review_-612500"] = require(root.ProcessSeed)
-- Explicit simulated expiry. This is not a Roblox lease timing measurement.
store.Now = 2000
local profile = require(folder.ProfileService)
local player = {UserId = -612500}
assert(profile.Load(player))
local before = profile.Get(player)
assert(before.Coins == 103 and before.Revision == 2 and before.Creatures.PROCESS_REWARD)
local invoked = false
local success, reason, result = profile.Mutate(player, function()
    invoked = true
    return true
end, {Id = "PROCESS_OPERATION", Fingerprint = "ProcessPurchase:v1"})
assert(success and not invoked and result == "PROCESS_REWARD", tostring(reason))
assert(profile.Reconcile(player) and profile.Reconcile(player))
assert(profile.AddIncome(player, 7) and profile.Flush(player))
local after = profile.Get(player)
assert(after.Coins == 110 and after.Revision == 3)
local count = 0
for _ in pairs(after.Creatures) do count += 1 end
assert(count == 1)
assert(profile.Close(player))
local stored = store:record("Review_-612500")
assert(stored.Writer.Released and stored.IncomeLedger.Total == 20 and stored.IncomeLedger.Applied == 20)
return {Status = "Restored", Coins = stored.Coins, Revision = stored.Revision,
    ReceiptResult = result, TransformInvoked = invoked, CreatureCount = count,
    LedgerTotal = stored.IncomeLedger.Total, LedgerApplied = stored.IncomeLedger.Applied,
    SimulatedExpiry = true, SimulatedStore = true}
