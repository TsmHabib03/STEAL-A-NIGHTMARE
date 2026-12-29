--!strict
-- Paste in the Client Command Bar after InstallReview.command.lua.
assert(game.RunService:IsStudio() and game.RunService:IsRunning() and game.RunService:IsClient(), "Client Play Command Bar required")
assert(not shared.Assignment0069Review, "Call shared.Assignment0069Review.stop() and clear it before restarting")
local preview=(function()
--!strict
-- Play-only review controls. Never install in the production Rojo tree.
local Preview: any = {}
local RunService = game:GetService("RunService")
local function delta(a: CFrame, b: CFrame): number
	local x, y = {a:GetComponents()}, {b:GetComponents()}
	local result = 0
	for index, value in x do result=math.max(result, math.abs(value-y[index])) end
	return result
end
function Preview.snapshot(): any
	local bones = {}
	for _, bone in Preview.Model:GetDescendants() do
		if bone:IsA("Bone") then bones[bone.Name]={bone.Transform:GetComponents()} end
	end
	return {Time=Preview.Track.TimePosition, Length=Preview.Track.Length, Playing=Preview.Track.IsPlaying,
		Looped=Preview.Track.Looped, Priority=tostring(Preview.Track.Priority), Bones=bones,
		Pivot={Preview.Model:GetPivot():GetComponents()}}
end
function Preview.start(model: Model, sequence: KeyframeSequence): any
	assert(RunService:IsStudio() and RunService:IsRunning(), "Studio Play required")
	assert(not Preview.Track, "Preview already started")
	local animator = assert(model:FindFirstChildWhichIsA("Animator", true), "Animator missing")
	assert(#animator:GetPlayingAnimationTracks() == 0, "Stop prior diagnostic tracks")
	local animation = Instance.new("Animation")
	animation.AnimationId = game:GetService("AnimationClipProvider"):RegisterAnimationClip(sequence)
	local track = animator:LoadAnimation(animation)
	Preview.Model, Preview.Animation, Preview.Track = model, animation, track
	track.Priority=Enum.AnimationPriority.Idle track.Looped=true track:Play(0)
	return {Started=true, TemporaryStudioRegistration=true, Uploaded=false}
end
function Preview.seek(timePosition: number): any
	assert(Preview.Track and Preview.Track.Length > 0, "Loaded track required")
	assert(timePosition >= 0 and timePosition < Preview.Track.Length, "Time outside clip")
	Preview.Track:AdjustSpeed(0)
	Preview.Track.TimePosition=timePosition
	RunService.Heartbeat:Wait() RunService.Heartbeat:Wait()
	return Preview.snapshot()
end
function Preview.reviewCamera()
	assert(RunService:IsClient(), "Camera review is client-only")
	if Preview.Camera then return end
	local camera=workspace.CurrentCamera
	Preview.Camera={Type=camera.CameraType, CFrame=camera.CFrame, FieldOfView=camera.FieldOfView}
	RunService:BindToRenderStep("Assignment0069ReviewCamera", Enum.RenderPriority.Camera.Value+1, function()
		local center=Preview.Model:GetBoundingBox().Position
		camera.CameraType=Enum.CameraType.Scriptable
		camera.FieldOfView=45
		camera.CFrame=CFrame.lookAt(center+(Preview.ViewOffset or Vector3.new(3,1.5,7)),center)
	end)
end
function Preview.observeLoops(count: number): any
	assert(count >= 2 and count <= 10, "Use two to ten review loops")
	Preview.Track:AdjustSpeed(1) Preview.Track.TimePosition=0
	local result: any = {Status="Running", Samples=0, Wraps=0, BoneMaximumDelta={}, Seams={}}
	Preview.Observation=result
	task.spawn(function()
		local ok, failure=pcall(function()
			local first, previous, started={}, 0, os.clock()
			local deadline=started+4*count+3
			while result.Wraps < count and os.clock() < deadline do
				RunService.Heartbeat:Wait()
				local current=Preview.Track.TimePosition
				for _, bone in Preview.Model:GetDescendants() do
					if bone:IsA("Bone") then
						first[bone.Name]=first[bone.Name] or bone.Transform
						result.BoneMaximumDelta[bone.Name]=math.max(result.BoneMaximumDelta[bone.Name] or 0,
							delta(first[bone.Name],bone.Transform))
					end
				end
				if current < previous-2 then
					result.Wraps+=1
					table.insert(result.Seams,Preview.snapshot())
				end
				previous=current result.Samples+=1
			end
			result.Elapsed=os.clock()-started
			result.Status=if result.Wraps == count then "Complete" else "TimedOut"
			result.Final=Preview.snapshot()
		end)
		if not ok then result.Status="Failed" result.Error=tostring(failure) end
	end)
	return result
end
function Preview.stop(): any
	assert(not Preview.Observation or Preview.Observation.Status ~= "Running", "Loop observation still running")
	if Preview.Camera then
		RunService:UnbindFromRenderStep("Assignment0069ReviewCamera")
		local camera=workspace.CurrentCamera
		camera.CameraType=Preview.Camera.Type camera.CFrame=Preview.Camera.CFrame
		camera.FieldOfView=Preview.Camera.FieldOfView Preview.Camera=nil
	end
	if Preview.Track then Preview.Track:Stop(0) Preview.Track:Destroy() end
	if Preview.Animation then Preview.Animation:Destroy() end
	Preview.Track=nil Preview.Animation=nil
	RunService.Heartbeat:Wait()
	return {Stopped=true}
end
return Preview

end)()
local model=assert(workspace:WaitForChild("Assignment0069_Candidate01_ReviewOnly",5), "Run the Server installer first")
local payload=assert(game.ReplicatedStorage:WaitForChild("Assignment0069_CandidateData",5), "Candidate data missing")
local expectedBytes=51829
local function complete(): boolean
 if #payload.Value~=expectedBytes or not model:FindFirstChildWhichIsA("Animator",true) then return false end
 for _,name in {"Root","Puff","Corner_L","Corner_R","Carry"} do
  local bone=model:FindFirstChild(name,true)
  if not bone or not bone:IsA("Bone") then return false end
 end
 return true
end
local replicationDeadline=os.clock()+5
while not complete() and os.clock()<replicationDeadline do game.RunService.Heartbeat:Wait() end
assert(complete(),"Review model or exact data payload incomplete after five seconds")
-- Register only a fully constructed local sequence. This avoids incremental
-- sequence replication and network quantization of the small pose rotations.
local build=(function()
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

end)()
local localSequence=build(game.HttpService:JSONDecode(payload.Value),model)
assert(#localSequence:GetKeyframes()==97 and localSequence.Frame_096.Time==4,"Clip completeness failed")
local poseCount=0
for _,item in localSequence:GetDescendants() do if item:IsA("Pose") then poseCount+=1 end end
assert(poseCount==485,"Incomplete candidate poses")
shared.Assignment0069Review=preview
preview.start(model,localSequence)
preview.reviewCamera()
local baseStop=preview.stop
function preview.stop()
 local result=baseStop()
 localSequence:Destroy()
 return result
end
function preview.view(side: boolean)
 preview.ViewOffset=if side then Vector3.new(8,0.6,0) else Vector3.new(3,1.5,7)
end
function preview.play()
 assert(preview.Track, "Review is stopped")
 preview.Track:AdjustSpeed(1)
end
function preview.pause()
 assert(preview.Track, "Review is stopped")
 preview.Track:AdjustSpeed(0)
end
local deadline=os.clock()+5
while math.abs(preview.Track.Length-4)>0.001 and os.clock()<deadline do game.RunService.Heartbeat:Wait() end
if math.abs(preview.Track.Length-4)>0.001 then preview.stop() error("Four-second candidate did not load within five seconds") end
print("Candidate01 local review ready, no upload. Use shared.Assignment0069Review.seek(2), .play(), .view(true), .stop()")
