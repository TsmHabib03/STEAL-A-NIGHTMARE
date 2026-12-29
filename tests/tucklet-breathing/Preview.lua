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
	RunService:BindToRenderStep("Assignment0068ReviewCamera", Enum.RenderPriority.Camera.Value+1, function()
		local center=Preview.Model:GetBoundingBox().Position
		camera.CameraType=Enum.CameraType.Scriptable
		camera.FieldOfView=45
		camera.CFrame=CFrame.lookAt(center+Vector3.new(3,1.5,7),center)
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
		RunService:UnbindFromRenderStep("Assignment0068ReviewCamera")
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
