--!strict
-- Local test harness entrypoint. It intentionally runs only in Studio and is excluded from production by default.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end

local Players = game:GetService("Players")
local ProfileService = require(game.ServerScriptService.NightmareServer.ProfileService)
local MockPersistence = require(game.ServerScriptService.NightmareServer.MockPersistence)

local PersistenceTests = {}

function PersistenceTests.Run(player: Player)
	assert(ProfileService.TestReset(), "reset requires no loaded profiles")
	local ok, err = ProfileService.Load(player)
	assert(ok, tostring(err))
	local fresh = ProfileService.Get(player)
	assert(fresh and fresh.Coins == 100 and fresh.StarterEggAvailable, "fresh profile should initialize once")
	local saveOk = ProfileService.Mutate(player, function(data) data.Coins -= 100; data.StarterEggAvailable = false; data.StarterHatched = true; data.Creatures.C_TEST = {SpeciesId = "NM001", Bound = true}; return true, nil, nil end)
	assert(saveOk, "starter hatch mutation should save")
	local hatchRecord = ProfileService.TestRecord(player.UserId)
	assert(hatchRecord.Coins == 0 and hatchRecord.Creatures.C_TEST ~= nil, "hatch is committed as one profile update")
	local duplicate = ProfileService.Mutate(player, function(data) if data.StarterHatched then return false, "AlreadyHatched", nil end; return true, nil, nil end)
	assert(not duplicate, "repeated hatch should be rejected")
	assert(ProfileService.TestFailNext("Save", 1), "should inject one save fault")
	local failed = ProfileService.Mutate(player, function(data) data.Coins += 5; return true, nil, nil end)
	assert(failed, "transient save fault should retry")
	assert(ProfileService.TestAmbiguousNextSave(), "should inject ambiguous result")
	local ambiguous = ProfileService.Mutate(player, function(data) data.Coins += 1; return true, nil, nil end)
	assert(ambiguous, "ambiguous result should reconcile")
	local record = ProfileService.TestRecord(player.UserId)
	assert(record.Coins == 6, "ambiguous/retry writes must apply once")
	local fixture = {SchemaVersion=1,Revision=0,Coins=1,StarterEggAvailable=true,StarterHatched=false,Creatures={TEST_ONLY_X={SpeciesId="NM001",Bound=false,TestFixture=true}},Placements={},Receipts={}}
	assert(not ProfileService.TestSave(player, fixture), "fixture serialization should be rejected")
	assert(ProfileService.TestRecord(player.UserId).Creatures.TEST_ONLY_X == nil, "fixture must never serialize")
	assert(ProfileService.Close(player), "profile departure should flush and release")
	assert(not ProfileService.TestHasLease(player), "departure clears loaded state after release")
	local loadedAgain = ProfileService.Load(player)
	assert(loadedAgain and ProfileService.Get(player).Coins == 6, "existing profile should reload")
	local shutdown = ProfileService.Shutdown()
	assert(shutdown, "shutdown should flush and release")
	return {Fresh=true, HatchOnce=true, Retry=true, Ambiguous=true, FixtureIsolation=true, Departure=true, Reload=true, Shutdown=true}
end

return PersistenceTests
