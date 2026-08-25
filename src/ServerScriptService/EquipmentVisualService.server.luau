local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ItemDatabase = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemDatabase"))
local ProgressionConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ProgressionConfig"))
local ItemModels = ReplicatedStorage:WaitForChild("ItemModels")

local playerConnections = {}
local refreshQueued = {}

local function findBodyPart(character, slotName)
	if slotName == "Weapon" then
		return character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	end
	return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
end

local function attachmentOffset(item, bodyPart, slotName)
	if slotName == "Weapon" then
		if bodyPart.Name == "RightHand" then
			return item.r15Offset or CFrame.new(0, -0.45, 0)
		end
		return item.r6Offset or CFrame.new(0, -1, 0)
	end
	return item.relicOffset or CFrame.new(0.8, 0.1, 0)
end

local function prepareClone(model)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.CastShadow = true
			descendant.Massless = true
		end
	end
end

local function createWeaponEffects(model, item, auraPower)
	local profile = item.vfx
	if not profile then
		return
	end
	local effectScale = 1 + (math.max(1, auraPower or 1) - 1) * 0.65
	local sizeScale = 1 + (math.max(1, auraPower or 1) - 1) * 0.2

	local sourcePart = model:FindFirstChild(profile.sourcePart or "Handle", true) or model.PrimaryPart
	local tipPart = model:FindFirstChild(profile.tipPart or "", true)
	local auraPart = model:FindFirstChild(profile.auraPart or "", true) or tipPart or sourcePart
	if not sourcePart or not tipPart or not auraPart then
		return
	end

	local sourceAttachment = Instance.new("Attachment")
	sourceAttachment.Name = "WeaponTrailBase"
	sourceAttachment.Position = Vector3.new(0, math.min(sourcePart.Size.Y * 0.3, 0.35), 0)
	sourceAttachment.Parent = sourcePart

	local tipAttachment = Instance.new("Attachment")
	tipAttachment.Name = "WeaponTrailTip"
	tipAttachment.Position = Vector3.new(0, tipPart.Size.Y * 0.48, 0)
	tipAttachment.Parent = tipPart

	local trail = Instance.new("Trail")
	trail.Name = "WeaponTrail"
	trail.Attachment0 = sourceAttachment
	trail.Attachment1 = tipAttachment
	trail.Enabled = false
	trail.FaceCamera = true
	trail.Lifetime = (profile.trailLifetime or 0.16) * (1 + (effectScale - 1) * 0.3)
	trail.MinLength = 0.03
	trail.LightEmission = 0.9
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, profile.primaryColor),
		ColorSequenceKeypoint.new(0.58, profile.secondaryColor),
		ColorSequenceKeypoint.new(1, profile.primaryColor),
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.72, 0.28),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, (profile.trailWidth or 1) * sizeScale),
		NumberSequenceKeypoint.new(0.65, (profile.trailWidth or 1) * 0.72 * sizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	trail.Parent = sourcePart

	local auraAttachment = Instance.new("Attachment")
	auraAttachment.Name = "WeaponAuraAttachment"
	auraAttachment.Parent = auraPart

	local aura = Instance.new("ParticleEmitter")
	aura.Name = "WeaponAura"
	aura.Texture = profile.style == "HeavyArc"
		and "rbxasset://textures/particles/smoke_main.dds"
		or "rbxasset://textures/particles/sparkles_main.dds"
	aura.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	aura.LightEmission = profile.style == "HeavyArc" and 0.45 or 0.9
	aura.LightInfluence = 0
	aura.Rate = (profile.idleRate or 3) * effectScale
	aura.Lifetime = profile.style == "HeavyArc" and NumberRange.new(0.35, 0.7) or NumberRange.new(0.22, 0.5)
	aura.Speed = profile.style == "HeavyArc" and NumberRange.new(0.2, 0.65) or NumberRange.new(0.45, 1.25)
	aura.Drag = 2
	aura.SpreadAngle = Vector2.new(35, 35)
	aura.Rotation = NumberRange.new(0, 360)
	aura.RotSpeed = NumberRange.new(-90, 90)
	aura.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, (profile.style == "HeavyArc" and 0.14 or 0.09) * sizeScale),
		NumberSequenceKeypoint.new(0.55, (profile.style == "HeavyArc" and 0.25 or 0.16) * sizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	aura.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(0.75, 0.48),
		NumberSequenceKeypoint.new(1, 1),
	})
	aura.Parent = auraAttachment

	local light = Instance.new("PointLight")
	light.Name = "WeaponAuraLight"
	light.Color = profile.primaryColor
	light.Brightness = 2.4 * effectScale
	light.Range = (profile.style == "HeavyArc" and 5 or 6) * (1 + (effectScale - 1) * 0.25)
	light.Shadows = false
	light.Parent = auraPart

	model:SetAttribute("VfxStyle", profile.style)
	task.defer(function()
		if not model.Parent then return end
		aura:Emit(math.floor((profile.equipBurst or 16) * effectScale))
		TweenService:Create(light, TweenInfo.new(0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Brightness = (profile.style == "HeavyArc" and 0.3 or 0.45) * effectScale,
		}):Play()
	end)
end

local AURA_TEXTURES = {
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	sparkles = "rbxasset://textures/particles/sparkles_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
}

local RARITY_AURA_SCALE = {
	Common = { tier = 1, rate = 1.1, minRate = 7, minHaze = 2, size = 1, speed = 1, light = 1, burst = 1, visibility = 0, fillBoost = 0 },
	Uncommon = { tier = 2, rate = 1.25, minRate = 9, minHaze = 3, size = 1.03, speed = 1.02, light = 1.1, burst = 1.15, visibility = 0.02, fillBoost = 0.004 },
	Rare = { tier = 3, rate = 1.5, minRate = 16, minHaze = 4, size = 1.08, speed = 1.05, light = 1.22, burst = 1.35, visibility = 0.04, fillBoost = 0.007 },
	Epic = { tier = 4, rate = 1.8, minRate = 24, minHaze = 5, size = 1.13, speed = 1.08, light = 1.38, burst = 1.6, visibility = 0.06, fillBoost = 0.011 },
	Legendary = { tier = 5, rate = 2.15, minRate = 34, minHaze = 8, size = 1.2, speed = 1.12, light = 1.62, burst = 1.9, visibility = 0.08, fillBoost = 0.016 },
	Mythic = { tier = 6, rate = 2.6, minRate = 42, minHaze = 10, size = 1.28, speed = 1.16, light = 1.9, burst = 2.25, visibility = 0.1, fillBoost = 0.022 },
}

local function clearPlayerAuras(character)
	character:SetAttribute("WeaponAuraStyle", nil)
	character:SetAttribute("RelicAuraStyle", nil)

	local auraRoots = {}
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:GetAttribute("EquipmentAuraRoot") then
			table.insert(auraRoots, descendant)
		end
	end
	for _, auraRoot in ipairs(auraRoots) do
		if auraRoot.Parent then
			auraRoot:Destroy()
		end
	end
end

local function createPlayerAura(character, item, slotName, upgradeLevel, fusionRank)
	local profile = item.playerAura
	if not profile then return end

	upgradeLevel = ProgressionConfig.NormalizeUpgradeLevel(upgradeLevel)
	fusionRank = ProgressionConfig.NormalizeFusionRank(fusionRank)
	local auraPower = ProgressionConfig.GetAuraPower(upgradeLevel, fusionRank)
	local effectScale = 1 + (auraPower - 1) * 0.65
	local sizeScale = 1 + (auraPower - 1) * 0.2
	local speedScale = 1 + (auraPower - 1) * 0.12
	local lightScale = 1 + (auraPower - 1) * 0.45
	local rarity = item.rarity or "Common"
	local rarityScale = RARITY_AURA_SCALE[rarity] or RARITY_AURA_SCALE.Common
	local anchorPart = character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild(profile.anchorPart or "")
		or character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
	if not anchorPart or not anchorPart:IsA("BasePart") then return end

	local safeStyle = string.gsub(profile.style or item.id, "%s+", "")
	local volume = Instance.new("Part")
	volume.Name = "EquipmentAuraVolume" .. slotName .. safeStyle
	volume.Size = slotName == "Weapon" and Vector3.new(4, 6.2, 3.4) or Vector3.new(3.7, 5.9, 3.15)
	volume.CFrame = anchorPart.CFrame
	volume.Transparency = 1
	volume.Anchored = false
	volume.CanCollide = false
	volume.CanTouch = false
	volume.CanQuery = false
	volume.CastShadow = false
	volume.Massless = true
	volume:SetAttribute("EquipmentAuraRoot", true)
	volume:SetAttribute("AuraStyle", profile.style)
	volume:SetAttribute("AuraSlot", slotName)
	volume:SetAttribute("AuraRarity", rarity)
	volume:SetAttribute("AuraTier", rarityScale.tier)
	volume:SetAttribute("UpgradeLevel", upgradeLevel)
	volume:SetAttribute("FusionRank", fusionRank)
	volume:SetAttribute("AuraPowerScale", auraPower)
	volume:SetAttribute("ItemId", item.id)
	volume:SetAttribute("PrimaryColor", profile.primaryColor)
	volume:SetAttribute("SecondaryColor", profile.secondaryColor)
	volume.Parent = character

	local auraWeld = Instance.new("WeldConstraint")
	auraWeld.Name = "AuraWeld"
	auraWeld.Part0 = anchorPart
	auraWeld.Part1 = volume
	auraWeld.Parent = volume

	local attachment = Instance.new("Attachment")
	attachment.Name = "EquipmentAura" .. slotName .. safeStyle
	attachment:SetAttribute("AuraStyle", profile.style)
	attachment:SetAttribute("ItemId", item.id)
	attachment.Parent = volume

	local texture = AURA_TEXTURES[profile.texture] or AURA_TEXTURES.sparkles
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "AuraMotes"
	motes.Texture = texture
	motes.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, profile.primaryColor),
		ColorSequenceKeypoint.new(0.58, profile.secondaryColor),
		ColorSequenceKeypoint.new(1, profile.primaryColor),
	})
	motes.LightEmission = slotName == "Weapon" and 0.85 or 0.62
	motes.LightInfluence = 0
	motes.ZOffset = slotName == "Weapon" and 0.2 or 0.1
	motes.Rate = math.max(rarityScale.minRate, (profile.rate or 4) * 1.5 * rarityScale.rate) * effectScale
	motes.Lifetime = NumberRange.new(
		(profile.lifetimeMin or 0.4) * (0.96 + rarityScale.tier * 0.025),
		(profile.lifetimeMax or 0.8) * (1 + rarityScale.tier * 0.04)
	)
	motes.Speed = NumberRange.new(
		(profile.speedMin or 0.3) * rarityScale.speed * speedScale,
		(profile.speedMax or 1) * rarityScale.speed * speedScale
	)
	motes.Drag = profile.texture == "smoke" and 2.2 or 0.8
	motes.Acceleration = profile.acceleration or Vector3.zero
	motes.EmissionDirection = Enum.NormalId.Top
	motes.SpreadAngle = Vector2.new(profile.spread or 90, profile.spread or 90)
	motes.Shape = Enum.ParticleEmitterShape.Box
	motes.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	motes.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	motes.Orientation = profile.texture == "smoke"
		and Enum.ParticleOrientation.FacingCameraWorldUp
		or Enum.ParticleOrientation.VelocityParallel
	motes.Rotation = NumberRange.new(0, 360)
	motes.RotSpeed = NumberRange.new(-100, 100)
	motes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, (profile.startSize or 0.1) * 0.45 * rarityScale.size * sizeScale),
		NumberSequenceKeypoint.new(0.36, (profile.peakSize or 0.25) * rarityScale.size * sizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	motes.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, math.clamp((slotName == "Weapon" and 0.16 or 0.28) - rarityScale.visibility, 0.04, 0.3)),
		NumberSequenceKeypoint.new(0.7, slotName == "Weapon" and 0.42 or 0.5),
		NumberSequenceKeypoint.new(1, 1),
	})
	motes.Parent = volume

	local haze = Instance.new("ParticleEmitter")
	haze.Name = "AuraHaze"
	haze.Texture = AURA_TEXTURES.smoke
	haze.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
	haze.LightEmission = slotName == "Weapon" and 0.28 or 0.18
	haze.LightInfluence = 0
	haze.ZOffset = 0
	haze.Rate = math.max(rarityScale.minHaze, math.floor((profile.rate or 4) * 0.4 * rarityScale.rate)) * effectScale
	haze.Lifetime = NumberRange.new(
		(profile.lifetimeMin or 0.4) * 1.25,
		(profile.lifetimeMax or 0.8) * (1.45 + rarityScale.tier * 0.04)
	)
	haze.Speed = NumberRange.new(
		0.08 * rarityScale.speed * speedScale,
		math.max(0.18, (profile.speedMin or 0.3) * 0.55) * rarityScale.speed * speedScale
	)
	haze.Drag = 3
	haze.Acceleration = (profile.acceleration or Vector3.zero) * 0.3
	haze.EmissionDirection = Enum.NormalId.Top
	haze.SpreadAngle = Vector2.new(180, 180)
	haze.Shape = Enum.ParticleEmitterShape.Sphere
	haze.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	haze.ShapeInOut = Enum.ParticleEmitterShapeInOut.InAndOut
	haze.Orientation = Enum.ParticleOrientation.FacingCameraWorldUp
	haze.Rotation = NumberRange.new(0, 360)
	haze.RotSpeed = NumberRange.new(-35, 35)
	haze.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, (profile.startSize or 0.1) * 0.7 * rarityScale.size * sizeScale),
		NumberSequenceKeypoint.new(0.55, (profile.peakSize or 0.25) * 1.35 * rarityScale.size * sizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	haze.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, math.clamp(0.68 - rarityScale.visibility * 0.55, 0.54, 0.7)),
		NumberSequenceKeypoint.new(0.72, 0.8),
		NumberSequenceKeypoint.new(1, 1),
	})
	haze.Parent = volume

	local light = Instance.new("PointLight")
	light.Name = "AuraLight"
	light.Color = profile.primaryColor
	light.Brightness = math.max(1.1, (profile.lightBrightness or 0.2) * 6) * rarityScale.light * lightScale
	light.Range = (profile.lightRange or 6) * (1 + rarityScale.tier * 0.045) * (1 + (auraPower - 1) * 0.12)
	light.Shadows = false
	light.Parent = attachment

	local highlight = Instance.new("Highlight")
	highlight.Name = "EquipmentAura" .. slotName .. "Highlight"
	highlight:SetAttribute("EquipmentAuraRoot", true)
	highlight.Adornee = character
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	highlight.FillColor = profile.primaryColor
	highlight.OutlineColor = profile.primaryColor
	if slotName == "Weapon" then
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = math.clamp((profile.outlineTransparency or 0.75) - rarityScale.visibility - (auraPower - 1) * 0.04, 0.24, 1)
	else
		highlight.FillTransparency = math.clamp((profile.fillTransparency or 0.975) - rarityScale.fillBoost - (auraPower - 1) * 0.012, 0.9, 1)
		highlight.OutlineTransparency = 1
	end
	highlight.Parent = character

	character:SetAttribute(slotName .. "AuraStyle", profile.style)
	task.defer(function()
		if not attachment.Parent then return end
		motes:Emit(math.floor((profile.equipBurst or 16) * rarityScale.burst * effectScale))
		haze:Emit(math.max(2, math.floor((profile.equipBurst or 16) * 0.28 * rarityScale.burst * effectScale)))
		TweenService:Create(light, TweenInfo.new(0.75, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Brightness = (profile.lightBrightness or 0.2) * rarityScale.light * lightScale,
		}):Play()
	end)
end

local function attachItem(character, container, itemId, slotName, upgradeLevel, fusionRank)
	if type(itemId) ~= "string" or itemId == "" then
		return
	end

	local item = ItemDatabase.GetById(itemId)
	if not item or item.equipSlot ~= slotName then
		return
	end
	upgradeLevel = ProgressionConfig.NormalizeUpgradeLevel(upgradeLevel)
	fusionRank = ProgressionConfig.NormalizeFusionRank(fusionRank)
	local auraPower = ProgressionConfig.GetAuraPower(upgradeLevel, fusionRank)

	local template = ItemModels:FindFirstChild(item.modelName or item.id)
	local bodyPart = findBodyPart(character, slotName)
	if not template or not template:IsA("Model") or not template.PrimaryPart or not bodyPart then
		return
	end

	local model = template:Clone()
	model.Name = slotName .. "Visual"
	model:SetAttribute("EquippedItemId", item.id)
	model:SetAttribute("UpgradeLevel", upgradeLevel)
	model:SetAttribute("FusionRank", fusionRank)
	model:SetAttribute("AuraPowerScale", auraPower)
	model.Parent = container
	if item.characterScale then
		pcall(function()
			model:ScaleTo(item.characterScale)
		end)
	end
	prepareClone(model)

	local offset = attachmentOffset(item, bodyPart, slotName)
	model:PivotTo(bodyPart.CFrame * offset)

	local characterWeld = Instance.new("WeldConstraint")
	characterWeld.Name = "CharacterWeld"
	characterWeld.Part0 = bodyPart
	characterWeld.Part1 = model.PrimaryPart
	characterWeld.Parent = model.PrimaryPart

	if slotName == "Weapon" then
		createWeaponEffects(model, item, auraPower)
	end
	createPlayerAura(character, item, slotName, upgradeLevel, fusionRank)
end

local function refreshPlayer(player)
	refreshQueued[player] = nil
	local character = player.Character
	if not character or not character.Parent then
		return
	end

	clearPlayerAuras(character)

	local container = character:FindFirstChild("EquippedItemVisuals")
	if not container then
		container = Instance.new("Folder")
		container.Name = "EquippedItemVisuals"
		container.Parent = character
	else
		container:ClearAllChildren()
	end

	attachItem(
		character,
		container,
		player:GetAttribute("EquippedWeaponId"),
		"Weapon",
		player:GetAttribute("EquippedWeaponUpgradeLevel"),
		player:GetAttribute("EquippedWeaponFusionRank")
	)
	attachItem(
		character,
		container,
		player:GetAttribute("EquippedRelicId"),
		"Relic",
		player:GetAttribute("EquippedRelicUpgradeLevel"),
		player:GetAttribute("EquippedRelicFusionRank")
	)
end

local function scheduleRefresh(player, delaySeconds)
	if refreshQueued[player] then
		return
	end
	refreshQueued[player] = true
	task.delay(delaySeconds or 0, function()
		if player.Parent then
			refreshPlayer(player)
		else
			refreshQueued[player] = nil
		end
	end)
end

local function connectPlayer(player)
	if playerConnections[player] then
		return
	end

	local connections = {}
	table.insert(connections, player:GetAttributeChangedSignal("EquippedWeaponId"):Connect(function()
		scheduleRefresh(player)
	end))
	table.insert(connections, player:GetAttributeChangedSignal("EquippedRelicId"):Connect(function()
		scheduleRefresh(player)
	end))
	for _, attributeName in ipairs({
		"EquippedWeaponUpgradeLevel",
		"EquippedWeaponFusionRank",
		"EquippedRelicUpgradeLevel",
		"EquippedRelicFusionRank",
	}) do
		table.insert(connections, player:GetAttributeChangedSignal(attributeName):Connect(function()
			scheduleRefresh(player)
		end))
	end
	table.insert(connections, player.CharacterAdded:Connect(function(character)
		character:WaitForChild("HumanoidRootPart", 5)
		scheduleRefresh(player, 0.15)
	end))
	playerConnections[player] = connections

	if player.Character then
		scheduleRefresh(player, 0.15)
	end
end

Players.PlayerAdded:Connect(connectPlayer)
Players.PlayerRemoving:Connect(function(player)
	refreshQueued[player] = nil
	local connections = playerConnections[player]
	if connections then
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
	end
	playerConnections[player] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
	connectPlayer(player)
end
