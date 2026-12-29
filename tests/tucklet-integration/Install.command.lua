--!strict
-- Edit Command Bar, existing disposable FULLMAP only. Never sync persistence.
assert(game.RunService:IsStudio() and not game.RunService:IsRunning(), "Edit mode required")
assert(game.PlaceId == 0 and game.GameId == 0, "Local disposable place required")
local server = game.ServerScriptService:WaitForChild("NightmareServer")
assert(require(server.StorageConfig).Adapter == "Mock", "Mock persistence required")
local module = server:FindFirstChild("CreatureAnimationConfig") or Instance.new("ModuleScript")
module.Name = "CreatureAnimationConfig"
module.Source = [==[--!strict
-- Candidate01 was approved in Assignment 006.10. Preserve its authored motion.
return table.freeze({
	PublishedAnimationId = "", -- No upload is authorized. Studio uses the mapped clip.
	LocalClipName = "TuckletIdleCandidate01",
	ExpectedCanonicalScale = 0.01,
	ExpectedDurationSeconds = 4,
	LoadTimeoutSeconds = 5,
	FadeInSeconds = 0.15,
})
]==]
module.Parent = server
local module = server:FindFirstChild("CreatureAnimationService") or Instance.new("ModuleScript")
module.Name = "CreatureAnimationService"
module.Source = [==[--!strict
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
]==]
module.Parent = server
server.CollectionService.Source = [==[--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("NightmareShared"):WaitForChild("GameConfig"))
local Definitions = require(ReplicatedStorage.NightmareShared:WaitForChild("CreatureDefinitions"))
local ProfileService = require(script.Parent:WaitForChild("ProfileService"))
local CreatureModel = require(script.Parent:WaitForChild("CreatureModel"))
local CreatureAnimationService = require(script.Parent:WaitForChild("CreatureAnimationService"))

local CollectionService = {}
local playerPlots: {[Player]: Folder} = {}
local plotOwners: {[Folder]: Player} = {}
local displays: {[string]: Model} = {}
local lastRequest: {[Player]: number} = {}
local nextCreatureId = 0
local hatchReceipts: {[Player]: {[string]: string}} = {}

local function deepCopy(value: any): any
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[deepCopy(key)] = deepCopy(item) end
	return result
end

local courtyard = Workspace:WaitForChild("SAN_Prototype001_GrayboxCourtyard")
local plotsFolder = courtyard:WaitForChild("02_Plots")

local remotes = ReplicatedStorage:FindFirstChild("NightmareRemotes")
if not remotes then
	remotes = Instance.new("Folder")
	remotes.Name = "NightmareRemotes"
	remotes.Parent = ReplicatedStorage
end
local request = remotes:FindFirstChild("Request") :: RemoteFunction?
if not request then
	request = Instance.new("RemoteFunction")
	request.Name = "Request"
	request.Parent = remotes
end
local stateChanged = remotes:FindFirstChild("StateChanged") :: RemoteEvent?
if not stateChanged then
	stateChanged = Instance.new("RemoteEvent")
	stateChanged.Name = "StateChanged"
	stateChanged.Parent = remotes
end

local function findPlotByName(name: string): Folder?
	local child = plotsFolder:FindFirstChild(name)
	return if child and child:IsA("Folder") then child else nil
end

local function allocatePlot(player: Player): Folder?
	for index = 1, 6 do
		local plot = findPlotByName(string.format("Plot_%02d", index))
		if plot and plotOwners[plot] == nil then
			plotOwners[plot] = player
			playerPlots[player] = plot
			plot:SetAttribute("AssignedUserId", player.UserId)
			return plot
		end
	end
	return nil
end

local function makeDefaultProfile()
	return {
		SchemaVersion = 1,
		Coins = Config.StartingCoins,
		StarterEggAvailable = true,
		StarterHatched = false,
		Creatures = {},
		Placements = {},
		Revision = 0,
	}
end

local function ownedCount(data: any): number
	local count = 0
	for _ in pairs(data.Creatures) do count += 1 end
	return count
end

local function validProfile(data: any): boolean
	if type(data) ~= "table" or data.SchemaVersion ~= 1 then return false end
	if type(data.Coins) ~= "number" or data.Coins < 0 or data.Coins % 1 ~= 0 then return false end
	if type(data.StarterEggAvailable) ~= "boolean" or type(data.StarterHatched) ~= "boolean" then return false end
	if type(data.Creatures) ~= "table" or type(data.Placements) ~= "table" then return false end
	local count = 0
	for id, creature in pairs(data.Creatures) do
		if type(id) ~= "string" or type(creature) ~= "table" or creature.SpeciesId ~= "NM001" then return false end
		count += 1
	end
	if count > Config.MaxOwnedCreatures then return false end
	for slot, id in pairs(data.Placements) do
		if type(slot) ~= "number" or slot < 1 or slot > 3 or type(id) ~= "string" or data.Creatures[id] == nil then return false end
	end
	if data.StarterEggAvailable and data.StarterHatched then return false end
	local boundCount = 0
	for id, creature in pairs(data.Creatures) do
		if creature.Bound then
			boundCount += 1
			if not data.StarterHatched or id ~= data.Placements[1] then return false end
		end
	end
	if boundCount > 1 then return false end
	return true
end

local function getRate(data: any): number
	local count = 0
	for _ in pairs(data.Placements) do count += 1 end
	return count * Definitions.NM001.IncomePerSecond
end

local function validProfile(data: any): boolean
	if type(data) ~= "table" or type(data.Coins) ~= "number" or data.Coins < 0 or data.Coins % 1 ~= 0 then return false end
	if type(data.Creatures) ~= "table" or type(data.Placements) ~= "table" then return false end
	for slot, id in pairs(data.Placements) do if type(slot) ~= "number" or slot < 1 or slot > 3 or type(id) ~= "string" or not data.Creatures[id] then return false end end
	return true
end

local function snapshot(player: Player): any
	local data = ProfileService.Get(player)
	local plot = playerPlots[player]
	if not data or not plot then return {Ready = false} end
	local creatures = {}
	for id, creature in pairs(data.Creatures) do
		if creature then
			local placedSlot: number? = nil
			for slot, placedId in pairs(data.Placements) do
				if placedId == id then placedSlot = slot break end
			end
			table.insert(creatures, {Id = id, SpeciesId = creature.SpeciesId, Bound = creature.Bound, Slot = placedSlot})
		end
	end
	table.sort(creatures, function(a, b) return a.Id < b.Id end)
	return {
		Ready = true,
		Coins = data.Coins,
		Rate = getRate(data),
		StarterEggAvailable = data.StarterEggAvailable,
		StarterHatched = data.StarterHatched,
		Plot = plot.Name,
		Creatures = creatures,
		Placements = table.clone(data.Placements),
		Revision = data.Revision,
	}
end

local function sendSnapshot(player: Player, message: string?)
	if player.Parent == Players then
		stateChanged:FireClient(player, snapshot(player), message)
	end
end

local function destroyDisplay(plotName: string, slot: number)
	local key = plotName .. ":" .. tostring(slot)
	local model = displays[key]
	if model then
		CreatureAnimationService.Stop(model)
		model:Destroy() displays[key] = nil
	end
end

local function rebuildDisplays(player: Player)
	local data = ProfileService.Get(player)
	local plot = playerPlots[player]
	if not data or not plot then return end
	for slot = 1, 3 do
		destroyDisplay(plot.Name, slot)
		local id = data.Placements[slot]
		local markerFolder = plot:FindFirstChild("Future_Pedestal_Positions")
		local marker = markerFolder and markerFolder:FindFirstChild(string.format("Pedestal_Position_%02d", slot))
		if id and marker and marker:IsA("BasePart") then
			local creature = CreatureModel.Create(id)
			if not creature then continue end
			creature.Name = "Displayed_" .. id
			-- The approved template pivot is bottom-center, with its face on local -Z.
			local markerTop = marker.CFrame * CFrame.new(0, marker.Size.Y / 2, 0)
			creature:PivotTo(markerTop)
			creature.Parent = Workspace
			CreatureAnimationService.Start(creature)
			displays[plot.Name .. ":" .. tostring(slot)] = creature
		end
	end
end

local function validateAction(player: Player, payload: any): (boolean, string?)
	if type(payload) ~= "table" or type(payload.Action) ~= "string" then return false, "Invalid request." end
	local now = os.clock()
	if lastRequest[player] and now - lastRequest[player] < Config.RequestCooldownSeconds then return false, "Please wait a moment." end
	lastRequest[player] = now
	if not ProfileService.Get(player) or not playerPlots[player] then return false, "Your collection is still loading." end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local plot = playerPlots[player]
	local base = plot and plot:FindFirstChild(plot.Name .. "_Base_Platform_56x40")
	if not root or not root:IsA("BasePart") then return false, "Your character is still loading." end
	if payload.Action ~= "HatchStarter" and (not base or (root.Position - base.Position).Magnitude > 125) then
		return false, "Return to your own plot to manage its pedestals."
	end
	return true, nil
end

local function handleRequest(player: Player, payload: any): any
	if type(payload) == "table" and payload.Action == "GetState" then
		return {Ok = true, State = snapshot(player)}
	end
	local accepted, errorMessage = validateAction(player, payload)
	if not accepted then return {Ok = false, Message = errorMessage, State = snapshot(player)} end
	local data = ProfileService.Get(player)
	local plot = playerPlots[player]
	if not data or not plot then return {Ok = false, Message = "Collection unavailable."} end
	local action = payload.Action
	local message: string

	if action == "HatchStarter" then
		local operationId = if type(payload.OperationId) == "string" and #payload.OperationId <= 80 then payload.OperationId else ""
		if operationId ~= "" and type(data.Receipts) == "table" and data.Receipts[operationId] then
			return {Ok = true, Message = "Starter Egg already hatched.", State = snapshot(player)}
		end
		if operationId ~= "" and hatchReceipts[player] and hatchReceipts[player][operationId] then
			return {Ok = true, Message = "Starter Egg already hatched.", State = snapshot(player)}
		end
		if not data.StarterEggAvailable or data.StarterHatched then return {Ok = false, Message = "Your Starter Egg has already been used.", State = snapshot(player)} end
		if data.Coins < Config.StarterEggCost then return {Ok = false, Message = "You need 100 Dream Coins to hatch the Starter Egg.", State = snapshot(player)} end
		if ownedCount(data) >= Config.MaxOwnedCreatures then return {Ok = false, Message = "Your collection is full.", State = snapshot(player)} end
		nextCreatureId += 1
		local id = string.format("C%08d_%d", nextCreatureId, player.UserId)
		local ok, mutationError = ProfileService.Mutate(player, function(nextData)
			if not nextData.StarterEggAvailable or nextData.StarterHatched then return false, "AlreadyHatched", nil end
			if nextData.Coins < Config.StarterEggCost then return false, "InsufficientCoins", nil end
			if ownedCount(nextData) >= Config.MaxOwnedCreatures then return false, "CollectionFull", nil end
			nextData.Coins -= Config.StarterEggCost
			nextData.StarterEggAvailable = false
			nextData.StarterHatched = true
			nextData.Creatures[id] = {SpeciesId = "NM001", Bound = true}
			if operationId ~= "" then
				nextData.Receipts[operationId] = id
				local receiptCount = 0
				for _ in pairs(nextData.Receipts) do receiptCount += 1 end
				if receiptCount > 64 then nextData.Receipts[operationId] = nil; return false, "ReceiptLimit", nil end
			end
			return true, nil, id
		end)
		if not ok then return {Ok = false, Message = "Save outcome could not be confirmed. Check your collection before retrying. " .. tostring(mutationError), State = snapshot(player)} end
		if operationId ~= "" then hatchReceipts[player] = hatchReceipts[player] or {}; hatchReceipts[player][operationId] = id end
		message = "Starter Egg hatched. Your guaranteed Common Tucklet is ready."
	elseif action == "Place" then
		local id, slot = payload.CreatureId, payload.Slot
		if type(id) ~= "string" or type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > 3 then return {Ok = false, Message = "Choose a creature and pedestal.", State = snapshot(player)} end
		local creature = data.Creatures[id]
		if not creature then return {Ok = false, Message = "That creature is not in your collection.", State = snapshot(player)} end
		if creature.Bound and slot ~= 1 then return {Ok = false, Message = "Your bound starter uses pedestal 1.", State = snapshot(player)} end
		if data.Placements[slot] then return {Ok = false, Message = "That pedestal is occupied.", State = snapshot(player)} end
		for _, placedId in pairs(data.Placements) do if placedId == id then return {Ok = false, Message = "That creature is already placed.", State = snapshot(player)} end end
		if slot == 1 and not creature.Bound then
			return {Ok = false, Message = "Pedestal 1 is reserved for your bound starter.", State = snapshot(player)}
		end
		local ok = ProfileService.Mutate(player, function(nextData)
			if not nextData.Creatures[id] or nextData.Placements[slot] then return false, "Conflict", nil end
			for _, placedId in pairs(nextData.Placements) do if placedId == id then return false, "AlreadyPlaced", nil end end
			nextData.Placements[slot] = id
			return true, nil, nil
		end)
		if not ok then return {Ok = false, Message = "Save failed. Placement was not changed.", State = snapshot(player)} end
		rebuildDisplays(player)
		message = "Tucklet placed. It now earns 1 Dream Coin per second."
	elseif action == "Remove" then
		local slot = payload.Slot
		if type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > 3 then return {Ok = false, Message = "Choose a pedestal.", State = snapshot(player)} end
		local id = data.Placements[slot]
		if not id then return {Ok = false, Message = "That pedestal is empty.", State = snapshot(player)} end
		if data.Creatures[id].Bound then return {Ok = false, Message = "Your bound starter cannot be removed from pedestal 1.", State = snapshot(player)} end
		local ok = ProfileService.Mutate(player, function(nextData)
			if not nextData.Placements[slot] then return false, "EmptySlot", nil end
			nextData.Placements[slot] = nil
			return true, nil, nil
		end)
		if not ok then return {Ok = false, Message = "Save failed. Placement was not changed.", State = snapshot(player)} end
		rebuildDisplays(player)
		message = "Tucklet returned to your collection."
	else
		return {Ok = false, Message = "Unknown action.", State = snapshot(player)}
	end
	sendSnapshot(player, message)
	return {Ok = true, Message = message, State = snapshot(player)}
end

request.OnServerInvoke = handleRequest

local function onPlayerAdded(player: Player)
	if not ProfileService.PrepareMockProfile(player) then
		warn("Nightmare profile unavailable. This Studio mock adapter cannot load this account.")
		return
	end
	while player.Parent == Players and player.Presence ~= Enum.PlayerPresence.Connected do
		player:GetPropertyChangedSignal("Presence"):Wait()
	end
	if player.Parent ~= Players then return end
	local loaded, loadError = ProfileService.Load(player)
	if not loaded then player:Kick("Your collection is unavailable (" .. tostring(loadError) .. "). Please retry."); return end
	local data = ProfileService.Get(player)
	if not data or not validProfile(data) then ProfileService.Close(player); player:Kick("Your collection data needs recovery. No changes were made."); return end
	local plot = allocatePlot(player)
	if not plot then ProfileService.Close(player); player:Kick("All six plots are currently occupied. Please try another server."); return end
	plot:SetAttribute("OwnerName", player.DisplayName)
	rebuildDisplays(player)
	sendSnapshot(player, "Welcome home. Your Starter Egg and 100 Dream Coins are ready.")
end

local function onPlayerRemoving(player: Player)
	local plot = playerPlots[player]
	ProfileService.Close(player)
	if plot then
		for slot = 1, 3 do destroyDisplay(plot.Name, slot) end
		plot:SetAttribute("AssignedUserId", nil)
		plot:SetAttribute("OwnerName", nil)
		plotOwners[plot] = nil
	end
	lastRequest[player] = nil
	hatchReceipts[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, player) end

task.spawn(function()
	while true do
		task.wait(Config.IncomeIntervalSeconds)
		for _, player in ipairs(Players:GetPlayers()) do
			local data = ProfileService.Get(player)
			if data then
			local rate = getRate(data)
			if rate > 0 then
				ProfileService.AddIncome(player, rate)
				sendSnapshot(player, nil)
			end
			end
		end
	end
end)

game:BindToClose(function()
	ProfileService.Shutdown()
end)

return CollectionService
]==]
local existing = game.ServerStorage:FindFirstChild("NightmareAnimations")
local folder = existing or Instance.new("Folder")
folder.Name = "NightmareAnimations"
assert(not folder:FindFirstChild("TuckletIdleCandidate01"), "Do not replace an existing clip")
local frames = game.HttpService:JSONDecode([==[[{"time":0.0,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.041666666666666664,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.0003411938012594016,0.008086323938954148,-0.0002758854300957522,0.999999999999042,-1.3837180554421291e-06,-2.2593197722409197e-08,1.3837182350900923e-06,0.9999999999673725,7.95865088593084e-06,2.258218499001652e-08,-7.958650917516685e-06,0.9999999999683296],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.08333333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.0013464394345993065,0.03186460063655432,-0.0010701245805920692,0.9999999999851216,-5.4542631208326364e-06,-8.173457725912936e-08,5.454265688556448e-06,0.9999999994907022,3.1445911142014005e-05,8.156306296330795e-08,-3.144591158671384e-05,0.9999999995055737],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.125,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.002986593762295032,0.07067785333199421,-0.0023723323141860847,0.999999999926745,-1.2102660109952756e-05,-1.832104187596273e-07,1.210267286158584e-05,0.9999999974934841,6.976069542491414e-05,1.8236612830263565e-07,-6.976069763608983e-05,0.9999999975667054],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.16666666666666666,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.00523110324244594,0.12381194136567977,-0.004175081716616125,0.9999999997754944,-2.118744444767895e-05,-3.2126245840674583e-07,2.1187483526100004e-05,0.9999999923174026,0.00012213224514523446,3.1867478574032493e-07,-0.00012213225192486687,0.9999999925418055],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.20833333333333334,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.00805199411846201,0.19061978923253592,-0.006423595130109756,0.999999999468296,-3.260627173583275e-05,-4.896497721798565e-07,3.260636320684407e-05,0.9999999817990847,0.00018798578644058095,4.835202475697575e-07,-0.00018798580230655615,0.9999999823305521],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.25,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.01141950574947671,0.2703869116365804,-0.009117191258567551,0.9999999989309231,-4.623494636779579e-05,-6.951773528773852e-07,4.623513005827529e-05,0.9999999633937113,0.0002665987393135061,6.828511490836187e-07,-0.00026659877116980146,0.9999999644623133],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.2916666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.015304747290998028,0.36245158500240376,-0.01224345448130435,0.9999999980800278,-6.196022701761283e-05,-9.349610303674427e-07,6.196055706884918e-05,0.9999999342704967,0.0003572392624640597,9.128263431107397e-07,-0.0003572393197083801,0.9999999361896155],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.3333333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.019676530473717205,0.4660975958893743,-0.01578305739214409,0.9999999968280656,-7.963929308411888e-05,-1.204624302905688e-06,7.963983782084683e-05,0.9999998914082822,0.0004591741715476716,1.1680558656135265e-06,-0.0004591742660272069,0.999999894578809],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.375,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.024507037413564626,0.5806752340492844,-0.019709849998384887,0.999999995080554,-9.917969247254244e-05,-1.509599529166128e-06,9.9180539409785e-05,0.9999998316191082,0.0005717735326065121,1.4528909517835809e-06,-0.0005717736795148864,0.99999983653636],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.4166666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.029765306878767824,0.7054779019567927,-0.024003288607868867,0.9999999927463774,-0.00012043197009782569,-1.8400039884583497e-06,0.00012043321858995482,0.9999997517199161,0.0006943024881920223,1.756387315005048e-06,-0.0006943027047528472,0.9999997589703052],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.4583333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.0354236781344849,0.8398506337464546,-0.028640920765527173,0.9999999897312628,-0.00014329218667664956,-2.196294813135158e-06,0.0001432939521612414,0.9999996485050704,0.000826109302289546,2.0779190328390484e-06,-0.0008261096085221964,0.9999996587692406],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.5,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.04145203179293384,0.9830931765483718,-0.0335976524446112,0.9999999859468917,-0.00016762932614849957,-2.574070541550011e-06,0.000167631735692661,0.9999995188894377,0.0009664990923928252,2.412055711713268e-06,-0.0009664995103070284,0.9999995329363305],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.5416666666666666,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.04782032137205052,1.1345224757671517,-0.03888256508978505,0.9999999813056089,-0.00019333874560356623,-2.9853836001833556e-06,0.00019334195324684222,0.9999993600501843,0.0011146829655127588,2.7698702832479327e-06,-0.0011146835218749374,0.9999993787362951],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.5833333333333334,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.05449812831734515,1.2934411444783742,-0.044459839776596045,0.9999999757319876,-0.00022028237315874222,-3.4207264405158866e-06,0.00022028653982669733,0.9999991692902075,0.0012699971402584387,3.1409656150102605e-06,-0.0012699978629788222,0.9999991935474564],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.625,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.061456865763601876,1.459163318724824,-0.05031719452094041,0.9999999691576597,-0.0002483337982734507,-3.873583331162611e-06,0.0002483390895912513,0.9999989442728139,0.0014317056103011483,3.518038349803465e-06,-0.001431706528106036,0.9999989751014955],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.6666666666666666,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.06866771572875222,1.6310395149196162,-0.05641367906811575,0.9999999615187527,-0.00027738708858021655,-4.346949451845827e-06,0.00027739368565751765,0.9999986827502177,0.0015992343704854806,3.9033367596197355e-06,-0.0015992355147612658,0.9999987212144481],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.7083333333333334,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.07610321516285186,1.8083802925236472,-0.06273787034053491,0.9999999527618111,-0.00030733198570749576,-4.840031785323384e-06,0.0003073400792378417,0.999998382984061,0.001771883556423215,4.295467466948477e-06,-0.0017718849602582076,0.9999984302013856],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.75,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.08373022658765161,1.9904505114315372,-0.0692746131648597,0.999999942855946,-0.000338022949965322,-5.346979205129998e-06,0.0003380327285108925,0.9999980438610018,0.0019488478762947903,4.688213437388511e-06,-0.0019488495723841148,0.9999981009798793],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.7916666666666666,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.09152134386126631,2.1766127357819047,-0.07601071382585069,0.9999999317683883,-0.0003693625306151749,-5.877089987366135e-06,0.0003693742083595575,0.9999976644086136,0.0021294929003020657,5.090521374234713e-06,-0.0021294949258490736,0.999997732610153],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.8333333333333334,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.09944733847965796,2.3661692242069416,-0.08290417472605326,0.9999999194929047,-0.0004012144473632545,-6.4148755286042025e-06,0.0004012282125715194,0.9999972441664433,0.002313152705533339,5.486787565893436e-06,-0.002313155093137065,0.9999973246381257],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.875,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.10748156579830362,2.5584656390500635,-0.08994053327694855,0.9999999060203838,-0.0004334866722559977,-6.966287163769069e-06,0.00043350272863612593,0.9999967830289699,0.0024992012916988937,5.882894301936781e-06,-0.0024992040767296553,0.9999968769673108],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.9166666666666666,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.11559359464717177,2.752793257053608,-0.09709280561343443,0.99999989136915,-0.0004660525564883361,-7.530184319627653e-06,0.00046607110739023405,0.9999962815124952,0.0026869571835528294,6.2778930542961575e-06,-0.002686960401268368,0.9999963900956796],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":0.9583333333333334,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.1237536816572661,2.948454832050164,-0.10435582574006232,0.9999998755766335,-0.000498779589376594,-8.101707180838136e-06,0.0004988008247026193,0.9999957409354013,0.0028756405882926495,6.66736184314759e-06,-0.002875644271633726,0.999995865304236],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.0,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.13193549492440035,3.1448224907296867,-0.1116777477221598,0.9999998586714461,-0.000531584145600672,-8.68245177842314e-06,0.0005316082586038773,0.9999951623592043,0.003064743194822084,7.053240883368728e-06,-0.003064747377350019,0.9999953036258553],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.0416666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.14010690230849182,3.341114826334264,-0.1190647064128936,0.9999998407379003,-0.0005643034545628617,-9.262029925224957e-06,0.0005643306011887256,0.9999945484480436,0.003253399017426606,7.4260751282417825e-06,-0.0032534037261303106,0.99999470764052],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.0833333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.14824384467510343,3.536761111467891,-0.1264477130675891,0.9999998218188251,-0.0005968796594016251,-9.848415775816355e-06,0.0005969100159298052,0.9999939008006333,0.003441229426751069,7.794355860332725e-06,-0.0034412346922073067,0.9999940789039911],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.125,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.15631701414537577,3.7310409636567856,-0.1338277425394082,0.9999998020119871,-0.000629179710906258,-1.0434497159067524e-05,0.0006292134219656048,0.9999932228581417,0.003627441006697374,8.152114158846424e-06,-0.0036274468540332117,0.9999934207597889],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.1666666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.16429550521774428,3.923214042988084,-0.14118892604189212,0.999999781436637,-0.0006610637902208921,-1.1015635055594553e-05,0.000661100972715073,0.9999925184858779,0.0038112882042460328,8.496048015886604e-06,-0.0038112946536854597,0.9999927369540642],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.2083333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.17215560111984202,4.11268734068678,-0.14848684385507832,0.9999997601761152,-0.0006924689046552135,-1.1598692172626324e-05,0.0006925096917221318,0.9999917909344006,0.003992304364524413,8.834050327852228e-06,-0.003992311439281859,0.999992030653911],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.25,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.1798659463604091,4.298723718043484,-0.15568332310870497,0.9999997383774638,-0.0007232543184466367,-1.2173566368421651e-05,0.0007232987919959383,0.9999910448112503,0.004169788503321059,9.15763980987444e-06,-0.004169796217536936,0.9999913063200312],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.2916666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.1874005404889867,4.480666008206665,-0.16276648448128864,0.9999997161765659,-0.0007533156833581522,-1.2738528181857611e-05,0.0007533639033726058,0.9999902849080178,0.00434310170415636,9.46667779764404e-06,-0.004343110068230238,0.9999905686081841],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.3333333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.19473104076456238,4.657834486786693,-0.16969139560954016,0.9999996937250755,-0.000782542741607245,-1.328955331317272e-05,0.0007825947349801993,0.9999895162838317,0.004511636943360764,9.758865246567439e-06,-0.004511645961893629,0.9999898224259478],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.375,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2018298884879394,4.829520161727666,-0.1764529289361149,0.9999996711812364,-0.0008108305172903202,-1.38307902820059e-05,0.0008108863127051086,0.9999887447218886,0.0046747077907664525,1.0040238876504737e-05,-0.004674717468832912,0.9999890733981945],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.4166666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2086683686125016,4.995058715515355,-0.18299724284469784,0.9999996487256358,-0.0008380588382310983,-1.4352335411381423e-05,0.0008381184022939747,0.9999879759234982,0.004831724947673477,1.0302893041394534e-05,-0.004831735279369365,0.9999883270458916],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.4583333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.21522091061890297,5.153779446178702,-0.1893056267905647,0.9999996265154215,-0.0008641459204965229,-1.486085059211606e-05,0.0008642092340037238,0.9999872158842287,0.004982088970277465,1.0555408749980677e-05,-0.004982099952427876,0.9999875892073093],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.5,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.22145859006407276,5.304984458119648,-0.19533944728498115,0.9999996047615237,-0.0008889552252976246,-1.5342885016471353e-05,0.0008890221847827617,0.9999864711153361,0.0051251561783252075,1.0786643079394032e-05,-0.00512516779283162,0.999986866183123],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.5416666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.22735444380944295,5.448009996512674,-0.20108005979237564,0.9999995836427372,-0.0009123949844293266,-1.5803331427921563e-05,0.000912465491183484,0.9999857483062061,0.0052602843274278666,1.1003649166591023e-05,-0.005260296557265565,0.9999861644838143],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.5833333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2328821783989898,5.582175107361136,-0.20647848489131598,0.9999995633462133,-0.000934368069799768,-1.623866043096861e-05,0.000934441989212581,0.9999850537324319,0.005386940682421237,1.1205032356013944e-05,-0.005386953504280145,0.9999854901979283],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.625,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.23801355830981555,5.706796970702387,-0.2115111636843103,0.9999995440905391,-0.0009547469604277298,-1.6641977025395882e-05,0.0009548241016402725,0.9999843944395606,0.0055044698456012675,1.1386341464220129e-05,-0.005504483226222323,0.999984850152623],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.6666666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.24272107202075863,5.821181124496101,-0.21615302310415788,0.9999995260621213,-0.0009734402711670254,-1.7016796853848437e-05,0.0009735204430009053,0.9999837774509421,0.005612227088461819,1.1553352939314143e-05,-0.005612240994814666,0.9999842511847558],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.7083333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.24697699899045178,5.924649223757121,-0.22036666337854513,0.9999995094684248,-0.0009903341069057575,-1.735705911909413e-05,0.0009904170665521739,0.9999832096168275,0.005709602303402117,1.170235378950002e-05,-0.005709616693389763,0.9999836999372889],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.75,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.250756296597851,6.01656808886582,-0.22409687240974124,0.9999994944949678,-0.001005334785433576,-1.7657232134891954e-05,0.001005420241612709,0.9999826969636467,0.005796111062494391,1.1829894539829022e-05,-0.005796125885469683,0.9999832022513042],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.7916666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2540285188467213,6.096178417496875,-0.22735820993653652,0.9999994813584684,-0.0010183131372059895,-1.7920639342403066e-05,0.0010184007984149757,0.9999822473880391,0.005870925700620255,1.1941880435836771e-05,-0.005870940906107791,0.9999827658066263],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.8333333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.25676745594094014,6.162846284721045,-0.23008089083331953,0.9999994702383451,-0.0010291715316273625,-1.8138000522499587e-05,0.0010292610375339378,0.9999818665154975,0.005933570754406925,1.2031009516050295e-05,-0.005933586279765257,0.9999823960496083],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.875,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2589458805286083,6.2158758016878135,-0.23227040017736497,0.9999994613121499,-0.001037805370364242,-1.83145509074778e-05,0.0010378963754529985,0.9999815611076583,0.005983328154559986,1.2104683116020976e-05,-0.005983343940019981,0.9999820995641735],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.9166666666666667,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2605361396004785,6.254605972233691,-0.2338645936306944,0.9999994547453115,-0.0010441115340990431,-1.844409737581515e-05,0.001044203643870173,0.9999813364905361,0.006019660235549951,1.2158556461111525e-05,-0.006019676212695779,0.9999818815110921],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":1.9583333333333333,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.26151157539085046,6.278353053738475,-0.23484150743496146,0.999999450696691,-0.001047980518774777,-1.8524272497016936e-05,0.001048073313175163,0.9999811979766194,0.006041956270600168,1.2192071736520649e-05,-0.0060419723665293135,0.9999817470440527],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.0,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.26184251315209744,6.286412094569629,-0.23516579564962967,0.9999994493205289,-0.0010492924008092264,-1.8549833686196116e-05,0.0010493854183068196,0.9999811507325472,0.006049542945758157,1.2201744594021735e-05,-0.006049559080324007,0.9999817011756013],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.0416666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2615105689131366,6.278330858450604,-0.23483796763677858,0.9999994507053692,-0.001047972286806781,-1.8521509300505057e-05,0.001048065064390799,0.9999811981197386,0.006041934014309858,1.218938165541833e-05,-0.006041950107255112,0.999981747178577],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.0833333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2605361396004785,6.254605972233691,-0.2338645936306944,0.9999994547453115,-0.0010441115340990431,-1.844409737581515e-05,0.001044203643870173,0.9999813364905361,0.006019660235549951,1.2158556461111525e-05,-0.006019676212695779,0.9999818815110921],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.125,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2589458805286083,6.2158758016878135,-0.23227040017736497,0.9999994613121499,-0.001037805370364242,-1.83145509074778e-05,0.0010378963754529985,0.9999815611076583,0.005983328154559986,1.2104683116020976e-05,-0.005983343940019981,0.9999820995641735],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.1666666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.25676745594094014,6.162846284721045,-0.23008089083331953,0.9999994702383451,-0.0010291715316273625,-1.8138000522499587e-05,0.0010292610375339378,0.9999818665154975,0.005933570754406925,1.2031009516050295e-05,-0.005933586279765257,0.9999823960496083],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.2083333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2540274982555759,6.09615924545139,-0.22736340160241533,0.9999994813656116,-0.0010183061135383281,-1.7921102553088153e-05,0.001018393777149254,0.9999822476109359,0.0058708889526126184,1.1942422298454047e-05,-0.005870904158506163,0.9999827660223648],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.25,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.25075518847161454,6.016542592891651,-0.2241159225718204,0.9999994945015314,-0.0010053282026287746,-1.7660308431179106e-05,0.0010054136757422089,0.9999826974634741,0.005796025967443552,1.1833094495053431e-05,-0.005796040793476842,0.9999832027444755],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.2916666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.24697699899045178,5.924649223757121,-0.22036666337854513,0.9999995094684248,-0.0009903341069057575,-1.735705911909413e-05,0.0009904170665521739,0.9999832096168275,0.005709602303402117,1.170235378950002e-05,-0.005709616693389763,0.9999836999372889],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.3333333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.242720905476684,5.821181082122795,-0.21615305341610508,0.9999995260566571,-0.0009734458390503326,-1.701937568997225e-05,0.0009735260252683314,0.9999837774460454,0.005612226992650571,1.1555900578365252e-05,-0.005612240901578247,0.9999842511852495],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.375,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.23801355830981555,5.706796970702387,-0.2115111636843103,0.9999995440905391,-0.0009547469604277298,-1.6641977025395882e-05,0.0009548241016402725,0.9999843944395606,0.0055044698456012675,1.1386341464220129e-05,-0.005504483226222323,0.999984850152623],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.4166666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.23288330383074415,5.582195432189589,-0.2064726571656787,0.9999995633446659,-0.0009343697654438238,-1.623631523921254e-05,0.0009344436726597405,0.9999850535091337,0.00538698184119657,1.1202639603830056e-05,-0.0053869946608642305,0.9999854899762419],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.4583333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.22735549413551395,5.44803338608199,-0.2010724277270873,0.9999995836359334,-0.0009124024403431436,-1.580341605621899e-05,0.0009124729480337324,0.9999857480151029,0.005260338372883422,1.1003645257461059e-05,-0.005260350602858066,0.9999861641995141],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.5,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.22145914504919156,5.305000761057152,-0.19534636266363298,0.9999996047507211,-0.0008889672776690033,-1.534866253799505e-05,0.0008890342666328932,0.999986471091951,0.005125158645484407,1.0792356558694816e-05,-0.005125170265256662,0.9999868661703907],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.5416666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.21522091061890297,5.153779446178702,-0.1893056267905647,0.9999996265154215,-0.0008641459204965229,-1.486085059211606e-05,0.0008642092340037238,0.9999872158842287,0.004982088970277465,1.0555408749980677e-05,-0.004982099952427876,0.9999875892073093],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.5833333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2086683686125016,4.995058715515355,-0.18299724284469784,0.9999996487256358,-0.0008380588382310983,-1.4352335411381423e-05,0.0008381184022939747,0.9999879759234982,0.004831724947673477,1.0302893041394534e-05,-0.004831735279369365,0.9999883270458916],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.625,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.2018299197602527,4.829522004550819,-0.17644165418186578,0.9999996711818337,-0.0008108298200054792,-1.3828525332881814e-05,0.0008108856051578239,0.9999887445744048,0.004674739462364186,1.0037951530046663e-05,-0.004674749138577461,0.9999890732501682],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.6666666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.19473000957697661,4.6578149972391705,-0.16969615719557027,0.9999996937305804,-0.0007825356961927016,-1.3290147761975402e-05,0.000782587691990716,0.9999895164412858,0.00451160326556288,9.759517831553488e-06,-0.004511612284502087,0.9999898225778824],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.7083333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.18739983475695263,4.480647122041316,-0.16276141659501323,0.9999997161814457,-0.0007533092649534834,-1.2734996881813565e-05,0.0007533574695695183,0.9999902849689284,0.00434308879549361,9.463184132856017e-06,-0.004343097156849829,0.9999905686642925],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.75,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.1798659463604091,4.298723718043484,-0.15568332310870497,0.9999997383774638,-0.0007232543184466367,-1.2173566368421651e-05,0.0007232987919959383,0.9999910448112503,0.004169788503321059,9.15763980987444e-06,-0.004169796217536936,0.9999913063200312],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.7916666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.17215569604805614,4.112689235570872,-0.148475172859838,0.9999997601764954,-0.0006924684039625179,-1.1595802687586199e-05,0.0006925091797862493,0.9999917908044239,0.003992337009612157,8.831140258465375e-06,-0.003992344082356547,0.9999920305236132],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.8333333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.16429632503046324,3.923231525171498,-0.14119397529825994,0.999999781432,-0.0006610707572261704,-1.1018531138932974e-05,0.0006611079508275913,0.999992518427421,0.0038113023318557815,8.498908184592646e-06,-0.003811308783266798,0.9999927369001882],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.875,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.15631632101456724,3.7310171112108947,-0.1338468416131976,0.9999998020189524,-0.0006291686467289753,-1.0434138318415886e-05,0.0006292023558620297,0.9999932231754114,0.003627355462213988,8.151849280838008e-06,-0.0036273613092514534,0.9999934210700994],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.9166666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.14824422851626418,3.5367593395696235,-0.12645840695402544,0.9999998218210722,-0.0005968759076949159,-9.847578065685925e-06,0.0005969062611206194,0.999993900909736,0.0034411983732058338,7.793549601807503e-06,-0.003441203638137491,0.9999940790108616],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":2.9583333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.1401078986862001,3.3411350297885365,-0.1190578313048542,0.9999998407339326,-0.0005643104859232168,-9.262007329174926e-06,0.0005643376327997413,0.99999454828582,0.00325344765971064,7.426002205539184e-06,-0.003253452368445542,0.9999947074822652],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.0,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.13193408029942705,3.144781682290674,-0.11168975773599514,0.9999998586836644,-0.000531561235547387,-8.677787505392831e-06,0.0005315853337630461,0.9999951626324606,0.0030646580088251607,7.048692130098844e-06,-0.003064662188723366,0.9999953038869654],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.0416666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.12375362831565467,2.9484662111103126,-0.10435809786033459,0.9999998755769197,-0.0004987790238268341,-8.101241916379232e-06,0.0004988002577099582,0.9999957409819702,0.002875624492593598,6.666906235783254e-06,-0.002875628175700584,0.9999958653505259],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.0833333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.11559360813156264,2.752791401610073,-0.09710471179357627,0.9999998913716858,-0.00046604710607991984,-7.530749833145611e-06,0.00046606565831538993,0.9999962816030439,0.0026869244294103756,6.2784884762231985e-06,-0.0026869276473585058,0.9999963901836845],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.125,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.10748155678151144,2.5584530099116902,-0.08994915651752514,0.9999999060226289,-0.0004334814758057276,-6.967346021770349e-06,0.000433497534772162,0.9999967830636645,0.002499188310154943,5.883971771342145e-06,-0.0024991910956153607,0.9999968769997465],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.1666666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.09944845268867473,2.3661874451301586,-0.08289907990600531,0.9999999194898588,-0.0004012220503251951,-6.414208998391235e-06,0.00040123581416884324,0.9999972440801137,0.0023131887078639557,5.486089005211914e-06,-0.002313191095238809,0.9999973245548508],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.2083333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.09152140217289978,2.1766146190682627,-0.07599934335353935,0.9999999317686379,-0.0003693618947366306,-5.874505271036279e-06,0.0003693735671441295,0.9999976643394751,0.0021295254781459882,5.087925984692543e-06,-0.002129527502732098,0.9999977325407936],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.25,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.08373008334378333,1.9904504750631002,-0.06927464032948878,0.9999999428543009,-0.0003380277755930666,-5.349553335490254e-06,0.00033803755914582623,0.9999980438595071,0.001948847805368692,4.690778182318833e-06,-0.0019488495023507468,0.9999981009800041],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.2916666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.07610242659996988,1.8083626289509032,-0.0627332589032328,0.999999952763865,-0.000307325345766718,-4.837398052362496e-06,0.00030733343457688134,0.9999983830123076,0.0017718687684264989,4.292850048430441e-06,-0.001771870171425216,0.9999984302276024],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.3333333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.06866771572875222,1.6310395149196162,-0.05641367906811575,0.9999999615187527,-0.00027738708858021655,-4.346949451845827e-06,0.00027739368565751765,0.9999986827502177,0.0015992343704854806,3.9033367596197355e-06,-0.0015992355147612658,0.9999987212144481],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.375,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.061456865763601876,1.459163318724824,-0.05031719452094041,0.9999999691576597,-0.0002483337982734507,-3.873583331162611e-06,0.0002483390895912513,0.9999989442728139,0.0014317056103011483,3.518038349803465e-06,-0.001431706528106036,0.9999989751014955],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.4166666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.05449791120457074,1.2934411997602155,-0.04445980451121311,0.999999975733471,-0.0002202756602305289,-3.419231705575898e-06,0.00022027982500599785,0.9999991692914592,0.0012699973192143443,3.1394793671771226e-06,-0.001269998041583953,0.9999991935472341],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.4583333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.04782032137205052,1.1345224757671517,-0.03888256508978505,0.9999999813056089,-0.00019333874560356623,-2.9853836001833556e-06,0.00019334195324684222,0.9999993600501843,0.0011146829655127588,2.7698702832479327e-06,-0.0011146835218749374,0.9999993787362951],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.5,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.041452202353081474,0.983091340185208,-0.03360873793715492,0.9999999859455948,-0.00016763698855712383,-2.5789125222275278e-06,0.00016763940270229927,0.9999995189181488,0.0009664680567632034,2.416895486891113e-06,-0.0009664684755080755,0.9999995329663143],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.5416666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.03542459173671029,0.8398671381637789,-0.02863638369018046,0.9999999897303657,-0.00014329845369469296,-2.1958293081880687e-06,0.000143300218859152,0.9999996484776965,0.0008261413508401372,2.077443758345676e-06,-0.0008261416570188862,0.9999996587427655],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.5833333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.029766728308833448,0.7054978343738832,-0.02399729283961657,0.9999999927460874,-0.00012043442990115893,-1.83656436873042e-06,0.00012043567607861183,0.9999997516903083,0.0006943447045200668,1.7529409040498156e-06,-0.0006943449206707752,0.999999758941],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.625,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.02450716732040444,0.5806752808982379,-0.019709816839934554,0.9999999950811536,-9.917369276499222e-05,-1.5070585216367394e-06,9.917453825049327e-05,0.999999831619639,0.0005717736465195578,1.4503533640533584e-06,-0.0005717737931679734,0.9999998365362992],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.6666666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.019676681991609456,0.46609753495654754,-0.015783097661582098,0.9999999968274643,-7.964681028110876e-05,-1.2068014107330383e-06,7.964735601671824e-05,0.9999998914077662,0.0004591739901497194,1.170229536155698e-06,-0.0004591740848108872,0.9999998945788897],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.7083333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.015304747290998028,0.36245158500240376,-0.01224345448130435,0.9999999980800278,-6.196022701761283e-05,-9.349610303674427e-07,6.196055706884918e-05,0.9999999342704967,0.0003572392624640597,9.128263431107397e-07,-0.0003572393197083801,0.9999999361896155],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.75,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.011419517460037325,0.27038507785326976,-0.009128316234102062,0.9999999989308818,-4.6235816120829276e-05,-6.971184820722676e-07,4.623600030670416e-05,0.9999999634021598,0.0002665669014275118,6.847935183906806e-07,-0.00026656693337467896,0.9999999644708008],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.7916666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.008052197864472435,0.19060771554075837,-0.006421510299408758,0.9999999994682472,-3.2607774922394084e-05,-4.898062877511933e-07,3.260786642969582e-05,0.9999999817962659,0.00018800052701722914,4.836759999599094e-07,-0.0001880005428894771,0.9999999823277822],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.8333333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.005231189574267882,0.1238137512591498,-0.004164054048617798,0.9999999997755059,-2.118692674765721e-05,-3.1848089391411927e-07,2.1186965496425292e-05,0.9999999923135682,0.0001221637193531966,3.1589261751535647e-07,-0.00012216372607293247,0.9999999925379616],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.875,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.002986593762295032,0.07067785333199421,-0.0023723323141860847,0.999999999926745,-1.2102660109952756e-05,-1.832104187596273e-07,1.210267286158584e-05,0.9999999974934841,6.976069542491414e-05,1.8236612830263565e-07,-6.976069763608983e-05,0.9999999975667054],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.9166666666666665,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.0013464394345993065,0.03186460063655432,-0.0010701245805920692,0.9999999999851216,-5.4542631208326364e-06,-8.173457725912936e-08,5.454265688556448e-06,0.9999999994907022,3.1445911142014005e-05,8.156306296330795e-08,-3.144591158671384e-05,0.9999999995055737],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":3.9583333333333335,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.00034139322216104775,0.008077393412835764,-0.0002726131346660366,0.99999999999904,-1.38531061726066e-06,-2.3045531725995883e-08,1.3853108012107374e-06,0.9999999999671854,7.981795512645995e-06,2.3034474334882038e-08,-7.981795544564907e-06,0.9999999999681445],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}},{"time":4.0,"poses":{"Root":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Puff":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_L":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Corner_R":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0],"Carry":[0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0,0.0,0.0,0.0,1.0]}}]]==])
local clip = Instance.new("KeyframeSequence")
clip.Name = "TuckletIdleCandidate01"
clip.Loop = true
clip.Priority = Enum.AnimationPriority.Idle
for index, row in frames do
    local key = Instance.new("Keyframe")
    key.Name = string.format("Frame_%03d", index-1)
    key.Time = row.time
    local root: Pose? = nil
    for _, name in {"Root", "Puff", "Corner_L", "Corner_R", "Carry"} do
        local pose = Instance.new("Pose")
        pose.Name = name
        pose.Weight = 1
        pose.EasingStyle = Enum.PoseEasingStyle.Linear
        pose.EasingDirection = Enum.PoseEasingDirection.In
        pose.CFrame = CFrame.new(table.unpack(row.poses[name]))
        pose.Parent = if name == "Root" then key else root
        if name == "Root" then root = pose end
    end
    key.Parent = clip
end
clip.Parent = folder
folder.Parent = game.ServerStorage
return {Installed=true, Frames=#clip:GetKeyframes(), Persistence="Mock"}
