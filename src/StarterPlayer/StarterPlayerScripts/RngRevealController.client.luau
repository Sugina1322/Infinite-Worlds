local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local LootDropped = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("LootDropped")
local itemModels = ReplicatedStorage:WaitForChild("ItemModels")

local COLORS = {
	ink = Color3.fromRGB(12, 12, 10),
	raised = Color3.fromRGB(25, 23, 19),
	bronze = Color3.fromRGB(151, 105, 50),
	gold = Color3.fromRGB(230, 188, 103),
	ivory = Color3.fromRGB(238, 226, 203),
	muted = Color3.fromRGB(151, 137, 113),
	jade = Color3.fromRGB(87, 174, 124),
}

local RARITY_COLORS = {
	Common = Color3.fromRGB(180, 180, 174),
	Uncommon = Color3.fromRGB(92, 202, 145),
	Rare = Color3.fromRGB(105, 182, 238),
	Epic = Color3.fromRGB(190, 102, 221),
	Legendary = Color3.fromRGB(244, 166, 63),
	Mythic = Color3.fromRGB(226, 70, 90),
}

local oldGui = playerGui:FindFirstChild("RngRevealGui")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "RngRevealGui"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 29
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local scrim = Instance.new("Frame")
scrim.Name = "Scrim"
scrim.Size = UDim2.fromScale(1, 1)
scrim.BackgroundColor3 = COLORS.ink
scrim.BackgroundTransparency = 1
scrim.BorderSizePixel = 0
scrim.Active = true
scrim.Visible = false
scrim.Parent = gui

local panel = Instance.new("CanvasGroup")
panel.Name = "Reveal"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.new(0.5, 0, 0.5, 26)
panel.Size = UDim2.fromOffset(590, 260)
panel.BackgroundColor3 = COLORS.raised
panel.BackgroundTransparency = 0.03
panel.BorderSizePixel = 0
panel.GroupTransparency = 1
panel.Parent = scrim

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 4)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Name = "RarityStroke"
panelStroke.Color = COLORS.gold
panelStroke.Transparency = 0.16
panelStroke.Thickness = 1.4
panelStroke.Parent = panel

local accent = Instance.new("Frame")
accent.Name = "RarityAccent"
accent.Size = UDim2.new(0, 4, 1, 0)
accent.BackgroundColor3 = COLORS.gold
accent.BorderSizePixel = 0
accent.Parent = panel

local viewport = Instance.new("ViewportFrame")
viewport.Name = "ItemViewport"
viewport.Position = UDim2.fromOffset(22, 22)
viewport.Size = UDim2.fromOffset(205, 205)
viewport.BackgroundColor3 = COLORS.ink
viewport.BackgroundTransparency = 0.18
viewport.BorderSizePixel = 0
viewport.Ambient = Color3.fromRGB(160, 155, 142)
viewport.LightColor = Color3.fromRGB(255, 237, 202)
viewport.LightDirection = Vector3.new(-1, -0.7, -1)
viewport.Parent = panel

local viewportCorner = Instance.new("UICorner")
viewportCorner.CornerRadius = UDim.new(0, 3)
viewportCorner.Parent = viewport
local viewportStroke = Instance.new("UIStroke")
viewportStroke.Color = COLORS.bronze
viewportStroke.Transparency = 0.62
viewportStroke.Parent = viewport

local worldModel = Instance.new("WorldModel")
worldModel.Name = "DisplayWorld"
worldModel.Parent = viewport

local viewportCamera = Instance.new("Camera")
viewportCamera.Name = "ItemCamera"
viewportCamera.FieldOfView = 34
viewportCamera.Parent = viewport
viewport.CurrentCamera = viewportCamera

local kicker = Instance.new("TextLabel")
kicker.Name = "Kicker"
kicker.BackgroundTransparency = 1
kicker.Position = UDim2.fromOffset(252, 26)
kicker.Size = UDim2.new(1, -274, 0, 18)
kicker.Font = Enum.Font.GothamBold
kicker.Text = "RANDOM WORLDLING DROP"
kicker.TextColor3 = COLORS.bronze
kicker.TextSize = 9
kicker.TextXAlignment = Enum.TextXAlignment.Left
kicker.Parent = panel

local revealTitle = Instance.new("TextLabel")
revealTitle.Name = "RevealTitle"
revealTitle.BackgroundTransparency = 1
revealTitle.Position = UDim2.fromOffset(252, 45)
revealTitle.Size = UDim2.new(1, -274, 0, 32)
revealTitle.Font = Enum.Font.Antique
revealTitle.Text = "FATE DRAWN"
revealTitle.TextColor3 = COLORS.ivory
revealTitle.TextSize = 25
revealTitle.TextXAlignment = Enum.TextXAlignment.Left
revealTitle.Parent = panel

local itemName = Instance.new("TextLabel")
itemName.Name = "ItemName"
itemName.BackgroundTransparency = 1
itemName.Position = UDim2.fromOffset(252, 83)
itemName.Size = UDim2.new(1, -274, 0, 52)
itemName.Font = Enum.Font.Antique
itemName.Text = "CRACKED WORLD BLADE"
itemName.TextColor3 = COLORS.ivory
itemName.TextSize = 21
itemName.TextWrapped = true
itemName.TextXAlignment = Enum.TextXAlignment.Left
itemName.TextYAlignment = Enum.TextYAlignment.Top
itemName.Parent = panel

local rarity = Instance.new("TextLabel")
rarity.Name = "Rarity"
rarity.BackgroundTransparency = 1
rarity.Position = UDim2.fromOffset(252, 137)
rarity.Size = UDim2.new(1, -274, 0, 21)
rarity.Font = Enum.Font.GothamBold
rarity.Text = "COMMON"
rarity.TextColor3 = RARITY_COLORS.Common
rarity.TextSize = 11
rarity.TextXAlignment = Enum.TextXAlignment.Left
rarity.Parent = panel

local rngContext = Instance.new("TextLabel")
rngContext.Name = "RngContext"
rngContext.BackgroundTransparency = 1
rngContext.Position = UDim2.fromOffset(252, 163)
rngContext.Size = UDim2.new(1, -274, 0, 20)
rngContext.Font = Enum.Font.GothamMedium
rngContext.Text = "LUCK 5  |  RANDOM WORLD I DROP  |  +1 PER KILL"
rngContext.TextColor3 = COLORS.muted
rngContext.TextSize = 10
rngContext.TextXAlignment = Enum.TextXAlignment.Left
rngContext.Parent = panel

local claimButton = Instance.new("TextButton")
claimButton.Name = "ClaimButton"
claimButton.AnchorPoint = Vector2.new(1, 1)
claimButton.Position = UDim2.new(1, -22, 1, -22)
claimButton.Size = UDim2.fromOffset(140, 38)
claimButton.BackgroundColor3 = Color3.fromRGB(49, 42, 30)
claimButton.BorderSizePixel = 0
claimButton.AutoButtonColor = false
claimButton.Font = Enum.Font.GothamBold
claimButton.Text = "CLAIM"
claimButton.TextColor3 = COLORS.ivory
claimButton.TextSize = 11
claimButton.Parent = panel

local claimCorner = Instance.new("UICorner")
claimCorner.CornerRadius = UDim.new(0, 3)
claimCorner.Parent = claimButton
local claimStroke = Instance.new("UIStroke")
claimStroke.Color = COLORS.gold
claimStroke.Transparency = 0.32
claimStroke.Parent = claimButton

local isOpen = false
local revealSerial = 0
local displayedModel = nil
local basePivot = nil
local rotation = 0

local function clearModel()
	for _, child in ipairs(worldModel:GetChildren()) do
		child:Destroy()
	end
	displayedModel = nil
	basePivot = nil
end

local function renderModel(itemId)
	clearModel()
	local source = itemModels:FindFirstChild(itemId)
	if not source then return end
	local clone = source:Clone()
	clone.Name = "DisplayedItem"
	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
		end
	end
	clone.Parent = worldModel
	clone:PivotTo(CFrame.new())
	local boxCFrame, boxSize = clone:GetBoundingBox()
	clone:PivotTo(CFrame.new(-boxCFrame.Position) * clone:GetPivot())
	local centeredCFrame, centeredSize = clone:GetBoundingBox()
	local largest = math.max(centeredSize.X, centeredSize.Y, centeredSize.Z, 1)
	viewportCamera.CFrame = CFrame.lookAt(
		Vector3.new(largest * 0.35, largest * 0.12, largest * 2.5),
		Vector3.new(0, centeredSize.Y * 0.02, 0)
	)
	displayedModel = clone
	basePivot = clone:GetPivot()
	rotation = 0
end

local function hide()
	if not isOpen then return end
	isOpen = false
	revealSerial += 1
	local serial = revealSerial
	TweenService:Create(scrim, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		BackgroundTransparency = 1,
	}):Play()
	local tween = TweenService:Create(panel, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		GroupTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 22),
	})
	tween:Play()
	tween.Completed:Connect(function()
		if revealSerial == serial and not isOpen then
			scrim.Visible = false
			clearModel()
		end
	end)
end

local function formatOdds(oneIn)
	oneIn = math.max(1, tonumber(oneIn) or 1)
	if oneIn >= 1000000 then
		return string.format("1 IN %.2fM", oneIn / 1000000)
	elseif oneIn >= 1000 then
		return string.format("1 IN %.2fK", oneIn / 1000)
	elseif oneIn >= 100 then
		return string.format("1 IN %.0f", oneIn)
	elseif oneIn >= 10 then
		return string.format("1 IN %.1f", oneIn)
	end
	return string.format("1 IN %.2f", oneIn)
end

local function show(drop)
	revealSerial += 1
	local serial = revealSerial
	isOpen = true
	local rarityName = tostring(drop.rarity or "Common")
	local rarityColor = RARITY_COLORS[rarityName] or COLORS.gold
	panelStroke.Color = rarityColor
	accent.BackgroundColor3 = rarityColor
	rarity.Text = string.upper(rarityName) .. "  |  RNG RESULT"
	rarity.TextColor3 = rarityColor
	itemName.Text = string.upper(tostring(drop.name or "Unknown Relic"))
	local luckGain = math.max(0, tonumber(drop.luckGained) or 0)
	local dropChance = math.clamp(tonumber(drop.dropChance) or 0, 0, 1)
	local poolSize = math.max(0, math.floor(tonumber(drop.poolSize) or 0))
	local oddsText = dropChance > 0 and formatOdds(drop.oneIn) or "RNG"
	rngContext.Text = "LUCK " .. tostring(drop.luck or 0)
		.. (luckGain > 0 and (" (+" .. tostring(luckGain) .. ")") or "")
		.. "  |  " .. oddsText
		.. (poolSize > 0 and ("  |  " .. tostring(poolSize) .. "-ITEM POOL") or "")
	renderModel(drop.itemId)

	scrim.Visible = true
	scrim.BackgroundTransparency = 1
	panel.GroupTransparency = 1
	panel.Position = UDim2.new(0.5, 0, 0.5, 26)
	TweenService:Create(scrim, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0.5,
	}):Play()
	TweenService:Create(panel, TweenInfo.new(0.48, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
		GroupTransparency = 0,
		Position = UDim2.fromScale(0.5, 0.5),
	}):Play()

	task.delay(5.5, function()
		if revealSerial == serial then hide() end
	end)
end

local function applyResponsiveLayout()
	local camera = Workspace.CurrentCamera
	if not camera then return end
	local viewportSize = camera.ViewportSize
	if viewportSize.X < 700 or viewportSize.Y < 480 then
		panel.Size = UDim2.new(1, -28, 0, 218)
		viewport.Position = UDim2.fromOffset(16, 16)
		viewport.Size = UDim2.fromOffset(156, 156)
		kicker.Position = UDim2.fromOffset(190, 18)
		revealTitle.Position = UDim2.fromOffset(190, 38)
		revealTitle.TextSize = 19
		itemName.Position = UDim2.fromOffset(190, 71)
		itemName.Size = UDim2.new(1, -206, 0, 42)
		itemName.TextSize = 16
		rarity.Position = UDim2.fromOffset(190, 116)
		rngContext.Position = UDim2.fromOffset(190, 139)
		claimButton.Position = UDim2.new(1, -16, 1, -16)
		claimButton.Size = UDim2.fromOffset(112, 34)
	else
		panel.Size = UDim2.fromOffset(590, 260)
		viewport.Position = UDim2.fromOffset(22, 22)
		viewport.Size = UDim2.fromOffset(205, 205)
		kicker.Position = UDim2.fromOffset(252, 26)
		revealTitle.Position = UDim2.fromOffset(252, 45)
		revealTitle.TextSize = 25
		itemName.Position = UDim2.fromOffset(252, 83)
		itemName.Size = UDim2.new(1, -274, 0, 52)
		itemName.TextSize = 21
		rarity.Position = UDim2.fromOffset(252, 137)
		rngContext.Position = UDim2.fromOffset(252, 163)
		claimButton.Position = UDim2.new(1, -22, 1, -22)
		claimButton.Size = UDim2.fromOffset(140, 38)
	end
end

claimButton.MouseButton1Click:Connect(hide)

LootDropped.OnClientEvent:Connect(function(drop)
	if type(drop) == "table" and drop.isRandom == true then
		show(drop)
	end
end)

RunService.Heartbeat:Connect(function(deltaTime)
	if isOpen and displayedModel and displayedModel.Parent and basePivot then
		rotation += deltaTime * 0.7
		displayedModel:PivotTo(CFrame.Angles(0, rotation, 0) * basePivot)
	end
end)

local camera = Workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyResponsiveLayout)

applyResponsiveLayout()
