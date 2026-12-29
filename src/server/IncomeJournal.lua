--!strict
-- Same-key durable income watermark. Gameplay revisions remain independent.
local Journal = {}
local function clone(value: any): any
	if type(value) ~= "table" then return value end
	local result = {} for key, item in pairs(value) do result[key] = clone(item) end return result
end
function Journal.integer(value: any): boolean
	return type(value) == "number" and value >= 0 and value <= 9007199254740991 and value % 1 == 0
end
function Journal.read(record: any): any
	local value = record.IncomeLedger
	if value == nil then return {Total = 0, Applied = 0, Sequence = 0, Amount = 0, Token = "", Generation = 0} end
	assert(type(value) == "table" and Journal.integer(value.Total) and Journal.integer(value.Applied)
		and value.Applied <= value.Total and Journal.integer(value.Sequence) and Journal.integer(value.Amount)
		and type(value.Token) == "string" and Journal.integer(value.Generation), "InvalidIncomeLedger")
	return clone(value)
end
function Journal.credit(old: any, token: string, generation: number, sequence: number, amount: number): any?
	if not Journal.integer(sequence) or sequence < 1 or not Journal.integer(amount) or amount < 1 then return nil end
	local ledger = Journal.read(old)
	local sameStream = ledger.Token == token and ledger.Generation == generation
	if sameStream and sequence == ledger.Sequence then
		return if ledger.Amount == amount then clone(old) else nil
	end
	local previous = if sameStream then ledger.Sequence else 0
	if sequence ~= previous + 1 or not Journal.integer(ledger.Total + amount)
		or not Journal.integer(old.Coins + ledger.Total - ledger.Applied + amount) then return nil end
	ledger.Total += amount
	ledger.Token, ledger.Generation, ledger.Sequence, ledger.Amount = token, generation, sequence, amount
	local result = clone(old) result.IncomeLedger = ledger return result
end
function Journal.merge(old: any, proposed: any, snapshot: number?): any?
	local result = clone(proposed)
	if old.IncomeLedger == nil and snapshot == nil then return result end
	local ledger = Journal.read(old)
	if not Journal.integer(snapshot) or snapshot < ledger.Applied or snapshot > ledger.Total then return nil end
	if not Journal.integer(proposed.Coins + ledger.Total - snapshot) then return nil end
	ledger.Applied = snapshot result.IncomeLedger = ledger return result
end
return Journal
