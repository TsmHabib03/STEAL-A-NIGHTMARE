--!strict
-- In-memory adapter for Studio and deterministic local tests. Never durable.
local MockPersistence = {}
local records: {[number]: any} = {}
local failures = {Load = 0, Save = 0, Release = 0}
local function copy(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[copy(key)] = copy(item) end
	return result
end
local controls: {[number]: BindableEvent} = {}
local delaySeconds = 0
local ambiguousNext = false
local failNext = false

function MockPersistence.TestReset()
	table.clear(records); failures.Load=0; failures.Save=0; failures.Release=0
	table.clear(controls); delaySeconds=0; ambiguousNext=false; failNext=false
end
function MockPersistence.TestSetWriteYield(seconds: number) delaySeconds=seconds end
function MockPersistence.TestWaitForWrite(userId: number): boolean
	local event=controls[userId]
	if not event then return false end
	event.Event:Wait(); controls[userId]=nil; return true
end
function MockPersistence.TestReleaseWrite(userId: number)
	local event=controls[userId]
	if event then event:Fire() end
end
function MockPersistence.TestFailNextWrite() failNext=true end
function MockPersistence.TestAmbiguousNextWrite() ambiguousNext=true end
function MockPersistence.TestRecord(userId: number) return copy(records[userId]) end



function MockPersistence.Acquire(_self: any, userId: number, token: string, generation: number, leaseSeconds: number): (string, any?)
	if failures.Load > 0 then failures.Load -= 1; return "Unavailable", "Injected load failure" end
	local record = records[userId]
	local now = os.time()
	if record and record.Writer and record.Writer.LeaseExpiresAt == 0 and record.Writer.Token ~= token then record.Writer = nil end
	if record and record.Writer and record.Writer.Token ~= token and (record.Writer.LeaseExpiresAt or 0) > now then return "Conflict", nil end
	if record and record.Writer and record.Writer.Token == token and record.Writer.Generation == generation then return "Committed", copy(record) end
	if not record then
		record = {SchemaVersion = 1, Revision = 0, Coins = 100, StarterEggAvailable = true, StarterHatched = false, Creatures = {}, Placements = {}, Receipts = {}}
	end
	record = copy(record)
	record.Writer = {Token = token, Generation = generation, LeaseExpiresAt = now + leaseSeconds}
	record.Revision = record.Revision or 0
	records[userId] = copy(record)
	return "Committed", record
end

function MockPersistence.Update(_self: any, userId: number, token: string, generation: number, expectedRevision: number, nextRecord: any): (string, any?)
	local record = records[userId]
	if not record or not record.Writer or record.Writer.Token ~= token or record.Writer.Generation ~= generation then return "Conflict", nil end
	if record.Revision ~= expectedRevision then return "Conflict", nil end
	if delaySeconds > 0 then
		local gate=Instance.new("BindableEvent")
		controls[userId]=gate
		task.delay(delaySeconds,function() if controls[userId]==gate then gate:Fire() end end)
		gate.Event:Wait(); gate:Destroy(); controls[userId]=nil; delaySeconds=0
	end
	if failNext then failNext=false; return "Unavailable", "Injected save failure" end
	if failures.Save > 0 then failures.Save -= 1; return "Unavailable", "Injected save failure" end
	local saved = copy(nextRecord)
	saved.Revision = expectedRevision + 1
	saved.Writer = copy(record.Writer)
	saved.Writer.LeaseExpiresAt = os.time() + 120
	records[userId] = copy(saved)
	if ambiguousNext then ambiguousNext=false; return "Unknown", "Injected ambiguous result" end
	return "Committed", saved
end

function MockPersistence.Release(_self: any, userId: number, token: string, generation: number): string
	local record = records[userId]
	if not record or not record.Writer or record.Writer.Token ~= token or record.Writer.Generation ~= generation then return "Conflict" end
	if failures.Release > 0 then failures.Release -= 1; return "Unavailable" end
	record.Writer.LeaseExpiresAt = 0
	records[userId] = copy(record)
	return "Committed"
end

return MockPersistence
