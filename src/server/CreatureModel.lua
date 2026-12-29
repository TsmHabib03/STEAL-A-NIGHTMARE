--!strict
local CreatureModel = {}

function CreatureModel.Create(instanceId: string): Model
	local model = Instance.new("Model")
	model.Name = "Tucklet_" .. instanceId
	model:SetAttribute("CreatureId", instanceId)
	model:SetAttribute("SpeciesId", "NM001")

	local body = Instance.new("Part")
	body.Name = "QuiltBody"
	body.Size = Vector3.new(5, 2.6, 4)
	body.Color = Color3.fromRGB(126, 119, 164)
	body.Material = Enum.Material.Fabric
	body.Shape = Enum.PartType.Block
	body.Anchored = true
	body.CanCollide = false
	body.TopSurface = Enum.SurfaceType.Smooth
	body.BottomSurface = Enum.SurfaceType.Smooth
	body.Parent = model

	local corner = Instance.new("Part")
	corner.Name = "StitchedCorner"
	corner.Size = Vector3.new(1.2, 1.1, 1.2)
	corner.Color = Color3.fromRGB(210, 199, 225)
	corner.Material = Enum.Material.Fabric
	corner.Anchored = true
	corner.CanCollide = false
	corner.Parent = model

	local face = Instance.new("Part")
	face.Name = "ButtonEyes"
	face.Size = Vector3.new(1.35, 0.35, 0.18)
	face.Color = Color3.fromRGB(35, 30, 48)
	face.Material = Enum.Material.SmoothPlastic
	face.Anchored = true
	face.CanCollide = false
	face.Parent = model

	model.PrimaryPart = body
	corner.CFrame = body.CFrame * CFrame.new(-1.75, 1.55, -0.45) * CFrame.Angles(0, 0, math.rad(-18))
	face.CFrame = body.CFrame * CFrame.new(0, 0.45, -2.08)
	return model
end

return CreatureModel
