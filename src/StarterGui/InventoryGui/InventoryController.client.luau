local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local modules = ReplicatedStorage:WaitForChild("Modules")
local ItemViewportRenderer = require(modules:WaitForChild("ItemViewportRenderer"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local InventoryUpdated = remotes:WaitForChild("InventoryUpdated")
local LootDropped = remotes:WaitForChild("LootDropped")
local RequestInventory = remotes:WaitForChild("RequestInventory")
local InventoryAction = remotes:WaitForChild("InventoryAction")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local OpenInventory = clientSignals:WaitForChild("OpenInventory")
local PlaySFX = clientSignals:WaitForChild("PlaySFX")

local gui = script.Parent
local root = gui:WaitForChild("Root")
local panel = root:WaitForChild("Panel")
local panelScale = panel:WaitForChild("PanelScale")
local header = panel:WaitForChild("Header")
local title = header:WaitForChild("Title")
local kicker = header:WaitForChild("Kicker")
local summary = header:WaitForChild("Summary")
local closeButton = header:WaitForChild("CloseButton")
local headerRule = panel:WaitForChild("HeaderRule")
local toolbar = panel:WaitForChild("Toolbar")
local filters = toolbar:WaitForChild("Filters")
local filterGrid = filters:WaitForChild("FilterGrid")
local sortButton = toolbar:WaitForChild("SortButton")
local content = panel:WaitForChild("Content")
local itemsPane = content:WaitForChild("ItemsPane")
local list = itemsPane:WaitForChild("ItemList")
local emptyLabel = list:WaitForChild("EmptyLabel")
local detailPane = content:WaitForChild("DetailPane")
local selectionMark = detailPane:WaitForChild("SelectionMark")
local rarityLabel = detailPane:WaitForChild("RarityLabel")
local itemNameLabel = detailPane:WaitForChild("ItemName")
local itemTypeLabel = detailPane:WaitForChild("ItemType")
local descriptionLabel = detailPane:WaitForChild("Description")
local statRule = detailPane:WaitForChild("StatRule")
local damageLabel = detailPane:WaitForChild("DamageLabel")
local materialLabel = detailPane:WaitForChild("MaterialLabel")
local loadoutLabel = detailPane:WaitForChild("LoadoutLabel")
local messageLabel = detailPane:WaitForChild("MessageLabel")
local equipButton = detailPane:WaitForChild("EquipButton")
local dismantleButton = detailPane:WaitForChild("DismantleButton")
local upgradeButton
local fuseButton
local actionBar
local actionButtons
local actionGap = 5
local detailEquippable = false
local previewViewport = detailPane:WaitForChild("PreviewViewport")

local filterButtons = {
	All = filters:WaitForChild("AllButton"),
	Weapon = filters:WaitForChild("WeaponButton"),
	Relic = filters:WaitForChild("RelicButton"),
	Material = filters:WaitForChild("MaterialButton"),
}

local COLORS = {
	ink = Color3.fromRGB(13, 12, 10),
	raisedInk = Color3.fromRGB(24, 21, 17),
	warmInk = Color3.fromRGB(42, 33, 24),
	bronze = Color3.fromRGB(156, 111, 50),
	gold = Color3.fromRGB(231, 194, 122),
	ivory = Color3.fromRGB(239, 226, 201),
	muted = Color3.fromRGB(151, 134, 107),
	jade = Color3.fromRGB(75, 130, 101),
	red = Color3.fromRGB(139, 49, 39),
	error = Color3.fromRGB(222, 105, 86),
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

local RARITY_RANK = {
	Common = 1,
	Uncommon = 2,
	Rare = 3,
	Epic = 4,
	Legendary = 5,
	Mythic = 6,
	Secret = 7,
}

local SORT_MODES = { "Rarity", "Count", "Name" }
local latestSnapshot = nil
local selectedItemId = nil
local requestedFocusItemId = nil
local currentFilter = "All"
local sortIndex = 1
local layoutMode = "regular"
local isOpen = false
local actionBusy = false
local dismantleConfirmationId = nil
local fuseConfirmationId = nil
local confirmationSerial = 0
local activeTweens = {}
local messageSerial = 0
local previewItemId = nil
local forgeMode = false

local function setSelectedItemId(itemId)
	selectedItemId = itemId
	gui:SetAttribute("SelectedItemId", itemId or "")
end

local function tutorialFocusItemId()
	local stage = tonumber(player:GetAttribute("World1TutorialStage")) or 0
	if stage == 3 or stage == 4 then
		return "void_needle"
	elseif stage == 8 then
		return "riftwing_crest"
	end
	return nil
end

gui:SetAttribute("SelectedItemId", "")

local function addCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

local function addStroke(parent, color, transparency, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Transparency = transparency
	stroke.Thickness = thickness
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

local function makeLabel(parent, name, text, position, size, font, textSize, color, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Position = position
	label.Size = size
	label.Font = font
	label.Text = text
	label.TextSize = textSize
	label.TextColor3 = color
	label.TextXAlignment = alignment or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.BorderSizePixel = 0
	label.Parent = parent
	return label
end

actionBar = Instance.new("Frame")
actionBar.Name = "ActionBar"
actionBar.BackgroundTransparency = 1
actionBar.BorderSizePixel = 0
actionBar.Parent = detailPane

upgradeButton = equipButton:Clone()
upgradeButton.Name = "UpgradeButton"
upgradeButton.Text = "UPGRADE"

fuseButton = equipButton:Clone()
fuseButton.Name = "FuseButton"
fuseButton.Text = "FUSE"

for _, button in ipairs({ equipButton, upgradeButton, fuseButton, dismantleButton }) do
	button.Parent = actionBar
	button.AutoButtonColor = false
end

actionButtons = { equipButton, upgradeButton, fuseButton, dismantleButton }

local function layoutActionButtons(equippable)
	if not equippable then
		dismantleButton.Position = UDim2.fromScale(0, 0)
		dismantleButton.Size = UDim2.fromScale(1, 1)
		return
	end

	local widthOffset = -actionGap * 0.75
	for index, button in ipairs(actionButtons) do
		button.Position = UDim2.new((index - 1) * 0.25, (index - 1) * actionGap * 0.25, 0, 0)
		button.Size = UDim2.new(0.25, widthOffset, 1, 0)
	end
end

local function playTween(instance, info, goal)
	local tween = TweenService:Create(instance, info, goal)
	table.insert(activeTweens, tween)
	tween:Play()
	return tween
end

local function cancelTweens()
	for _, tween in ipairs(activeTweens) do
		tween:Cancel()
	end
	table.clear(activeTweens)
end

local function setMessage(text, color, clearAfter)
	messageSerial += 1
	local serial = messageSerial
	messageLabel.Text = text or ""
	messageLabel.TextColor3 = color or COLORS.gold
	if clearAfter and text ~= "" then
		task.delay(clearAfter, function()
			if messageSerial == serial then
				messageLabel.Text = ""
			end
		end)
	end
end

local function updateHeaderMode()
	if forgeMode then
		kicker.Text = "FRACTURED GROVE SHRINE"
		title.Text = "THE WORLD FORGE"
	else
		kicker.Text = "TRAVELER'S CACHE"
		title.Text = "RELICS & SPOILS"
	end
end

local function setOpen(open)
	if isOpen == open and root.Visible == open then
		return
	end

	isOpen = open
	cancelTweens()
	if open then
		root.Visible = true
		root.BackgroundTransparency = 1
		panel.Position = UDim2.fromScale(0.5, 0.515)
		panelScale.Scale = 0.965
		playTween(root, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 0.38,
		})
		playTween(panel, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(0.5, 0.5),
		})
		playTween(panelScale, TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		})
	else
		playTween(root, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			BackgroundTransparency = 1,
		})
		playTween(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.fromScale(0.5, 0.515),
		})
		playTween(panelScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Scale = 0.975,
		})
		task.delay(0.19, function()
			if not isOpen then
				root.Visible = false
			end
		end)
	end
end

local function updateSortText()
	local prefix = layoutMode == "regular" and "SORT: " or ""
	sortButton.Text = prefix .. string.upper(SORT_MODES[sortIndex])
end

local function applyResponsiveLayout()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	local viewport = camera.ViewportSize
	local shortWide = viewport.Y < 600
	local compact = not shortWide and viewport.X < 760

	if compact then
		layoutMode = "compact"
		panel.Size = UDim2.new(1, -12, 1, -12)
		kicker.Visible = true
		kicker.Position = UDim2.fromOffset(16, 6)
		title.Position = UDim2.fromOffset(16, 22)
		title.Size = UDim2.new(1, -74, 0, 34)
		title.TextSize = 23
		summary.AnchorPoint = Vector2.new(0, 0)
		summary.Position = UDim2.fromOffset(16, 54)
		summary.Size = UDim2.new(1, -78, 0, 19)
		summary.TextSize = 9
		summary.TextXAlignment = Enum.TextXAlignment.Left
		closeButton.Position = UDim2.new(1, -14, 0, 14)
		headerRule.Position = UDim2.fromOffset(12, 78)
		headerRule.Size = UDim2.new(1, -24, 0, 1)
		toolbar.Position = UDim2.fromOffset(12, 87)
		toolbar.Size = UDim2.new(1, -24, 0, 38)
		filters.Size = UDim2.new(1, -100, 1, 0)
		filterGrid.CellPadding = UDim2.fromOffset(4, 0)
		filterGrid.CellSize = UDim2.new(0.25, -3, 1, 0)
		sortButton.Size = UDim2.fromOffset(92, 38)
		sortButton.TextSize = 10
		content.Position = UDim2.fromOffset(12, 135)
		content.Size = UDim2.new(1, -24, 1, -147)
		itemsPane.Size = UDim2.new(1, 0, 0.43, -4)
		detailPane.Position = UDim2.new(0, 0, 0.43, 6)
		detailPane.Size = UDim2.new(1, 0, 0.57, -6)
		previewViewport.Visible = true
		previewViewport.Position = UDim2.new(1, -14, 0, 9)
		previewViewport.Size = UDim2.fromOffset(82, 78)
		rarityLabel.Position = UDim2.fromOffset(16, 10)
		rarityLabel.Size = UDim2.new(1, -116, 0, 18)
		itemNameLabel.Position = UDim2.fromOffset(16, 27)
		itemNameLabel.Size = UDim2.new(1, -120, 0, 43)
		itemNameLabel.TextSize = 22
		itemTypeLabel.Position = UDim2.fromOffset(16, 70)
		itemTypeLabel.Size = UDim2.new(1, -120, 0, 19)
		itemTypeLabel.TextSize = 10
		descriptionLabel.Position = UDim2.fromOffset(16, 94)
		descriptionLabel.Size = UDim2.new(1, -32, 0, 52)
		descriptionLabel.TextSize = 11
		statRule.Position = UDim2.fromOffset(16, 151)
		statRule.Size = UDim2.new(1, -32, 0, 1)
		damageLabel.Position = UDim2.fromOffset(16, 158)
		damageLabel.Size = UDim2.new(0.5, -18, 0, 22)
		damageLabel.TextSize = 10
		materialLabel.Position = UDim2.new(0.5, 3, 0, 158)
		materialLabel.Size = UDim2.new(0.5, -19, 0, 22)
		materialLabel.TextSize = 10
		loadoutLabel.Position = UDim2.new(0, 16, 1, -140)
		loadoutLabel.Size = UDim2.new(1, -32, 0, 48)
		loadoutLabel.TextSize = 9
		messageLabel.Position = UDim2.new(0, 16, 1, -84)
		messageLabel.Size = UDim2.new(1, -32, 0, 24)
		messageLabel.TextSize = 9
		actionGap = 4
		actionBar.Position = UDim2.new(0, 16, 1, -48)
		actionBar.Size = UDim2.new(1, -32, 0, 34)
		for _, button in ipairs(actionButtons) do
			button.TextSize = 8
		end

	elseif shortWide then
		layoutMode = "short"
		panel.Size = UDim2.new(1, -20, 1, -12)
		kicker.Visible = false
		title.Position = UDim2.fromOffset(18, 8)
		title.Size = UDim2.fromOffset(360, 38)
		title.TextSize = 24
		summary.AnchorPoint = Vector2.new(1, 0)
		summary.Position = UDim2.new(1, -66, 0, 11)
		summary.Size = UDim2.fromOffset(320, 26)
		summary.TextSize = 10
		summary.TextXAlignment = Enum.TextXAlignment.Right
		closeButton.Position = UDim2.new(1, -16, 0, 7)
		headerRule.Position = UDim2.fromOffset(18, 50)
		headerRule.Size = UDim2.new(1, -36, 0, 1)
		toolbar.Position = UDim2.fromOffset(18, 58)
		toolbar.Size = UDim2.new(1, -36, 0, 32)
		filters.Size = UDim2.new(1, -126, 1, 0)
		filterGrid.CellPadding = UDim2.fromOffset(5, 0)
		filterGrid.CellSize = UDim2.new(0.25, -4, 1, 0)
		sortButton.Size = UDim2.fromOffset(116, 32)
		sortButton.TextSize = 10
		content.Position = UDim2.fromOffset(18, 99)
		content.Size = UDim2.new(1, -36, 1, -111)
		itemsPane.Size = UDim2.new(0.57, -7, 1, 0)
		detailPane.Position = UDim2.new(0.57, 7, 0, 0)
		detailPane.Size = UDim2.new(0.43, -7, 1, 0)
		previewViewport.Visible = false
		rarityLabel.Position = UDim2.fromOffset(16, 6)
		rarityLabel.Size = UDim2.new(1, -32, 0, 18)
		itemNameLabel.Position = UDim2.fromOffset(16, 20)
		itemNameLabel.Size = UDim2.new(1, -32, 0, 34)
		itemNameLabel.TextSize = 20
		itemTypeLabel.Position = UDim2.fromOffset(16, 51)
		itemTypeLabel.Size = UDim2.new(1, -32, 0, 18)
		itemTypeLabel.TextSize = 9
		descriptionLabel.Position = UDim2.fromOffset(16, 70)
		descriptionLabel.Size = UDim2.new(1, -32, 0, 37)
		descriptionLabel.TextSize = 10
		statRule.Position = UDim2.fromOffset(16, 110)
		statRule.Size = UDim2.new(1, -32, 0, 1)
		damageLabel.Position = UDim2.fromOffset(16, 115)
		damageLabel.Size = UDim2.new(0.5, -18, 0, 20)
		damageLabel.TextSize = 9
		materialLabel.Position = UDim2.new(0.5, 3, 0, 115)
		materialLabel.Size = UDim2.new(0.5, -19, 0, 20)
		materialLabel.TextSize = 9
		loadoutLabel.Position = UDim2.fromOffset(16, 139)
		loadoutLabel.Size = UDim2.new(1, -32, 0, 32)
		loadoutLabel.TextSize = 8
		messageLabel.Position = UDim2.fromOffset(16, 172)
		messageLabel.Size = UDim2.new(1, -32, 0, 17)
		messageLabel.TextSize = 8
		actionGap = 3
		actionBar.Position = UDim2.new(0, 16, 1, -36)
		actionBar.Size = UDim2.new(1, -32, 0, 28)
		for _, button in ipairs(actionButtons) do
			button.TextSize = 8
		end

	else
		layoutMode = "regular"
		panel.Size = UDim2.fromOffset(math.min(960, viewport.X - 48), math.min(560, viewport.Y - 48))
		kicker.Visible = true
		kicker.Position = UDim2.fromOffset(24, 8)
		title.Position = UDim2.fromOffset(24, 24)
		title.Size = UDim2.fromOffset(420, 40)
		title.TextSize = 28
		summary.AnchorPoint = Vector2.new(0, 0)
		summary.Position = UDim2.new(1, -430, 0, 26)
		summary.Size = UDim2.fromOffset(330, 30)
		summary.TextSize = 11
		summary.TextXAlignment = Enum.TextXAlignment.Right
		closeButton.Position = UDim2.new(1, -20, 0, 20)
		headerRule.Position = UDim2.fromOffset(24, 78)
		headerRule.Size = UDim2.new(1, -48, 0, 1)
		toolbar.Position = UDim2.fromOffset(24, 89)
		toolbar.Size = UDim2.new(1, -48, 0, 38)
		filters.Size = UDim2.new(1, -144, 1, 0)
		filterGrid.CellPadding = UDim2.fromOffset(7, 0)
		filterGrid.CellSize = UDim2.new(0.25, -6, 1, 0)
		sortButton.Size = UDim2.fromOffset(132, 38)
		sortButton.TextSize = 12
		content.Position = UDim2.fromOffset(24, 139)
		content.Size = UDim2.new(1, -48, 1, -164)
		itemsPane.Size = UDim2.new(0.57, -8, 1, 0)
		detailPane.Position = UDim2.new(0.57, 8, 0, 0)
		detailPane.Size = UDim2.new(0.43, -8, 1, 0)
		previewViewport.Visible = true
		previewViewport.Position = UDim2.new(1, -18, 0, 14)
		previewViewport.Size = UDim2.fromOffset(112, 108)
		rarityLabel.Position = UDim2.fromOffset(20, 17)
		rarityLabel.Size = UDim2.new(1, -156, 0, 18)
		itemNameLabel.Position = UDim2.fromOffset(20, 36)
		itemNameLabel.Size = UDim2.new(1, -156, 0, 58)
		itemNameLabel.TextSize = 26
		itemTypeLabel.Position = UDim2.fromOffset(20, 91)
		itemTypeLabel.Size = UDim2.new(1, -156, 0, 22)
		itemTypeLabel.TextSize = 11
		descriptionLabel.Position = UDim2.fromOffset(20, 124)
		descriptionLabel.Size = UDim2.new(1, -40, 0, 74)
		descriptionLabel.TextSize = 13
		statRule.Position = UDim2.fromOffset(20, 206)
		statRule.Size = UDim2.new(1, -40, 0, 1)
		damageLabel.Position = UDim2.fromOffset(20, 220)
		damageLabel.Size = UDim2.new(0.5, -22, 0, 24)
		damageLabel.TextSize = 12
		materialLabel.Position = UDim2.new(0.5, 6, 0, 220)
		materialLabel.Size = UDim2.new(0.5, -26, 0, 24)
		materialLabel.TextSize = 12
		loadoutLabel.Position = UDim2.new(0, 20, 1, -154)
		loadoutLabel.Size = UDim2.new(1, -40, 0, 48)
		loadoutLabel.TextSize = 11
		messageLabel.Position = UDim2.new(0, 20, 1, -98)
		messageLabel.Size = UDim2.new(1, -40, 0, 28)
		messageLabel.TextSize = 11
		actionGap = 5
		actionBar.Position = UDim2.new(0, 20, 1, -58)
		actionBar.Size = UDim2.new(1, -40, 0, 40)
		for _, button in ipairs(actionButtons) do
			button.TextSize = 10
		end
	end

	layoutActionButtons(detailEquippable)
	updateSortText()
end

local function findItem(itemId)
	if not latestSnapshot or not latestSnapshot.items then
		return nil
	end
	for _, item in ipairs(latestSnapshot.items) do
		if item.id == itemId then
			return item
		end
	end
	return nil
end

local function itemNameFromId(itemId)
	local item = itemId and findItem(itemId)
	return item and item.name or "None"
end

local function clearRows()
	for _, child in ipairs(list:GetChildren()) do
		if child.Name == "ItemRow" then
			child:Destroy()
		end
	end
end

local function getVisibleItems()
	local visibleItems = {}
	if not latestSnapshot or not latestSnapshot.items then
		return visibleItems
	end

	for _, item in ipairs(latestSnapshot.items) do
		if item.count > 0 and (currentFilter == "All" or item.type == currentFilter) then
			table.insert(visibleItems, item)
		end
	end

	local sortMode = SORT_MODES[sortIndex]
	table.sort(visibleItems, function(a, b)
		if sortMode == "Rarity" then
			local aRank = RARITY_RANK[a.rarity] or 0
			local bRank = RARITY_RANK[b.rarity] or 0
			if aRank ~= bRank then
				return aRank > bRank
			end
		elseif sortMode == "Count" and a.count ~= b.count then
			return a.count > b.count
		elseif sortMode == "Name" and a.name ~= b.name then
			return a.name < b.name
		end

		if a.equipped ~= b.equipped then
			return a.equipped
		end
		return a.name < b.name
	end)

	return visibleItems
end

local function updateFilterVisuals()
	for filterName, button in pairs(filterButtons) do
		local active = currentFilter == filterName
		button.BackgroundColor3 = active and COLORS.warmInk or COLORS.raisedInk
		button.BackgroundTransparency = active and 0 or 0.08
		button.TextColor3 = active and COLORS.ivory or COLORS.muted
		local activeLine = button:FindFirstChild("ActiveLine")
		if activeLine then
			activeLine.BackgroundTransparency = active and 0 or 1
		end
	end
	updateSortText()
end

local function updatePreview(item)
	local itemId = item and item.count > 0 and (item.modelName or item.id) or nil
	if previewItemId == itemId then
		return
	end
	previewItemId = itemId
	if itemId then
		ItemViewportRenderer.Render(previewViewport, itemId, {
			fieldOfView = 29,
			padding = 1.24,
			rotationSpeed = 0.2,
			startAngle = -0.3,
		})
	else
		ItemViewportRenderer.Clear(previewViewport)
	end
end

local function updateDetail()
	local item = selectedItemId and findItem(selectedItemId)
	updatePreview(item)
	if not item or item.count <= 0 then
		setSelectedItemId(nil)
		rarityLabel.Text = "SELECT AN ITEM"
		rarityLabel.TextColor3 = COLORS.bronze
		selectionMark.BackgroundColor3 = COLORS.bronze
		itemNameLabel.Text = "No relic selected"
		itemTypeLabel.Text = "Choose a spoil from your collection."
		descriptionLabel.Text = "Its history, power, and refinement value will appear here."
		damageLabel.Text = "-- ATTACK POWER"
		materialLabel.Text = "-- ENERGY"
		detailEquippable = false
		equipButton.Visible = false
		upgradeButton.Visible = false
		fuseButton.Visible = false
		dismantleButton.Visible = false
		layoutActionButtons(false)
	else
		local rarityColor = RARITY_COLORS[item.rarity] or COLORS.gold
		rarityLabel.Text = item.isTutorialLoan
			and ("TRIAL LOAN  |  " .. string.upper(item.rarity .. " " .. item.type))
			or string.upper(item.rarity .. " " .. item.type)
		rarityLabel.TextColor3 = rarityColor
		selectionMark.BackgroundColor3 = rarityColor
		local equippable = item.type == "Weapon" or item.type == "Relic"
		local upgradeLevel = item.upgradeLevel or 0
		local fusionRank = item.fusionRank or 0
		local baseDamage = item.damage or 0
		local effectiveDamage = item.effectiveDamage or baseDamage
		local fragments = latestSnapshot and latestSnapshot.worldFragments or 0
		local salvageFragments = item.salvageFragments or item.materialValue or 1
		local tutorialFreeTemper = item.tutorialFreeTemper == true

		detailEquippable = equippable
		itemNameLabel.Text = item.name
		if equippable then
			if item.isTutorialLoan then
				local ownedCount = math.max(0, tonumber(item.persistentCount) or 0)
				itemTypeLabel.Text = ownedCount > 0
					and (string.upper(item.type) .. "  |  " .. tostring(ownedCount) .. " OWNED + TRIAL LOAN")
					or (string.upper(item.type) .. "  |  TEMPORARY TRIAL LOAN")
			else
				itemTypeLabel.Text = string.upper(item.type) .. "  |  x" .. tostring(item.count)
					.. "  |  U+" .. tostring(upgradeLevel) .. "  F" .. tostring(fusionRank)
			end
		else
			itemTypeLabel.Text = string.upper(item.type) .. "  |  x" .. tostring(item.count) .. " OWNED"
		end
		if tutorialFreeTemper then
			itemTypeLabel.Text = "STAT GUIDE  |  POWER = DAMAGE  |  U+ = TEMPER  |  F = FUSION"
			descriptionLabel.Text = "Rarity reflects this item's RNG odds. Tempering raises Power; Fusion consumes three permanent copies. This first temper is free."
		else
			descriptionLabel.Text = item.description or "A relic recovered from an unstable world."
		end
		if effectiveDamage > 0 and effectiveDamage ~= baseDamage then
			damageLabel.Text = "POWER " .. tostring(baseDamage) .. " > " .. tostring(effectiveDamage)
		elseif effectiveDamage > 0 then
			damageLabel.Text = "+" .. tostring(effectiveDamage) .. " ATTACK POWER"
		else
			damageLabel.Text = "NO ATTACK BONUS"
		end
		materialLabel.Text = equippable
			and ("AURA x" .. string.format("%.2f", item.auraPower or 1) .. "  |  +" .. tostring(salvageFragments) .. " FRAG")
			or ("+" .. tostring(salvageFragments) .. " WORLD FRAGMENTS")

		equipButton.Visible = equippable
		equipButton.Interactable = equippable and not actionBusy
		equipButton.Active = equippable and not actionBusy
		equipButton.Text = item.equipped and "UNEQUIP" or "EQUIP"
		equipButton.BackgroundColor3 = item.equipped and COLORS.warmInk or COLORS.jade
		equipButton.TextColor3 = actionBusy and COLORS.muted or COLORS.ivory

		local upgradeMaxed = item.upgradeCost == nil
		local upgradeReady = item.canUpgrade == true and not actionBusy
		upgradeButton.Visible = equippable
		upgradeButton.Interactable = upgradeReady
		upgradeButton.Active = upgradeReady
		if tutorialFreeTemper then
			upgradeButton.Text = "TEMPER FREE"
		elseif upgradeMaxed then
			upgradeButton.Text = "UPGRADE MAX"
		elseif fragments < (item.upgradeCost or 0) then
			upgradeButton.Text = "NEED " .. tostring(item.upgradeCost) .. "F"
		else
			upgradeButton.Text = "UPGRADE " .. tostring(item.upgradeCost) .. "F"
		end
		upgradeButton.BackgroundColor3 = tutorialFreeTemper and COLORS.jade
			or (upgradeReady and COLORS.bronze or COLORS.warmInk)
		upgradeButton.TextColor3 = upgradeReady and COLORS.ivory or COLORS.muted

		local fusionMaxed = item.fusionCost == nil
		local fusionReady = item.canFuse == true and not actionBusy
		fuseButton.Visible = equippable
		fuseButton.Interactable = fusionReady
		fuseButton.Active = fusionReady
		if fusionMaxed then
			fuseButton.Text = "FUSION MAX"
		elseif (item.persistentCount or item.count) < 3 then
			fuseButton.Text = item.isTutorialLoan and "NEED x3 OWNED" or "NEED x3"
		elseif fragments < (item.fusionCost or 0) then
			fuseButton.Text = "NEED " .. tostring(item.fusionCost) .. "F"
		elseif fuseConfirmationId == item.id then
			fuseButton.Text = "CONFIRM"
		else
			fuseButton.Text = "FUSE " .. tostring(item.fusionCost) .. "F"
		end
		fuseButton.BackgroundColor3 = fusionReady and COLORS.red or COLORS.warmInk
		fuseButton.TextColor3 = fusionReady and COLORS.ivory or COLORS.muted

		local hasDuplicate = item.canSalvage == true
		dismantleButton.Visible = true
		dismantleButton.Interactable = hasDuplicate and not actionBusy
		dismantleButton.Active = hasDuplicate and not actionBusy
		if not hasDuplicate then
			dismantleButton.Text = item.isTutorialLoan and "TRIAL ITEM" or "KEEP ONE"
			dismantleButton.BackgroundColor3 = COLORS.warmInk
			dismantleButton.TextColor3 = COLORS.muted
		elseif dismantleConfirmationId == item.id then
			dismantleButton.Text = "CONFIRM"
			dismantleButton.BackgroundColor3 = COLORS.red
			dismantleButton.TextColor3 = COLORS.ivory
		else
			dismantleButton.Text = "SALVAGE +" .. tostring(salvageFragments)
			dismantleButton.BackgroundColor3 = COLORS.raisedInk
			dismantleButton.TextColor3 = COLORS.gold
		end
		layoutActionButtons(equippable)
	end

	local equipped = latestSnapshot and latestSnapshot.equipped or {}
	local currentDamage = latestSnapshot and latestSnapshot.currentDamage or 8
	local equipmentDamage = latestSnapshot and latestSnapshot.equipmentDamage or 0
	if layoutMode == "short" then
		loadoutLabel.Text = "LOADOUT  |  W: " .. itemNameFromId(equipped.Weapon)
			.. "\nR: " .. itemNameFromId(equipped.Relic)
			.. "  |  Attack: " .. tostring(currentDamage) .. " (+" .. tostring(equipmentDamage) .. " gear)"
	else
		loadoutLabel.Text = "EQUIPPED LOADOUT\nWeapon: " .. itemNameFromId(equipped.Weapon)
			.. "   |   Relic: " .. itemNameFromId(equipped.Relic)
			.. "\nAttack: " .. tostring(currentDamage) .. "  (+" .. tostring(equipmentDamage) .. " from gear)"
	end
end

local function makeRow(item, order)
	local selected = selectedItemId == item.id
	local rarityColor = RARITY_COLORS[item.rarity] or COLORS.gold

	local row = Instance.new("TextButton")
	row.Name = "ItemRow"
	row:SetAttribute("ItemId", item.id)
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -2, 0, layoutMode == "short" and 60 or 70)
	row.BackgroundColor3 = selected and COLORS.warmInk or COLORS.raisedInk
	row.BackgroundTransparency = selected and 0 or 0.12
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.Text = ""
	row.Parent = list
	addCorner(row, 3)
	local rowStroke = addStroke(row, selected and rarityColor or COLORS.bronze, selected and 0.18 or 0.78, selected and 1.4 or 1)

	local accent = Instance.new("Frame")
	accent.Name = "RarityAccent"
	accent.Size = UDim2.new(0, 4, 1, 0)
	accent.BackgroundColor3 = rarityColor
	accent.BackgroundTransparency = selected and 0 or 0.18
	accent.BorderSizePixel = 0
	accent.Parent = row

	local name = makeLabel(row, "NameLabel", item.name, UDim2.fromOffset(17, 7), UDim2.new(1, -145, 0, 25), Enum.Font.Antique, 17, COLORS.ivory)
	name.TextTruncate = Enum.TextTruncate.AtEnd

	local effectiveDamage = item.effectiveDamage or item.damage or 0
	local progressionText = item.type == "Material"
		and ("+" .. tostring(item.salvageFragments or item.materialValue or 1) .. " FRAGMENTS")
		or (tostring(effectiveDamage) .. " POWER  |  U+" .. tostring(item.upgradeLevel or 0) .. " F" .. tostring(item.fusionRank or 0))
	local details = makeLabel(
		row,
		"DetailLabel",
		string.upper(item.rarity) .. " " .. string.upper(item.type) .. "  |  " .. progressionText,
		UDim2.fromOffset(17, layoutMode == "short" and 31 or 36),
		UDim2.new(1, -145, 0, 20),
		Enum.Font.GothamMedium,
		10,
		rarityColor
	)
	details.TextTruncate = Enum.TextTruncate.AtEnd

	local countText = item.isTutorialLoan and (item.persistentCount or 0) <= 0 and "LOAN" or ("x" .. tostring(item.count))
	local count = makeLabel(row, "CountLabel", countText, UDim2.new(1, -102, 0, 8), UDim2.fromOffset(84, 24), Enum.Font.GothamBold, 16, COLORS.ivory, Enum.TextXAlignment.Right)
	local hasProgression = (item.upgradeLevel or 0) > 0 or (item.fusionRank or 0) > 0
	local stateText = item.isTutorialLoan
		and (item.equipped and "TRIAL EQUIPPED" or "TRIAL LOAN")
		or (item.equipped and "EQUIPPED"
			or (hasProgression and ("U+" .. tostring(item.upgradeLevel or 0) .. " | F" .. tostring(item.fusionRank or 0)) or "IN CACHE"))
	local state = makeLabel(row, "StateLabel", stateText, UDim2.new(1, -112, 0, layoutMode == "short" and 31 or 38), UDim2.fromOffset(94, 18), Enum.Font.GothamBold, 9, item.equipped and COLORS.gold or COLORS.muted, Enum.TextXAlignment.Right)

	row.MouseEnter:Connect(function()
		if selectedItemId ~= item.id then
			TweenService:Create(row, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = COLORS.warmInk,
				BackgroundTransparency = 0.04,
			}):Play()
			rowStroke.Transparency = 0.48
		end
	end)
	row.MouseLeave:Connect(function()
		if selectedItemId ~= item.id then
			TweenService:Create(row, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = COLORS.raisedInk,
				BackgroundTransparency = 0.12,
			}):Play()
			rowStroke.Transparency = 0.78
		end
	end)
	row.MouseButton1Click:Connect(function()
		requestedFocusItemId = nil
		setSelectedItemId(item.id)
		dismantleConfirmationId = nil
		fuseConfirmationId = nil
		setMessage("")
		local visibleItems = getVisibleItems()
		clearRows()
		for index, visibleItem in ipairs(visibleItems) do
			makeRow(visibleItem, index)
		end
		updateDetail()
	end)
end

local function renderRows()
	clearRows()
	local visibleItems = getVisibleItems()
	local selectedIsVisible = false
	for _, item in ipairs(visibleItems) do
		if item.id == selectedItemId then
			selectedIsVisible = true
			break
		end
	end
	if not selectedIsVisible then
		setSelectedItemId(visibleItems[1] and visibleItems[1].id or nil)
	end

	emptyLabel.Visible = #visibleItems == 0
	emptyLabel.Text = currentFilter == "All"
		and "NO SPOILS YET\nHunt a Worldling to claim your first relic."
		or ("NO " .. string.upper(currentFilter) .. " ITEMS IN YOUR CACHE")

	for index, item in ipairs(visibleItems) do
		makeRow(item, index)
	end
end

local function render(snapshot)
	if type(snapshot) ~= "table" then
		return
	end
	latestSnapshot = snapshot
	local focusItemId = requestedFocusItemId or (isOpen and tutorialFocusItemId())
	if focusItemId and findItem(focusItemId) then
		setSelectedItemId(focusItemId)
		if requestedFocusItemId == focusItemId then
			requestedFocusItemId = nil
		end
	end
	local total = snapshot.totalItems or 0
	local unique = snapshot.uniqueItems or 0
	local maximum = snapshot.maxUniqueItems or 0
	summary.Text = tostring(snapshot.worldFragments or 0) .. " FRAGMENTS  |  " .. tostring(total) .. " ITEMS  |  " .. tostring(unique) .. " / " .. tostring(maximum) .. " FOUND"
	renderRows()
	updateFilterVisuals()
	updateDetail()
end

local function selectedItem()
	return selectedItemId and findItem(selectedItemId)
end

local function invokeInventoryAction(action, item)
	if actionBusy or not item then
		return
	end
	actionBusy = true
	dismantleConfirmationId = nil
	fuseConfirmationId = nil
	setMessage("The cache is responding...", COLORS.muted)
	updateDetail()

	task.spawn(function()
		local ok, response = pcall(function()
			return InventoryAction:InvokeServer(action, item.id)
		end)
		actionBusy = false
		if ok and type(response) == "table" then
			if response.snapshot then
				render(response.snapshot)
			end
			setMessage(response.message or "", response.ok and COLORS.gold or COLORS.error, 3.5)
			if response.ok then
				if action == "upgrade" or action == "fuse" then
					PlaySFX:Fire("ForgeSuccess")
				elseif action == "salvage" then
					PlaySFX:Fire("Salvage")
				end
			else
				PlaySFX:Fire("UIError")
			end
		else
			setMessage("The cache could not complete that action.", COLORS.error, 3.5)
			PlaySFX:Fire("UIError")
			updateDetail()
		end
	end)
end

local function requestFreshSnapshot()
	task.spawn(function()
		local ok, snapshot = pcall(function()
			return RequestInventory:InvokeServer()
		end)
		if ok and snapshot then
			render(snapshot)
		elseif isOpen then
			setMessage("Inventory data could not be refreshed.", COLORS.error, 3)
		end
	end)
end

for filterName, button in pairs(filterButtons) do
	button.MouseButton1Click:Connect(function()
		currentFilter = filterName
		dismantleConfirmationId = nil
		fuseConfirmationId = nil
		setMessage("")
		list.CanvasPosition = Vector2.zero
		renderRows()
		updateFilterVisuals()
		updateDetail()
	end)
	button.MouseEnter:Connect(function()
		if currentFilter ~= filterName then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundTransparency = 0 }):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		updateFilterVisuals()
	end)
end

sortButton.MouseButton1Click:Connect(function()
	sortIndex = sortIndex % #SORT_MODES + 1
	dismantleConfirmationId = nil
	fuseConfirmationId = nil
	list.CanvasPosition = Vector2.zero
	updateSortText()
	renderRows()
	updateDetail()
end)

equipButton.MouseButton1Click:Connect(function()
	local item = selectedItem()
	if not item or actionBusy or (item.type ~= "Weapon" and item.type ~= "Relic") then
		return
	end
	invokeInventoryAction(item.equipped and "unequip" or "equip", item)
end)

upgradeButton.MouseButton1Click:Connect(function()
	local item = selectedItem()
	if not item or actionBusy or item.canUpgrade ~= true then
		return
	end
	invokeInventoryAction("upgrade", item)
end)

fuseButton.MouseButton1Click:Connect(function()
	local item = selectedItem()
	if not item or actionBusy or item.canFuse ~= true then
		return
	end

	if fuseConfirmationId ~= item.id then
		fuseConfirmationId = item.id
		dismantleConfirmationId = nil
		confirmationSerial += 1
		local serial = confirmationSerial
		setMessage(
			"Fuse three " .. item.name .. " copies and " .. tostring(item.fusionCost) .. " World Fragments into rank " .. tostring((item.fusionRank or 0) + 1) .. "?",
			COLORS.gold
		)
		updateDetail()
		task.delay(3.5, function()
			if confirmationSerial == serial and fuseConfirmationId == item.id then
				fuseConfirmationId = nil
				setMessage("")
				updateDetail()
			end
		end)
		return
	end

	invokeInventoryAction("fuse", item)
end)

dismantleButton.MouseButton1Click:Connect(function()
	local item = selectedItem()
	if not item or actionBusy or item.canSalvage ~= true then
		return
	end

	if dismantleConfirmationId ~= item.id then
		dismantleConfirmationId = item.id
		fuseConfirmationId = nil
		confirmationSerial += 1
		local serial = confirmationSerial
		setMessage("Salvage one " .. item.name .. " into +" .. tostring(item.salvageFragments or 1) .. " World Fragments?", COLORS.gold)
		updateDetail()
		task.delay(3.5, function()
			if confirmationSerial == serial and dismantleConfirmationId == item.id then
				dismantleConfirmationId = nil
				setMessage("")
				updateDetail()
			end
		end)
		return
	end

	invokeInventoryAction("salvage", item)
end)

closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)
closeButton.MouseEnter:Connect(function()
	TweenService:Create(closeButton, TweenInfo.new(0.12), {
		BackgroundColor3 = COLORS.red,
		BackgroundTransparency = 0,
	}):Play()
end)
closeButton.MouseLeave:Connect(function()
	TweenService:Create(closeButton, TweenInfo.new(0.12), {
		BackgroundColor3 = COLORS.warmInk,
		BackgroundTransparency = 0.12,
	}):Play()
end)

LootDropped.OnClientEvent:Connect(function(drop)
	if type(drop) ~= "table" or type(drop.itemId) ~= "string" then
		return
	end

	currentFilter = "All"
	requestedFocusItemId = nil
	setSelectedItemId(drop.itemId)
	dismantleConfirmationId = nil
	fuseConfirmationId = nil
	setMessage("Recovered " .. tostring(drop.name or "a new spoil") .. " for your cache.", RARITY_COLORS[drop.rarity] or COLORS.gold, 3.5)
	updateFilterVisuals()

	task.delay(0.12, function()
		requestFreshSnapshot()
	end)
end)

InventoryUpdated.OnClientEvent:Connect(function(snapshot)
	render(snapshot)
end)

OpenInventory.Event:Connect(function(itemId, preferredFilter, context)
	forgeMode = context == "Forge"
	updateHeaderMode()
	dismantleConfirmationId = nil
	fuseConfirmationId = nil
	itemId = tutorialFocusItemId() or itemId
	if type(itemId) == "string" and itemId ~= "" then
		currentFilter = "All"
		requestedFocusItemId = itemId
		setSelectedItemId(itemId)
	elseif type(preferredFilter) == "string" and filterButtons[preferredFilter] then
		currentFilter = preferredFilter
		requestedFocusItemId = nil
		setSelectedItemId(nil)
	end

	updateFilterVisuals()
	if latestSnapshot then
		renderRows()
		updateDetail()
	end
	setOpen(true)
	requestFreshSnapshot()
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if input.KeyCode == Enum.KeyCode.Escape and isOpen then
		setOpen(false)
		return
	end
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.I then
		if isOpen then
			setOpen(false)
		else
			OpenInventory:Fire()
		end
	end
end)

local camera = Workspace.CurrentCamera
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveLayout)
end
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	applyResponsiveLayout()
end)

updateHeaderMode()
applyResponsiveLayout()
updateFilterVisuals()
updateDetail()
task.defer(requestFreshSnapshot)
