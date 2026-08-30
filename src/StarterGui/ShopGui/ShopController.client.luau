local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local gui = script.Parent
local ShopConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ShopConfig"))
local InventoryAction = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("InventoryAction")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local OpenShop = clientSignals:WaitForChild("OpenShop")
local OpenInventory = clientSignals:WaitForChild("OpenInventory")
local PlaySFX = clientSignals:WaitForChild("PlaySFX")

gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 70
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local oldRoot = gui:FindFirstChild("Root")
if oldRoot then
	oldRoot:Destroy()
end

local COLORS = {
	ink = Color3.fromRGB(7, 9, 9),
	raisedInk = Color3.fromRGB(18, 18, 16),
	warmInk = Color3.fromRGB(29, 25, 20),
	bone = Color3.fromRGB(226, 213, 181),
	muted = Color3.fromRGB(151, 139, 114),
	bronze = Color3.fromRGB(126, 88, 43),
	gold = Color3.fromRGB(205, 157, 75),
	cinnabar = Color3.fromRGB(166, 49, 37),
	jade = Color3.fromRGB(95, 146, 121),
	danger = Color3.fromRGB(204, 78, 61),
}

local TWEEN_INFO = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local activeTweens = {}
local offerButtons = {}
local selectedOfferId = ShopConfig.Offers[1] and ShopConfig.Offers[1].id or nil
local selectedOffer = selectedOfferId and ShopConfig.GetById(selectedOfferId) or nil
local TUTORIAL_OFFER_ID = "fortune_incense"
local purchasing = false
local closeSerial = 0
local compactLayout = false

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
	stroke.Thickness = thickness or 1
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = parent
	return stroke
end

local function makeLabel(parent, name, text, font, textSize, color, alignment)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Font = font
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize
	label.TextXAlignment = alignment or Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.Parent = parent
	return label
end

local function tween(object, goal)
	local current = activeTweens[object]
	if current then
		current:Cancel()
	end
	local nextTween = TweenService:Create(object, TWEEN_INFO, goal)
	activeTweens[object] = nextTween
	nextTween:Play()
	nextTween.Completed:Once(function()
		if activeTweens[object] == nextTween then
			activeTweens[object] = nil
		end
	end)
	return nextTween
end

local root = Instance.new("Frame")
root.Name = "Root"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = COLORS.ink
root.BackgroundTransparency = 1
root.BorderSizePixel = 0
root.Active = true
root.Visible = false
root.ZIndex = 20
root.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromOffset(960, 570)
panel.BackgroundColor3 = COLORS.ink
panel.BackgroundTransparency = 0.02
panel.BorderSizePixel = 0
panel.ZIndex = 21
panel.Parent = root
addCorner(panel, 3)
local panelStroke = addStroke(panel, COLORS.bronze, 0.18, 1.5)

local panelScale = Instance.new("UIScale")
panelScale.Name = "PanelScale"
panelScale.Scale = 1
panelScale.Parent = panel

local topRule = Instance.new("Frame")
topRule.Name = "TopRule"
topRule.Size = UDim2.new(1, 0, 0, 3)
topRule.BackgroundColor3 = COLORS.gold
topRule.BorderSizePixel = 0
topRule.ZIndex = 22
topRule.Parent = panel

local kicker = makeLabel(panel, "Kicker", "THE WAYFARER'S ALTAR", Enum.Font.GothamBold, 10, COLORS.gold)
kicker.ZIndex = 22
local title = makeLabel(panel, "Title", "OFFERINGS & BLESSINGS", Enum.Font.Antique, 30, COLORS.bone)
title.ZIndex = 22
local balance = makeLabel(panel, "Balance", "ESSENCE  0   |   LUCK  0", Enum.Font.GothamBold, 12, COLORS.bone, Enum.TextXAlignment.Right)
balance.ZIndex = 22
local blessing = makeLabel(panel, "Blessing", "NO ACTIVE BLESSING", Enum.Font.GothamMedium, 10, COLORS.jade, Enum.TextXAlignment.Right)
blessing.ZIndex = 22

local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.AnchorPoint = Vector2.new(1, 0)
closeButton.Size = UDim2.fromOffset(42, 42)
closeButton.BackgroundColor3 = COLORS.warmInk
closeButton.BackgroundTransparency = 0.06
closeButton.BorderSizePixel = 0
closeButton.AutoButtonColor = false
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "X"
closeButton.TextColor3 = COLORS.bone
closeButton.TextSize = 15
closeButton.ZIndex = 24
closeButton.Parent = panel
addCorner(closeButton, 3)
local closeStroke = addStroke(closeButton, COLORS.bronze, 0.25, 1)

local headerRule = Instance.new("Frame")
headerRule.Name = "HeaderRule"
headerRule.BackgroundColor3 = COLORS.bronze
headerRule.BackgroundTransparency = 0.42
headerRule.BorderSizePixel = 0
headerRule.ZIndex = 22
headerRule.Parent = panel

local content = Instance.new("Frame")
content.Name = "Content"
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ZIndex = 22
content.Parent = panel

local offersPane = Instance.new("ScrollingFrame")
offersPane.Name = "Offers"
offersPane.BackgroundTransparency = 1
offersPane.BorderSizePixel = 0
offersPane.ScrollBarImageColor3 = COLORS.bronze
offersPane.ScrollBarThickness = 3
offersPane.CanvasSize = UDim2.new()
offersPane.AutomaticCanvasSize = Enum.AutomaticSize.Y
offersPane.ZIndex = 22
offersPane.Parent = content

local offersPadding = Instance.new("UIPadding")
offersPadding.PaddingRight = UDim.new(0, 7)
offersPadding.Parent = offersPane

local offersLayout = Instance.new("UIListLayout")
offersLayout.Name = "OffersLayout"
offersLayout.Padding = UDim.new(0, 9)
offersLayout.SortOrder = Enum.SortOrder.LayoutOrder
offersLayout.Parent = offersPane

local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.BackgroundColor3 = COLORS.bronze
divider.BackgroundTransparency = 0.42
divider.BorderSizePixel = 0
divider.ZIndex = 22
divider.Parent = content

local detail = Instance.new("Frame")
detail.Name = "Detail"
detail.BackgroundColor3 = COLORS.raisedInk
detail.BackgroundTransparency = 0.13
detail.BorderSizePixel = 0
detail.ZIndex = 22
detail.Parent = content
addCorner(detail, 3)
local detailStroke = addStroke(detail, COLORS.bronze, 0.42, 1)

local detailAccent = Instance.new("Frame")
detailAccent.Name = "Accent"
detailAccent.Size = UDim2.new(1, 0, 0, 3)
detailAccent.BackgroundColor3 = COLORS.gold
detailAccent.BorderSizePixel = 0
detailAccent.ZIndex = 23
detailAccent.Parent = detail

local detailKicker = makeLabel(detail, "Kicker", "SELECTED OFFERING", Enum.Font.GothamBold, 10, COLORS.gold)
detailKicker.ZIndex = 23
local detailSeal = makeLabel(detail, "Seal", "I", Enum.Font.Antique, 22, COLORS.bone, Enum.TextXAlignment.Center)
detailSeal.BackgroundColor3 = COLORS.warmInk
detailSeal.BackgroundTransparency = 0.04
detailSeal.ZIndex = 23
addCorner(detailSeal, 3)
addStroke(detailSeal, COLORS.bronze, 0.28, 1)
local detailName = makeLabel(detail, "Name", "", Enum.Font.Antique, 28, COLORS.bone)
detailName.ZIndex = 23
local detailSubtitle = makeLabel(detail, "Subtitle", "", Enum.Font.GothamMedium, 11, COLORS.muted)
detailSubtitle.ZIndex = 23
local detailDescription = makeLabel(detail, "Description", "", Enum.Font.GothamMedium, 13, COLORS.bone)
detailDescription.TextWrapped = true
detailDescription.TextYAlignment = Enum.TextYAlignment.Top
detailDescription.ZIndex = 23

local detailRule = Instance.new("Frame")
detailRule.Name = "Rule"
detailRule.BackgroundColor3 = COLORS.bronze
detailRule.BackgroundTransparency = 0.54
detailRule.BorderSizePixel = 0
detailRule.ZIndex = 23
detailRule.Parent = detail

local effectLabel = makeLabel(detail, "Effect", "", Enum.Font.GothamBold, 13, COLORS.jade)
effectLabel.ZIndex = 23
local priceLabel = makeLabel(detail, "Price", "", Enum.Font.GothamBold, 12, COLORS.gold)
priceLabel.ZIndex = 23
local stateLabel = makeLabel(detail, "State", "", Enum.Font.GothamMedium, 11, COLORS.muted)
stateLabel.TextWrapped = true
stateLabel.TextYAlignment = Enum.TextYAlignment.Top
stateLabel.ZIndex = 23
local feedbackLabel = makeLabel(detail, "Feedback", "", Enum.Font.GothamBold, 11, COLORS.jade)
feedbackLabel.TextWrapped = true
feedbackLabel.TextYAlignment = Enum.TextYAlignment.Top
feedbackLabel.ZIndex = 23

local purchaseButton = Instance.new("TextButton")
purchaseButton.Name = "PurchaseButton"
purchaseButton.AnchorPoint = Vector2.new(0, 1)
purchaseButton.BackgroundColor3 = COLORS.cinnabar
purchaseButton.BackgroundTransparency = 0.02
purchaseButton.BorderSizePixel = 0
purchaseButton.AutoButtonColor = false
purchaseButton.Font = Enum.Font.GothamBold
purchaseButton.Text = "MAKE OFFERING"
purchaseButton.TextColor3 = COLORS.bone
purchaseButton.TextSize = 13
purchaseButton.ZIndex = 24
purchaseButton.Parent = detail
addCorner(purchaseButton, 3)
local purchaseStroke = addStroke(purchaseButton, COLORS.gold, 0.18, 1.2)

local purchaseEtch = Instance.new("Frame")
purchaseEtch.Name = "Etch"
purchaseEtch.AnchorPoint = Vector2.new(0.5, 1)
purchaseEtch.Position = UDim2.new(0.5, 0, 1, -5)
purchaseEtch.Size = UDim2.new(0.7, 0, 0, 1)
purchaseEtch.BackgroundColor3 = COLORS.gold
purchaseEtch.BackgroundTransparency = 0.36
purchaseEtch.BorderSizePixel = 0
purchaseEtch.ZIndex = 25
purchaseEtch.Parent = purchaseButton

local function createOfferButton(offer)
	local button = Instance.new("TextButton")
	button.Name = offer.id
	button.LayoutOrder = offer.order
	button.Size = UDim2.new(1, -2, 0, 96)
	button.BackgroundColor3 = COLORS.raisedInk
	button.BackgroundTransparency = 0.12
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.Text = ""
	button.ZIndex = 23
	button.Parent = offersPane
	addCorner(button, 3)
	local stroke = addStroke(button, COLORS.bronze, 0.62, 1)

	local accent = Instance.new("Frame")
	accent.Name = "Accent"
	accent.Size = UDim2.new(0, 4, 1, 0)
	accent.BackgroundColor3 = offer.accent
	accent.BackgroundTransparency = 0.12
	accent.BorderSizePixel = 0
	accent.ZIndex = 24
	accent.Parent = button

	local seal = makeLabel(button, "Seal", offer.seal, Enum.Font.Antique, 19, COLORS.bone, Enum.TextXAlignment.Center)
	seal.Position = UDim2.fromOffset(14, 15)
	seal.Size = UDim2.fromOffset(48, 48)
	seal.BackgroundColor3 = COLORS.warmInk
	seal.BackgroundTransparency = 0.06
	seal.ZIndex = 24
	addCorner(seal, 3)
	addStroke(seal, offer.accent, 0.36, 1)

	local name = makeLabel(button, "Name", offer.name, Enum.Font.Antique, 19, COLORS.bone)
	name.Position = UDim2.fromOffset(78, 8)
	name.Size = UDim2.new(1, -185, 0, 28)
	name.TextTruncate = Enum.TextTruncate.AtEnd
	name.ZIndex = 24

	local subtitle = makeLabel(button, "Subtitle", offer.subtitle, Enum.Font.GothamMedium, 10, COLORS.muted)
	subtitle.Position = UDim2.fromOffset(78, 34)
	subtitle.Size = UDim2.new(1, -185, 0, 18)
	subtitle.TextTruncate = Enum.TextTruncate.AtEnd
	subtitle.ZIndex = 24

	local effect = makeLabel(button, "Effect", offer.effectLabel, Enum.Font.GothamBold, 9, offer.accent)
	effect.Position = UDim2.fromOffset(78, 61)
	effect.Size = UDim2.new(1, -185, 0, 18)
	effect.TextTruncate = Enum.TextTruncate.AtEnd
	effect.ZIndex = 24

	local cost = makeLabel(button, "Cost", tostring(offer.cost), Enum.Font.GothamBold, 18, COLORS.gold, Enum.TextXAlignment.Right)
	cost.Position = UDim2.new(1, -96, 0, 17)
	cost.Size = UDim2.fromOffset(75, 24)
	cost.ZIndex = 24
	local currency = makeLabel(button, "Currency", "ESSENCE", Enum.Font.GothamBold, 8, COLORS.muted, Enum.TextXAlignment.Right)
	currency.Position = UDim2.new(1, -96, 0, 42)
	currency.Size = UDim2.fromOffset(75, 16)
	currency.ZIndex = 24

	offerButtons[offer.id] = {
		button = button,
		stroke = stroke,
		accent = accent,
		seal = seal,
		name = name,
		subtitle = subtitle,
		effect = effect,
		cost = cost,
		currency = currency,
	}
	return button
end

for _, offer in ipairs(ShopConfig.Offers) do
	createOfferButton(offer)
end

local function getLeaderstat(name)
	local leaderstats = player:FindFirstChild("leaderstats")
	return leaderstats and leaderstats:FindFirstChild(name)
end

local function getHealth()
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid.Health or 0, humanoid and humanoid.MaxHealth or 0
end

local function getBlessingRemaining()
	local expiresAt = tonumber(player:GetAttribute("ShopDamageBonusExpiresAt")) or 0
	return math.max(0, math.ceil(expiresAt - Workspace:GetServerTimeNow()))
end

local function formatTime(seconds)
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function updateHeader()
	local energy = getLeaderstat("Energy")
	local luck = getLeaderstat("Luck")
	balance.Text = "ESSENCE  " .. tostring(energy and energy.Value or 0)
		.. "   |   LUCK  " .. tostring(luck and luck.Value or 0)

	local remaining = getBlessingRemaining()
	local damageBonus = math.max(0, math.floor(tonumber(player:GetAttribute("ShopDamageBonus")) or 0))
	if remaining > 0 and damageBonus > 0 then
		blessing.Text = "WAR DRUM  +" .. tostring(damageBonus) .. " ATTACK   |   " .. formatTime(remaining)
		blessing.TextColor3 = COLORS.gold
	else
		blessing.Text = "NO ACTIVE BLESSING"
		blessing.TextColor3 = COLORS.jade
	end
end

local function updateOfferSelection()
	for offerId, objects in pairs(offerButtons) do
		local selected = offerId == selectedOfferId
		local offer = ShopConfig.GetById(offerId)
		tween(objects.button, {
			BackgroundColor3 = selected and COLORS.warmInk or COLORS.raisedInk,
			BackgroundTransparency = selected and 0.02 or 0.12,
		})
		tween(objects.stroke, {
			Color = selected and offer.accent or COLORS.bronze,
			Transparency = selected and 0.08 or 0.62,
			Thickness = selected and 1.6 or 1,
		})
		tween(objects.accent, {
			Size = selected and UDim2.new(0, 7, 1, 0) or UDim2.new(0, 4, 1, 0),
			BackgroundTransparency = selected and 0 or 0.12,
		})
	end
end

local function updatePurchaseState()
	if not selectedOffer then
		purchaseButton.Active = false
		purchaseButton.Text = "NO OFFERING SELECTED"
		return
	end

	local energy = getLeaderstat("Energy")
	local energyAmount = energy and energy.Value or 0
	local luck = getLeaderstat("Luck")
	local health, maxHealth = getHealth()
	local enabled = true
	local buttonText = "MAKE OFFERING  |  " .. tostring(selectedOffer.cost) .. " ESSENCE"

	if purchasing then
		enabled = false
		buttonText = "OFFERING..."
	elseif selectedOffer.effect == "Heal" and maxHealth > 0 and health >= maxHealth then
		enabled = false
		buttonText = "HEALTH IS FULL"
	elseif energyAmount < selectedOffer.cost then
		enabled = false
		buttonText = "NEED " .. tostring(selectedOffer.cost - energyAmount) .. " ESSENCE"
	end

	if selectedOffer.effect == "Heal" then
		stateLabel.Text = "CURRENT HEALTH  " .. tostring(math.floor(health + 0.5)) .. " / " .. tostring(math.floor(maxHealth + 0.5))
	elseif selectedOffer.effect == "Luck" then
		stateLabel.Text = "CURRENT LUCK  " .. tostring(luck and luck.Value or 0)
	elseif selectedOffer.effect == "DamageBuff" then
		local remaining = getBlessingRemaining()
		stateLabel.Text = remaining > 0
			and ("BLESSING ACTIVE  |  " .. formatTime(remaining) .. " REMAINING")
			or "NO WAR DRUM BLESSING IS ACTIVE"
	end

	purchaseButton.Active = enabled
	purchaseButton.Text = buttonText
	purchaseButton.BackgroundColor3 = enabled and COLORS.cinnabar or COLORS.warmInk
	purchaseButton.TextColor3 = enabled and COLORS.bone or COLORS.muted
	purchaseStroke.Color = enabled and COLORS.gold or COLORS.bronze
	purchaseStroke.Transparency = enabled and 0.18 or 0.58
end

local function showSelectedOffer()
	selectedOffer = selectedOfferId and ShopConfig.GetById(selectedOfferId) or nil
	if not selectedOffer then
		return
	end

	detailAccent.BackgroundColor3 = selectedOffer.accent
	detailSeal.Text = selectedOffer.seal
	detailName.Text = selectedOffer.name
	detailSubtitle.Text = selectedOffer.subtitle
	detailDescription.Text = selectedOffer.description
	effectLabel.Text = selectedOffer.effectLabel
	effectLabel.TextColor3 = selectedOffer.accent
	priceLabel.Text = tostring(selectedOffer.cost) .. " ESSENCE"
	feedbackLabel.Text = ""
	updateOfferSelection()
	updatePurchaseState()
end

local function applyResponsiveLayout()
	local width = math.max(1, root.AbsoluteSize.X)
	local height = math.max(1, root.AbsoluteSize.Y)
	compactLayout = width < 820 or height < 560

	if compactLayout then
		panel.Size = UDim2.new(1, -16, 1, -16)
		kicker.Visible = false
		title.Position = UDim2.fromOffset(14, 8)
		title.Size = UDim2.new(0.48, -14, 0, 38)
		title.TextSize = 23
		balance.Position = UDim2.new(0.48, 0, 0, 8)
		balance.Size = UDim2.new(0.52, -58, 0, 21)
		balance.TextSize = 9
		blessing.Position = UDim2.new(0.48, 0, 0, 29)
		blessing.Size = UDim2.new(0.52, -58, 0, 17)
		blessing.TextSize = 8
		closeButton.Position = UDim2.new(1, -10, 0, 8)
		closeButton.Size = UDim2.fromOffset(38, 38)
		headerRule.Position = UDim2.fromOffset(12, 55)
		headerRule.Size = UDim2.new(1, -24, 0, 1)
		content.Position = UDim2.fromOffset(12, 64)
		content.Size = UDim2.new(1, -24, 1, -76)
		offersPane.Size = UDim2.new(0.44, -6, 1, 0)
		divider.Position = UDim2.new(0.44, 0, 0, 0)
		divider.Size = UDim2.new(0, 1, 1, 0)
		detail.Position = UDim2.new(0.44, 8, 0, 0)
		detail.Size = UDim2.new(0.56, -8, 1, 0)
		offersLayout.Padding = UDim.new(0, 5)
		local rowHeight = math.max(60, math.floor((content.AbsoluteSize.Y - 10) / 3))
		for _, objects in pairs(offerButtons) do
			objects.button.Size = UDim2.new(1, -2, 0, rowHeight)
			objects.seal.Position = UDim2.fromOffset(8, 10)
			objects.seal.Size = UDim2.fromOffset(34, 34)
			objects.seal.TextSize = 14
			objects.name.Position = UDim2.fromOffset(50, 5)
			objects.name.Size = UDim2.new(1, -112, 0, 23)
			objects.name.TextSize = 14
			objects.subtitle.Position = UDim2.fromOffset(50, 27)
			objects.subtitle.Size = UDim2.new(1, -112, 0, 15)
			objects.subtitle.TextSize = 8
			objects.effect.Visible = false
			objects.cost.Position = UDim2.new(1, -62, 0, 10)
			objects.cost.Size = UDim2.fromOffset(50, 20)
			objects.cost.TextSize = 13
			objects.currency.Position = UDim2.new(1, -62, 0, 30)
			objects.currency.Size = UDim2.fromOffset(50, 14)
			objects.currency.TextSize = 7
		end

		detailKicker.Position = UDim2.fromOffset(13, 6)
		detailKicker.Size = UDim2.new(1, -26, 0, 17)
		detailKicker.TextSize = 8
		detailSeal.Visible = false
		detailName.Position = UDim2.fromOffset(13, 21)
		detailName.Size = UDim2.new(1, -26, 0, 31)
		detailName.TextSize = 20
		detailSubtitle.Visible = false
		detailDescription.Position = UDim2.fromOffset(13, 55)
		detailDescription.Size = UDim2.new(1, -26, 0, 45)
		detailDescription.TextSize = 9
		detailRule.Position = UDim2.fromOffset(13, 105)
		detailRule.Size = UDim2.new(1, -26, 0, 1)
		effectLabel.Position = UDim2.fromOffset(13, 111)
		effectLabel.Size = UDim2.new(1, -26, 0, 19)
		effectLabel.TextSize = 10
		priceLabel.Position = UDim2.fromOffset(13, 132)
		priceLabel.Size = UDim2.new(1, -26, 0, 18)
		priceLabel.TextSize = 9
		stateLabel.Position = UDim2.fromOffset(13, 153)
		stateLabel.Size = UDim2.new(1, -26, 0, 26)
		stateLabel.TextSize = 8
		feedbackLabel.Position = UDim2.fromOffset(13, 181)
		feedbackLabel.Size = UDim2.new(1, -26, 0, 28)
		feedbackLabel.TextSize = 8
		purchaseButton.Position = UDim2.new(0, 13, 1, -12)
		purchaseButton.Size = UDim2.new(1, -26, 0, 36)
		purchaseButton.TextSize = 9
	else
		panel.Size = UDim2.fromOffset(math.min(960, width - 48), math.min(570, height - 48))
		kicker.Visible = true
		kicker.Position = UDim2.fromOffset(24, 12)
		kicker.Size = UDim2.fromOffset(420, 18)
		title.Position = UDim2.fromOffset(24, 29)
		title.Size = UDim2.new(0.52, -48, 0, 43)
		title.TextSize = 30
		balance.Position = UDim2.new(0.52, 0, 0, 20)
		balance.Size = UDim2.new(0.48, -75, 0, 25)
		balance.TextSize = 12
		blessing.Position = UDim2.new(0.52, 0, 0, 46)
		blessing.Size = UDim2.new(0.48, -75, 0, 22)
		blessing.TextSize = 10
		closeButton.Position = UDim2.new(1, -20, 0, 20)
		closeButton.Size = UDim2.fromOffset(42, 42)
		headerRule.Position = UDim2.fromOffset(24, 88)
		headerRule.Size = UDim2.new(1, -48, 0, 1)
		content.Position = UDim2.fromOffset(24, 105)
		content.Size = UDim2.new(1, -48, 1, -129)
		offersPane.Size = UDim2.new(0.53, -10, 1, 0)
		divider.Position = UDim2.new(0.53, 0, 0, 0)
		divider.Size = UDim2.new(0, 1, 1, 0)
		detail.Position = UDim2.new(0.53, 12, 0, 0)
		detail.Size = UDim2.new(0.47, -12, 1, 0)
		offersLayout.Padding = UDim.new(0, 9)
		for _, objects in pairs(offerButtons) do
			objects.button.Size = UDim2.new(1, -2, 0, 96)
			objects.seal.Position = UDim2.fromOffset(14, 15)
			objects.seal.Size = UDim2.fromOffset(48, 48)
			objects.seal.TextSize = 19
			objects.name.Position = UDim2.fromOffset(78, 8)
			objects.name.Size = UDim2.new(1, -185, 0, 28)
			objects.name.TextSize = 19
			objects.subtitle.Position = UDim2.fromOffset(78, 34)
			objects.subtitle.Size = UDim2.new(1, -185, 0, 18)
			objects.subtitle.TextSize = 10
			objects.effect.Visible = true
			objects.effect.Position = UDim2.fromOffset(78, 61)
			objects.effect.Size = UDim2.new(1, -185, 0, 18)
			objects.effect.TextSize = 9
			objects.cost.Position = UDim2.new(1, -96, 0, 17)
			objects.cost.Size = UDim2.fromOffset(75, 24)
			objects.cost.TextSize = 18
			objects.currency.Position = UDim2.new(1, -96, 0, 42)
			objects.currency.Size = UDim2.fromOffset(75, 16)
			objects.currency.TextSize = 8
		end

		detailKicker.Position = UDim2.fromOffset(20, 16)
		detailKicker.Size = UDim2.new(1, -96, 0, 18)
		detailKicker.TextSize = 10
		detailSeal.Visible = true
		detailSeal.Position = UDim2.new(1, -64, 0, 16)
		detailSeal.Size = UDim2.fromOffset(44, 44)
		detailName.Position = UDim2.fromOffset(20, 37)
		detailName.Size = UDim2.new(1, -96, 0, 44)
		detailName.TextSize = 28
		detailSubtitle.Visible = true
		detailSubtitle.Position = UDim2.fromOffset(20, 78)
		detailSubtitle.Size = UDim2.new(1, -40, 0, 22)
		detailSubtitle.TextSize = 11
		detailDescription.Position = UDim2.fromOffset(20, 116)
		detailDescription.Size = UDim2.new(1, -40, 0, 78)
		detailDescription.TextSize = 13
		detailRule.Position = UDim2.fromOffset(20, 205)
		detailRule.Size = UDim2.new(1, -40, 0, 1)
		effectLabel.Position = UDim2.fromOffset(20, 220)
		effectLabel.Size = UDim2.new(1, -40, 0, 24)
		effectLabel.TextSize = 13
		priceLabel.Position = UDim2.fromOffset(20, 248)
		priceLabel.Size = UDim2.new(1, -40, 0, 22)
		priceLabel.TextSize = 12
		stateLabel.Position = UDim2.fromOffset(20, 283)
		stateLabel.Size = UDim2.new(1, -40, 0, 42)
		stateLabel.TextSize = 11
		feedbackLabel.Position = UDim2.fromOffset(20, 330)
		feedbackLabel.Size = UDim2.new(1, -40, 0, 45)
		feedbackLabel.TextSize = 11
		purchaseButton.Position = UDim2.new(0, 20, 1, -18)
		purchaseButton.Size = UDim2.new(1, -40, 0, 46)
		purchaseButton.TextSize = 13
	end
end

local function setOpen(open)
	closeSerial += 1
	local serial = closeSerial
	if open then
		root.Visible = true
		root.BackgroundTransparency = 1
		panelScale.Scale = 0.94
		panel.Position = UDim2.fromScale(0.5, 0.53)
		panelStroke.Transparency = 1
		applyResponsiveLayout()
		panel.Position = UDim2.fromScale(0.5, 0.53)
		updateHeader()
		showSelectedOffer()
		tween(root, { BackgroundTransparency = 0.26 })
		tween(panelScale, { Scale = 1 })
		tween(panel, { Position = UDim2.fromScale(0.5, 0.5) })
		tween(panelStroke, { Transparency = 0.18 })
	else
		tween(root, { BackgroundTransparency = 1 })
		tween(panelScale, { Scale = 0.96 })
		tween(panel, { Position = UDim2.fromScale(0.5, 0.53) })
		task.delay(0.4, function()
			if closeSerial == serial then
				root.Visible = false
			end
		end)
	end
end

for offerId, objects in pairs(offerButtons) do
	local connectedOfferId = offerId
	local connectedObjects = objects
	connectedObjects.button.MouseEnter:Connect(function()
		if connectedOfferId ~= selectedOfferId then
			tween(connectedObjects.button, { BackgroundColor3 = COLORS.warmInk, BackgroundTransparency = 0.08 })
		end
	end)
	connectedObjects.button.MouseLeave:Connect(function()
		if connectedOfferId ~= selectedOfferId then
			tween(connectedObjects.button, { BackgroundColor3 = COLORS.raisedInk, BackgroundTransparency = 0.12 })
		end
	end)
	connectedObjects.button.MouseButton1Click:Connect(function()
		selectedOfferId = connectedOfferId
		showSelectedOffer()
	end)
end

purchaseButton.MouseEnter:Connect(function()
	if purchaseButton.Active then
		tween(purchaseButton, { BackgroundColor3 = Color3.fromRGB(190, 61, 42) })
		tween(purchaseStroke, { Transparency = 0.04, Thickness = 1.8 })
	end
end)

purchaseButton.MouseLeave:Connect(function()
	if purchaseButton.Active then
		tween(purchaseButton, { BackgroundColor3 = COLORS.cinnabar })
		tween(purchaseStroke, { Transparency = 0.18, Thickness = 1.2 })
	end
end)

purchaseButton.MouseButton1Click:Connect(function()
	if purchasing or not selectedOffer or not purchaseButton.Active then
		return
	end

	purchasing = true
	feedbackLabel.Text = ""
	updatePurchaseState()
	local offerId = selectedOffer.id
	local tutorialPurchase = player:GetAttribute("World1TutorialId") == "shop"
		and offerId == TUTORIAL_OFFER_ID
	local success, response = pcall(function()
		return InventoryAction:InvokeServer("shop_purchase", offerId)
	end)
	purchasing = false

	if success and type(response) == "table" then
		feedbackLabel.Text = response.message or (response.ok and "Offering accepted." or "Offering refused.")
		feedbackLabel.TextColor3 = response.ok and COLORS.jade or COLORS.danger
		PlaySFX:Fire(response.ok and "ShopPurchase" or "UIError")
	else
		feedbackLabel.Text = "The altar did not answer. Try again."
		feedbackLabel.TextColor3 = COLORS.danger
		PlaySFX:Fire("UIError")
	end
	updateHeader()
	updatePurchaseState()
	if tutorialPurchase and success and type(response) == "table" and response.ok then
		task.delay(1.15, function()
			if root.Visible then
				setOpen(false)
				OpenInventory:Fire("riftwing_crest", "Relic", "Tutorial")
			end
		end)
	end
end)

closeButton.MouseEnter:Connect(function()
	tween(closeButton, { BackgroundColor3 = COLORS.cinnabar })
	tween(closeStroke, { Color = COLORS.gold, Transparency = 0.08 })
end)

closeButton.MouseLeave:Connect(function()
	tween(closeButton, { BackgroundColor3 = COLORS.warmInk })
	tween(closeStroke, { Color = COLORS.bronze, Transparency = 0.25 })
end)

closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)

OpenShop.Event:Connect(function()
	if player:GetAttribute("World1TutorialId") == "shop" and ShopConfig.GetById(TUTORIAL_OFFER_ID) then
		selectedOfferId = TUTORIAL_OFFER_ID
	end
	setOpen(true)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not root.Visible then
		return
	end
	if input.KeyCode == Enum.KeyCode.Escape then
		setOpen(false)
	end
end)

local function bindLeaderstats()
	local leaderstats = player:WaitForChild("leaderstats")
	local function bindValue(value)
		if value:IsA("ValueBase") then
			value:GetPropertyChangedSignal("Value"):Connect(function()
				updateHeader()
				updatePurchaseState()
			end)
		end
	end
	for _, child in ipairs(leaderstats:GetChildren()) do
		bindValue(child)
	end
	leaderstats.ChildAdded:Connect(bindValue)
	updateHeader()
	updatePurchaseState()
end

local function bindCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 8)
	if humanoid then
		humanoid.HealthChanged:Connect(updatePurchaseState)
		humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updatePurchaseState)
	end
end

if player.Character then
	task.defer(bindCharacter, player.Character)
end
player.CharacterAdded:Connect(bindCharacter)
player:GetAttributeChangedSignal("ShopDamageBonus"):Connect(updateHeader)
player:GetAttributeChangedSignal("ShopDamageBonusExpiresAt"):Connect(function()
	updateHeader()
	updatePurchaseState()
end)

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)
task.spawn(bindLeaderstats)
task.spawn(function()
	while gui.Parent do
		if root.Visible then
			updateHeader()
			updatePurchaseState()
		end
		task.wait(1)
	end
end)

applyResponsiveLayout()
showSelectedOffer()
