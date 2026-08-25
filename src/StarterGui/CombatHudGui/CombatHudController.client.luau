local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local AttackEnemy = remotes:WaitForChild("AttackEnemy")
local LootDropped = remotes:WaitForChild("LootDropped")
local CombatStateUpdated = remotes:WaitForChild("CombatStateUpdated")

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

local function makeNeonPart(parent, name, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Parent = parent
	return part
end

local function playAttackVfx()
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	local folder = Instance.new("Folder")
	folder.Name = "LocalAttackVfx"
	folder.Parent = Workspace

	local base = rootPart.CFrame
	local slashColors = {
		Color3.fromRGB(255, 202, 96),
		Color3.fromRGB(124, 230, 255),
		Color3.fromRGB(255, 111, 95),
	}

	for index, color in ipairs(slashColors) do
		local slash = makeNeonPart(folder, "BladeArc" .. index, color)
		slash.Transparency = 0.08 + index * 0.08
		slash.Size = Vector3.new(0.1, 2.9 + index * 0.35, 0.2)
		local side = (index - 2) * 0.42
		slash.CFrame = base * CFrame.new(side, 0.18 + index * 0.08, -2.35 - index * 0.1) * CFrame.Angles(math.rad(8), math.rad(18), math.rad(42 + index * 18))
		TweenService:Create(slash, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Transparency = 1,
			Size = slash.Size + Vector3.new(0.08, 1.45, 0.06),
			CFrame = slash.CFrame * CFrame.new(0, 0.65, -0.55) * CFrame.Angles(math.rad(3), 0, math.rad(20)),
		}):Play()
	end

	local shock = makeNeonPart(folder, "ForwardShock", Color3.fromRGB(255, 190, 83))
	shock.Shape = Enum.PartType.Cylinder
	shock.Size = Vector3.new(0.06, 1.25, 1.25)
	shock.Transparency = 0.28
	shock.CFrame = base * CFrame.new(0, -1.7, -2.8) * CFrame.Angles(0, 0, math.rad(90))
	TweenService:Create(shock, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Transparency = 1,
		Size = Vector3.new(0.06, 4.2, 4.2),
	}):Play()

	for index = 1, 10 do
		local spark = makeNeonPart(folder, "SlashSpark" .. index, index % 2 == 0 and Color3.fromRGB(124, 230, 255) or Color3.fromRGB(255, 202, 96))
		spark.Size = Vector3.new(0.09, 0.09, 0.42)
		local spread = CFrame.Angles(math.rad(math.random(-16, 18)), math.rad(math.random(-28, 28)), math.rad(math.random(0, 180)))
		spark.CFrame = base * CFrame.new(math.random(-12, 12) / 10, math.random(-2, 9) / 10, -2.2) * spread
		TweenService:Create(spark, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 1,
			CFrame = spark.CFrame * CFrame.new(0, math.random(4, 13) / 10, -math.random(8, 18) / 10),
		}):Play()
	end

	task.delay(0.34, function()
		if folder then folder:Destroy() end
	end)
end

local function playHitImpactVfx(enemyPosition)
	local position = enemyPosition
	if typeof(position) ~= "Vector3" then
		local character = player.Character
		local rootPart = character and character:FindFirstChild("HumanoidRootPart")
		position = rootPart and (rootPart.Position + rootPart.CFrame.LookVector * 4) or Vector3.zero
	end

	local folder = Instance.new("Folder")
	folder.Name = "LocalHitImpactVfx"
	folder.Parent = Workspace

	local ring = makeNeonPart(folder, "ImpactRing", Color3.fromRGB(255, 82, 74))
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.08, 1.2, 1.2)
	ring.Transparency = 0.15
	ring.CFrame = CFrame.new(position.X, position.Y - 1.05, position.Z) * CFrame.Angles(0, 0, math.rad(90))
	TweenService:Create(ring, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.08, 4.5, 4.5),
		Transparency = 1,
	}):Play()

	for index = 1, 12 do
		local shard = makeNeonPart(folder, "ImpactShard" .. index, index % 3 == 0 and Color3.fromRGB(124, 230, 255) or Color3.fromRGB(255, 190, 83))
		shard.Size = Vector3.new(0.12, 0.12, 0.65)
		shard.Transparency = 0.05
		local angle = (math.pi * 2 / 12) * index
		local outward = Vector3.new(math.cos(angle), math.random(2, 8) / 10, math.sin(angle))
		shard.CFrame = CFrame.new(position + Vector3.new(0, 0.3, 0), position + outward)
		TweenService:Create(shard, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Transparency = 1,
			CFrame = shard.CFrame + outward * 2.4,
		}):Play()
	end

	task.delay(0.36, function()
		if folder then folder:Destroy() end
	end)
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
		BackgroundColor3 = hovered and CINNABAR or DEEP_RED,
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
	TweenService:Create(attackSeal, TweenInfo.new(0.08), { BackgroundColor3 = GOLD }):Play()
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
			BackgroundColor3 = attackHovered and CINNABAR or DEEP_RED,
		}):Play()
		TweenService:Create(attackStroke, TweenInfo.new(0.18), {
			Transparency = attackHovered and 0.04 or 0.24,
			Color = attackHovered and GOLD or BRONZE,
			Thickness = attackHovered and 2 or 1.5,
		}):Play()
	end)
end

local function attack()
	local clientSignals = ReplicatedStorage:FindFirstChild("ClientSignals")
	local animationSignal = clientSignals and clientSignals:FindFirstChild("CombatAttackAnimation")
	if animationSignal then animationSignal:Fire() end
	playAttackVfx()
	AttackEnemy:FireServer()
	playAttackButtonFeedback()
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
	if data.hitConfirmed then
		playHitImpactVfx(data.enemyPosition)
	end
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
		attackSlash1.Position = UDim2.fromOffset(12, 7)
		attackSlash1.Size = UDim2.fromOffset(3, 22)
		attackSlash2.Position = UDim2.fromOffset(21, 10)
		attackSlash2.Size = UDim2.fromOffset(3, 18)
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
		attackSlash1.Position = UDim2.fromOffset(15, 8)
		attackSlash1.Size = UDim2.fromOffset(3, 27)
		attackSlash2.Position = UDim2.fromOffset(25, 12)
		attackSlash2.Size = UDim2.fromOffset(3, 22)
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
attackButton.MouseButton1Click:Connect(attack)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.F then attack() end
end)
LootDropped.OnClientEvent:Connect(showDrop)
CombatStateUpdated.OnClientEvent:Connect(onCombatStateUpdated)

if player.Character then bindCharacter(player.Character) end
player.CharacterAdded:Connect(bindCharacter)
bindLeaderstats()
