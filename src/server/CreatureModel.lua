--!strict
local ServerStorage = game:GetService("ServerStorage")
local CreatureModel = {}

function CreatureModel.Create(instanceId: string): Model?
	-- A display failure must never interrupt a committed placement or its receipt.
	local assets = ServerStorage:FindFirstChild("NightmareAssets")
	local folder = assets and assets:FindFirstChild("Creatures")
	local template = folder and folder:FindFirstChild("NM001_Tucklet_v003")
	if not template or not template:IsA("Model") or not template.Archivable
		or not template:FindFirstChildWhichIsA("MeshPart", true) then
		warn("Missing or invalid NM001_Tucklet_v003 display template for " .. instanceId)
		return nil
	end

	local model = template:Clone()
	model.Name = "Tucklet_" .. instanceId
	model:SetAttribute("CreatureId", instanceId)
	model:SetAttribute("SpeciesId", "NM001")
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = true
		end
	end
	return model
end

return CreatureModel
