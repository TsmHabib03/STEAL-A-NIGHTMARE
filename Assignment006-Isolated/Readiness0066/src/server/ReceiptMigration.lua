--!strict
-- Only CollectionService's proven starter-hatch string format is migratable.
local Migration = {}
local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {} for key, item in pairs(value) do result[key] = clone(item) end return result
end
local function proof(data: any, result: any): boolean
	if type(result) ~= "string" or result == "" or not data.StarterHatched or data.StarterEggAvailable then return false end
	local creature = data.Creatures[result]
	if type(creature) ~= "table" or creature.SpeciesId ~= "NM001" or creature.Bound ~= true then return false end
	local bound = 0 for _, item in pairs(data.Creatures) do if item.Bound then bound += 1 end end
	return bound == 1
end
function Migration.plan(data: any): (any?, number, string?)
	local result, count = clone(data), 0
	for id, receipt in pairs(data.Receipts) do
		if type(id) ~= "string" or #id == 0 or #id > 80 then return nil, 0, "InvalidReceipt" end
		if type(receipt) == "string" then
			if not proof(data, receipt) then return nil, 0, "AmbiguousLegacyReceipt" end
			count += 1
			result.Receipts[id] = {SchemaVersion = 2, Fingerprint = "HatchStarter:v1", Result = receipt,
				MigrationRevision = data.Revision + 1, Legacy = {Format = "HatchStarterStringV1", Value = receipt}}
		elseif type(receipt) ~= "table" or type(receipt.Fingerprint) ~= "string" or receipt.Fingerprint == "" then
			return nil, 0, "InvalidReceipt"
		elseif receipt.SchemaVersion == 2 then
			if receipt.Fingerprint ~= "HatchStarter:v1" or type(receipt.Legacy) ~= "table"
				or receipt.Legacy.Format ~= "HatchStarterStringV1" or receipt.Legacy.Value ~= receipt.Result
				or not proof(data, receipt.Result) or type(receipt.MigrationRevision) ~= "number"
				or receipt.MigrationRevision % 1 ~= 0 or receipt.MigrationRevision < 1
				or receipt.MigrationRevision > data.Revision then return nil, 0, "InvalidReceipt" end
		elseif receipt.SchemaVersion ~= nil or type(receipt.Revision) ~= "number" or receipt.Revision % 1 ~= 0
			or receipt.Revision < 1 or receipt.Revision > data.Revision then return nil, 0, "InvalidReceipt" end
	end
	return result, count, nil
end
function Migration.replayable(data: any, receipt: any, fingerprint: string): boolean
	if type(receipt) ~= "table" or receipt.Fingerprint ~= fingerprint then return false end
	if receipt.SchemaVersion == 2 then
		local checked = Migration.plan(data)
		return checked ~= nil
	end
	return receipt.SchemaVersion == nil and type(receipt.Revision) == "number" and receipt.Revision % 1 == 0
		and receipt.Revision >= 1 and receipt.Revision <= data.Revision
end
return Migration
