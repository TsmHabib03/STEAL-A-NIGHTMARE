--!strict
local AnimationClipProvider = game:GetService("AnimationClipProvider")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local Config = require(script.Parent:WaitForChild("CreatureAnimationConfig"))

type Entry = {
	animation: Animation?, track: AnimationTrack?,
	destroying: RBXScriptConnection?, ancestry: RBXScriptConnection?,
	watchdog: thread?, startedAt: number,
}
local CreatureAnimationService = {}
local entries: {[Model]: Entry} = {}
local registeredClip: KeyframeSequence? = nil
local registeredId: string? = nil

local function destroyTrack(track: AnimationTrack)
	pcall(function() track:Stop(0) end)
	pcall(function() track:Destroy() end)
end

local function release(model: Model, state: string, detail: string?)
	local entry = entries[model]
	if not entry then return end
	entries[model] = nil
	if entry.destroying then entry.destroying:Disconnect() end
	if entry.ancestry then entry.ancestry:Disconnect() end
	local watchdog = entry.watchdog
	if watchdog and watchdog ~= coroutine.running() then
		pcall(function() task.cancel(watchdog) end)
	end
	if entry.track then destroyTrack(entry.track) end
	if entry.animation then entry.animation:Destroy() end
	model:SetAttribute("TuckletIdleState", state)
	model:SetAttribute("TuckletIdleError", detail)
end

function CreatureAnimationService.Stop(model: Model)
	release(model, "Stopped", nil)
end

local function animationId(): (string, string)
	if Config.PublishedAnimationId ~= "" then
		assert(string.match(Config.PublishedAnimationId, "^rbxassetid://[1-9]%d*$"),
			"Invalid Candidate01 published animation reference")
		return Config.PublishedAnimationId, "Published"
	end
	-- RegisterAnimationClip is supported for local Studio playback only.
	-- Never pass its temporary hash off as a deployable Roblox asset ID.
	assert(RunService:IsStudio(), "Candidate01 has no authorized published animation asset")
	local folder = ServerStorage:FindFirstChild("NightmareAnimations")
	local clip = folder and folder:FindFirstChild(Config.LocalClipName)
	assert(clip and clip:IsA("KeyframeSequence"), "Missing approved Candidate01 local clip")
	if registeredClip == clip and registeredId then return registeredId, "StudioLocal" end
	local frames = clip:GetKeyframes()
	local maximumTime = 0
	for _, frame in frames do maximumTime = math.max(maximumTime, frame.Time) end
	assert(#frames == 97 and math.abs(maximumTime-Config.ExpectedDurationSeconds) < 1e-5,
		"Candidate01 local clip timing mismatch")
	local id = AnimationClipProvider:RegisterAnimationClip(clip)
	registeredClip, registeredId = clip, id
	return id, "StudioLocal"
end

local function playbackPhase(model: Model): number
	-- Stable creature IDs stagger residents without changing the approved clip.
	local id = tostring(model:GetAttribute("CreatureId") or model.Name)
	local hash = 0
	for index = 1, #id do hash = (hash*33+string.byte(id, index)) % 65521 end
	return ((hash*40503)%65521)/65521*Config.ExpectedDurationSeconds
end

local function startInternal(model: Model): (boolean, string)
	if not RunService:IsServer() or not model:IsDescendantOf(Workspace) then
		return false, "Server Workspace display required"
	end
	if entries[model] then return true, "Already initialized" end
	if model:GetAttribute("SpeciesId") ~= "NM001"
		or math.abs(model:GetScale()-Config.ExpectedCanonicalScale) > 1e-7 then
		return false, "Candidate01 rig or canonical scale mismatch"
	end
	for _, name in {"Root", "Puff", "Corner_L", "Corner_R", "Carry"} do
		local bone = model:FindFirstChild(name, true)
		if not bone or not bone:IsA("Bone") then return false, "Missing expected bone " .. name end
	end
	local controller = model:FindFirstChildWhichIsA("AnimationController")
	if not controller then
		controller = Instance.new("AnimationController")
		controller.Parent = model
	end
	local animator = controller:FindFirstChildWhichIsA("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = controller
	end
	local entry: Entry = {startedAt=os.clock()}
	entries[model] = entry
	model:SetAttribute("TuckletIdleState", "Loading")
	model:SetAttribute("TuckletIdleError", nil)
	entry.destroying = model.Destroying:Connect(function() CreatureAnimationService.Stop(model) end)
	entry.ancestry = model.AncestryChanged:Connect(function()
		if not model:IsDescendantOf(Workspace) then CreatureAnimationService.Stop(model) end
	end)
	local function fail(detail: string)
		if entries[model] ~= entry then return end
		release(model, "Failed", detail)
		warn("Tucklet idle failed for " .. model.Name .. " - " .. detail)
	end
	entry.watchdog = task.delay(Config.LoadTimeoutSeconds, function()
		if entries[model] == entry and model:GetAttribute("TuckletIdleState") == "Loading" then
			fail("Candidate01 startup exceeded the configured deadline")
		end
	end)
	-- Presentation loading never yields inside a profile mutation or display build.
	task.defer(function()
		local ok, failure = pcall(function()
			if entries[model] ~= entry then return end
			local id, source = animationId()
			if entries[model] ~= entry then return end
			local animation = Instance.new("Animation")
			animation.Name = "TuckletIdleCandidate01"
			animation.AnimationId = id
			entry.animation = animation
			local track = (animator :: Animator):LoadAnimation(animation)
			-- A timed-out or despawned load may finish later. It owns no new entry.
			if entries[model] ~= entry then destroyTrack(track) return end
			entry.track = track
			track.Priority = Enum.AnimationPriority.Idle
			track.Looped = true
			track:Play(Config.FadeInSeconds, 1, 1)
			while entries[model] == entry and track.Length == 0 do
				if os.clock()-entry.startedAt >= Config.LoadTimeoutSeconds then
					error("Candidate01 startup exceeded the configured deadline")
				end
				RunService.Heartbeat:Wait()
			end
			if entries[model] ~= entry then return end
			assert(os.clock()-entry.startedAt < Config.LoadTimeoutSeconds,
				"Candidate01 load completed after its startup deadline")
			assert(math.abs(track.Length-Config.ExpectedDurationSeconds) < 0.001,
				"Loaded Candidate01 duration mismatch")
			assert(track.IsPlaying, "Candidate01 track did not start")
			local phase = playbackPhase(model)
			track.TimePosition = phase
			model:SetAttribute("TuckletIdleSource", source)
			model:SetAttribute("TuckletIdlePhaseSeconds", phase)
			model:SetAttribute("TuckletIdleLoadSeconds", os.clock()-entry.startedAt)
			model:SetAttribute("TuckletIdleState", "Playing")
			local watchdog = entry.watchdog
			entry.watchdog = nil
			if watchdog then task.cancel(watchdog) end
		end)
		if not ok then fail(tostring(failure)) end
	end)
	return true, "Playback scheduled"
end

function CreatureAnimationService.Start(model: Model): (boolean, string)
	local ok, accepted, reason = pcall(startInternal, model)
	if not ok then
		release(model, "Failed", tostring(accepted))
		warn("Tucklet idle initialization failed - " .. tostring(accepted))
		return false, tostring(accepted)
	end
	if not accepted then
		model:SetAttribute("TuckletIdleState", "Failed")
		model:SetAttribute("TuckletIdleError", reason)
		warn("Tucklet idle unavailable for " .. model.Name .. " - " .. reason)
	end
	return accepted, reason
end

return CreatureAnimationService
