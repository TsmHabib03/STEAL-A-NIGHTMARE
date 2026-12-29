--!strict
-- Studio-only diagnostic. Samples the approved saved clip without authoring motion.
-- Call start with a placed display and the unchanged saved KeyframeSequence.
local Probe: any = {Status = "Idle"}
local RunService = game:GetService("RunService")
local function delta(a: CFrame, b: CFrame): number
	local x, y = {a:GetComponents()}, {b:GetComponents()}
	local maximum = 0
	for index, value in x do maximum = math.max(maximum, math.abs(value-y[index])) end
	return maximum
end
local function tracks(animator: Animator): any
	local result = {}
	for _, track in animator:GetPlayingAnimationTracks() do
		table.insert(result, {Playing=track.IsPlaying, Length=track.Length, Time=track.TimePosition,
			Looped=track.Looped, Priority=tostring(track.Priority), Weight=track.WeightCurrent})
	end
	return result
end
function Probe.validate(model: Instance?, sequence: Instance?): (boolean, string?)
	if not RunService:IsStudio() or not RunService:IsRunning() then return false, "Studio Play required" end
	if not model or not model:IsA("Model") or not model:IsDescendantOf(workspace) then
		return false, "Placed Model required"
	end
	if not model:FindFirstChildWhichIsA("Animator", true) then return false, "Animator missing" end
	if not sequence or not sequence:IsA("KeyframeSequence") then return false, "KeyframeSequence missing or invalid" end
	if #sequence:GetKeyframes() < 2 then return false, "Insufficient keyframes" end
	return true, nil
end
function Probe.start(model: Model, sequence: KeyframeSequence): any
	assert(Probe.Status == "Idle", "Use a fresh probe for each sampling run")
	local valid, reason = Probe.validate(model, sequence)
	if not valid then Probe.Status="Rejected" Probe.Result={Error=reason} return Probe.poll() end
	local animator = model:FindFirstChildWhichIsA("Animator", true) :: Animator
	local bones, poses, hierarchy, firstFrame = {}, {}, {}, {}
	for _, object in model:GetDescendants() do
		if object:IsA("Bone") then table.insert(bones, object) end
	end
	local frames = sequence:GetKeyframes()
	table.sort(frames, function(a, b) return a.Time < b.Time end)
	for _, frame in frames do
		for _, object in frame:GetDescendants() do
			if object:IsA("Pose") then
				local row = poses[object.Name] or {First=object.CFrame, MaximumDelta=0, Count=0,
					MinimumWeight=object.Weight, MaximumWeight=object.Weight}
				row.MaximumDelta=math.max(row.MaximumDelta, delta(row.First, object.CFrame))
				row.MinimumWeight=math.min(row.MinimumWeight, object.Weight)
				row.MaximumWeight=math.max(row.MaximumWeight, object.Weight)
				row.Count+=1 poses[object.Name]=row
				if frame == frames[1] then table.insert(firstFrame, {Name=object.Name, Parent=object.Parent.Name}) end
			end
		end
	end
	local serialPoses = {}
	for name, row in poses do
		serialPoses[name]={Count=row.Count, MaximumDelta=row.MaximumDelta,
			MinimumWeight=row.MinimumWeight, MaximumWeight=row.MaximumWeight}
	end
	for _, bone in bones do table.insert(hierarchy, {Name=bone.Name, Parent=bone.Parent.Name}) end
	local result: any = {Side=if RunService:IsServer() then "Server" else "Client", Model=model:GetFullName(),
		OriginalTracks=tracks(animator), Bones=hierarchy, Poses=serialPoses, PoseHierarchy=firstFrame,
		Keyframes=#frames, ClipDuration=frames[#frames].Time, SavedLoop=sequence.Loop,
		SavedPriority=tostring(sequence.Priority), BoneMaximumDelta={}, WorldMaximumDelta={},
		Samples=0, DidLoopEvents=0, TimeWraps=0, MinimumTime=0, MaximumTime=0,
		DeltaSelfTest=delta(CFrame.identity, CFrame.new(1,0,0)) == 1,
		TemporaryStudioRegistration=true, Uploaded=false}
	Probe.Result=result
	local ok, failure=pcall(function()
		local id=game:GetService("AnimationClipProvider"):RegisterAnimationClip(sequence)
		local animation=Instance.new("Animation") animation.AnimationId=id Probe.Animation=animation
		local track=animator:LoadAnimation(animation) Probe.Track=track
		track.Priority=Enum.AnimationPriority.Idle track.Looped=true track:Play(0)
	end)
	if not ok then Probe.Status="LoadFailed" result.Error=tostring(failure) return Probe.poll() end
	Probe.Status="Running"
	Probe.Connection=Probe.Track.DidLoop:Connect(function() result.DidLoopEvents+=1 end)
	task.spawn(function()
		local successful, message=pcall(function()
			local first, world, started={}, {}, os.clock()
			local previousTime=Probe.Track.TimePosition
			while os.clock()-started < 10 do
				RunService.Heartbeat:Wait()
				local timePosition=Probe.Track.TimePosition
				if Probe.Track.Length > 0 and timePosition < previousTime-Probe.Track.Length/2 then
					result.TimeWraps+=1
				end
				previousTime=timePosition
				result.MinimumTime=if result.Samples == 0 then timePosition else math.min(result.MinimumTime,timePosition)
				result.MaximumTime=math.max(result.MaximumTime,timePosition)
				for _, bone in bones do
					first[bone.Name]=first[bone.Name] or bone.Transform
					world[bone.Name]=world[bone.Name] or bone.TransformedWorldCFrame
					result.BoneMaximumDelta[bone.Name]=math.max(result.BoneMaximumDelta[bone.Name] or 0,
						delta(first[bone.Name], bone.Transform))
					result.WorldMaximumDelta[bone.Name]=math.max(result.WorldMaximumDelta[bone.Name] or 0,
						delta(world[bone.Name], bone.TransformedWorldCFrame))
				end
				result.Samples+=1
				if Probe.Track.Length > 0 and os.clock()-started >= Probe.Track.Length*2+0.25 then break end
			end
			Probe.Connection:Disconnect()
			result.Elapsed=os.clock()-started result.Tracks=tracks(animator)
			Probe.Status=if Probe.Track.Length > 0 then "Complete" else "LoadFailed"
		end)
		if not successful then
			Probe.Connection:Disconnect()
			result.Error=tostring(message) Probe.Status="SampleFailed"
		end
	end)
	return Probe.poll()
end
function Probe.poll(): any return {Status=Probe.Status, Result=Probe.Result} end
function Probe.stop(): any
	assert(Probe.Status ~= "Running", "Wait for bounded sampling to finish")
	if Probe.Connection then Probe.Connection:Disconnect() end
	if Probe.Track then Probe.Track:Stop(0) Probe.Track:Destroy() end
	if Probe.Animation then Probe.Animation:Destroy() end
	Probe.Status="Stopped"
	return {Status=Probe.Status}
end
return Probe
