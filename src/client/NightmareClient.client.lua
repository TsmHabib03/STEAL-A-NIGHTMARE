--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("NightmareRemotes")
local request = remotes:WaitForChild("Request") :: RemoteFunction
local stateChanged = remotes:WaitForChild("StateChanged") :: RemoteEvent

local selectedCreatureId: string? = nil
local currentState: any = nil
local pendingHatchId: string? = nil
local function coinText(state: any): string
	local pending = state.PendingCoins or 0
	return string.format("Dream Coins · %d  (+%d/s)%s", state.Coins or 0, state.Rate or 0,
		if pending > 0 then string.format(" · %d saving", pending) else "")
end
local busy = false

local gui = Instance.new("ScreenGui")
gui.Name = "NightmareCollectionUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 10
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "CollectionPanel"
panel.AnchorPoint = Vector2.new(0, 0)
panel.Position = UDim2.new(0, 14, 0, 44)
panel.Size = UDim2.new(0, 320, 0, 420)
panel.BackgroundColor3 = Color3.fromRGB(30, 27, 42)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel
local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(360, 420)
sizeConstraint.MinSize = Vector2.new(250, 300)
sizeConstraint.Parent = panel
local scale = Instance.new("UIScale")
scale.Scale = math.clamp(workspace.CurrentCamera.ViewportSize.X / 1100, 0.76, 1)
scale.Parent = panel

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = panel
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 7)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = panel

local function makeLabel(name: string, height: number, text: string, fontSize: number): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.new(1, 0, 0, height)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(248, 245, 255)
	label.TextSize = fontSize
	label.Font = Enum.Font.GothamMedium
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	local orders = {Coins = 1, Plot = 2, CollectionHeader = 4, Status = 7}
	label.LayoutOrder = orders[name] or 10
	label.Parent = panel
	return label
end

local coinsLabel = makeLabel("Coins", 28, "Dream Coins · loading", 18)
coinsLabel.Font = Enum.Font.GothamBold
local plotLabel = makeLabel("Plot", 23, "Finding your plot…", 14)
local hatchRow = Instance.new("Frame")
hatchRow.Name = "StarterEggRow"
hatchRow.Size = UDim2.new(1, 0, 0, 58)
hatchRow.LayoutOrder = 3
hatchRow.BackgroundTransparency = 1
hatchRow.Visible = false
hatchRow.Parent = panel

local eggButton = Instance.new("TextButton")
eggButton.Name = "HatchStarter"
eggButton.Size = UDim2.fromScale(1, 1)
eggButton.BackgroundColor3 = Color3.fromRGB(148, 120, 211)
eggButton.TextColor3 = Color3.new(1, 1, 1)
eggButton.Text = "Hatch Starter Egg · 100"
eggButton.TextSize = 16
eggButton.Font = Enum.Font.GothamBold
eggButton.AutoButtonColor = true
eggButton.Parent = hatchRow
local eggCorner = Instance.new("UICorner")
eggCorner.CornerRadius = UDim.new(0, 10)
eggCorner.Parent = eggButton

-- Build once, outside render(). Missing art must not block the hatch request.
task.spawn(function()
	local assets = ReplicatedStorage:WaitForChild("NightmareAssets", 10)
	local eggs = assets and assets:WaitForChild("Eggs", 10)
	local template = eggs and eggs:WaitForChild("StarterEgg_v001", 10)
	if not template or not template:IsA("Model") or not template.Archivable
		or not template:FindFirstChildWhichIsA("MeshPart", true) then
		warn("StarterEgg_v001 preview unavailable")
		return
	end
	local view = Instance.new("ViewportFrame")
	view.Name = "StarterEggPreview"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromOffset(58, 58)
	view.Ambient = Color3.fromRGB(185, 181, 201)
	view.LightColor = Color3.fromRGB(255, 244, 229)
	view.LightDirection = Vector3.new(1, -1, 1)
	local egg = template:Clone()
	egg:PivotTo(CFrame.identity)
	egg.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 32
	local center = Vector3.new(0, 1.5, 0)
	camera.CFrame = CFrame.lookAt(center + Vector3.new(0.65, 0.35, -6.1), center)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = hatchRow
	eggButton.Position = UDim2.fromOffset(64, 0)
	eggButton.Size = UDim2.new(1, -64, 1, 0)
end)

local collectionLabel = makeLabel("CollectionHeader", 22, "Your collection", 15)
collectionLabel.Font = Enum.Font.GothamBold
local list = Instance.new("ScrollingFrame")
list.Name = "CreatureList"
list.Size = UDim2.new(1, 0, 0, 132)
list.BackgroundColor3 = Color3.fromRGB(42, 38, 57)
list.BorderSizePixel = 0
list.ScrollBarThickness = 6
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.LayoutOrder = 5
list.Parent = panel
local listCorner = Instance.new("UICorner")
listCorner.CornerRadius = UDim.new(0, 8)
listCorner.Parent = list
local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 6)
listPadding.PaddingBottom = UDim.new(0, 6)
listPadding.PaddingLeft = UDim.new(0, 6)
listPadding.PaddingRight = UDim.new(0, 6)
listPadding.Parent = list
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.Parent = list

local actionButton = Instance.new("TextButton")
actionButton.Name = "PlaceOrRemove"
actionButton.Size = UDim2.new(1, 0, 0, 48)
actionButton.BackgroundColor3 = Color3.fromRGB(103, 157, 143)
actionButton.TextColor3 = Color3.new(1, 1, 1)
actionButton.Text = "Select a Tucklet"
actionButton.TextSize = 16
actionButton.Font = Enum.Font.GothamBold
actionButton.LayoutOrder = 6
actionButton.Parent = panel
local actionCorner = Instance.new("UICorner")
actionCorner.CornerRadius = UDim.new(0, 10)
actionCorner.Parent = actionButton
local statusLabel = makeLabel("Status", 36, "Welcome home.", 13)
statusLabel.TextColor3 = Color3.fromRGB(214, 208, 230)

local function invoke(payload: any)
	if busy then return end
	busy = true
	local ok, result = pcall(function() return request:InvokeServer(payload) end)
	busy = false
	if not ok or type(result) ~= "table" then
		statusLabel.Text = "The request did not reach the server. Try again."
		return
	end
	statusLabel.Text = result.Message or "Done."
	if result.State then currentState = result.State end
	if currentState then
		task.defer(function()
			if currentState then
				coinsLabel.Text = coinText(currentState)
				plotLabel.Text = currentState.Plot and ("Your home · " .. currentState.Plot:gsub("_", " ")) or "Waiting for a plot"
				hatchRow.Visible = currentState.StarterEggAvailable == true
			end
		end)
	end
end

local function render(state: any, message: string?)
	if type(state) ~= "table" then return end
	currentState = state
	coinsLabel.Text = state.Ready and coinText(state) or "Dream Coins · loading"
	plotLabel.Text = state.Plot and ("Your home · " .. state.Plot:gsub("_", " ")) or "Finding your plot…"
	hatchRow.Visible = state.StarterEggAvailable == true
	if message and message ~= "" then statusLabel.Text = message end
	for _, child in ipairs(list:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
	for _, creature in ipairs(state.Creatures or {}) do
		local row = Instance.new("TextButton")
		row.Name = "Creature_" .. creature.Id
		row.Size = UDim2.new(1, -2, 0, 38)
		row.BackgroundColor3 = if selectedCreatureId == creature.Id then Color3.fromRGB(100, 82, 144) else Color3.fromRGB(61, 55, 77)
		row.TextColor3 = Color3.new(1, 1, 1)
		row.TextSize = 14
		row.Font = Enum.Font.GothamMedium
		row.Text = (creature.Name or "Tucklet") .. (creature.Bound and " · bound" or "") .. (creature.Slot and (" · pedestal " .. creature.Slot) or " · stored")
		row.LayoutOrder = tonumber(creature.Slot) or 100
		row.Parent = list
		local rowCorner = Instance.new("UICorner")
		rowCorner.CornerRadius = UDim.new(0, 7)
		rowCorner.Parent = row
		row.Activated:Connect(function() selectedCreatureId = creature.Id statusLabel.Text = "Selected " .. (creature.Name or "Tucklet") render(state, nil) end)
	end
	if not selectedCreatureId and # (state.Creatures or {}) > 0 then selectedCreatureId = state.Creatures[1].Id end
	local selected: any = nil
	for _, creature in ipairs(state.Creatures or {}) do if creature.Id == selectedCreatureId then selected = creature break end end
	if selected and selected.Slot then
		actionButton.Text = if selected.Bound then "Bound Starter · on pedestal 1" else ("Remove from pedestal " .. selected.Slot)
		actionButton.Active = not selected.Bound
		actionButton.BackgroundTransparency = if selected.Bound then 0.35 else 0
	elseif selected then
		actionButton.Text = "Place Tucklet on next pedestal"
		actionButton.Active = true
		actionButton.BackgroundTransparency = 0
	else
		actionButton.Text = "Select a Tucklet"
		actionButton.Active = false
		actionButton.BackgroundTransparency = 0.35
	end
end

eggButton.Activated:Connect(function()
	statusLabel.Text = "Warming the egg…"
	pendingHatchId = pendingHatchId or game:GetService("HttpService"):GenerateGUID(false)
	local operationId = pendingHatchId
	local ok, result = pcall(function() return request:InvokeServer({Action = "HatchStarter", OperationId = operationId}) end)
	if ok and type(result) == "table" then
		if result.Ok then pendingHatchId = nil end
		render(result.State, result.Message)
	else statusLabel.Text = "Hatch outcome pending. Retry to check the same request." end
end)

actionButton.Activated:Connect(function()
	if not currentState or not selectedCreatureId then return end
	for _, creature in ipairs(currentState.Creatures or {}) do
		if creature.Id == selectedCreatureId then
			if creature.Slot then
				if creature.Bound then statusLabel.Text = "Your starter is safely bound to pedestal 1." return end
				invoke({Action = "Remove", Slot = creature.Slot})
			else
				local used: {[number]: boolean} = {}
				for slot in pairs(currentState.Placements or {}) do used[tonumber(slot) or slot] = true end
				local freeSlot = if creature.Bound then 1 else nil
				if freeSlot == nil then for slot = 2, 3 do if not used[slot] then freeSlot = slot break end end end
				if freeSlot == nil then statusLabel.Text = "No open pedestal. Remove a Tucklet first." return end
				invoke({Action = "Place", CreatureId = selectedCreatureId, Slot = freeSlot})
			end
			return
		end
	end
end)

stateChanged.OnClientEvent:Connect(render)
task.delay(0.75, function()
	if not player.Parent then return end
	local ok, result = pcall(function() return request:InvokeServer({Action = "GetState"}) end)
	if ok and type(result) == "table" and result.State then render(result.State, result.Message) end
end)
