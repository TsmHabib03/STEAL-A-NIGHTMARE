--!strict
assert(game.RunService:IsStudio() and not game.RunService:IsRunning() and game.PlaceId==0 and game.GameId==0,
    "Local disposable Edit required")
assert(not game.ServerStorage:FindFirstChild("Assignment00610FailureVariants"), "Remove the prior test fixtures first")
local folder=Instance.new("Folder") folder.Name="Assignment00610FailureVariants"
local variant=Instance.new("Folder") variant.Name="InvalidReference"
local c=Instance.new("ModuleScript") c.Name="CreatureAnimationConfig" c.Source=[==[--!strict
-- Candidate01 was approved in Assignment 006.10. Preserve its authored motion.
return table.freeze({
	PublishedAnimationId = "invalid", -- No upload is authorized. Studio uses the mapped clip.
	LocalClipName = "TuckletIdleCandidate01",
	ExpectedCanonicalScale = 0.01,
	ExpectedDurationSeconds = 4,
	LoadTimeoutSeconds = 5,
	FadeInSeconds = 0.15,
})
]==] c.Parent=variant
local s=Instance.new("ModuleScript") s.Name="CreatureAnimationService" s.Source=[==[--!strict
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
]==] s.Parent=variant
variant.Parent=folder
local variant=Instance.new("Folder") variant.Name="LoadException"
local c=Instance.new("ModuleScript") c.Name="CreatureAnimationConfig" c.Source=[==[--!strict
-- Candidate01 was approved in Assignment 006.10. Preserve its authored motion.
return table.freeze({
	PublishedAnimationId = "", -- No upload is authorized. Studio uses the mapped clip.
	LocalClipName = "TuckletIdleCandidate01",
	ExpectedCanonicalScale = 0.01,
	ExpectedDurationSeconds = 4,
	LoadTimeoutSeconds = 5,
	FadeInSeconds = 0.15,
})
]==] c.Parent=variant
local s=Instance.new("ModuleScript") s.Name="CreatureAnimationService" s.Source=[==[--!strict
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
			error("Injected load exception")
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
]==] s.Parent=variant
variant.Parent=folder
local variant=Instance.new("Folder") variant.Name="LateLoad"
local c=Instance.new("ModuleScript") c.Name="CreatureAnimationConfig" c.Source=[==[--!strict
-- Candidate01 was approved in Assignment 006.10. Preserve its authored motion.
return table.freeze({
	PublishedAnimationId = "", -- No upload is authorized. Studio uses the mapped clip.
	LocalClipName = "TuckletIdleCandidate01",
	ExpectedCanonicalScale = 0.01,
	ExpectedDurationSeconds = 4,
	LoadTimeoutSeconds = 0.03,
	FadeInSeconds = 0.15,
})
]==] c.Parent=variant
local s=Instance.new("ModuleScript") s.Name="CreatureAnimationService" s.Source=[==[--!strict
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
			task.wait(0.12)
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
]==] s.Parent=variant
variant.Parent=folder
folder.Parent=game.ServerStorage
local s=Instance.new("Script") s.Name="Assignment00610RuntimeChecks"
s.Source=[==[--!strict
-- Install as a separate Script in the disposable Edit DataModel only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and game.PlaceId == 0, "Local Studio test only")
local service = require(game.ServerScriptService.NightmareServer.CreatureAnimationService)
local config = require(game.ServerScriptService.NightmareServer.CreatureAnimationConfig)
local output = Instance.new("StringValue")
output.Name = "Assignment00610Runtime"
output.Parent = ReplicatedStorage
local result: any = {Status="WaitingForPlacement",Cases={},Loads={},FadeSamples={}}
local function save() output.Value=game.HttpService:JSONEncode(result) end
local function check(name: string, condition: boolean, detail: any?)
    table.insert(result.Cases,{Name=name,Passed=condition,Detail=detail})
    save()
end
local function await(predicate: ()->boolean, seconds: number): boolean
    local deadline=os.clock()+seconds
    repeat
        if predicate() then return true end
        RunService.Heartbeat:Wait()
    until os.clock()>=deadline
    return predicate()
end
save()
local ok, failure=pcall(function()
    local display: Model? = nil
    assert(await(function()
        for _,o in workspace:GetChildren() do
            if o:IsA("Model") and string.match(o.Name,"^Displayed_") then display=o return true end
        end
        return false
    end,90), "No normal gameplay placement within 90 seconds")
    local m=display :: Model
    assert(await(function() return m:GetAttribute("TuckletIdleState")=="Playing" end,6), "Spawn startup failed")
    local animator=m:FindFirstChildWhichIsA("Animator",true) :: Animator
    local original=animator:GetPlayingAnimationTracks()[1]
    local duplicates=true
    for _=1,20 do local accepted,reason=service.Start(m) duplicates=duplicates and accepted and reason=="Already initialized" end
    check("Twenty repeated starts preserve the original track",duplicates and #animator:GetPlayingAnimationTracks()==1 and animator:GetPlayingAnimationTracks()[1]==original)
    check("Automatic four-second looping Idle playback",original.IsPlaying and original.Looped and math.abs(original.Length-4)<0.001 and original.Priority==Enum.AnimationPriority.Idle)
    table.insert(result.Loads,m:GetAttribute("TuckletIdleLoadSeconds"))
    result.Status="Observing" save()
    assert(await(function() return output:GetAttribute("Continue")==true end,60), "Client observation barrier timed out")
    local template=game.ServerStorage.NightmareAssets.Creatures.NM001_Tucklet_v003
    local function clone(name: string): Model
        local c=template:Clone() c.Name=name c:SetAttribute("SpeciesId","NM001") c:SetAttribute("CreatureId",name)
        for _,p in c:GetDescendants() do if p:IsA("BasePart") then p.Anchored=true p.CanCollide=false p.CanTouch=false end end
        c:PivotTo(m:GetPivot()*CFrame.new(7,0,0)) c.Parent=workspace return c
    end
    local phases={}
    for i=1,6 do
        local c=clone("Assignment00610Cycle"..i)
        local a=c:FindFirstChildWhichIsA("Animator",true) :: Animator
        local started=service.Start(c)
        assert(await(function() return c:GetAttribute("TuckletIdleState")~="Loading" end,6))
        local tracks=a:GetPlayingAnimationTracks()
        check("Repeated spawn "..i,started and #tracks==1 and c:GetAttribute("TuckletIdleState")=="Playing")
        table.insert(result.Loads,c:GetAttribute("TuckletIdleLoadSeconds"))
        table.insert(phases,c:GetAttribute("TuckletIdlePhaseSeconds"))
        local track=tracks[1]
        if i==1 then
            local start=os.clock()
            repeat table.insert(result.FadeSamples,{Elapsed=os.clock()-start,Weight=track.WeightCurrent}) RunService.Heartbeat:Wait() until os.clock()-start>=0.25
        end
        if i%2==0 then c.Parent=nil else service.Stop(c) end
        RunService.Heartbeat:Wait()
        -- Removed Animators can return a frozen list containing stopped tracks.
        -- The production owner explicitly stops before destroying its display.
        local stopped=not track.IsPlaying and c:GetAttribute("TuckletIdleState")=="Stopped"
        check("Despawn releases track "..i,stopped and (i%2==0 or #a:GetPlayingAnimationTracks()==0),
            {Playing=track.IsPlaying,RetainedQueryCount=#a:GetPlayingAnimationTracks(),State=c:GetAttribute("TuckletIdleState")})
        if i%2==0 then
            c.Parent=workspace service.Start(c)
            assert(await(function() return c:GetAttribute("TuckletIdleState")~="Loading" end,6))
            check("Reparent restarts one active track "..i,#a:GetPlayingAnimationTracks()==1)
            service.Stop(c)
        end
        c:Destroy()
    end
    check("Stable creature IDs stagger playback",phases[1]~=phases[2] and phases[2]~=phases[3],phases)
    local canceled=clone("Assignment00610Canceled")
    local ca=canceled:FindFirstChildWhichIsA("Animator",true) :: Animator
    service.Start(canceled) service.Stop(canceled) RunService.Heartbeat:Wait()
    check("Stop before deferred load owns no track",#ca:GetPlayingAnimationTracks()==0 and canceled:GetAttribute("TuckletIdleState")=="Stopped")
    service.Stop(canceled)
    check("Repeated Stop is safe",#ca:GetPlayingAnimationTracks()==0)
    canceled:Destroy()
    local wrong=clone("Assignment00610WrongRig")
    wrong:FindFirstChild("Puff",true):Destroy()
    local accepted=service.Start(wrong)
    check("Missing bone fails safely",not accepted and wrong:GetAttribute("TuckletIdleState")=="Failed") wrong:Destroy()
    local scale=clone("Assignment00610WrongScale") scale:ScaleTo(1)
    accepted=service.Start(scale)
    check("Wrong canonical scale fails safely",not accepted and scale:GetAttribute("TuckletIdleState")=="Failed") scale:Destroy()
    local assets=game.ServerStorage.NightmareAnimations
    assets.Name="Assignment00610HiddenAnimations"
    local missing=clone("Assignment00610MissingClip") service.Start(missing)
    assert(await(function() return missing:GetAttribute("TuckletIdleState")~="Loading" end,6))
    check("Missing clip fails without blocking gameplay",missing:GetAttribute("TuckletIdleState")=="Failed" and #missing:FindFirstChildWhichIsA("Animator",true):GetPlayingAnimationTracks()==0)
    assets.Name="NightmareAnimations" missing:Destroy()
    local recovered=clone("Assignment00610Recovery") service.Start(recovered)
    assert(await(function() return recovered:GetAttribute("TuckletIdleState")~="Loading" end,6))
    check("Subsequent spawn recovers after missing clip",recovered:GetAttribute("TuckletIdleState")=="Playing") recovered:Destroy()
    check("Original display survives unrelated failures",original.IsPlaying and #animator:GetPlayingAnimationTracks()==1)
    local variants=game.ServerStorage:FindFirstChild("Assignment00610FailureVariants")
    assert(variants,"Failure fixture modules required")
    for _,folder in variants:GetChildren() do
        local variant=require(folder.CreatureAnimationService)
        local c=clone("Assignment00610"..folder.Name)
        variant.Start(c)
        assert(await(function() return c:GetAttribute("TuckletIdleState")=="Failed" end,2),folder.Name.." did not fail")
        local a=c:FindFirstChildWhichIsA("Animator",true) :: Animator
        local start=os.clock()
        while os.clock()-start<0.2 do RunService.Heartbeat:Wait() end
        check("Injected failure cleanup "..folder.Name,c:GetAttribute("TuckletIdleState")=="Failed" and #a:GetPlayingAnimationTracks()==0,c:GetAttribute("TuckletIdleError"))
        c:Destroy()
    end
    result.Config=config result.Status="Complete" save()
end)
if not ok then result.Status="Failed" result.Error=tostring(failure) save() end
]==] s.Parent=game.ServerScriptService
return {TestFixturesInstalled=true}
