local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local player = Players.LocalPlayer
local modules = ReplicatedStorage:WaitForChild("Modules")
local ItemViewportRenderer = require(modules:WaitForChild("ItemViewportRenderer"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local InventoryUpdated = remotes:WaitForChild("InventoryUpdated")
local RequestInventory = remotes:WaitForChild("RequestInventory")
local InventoryAction = remotes:WaitForChild("InventoryAction")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local OpenInventory = clientSignals:WaitForChild("OpenInventory")
local PlaySFX = clientSignals:WaitForChild("PlaySFX")

local gui = script.Parent
local root = gui:WaitForChild("Root")
local SLOT_COUNT = 8

local COLORS = {
	ink = Color3.fromRGB(12, 12, 10),
	raisedInk = Color3.fromRGB(25, 23, 19),
	hoverInk = Color3.fromRGB(42, 35, 26),
	bronze = Color3.fromRGB(145, 102, 48),
	gold = Color3.fromRGB(225, 183, 97),
	ivory = Color3.fromRGB(238, 224, 194),
	muted = Color3.fromRGB(145, 132, 109),
	jade = Color3.fromRGB(72, 128, 98),
	red = Color3.fromRGB(145, 48, 39),
	error = Color3.fromRGB(225, 104, 83),
}

local RARITY_COLORS = {
	Common = Color3.fromRGB(193, 187, 175),
	Uncommon = Color3.fromRGB(104, 174, 127),
	Rare = Color3.fromRGB(91, 151, 202),
	Epic = Color3.fromRGB(157, 105, 182),
	Legendary = Color3.fromRGB(221, 164, 72),
	Mythic = Color3.fromRGB(202, 70, 58),
	Secret = Color3.fromRGB(69, 190, 162),
}

local KEY_TO_SLOT = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
	[Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.Six] = 6,
	[Enum.KeyCode.Seven] = 7,
	[Enum.KeyCode.Eight] = 8,
}

local latestSnapshot = nil
local actionBusy = false
local infoSerial = 0
local infoLocked = false
local hoveredSource = nil
local slots = {}

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, transparency, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Name = "Border"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.Thickness = thickness
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent
	return stroke
end

local function makeLabel(parent, name, text, position, size, font, textSize, color, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Position = position
	label.Size = size
	label.Font = font
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize
	label.TextStrokeColor3 = COLORS.ink
	label.TextStrokeTransparency = 0.28
	label.TextXAlignment = alignment or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.ZIndex = 44
	label.Parent = parent
	return label
end

local legacyButton = root:FindFirstChild("ItemsButton") or root:FindFirstChild("AttackButton")
if legacyButton and legacyButton:IsA("GuiButton") then
	legacyButton.Visible = false
	legacyButton.Active = false
end

local quickbar = Instance.new("Frame")
quickbar.Name = "EquipmentQuickbar"
quickbar.AnchorPoint = Vector2.new(0.5, 1)
quickbar.BackgroundTransparency = 1
quickbar.BorderSizePixel = 0
quickbar.ClipsDescendants = false
quickbar.Position = UDim2.new(0.5, 0, 1, -24)
quickbar.Size = UDim2.fromOffset(570, 58)
quickbar.ZIndex = 40
quickbar.Parent = root

local listLayout = Instance.new("UIListLayout")
listLayout.Name = "SlotLayout"
listLayout.FillDirection = Enum.FillDirection.Horizontal
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = quickbar

local infoLabel = makeLabel(
	root,
	"InfoLabel",
	"",
	UDim2.new(0.5, 0, 0, -8),
	UDim2.fromOffset(500, 24),
	Enum.Font.Antique,
	13,
	COLORS.ivory,
	Enum.TextXAlignment.Center
)
infoLabel.AnchorPoint = Vector2.new(0.5, 1)
infoLabel.BackgroundColor3 = COLORS.ink
infoLabel.BackgroundTransparency = 0.12
infoLabel.TextTruncate = Enum.TextTruncate.AtEnd
infoLabel.Visible = false
infoLabel.ZIndex = 50
addCorner(infoLabel, 3)
addStroke(infoLabel, COLORS.bronze, 0.45, 1)

local function itemIsEquipped(item)
	if not item then
		return false
	end
	local equipped = latestSnapshot and latestSnapshot.equipped or {}
	if equipped[item.type] == item.id then
		return true
	end
	local attributeName = item.type == "Weapon" and "EquippedWeaponId" or "EquippedRelicId"
	return player:GetAttribute(attributeName) == item.id or item.equipped == true
end

local function rarityColor(item)
	return item and (RARITY_COLORS[item.rarity] or COLORS.gold) or COLORS.bronze
end

local function setInfo(text, color)
	infoLabel.Text = text or ""
	infoLabel.TextColor3 = color or COLORS.ivory
	infoLabel.Visible = text ~= nil and text ~= ""
end

local function itemInfo(item)
	if not item then
		return "EMPTY EQUIPMENT SLOT", COLORS.muted
	end
	local power = math.max(0, tonumber(item.effectiveDamage) or tonumber(item.damage) or 0)
	local trial = item.isTutorialLoan and "  |  TRIAL GEAR" or ""
	return string.format(
		"%s  |  %s %s  |  +%d POWER%s",
		string.upper(item.name or item.id),
		string.upper(item.rarity or "Common"),
		string.upper(item.type or "Item"),
		power,
		trial
	), rarityColor(item)
end

local function refreshHoveredInfo()
	if infoLocked then
		return
	end
	if hoveredSource == "Bag" then
		setInfo("TRAVELER'S CACHE", COLORS.gold)
	elseif type(hoveredSource) == "number" and slots[hoveredSource] then
		local text, color = itemInfo(slots[hoveredSource].item)
		setInfo(text, color)
	else
		setInfo(nil)
	end
end

local function showStatus(text, color, duration)
	infoSerial += 1
	local serial = infoSerial
	infoLocked = true
	setInfo(text, color)
	task.delay(duration or 1.8, function()
		if infoSerial ~= serial then
			return
		end
		infoLocked = false
		refreshHoveredInfo()
	end)
end

local function createSlot(index)
	local button = Instance.new("TextButton")
	button.Name = "Slot" .. index
	button.LayoutOrder = index
	button.AutoButtonColor = false
	button.BackgroundColor3 = COLORS.ink
	button.BackgroundTransparency = 0.08
	button.BorderSizePixel = 0
	button.ClipsDescendants = true
	button.Selectable = true
	button.Text = ""
	button.ZIndex = 41
	button:SetAttribute("IWQuickbarSlot", index)
	button.Parent = quickbar
	addCorner(button, 3)

	local stroke = addStroke(button, COLORS.bronze, 0.46, 1)
	stroke.Name = "SlotStroke"

	local scale = Instance.new("UIScale")
	scale.Name = "HoverScale"
	scale.Scale = 1
	scale.Parent = button

	local innerLine = Instance.new("Frame")
	innerLine.Name = "InnerLine"
	innerLine.BackgroundColor3 = COLORS.bronze
	innerLine.BackgroundTransparency = 0.72
	innerLine.BorderSizePixel = 0
	innerLine.Position = UDim2.fromOffset(3, 3)
	innerLine.Size = UDim2.new(1, -6, 0, 1)
	innerLine.ZIndex = 43
	innerLine.Parent = button

	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "ItemViewport"
	viewport.BackgroundTransparency = 1
	viewport.BorderSizePixel = 0
	viewport.Position = UDim2.fromOffset(3, 3)
	viewport.Size = UDim2.new(1, -6, 1, -6)
	viewport.ZIndex = 42
	viewport.Parent = button

	local emptyGlyph = makeLabel(
		button,
		"EmptyGlyph",
		"+",
		UDim2.fromScale(0, 0),
		UDim2.fromScale(1, 1),
		Enum.Font.Garamond,
		24,
		COLORS.muted,
		Enum.TextXAlignment.Center
	)
	emptyGlyph.TextStrokeTransparency = 1
	emptyGlyph.ZIndex = 43

	local numberLabel = makeLabel(
		button,
		"NumberLabel",
		tostring(index),
		UDim2.fromOffset(5, 2),
		UDim2.fromOffset(14, 14),
		Enum.Font.GothamBold,
		9,
		COLORS.ivory,
		Enum.TextXAlignment.Left
	)
	numberLabel.TextYAlignment = Enum.TextYAlignment.Top

	local typeLabel = makeLabel(
		button,
		"TypeLabel",
		"",
		UDim2.new(1, -17, 0, 2),
		UDim2.fromOffset(12, 14),
		Enum.Font.GothamBold,
		8,
		COLORS.muted,
		Enum.TextXAlignment.Right
	)
	typeLabel.TextYAlignment = Enum.TextYAlignment.Top

	local countLabel = makeLabel(
		button,
		"CountLabel",
		"",
		UDim2.new(0, 4, 1, -17),
		UDim2.new(1, -8, 0, 14),
		Enum.Font.GothamBold,
		8,
		COLORS.ivory,
		Enum.TextXAlignment.Right
	)

	local accent = Instance.new("Frame")
	accent.Name = "RarityAccent"
	accent.AnchorPoint = Vector2.new(0, 1)
	accent.BackgroundColor3 = COLORS.bronze
	accent.BackgroundTransparency = 0.56
	accent.BorderSizePixel = 0
	accent.Position = UDim2.new(0, 4, 1, -3)
	accent.Size = UDim2.new(1, -8, 0, 2)
	accent.ZIndex = 45
	accent.Parent = button

	local slot = {
		button = button,
		stroke = stroke,
		scale = scale,
		innerLine = innerLine,
		viewport = viewport,
		emptyGlyph = emptyGlyph,
		numberLabel = numberLabel,
		typeLabel = typeLabel,
		countLabel = countLabel,
		accent = accent,
		item = nil,
		renderedId = nil,
		hovered = false,
	}
	slots[index] = slot
	return slot
end

local function updateSlotStyle(slot, animated)
	local item = slot.item
	local color = rarityColor(item)
	local equipped = itemIsEquipped(item)
	local hovering = slot.hovered
	local targetBackground = hovering and COLORS.hoverInk or (equipped and COLORS.raisedInk or COLORS.ink)
	local targetTransparency = item and (hovering and 0 or 0.05) or 0.16
	local targetStrokeColor = equipped and COLORS.gold or color
	local targetStrokeTransparency = hovering and 0.05 or (equipped and 0.08 or (item and 0.34 or 0.62))
	local targetThickness = hovering and 2 or (equipped and 1.5 or 1)

	local function apply()
		slot.button.BackgroundColor3 = targetBackground
		slot.button.BackgroundTransparency = targetTransparency
		slot.stroke.Color = targetStrokeColor
		slot.stroke.Transparency = targetStrokeTransparency
		slot.stroke.Thickness = targetThickness
		slot.scale.Scale = hovering and 1.04 or 1
	end

	if not animated then
		apply()
		return
	end

	local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(slot.button, info, {
		BackgroundColor3 = targetBackground,
		BackgroundTransparency = targetTransparency,
	}):Play()
	TweenService:Create(slot.stroke, info, {
		Color = targetStrokeColor,
		Transparency = targetStrokeTransparency,
		Thickness = targetThickness,
	}):Play()
	TweenService:Create(slot.scale, info, { Scale = hovering and 1.04 or 1 }):Play()
end

local function renderSlot(slot, item)
	slot.item = item
	local itemId = item and item.id or nil
	local color = rarityColor(item)
	local equipped = itemIsEquipped(item)

	slot.button:SetAttribute("ItemId", itemId)
	slot.button:SetAttribute("Equipped", equipped)
	slot.emptyGlyph.Visible = item == nil
	slot.emptyGlyph.Text = item and "" or "+"
	slot.emptyGlyph.TextColor3 = COLORS.muted
	slot.typeLabel.Text = item and (item.type == "Weapon" and "W" or "R") or ""
	slot.typeLabel.TextColor3 = color
	slot.countLabel.Text = item and (tonumber(item.count) or 0) > 1 and ("x" .. tostring(item.count)) or ""
	slot.accent.BackgroundColor3 = equipped and COLORS.gold or color
	slot.accent.BackgroundTransparency = equipped and 0.02 or (item and 0.48 or 0.78)
	slot.innerLine.BackgroundColor3 = equipped and COLORS.gold or color
	slot.innerLine.BackgroundTransparency = equipped and 0.32 or 0.72

	if slot.renderedId ~= itemId then
		slot.renderedId = itemId
		if itemId then
			local rendered = ItemViewportRenderer.Render(slot.viewport, itemId, {
				fieldOfView = 31,
				padding = 1.22,
				rotationSpeed = 0.12,
				startAngle = item.type == "Relic" and 0.55 or -0.35,
			})
			slot.viewport.Visible = rendered
			slot.emptyGlyph.Visible = not rendered
			if not rendered then
				slot.emptyGlyph.Text = item.type == "Weapon" and "W" or "R"
				slot.emptyGlyph.TextColor3 = color
			end
		else
			ItemViewportRenderer.Clear(slot.viewport)
			slot.viewport.Visible = false
		end
	end

	updateSlotStyle(slot, false)
end

local function collectOwnedEquippables(snapshot)
	local owned = {}
	if type(snapshot) ~= "table" or type(snapshot.items) ~= "table" then
		return owned
	end
	for _, item in ipairs(snapshot.items) do
		if (item.type == "Weapon" or item.type == "Relic") and (tonumber(item.count) or 0) > 0 then
			table.insert(owned, item)
		end
	end
	return owned
end

local function render(snapshot)
	if type(snapshot) == "table" then
		latestSnapshot = snapshot
	end
	local owned = collectOwnedEquippables(latestSnapshot)
	for index = 1, SLOT_COUNT do
		renderSlot(slots[index], owned[index])
	end
	refreshHoveredInfo()
end

local function isBlockingInterfaceOpen()
	if not gui.Enabled or not root.Visible or UserInputService:GetFocusedTextBox() then
		return true
	end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return true
	end

	local mainMenu = playerGui:FindFirstChild("MainMenuGui")
	if mainMenu and mainMenu:IsA("ScreenGui") and mainMenu.Enabled then
		return true
	end

	for _, guiName in ipairs({ "InventoryGui", "ShopGui", "SettingsGui" }) do
		local screen = playerGui:FindFirstChild(guiName)
		local screenRoot = screen and screen:FindFirstChild("Root")
		if screen and screen:IsA("ScreenGui") and screen.Enabled and screenRoot and screenRoot.Visible then
			return true
		end
	end

	local inGameMenu = playerGui:FindFirstChild("InGameMenuGui")
	local overlay = inGameMenu and inGameMenu:FindFirstChild("Overlay")
	return overlay and overlay.Visible or false
end

local function pulseSlot(slot)
	TweenService:Create(
		slot.scale,
		TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Scale = 0.9 }
	):Play()
	task.delay(0.07, function()
		TweenService:Create(
			slot.scale,
			TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = slot.hovered and 1.04 or 1 }
		):Play()
	end)
end

local function openFullInventory(item)
	OpenInventory:Fire(item and item.id or nil, item and item.type or "All", "Quickbar")
end

local function activateSlot(index)
	if isBlockingInterfaceOpen() or actionBusy then
		return
	end
	local slot = slots[index]
	if not slot then
		return
	end
	pulseSlot(slot)

	local item = slot.item
	if not item then
		openFullInventory(nil)
		return
	end

	actionBusy = true
	local action = itemIsEquipped(item) and "unequip" or "equip"
	showStatus(action == "equip" and ("BINDING " .. string.upper(item.name)) or ("RELEASING " .. string.upper(item.name)), rarityColor(item), 0.8)
	task.spawn(function()
		local ok, response = pcall(function()
			return InventoryAction:InvokeServer(action, item.id)
		end)
		actionBusy = false
		if ok and type(response) == "table" then
			if response.snapshot then
				render(response.snapshot)
			end
			showStatus(response.message or "Equipment updated.", response.ok and COLORS.gold or COLORS.error, 1.8)
			if not response.ok then
				PlaySFX:Fire("UIError")
			end
		else
			showStatus("The cache could not bind that item.", COLORS.error, 2.2)
			PlaySFX:Fire("UIError")
		end
	end)
end

for index = 1, SLOT_COUNT do
	local slot = createSlot(index)
	slot.button.MouseEnter:Connect(function()
		slot.hovered = true
		hoveredSource = index
		updateSlotStyle(slot, true)
		refreshHoveredInfo()
	end)
	slot.button.MouseLeave:Connect(function()
		slot.hovered = false
		if hoveredSource == index then
			hoveredSource = nil
		end
		updateSlotStyle(slot, true)
		refreshHoveredInfo()
	end)
	slot.button.Activated:Connect(function()
		activateSlot(index)
	end)
end

local bagButton = Instance.new("TextButton")
bagButton.Name = "OpenInventoryButton"
bagButton.LayoutOrder = SLOT_COUNT + 1
bagButton.AutoButtonColor = false
bagButton.BackgroundColor3 = COLORS.ink
bagButton.BackgroundTransparency = 0.04
bagButton.BorderSizePixel = 0
bagButton.ClipsDescendants = true
bagButton.Selectable = true
bagButton.Text = ""
bagButton.ZIndex = 41
bagButton:SetAttribute("IWInventoryButton", true)
bagButton.Parent = quickbar
addCorner(bagButton, 3)
local bagStroke = addStroke(bagButton, COLORS.gold, 0.18, 1.5)

local bagScale = Instance.new("UIScale")
bagScale.Scale = 1
bagScale.Parent = bagButton

local bagHandle = Instance.new("Frame")
bagHandle.Name = "Handle"
bagHandle.AnchorPoint = Vector2.new(0.5, 0)
bagHandle.BackgroundColor3 = COLORS.gold
bagHandle.BorderSizePixel = 0
bagHandle.Position = UDim2.new(0.5, 0, 0.23, 0)
bagHandle.Size = UDim2.new(0.34, 0, 0.12, 0)
bagHandle.ZIndex = 43
bagHandle.Parent = bagButton
addCorner(bagHandle, 2)

local bagBody = Instance.new("Frame")
bagBody.Name = "Body"
bagBody.AnchorPoint = Vector2.new(0.5, 0.5)
bagBody.BackgroundColor3 = COLORS.jade
bagBody.BorderSizePixel = 0
bagBody.Position = UDim2.fromScale(0.5, 0.57)
bagBody.Size = UDim2.fromScale(0.56, 0.43)
bagBody.ZIndex = 44
bagBody.Parent = bagButton
addCorner(bagBody, 2)
addStroke(bagBody, COLORS.gold, 0.08, 1)

local bagClasp = Instance.new("Frame")
bagClasp.Name = "Clasp"
bagClasp.AnchorPoint = Vector2.new(0.5, 0.5)
bagClasp.BackgroundColor3 = COLORS.ivory
bagClasp.BorderSizePixel = 0
bagClasp.Position = UDim2.fromScale(0.5, 0.5)
bagClasp.Size = UDim2.fromScale(0.12, 0.16)
bagClasp.ZIndex = 45
bagClasp.Parent = bagBody

local bagHovered = false
local function updateBagStyle(animated)
	local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local background = bagHovered and COLORS.hoverInk or COLORS.ink
	local transparency = bagHovered and 0 or 0.04
	local strokeTransparency = bagHovered and 0.02 or 0.18
	local thickness = bagHovered and 2 or 1.5
	if animated then
		TweenService:Create(bagButton, info, {
			BackgroundColor3 = background,
			BackgroundTransparency = transparency,
		}):Play()
		TweenService:Create(bagStroke, info, {
			Transparency = strokeTransparency,
			Thickness = thickness,
		}):Play()
		TweenService:Create(bagScale, info, { Scale = bagHovered and 1.04 or 1 }):Play()
	else
		bagButton.BackgroundColor3 = background
		bagButton.BackgroundTransparency = transparency
		bagStroke.Transparency = strokeTransparency
		bagStroke.Thickness = thickness
		bagScale.Scale = bagHovered and 1.04 or 1
	end
end

bagButton.MouseEnter:Connect(function()
	bagHovered = true
	hoveredSource = "Bag"
	updateBagStyle(true)
	refreshHoveredInfo()
end)
bagButton.MouseLeave:Connect(function()
	bagHovered = false
	if hoveredSource == "Bag" then
		hoveredSource = nil
	end
	updateBagStyle(true)
	refreshHoveredInfo()
end)
bagButton.Activated:Connect(function()
	if isBlockingInterfaceOpen() then
		return
	end
	TweenService:Create(bagScale, TweenInfo.new(0.06), { Scale = 0.9 }):Play()
	task.delay(0.07, function()
		TweenService:Create(bagScale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = bagHovered and 1.04 or 1,
		}):Play()
	end)
	openFullInventory(nil)
end)

local function applyResponsiveLayout()
	local width = root.AbsoluteSize.X
	local height = root.AbsoluteSize.Y
	local slotSize
	local gap
	local bottomOffset
	local infoWidth
	local infoTextSize

	if width < 520 then
		slotSize = 36
		gap = 3
		bottomOffset = 10
		infoWidth = math.min(360, math.max(260, width - 28))
		infoTextSize = 10
	elseif width < 900 or height < 560 then
		slotSize = 44
		gap = 4
		bottomOffset = 12
		infoWidth = math.min(430, width - 32)
		infoTextSize = 11
	else
		slotSize = 58
		gap = 6
		bottomOffset = 24
		infoWidth = math.min(520, width - 48)
		infoTextSize = 13
	end

	local totalWidth = (SLOT_COUNT + 1) * slotSize + SLOT_COUNT * gap
	quickbar.Position = UDim2.new(0.5, 0, 1, -bottomOffset)
	quickbar.Size = UDim2.fromOffset(totalWidth, slotSize)
	listLayout.Padding = UDim.new(0, gap)
	infoLabel.Position = UDim2.new(0.5, 0, 1, -(bottomOffset + slotSize + 8))
	infoLabel.Size = UDim2.fromOffset(infoWidth, slotSize < 50 and 20 or 24)
	infoLabel.TextSize = infoTextSize
	for _, slot in ipairs(slots) do
		slot.button.Size = UDim2.fromOffset(slotSize, slotSize)
		slot.emptyGlyph.TextSize = slotSize < 40 and 18 or 24
		slot.numberLabel.TextSize = slotSize < 40 and 8 or 9
		slot.typeLabel.TextSize = slotSize < 40 and 7 or 8
		slot.countLabel.TextSize = slotSize < 40 and 7 or 8
	end
	bagButton.Size = UDim2.fromOffset(slotSize, slotSize)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	local index = KEY_TO_SLOT[input.KeyCode]
	if index then
		activateSlot(index)
	end
end)

InventoryUpdated.OnClientEvent:Connect(render)
player:GetAttributeChangedSignal("EquippedWeaponId"):Connect(function()
	render()
end)
player:GetAttributeChangedSignal("EquippedRelicId"):Connect(function()
	render()
end)
root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)

applyResponsiveLayout()
updateBagStyle(false)
render()

task.defer(function()
	local ok, snapshot = pcall(function()
		return RequestInventory:InvokeServer()
	end)
	if ok and snapshot then
		render(snapshot)
	else
		showStatus("Inventory is still loading.", COLORS.muted, 2)
	end
end)
