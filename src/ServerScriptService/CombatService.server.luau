local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local Modules = ReplicatedStorage:WaitForChild("Modules")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local EnemyDatabase = require(Modules:WaitForChild("EnemyDatabase"))
local ItemDatabase = require(Modules:WaitForChild("ItemDatabase"))
local RarityConfig = require(Modules:WaitForChild("RarityConfig"))
local ProgressionConfig = require(Modules:WaitForChild("ProgressionConfig"))
local PlayerDataStore = require(script.Parent:WaitForChild("PlayerDataStore"))

local AttackEnemy = Remotes:WaitForChild("AttackEnemy")
local LootDropped = Remotes:WaitForChild("LootDropped")
local CombatStateUpdated = Remotes:WaitForChild("CombatStateUpdated")
local InventoryUpdated = Remotes:WaitForChild("InventoryUpdated")
local RequestInventory = Remotes:WaitForChild("RequestInventory")
local InventoryAction = Remotes:WaitForChild("InventoryAction")
local WeaponAttackBroadcast = Remotes:WaitForChild("WeaponAttackBroadcast")
local WorldProgressUpdated = Remotes:WaitForChild("WorldProgressUpdated")
local WorldInteraction = Remotes:WaitForChild("WorldInteraction")

local NPCs = Workspace:WaitForChild("NPCs")
local EnemySpawns = Workspace:WaitForChild("EnemySpawns")

local ATTACK_COOLDOWN = 0.65
local BASE_DAMAGE = 8
local lastAttackAt = {}
local enemyStates = {}
local enemyAttackLoops = {}
local playerInventory = {}
local playerEquipment = {}
local playerUpgradeLevels = {}
local playerFusionRanks = {}
local playerWorldProgress = {}
local playerTutorialLoans = {}
local playerDataLoaded = {}
local dirtyPlayers = {}
local savingPlayers = {}
local lastInventoryActionAt = {}
local INVENTORY_ACTION_COOLDOWN = 0.12
local AUTOSAVE_INTERVAL = 60
local BOSS_RECHALLENGE_COOLDOWN = 12
local bossActive = false
local bossCooldownUntil = 0
local CAMP_ORDER = EnemyDatabase.CampOrder or { "Mossbound", "Riftfang", "Stonebark" }
local TUTORIAL_VERSION = 2
local TUTORIAL_STAGE = {
	Chronicle = 1,
	Forge = 2,
	EquipWeapon = 3,
	FirstStrike = 4,
	FirstCamp = 5,
	EquipRelic = 6,
	RemainingCamps = 7,
	ChallengeBoss = 8,
	DefeatBoss = 9,
	EnterPortal = 10,
	Complete = 11,
}
local TUTORIAL_TOTAL_STEPS = 8
local TUTORIAL_WEAPON_ID = "void_needle"
local TUTORIAL_RELIC_ID = "storm_charm"
local LUCK_PER_NPC_DEFEAT = 1
local TUTORIAL_DISPLAY_STAGE = {
	[TUTORIAL_STAGE.Chronicle] = 1,
	[TUTORIAL_STAGE.Forge] = 2,
	[TUTORIAL_STAGE.EquipWeapon] = 2,
	[TUTORIAL_STAGE.FirstStrike] = 3,
	[TUTORIAL_STAGE.FirstCamp] = 4,
	[TUTORIAL_STAGE.EquipRelic] = 4,
	[TUTORIAL_STAGE.RemainingCamps] = 5,
	[TUTORIAL_STAGE.ChallengeBoss] = 6,
	[TUTORIAL_STAGE.DefeatBoss] = 7,
	[TUTORIAL_STAGE.EnterPortal] = 8,
	[TUTORIAL_STAGE.Complete] = 8,
}
local TUTORIAL_LESSONS = {
	[TUTORIAL_STAGE.Chronicle] = {
		id = "chronicle",
		title = "THE INFINITE WORLDS",
		objective = "Study the World Chronicle",
		targetId = "Chronicle",
		targetLabel = "WORLD CHRONICLE",
	},
	[TUTORIAL_STAGE.Forge] = {
		id = "forge",
		title = "TRIAL ARMAMENTS",
		objective = "Claim the Void Needle and Storm Charm",
		targetId = "Forge",
		targetLabel = "WORLD FORGE",
	},
	[TUTORIAL_STAGE.EquipWeapon] = {
		id = "equip_weapon",
		title = "BIND A WEAPON",
		objective = "Bind the loaned Void Needle",
		targetId = "Inventory",
		targetLabel = "EQUIP WEAPON",
	},
	[TUTORIAL_STAGE.FirstStrike] = {
		id = "first_strike",
		title = "FIRST BLOOD",
		objective = "Land a strike on the Mossbound Worldling",
		targetId = "Mossbound",
		targetLabel = "MOSSBOUND WORLDLING",
	},
	[TUTORIAL_STAGE.FirstCamp] = {
		id = "rng_drop",
		title = "LUCK AND RNG",
		objective = "Defeat Mossbound and reveal a random drop",
		targetId = "Mossbound",
		targetLabel = "MOSSBOUND WORLDLING",
	},
	[TUTORIAL_STAGE.EquipRelic] = {
		id = "equip_relic",
		title = "RELICS",
		objective = "Bind the loaned Storm Charm",
		targetId = "Inventory",
		targetLabel = "EQUIP RELIC",
	},
	[TUTORIAL_STAGE.RemainingCamps] = {
		id = "remaining_camps",
		title = "GRIND THE WORLD",
		objective = "Break the remaining Worldling camps",
	},
	[TUTORIAL_STAGE.ChallengeBoss] = {
		id = "challenge_boss",
		title = "WORLD GUARDIAN",
		objective = "Challenge the Grove Warden",
		targetId = "BossAltar",
		targetLabel = "WARDEN'S ALTAR",
	},
	[TUTORIAL_STAGE.DefeatBoss] = {
		id = "defeat_boss",
		title = "BOSS-BOUND LOOT",
		objective = "Defeat the Grove Warden",
		targetId = "Boss",
		targetLabel = "GROVE WARDEN",
	},
	[TUTORIAL_STAGE.EnterPortal] = {
		id = "enter_portal",
		title = "THE NEXT WORLD",
		objective = "Enter the Second Threshold",
		targetId = "Portal",
		targetLabel = "SECOND THRESHOLD",
	},
}
local EQUIPPABLE_TYPES = { Weapon = true, Relic = true }

local function makeLeaderstats(player)
	local leaderstats = player:FindFirstChild("leaderstats") or Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local energy = leaderstats:FindFirstChild("Energy") or Instance.new("IntValue")
	energy.Name = "Energy"
	energy.Value = energy.Value or 0
	energy.Parent = leaderstats

	local luck = leaderstats:FindFirstChild("Luck") or Instance.new("IntValue")
	luck.Name = "Luck"
	if luck.Value <= 0 then luck.Value = 5 end
	luck.Parent = leaderstats
end

local function makeResources(player)
	local resources = player:FindFirstChild("Resources") or Instance.new("Folder")
	resources.Name = "Resources"
	resources.Parent = player

	local fragments = resources:FindFirstChild("WorldFragments") or Instance.new("IntValue")
	fragments.Name = "WorldFragments"
	fragments.Value = math.max(0, fragments.Value)
	fragments.Parent = resources
	return fragments
end

local function getWorldFragments(player)
	local resources = player:FindFirstChild("Resources")
	local fragments = resources and resources:FindFirstChild("WorldFragments")
	return fragments and fragments.Value or 0
end

local function setWorldFragments(player, amount)
	local fragments = makeResources(player)
	fragments.Value = math.max(0, math.floor(tonumber(amount) or 0))
end

local function markDirty(player)
	if playerDataLoaded[player] then
		dirtyPlayers[player] = true
	end
end

local function createWorldlingModel(spawnCFrame, enemyId, campId)
	local config = EnemyDatabase.Get(enemyId) or EnemyDatabase.Enemies.Worldling
	local visual = config.visual or EnemyDatabase.Enemies.Worldling.visual
	local visualScale = math.max(0.5, tonumber(visual.scale) or 1)

	local model = Instance.new("Model")
	model.Name = config.name or "Worldling"

	local baseCFrame = CFrame.new(spawnCFrame.Position + Vector3.new(0, 2.05 * visualScale, 0))

	local root = Instance.new("Part")
	root.Name = "HumanoidRootPart"
	root.Size = Vector3.new(2.25, 3.05, 1.75)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = true
	root.CanTouch = true
	root.CanQuery = true
	root.CFrame = baseCFrame
	root.Parent = model

	local function makePart(name, size, color, material, className)
		local part = Instance.new(className or "Part")
		part.Name = name
		part.Size = size
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.Anchored = false
		part.Massless = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = true
		part.Parent = model
		return part
	end

	local function weldPart(part, parentPart, localCFrame)
		part.CFrame = parentPart.CFrame * localCFrame
		local weld = Instance.new("WeldConstraint")
		weld.Name = part.Name .. "Weld"
		weld.Part0 = parentPart
		weld.Part1 = part
		weld.Parent = part
		return part
	end

	local visualRoot = makePart("VisualRoot", Vector3.new(0.5, 0.5, 0.5), Color3.new(), Enum.Material.SmoothPlastic)
	visualRoot.Transparency = 1
	visualRoot.CastShadow = false
	visualRoot.CFrame = root.CFrame

	local bodyMotor = Instance.new("Motor6D")
	bodyMotor.Name = "BodyMotor"
	bodyMotor.Part0 = root
	bodyMotor.Part1 = visualRoot
	bodyMotor.C0 = CFrame.identity
	bodyMotor.C1 = CFrame.identity
	bodyMotor.Parent = root

	local function attachRoot(name, size, localCFrame, color, material, className)
		return weldPart(makePart(name, size, color, material, className), visualRoot, localCFrame)
	end

	local deepStone = visual.bodyColor or Color3.fromRGB(38, 45, 54)
	local midStone = visual.armorColor or Color3.fromRGB(63, 70, 76)
	local obsidian = deepStone:Lerp(Color3.new(0, 0, 0), 0.38)
	local paleStone = midStone:Lerp(Color3.new(1, 1, 1), 0.58)
	local riftBlue = visual.coreColor or Color3.fromRGB(69, 211, 230)
	local riftWhite = visual.secondaryColor or riftBlue:Lerp(Color3.new(1, 1, 1), 0.62)
	local eyeAmber = visual.eyeColor or Color3.fromRGB(255, 170, 61)

	local lowerBody = attachRoot(
		"StoneBody",
		Vector3.new(2.2, 2.15, 1.62),
		CFrame.new(0, -0.08, 0.02),
		deepStone,
		Enum.Material.Slate,
		"Part"
	)
	lowerBody.Shape = Enum.PartType.Ball

	local hood = attachRoot(
		"HoodStone",
		Vector3.new(1.82, 1.5, 1.45),
		CFrame.new(0, 0.75, -0.08),
		obsidian,
		Enum.Material.Slate,
		"Part"
	)
	hood.Shape = Enum.PartType.Ball

	attachRoot("ChestPlate", Vector3.new(1.72, 1.28, 0.3), CFrame.new(0, -0.02, -0.9) * CFrame.Angles(math.rad(-5), 0, 0), midStone, Enum.Material.Slate)
	attachRoot("WaistGuard", Vector3.new(1.65, 0.34, 1.28), CFrame.new(0, -0.92, -0.02), obsidian, Enum.Material.Metal)

	local mask = attachRoot("BoneMask", Vector3.new(1.46, 0.84, 0.18), CFrame.new(0, 0.72, -0.84), paleStone, Enum.Material.Limestone)
	mask.CastShadow = false
	attachRoot("MaskBrowLeft", Vector3.new(0.72, 0.18, 0.16), CFrame.new(-0.33, 0.91, -0.96) * CFrame.Angles(0, 0, math.rad(-12)), Color3.fromRGB(205, 200, 182), Enum.Material.Limestone)
	attachRoot("MaskBrowRight", Vector3.new(0.72, 0.18, 0.16), CFrame.new(0.33, 0.91, -0.96) * CFrame.Angles(0, 0, math.rad(12)), Color3.fromRGB(205, 200, 182), Enum.Material.Limestone)
	attachRoot("MaskFang", Vector3.new(0.22, 0.48, 0.16), CFrame.new(0, 0.39, -0.98), Color3.fromRGB(160, 157, 145), Enum.Material.Limestone, "WedgePart")

	attachRoot("LeftEye", Vector3.new(0.3, 0.1, 0.08), CFrame.new(-0.34, 0.74, -1), eyeAmber, Enum.Material.Neon)
	attachRoot("RightEye", Vector3.new(0.3, 0.1, 0.08), CFrame.new(0.34, 0.74, -1), eyeAmber, Enum.Material.Neon)

	local core = attachRoot("RiftCore", Vector3.new(0.58, 0.58, 0.26), CFrame.new(0, -0.02, -1.1), riftBlue, Enum.Material.Neon, "Part")
	core.Shape = Enum.PartType.Ball
	local coreInset = weldPart(makePart("RiftCoreInset", Vector3.new(0.25, 0.25, 0.1), riftWhite, Enum.Material.Neon), core, CFrame.new(0, 0, -0.16))
	coreInset.Shape = Enum.PartType.Ball

	attachRoot("LeftCoreVein", Vector3.new(0.07, 0.78, 0.07), CFrame.new(-0.38, -0.18, -1.08) * CFrame.Angles(0, 0, math.rad(-42)), riftBlue, Enum.Material.Neon)
	attachRoot("RightCoreVein", Vector3.new(0.07, 0.78, 0.07), CFrame.new(0.38, -0.18, -1.08) * CFrame.Angles(0, 0, math.rad(42)), riftBlue, Enum.Material.Neon)
	attachRoot("LowerCoreVein", Vector3.new(0.07, 0.62, 0.07), CFrame.new(0, -0.55, -1.08), riftBlue, Enum.Material.Neon)

	local leftShoulder = attachRoot("LeftShoulderArmor", Vector3.new(0.92, 1.08, 1.12), CFrame.new(-1.17, 0.2, -0.04) * CFrame.Angles(0, 0, math.rad(-12)), midStone, Enum.Material.Slate, "WedgePart")
	local rightShoulder = attachRoot("RightShoulderArmor", Vector3.new(0.92, 1.08, 1.12), CFrame.new(1.17, 0.2, -0.04) * CFrame.Angles(0, math.rad(180), math.rad(12)), midStone, Enum.Material.Slate, "WedgePart")
	leftShoulder.CastShadow = true
	rightShoulder.CastShadow = true

	local function makeClawSide(sideName, sign)
		local arm = makePart(sideName .. "ClawArm", Vector3.new(0.48, 1.72, 0.52), obsidian, Enum.Material.Slate)
		arm.CFrame = visualRoot.CFrame * CFrame.new(sign * 1.42, -0.45, -0.05) * CFrame.Angles(0, 0, math.rad(sign * 19))
		local motor = Instance.new("Motor6D")
		motor.Name = sideName .. "ClawMotor"
		motor.Part0 = visualRoot
		motor.Part1 = arm
		motor.C0 = CFrame.new(sign * 1.42, -0.45, -0.05) * CFrame.Angles(0, 0, math.rad(sign * 19))
		motor.C1 = CFrame.identity
		motor.Parent = visualRoot

		weldPart(makePart(sideName .. "ArmCuff", Vector3.new(0.68, 0.4, 0.7), midStone, Enum.Material.Metal), arm, CFrame.new(0, -0.66, 0))
		local hand = weldPart(makePart(sideName .. "Claw", Vector3.new(0.82, 0.38, 0.78), deepStone, Enum.Material.Slate), arm, CFrame.new(0, -1, -0.25) * CFrame.Angles(math.rad(-12), 0, 0))
		weldPart(makePart(sideName .. "ClawGlow", Vector3.new(0.52, 0.12, 0.62), riftBlue, Enum.Material.Neon), hand, CFrame.new(0, -0.18, -0.07))

		for index = 1, 3 do
			local x = (index - 2) * 0.27
			local talon = makePart(sideName .. "Talon" .. index, Vector3.new(0.18, 0.22, 0.72), riftWhite, Enum.Material.Neon, "WedgePart")
			weldPart(talon, hand, CFrame.new(x, -0.08, -0.62) * CFrame.Angles(math.rad(-24), 0, 0))
		end
	end

	makeClawSide("Left", -1)
	makeClawSide("Right", 1)

	local function makeFootSide(sideName, sign)
		local foot = makePart(sideName .. "Foot", Vector3.new(0.92, 0.42, 1.18), obsidian, Enum.Material.Slate)
		local footC0 = CFrame.new(sign * 0.55, -1.43, -0.24)
		foot.CFrame = visualRoot.CFrame * footC0
		local motor = Instance.new("Motor6D")
		motor.Name = sideName .. "FootMotor"
		motor.Part0 = visualRoot
		motor.Part1 = foot
		motor.C0 = footC0
		motor.C1 = CFrame.identity
		motor.Parent = visualRoot
		weldPart(makePart(sideName .. "ToePlate", Vector3.new(0.72, 0.13, 0.62), midStone, Enum.Material.Metal), foot, CFrame.new(0, -0.19, -0.39))
	end

	makeFootSide("Left", -1)
	makeFootSide("Right", 1)

	local leftHorn = attachRoot("LeftHorn", Vector3.new(0.42, 1.18, 0.48), CFrame.new(-0.72, 1.45, -0.04) * CFrame.Angles(0, 0, math.rad(-22)), paleStone, Enum.Material.Limestone, "WedgePart")
	local rightHorn = attachRoot("RightHorn", Vector3.new(0.42, 1.18, 0.48), CFrame.new(0.72, 1.45, -0.04) * CFrame.Angles(0, math.rad(180), math.rad(22)), paleStone, Enum.Material.Limestone, "WedgePart")
	leftHorn.CastShadow = true
	rightHorn.CastShadow = true

	local shardOffsets = {
		{ Vector3.new(-0.7, 0.42, 0.74), -18, 0.92 },
		{ Vector3.new(0, 0.88, 0.83), 0, 1.35 },
		{ Vector3.new(0.7, 0.42, 0.74), 18, 0.92 },
	}
	for index, data in ipairs(shardOffsets) do
		attachRoot(
			"BackRiftShard" .. index,
			Vector3.new(0.34, data[3], 0.38),
			CFrame.new(data[1]) * CFrame.Angles(math.rad(12), 0, math.rad(data[2])),
			index == 2 and riftBlue or Color3.fromRGB(44, 112, 128),
			index == 2 and Enum.Material.Neon or Enum.Material.Slate,
			"WedgePart"
		)
	end

	local coreLight = Instance.new("PointLight")
	coreLight.Name = "WorldlingGlow"
	coreLight.Color = riftBlue
	coreLight.Brightness = 1.35
	coreLight.Range = 10
	coreLight.Shadows = true
	coreLight.Parent = core

	local eyeLight = Instance.new("PointLight")
	eyeLight.Name = "EyeGlow"
	eyeLight.Color = eyeAmber
	eyeLight.Brightness = 0.55
	eyeLight.Range = 5
	eyeLight.Parent = mask

	local highlight = Instance.new("Highlight")
	highlight.Name = "RiftOutline"
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = Color3.fromRGB(15, 22, 27)
	highlight.FillTransparency = 0.88
	highlight.OutlineColor = Color3.fromRGB(80, 190, 201)
	highlight.OutlineTransparency = 0.52
	highlight.Parent = model

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = config.maxHealth
	humanoid.Health = humanoid.MaxHealth
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthBillboard"
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = config.isBoss and 85 or 48
	billboard.Size = UDim2.fromOffset(170, 46)
	billboard.StudsOffset = Vector3.new(0, 3.85, 0)
	billboard.Parent = root

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.BackgroundTransparency = 1
	nameLabel.Size = UDim2.new(1, 0, 0, 22)
	nameLabel.Font = Enum.Font.GothamBlack
	nameLabel.Text = string.upper(config.name or "Worldling")
	nameLabel.TextColor3 = config.isBoss and riftWhite or Color3.fromRGB(226, 231, 224)
	nameLabel.TextSize = 15
	nameLabel.TextStrokeColor3 = Color3.fromRGB(9, 12, 14)
	nameLabel.TextStrokeTransparency = 0.2
	nameLabel.Parent = billboard

	local barShell = Instance.new("Frame")
	barShell.Name = "BarShell"
	barShell.Position = UDim2.fromOffset(20, 26)
	barShell.Size = UDim2.new(1, -40, 0, 7)
	barShell.BackgroundColor3 = Color3.fromRGB(18, 20, 22)
	barShell.BorderSizePixel = 0
	barShell.Parent = billboard

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(1, 0)
	barCorner.Parent = barShell

	local barStroke = Instance.new("UIStroke")
	barStroke.Color = Color3.fromRGB(93, 104, 105)
	barStroke.Transparency = 0.25
	barStroke.Thickness = 1
	barStroke.Parent = barShell

	local barFill = Instance.new("Frame")
	barFill.Name = "BarFill"
	barFill.Size = UDim2.fromScale(1, 1)
	barFill.BackgroundColor3 = riftBlue
	barFill.BorderSizePixel = 0
	barFill.Parent = barShell

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(1, 0)
	fillCorner.Parent = barFill

	model.PrimaryPart = root
	model:ScaleTo(visualScale)
	model:SetAttribute("EnemyId", enemyId or config.id)
	model:SetAttribute("CampId", campId or config.campId or "")
	model:SetAttribute("IsBoss", config.isBoss == true)
	model:SetAttribute("DisplayName", config.name or model.Name)
	model:SetAttribute("MaxHealth", humanoid.MaxHealth)
	model:SetAttribute("CurrentHealth", humanoid.Health)
	model:SetAttribute("Alive", true)
	model:SetAttribute("AggroUserId", 0)
	model:SetAttribute("HomePosition", spawnCFrame.Position)
	model:SetAttribute("IsReturningHome", false)
	model:SetAttribute("VisualVersion", 4)
	return model
end

local function updateEnemyBillboard(enemy)
	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	local root = enemy.PrimaryPart
	if not humanoid or not root then return end
	local billboard = root:FindFirstChild("HealthBillboard")
	local fill = billboard and billboard:FindFirstChild("BarShell") and billboard.BarShell:FindFirstChild("BarFill")
	enemy:SetAttribute("CurrentHealth", humanoid.Health)
	if fill then
		fill.Size = UDim2.fromScale(math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1), 1)
	end
end

local function rollLoot(player, enemyConfig)
	local luck = 0
	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats and leaderstats:FindFirstChild("Luck") then
		luck = leaderstats.Luck.Value
	end

	local allowedItems = nil
	if enemyConfig and type(enemyConfig.lootPool) == "table" then
		allowedItems = {}
		for _, itemId in ipairs(enemyConfig.lootPool) do
			allowedItems[itemId] = true
		end
	end

	local totalWeight = 0
	local weightedItems = {}
	for _, item in ipairs(ItemDatabase.Items) do
		if not item.exclusive and (not allowedItems or allowedItems[item.id]) and (item.weight or 0) > 0 then
			local rarityWeight = RarityConfig.ApplyLuck(item.weight, item.rarity, luck)
			totalWeight += rarityWeight
			table.insert(weightedItems, { item = item, weight = rarityWeight })
		end
	end
	if totalWeight <= 0 then
		return ItemDatabase.GetById("pebble_core") or ItemDatabase.Items[1]
	end

	local roll = math.random() * totalWeight
	local running = 0
	for _, weighted in ipairs(weightedItems) do
		running += weighted.weight
		if roll <= running then
			return weighted.item
		end
	end

	return ItemDatabase.Items[1]
end

local function getUpgradeLevel(player, itemId)
	local levels = playerUpgradeLevels[player] or {}
	return ProgressionConfig.NormalizeUpgradeLevel(levels[itemId])
end

local function getFusionRank(player, itemId)
	local ranks = playerFusionRanks[player] or {}
	return ProgressionConfig.NormalizeFusionRank(ranks[itemId])
end

local function setUpgradeLevel(player, itemId, level)
	playerUpgradeLevels[player] = playerUpgradeLevels[player] or {}
	playerUpgradeLevels[player][itemId] = ProgressionConfig.NormalizeUpgradeLevel(level)
end

local function setFusionRank(player, itemId, rank)
	playerFusionRanks[player] = playerFusionRanks[player] or {}
	playerFusionRanks[player][itemId] = ProgressionConfig.NormalizeFusionRank(rank)
end

local function getEffectiveItemDamage(player, item)
	return ProgressionConfig.GetEffectiveDamage(
		item,
		getUpgradeLevel(player, item.id),
		getFusionRank(player, item.id)
	)
end

local function getEquipment(player)
	local equipment = playerEquipment[player]
	if not equipment then
		equipment = { Weapon = nil, Relic = nil }
		playerEquipment[player] = equipment
	end
	return equipment
end

local function syncEquipmentAttributes(player)
	local equipment = getEquipment(player)
	for _, slotName in ipairs({ "Weapon", "Relic" }) do
		local itemId = equipment[slotName]
		player:SetAttribute("Equipped" .. slotName .. "Id", itemId or "")
		player:SetAttribute("Equipped" .. slotName .. "UpgradeLevel", itemId and getUpgradeLevel(player, itemId) or 0)
		player:SetAttribute("Equipped" .. slotName .. "FusionRank", itemId and getFusionRank(player, itemId) or 0)
	end
end

local function getEquippedDamage(player)
	local equipment = getEquipment(player)
	local counts = playerInventory[player] or {}
	local total = 0
	local equipmentChanged = false
	for _, slotName in ipairs({ "Weapon", "Relic" }) do
		local itemId = equipment[slotName]
		local item = itemId and ItemDatabase.GetById(itemId)
		if item and (counts[itemId] or 0) > 0 then
			total += getEffectiveItemDamage(player, item)
		elseif itemId then
			equipment[slotName] = nil
			equipmentChanged = true
		end
	end
	if equipmentChanged then
		syncEquipmentAttributes(player)
	end
	return total
end

local function getEnergyDamage(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local energy = leaderstats and leaderstats:FindFirstChild("Energy")
	return energy and math.floor(energy.Value / 120) or 0
end

local function getAttackDamage(player)
	return BASE_DAMAGE + getEnergyDamage(player) + getEquippedDamage(player)
end

local function buildInventorySnapshot(player)
	local counts = playerInventory[player] or {}
	local equipment = getEquipment(player)
	local loanState = playerTutorialLoans[player]
	local loanCounts = loanState and loanState.counts or {}
	local entries = {}
	local totalItems = 0
	local uniqueItems = 0
	local fragments = getWorldFragments(player)
	for _, item in ipairs(ItemDatabase.Items) do
		local count = counts[item.id] or 0
		local loanCount = math.max(0, loanCounts[item.id] or 0)
		local persistentCount = math.max(0, count - loanCount)
		local isTutorialLoan = loanCount > 0
		local baseDescription = item.description or "A relic recovered from an unstable world."
		local upgradeLevel = getUpgradeLevel(player, item.id)
		local fusionRank = getFusionRank(player, item.id)
		local equippable = EQUIPPABLE_TYPES[item.type] == true
		local upgradeCost = equippable and ProgressionConfig.GetUpgradeCost(item, upgradeLevel) or nil
		local fusionCost = equippable and ProgressionConfig.GetFusionCost(item, fusionRank) or nil
		if count > 0 then
			uniqueItems += 1
			totalItems += count
		end
		table.insert(entries, {
			id = item.id,
			name = item.name,
			description = isTutorialLoan
				and ("TEMPORARY TUTORIAL LOAN. It returns when the tutorial ends or you cross the threshold. " .. baseDescription)
				or baseDescription,
			isTutorialLoan = isTutorialLoan,
			tutorialLoanCount = loanCount,
			persistentCount = persistentCount,
			modelName = item.modelName or item.id,
			type = item.type,
			rarity = item.rarity,
			damage = item.damage or 0,
			effectiveDamage = getEffectiveItemDamage(player, item),
			materialValue = item.materialValue or 0,
			salvageFragments = ProgressionConfig.GetSalvageFragments(item),
			upgradeLevel = upgradeLevel,
			fusionRank = fusionRank,
			maxUpgradeLevel = ProgressionConfig.MAX_UPGRADE_LEVEL,
			maxFusionRank = ProgressionConfig.MAX_FUSION_RANK,
			upgradeCost = upgradeCost,
			fusionCost = fusionCost,
			auraPower = ProgressionConfig.GetAuraPower(upgradeLevel, fusionRank),
			canUpgrade = persistentCount > 0 and upgradeCost ~= nil and fragments >= upgradeCost,
			canFuse = persistentCount >= ProgressionConfig.FUSION_COPY_REQUIREMENT and fusionCost ~= nil and fragments >= fusionCost,
			canSalvage = persistentCount > 1,
			count = count,
			equipped = equipment[item.type] == item.id,
		})
	end
	return {
		items = entries,
		totalItems = totalItems,
		uniqueItems = uniqueItems,
		maxUniqueItems = #ItemDatabase.Items,
		equipped = { Weapon = equipment.Weapon, Relic = equipment.Relic },
		worldFragments = fragments,
		dataLoaded = playerDataLoaded[player] == true,
		equipmentDamage = getEquippedDamage(player),
		currentDamage = getAttackDamage(player),
	}
end

local function sendInventorySnapshot(player)
	InventoryUpdated:FireClient(player, buildInventorySnapshot(player))
end

local function getWorldProgress(player)
	local progress = playerWorldProgress[player]
	if not progress then
		progress = {
			camps = {},
			bossDefeated = false,
			tutorialVersion = TUTORIAL_VERSION,
			tutorialStage = TUTORIAL_STAGE.Chronicle,
		}
		playerWorldProgress[player] = progress
	end
	progress.camps = type(progress.camps) == "table" and progress.camps or {}
	progress.bossDefeated = progress.bossDefeated == true
	progress.tutorialVersion = TUTORIAL_VERSION
	progress.tutorialStage = math.clamp(
		math.floor(tonumber(progress.tutorialStage) or TUTORIAL_STAGE.Chronicle),
		TUTORIAL_STAGE.Chronicle,
		TUTORIAL_STAGE.Complete
	)
	return progress
end

local function countCampClears(progress)
	local count = 0
	for _, campId in ipairs(CAMP_ORDER) do
		if progress.camps[campId] then
			count += 1
		end
	end
	return count
end

local function getTutorialLoanCount(player, itemId)
	local loanState = playerTutorialLoans[player]
	return loanState and loanState.counts and math.max(0, loanState.counts[itemId] or 0) or 0
end

local function getPersistentItemCount(player, itemId)
	local counts = playerInventory[player] or {}
	return math.max(0, (counts[itemId] or 0) - getTutorialLoanCount(player, itemId))
end

local function grantTutorialLoadout(player)
	local progress = getWorldProgress(player)
	if progress.tutorialStage < TUTORIAL_STAGE.Forge or progress.tutorialStage >= TUTORIAL_STAGE.Complete then
		return false
	end

	local counts = playerInventory[player] or {}
	playerInventory[player] = counts
	local equipment = getEquipment(player)
	local loanState = playerTutorialLoans[player]
	if not loanState then
		loanState = {
			counts = {},
			previousEquipment = {
				Weapon = equipment.Weapon,
				Relic = equipment.Relic,
			},
		}
		playerTutorialLoans[player] = loanState
	end

	local grantedAny = false
	for _, itemId in ipairs({ TUTORIAL_WEAPON_ID, TUTORIAL_RELIC_ID }) do
		if not loanState.counts[itemId] then
			counts[itemId] = (counts[itemId] or 0) + 1
			loanState.counts[itemId] = 1
			grantedAny = true
		end
	end

	equipment.Weapon = TUTORIAL_WEAPON_ID
	equipment.Relic = TUTORIAL_RELIC_ID
	player:SetAttribute("TutorialTrialGearActive", true)
	syncEquipmentAttributes(player)
	sendInventorySnapshot(player)
	return grantedAny
end

local function clearTutorialLoadout(player)
	local loanState = playerTutorialLoans[player]
	if not loanState then
		player:SetAttribute("TutorialTrialGearActive", false)
		return false
	end

	local counts = playerInventory[player] or {}
	for itemId, loanCount in pairs(loanState.counts or {}) do
		local remaining = math.max(0, (counts[itemId] or 0) - math.max(0, loanCount))
		counts[itemId] = remaining > 0 and remaining or nil
	end
	playerInventory[player] = counts

	local equipment = getEquipment(player)
	local trialSlots = {
		Weapon = TUTORIAL_WEAPON_ID,
		Relic = TUTORIAL_RELIC_ID,
	}
	for slotName, trialItemId in pairs(trialSlots) do
		local currentItemId = equipment[slotName]
		if currentItemId == trialItemId and (counts[trialItemId] or 0) <= 0 then
			local previousItemId = loanState.previousEquipment and loanState.previousEquipment[slotName]
			equipment[slotName] = previousItemId and (counts[previousItemId] or 0) > 0 and previousItemId or nil
		elseif currentItemId and (counts[currentItemId] or 0) <= 0 then
			equipment[slotName] = nil
		end
	end

	playerTutorialLoans[player] = nil
	player:SetAttribute("TutorialTrialGearActive", false)
	syncEquipmentAttributes(player)
	markDirty(player)
	sendInventorySnapshot(player)
	return true
end

local function buildTutorialState(progress)
	local stage = progress.tutorialStage
	if stage >= TUTORIAL_STAGE.Complete then
		return {
			active = false,
			completed = true,
			stage = TUTORIAL_TOTAL_STEPS,
			total = TUTORIAL_TOTAL_STEPS,
			id = "complete",
			title = "PATH MASTERED",
			objective = "The Fractured Grove is yours to revisit",
		}
	end

	local lesson = TUTORIAL_LESSONS[stage]
	local targetId = lesson and lesson.targetId or nil
	local targetLabel = lesson and lesson.targetLabel or nil
	if stage == TUTORIAL_STAGE.RemainingCamps then
		for _, campId in ipairs(CAMP_ORDER) do
			if not progress.camps[campId] then
				targetId = campId
				targetLabel = string.upper(campId) .. " CAMP"
				break
			end
		end
	end

	return {
		active = true,
		completed = false,
		stage = TUTORIAL_DISPLAY_STAGE[stage] or stage,
		total = TUTORIAL_TOTAL_STEPS,
		id = lesson and lesson.id or "unknown",
		title = lesson and lesson.title or "PATH OF INITIATION",
		objective = lesson and lesson.objective or "Follow the path through the grove",
		targetId = targetId,
		targetLabel = targetLabel,
	}
end

local function buildWorldProgressSnapshot(player)
	local progress = getWorldProgress(player)
	local clearedCount = countCampClears(progress)
	local campStates = {}
	for _, campId in ipairs(CAMP_ORDER) do
		table.insert(campStates, {
			id = campId,
			cleared = progress.camps[campId] == true,
		})
	end

	local tutorial = buildTutorialState(progress)
	local objective
	if tutorial.active then
		objective = tutorial.objective
	elseif progress.bossDefeated then
		objective = "The Second Threshold is open"
	elseif clearedCount >= #CAMP_ORDER then
		objective = bossActive and "The Grove Warden has awakened" or "Challenge the Grove Warden"
	else
		objective = "Break the three Worldling camps"
	end

	return {
		worldId = "fractured_grove",
		worldName = "The Fractured Grove",
		camps = campStates,
		clearedCount = clearedCount,
		requiredCamps = #CAMP_ORDER,
		bossUnlocked = clearedCount >= #CAMP_ORDER,
		bossActive = bossActive,
		bossDefeated = progress.bossDefeated,
		portalUnlocked = progress.bossDefeated,
		objective = objective,
		tutorial = tutorial,
	}
end

local function sendWorldProgress(player)
	if player.Parent and playerDataLoaded[player] then
		local snapshot = buildWorldProgressSnapshot(player)
		player:SetAttribute("World1CampClears", snapshot.clearedCount)
		player:SetAttribute("World1BossDefeated", snapshot.bossDefeated)
		player:SetAttribute("World1TutorialStage", getWorldProgress(player).tutorialStage)
		player:SetAttribute("World1TutorialComplete", snapshot.tutorial.completed)
		WorldProgressUpdated:FireClient(player, snapshot)
	end
end

local function advanceTutorial(player, nextStage, title, message)
	local progress = getWorldProgress(player)
	nextStage = math.clamp(
		math.floor(tonumber(nextStage) or progress.tutorialStage),
		TUTORIAL_STAGE.Chronicle,
		TUTORIAL_STAGE.Complete
	)
	if nextStage <= progress.tutorialStage then
		return false
	end

	progress.tutorialStage = nextStage
	if nextStage >= TUTORIAL_STAGE.Complete then
		clearTutorialLoadout(player)
	end
	markDirty(player)
	sendWorldProgress(player)
	if title then
		WorldInteraction:FireClient(player, {
			kind = "Tutorial",
			title = title,
			text = message or "",
		})
	end
	return true
end

local function broadcastWorldProgress()
	for _, player in ipairs(Players:GetPlayers()) do
		sendWorldProgress(player)
	end
end

local function grantItemDrop(player, item, energyReward, dropContext)
	if not item then return end
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return end
	dropContext = type(dropContext) == "table" and dropContext or {}

	leaderstats.Energy.Value += math.max(0, energyReward or 0)
	playerInventory[player] = playerInventory[player] or {}
	playerInventory[player][item.id] = (playerInventory[player][item.id] or 0) + 1
	markDirty(player)

	LootDropped:FireClient(player, {
		itemId = item.id,
		name = item.name,
		type = item.type,
		rarity = item.rarity,
		energyReward = energyReward or 0,
		count = playerInventory[player][item.id],
		source = dropContext.source,
		isRandom = dropContext.isRandom == true,
		revealStyle = dropContext.revealStyle,
		luck = leaderstats.Luck.Value,
		luckGained = math.max(0, tonumber(dropContext.luckGained) or 0),
		worldId = "fractured_grove",
	})
	sendInventorySnapshot(player)
end

local function awardDefeat(player, enemy)
	local enemyId = enemy:GetAttribute("EnemyId")
	local config = EnemyDatabase.Get(enemyId) or EnemyDatabase.Enemies.Worldling
	local progress = getWorldProgress(player)
	local campId = enemy:GetAttribute("CampId")
	local wasBossUnlocked = countCampClears(progress) >= #CAMP_ORDER
	local leaderstats = player:FindFirstChild("leaderstats")
	local luckValue = leaderstats and leaderstats:FindFirstChild("Luck")
	local luckGained = 0
	if luckValue then
		luckGained = LUCK_PER_NPC_DEFEAT
		luckValue.Value = math.clamp(luckValue.Value + luckGained, 0, 1000000)
	end

	if config.isBoss then
		local item = ItemDatabase.GetById(config.guaranteedItem)
		grantItemDrop(player, item, config.energyReward, {
			source = "Grove Warden",
			revealStyle = "Boss",
			luckGained = luckGained,
		})
		progress.bossDefeated = true
		if progress.tutorialStage < TUTORIAL_STAGE.EnterPortal then
			progress.tutorialStage = TUTORIAL_STAGE.EnterPortal
		end
		markDirty(player)
		WorldInteraction:FireClient(player, {
			kind = "Milestone",
			title = "WARDEN FALLEN",
			text = "Warden's Bough claimed. The Second Threshold is open.",
		})
	else
		local randomItem = rollLoot(player, config)
		grantItemDrop(player, randomItem, config.energyReward, {
			source = config.name or "Worldling",
			isRandom = true,
			revealStyle = "Rng",
			luckGained = luckGained,
		})
		if type(campId) == "string" and campId ~= "" and not progress.camps[campId] then
			progress.camps[campId] = true
			markDirty(player)
			local nowBossUnlocked = countCampClears(progress) >= #CAMP_ORDER
			WorldInteraction:FireClient(player, {
				kind = "Milestone",
				title = string.upper(campId) .. " CAMP BROKEN",
				text = campId == "Mossbound" and progress.tutorialStage <= TUTORIAL_STAGE.FirstCamp
					and "Its item was random. Every NPC defeat grants +1 Luck for future drops."
					or (nowBossUnlocked and "All sigils gathered. The Warden's Altar answers." or "A camp sigil has been bound."),
			})
		end

		local clearedCount = countCampClears(progress)
		if progress.tutorialStage <= TUTORIAL_STAGE.FirstCamp and progress.camps.Mossbound then
			if clearedCount >= #CAMP_ORDER then
				progress.tutorialStage = TUTORIAL_STAGE.ChallengeBoss
			else
				progress.tutorialStage = TUTORIAL_STAGE.RemainingCamps
			end
			markDirty(player)
		elseif progress.tutorialStage == TUTORIAL_STAGE.RemainingCamps and clearedCount >= #CAMP_ORDER then
			progress.tutorialStage = TUTORIAL_STAGE.ChallengeBoss
			markDirty(player)
		end
	end

	sendWorldProgress(player)
	if not wasBossUnlocked and countCampClears(progress) >= #CAMP_ORDER then
		sendWorldProgress(player)
	end
end

local function getAggroTarget(enemy)
	local state = enemyStates[enemy]
	local targetPlayer = state and state.targetPlayer
	if not targetPlayer then return nil, math.huge end

	local enemyRoot = enemy.PrimaryPart
	local character = targetPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not enemyRoot or not humanoid or not root or humanoid.Health <= 0 then
		if state then state.targetPlayer = nil end
		return nil, math.huge
	end

	local distance = (root.Position - enemyRoot.Position).Magnitude
	return targetPlayer, distance
end

local function pulseEnemyAttack(enemy)
	local root = enemy.PrimaryPart
	if not root then return end
	enemy:SetAttribute("IsAttacking", true)

	local core = enemy:FindFirstChild("RiftCore")
	local body = enemy:FindFirstChild("StoneBody")
	local leftMotor = enemy:FindFirstChild("LeftClawMotor", true)
	local rightMotor = enemy:FindFirstChild("RightClawMotor", true)
	local windup = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local strike = TweenInfo.new(0.09, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local recover = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	local leftBase = leftMotor and leftMotor.C0
	local rightBase = rightMotor and rightMotor.C0
	local bodySize = body and body.Size
	local coreSize = core and core.Size
	local coreColor = core and core.Color

	if leftMotor then
		TweenService:Create(leftMotor, windup, { C0 = leftBase * CFrame.new(0, 0.12, 0.18) * CFrame.Angles(math.rad(8), math.rad(10), math.rad(-34)) }):Play()
	end
	if rightMotor then
		TweenService:Create(rightMotor, windup, { C0 = rightBase * CFrame.new(0, 0.12, 0.18) * CFrame.Angles(math.rad(8), math.rad(-10), math.rad(34)) }):Play()
	end
	if body then
		TweenService:Create(body, windup, { Size = Vector3.new(bodySize.X * 1.07, bodySize.Y * 0.94, bodySize.Z * 1.07) }):Play()
	end

	task.delay(0.1, function()
		if not enemy.Parent then return end
		if leftMotor and leftMotor.Parent then
			TweenService:Create(leftMotor, strike, { C0 = leftBase * CFrame.new(-0.12, -0.08, -0.62) * CFrame.Angles(math.rad(-24), 0, math.rad(58)) }):Play()
		end
		if rightMotor and rightMotor.Parent then
			TweenService:Create(rightMotor, strike, { C0 = rightBase * CFrame.new(0.12, -0.08, -0.62) * CFrame.Angles(math.rad(-24), 0, math.rad(-58)) }):Play()
		end
		if core and core.Parent then
			core.Color = Color3.fromRGB(255, 72, 62)
			TweenService:Create(core, strike, { Size = coreSize * 1.32 }):Play()
		end
		if body and body.Parent then
			TweenService:Create(body, strike, { Size = Vector3.new(bodySize.X * 0.94, bodySize.Y * 1.08, bodySize.Z * 0.94) }):Play()
		end
	end)

	task.delay(0.21, function()
		if leftMotor and leftMotor.Parent then TweenService:Create(leftMotor, recover, { C0 = leftBase }):Play() end
		if rightMotor and rightMotor.Parent then TweenService:Create(rightMotor, recover, { C0 = rightBase }):Play() end
		if core and core.Parent then
			core.Color = coreColor
			TweenService:Create(core, recover, { Size = coreSize }):Play()
		end
		if body and body.Parent then TweenService:Create(body, recover, { Size = bodySize }):Play() end
	end)

	local slashFolder = Instance.new("Folder")
	slashFolder.Name = "WorldlingAttackVfx"
	slashFolder.Parent = Workspace
	for index = 1, 3 do
		local slash = Instance.new("Part")
		slash.Name = "WorldlingClawSlash" .. index
		slash.Anchored = true
		slash.CanCollide = false
		slash.CanTouch = false
		slash.CanQuery = false
		slash.CastShadow = false
		slash.Material = Enum.Material.Neon
		slash.Color = index == 2 and Color3.fromRGB(197, 249, 255) or Color3.fromRGB(74, 219, 230)
		slash.Transparency = 0.12 + index * 0.08
		slash.Size = Vector3.new(0.08, 1.8 + index * 0.24, 0.13)
		slash.CFrame = root.CFrame * CFrame.new((index - 2) * 0.34, 0.05, -2.15) * CFrame.Angles(math.rad(12), math.rad(8), math.rad(42 + index * 20))
		slash.Parent = slashFolder
		TweenService:Create(slash, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Transparency = 1,
			Size = slash.Size + Vector3.new(0.02, 1.05, 0.02),
			CFrame = slash.CFrame * CFrame.new(0, 0.38, -0.6) * CFrame.Angles(0, 0, math.rad(16)),
		}):Play()
	end
	task.delay(0.32, function()
		if slashFolder.Parent then slashFolder:Destroy() end
	end)
	task.delay(0.46, function()
		if enemy.Parent then enemy:SetAttribute("IsAttacking", false) end
	end)
end

local setCampRangeVisible

local function startEnemyAttackLoop(enemy)
	if enemyAttackLoops[enemy] then return end
	enemyAttackLoops[enemy] = true

	task.spawn(function()
		local enemyId = enemy:GetAttribute("EnemyId")
		local config = EnemyDatabase.Get(enemyId) or EnemyDatabase.Enemies.Worldling
		local lastHitAt = 0
		local spawnPart = enemyStates[enemy] and enemyStates[enemy].spawnPart
		local homePosition = spawnPart and spawnPart.Position or (enemy.PrimaryPart and enemy.PrimaryPart.Position) or Vector3.zero
		local campBuffer = 2.5

		while enemy.Parent and enemy:GetAttribute("Alive") do
			local enemyRoot = enemy.PrimaryPart
			if not enemyRoot then break end

			local state = enemyStates[enemy]
			local targetPlayer, distance = getAggroTarget(enemy)
			local currentPosition = enemyRoot.Position
			local flatHome = Vector3.new(homePosition.X, currentPosition.Y, homePosition.Z)
			local distanceFromHome = (currentPosition - flatHome).Magnitude
			local isOutsideCamp = distanceFromHome > config.leashRange
			local mustHardReturn = distanceFromHome > config.leashRange + campBuffer

			local targetRoot = nil
			local humanoid = nil
			local flatTarget = nil

			if targetPlayer then
				local character = targetPlayer.Character
				targetRoot = character and character:FindFirstChild("HumanoidRootPart")
				humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if targetRoot and humanoid and humanoid.Health > 0 then
					flatTarget = Vector3.new(targetRoot.Position.X, currentPosition.Y, targetRoot.Position.Z)
				else
					if state then state.targetPlayer = nil end
					targetPlayer = nil
				end
			end

			-- Camp rule: the Worldling returns only when the Worldling itself leaves its camp range.

			local function moveToward(goal, maxStep, faceGoal)
				local direction = goal - currentPosition
				if direction.Magnitude <= 0.05 then return end
				local step = math.min(maxStep, math.max(0.18, direction.Magnitude * 0.18))
				local newPosition = currentPosition + direction.Unit * step
				enemy:PivotTo(CFrame.lookAt(newPosition, faceGoal or goal))
			end

			if state and state.isLeashingHome then
				local directionHome = flatHome - currentPosition
				if directionHome.Magnitude > 0.85 then
					enemy:SetAttribute("IsReturningHome", true)
					moveToward(flatHome, mustHardReturn and 1.65 or 1.25, flatHome)
				else
					state.isLeashingHome = false
					state.targetPlayer = nil
					enemy:SetAttribute("IsReturningHome", false)
					enemy:PivotTo(CFrame.lookAt(flatHome, flatHome + enemyRoot.CFrame.LookVector))
					setCampRangeVisible(state.spawnPart, false)
				end
			elseif targetPlayer and flatTarget then
				local canStrike = distance <= config.attackRange

				if isOutsideCamp and not canStrike then
					if state then state.isLeashingHome = true end
					enemy:SetAttribute("IsReturningHome", true)
					moveToward(flatHome, mustHardReturn and 1.65 or 1.25, flatHome)
				elseif canStrike then
					enemy:SetAttribute("IsReturningHome", isOutsideCamp)
					enemy:PivotTo(CFrame.lookAt(currentPosition, flatTarget))
					if os.clock() - lastHitAt >= config.attackCooldown then
						lastHitAt = os.clock()
						humanoid:TakeDamage(config.damage)
						pulseEnemyAttack(enemy)
						CombatStateUpdated:FireClient(targetPlayer, {
							enemyName = enemy.Name,
							enemyDamage = config.damage,
						})
					end
				else
					enemy:SetAttribute("IsReturningHome", false)
					moveToward(flatTarget, config.chaseStep or 0.72, flatTarget)
				end
			else
				local directionHome = flatHome - currentPosition
				if directionHome.Magnitude > 0.85 then
					enemy:SetAttribute("IsReturningHome", true)
					moveToward(flatHome, 1.25, flatHome)
				else
					enemy:SetAttribute("IsReturningHome", false)
					enemy:PivotTo(CFrame.lookAt(flatHome, flatHome + enemyRoot.CFrame.LookVector))
					if state then setCampRangeVisible(state.spawnPart, false) end
				end
			end

			task.wait(0.15)
		end

		enemyAttackLoops[enemy] = nil
	end)
end

local function ensureCampRangeIndicator(spawnPart)
	local old = spawnPart:FindFirstChild("CampRangeVfx")
	if old then old:Destroy() end
	local oldSingle = spawnPart:FindFirstChild("CampRangeIndicator")
	if oldSingle then oldSingle:Destroy() end

	local enemyId = spawnPart:GetAttribute("EnemyId")
	local config = EnemyDatabase.Get(enemyId) or EnemyDatabase.Enemies.Worldling
	local radius = config.leashRange
	local folder = Instance.new("Folder")
	folder.Name = "CampRangeVfx"
	folder:SetAttribute("Visible", false)
	folder.Parent = spawnPart

	local function makeCircle(name, sizeScale, shownTransparency, color, material, heightOffset)
		local circle = Instance.new("Part")
		circle.Name = name
		circle.Shape = Enum.PartType.Cylinder
		circle.Size = Vector3.new(0.035, radius * 2 * sizeScale, radius * 2 * sizeScale)
		circle.Anchored = true
		circle.CanCollide = false
		circle.CanTouch = false
		circle.CanQuery = false
		circle.CastShadow = false
		circle.Material = material
		circle.Color = color
		circle.Transparency = 1
		circle:SetAttribute("ShownTransparency", shownTransparency)
		circle.CFrame = CFrame.new(spawnPart.Position.X, spawnPart.Position.Y + heightOffset, spawnPart.Position.Z) * CFrame.Angles(0, 0, math.rad(90))
		circle.Parent = folder
		return circle
	end

	makeCircle("RedCampCircle", 1, 0.96, Color3.fromRGB(220, 34, 42), Enum.Material.ForceField, 0.08)
	makeCircle("RedCampOuterCircle", 1.01, 0.86, Color3.fromRGB(255, 70, 70), Enum.Material.Neon, 0.11)

	return folder
end

function setCampRangeVisible(spawnPart, visible)
	if not spawnPart then return end
	local folder = spawnPart:FindFirstChild("CampRangeVfx")
	if not folder then return end
	folder:SetAttribute("Visible", visible)

	for _, part in ipairs(folder:GetChildren()) do
		if part:IsA("BasePart") then
			local shown = part:GetAttribute("ShownTransparency") or 0.2
			part.Transparency = visible and shown or 1
		end
	end
end

local function spawnEnemyAt(spawnPart)
	if not spawnPart or not spawnPart.Parent then return nil end
	local enemyId = spawnPart:GetAttribute("EnemyId") or "Worldling"
	local config = EnemyDatabase.Get(enemyId)
	if not config then
		warn("[CombatService] Unknown enemy id on spawn: " .. tostring(enemyId))
		return nil
	end

	ensureCampRangeIndicator(spawnPart)
	local spawnId = spawnPart:GetAttribute("SpawnId") or spawnPart.Name
	for _, existing in ipairs(NPCs:GetChildren()) do
		if existing:GetAttribute("SpawnId") == spawnId and existing:GetAttribute("Alive") then
			return existing
		end
	end

	local campId = spawnPart:GetAttribute("CampId") or config.campId or ""
	local enemy = createWorldlingModel(spawnPart.CFrame, enemyId, campId)
	enemy:SetAttribute("SpawnId", spawnId)
	enemy.Parent = NPCs
	enemyStates[enemy] = {
		spawnPart = spawnPart,
		enemyId = enemyId,
		alive = true,
		isLeashingHome = false,
		contributors = {},
	}

	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	humanoid.HealthChanged:Connect(function()
		updateEnemyBillboard(enemy)
	end)

	CombatStateUpdated:FireAllClients({ enemyName = enemy.Name, health = humanoid.Health, maxHealth = humanoid.MaxHealth })
	startEnemyAttackLoop(enemy)
	return enemy
end

local function respawnEnemy(spawnPart)
	if not spawnPart or not spawnPart.Parent then return end
	local config = EnemyDatabase.Get(spawnPart:GetAttribute("EnemyId"))
	local delaySeconds = config and config.respawnTime
	if not delaySeconds then return end
	task.delay(delaySeconds, function()
		if spawnPart.Parent then
			spawnEnemyAt(spawnPart)
		end
	end)
end

local function findNearestEnemy(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end

	local nearest = nil
	local nearestDistance = math.huge
	for _, enemy in ipairs(NPCs:GetChildren()) do
		local humanoid = enemy:FindFirstChildOfClass("Humanoid")
		local enemyRoot = enemy.PrimaryPart
		if humanoid and enemyRoot and humanoid.Health > 0 and enemy:GetAttribute("Alive") then
			local config = EnemyDatabase.Get(enemy:GetAttribute("EnemyId")) or EnemyDatabase.Enemies.Worldling
			local maxRange = config.playerAttackRange or config.attackRange
			local distance = (enemyRoot.Position - root.Position).Magnitude
			if distance < nearestDistance and distance <= maxRange then
				nearest = enemy
				nearestDistance = distance
			end
		end
	end
	return nearest
end

local function inventoryResponse(player, ok, message)
	return {
		ok = ok,
		message = message,
		snapshot = buildInventorySnapshot(player),
	}
end

InventoryAction.OnServerInvoke = function(player, action, itemId)
	if type(action) ~= "string" or type(itemId) ~= "string" then
		return inventoryResponse(player, false, "Invalid inventory request.")
	end
	if not playerDataLoaded[player] then
		return inventoryResponse(player, false, "Your cache is still loading.")
	end

	local now = os.clock()
	local lastAction = lastInventoryActionAt[player]
	if lastAction and now - lastAction < INVENTORY_ACTION_COOLDOWN then
		return inventoryResponse(player, false, "Let the cache settle for a moment.")
	end
	lastInventoryActionAt[player] = now

	local item = ItemDatabase.GetById(itemId)
	local counts = playerInventory[player] or {}
	local count = counts[itemId] or 0
	local persistentCount = getPersistentItemCount(player, itemId)
	if not item or count <= 0 then
		return inventoryResponse(player, false, "That item is no longer in your cache.")
	end

	local equipment = getEquipment(player)
	if action == "equip" then
		if not EQUIPPABLE_TYPES[item.type] then
			return inventoryResponse(player, false, "Materials cannot be equipped.")
		end
		equipment[item.type] = item.id
		syncEquipmentAttributes(player)
		markDirty(player)
		sendInventorySnapshot(player)
		local tutorialProgress = getWorldProgress(player)
		if item.type == "Weapon" and tutorialProgress.tutorialStage == TUTORIAL_STAGE.EquipWeapon then
			advanceTutorial(
				player,
				TUTORIAL_STAGE.FirstStrike,
				"BLADE BOUND",
				"Weapons define your damage, stance, attack motion, and VFX."
			)
		elseif item.type == "Relic" and tutorialProgress.tutorialStage == TUTORIAL_STAGE.EquipRelic then
			local nextStage = countCampClears(tutorialProgress) >= #CAMP_ORDER
				and TUTORIAL_STAGE.ChallengeBoss
				or TUTORIAL_STAGE.RemainingCamps
			advanceTutorial(
				player,
				nextStage,
				"RELIC AWAKENED",
				"Relics occupy their own slot and add power with a unique aura."
			)
		end
		return inventoryResponse(player, true, item.name .. " equipped.")

	elseif action == "unequip" then
		if not EQUIPPABLE_TYPES[item.type] or equipment[item.type] ~= item.id then
			return inventoryResponse(player, false, "That item is not equipped.")
		end
		equipment[item.type] = nil
		syncEquipmentAttributes(player)
		markDirty(player)
		sendInventorySnapshot(player)
		return inventoryResponse(player, true, item.name .. " unequipped.")

	elseif action == "salvage" or action == "dismantle" then
		if persistentCount <= 1 then
			return inventoryResponse(player, false, "Trial loans cannot be salvaged; keep one permanent copy.")
		end

		counts[item.id] = count - 1
		playerInventory[player] = counts
		local gainedFragments = ProgressionConfig.GetSalvageFragments(item)
		setWorldFragments(player, getWorldFragments(player) + gainedFragments)
		markDirty(player)
		sendInventorySnapshot(player)
		return inventoryResponse(player, true, item.name .. " salvaged into +" .. tostring(gainedFragments) .. " World Fragments.")

	elseif action == "upgrade" then
		if persistentCount <= 0 then
			return inventoryResponse(player, false, "Temporary trial gear cannot be upgraded.")
		end
		if not EQUIPPABLE_TYPES[item.type] then
			return inventoryResponse(player, false, "Only weapons and relics can be upgraded.")
		end
		local currentLevel = getUpgradeLevel(player, item.id)
		local cost = ProgressionConfig.GetUpgradeCost(item, currentLevel)
		if not cost then
			return inventoryResponse(player, false, item.name .. " is already at maximum level.")
		end
		if getWorldFragments(player) < cost then
			return inventoryResponse(player, false, "You need " .. tostring(cost) .. " World Fragments.")
		end

		setWorldFragments(player, getWorldFragments(player) - cost)
		setUpgradeLevel(player, item.id, currentLevel + 1)
		syncEquipmentAttributes(player)
		markDirty(player)
		sendInventorySnapshot(player)
		local effectiveDamage = getEffectiveItemDamage(player, item)
		return inventoryResponse(player, true, item.name .. " reached +" .. tostring(currentLevel + 1) .. " with " .. tostring(effectiveDamage) .. " power.")

	elseif action == "fuse" then
		if not EQUIPPABLE_TYPES[item.type] then
			return inventoryResponse(player, false, "Only weapons and relics can be fused.")
		end
		local currentRank = getFusionRank(player, item.id)
		local cost = ProgressionConfig.GetFusionCost(item, currentRank)
		if not cost then
			return inventoryResponse(player, false, item.name .. " is already fully fused.")
		end
		if persistentCount < ProgressionConfig.FUSION_COPY_REQUIREMENT then
			return inventoryResponse(player, false, "Fusion requires three permanent copies of the same item.")
		end
		if getWorldFragments(player) < cost then
			return inventoryResponse(player, false, "You need " .. tostring(cost) .. " World Fragments.")
		end

		counts[item.id] = count - (ProgressionConfig.FUSION_COPY_REQUIREMENT - 1)
		playerInventory[player] = counts
		setWorldFragments(player, getWorldFragments(player) - cost)
		setFusionRank(player, item.id, currentRank + 1)
		syncEquipmentAttributes(player)
		markDirty(player)
		sendInventorySnapshot(player)
		local effectiveDamage = getEffectiveItemDamage(player, item)
		return inventoryResponse(player, true, item.name .. " fused to rank " .. tostring(currentRank + 1) .. " with " .. tostring(effectiveDamage) .. " power.")
	end

	return inventoryResponse(player, false, "Unknown inventory action.")
end

RequestInventory.OnServerInvoke = function(player)
	return buildInventorySnapshot(player)
end

local function sanitizeInventory(rawInventory)
	local sanitized = {}
	if type(rawInventory) ~= "table" then
		return sanitized
	end
	for itemId, rawCount in pairs(rawInventory) do
		local item = type(itemId) == "string" and ItemDatabase.GetById(itemId) or nil
		local count = math.clamp(math.floor(tonumber(rawCount) or 0), 0, 1000000)
		if item and count > 0 then
			sanitized[itemId] = count
		end
	end
	return sanitized
end

local function sanitizeProgression(rawProgression, counts, normalize)
	local sanitized = {}
	if type(rawProgression) ~= "table" then
		return sanitized
	end
	for itemId, rawValue in pairs(rawProgression) do
		local item = type(itemId) == "string" and ItemDatabase.GetById(itemId) or nil
		if item and EQUIPPABLE_TYPES[item.type] and (counts[itemId] or 0) > 0 then
			local value = normalize(rawValue)
			if value > 0 then
				sanitized[itemId] = value
			end
		end
	end
	return sanitized
end

local function sanitizeEquipment(rawEquipment, counts)
	local equipment = { Weapon = nil, Relic = nil }
	if type(rawEquipment) ~= "table" then
		return equipment
	end
	for _, slotName in ipairs({ "Weapon", "Relic" }) do
		local itemId = rawEquipment[slotName]
		local item = type(itemId) == "string" and ItemDatabase.GetById(itemId) or nil
		if item and item.equipSlot == slotName and (counts[itemId] or 0) > 0 then
			equipment[slotName] = itemId
		end
	end
	return equipment
end

local function sanitizeWorldProgress(rawProgress)
	local sanitized = {
		camps = {},
		bossDefeated = false,
		tutorialVersion = TUTORIAL_VERSION,
		tutorialStage = TUTORIAL_STAGE.Chronicle,
	}
	if type(rawProgress) ~= "table" then
		return sanitized
	end
	if type(rawProgress.camps) == "table" then
		for _, campId in ipairs(CAMP_ORDER) do
			sanitized.camps[campId] = rawProgress.camps[campId] == true
		end
	end
	sanitized.bossDefeated = rawProgress.bossDefeated == true

	local savedStage = tonumber(rawProgress.tutorialStage)
	local savedVersion = math.floor(tonumber(rawProgress.tutorialVersion) or 0)
	if savedStage and savedVersion == TUTORIAL_VERSION then
		sanitized.tutorialStage = math.clamp(
			math.floor(savedStage),
			TUTORIAL_STAGE.Chronicle,
			TUTORIAL_STAGE.Complete
		)
	elseif savedStage then
		local legacyStageMap = {
			[1] = TUTORIAL_STAGE.Chronicle,
			[2] = TUTORIAL_STAGE.EquipWeapon,
			[3] = TUTORIAL_STAGE.FirstStrike,
			[4] = TUTORIAL_STAGE.FirstCamp,
			[5] = TUTORIAL_STAGE.RemainingCamps,
			[6] = TUTORIAL_STAGE.ChallengeBoss,
			[7] = TUTORIAL_STAGE.DefeatBoss,
			[8] = TUTORIAL_STAGE.EnterPortal,
			[9] = TUTORIAL_STAGE.Complete,
		}
		sanitized.tutorialStage = legacyStageMap[math.floor(savedStage)] or TUTORIAL_STAGE.Chronicle
	elseif sanitized.bossDefeated then
		-- Players who completed World I before the tutorial existed should not be reset.
		sanitized.tutorialStage = TUTORIAL_STAGE.Complete
	else
		local clearedCount = countCampClears(sanitized)
		if clearedCount >= #CAMP_ORDER then
			sanitized.tutorialStage = TUTORIAL_STAGE.ChallengeBoss
		elseif clearedCount > 0 then
			sanitized.tutorialStage = TUTORIAL_STAGE.RemainingCamps
		end
	end
	return sanitized
end

local function applyPlayerData(player, data)
	data = type(data) == "table" and data or PlayerDataStore.Default()
	local counts = sanitizeInventory(data.inventory)
	playerInventory[player] = counts
	playerUpgradeLevels[player] = sanitizeProgression(data.upgrades, counts, ProgressionConfig.NormalizeUpgradeLevel)
	playerFusionRanks[player] = sanitizeProgression(data.fusions, counts, ProgressionConfig.NormalizeFusionRank)
	playerWorldProgress[player] = sanitizeWorldProgress(data.world1)
	playerEquipment[player] = sanitizeEquipment(data.equipment, counts)
	local tutorialProgress = playerWorldProgress[player]
	local equipment = playerEquipment[player]
	if tutorialProgress.tutorialStage == TUTORIAL_STAGE.EquipWeapon then
		tutorialProgress.tutorialStage = TUTORIAL_STAGE.FirstStrike
	elseif tutorialProgress.tutorialStage == TUTORIAL_STAGE.EquipRelic then
		tutorialProgress.tutorialStage = countCampClears(tutorialProgress) >= #CAMP_ORDER
			and TUTORIAL_STAGE.ChallengeBoss
			or TUTORIAL_STAGE.RemainingCamps
	end

	local leaderstats = player:FindFirstChild("leaderstats")
	local energy = leaderstats and leaderstats:FindFirstChild("Energy")
	local luck = leaderstats and leaderstats:FindFirstChild("Luck")
	if energy then
		energy.Value = math.clamp(math.floor(tonumber(data.energy) or 0), 0, 2000000000)
	end
	if luck then
		luck.Value = math.clamp(math.floor(tonumber(data.luck) or 5), 0, 1000000)
	end
	setWorldFragments(player, math.clamp(math.floor(tonumber(data.worldFragments) or 0), 0, 2000000000))
end

local function copyNumberMap(source)
	local copy = {}
	for key, value in pairs(source or {}) do
		if type(key) == "string" and type(value) == "number" then
			copy[key] = value
		end
	end
	return copy
end

local function serializePlayerData(player)
	local leaderstats = player:FindFirstChild("leaderstats")
	local energy = leaderstats and leaderstats:FindFirstChild("Energy")
	local luck = leaderstats and leaderstats:FindFirstChild("Luck")
	local equipment = getEquipment(player)
	local worldProgress = getWorldProgress(player)
	local savedCamps = {}
	for _, campId in ipairs(CAMP_ORDER) do
		savedCamps[campId] = worldProgress.camps[campId] == true
	end

	local savedInventory = copyNumberMap(playerInventory[player])
	local loanState = playerTutorialLoans[player]
	for itemId, loanCount in pairs(loanState and loanState.counts or {}) do
		local persistentCount = math.max(0, (savedInventory[itemId] or 0) - math.max(0, loanCount))
		savedInventory[itemId] = persistentCount > 0 and persistentCount or nil
	end

	local function persistentEquipmentId(slotName)
		local currentItemId = equipment[slotName]
		if currentItemId and (savedInventory[currentItemId] or 0) > 0 then
			return currentItemId
		end
		if currentItemId and getTutorialLoanCount(player, currentItemId) > 0 then
			local previousItemId = loanState and loanState.previousEquipment and loanState.previousEquipment[slotName]
			if previousItemId and (savedInventory[previousItemId] or 0) > 0 then
				return previousItemId
			end
		end
		return ""
	end

	return {
		version = 5,
		inventory = savedInventory,
		upgrades = sanitizeProgression(playerUpgradeLevels[player], savedInventory, ProgressionConfig.NormalizeUpgradeLevel),
		fusions = sanitizeProgression(playerFusionRanks[player], savedInventory, ProgressionConfig.NormalizeFusionRank),
		equipment = {
			Weapon = persistentEquipmentId("Weapon"),
			Relic = persistentEquipmentId("Relic"),
		},
		energy = energy and energy.Value or 0,
		luck = luck and luck.Value or 5,
		worldFragments = getWorldFragments(player),
		world1 = {
			camps = savedCamps,
			bossDefeated = worldProgress.bossDefeated == true,
			tutorialVersion = TUTORIAL_VERSION,
			tutorialStage = worldProgress.tutorialStage,
		},
	}
end

local function savePlayerData(player, force)
	if not playerDataLoaded[player] or savingPlayers[player] then
		return false
	end
	if not force and not dirtyPlayers[player] then
		return true
	end

	savingPlayers[player] = true
	local ok = PlayerDataStore.Save(player.UserId, serializePlayerData(player))
	savingPlayers[player] = nil
	if ok then
		dirtyPlayers[player] = false
	end
	if player.Parent then
		player:SetAttribute("DataPersistenceAvailable", ok)
	end
	return ok
end

local function onPlayerAdded(player)
	if playerDataLoaded[player] ~= nil then return end
	playerDataLoaded[player] = false
	player:SetAttribute("PlayerDataLoaded", false)
	makeLeaderstats(player)
	makeResources(player)
	playerInventory[player] = {}
	playerEquipment[player] = { Weapon = nil, Relic = nil }
	playerUpgradeLevels[player] = {}
	playerFusionRanks[player] = {}
	playerWorldProgress[player] = {
		camps = {},
		bossDefeated = false,
		tutorialVersion = TUTORIAL_VERSION,
		tutorialStage = TUTORIAL_STAGE.Chronicle,
	}

	local data, persistenceAvailable = PlayerDataStore.Load(player.UserId)
	if not player.Parent then return end

	applyPlayerData(player, data)
	playerDataLoaded[player] = true
	dirtyPlayers[player] = false
	player:SetAttribute("PlayerDataLoaded", true)
	player:SetAttribute("DataPersistenceAvailable", persistenceAvailable)
	local tutorialProgress = getWorldProgress(player)
	if tutorialProgress.tutorialStage >= TUTORIAL_STAGE.Forge
		and tutorialProgress.tutorialStage < TUTORIAL_STAGE.Complete then
		grantTutorialLoadout(player)
	else
		player:SetAttribute("TutorialTrialGearActive", false)
	end
	syncEquipmentAttributes(player)

	local leaderstats = player:FindFirstChild("leaderstats")
	local resources = player:FindFirstChild("Resources")
	for _, valueObject in ipairs({
		leaderstats and leaderstats:FindFirstChild("Energy"),
		leaderstats and leaderstats:FindFirstChild("Luck"),
		resources and resources:FindFirstChild("WorldFragments"),
	}) do
		if valueObject then
			valueObject:GetPropertyChangedSignal("Value"):Connect(function()
				markDirty(player)
			end)
		end
	end

	task.defer(function()
		if player.Parent then
			sendInventorySnapshot(player)
			sendWorldProgress(player)
		end
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player, true)
	lastAttackAt[player] = nil
	lastInventoryActionAt[player] = nil
	playerInventory[player] = nil
	playerEquipment[player] = nil
	playerUpgradeLevels[player] = nil
	playerFusionRanks[player] = nil
	playerWorldProgress[player] = nil
	playerTutorialLoans[player] = nil
	playerDataLoaded[player] = nil
	dirtyPlayers[player] = nil
	savingPlayers[player] = nil
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_INTERVAL)
		for _, player in ipairs(Players:GetPlayers()) do
			if dirtyPlayers[player] and not savingPlayers[player] then
				task.spawn(savePlayerData, player, false)
			end
		end
	end
end)

game:BindToClose(function()
	local pending = 0
	for _, player in ipairs(Players:GetPlayers()) do
		if playerDataLoaded[player] then
			pending += 1
			task.spawn(function()
				savePlayerData(player, true)
				pending -= 1
			end)
		end
	end

	local deadline = os.clock() + 20
	while pending > 0 and os.clock() < deadline do
		task.wait(0.05)
	end
end)

AttackEnemy.OnServerEvent:Connect(function(player)
	if not playerDataLoaded[player] then return end
	local now = os.clock()
	if lastAttackAt[player] and now - lastAttackAt[player] < ATTACK_COOLDOWN then
		return
	end
	lastAttackAt[player] = now
	WeaponAttackBroadcast:FireAllClients(player, player:GetAttribute("EquippedWeaponId"))

	local enemy = findNearestEnemy(player)
	if not enemy then return end

	local humanoid = enemy:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end

	local state = enemyStates[enemy]
	if state then
		state.targetPlayer = player
		state.contributors = state.contributors or {}
		state.contributors[player] = true
		setCampRangeVisible(state.spawnPart, true)
	end

	local damage = getAttackDamage(player)

	humanoid:TakeDamage(damage)
	if getWorldProgress(player).tutorialStage == TUTORIAL_STAGE.FirstStrike
		and enemy:GetAttribute("CampId") == "Mossbound" then
		advanceTutorial(
			player,
			TUTORIAL_STAGE.FirstCamp,
			"THE WORLDLING ANSWERS",
			"Finish the fight and bind its camp sigil."
		)
	end
	CombatStateUpdated:FireClient(player, {
		enemyName = enemy.Name,
		health = math.max(humanoid.Health, 0),
		maxHealth = humanoid.MaxHealth,
		damage = damage,
		hitConfirmed = true,
		enemyPosition = enemy.PrimaryPart and enemy.PrimaryPart.Position or nil,
	})

	if humanoid.Health <= 0 and enemy:GetAttribute("Alive") then
		enemy:SetAttribute("Alive", false)
		local defeatState = enemyStates[enemy]
		local spawnPart = defeatState and defeatState.spawnPart
		local config = EnemyDatabase.Get(enemy:GetAttribute("EnemyId")) or EnemyDatabase.Enemies.Worldling
		local contributors = defeatState and defeatState.contributors or {}
		contributors[player] = true

		for contributor in pairs(contributors) do
			if contributor.Parent and playerDataLoaded[contributor] then
				awardDefeat(contributor, enemy)
			end
		end

		if spawnPart then setCampRangeVisible(spawnPart, false) end
		enemyStates[enemy] = nil
		enemy:Destroy()
		if config.isBoss then
			bossActive = false
			bossCooldownUntil = os.clock() + BOSS_RECHALLENGE_COOLDOWN
			broadcastWorldProgress()
		elseif spawnPart then
			respawnEnemy(spawnPart)
		end
	end
end)

WorldProgressUpdated.OnServerEvent:Connect(function(player, action)
	if action == "Request" and playerDataLoaded[player] then
		sendWorldProgress(player)
	end
end)

local worldRoot = Workspace:FindFirstChild("World1_FracturedGrove")
local worldInteractives = worldRoot and worldRoot:FindFirstChild("Interactives")
local chronicleModel = worldInteractives and worldInteractives:FindFirstChild("WorldChronicle")
local chroniclePrompt = chronicleModel and chronicleModel:FindFirstChild("WorldChroniclePrompt", true)
local forgeModel = worldInteractives and worldInteractives:FindFirstChild("WorldForge")
local forgePrompt = forgeModel and forgeModel:FindFirstChild("ForgePrompt", true)
local bossAltar = worldInteractives and worldInteractives:FindFirstChild("BossAltar")
local bossPrompt = bossAltar and bossAltar:FindFirstChild("BossPrompt", true)
local portalModel = worldInteractives and worldInteractives:FindFirstChild("World2Portal")
local portalPrompt = portalModel and portalModel:FindFirstChild("PortalPrompt", true)
local previewModel = worldInteractives and worldInteractives:FindFirstChild("World2Preview")
local returnPrompt = previewModel and previewModel:FindFirstChild("ReturnPrompt", true)
local bossSpawn = EnemySpawns:FindFirstChild("GroveWardenSpawn")

local function sendWorldMessage(player, title, message)
	WorldInteraction:FireClient(player, {
		kind = "Message",
		title = title,
		text = message,
	})
end

if chroniclePrompt and chroniclePrompt:IsA("ProximityPrompt") then
	chroniclePrompt.Triggered:Connect(function(player)
		if not playerDataLoaded[player] then return end
		if getWorldProgress(player).tutorialStage == TUTORIAL_STAGE.Chronicle then
			advanceTutorial(
				player,
				TUTORIAL_STAGE.Forge,
				"WORLD I RECORDED",
				"Worldling items are random, and every NPC defeat grants +1 Luck. Trial loans and boss-bound rewards are the fixed exceptions."
			)
		end
	end)
end

if forgePrompt and forgePrompt:IsA("ProximityPrompt") then
	forgePrompt.Triggered:Connect(function(player)
		if not playerDataLoaded[player] then return end
		local progress = getWorldProgress(player)
		if progress.tutorialStage == TUTORIAL_STAGE.Chronicle then
			sendWorldMessage(player, "CHRONICLE UNREAD", "Study the World Chronicle before binding your first weapon.")
			return
		end
		if progress.tutorialStage >= TUTORIAL_STAGE.Complete then
			sendWorldMessage(player, "TRIAL CONCLUDED", "The Forge's tutorial armaments have already returned.")
			return
		end

		grantTutorialLoadout(player)
		if progress.tutorialStage <= TUTORIAL_STAGE.EquipWeapon then
			advanceTutorial(
				player,
				TUTORIAL_STAGE.FirstStrike,
				"TRIAL ARMAMENTS BOUND",
				"Void Needle and Storm Charm are equipped as temporary loans. They return when the tutorial ends or you cross the threshold."
			)
		else
			sendWorldMessage(player, "TRIAL LOADOUT ACTIVE", "Void Needle and Storm Charm remain loaned until you cross the threshold.")
			sendWorldProgress(player)
		end
	end)
end

if bossPrompt and bossPrompt:IsA("ProximityPrompt") then
	bossPrompt.Triggered:Connect(function(player)
		if not playerDataLoaded[player] then return end
		local progress = getWorldProgress(player)
		local clearedCount = countCampClears(progress)
		if clearedCount < #CAMP_ORDER then
			sendWorldMessage(
				player,
				"ALTAR SILENT",
				"Bind " .. tostring(#CAMP_ORDER - clearedCount) .. " more camp sigil" .. (#CAMP_ORDER - clearedCount == 1 and "." or "s.")
			)
			return
		end
		if bossActive then
			sendWorldMessage(player, "WARDEN AWAKE", "The Grove Warden already walks the arena.")
			return
		end
		if os.clock() < bossCooldownUntil then
			sendWorldMessage(player, "ALTAR RECOVERING", "The grove is gathering itself. Try again shortly.")
			return
		end
		if not bossSpawn then
			sendWorldMessage(player, "ALTAR FRACTURED", "The Warden cannot answer this challenge.")
			return
		end

		local enemy = spawnEnemyAt(bossSpawn)
		if enemy then
			bossActive = true
			broadcastWorldProgress()
			if progress.tutorialStage <= TUTORIAL_STAGE.ChallengeBoss then
				advanceTutorial(
					player,
					TUTORIAL_STAGE.DefeatBoss,
					"THE WARDEN AWAKENS",
					"Survive its reach and break the heart of the grove."
				)
			end
			WorldInteraction:FireAllClients({
				kind = "Milestone",
				title = "THE GROVE WARDEN AWAKENS",
				text = player.DisplayName .. " has opened the Warden's arena.",
			})
		end
	end)
end

if portalPrompt and portalPrompt:IsA("ProximityPrompt") then
	portalPrompt.Triggered:Connect(function(player)
		if not playerDataLoaded[player] then return end
		local progress = getWorldProgress(player)
		if not progress.bossDefeated then
			sendWorldMessage(player, "THRESHOLD DORMANT", "The Grove Warden still binds this gate.")
			return
		end
		local arrival = previewModel and previewModel:FindFirstChild("World2Arrival", true)
		local character = player.Character
		if arrival and arrival:IsA("BasePart") and character then
			clearTutorialLoadout(player)
			character:PivotTo(arrival.CFrame + Vector3.new(0, 3, 0))
			local completedNow = advanceTutorial(
				player,
				TUTORIAL_STAGE.Complete,
				"PATH MASTERED",
				"The trial armaments have returned. Your earned items and Luck remain yours."
			)
			if not completedNow then
				sendWorldMessage(player, "WORLD I COMPLETE", "The next world waits beyond the threshold.")
			end
		end
	end)
end

if returnPrompt and returnPrompt:IsA("ProximityPrompt") then
	returnPrompt.Triggered:Connect(function(player)
		local character = player.Character
		local spawnLocation = Workspace:FindFirstChildOfClass("SpawnLocation")
		if character and spawnLocation then
			character:PivotTo(spawnLocation.CFrame + Vector3.new(0, 3, 0))
		end
	end)
end

for _, spawnPart in ipairs(EnemySpawns:GetChildren()) do
	if spawnPart:IsA("BasePart") and spawnPart:GetAttribute("AutoSpawn") == true then
		spawnEnemyAt(spawnPart)
	end
end
