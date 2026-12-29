--!strict
-- Isolated authoring preview only. Data comes from the checked-in candidate JSON.
return function(data: any, model: Model): KeyframeSequence
	assert(game:GetService("RunService"):IsStudio(), "Studio preview only")
	assert(data.name == "NM001_Tucklet_Breathing_TR_0068_Candidate01", "Unexpected candidate")
	assert(#data.frames == 97 and data.duration == 4 and data.fps == 24, "Unexpected timing")
	local modelScale = model:GetScale()
	assert(modelScale > 0 and math.abs(modelScale-data.targetModelScale) < 1e-7, "Canonical model scale mismatch")
	local sequence = Instance.new("KeyframeSequence")
	sequence.Name = data.name
	sequence.Priority = Enum.AnimationPriority.Idle
	sequence.Loop = true
	sequence:SetAttribute("Approval", "REQUIRES_USER_REVIEW_NOT_PRODUCTION")
	sequence:SetAttribute("ApprovedSourceSha256", data.sourceSha256)
	for index, row in data.frames do
		assert(math.abs(row.time-(index-1)/24) < 1e-8, "Unexpected frame time")
		local keyframe = Instance.new("Keyframe")
		keyframe.Name = string.format("Frame_%03d", index-1)
		keyframe.Time = row.time
		local root: Pose? = nil
		for _, name in {"Root", "Puff", "Corner_L", "Corner_R", "Carry"} do
			assert(model:FindFirstChild(name, true), "Candidate rig mismatch " .. name)
			local pose = Instance.new("Pose")
			pose.Name = name
			pose.Weight = 1
			pose.EasingStyle = Enum.PoseEasingStyle.Linear
			pose.EasingDirection = Enum.PoseEasingDirection.In
			assert(#row.poses[name] == 12, "Invalid CFrame data")
			for _, component in row.poses[name] do
				assert(type(component) == "number" and component == component and math.abs(component) < 100,
					"Invalid transform component")
			end
			-- Animator applies the model's canonical scale to translation offsets.
			-- JSON stores desired bone offsets in the already scaled display units.
			local desired = CFrame.new(table.unpack(row.poses[name]))
			pose.CFrame = CFrame.new(desired.Position/modelScale) * desired.Rotation
			pose.Parent = if name == "Root" then keyframe else root
			if name == "Root" then root = pose end
		end
		keyframe.Parent = sequence
	end
	return sequence
end
