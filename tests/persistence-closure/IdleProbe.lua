--!strict
-- Execute only in Play on an inspected disposable FULLMAP copy.
-- Registers the existing local clip. It creates no replacement motion or asset.
local Probe = {Status = "Idle"}
local HttpService = game:GetService("HttpService")
local function tracks(model: Model): any
	local animator = model:FindFirstChildWhichIsA("Animator", true)
	local result = {}
	if animator then
		for _, track in animator:GetPlayingAnimationTracks() do
			table.insert(result, {Playing = track.IsPlaying, Length = track.Length, Time = track.TimePosition,
				Priority = tostring(track.Priority), Looped = track.Looped})
		end
	end
	return result
end
local function delta(a: CFrame, b: CFrame): number
	local first, second = {a:GetComponents()}, {b:GetComponents()}
	local maximum = 0
	for index, value in first do maximum = math.max(maximum, math.abs(value - second[index])) end
	return maximum
end
function Probe.start(): any
	assert(game:GetService("RunService"):IsRunning(), "Play is required")
	assert(Probe.Status == "Idle", "probe already started")
	local storage = game:GetService("ServerStorage")
	local template = storage.NightmareAssets.Creatures.NM001_Tucklet_v003
	local sequence = storage.RBX_ANIMSAVES.NM001_Tucklet_v003["NM001_Tucklet_v003.001"]
	local poses, names, frames = {}, {}, sequence:GetKeyframes()
	for _, frame in frames do
		for _, pose in frame:GetDescendants() do
			if pose:IsA("Pose") then
				local item = poses[pose.Name] or {First = pose.CFrame, Count = 0, MaximumDelta = 0}
				item.Count += 1 item.MaximumDelta = math.max(item.MaximumDelta, delta(item.First, pose.CFrame))
				poses[pose.Name] = item names[pose.Name] = true
			end
		end
	end
	local serialPoses = {}
	for name, item in poses do serialPoses[name] = {Count = item.Count, MaximumDelta = item.MaximumDelta} end
	local original = {}
	for _, model in workspace:GetChildren() do
		if model:IsA("Model") and string.sub(model.Name, 1, 10) == "Displayed_" then
			local box, size = model:GetBoundingBox()
			local marker = workspace:FindFirstChild("Pedestal_Position_01", true)
			table.insert(original, {Path = model:GetFullName(), Tracks = tracks(model), Bounds = {size.X, size.Y, size.Z},
				Gap = marker and box.Position.Y - size.Y / 2 - (marker.Position.Y + marker.Size.Y / 2)})
		end
	end
	local model = template:Clone()
	model.Name = "Assignment0065_IdleProbe"
	local marker = workspace:FindFirstChild("Pedestal_Position_02", true)
	assert(marker and marker:IsA("BasePart"), "second pedestal missing")
	model:PivotTo(marker.CFrame * CFrame.new(0, marker.Size.Y / 2, 0))
	model.Parent = workspace
	local animator = assert(model:FindFirstChildWhichIsA("Animator", true), "Animator missing")
	local bones, parts, refs, missing = {}, {}, {}, {}
	for _, item in model:GetDescendants() do
		if item:IsA("Bone") then table.insert(bones, item.Name) end
		if item:IsA("BasePart") then table.insert(parts, {Name = item.Name, Anchored = item.Anchored,
			CanCollide = item.CanCollide, Massless = item.Massless}) end
		if item:IsA("Animation") then table.insert(refs, {Name = item.Name, Id = item.AnimationId}) end
	end
	for name in names do if not model:FindFirstChild(name, true) then table.insert(missing, name) end end
	local clipId = game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(sequence)
	local animation = Instance.new("Animation") animation.AnimationId = clipId
	local track = animator:LoadAnimation(animation)
	track.Priority = Enum.AnimationPriority.Idle track.Looped = true track:Play(0)
	Probe.Model, Probe.Track, Probe.Animation = model, track, animation
	Probe.Result = {OriginalDisplays = original, PoseData = serialPoses, Keyframes = #frames,
		SavedPriority = tostring(sequence.Priority), SavedLoop = sequence.Loop,
		Bones = bones, MissingPoseTargets = missing, Parts = parts, AnimationReferences = refs,
		SampleCount = 0, BoneMaximumDelta = {}, LocalRegistrationOnly = true, ReplicationVerified = false}
	Probe.Status = "Running"
	task.spawn(function()
		local first, started = {}, os.clock()
		local observedLength = false
		while os.clock() - started < 6 do
			game:GetService("RunService").Heartbeat:Wait()
			if track.Length > 0 then observedLength = true end
			for _, item in model:GetDescendants() do
				if item:IsA("Bone") then
					first[item.Name] = first[item.Name] or item.Transform
					Probe.Result.BoneMaximumDelta[item.Name] = math.max(Probe.Result.BoneMaximumDelta[item.Name] or 0,
						delta(first[item.Name], item.Transform))
				end
			end
			Probe.Result.SampleCount += 1
			if observedLength and os.clock() - started >= track.Length + 0.25 then break end
		end
		Probe.Result.Tracks = tracks(model)
		Probe.Result.Elapsed = os.clock() - started
		Probe.Status = if observedLength then "Complete" else "LoadFailed"
	end)
	return Probe.poll()
end
function Probe.poll(): any return HttpService:JSONDecode(HttpService:JSONEncode({Status = Probe.Status, Result = Probe.Result})) end
function Probe.stop()
	assert(Probe.Status ~= "Running", "probe still sampling")
	Probe.Track:Stop(0) Probe.Model:Destroy() Probe.Animation:Destroy()
end
return Probe
