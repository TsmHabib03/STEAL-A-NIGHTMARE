--!strict
-- Test-only registry. A fresh store belongs to one case. Multiple cloned service
-- modules may share that store to simulate sessions, never an actual backend.
local BarrierAdapter = require(script.Parent.BarrierAdapter)
local Registry: any = {stores = {}, nextId = 0}
function Registry.create(): (string, any)
	Registry.nextId += 1
	local id = tostring(Registry.nextId)
	local adapter = BarrierAdapter.new()
	Registry.stores[id] = adapter
	return id, adapter
end
function Registry.get(id: string): any
	local adapter = assert(Registry.stores[id], "unknown test store")
	return adapter
end
function Registry.retire(id: string)
	Registry.stores[id] = nil
end
return Registry
