--!strict
-- Contract checks for integration readiness. Known failures stay visible.
local Fixture = require(script.Parent.Parent.Fixture)
return function(t: any)
	local expect = t.expect
	local function assertOk(ok: boolean, err: string?) assert(ok, tostring(err)) end
	local function current(f: any): any return f.service.Get(f.player) end

	-- The real production mock can execute a normal candidate debit and checkpoint.
	t.test("J01 production Mock supports candidate debit and Flush", function()
		local f = Fixture.new(t, "RealMockTemplate")
		assertOk(f:debit())
		f.service.AddIncome(f.player, 7)
		assertOk(f.service.Flush(f.player))
		expect.equal(current(f).Coins, 7)
		expect.equal(current(f).Revision, 2)
		t.note("real Mock debit and Flush returned success at revision 2")
	end)

	-- A successful native-adapter write must be accepted by the candidate service.
	t.test("J02 candidate accepts DataStoreAdapter committed gameplay record", function()
		local f = Fixture.new(t, "NativeTemplate")
		f.abandoned = true
		local ok, err = f:debit()
		local stored = f.adapter:record(f.player.UserId)
		t.note(string.format("returned=%s error=%s liveRevision=%d storedRevision=%d liveCoins=%d storedCoins=%d", tostring(ok), tostring(err), current(f).Revision, stored.Revision, current(f).Coins, stored.Coins))
		assertOk(ok, err)
		expect.equal(current(f).Revision, stored.Revision)
	end)

	-- A release response lost after its side effect must tolerate Close retry.
	t.test("J03 DataStoreAdapter Release is idempotent after ambiguous success", function()
		local f = Fixture.new(t, "NativeTemplate")
		f.abandoned = true
		f.adapter.reviewStore.throwAfterNext = true
		local first, firstError = f.service.Close(f.player)
		local second, secondError = f.service.Close(f.player)
		t.note(string.format("first=%s/%s retry=%s/%s retained=%s", tostring(first), tostring(firstError), tostring(second), tostring(secondError), tostring(current(f) ~= nil)))
		expect.falsy(first)
		assertOk(second, secondError)
		expect.equal(current(f), nil)
	end)

	-- A new server's local generation counter must not strand a released profile.
	t.test("J04 released DataStore record permits a fresh server generation", function()
		local f = Fixture.new(t, "NativeTemplate")
		assertOk(f.service.Close(f.player))
		local status = f.adapter:Acquire(f.player.UserId, "NEW_SERVER_TOKEN", 1, 120)
		t.note("fresh-server acquisition=" .. tostring(status))
		expect.equal(status, "Committed")
	end)

	-- An acquisition already in flight must not install a usable profile after shutdown.
	t.test("J05 Shutdown prevents an in flight Load from becoming writable", function()
		local f = Fixture.new(t, nil, {skipLoad = true, configure = function(adapter: any)
			adapter:plan("load", "Committed", true, "Acquire")
		end})
		local job = f:start("held load", function() return f.service.Load(f.player) end)
		f.adapter:awaitEntered("load")
		local shutdown = f.service.Shutdown()
		f.adapter:release("load")
		local loaded, loadError = f:await(job)
		local writable = false
		if loaded then
			f.adapter:plan("after-shutdown", "Committed")
			writable = f.service.Mutate(f.player, function(data: any) data.Coins -= 1 return true, nil, nil end)
		end
		t.note(string.format("shutdown=%s loaded=%s loadError=%s writable=%s", tostring(shutdown), tostring(loaded), tostring(loadError), tostring(writable)))
		expect.falsy(loaded)
		expect.falsy(writable)
	end)

	-- Persisted legacy string receipts need an explicit migration before new lookup.
	t.test("J06 legacy hatch receipt replays through proposed operation API", function()
		local f = Fixture.new(t)
		f.adapter:plan("legacy", "Committed")
		assertOk(f.service.Mutate(f.player, function(data: any)
			data.Coins -= 10 data.Receipts.LEGACY = "saved-result" return true, nil, "saved-result"
		end))
		local invoked = false
		local ok, err = f.service.Mutate(f.player, function(_data: any)
			invoked = true return false, "UnexpectedReplay", nil
		end, {Id = "LEGACY", Fingerprint = "HatchStarter:v1"})
		t.note(string.format("legacy replay=%s/%s transformInvoked=%s", tostring(ok), tostring(err), tostring(invoked)))
		assertOk(ok, err)
		expect.falsy(invoked)
	end)

	-- A released writer must be fenced in the real mock, as it is in BarrierAdapter.
	t.test("J07 production Mock rejects Update after Release", function()
		local f = Fixture.new(t, "RealMockTemplate")
		f.abandoned = true
		local status, data = f.adapter:Acquire(-999, "RELEASE_TEST", 1, 120)
		expect.equal(status, "Committed")
		expect.equal(f.adapter:Release(-999, "RELEASE_TEST", 1), "Committed")
		data.Writer = nil
		local update = f.adapter:Update(-999, "RELEASE_TEST", 1, 0, data)
		t.note("post-release Update=" .. tostring(update))
		expect.equal(update, "Conflict")
	end)

	-- Native UpdateAsync callbacks must preserve key associations and metadata.
	t.test("J08 DataStoreAdapter preserves existing user IDs and metadata", function()
		local f = Fixture.new(t, "NativeTemplate")
		local key = "Review_" .. tostring(f.player.UserId)
		f.adapter.reviewStore.users[key] = {12345}
		f.adapter.reviewStore.metadata[key] = {ReviewMarker = "keep"}
		local stored = f.adapter:record(f.player.UserId)
		local status = f.adapter:Acquire(f.player.UserId, stored.Writer.Token, stored.Writer.Generation, 120)
		t.note(string.format("Acquire=%s retainedUserIds=%d retainedMetadata=%s", tostring(status), #f.adapter.reviewStore.users[key], tostring(f.adapter.reviewStore.metadata[key].ReviewMarker)))
		expect.equal(#f.adapter.reviewStore.users[key], 1)
		expect.equal(f.adapter.reviewStore.metadata[key].ReviewMarker, "keep")
	end)
end
