--!strict
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("NightmareShared"):WaitForChild("GameConfig"))
local Definitions = require(ReplicatedStorage.NightmareShared:WaitForChild("CreatureDefinitions"))
local ProfileService = require(script.Parent:WaitForChild("ProfileService"))
local CreatureModel = require(script.Parent:WaitForChild("CreatureModel"))
local CreatureAnimationService = require(script.Parent:WaitForChild("CreatureAnimationService"))

local StorageConfig = require(script.Parent.StorageConfig)
local PersistenceLifecycleService = require(script.Parent.PersistenceLifecycleService)
local PersistencePolicy = require(script.Parent.PersistencePolicy)
local persistence = PersistenceLifecycleService.new(ProfileService, {Now = os.clock, Spawn = task.spawn, Wait = task.wait}, PersistencePolicy)

local CollectionService = {}
local playerPlots: {[Player]: Folder} = {}
local plotOwners: {[Folder]: Player} = {}
local displays: {[string]: Model} = {}
local lastRequest: {[Player]: number} = {}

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
	local income = persistence:GetStatus(player)
	return {
		Ready = true,
		PendingCoins = income and math.floor(income.Pending) or 0,
		PersistencePending = income and (income.BatchAmount ~= nil or income.Error ~= nil) or false,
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
	if persistence:IsClosing() then return {Ok = false, Message = "Server is saving. Please reconnect."} end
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
		local operationId = payload.OperationId
		if type(operationId) ~= "string" or #operationId == 0 or #operationId > 80 then
			return {Ok = false, Message = "A valid operation ID is required.", State = snapshot(player)}
		end
		-- Allocate once outside UpdateAsync. Receipt replay returns the saved ID.
		local id = "C_" .. HttpService:GenerateGUID(false)
		local ok, mutationError = ProfileService.Mutate(player, function(nextData)
			if not nextData.StarterEggAvailable or nextData.StarterHatched then return false, "AlreadyHatched", nil end
			if nextData.Coins < Config.StarterEggCost then return false, "InsufficientCoins", nil end
			if ownedCount(nextData) >= Config.MaxOwnedCreatures then return false, "CollectionFull", nil end
			nextData.Coins -= Config.StarterEggCost
			nextData.StarterEggAvailable = false
			nextData.StarterHatched = true
			nextData.Creatures[id] = {SpeciesId = "NM001", Bound = true}
			return true, nil, id
		end, {Id = operationId, Fingerprint = "HatchStarter:v1"})
		if not ok then return {Ok = false, Message = "Save outcome could not be confirmed. Check your collection before retrying. " .. tostring(mutationError), State = snapshot(player)} end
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
		persistence:SetRate(player, getRate(ProfileService.Get(player)))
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
		persistence:SetRate(player, getRate(ProfileService.Get(player)))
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
	if StorageConfig.Adapter == "Mock" and not ProfileService.PrepareMockProfile(player) then
		warn("Nightmare profile unavailable. This Studio mock adapter cannot load this account.")
		return
	end
	while player.Parent == Players and player.Presence ~= Enum.PlayerPresence.Connected do
		player:GetPropertyChangedSignal("Presence"):Wait()
	end
	if player.Parent ~= Players then return end
	if persistence:IsClosing() then return end
	local loaded, loadError = ProfileService.Load(player)
	if not loaded then player:Kick("Your collection is unavailable (" .. tostring(loadError) .. "). Please retry."); return end
	local data = ProfileService.Get(player)
	if not data or not validProfile(data) then ProfileService.Close(player); player:Kick("Your collection data needs recovery. No changes were made."); return end
	local tracked, trackError = persistence:Track(player, getRate(data))
	if not tracked then ProfileService.Close(player); player:Kick("Persistence unavailable (" .. tostring(trackError) .. "). Please retry."); return end
	local plot = allocatePlot(player)
	if not plot then persistence:BeginClose(player); player:Kick("All six plots are currently occupied. Please try another server."); return end
	plot:SetAttribute("OwnerName", player.DisplayName)
	rebuildDisplays(player)
	sendSnapshot(player, "Welcome home. Your Starter Egg and 100 Dream Coins are ready.")
end

local function onPlayerRemoving(player: Player)
	local plot = playerPlots[player]
	local accepted, reason = persistence:BeginClose(player)
	if not accepted then warn("[Persistence] departure remains pending " .. tostring(reason)) end
	if plot then
		for slot = 1, 3 do destroyDisplay(plot.Name, slot) end
		plot:SetAttribute("AssignedUserId", nil)
		plot:SetAttribute("OwnerName", nil)
		plotOwners[plot] = nil
	end
	lastRequest[player] = nil
	playerPlots[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in ipairs(Players:GetPlayers()) do task.spawn(onPlayerAdded, player) end

task.spawn(function()
	while not persistence:IsClosing() do
		task.wait(Config.IncomeIntervalSeconds)
		persistence:Pump()
		for _, player in ipairs(Players:GetPlayers()) do sendSnapshot(player, nil) end
	end
end)

game:BindToClose(function()
	local completed, reason = persistence:Shutdown(StorageConfig.ShutdownSeconds)
	if not completed then warn("[Persistence] shutdown incomplete " .. tostring(reason)) end
end)

return CollectionService
