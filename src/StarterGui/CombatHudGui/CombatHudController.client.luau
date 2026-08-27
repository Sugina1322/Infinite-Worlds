local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local player = Players.LocalPlayer
local CombatConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("CombatConfig"))
local ItemDatabase = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemDatabase"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local AttackEnemy = remotes:WaitForChild("AttackEnemy")
local LootDropped = remotes:WaitForChild("LootDropped")
local CombatStateUpdated = remotes:WaitForChild("CombatStateUpdated")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")
local OpenInventory = clientSignals:WaitForChild("OpenInventory")
local CombatAttackAnimation = clientSignals:WaitForChild("CombatAttackAnimation")

local gui = script.Parent
local root = gui:WaitForChild("Root")
local statsPanel = root:WaitForChild("StatsPanel")
local energyLabel = statsPanel:WaitForChild("EnergyLabel")
local luckLabel = statsPanel:WaitForChild("LuckLabel")
local attackButton = root:WaitForChild("AttackButton")
local dropPopup = root:WaitForChild("DropPopup")
local dropTitle = dropPopup:WaitForChild("DropTitle")
local dropDetail = dropPopup:WaitForChild("DropDetail")
local popupStroke = dropPopup:WaitForChild("PopupStroke")
local damageFlash = root:WaitForChild("DamageFlash")

local energyCaption = statsPanel:WaitForChild("EnergyCaption")
local luckCaption = statsPanel:WaitForChild("LuckCaption")
local energyMarker = statsPanel:WaitForChild("EnergyMarker")
local luckMarker = statsPanel:WaitForChild("LuckMarker")
local statusDivider = statsPanel:WaitForChild("Divider")
local attackScale = attackButton:WaitForChild("PressScale")
local attackStroke = attackButton:WaitForChild("HoverStroke")
local attackSeal = attackButton:WaitForChild("Seal")
local attackSlash1 = attackSeal:WaitForChild("Slash1")
local attackSlash2 = attackSeal:WaitForChild("Slash2")
local attackLabel = attackButton:WaitForChild("Label")
local attackSubLabel = attackButton:WaitForChild("SubLabel")
local attackRune = attackButton:WaitForChild("RuneLabel")
local attackEtch = attackButton:WaitForChild("BottomEtch")
local popupInner = dropPopup:WaitForChild("InnerCarving")

local INK = Color3.fromRGB(10, 12, 12)
local BONE = Color3.fromRGB(224, 211, 179)
local BRONZE = Color3.fromRGB(143, 105, 53)
local GOLD = Color3.fromRGB(205, 157, 75)
local DEEP_RED = Color3.fromRGB(120, 31, 27)
local CINNABAR = Color3.fromRGB(166, 49, 37)
local JADE = Color3.fromRGB(95, 146, 121)
local STONE = Color3.fromRGB(151, 143, 124)

local bowHud = Instance.new("Frame")
bowHud.Name = "BowHud"
bowHud.AnchorPoint = Vector2.new(0.5, 1)
bowHud.Position = UDim2.new(0.5, 0, 1, -112)
bowHud.Size = UDim2.fromOffset(268, 54)
bowHud.BackgroundColor3 = INK
bowHud.BackgroundTransparency = 0.14
bowHud.BorderSizePixel = 0
bowHud.Visible = false
bowHud.Parent = root

local bowStroke = Instance.new("UIStroke")
bowStroke.Name = "BronzeStroke"
bowStroke.Color = BRONZE
bowStroke.Transparency = 0.18
bowStroke.Thickness = 1.25
bowStroke.LineJoinMode = Enum.LineJoinMode.Miter
bowStroke.Parent = bowHud

local bowTitle = Instance.new("TextLabel")
bowTitle.Name = "Title"
bowTitle.BackgroundTransparency = 1
bowTitle.Position = UDim2.fromOffset(12, 5)
bowTitle.Size = UDim2.fromOffset(138, 17)
bowTitle.Font = Enum.Font.Antique
bowTitle.Text = "STARFALL QUIVER"
bowTitle.TextColor3 = BONE
bowTitle.TextSize = 13
bowTitle.TextXAlignment = Enum.TextXAlignment.Left
bowTitle.Parent = bowHud

local bowStatus = Instance.new("TextLabel")
bowStatus.Name = "Status"
bowStatus.BackgroundTransparency = 1
bowStatus.Position = UDim2.new(1, -108, 0, 5)
bowStatus.Size = UDim2.fromOffset(96, 17)
bowStatus.Font = Enum.Font.GothamBold
bowStatus.Text = "READY"
bowStatus.TextColor3 = JADE
bowStatus.TextSize = 10
bowStatus.TextXAlignment = Enum.TextXAlignment.Right
bowStatus.Parent = bowHud

local chargeShell = Instance.new("Frame")
chargeShell.Name = "ChargeShell"
chargeShell.Position = UDim2.fromOffset(12, 27)
chargeShell.Size = UDim2.fromOffset(156, 9)
chargeShell.BackgroundColor3 = Color3.fromRGB(30, 30, 27)
chargeShell.BorderSizePixel = 0
chargeShell.ClipsDescendants = true
chargeShell.Parent = bowHud

local chargeFill = Instance.new("Frame")
chargeFill.Name = "ChargeFill"
chargeFill.Size = UDim2.fromScale(0, 1)
chargeFill.BackgroundColor3 = JADE
chargeFill.BorderSizePixel = 0
chargeFill.Parent = chargeShell

local chargeGradient = Instance.new("UIGradient")
chargeGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, JADE),
	ColorSequenceKeypoint.new(0.62, GOLD),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(151, 112, 255)),
})
chargeGradient.Parent = chargeFill

local ammoLabel = Instance.new("TextLabel")
ammoLabel.Name = "AmmoLabel"
ammoLabel.BackgroundTransparency = 1
ammoLabel.Position = UDim2.fromOffset(178, 24)
ammoLabel.Size = UDim2.fromOffset(78, 16)
ammoLabel.Font = Enum.Font.GothamBold
ammoLabel.Text = "6 / 6"
ammoLabel.TextColor3 = GOLD
ammoLabel.TextSize = 11
ammoLabel.TextXAlignment = Enum.TextXAlignment.Right
ammoLabel.Parent = bowHud

local ammoPips = {}
for index = 1, CombatConfig.Bow.MaxAmmo do
	local pip = Instance.new("Frame")
	pip.Name = "Arrow" .. tostring(index)
	pip.Position = UDim2.fromOffset(12 + (index - 1) * 25, 42)
	pip.Size = UDim2.fromOffset(19, 2)
	pip.BackgroundColor3 = GOLD
	pip.BorderSizePixel = 0
	pip.Parent = bowHud
	ammoPips[index] = pip
end

local reticle = Instance.new("Frame")
reticle.Name = "BowReticle"
reticle.AnchorPoint = Vector2.new(0.5, 0.5)
reticle.Position = UDim2.fromScale(0.5, 0.5)
reticle.Size = UDim2.fromOffset(34, 34)
reticle.BackgroundTransparency = 1
reticle.Visible = false
reticle.Parent = root

local function addReticleLine(name, position, size)
	local line = Instance.new("Frame")
	line.Name = name
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = position
	line.Size = size
	line.BackgroundColor3 = GOLD
	line.BackgroundTransparency = 0.18
	line.BorderSizePixel = 0
	line.Parent = reticle
end

addReticleLine("Top", UDim2.fromScale(0.5, 0.12), UDim2.fromOffset(1, 7))
addReticleLine("Bottom", UDim2.fromScale(0.5, 0.88), UDim2.fromOffset(1, 7))
addReticleLine("Left", UDim2.fromScale(0.12, 0.5), UDim2.fromOffset(7, 1))
addReticleLine("Right", UDim2.fromScale(0.88, 0.5), UDim2.fromOffset(7, 1))
local reticleDot = Instance.new("Frame")
reticleDot.Name = "Center"
reticleDot.AnchorPoint = Vector2.new(0.5, 0.5)
reticleDot.Position = UDim2.fromScale(0.5, 0.5)
reticleDot.Size = UDim2.fromOffset(3, 3)
reticleDot.BackgroundColor3 = BONE
reticleDot.BorderSizePixel = 0
reticleDot.Parent = reticle

attackButton.Name = "ItemsButton"
attackButton:SetAttribute("IWInventoryButton", true)
attackButton.Visible = false
attackButton.Active = false
attackLabel.Text = "ITEMS"
attackSubLabel.Text = "WEAPONS & RELICS"
attackRune.Text = "I"
attackSeal.BackgroundColor3 = Color3.fromRGB(39, 67, 56)
attackSlash1.BackgroundColor3 = BONE
attackSlash2.BackgroundColor3 = GOLD
attackSlash1.Rotation = 0
attackSlash2.Rotation = 0

local compactLayout = false
local attackHovered = false

local overheadGui = nil
local overheadFill = nil
local overheadLabel = nil
local overheadHideToken = 0
local currentHumanoid = nil
local lastHealth = nil

local rarityColors = {
	Common = Color3.fromRGB(210, 210, 210),
	Uncommon = Color3.fromRGB(91, 214, 120),
	Rare = Color3.fromRGB(92, 169, 255),
	Epic = Color3.fromRGB(184, 103, 255),
	Legendary = Color3.fromRGB(255, 190, 83),
	Mythic = Color3.fromRGB(255, 89, 103),
	Secret = Color3.fromRGB(60, 255, 230),
}

local flashToken = 0
local function flashDamage()
	if player:GetAttribute("IWSettingDamageFlashEnabled") == false then
		return
	end
	flashToken += 1
	local token = flashToken
	damageFlash.BackgroundTransparency = 1
	TweenService:Create(damageFlash, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0.72,
	}):Play()
	task.delay(0.08, function()
		if token ~= flashToken then return end
		TweenService:Create(damageFlash, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundTransparency = 1,
		}):Play()
	end)
end

local function updateStats()
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return end
	local energy = leaderstats:FindFirstChild("Energy")
	local luck = leaderstats:FindFirstChild("Luck")
	if energy then energyLabel.Text = tostring(energy.Value) end
	if luck then luckLabel.Text = tostring(luck.Value) end
end

local function createOverheadHealth(character)
	local head = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
	if not head then return end

	local old = head:FindFirstChild("PlayerOverheadHealth")
	if old then old:Destroy() end

	overheadGui = Instance.new("BillboardGui")
	overheadGui.Name = "PlayerOverheadHealth"
	overheadGui.AlwaysOnTop = true
	overheadGui.Enabled = false
	overheadGui.Size = UDim2.fromOffset(160, 36)
	overheadGui.StudsOffset = Vector3.new(0, 2.45, 0)
	overheadGui.Parent = head

	overheadLabel = Instance.new("TextLabel")
	overheadLabel.Name = "HealthText"
	overheadLabel.BackgroundTransparency = 1
	overheadLabel.Size = UDim2.new(1, 0, 0, 17)
	overheadLabel.Font = Enum.Font.Antique
	overheadLabel.Text = "HP"
	overheadLabel.TextColor3 = BONE
	overheadLabel.TextSize = 12
	overheadLabel.TextStrokeColor3 = INK
	overheadLabel.TextStrokeTransparency = 0.24
	overheadLabel.Parent = overheadGui

	local shell = Instance.new("Frame")
	shell.Name = "HealthShell"
	shell.Position = UDim2.fromOffset(8, 20)
	shell.Size = UDim2.new(1, -16, 0, 9)
	shell.BackgroundColor3 = INK
	shell.BackgroundTransparency = 0.04
	shell.BorderSizePixel = 0
	shell.Parent = overheadGui

	local shellCorner = Instance.new("UICorner")
	shellCorner.CornerRadius = UDim.new(0, 2)
	shellCorner.Parent = shell

	local stroke = Instance.new("UIStroke")
	stroke.Color = BRONZE
	stroke.Transparency = 0.12
	stroke.Thickness = 1
	stroke.LineJoinMode = Enum.LineJoinMode.Miter
	stroke.Parent = shell

	overheadFill = Instance.new("Frame")
	overheadFill.Name = "HealthFill"
	overheadFill.Size = UDim2.fromScale(1, 1)
	overheadFill.BackgroundColor3 = DEEP_RED
	overheadFill.BorderSizePixel = 0
	overheadFill.Parent = shell

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 1)
	fillCorner.Parent = overheadFill

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new(CINNABAR, DEEP_RED)
	fillGradient.Rotation = 0
	fillGradient.Parent = overheadFill
end

local function updateOverheadHealth()
	if not currentHumanoid or not overheadFill or not overheadLabel then return end
	local health = math.max(0, math.floor(currentHumanoid.Health + 0.5))
	local maxHealth = math.max(1, math.floor(currentHumanoid.MaxHealth + 0.5))
	overheadLabel.Text = "HP " .. health .. " / " .. maxHealth
	TweenService:Create(
		overheadFill,
		TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(math.clamp(health / maxHealth, 0, 1), 1) }
	):Play()
end

local function showOverheadHealth()
	if not overheadGui then return end
	overheadHideToken += 1
	local token = overheadHideToken
	overheadGui.Enabled = true
	updateOverheadHealth()
	task.delay(3, function()
		if token == overheadHideToken and overheadGui then
			overheadGui.Enabled = false
		end
	end)
end

local function bindCharacter(character)
	currentHumanoid = character:WaitForChild("Humanoid", 5)
	createOverheadHealth(character)
	if currentHumanoid then
		lastHealth = currentHumanoid.Health
		currentHumanoid.HealthChanged:Connect(function(newHealth)
			updateOverheadHealth()
			if lastHealth and newHealth < lastHealth then
				showOverheadHealth()
			end
			lastHealth = newHealth
		end)
		currentHumanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateOverheadHealth)
		updateOverheadHealth()
	end
end

local function bindLeaderstats()
	local leaderstats = player:WaitForChild("leaderstats")
	for _, value in ipairs(leaderstats:GetChildren()) do
		if value:IsA("ValueBase") then value.Changed:Connect(updateStats) end
	end
	leaderstats.ChildAdded:Connect(function(value)
		if value:IsA("ValueBase") then value.Changed:Connect(updateStats) end
		updateStats()
	end)
	updateStats()
end

local attackFeedbackToken = 0

local function setAttackHovered(hovered)
	attackHovered = hovered
	local info = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	TweenService:Create(attackButton, info, {
		BackgroundTransparency = hovered and 0 or 0.05,
		BackgroundColor3 = hovered and Color3.fromRGB(31, 27, 21) or Color3.fromRGB(19, 21, 20),
	}):Play()
	TweenService:Create(attackStroke, info, {
		Transparency = hovered and 0.04 or 0.24,
		Thickness = hovered and 2 or 1.5,
		Color = hovered and GOLD or BRONZE,
	}):Play()
	TweenService:Create(attackSeal, info, {
		BackgroundColor3 = hovered and Color3.fromRGB(62, 102, 82) or Color3.fromRGB(39, 67, 56),
	}):Play()
	TweenService:Create(attackLabel, info, {
		TextColor3 = hovered and Color3.fromRGB(238, 218, 170) or BONE,
	}):Play()
	TweenService:Create(attackSubLabel, info, {
		TextColor3 = hovered and GOLD or JADE,
	}):Play()
	TweenService:Create(attackEtch, info, {
		BackgroundTransparency = hovered and 0.18 or 0.58,
	}):Play()
end

local function playAttackButtonFeedback()
	attackFeedbackToken += 1
	local token = attackFeedbackToken
	TweenService:Create(
		attackScale,
		TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Scale = 0.92 }
	):Play()
	TweenService:Create(attackSeal, TweenInfo.new(0.08), { BackgroundColor3 = JADE }):Play()
	TweenService:Create(attackStroke, TweenInfo.new(0.08), {
		Transparency = 0,
		Color = CINNABAR,
		Thickness = 2,
	}):Play()

	task.delay(0.09, function()
		if token ~= attackFeedbackToken then return end
		TweenService:Create(
			attackScale,
			TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
		TweenService:Create(attackSeal, TweenInfo.new(0.18), {
			BackgroundColor3 = attackHovered and Color3.fromRGB(62, 102, 82) or Color3.fromRGB(39, 67, 56),
		}):Play()
		TweenService:Create(attackStroke, TweenInfo.new(0.18), {
			Transparency = attackHovered and 0.04 or 0.24,
			Color = attackHovered and GOLD or BRONZE,
			Thickness = attackHovered and 2 or 1.5,
		}):Play()
	end)
end

local function openInventory()
	playAttackButtonFeedback()
	OpenInventory:Fire(nil, "All", "CombatHud")
end

local lastAttackInputAt = -math.huge
local localComboStage = 0
local bowCharging = false
local bowChargeStartedAt = 0
local bowHeldInput = nil

local function isBlockingMenuOpen()
	if not gui.Enabled or not root.Visible then return true end
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return true end

	local mainMenu = playerGui:FindFirstChild("MainMenuGui")
	if mainMenu and mainMenu:IsA("ScreenGui") and mainMenu.Enabled then return true end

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

local function pointerIsOverButton(inputPosition)
	local position = inputPosition or UserInputService:GetMouseLocation()
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return false end
	for _, object in ipairs(playerGui:GetGuiObjectsAtPosition(position.X, position.Y)) do
		if object:IsA("GuiButton") or object:FindFirstAncestorWhichIsA("GuiButton") then
			return true
		end
	end
	return false
end

local function isBowEquipped()
	local item = ItemDatabase.GetById(player:GetAttribute("EquippedWeaponId"))
	return item ~= nil and item.type == "Weapon" and item.weaponClass == "Bow"
end

local function localBowChargeAlpha()
	return CombatConfig.GetBowChargeAlpha(os.clock() - bowChargeStartedAt)
end

local function cancelBowCharge(tellServer)
	if not bowCharging then return end
	bowCharging = false
	bowHeldInput = nil
	player:SetAttribute("LocalBowCharging", false)
	player:SetAttribute("LocalBowChargeAlpha", 0)
	if tellServer then
		AttackEnemy:FireServer({ action = "BowChargeCancel" })
	end
end

local function beginBowCharge(input)
	if bowCharging or isBlockingMenuOpen() or UserInputService:GetFocusedTextBox() then return end
	if player:GetAttribute("BowReloading") or (tonumber(player:GetAttribute("BowAmmo")) or 0) <= 0 then return end
	bowCharging = true
	bowChargeStartedAt = os.clock()
	bowHeldInput = input
	player:SetAttribute("LocalBowCharging", true)
	player:SetAttribute("LocalBowChargeAlpha", 0)
	AttackEnemy:FireServer({ action = "BowChargeStart" })
end

local function releaseBowCharge()
	if not bowCharging then return end
	local chargeAlpha = localBowChargeAlpha()
	local _, pattern = CombatConfig.GetBowPattern(chargeAlpha)
	bowCharging = false
	bowHeldInput = nil
	player:SetAttribute("LocalBowCharging", false)
	player:SetAttribute("LocalBowChargeAlpha", 0)
	CombatAttackAnimation:Fire(pattern.stage, chargeAlpha)
	local camera = workspace.CurrentCamera
	AttackEnemy:FireServer({
		action = "BowRelease",
		aimDirection = camera and camera.CFrame.LookVector or Vector3.new(0, 0, -1),
	})
end

local function updateBowHud()
	local equipped = isBowEquipped()
	local blocked = isBlockingMenuOpen()
	bowHud.Visible = equipped and not blocked
	reticle.Visible = equipped and not blocked
	if not equipped then return end

	local ammo = math.clamp(math.floor(tonumber(player:GetAttribute("BowAmmo")) or 0), 0, CombatConfig.Bow.MaxAmmo)
	local maxAmmo = math.max(1, math.floor(tonumber(player:GetAttribute("BowMaxAmmo")) or CombatConfig.Bow.MaxAmmo))
	local chargeAlpha = bowCharging and localBowChargeAlpha() or 0
	chargeFill.Size = UDim2.fromScale(chargeAlpha, 1)
	ammoLabel.Text = string.format("%d / %d", ammo, maxAmmo)
	for index, pip in ipairs(ammoPips) do
		pip.BackgroundColor3 = index <= ammo and GOLD or Color3.fromRGB(55, 51, 43)
		pip.BackgroundTransparency = index <= ammo and 0.06 or 0.48
	end

	if player:GetAttribute("BowReloading") then
		local remaining = math.max(0, (tonumber(player:GetAttribute("BowReloadEndsAt")) or 0) - workspace:GetServerTimeNow())
		bowStatus.Text = string.format("RESTRING %.1f", remaining)
		bowStatus.TextColor3 = STONE
	elseif bowCharging then
		local patternName = CombatConfig.GetBowPattern(chargeAlpha)
		bowStatus.Text = patternName == "Starburst" and "STARBURST" or string.upper(patternName)
		bowStatus.TextColor3 = patternName == "Starburst" and Color3.fromRGB(174, 139, 255)
			or (patternName == "Power" and GOLD or JADE)
	else
		bowStatus.Text = ammo > 0 and "READY" or "EMPTY"
		bowStatus.TextColor3 = ammo > 0 and JADE or CINNABAR
	end

	local reticleSize = 34 + chargeAlpha * 10
	reticle.Size = UDim2.fromOffset(reticleSize, reticleSize)
	reticleDot.BackgroundColor3 = chargeAlpha >= CombatConfig.Bow.FullThreshold
		and Color3.fromRGB(174, 139, 255) or BONE
end

local function attack()
	if isBlockingMenuOpen() or UserInputService:GetFocusedTextBox() then return end
	local now = os.clock()
	local previousConfig = CombatConfig.GetStage(localComboStage > 0 and localComboStage or 1)
	if now - lastAttackInputAt < previousConfig.cooldown then return end

	localComboStage = CombatConfig.NextStage(localComboStage, now - lastAttackInputAt)
	lastAttackInputAt = now
	CombatAttackAnimation:Fire(localComboStage)
	AttackEnemy:FireServer()
end

local popupToken = 0
local function showDrop(data)
	popupToken += 1
	local token = popupToken
	local color = rarityColors[data.rarity] or Color3.fromRGB(255, 238, 206)

	dropPopup.Visible = true
	dropPopup.BackgroundTransparency = 1
	popupStroke.Transparency = 1
	dropTitle.TextTransparency = 1
	dropDetail.TextTransparency = 1
	dropTitle.TextColor3 = color
	popupStroke.Color = color
	dropTitle.Text = data.rarity .. " DROP: " .. data.name
	dropDetail.Text = "+" .. tostring(data.energyReward) .. " Energy | Owned: " .. tostring(data.count)

	TweenService:Create(dropPopup, TweenInfo.new(0.18), { BackgroundTransparency = 0.08 }):Play()
	TweenService:Create(popupStroke, TweenInfo.new(0.18), { Transparency = 0.16 }):Play()
	TweenService:Create(dropTitle, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()
	TweenService:Create(dropDetail, TweenInfo.new(0.18), { TextTransparency = 0 }):Play()

	task.delay(2.2, function()
		if token ~= popupToken then return end
		TweenService:Create(dropPopup, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		TweenService:Create(popupStroke, TweenInfo.new(0.35), { Transparency = 1 }):Play()
		TweenService:Create(dropTitle, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		TweenService:Create(dropDetail, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
		task.wait(0.36)
		if token == popupToken then dropPopup.Visible = false end
	end)
end

local function onCombatStateUpdated(data)
	if data.enemyDamage then
		showOverheadHealth()
		flashDamage()
	end
end

local function applyResponsiveLayout()
	local width = root.AbsoluteSize.X
	local height = root.AbsoluteSize.Y
	compactLayout = width < 760 or height < 520

	if compactLayout then
		statsPanel.Position = UDim2.fromOffset(16, 118)
		statsPanel.Size = UDim2.fromOffset(184, 70)
		statusDivider.Position = UDim2.fromOffset(92, 12)
		statusDivider.Size = UDim2.fromOffset(1, 46)
		energyMarker.Position = UDim2.fromOffset(12, 13)
		luckMarker.Position = UDim2.fromOffset(104, 13)
		energyCaption.Position = UDim2.fromOffset(24, 7)
		energyCaption.Size = UDim2.fromOffset(58, 16)
		energyCaption.TextSize = 9
		luckCaption.Position = UDim2.fromOffset(116, 7)
		luckCaption.Size = UDim2.fromOffset(56, 16)
		luckCaption.TextSize = 9
		energyLabel.Position = UDim2.fromOffset(12, 24)
		energyLabel.Size = UDim2.fromOffset(68, 32)
		luckLabel.Position = UDim2.fromOffset(104, 24)
		luckLabel.Size = UDim2.fromOffset(66, 32)

		attackButton.Position = UDim2.new(0.5, 0, 1, -16)
		attackButton.Size = UDim2.fromOffset(174, 50)
		attackSeal.Position = UDim2.fromOffset(5, 5)
		attackSeal.Size = UDim2.fromOffset(40, 40)
		attackSlash1.Position = UDim2.fromOffset(9, 16)
		attackSlash1.Size = UDim2.fromOffset(22, 15)
		attackSlash2.Position = UDim2.fromOffset(14, 10)
		attackSlash2.Size = UDim2.fromOffset(12, 6)
		attackLabel.Position = UDim2.fromOffset(54, 4)
		attackLabel.Size = UDim2.new(1, -76, 0, 22)
		attackLabel.TextSize = 18
		attackSubLabel.Position = UDim2.fromOffset(54, 27)
		attackSubLabel.Size = UDim2.new(1, -76, 0, 14)
		attackSubLabel.TextSize = 9
		attackRune.Position = UDim2.new(1, -6, 0, 0)
		attackRune.Size = UDim2.fromOffset(20, 50)
		attackRune.TextSize = 10
		attackEtch.Position = UDim2.new(0, 54, 1, -5)
		attackEtch.Size = UDim2.new(1, -76, 0, 1)

		dropPopup.Position = UDim2.new(0.5, 0, 0.16, 0)
		dropPopup.Size = UDim2.fromOffset(300, 74)
		popupInner.Position = UDim2.fromOffset(6, 6)
		popupInner.Size = UDim2.new(1, -12, 1, -12)
		dropTitle.Position = UDim2.fromOffset(14, 8)
		dropTitle.Size = UDim2.new(1, -28, 0, 27)
		dropTitle.TextSize = 18
		dropDetail.Position = UDim2.fromOffset(14, 38)
		dropDetail.Size = UDim2.new(1, -28, 0, 20)
		dropDetail.TextSize = 12
	else
		statsPanel.Position = UDim2.fromOffset(22, 146)
		statsPanel.Size = UDim2.fromOffset(220, 88)
		statusDivider.Position = UDim2.fromOffset(110, 16)
		statusDivider.Size = UDim2.fromOffset(1, 56)
		energyMarker.Position = UDim2.fromOffset(16, 17)
		luckMarker.Position = UDim2.fromOffset(126, 17)
		energyCaption.Position = UDim2.fromOffset(28, 11)
		energyCaption.Size = UDim2.fromOffset(72, 18)
		energyCaption.TextSize = 10
		luckCaption.Position = UDim2.fromOffset(138, 11)
		luckCaption.Size = UDim2.fromOffset(68, 18)
		luckCaption.TextSize = 10
		energyLabel.Position = UDim2.fromOffset(16, 30)
		energyLabel.Size = UDim2.fromOffset(82, 40)
		luckLabel.Position = UDim2.fromOffset(126, 30)
		luckLabel.Size = UDim2.fromOffset(78, 40)

		attackButton.Position = UDim2.new(0.5, 0, 1, -28)
		attackButton.Size = UDim2.fromOffset(206, 62)
		attackSeal.Position = UDim2.fromOffset(7, 7)
		attackSeal.Size = UDim2.fromOffset(48, 48)
		attackSlash1.Position = UDim2.fromOffset(11, 20)
		attackSlash1.Size = UDim2.fromOffset(26, 17)
		attackSlash2.Position = UDim2.fromOffset(17, 13)
		attackSlash2.Size = UDim2.fromOffset(14, 7)
		attackLabel.Position = UDim2.fromOffset(66, 7)
		attackLabel.Size = UDim2.new(1, -92, 0, 27)
		attackLabel.TextSize = 21
		attackSubLabel.Position = UDim2.fromOffset(66, 34)
		attackSubLabel.Size = UDim2.new(1, -92, 0, 16)
		attackSubLabel.TextSize = 10
		attackRune.Position = UDim2.new(1, -8, 0, 0)
		attackRune.Size = UDim2.fromOffset(24, 62)
		attackRune.TextSize = 13
		attackEtch.Position = UDim2.new(0, 66, 1, -6)
		attackEtch.Size = UDim2.new(1, -92, 0, 1)

		dropPopup.Position = UDim2.new(0.5, 0, 0.16, 0)
		dropPopup.Size = UDim2.fromOffset(400, 92)
		popupInner.Position = UDim2.fromOffset(7, 7)
		popupInner.Size = UDim2.new(1, -14, 1, -14)
		dropTitle.Position = UDim2.fromOffset(18, 12)
		dropTitle.Size = UDim2.new(1, -36, 0, 34)
		dropTitle.TextSize = 22
		dropDetail.Position = UDim2.fromOffset(18, 49)
		dropDetail.Size = UDim2.new(1, -36, 0, 24)
		dropDetail.TextSize = 14
	end
end

root:GetPropertyChangedSignal("AbsoluteSize"):Connect(applyResponsiveLayout)
task.defer(applyResponsiveLayout)

attackButton.MouseEnter:Connect(function()
	setAttackHovered(true)
end)
attackButton.MouseLeave:Connect(function()
	setAttackHovered(false)
end)
attackButton.MouseButton1Click:Connect(openInventory)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonR2 then
		if isBowEquipped() then beginBowCharge(input) else attack() end
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not pointerIsOverButton() then
		if isBowEquipped() then beginBowCharge(input) else attack() end
	elseif input.UserInputType == Enum.UserInputType.Touch and isBowEquipped()
		and not pointerIsOverButton(input.Position) then
		beginBowCharge(input)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if not bowCharging or not bowHeldInput then return end
	if input == bowHeldInput
		or (bowHeldInput.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode == bowHeldInput.KeyCode)
		or input.UserInputType == bowHeldInput.UserInputType then
		releaseBowCharge()
	end
end)
UserInputService.TouchTapInWorld:Connect(function(_, gameProcessed)
	if not gameProcessed and not isBowEquipped() then attack() end
end)
LootDropped.OnClientEvent:Connect(showDrop)
CombatStateUpdated.OnClientEvent:Connect(onCombatStateUpdated)
player:GetAttributeChangedSignal("EquippedWeaponId"):Connect(function()
	if not isBowEquipped() then cancelBowCharge(true) end
	updateBowHud()
end)
RunService.RenderStepped:Connect(function()
	if bowCharging and (not isBowEquipped() or isBlockingMenuOpen()) then
		cancelBowCharge(true)
	elseif bowCharging then
		player:SetAttribute("LocalBowChargeAlpha", localBowChargeAlpha())
	end
	updateBowHud()
end)

if player.Character then bindCharacter(player.Character) end
player.CharacterAdded:Connect(bindCharacter)
bindLeaderstats()
