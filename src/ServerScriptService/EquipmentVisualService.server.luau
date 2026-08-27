local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ItemDatabase = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ItemDatabase"))
local ProgressionConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("ProgressionConfig"))
local ItemModelFactory = require(script.Parent:WaitForChild("ItemModelFactory"))
local ItemModels = ReplicatedStorage:FindFirstChild("ItemModels")
if not ItemModels then
	ItemModels = Instance.new("Folder")
	ItemModels.Name = "ItemModels"
	ItemModels.Parent = ReplicatedStorage
end
ItemModelFactory.Ensure(ItemModels)
local CreatorAuraLibrary = require(script.Parent:WaitForChild("CreatorAuraLibrary"))

local playerConnections = {}
local refreshQueued = {}

local function findBodyPart(character, slotName, item)
	if slotName == "Weapon" then
		if item and item.weaponClass == "Bow" then
			return character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
		end
		return character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	end
	return character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
end

local function attachmentOffset(item, bodyPart, slotName)
	if slotName == "Weapon" then
		if bodyPart.Name == "RightHand" or bodyPart.Name == "LeftHand" then
			return item.r15Offset or CFrame.new(0, -0.45, 0)
		end
		return item.r6Offset or CFrame.new(0, -1, 0)
	end
	return item.relicOffset or CFrame.new(0.8, 0.1, 0)
end

local function prepareClone(model, item)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.CastShadow = true
			descendant.Massless = true
			if item and item.weaponClass == "Bow"
				and (descendant.Name == "AstralArrow"
					or descendant.Name == "StarTip"
					or string.find(descendant.Name, "ArrowFletching", 1, true)) then
				descendant.Transparency = 1
			end
		end
	end
end

local function createWeaponEffects(model, item, auraPower)
	local profile = item.vfx
	if not profile then
		return
	end
	local isMinimalCommon = item.rarity == "Common"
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
	aura.LightEmission = isMinimalCommon and 0.25 or (profile.style == "HeavyArc" and 0.45 or 0.9)
	aura.LightInfluence = 0
	aura.Rate = (profile.idleRate or 3) * effectScale * (isMinimalCommon and 0.18 or 1)
	aura.Lifetime = isMinimalCommon and NumberRange.new(0.25, 0.45)
		or (profile.style == "HeavyArc" and NumberRange.new(0.35, 0.7) or NumberRange.new(0.22, 0.5))
	aura.Speed = isMinimalCommon and NumberRange.new(0.1, 0.35)
		or (profile.style == "HeavyArc" and NumberRange.new(0.2, 0.65) or NumberRange.new(0.45, 1.25))
	aura.Drag = 2
	aura.SpreadAngle = Vector2.new(35, 35)
	aura.Rotation = NumberRange.new(0, 360)
	aura.RotSpeed = NumberRange.new(-90, 90)
	local weaponAuraSizeScale = sizeScale * (isMinimalCommon and 0.5 or 1)
	aura.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, (profile.style == "HeavyArc" and 0.14 or 0.09) * weaponAuraSizeScale),
		NumberSequenceKeypoint.new(0.55, (profile.style == "HeavyArc" and 0.25 or 0.16) * weaponAuraSizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	aura.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, isMinimalCommon and 0.62 or 0.2),
		NumberSequenceKeypoint.new(0.75, isMinimalCommon and 0.8 or 0.48),
		NumberSequenceKeypoint.new(1, 1),
	})
	aura.Parent = auraAttachment

	local light = Instance.new("PointLight")
	light.Name = "WeaponAuraLight"
	light.Color = profile.primaryColor
	light.Brightness = (isMinimalCommon and 0.22 or 2.4) * effectScale
	light.Range = isMinimalCommon and 3
		or (profile.style == "HeavyArc" and 5 or 6) * (1 + (effectScale - 1) * 0.25)
	light.Shadows = false
	light.Parent = auraPart

	model:SetAttribute("VfxStyle", profile.style)
	task.defer(function()
		if not model.Parent then return end
		local burstScale = isMinimalCommon and 0.18 or 1
		aura:Emit(math.max(1, math.floor((profile.equipBurst or 16) * effectScale * burstScale)))
		TweenService:Create(light, TweenInfo.new(0.65, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Brightness = (isMinimalCommon and 0.05 or (profile.style == "HeavyArc" and 0.3 or 0.45)) * effectScale,
		}):Play()
	end)
end

-- Audited particle layers adapted from the Creator Store models "Rage Aura Swirls"
-- (asset 134846360920322) and "Void Mystic Aura" (asset 112393978848066).
-- Only ParticleEmitter textures/configuration are used; no Store scripts are copied.
local CREATOR_STORE_AURA_TEXTURES = {
	bodyCloud = "rbxassetid://833874434",
	animatedFlame = "rbxassetid://16523686751",
	animatedSwirl = "rbxassetid://15011471927",
}

-- Audited particles from the Creator Store model "aura hyper aura hyperwave
-- hyper aura vibe v2" (asset 127731367221661). Its bundled scripts and UI are excluded.
local VOID_NEEDLE_HYPER_TEXTURES = {
	spectrum = "rbxassetid://1053548563",
	backdrop = "rbxassetid://530839385",
	wave = "rbxassetid://250186345",
	glyph = "rbxassetid://243043091",
	spark = "rbxassetid://9591714216",
	groundGlow = "rbxassetid://9591714714",
}

local RARITY_AURA_SCALE = {
	Common = { tier = 1, cloudRate = 0, flameRate = 0, swirlRate = 0, size = 0.5, speed = 0.7, light = 0.2, burst = 0.3, visibility = 0, fillBoost = 0 },
	Uncommon = { tier = 2, cloudRate = 4.5, flameRate = 0.65, swirlRate = 0, size = 0.94, speed = 0.96, light = 0.96, burst = 1, visibility = 0.035, fillBoost = 0.004 },
	Rare = { tier = 3, cloudRate = 7, flameRate = 1.1, swirlRate = 0.18, size = 1.04, speed = 1.03, light = 1.16, burst = 1.25, visibility = 0.07, fillBoost = 0.007 },
	Epic = { tier = 4, cloudRate = 10, flameRate = 1.8, swirlRate = 0.5, size = 1.14, speed = 1.1, light = 1.38, burst = 1.5, visibility = 0.105, fillBoost = 0.011 },
	Legendary = { tier = 5, cloudRate = 14, flameRate = 2.8, swirlRate = 1.05, size = 1.25, speed = 1.17, light = 1.65, burst = 1.85, visibility = 0.145, fillBoost = 0.016 },
	Mythic = { tier = 6, cloudRate = 18, flameRate = 4.2, swirlRate = 2.2, size = 1.38, speed = 1.25, light = 2, burst = 2.2, visibility = 0.19, fillBoost = 0.022 },
}

local BODY_AURA_PART_NAMES = {
	{ "Head" },
	{ "UpperTorso", "Torso" },
	{ "LowerTorso" },
	{ "LeftUpperArm", "Left Arm" },
	{ "RightUpperArm", "Right Arm" },
	{ "LeftUpperLeg", "Left Leg" },
	{ "RightUpperLeg", "Right Leg" },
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

local function collectBodyAuraParts(character)
	local parts = {}
	for _, candidateNames in ipairs(BODY_AURA_PART_NAMES) do
		for _, partName in ipairs(candidateNames) do
			local part = character:FindFirstChild(partName)
			if part and part:IsA("BasePart") then
				table.insert(parts, part)
				break
			end
		end
	end
	return parts
end

local function createBodyAuraParticles(
	character,
	profile,
	slotName,
	safeStyle,
	rarityScale,
	effectScale,
	sizeScale,
	speedScale
)
	local result = { clouds = {}, flames = {} }
	local rateScale = slotName == "Weapon" and 1 or 0.72
	local slotSizeScale = slotName == "Weapon" and 1 or 0.9
	local colors = ColorSequence.new({
		ColorSequenceKeypoint.new(0, profile.primaryColor),
		ColorSequenceKeypoint.new(0.55, profile.secondaryColor),
		ColorSequenceKeypoint.new(1, profile.primaryColor),
	})

	for index, bodyPart in ipairs(collectBodyAuraParts(character)) do
		local isTorso = bodyPart.Name == "UpperTorso"
			or bodyPart.Name == "LowerTorso"
			or bodyPart.Name == "Torso"
		local partScale = isTorso and 1.6 or 0.95
		local attachment = Instance.new("Attachment")
		attachment.Name = string.format("EquipmentAuraBody%s%s%02d", slotName, safeStyle, index)
		attachment:SetAttribute("EquipmentAuraRoot", true)
		attachment:SetAttribute("AuraSlot", slotName)
		attachment:SetAttribute("AuraStyle", profile.style)
		attachment.Parent = bodyPart

		local cloud = Instance.new("ParticleEmitter")
		cloud.Name = "AuraStoreCloud"
		cloud.Texture = CREATOR_STORE_AURA_TEXTURES.bodyCloud
		cloud.Color = colors
		cloud.LightEmission = slotName == "Weapon" and 0.9 or 0.72
		cloud.LightInfluence = 0
		cloud.Brightness = 2.6
		cloud.ZOffset = slotName == "Weapon" and 0.18 or 0.08
		cloud.Rate = rarityScale.cloudRate * rateScale * effectScale
		cloud.Lifetime = NumberRange.new(0.9, 1.18 + rarityScale.tier * 0.025)
		cloud.Speed = NumberRange.new(0)
		cloud.LockedToPart = true
		cloud.EmissionDirection = Enum.NormalId.Top
		cloud.Orientation = Enum.ParticleOrientation.FacingCamera
		cloud.Rotation = NumberRange.new(-180, 180)
		if slotName == "Weapon" then
			cloud.RotSpeed = NumberRange.new(95, 175)
		else
			cloud.RotSpeed = NumberRange.new(-155, -85)
		end
		local cloudSize = partScale * rarityScale.size * sizeScale * slotSizeScale
		cloud.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, cloudSize * 0.5),
			NumberSequenceKeypoint.new(0.16, cloudSize),
			NumberSequenceKeypoint.new(0.72, cloudSize * 0.82),
			NumberSequenceKeypoint.new(1, 0),
		})
		cloud.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.12, math.clamp(0.58 - rarityScale.visibility, 0.3, 0.58)),
			NumberSequenceKeypoint.new(0.7, math.clamp(0.68 - rarityScale.visibility * 0.65, 0.45, 0.68)),
			NumberSequenceKeypoint.new(1, 1),
		})
		cloud.Parent = attachment
		table.insert(result.clouds, cloud)

		local flame = Instance.new("ParticleEmitter")
		flame.Name = "AuraStoreFlame"
		flame.Texture = CREATOR_STORE_AURA_TEXTURES.animatedFlame
		flame.Color = ColorSequence.new(profile.secondaryColor, profile.primaryColor)
		flame.LightEmission = slotName == "Weapon" and 1 or 0.82
		flame.LightInfluence = 0
		flame.Brightness = 3.2
		flame.ZOffset = -0.15
		flame.Rate = rarityScale.flameRate * rateScale * effectScale
		flame.Lifetime = NumberRange.new(0.58, 0.82)
		flame.Speed = NumberRange.new(
			0.8 * rarityScale.speed * speedScale,
			2.4 * rarityScale.speed * speedScale
		)
		flame.Drag = 1.6
		flame.Acceleration = (profile.acceleration or Vector3.zero) * 0.12
			+ Vector3.new(0, 3.2 + rarityScale.tier * 0.35, 0)
		flame.EmissionDirection = Enum.NormalId.Top
		flame.SpreadAngle = Vector2.new(180, 180)
		flame.Orientation = Enum.ParticleOrientation.FacingCamera
		flame.Rotation = NumberRange.new(-180, 180)
		flame.RotSpeed = NumberRange.new(-70, 70)
		flame.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
		flame.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		flame.FlipbookFramerate = NumberRange.new(24, 32)
		flame.FlipbookStartRandom = false
		local flameSize = partScale * 1.08 * rarityScale.size * sizeScale * slotSizeScale
		flame.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, flameSize * 0.34),
			NumberSequenceKeypoint.new(0.24, flameSize),
			NumberSequenceKeypoint.new(0.72, flameSize * 0.62),
			NumberSequenceKeypoint.new(1, 0),
		})
		flame.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, math.clamp(0.46 - rarityScale.visibility * 0.55, 0.3, 0.46)),
			NumberSequenceKeypoint.new(0.65, math.clamp(0.56 - rarityScale.visibility * 0.45, 0.38, 0.56)),
			NumberSequenceKeypoint.new(1, 1),
		})
		flame.Parent = attachment
		table.insert(result.flames, flame)
	end

	return result
end

local function markAuraVisual(instance, defaultEnabled)
	instance:SetAttribute("EquipmentAuraVisual", true)
	instance:SetAttribute("AuraDefaultEnabled", defaultEnabled ~= false)
end

local function createMinimalCommonAura(attachment, profile, slotName, effectScale, sizeScale)
	local motes = Instance.new("ParticleEmitter")
	motes.Name = "CommonAuraMotes"
	motes.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	motes.Color = ColorSequence.new(profile.primaryColor, profile.secondaryColor)
	motes.LightEmission = 0.3
	motes.LightInfluence = 0
	motes.Brightness = 0.65
	motes.Rate = (slotName == "Weapon" and 0.65 or 0.45) * effectScale
	motes.Lifetime = NumberRange.new(0.35, 0.65)
	motes.Speed = NumberRange.new(0.08, 0.3)
	motes.Drag = 2.5
	motes.Acceleration = Vector3.new(0, 0.25, 0)
	motes.SpreadAngle = Vector2.new(35, 35)
	motes.Rotation = NumberRange.new(0, 360)
	motes.RotSpeed = NumberRange.new(-35, 35)
	motes.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.28, 0.09 * sizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	motes.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.72),
		NumberSequenceKeypoint.new(0.3, 0.52),
		NumberSequenceKeypoint.new(1, 1),
	})
	markAuraVisual(motes, true)
	motes.Parent = attachment
	return motes
end

local function createHyperAuraPart(parent, rootPart, name, size, relativeCFrame, sizeScale)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size * (1 + (sizeScale - 1) * 0.4)
	part.CFrame = rootPart.CFrame * relativeCFrame
	part.Transparency = 1
	part.Anchored = false
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	part.Parent = parent

	local weld = Instance.new("WeldConstraint")
	weld.Name = "AuraWeld"
	weld.Part0 = rootPart
	weld.Part1 = part
	weld.Parent = part
	return part
end

local function createHyperEmitter(parent, name, texture, rate, effectScale)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Name = name
	emitter.Texture = texture
	emitter.Rate = rate * effectScale
	emitter.Enabled = true
	markAuraVisual(emitter, true)
	emitter.Parent = parent
	return emitter
end

local function createVoidNeedleHyperAura(character, rootPart, effectScale, sizeScale, lightScale)
	local auraRoot = Instance.new("Folder")
	auraRoot.Name = "VoidNeedleHyperAura"
	auraRoot:SetAttribute("EquipmentAuraRoot", true)
	auraRoot:SetAttribute("AuraSlot", "Weapon")
	auraRoot:SetAttribute("AuraStyle", "Hyperwave")
	auraRoot:SetAttribute("ItemId", "void_needle")
	auraRoot.Parent = character

	local housing = createHyperAuraPart(
		auraRoot,
		rootPart,
		"HyperHousing",
		Vector3.new(3.73, 5.52, 1.56),
		CFrame.identity,
		sizeScale
	)
	local strut = createHyperAuraPart(
		auraRoot,
		rootPart,
		"HyperStrut",
		Vector3.new(2, 2, 1),
		CFrame.new(-0.585, -0.56, 0.359) * CFrame.Angles(0, math.rad(90), 0),
		sizeScale
	)
	local ground = createHyperAuraPart(
		auraRoot,
		rootPart,
		"HyperGround",
		Vector3.new(4, 1, 4),
		CFrame.new(-0.278, -2.06, -0.625) * CFrame.Angles(0, math.rad(90), 0),
		sizeScale
	)

	local spectrumAttachment = Instance.new("Attachment")
	spectrumAttachment.Name = "SpectrumAttachment"
	spectrumAttachment.CFrame = CFrame.new(-0.007, -2.206, 0.287) * CFrame.Angles(0, math.rad(-30), 0)
	spectrumAttachment.Parent = housing

	local spectrum = createHyperEmitter(
		spectrumAttachment,
		"VoidHyperSpectrum",
		VOID_NEEDLE_HYPER_TEXTURES.spectrum,
		5,
		effectScale
	)
	spectrum.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(1, 0, 0)),
		ColorSequenceKeypoint.new(0.14, Color3.new(0.91, 0.67, 0.07)),
		ColorSequenceKeypoint.new(0.17, Color3.new(0.92, 0.74, 0.09)),
		ColorSequenceKeypoint.new(0.29, Color3.new(0.99, 1, 0.15)),
		ColorSequenceKeypoint.new(0.38, Color3.new(0.42, 0.92, 0.11)),
		ColorSequenceKeypoint.new(0.44, Color3.new(0.6, 0.87, 0.08)),
		ColorSequenceKeypoint.new(0.59, Color3.new(0.15, 0.52, 0.86)),
		ColorSequenceKeypoint.new(0.74, Color3.new(0.78, 0.12, 1)),
		ColorSequenceKeypoint.new(0.86, Color3.new(0.89, 0.13, 0.65)),
		ColorSequenceKeypoint.new(1, Color3.new(1, 0.04, 0.04)),
	})
	spectrum.Lifetime = NumberRange.new(4)
	spectrum.Speed = NumberRange.new(0)
	spectrum.Shape = Enum.ParticleEmitterShape.Box
	spectrum.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	spectrum.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	spectrum.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	spectrum.LockedToPart = true
	spectrum.Rotation = NumberRange.new(10)
	spectrum.RotSpeed = NumberRange.new(100)
	spectrum.LightEmission = 1
	spectrum.LightInfluence = 1
	spectrum.Size = NumberSequence.new(6 * sizeScale)
	spectrum.Transparency = NumberSequence.new(0)

	local backdrop = createHyperEmitter(
		strut,
		"VoidHyperBackdrop",
		VOID_NEEDLE_HYPER_TEXTURES.backdrop,
		60,
		effectScale
	)
	backdrop.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0, 1)),
		ColorSequenceKeypoint.new(0.17, Color3.new(0.03, 0.23, 0.05)),
		ColorSequenceKeypoint.new(0.25, Color3.new(0, 0, 0)),
		ColorSequenceKeypoint.new(0.49, Color3.new(0, 0, 0.24)),
		ColorSequenceKeypoint.new(0.77, Color3.new(0, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.new(0.81, 0, 0)),
	})
	backdrop.Lifetime = NumberRange.new(0.4)
	backdrop.Speed = NumberRange.new(12)
	backdrop.SpreadAngle = Vector2.new(5, 5)
	backdrop.Shape = Enum.ParticleEmitterShape.Box
	backdrop.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	backdrop.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	backdrop.Orientation = Enum.ParticleOrientation.FacingCamera
	backdrop.LockedToPart = true
	backdrop.LightEmission = 1
	backdrop.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.22, 4.62 * sizeScale),
		NumberSequenceKeypoint.new(0.45, 8.12 * sizeScale),
		NumberSequenceKeypoint.new(0.71, 5.56 * sizeScale),
		NumberSequenceKeypoint.new(0.89, 3.37 * sizeScale),
		NumberSequenceKeypoint.new(1, 0),
	})
	backdrop.Transparency = NumberSequence.new(0.9)

	local outerWave = createHyperEmitter(
		strut,
		"VoidHyperWaveOuter",
		VOID_NEEDLE_HYPER_TEXTURES.wave,
		50,
		effectScale
	)
	outerWave.Color = ColorSequence.new(Color3.new(0.16, 0.07, 0.33))
	outerWave.Lifetime = NumberRange.new(0.25)
	outerWave.Speed = NumberRange.new(20)
	outerWave.Shape = Enum.ParticleEmitterShape.Box
	outerWave.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	outerWave.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	outerWave.Orientation = Enum.ParticleOrientation.FacingCamera
	outerWave.LightEmission = 0.7
	outerWave.ZOffset = -0.3
	outerWave.Size = NumberSequence.new(6 * sizeScale)
	outerWave.Transparency = NumberSequence.new(0.3)

	local innerWave = createHyperEmitter(
		strut,
		"VoidHyperWaveInner",
		VOID_NEEDLE_HYPER_TEXTURES.wave,
		40,
		effectScale
	)
	innerWave.Color = ColorSequence.new(Color3.new(0, 0.64, 0.64), Color3.new(0.67, 0, 0))
	innerWave.Lifetime = NumberRange.new(0.22)
	innerWave.Speed = NumberRange.new(20)
	innerWave.Shape = Enum.ParticleEmitterShape.Box
	innerWave.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	innerWave.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	innerWave.Orientation = Enum.ParticleOrientation.FacingCamera
	innerWave.LightEmission = 1
	innerWave.ZOffset = -0.2
	innerWave.Size = NumberSequence.new(4 * sizeScale)
	innerWave.Transparency = NumberSequence.new(0.3)

	local glyph = createHyperEmitter(
		strut,
		"VoidHyperGlyph",
		VOID_NEEDLE_HYPER_TEXTURES.glyph,
		10,
		effectScale
	)
	glyph.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.new(0, 0.24, 0.74)),
		ColorSequenceKeypoint.new(0.16, Color3.new(0.33, 0, 0)),
		ColorSequenceKeypoint.new(0.4, Color3.new(0, 1, 1)),
		ColorSequenceKeypoint.new(0.57, Color3.new(1, 0, 0)),
		ColorSequenceKeypoint.new(0.81, Color3.new(0.3, 0.43, 0.06)),
		ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
	})
	glyph.Lifetime = NumberRange.new(1)
	glyph.Speed = NumberRange.new(4)
	glyph.SpreadAngle = Vector2.new(15, 30)
	glyph.Shape = Enum.ParticleEmitterShape.Box
	glyph.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	glyph.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	glyph.Orientation = Enum.ParticleOrientation.FacingCamera
	glyph.LockedToPart = true
	glyph.Rotation = NumberRange.new(360)
	glyph.RotSpeed = NumberRange.new(100)
	glyph.LightEmission = 1
	glyph.Size = NumberSequence.new(4.5 * sizeScale)
	glyph.Transparency = NumberSequence.new(0)

	local spark = createHyperEmitter(
		ground,
		"VoidHyperSpark",
		VOID_NEEDLE_HYPER_TEXTURES.spark,
		40,
		effectScale
	)
	spark.Color = ColorSequence.new(Color3.new(1, 1, 1))
	spark.Lifetime = NumberRange.new(2)
	spark.Speed = NumberRange.new(5)
	spark.SpreadAngle = Vector2.new(30, 30)
	spark.Shape = Enum.ParticleEmitterShape.Box
	spark.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	spark.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	spark.Orientation = Enum.ParticleOrientation.FacingCamera
	spark.RotSpeed = NumberRange.new(-360, 360)
	spark.ZOffset = -1
	spark.Brightness = 0.4
	spark.LightEmission = 1
	spark.LightInfluence = 0.1
	spark.Size = NumberSequence.new(0.15 * sizeScale)
	spark.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.24),
		NumberSequenceKeypoint.new(0.5, 0.49),
		NumberSequenceKeypoint.new(0.79, 0.73),
		NumberSequenceKeypoint.new(1, 1),
	})

	local groundAttachment = Instance.new("Attachment")
	groundAttachment.Name = "GroundAttachment"
	groundAttachment.Position = Vector3.new(0, -0.7, 0)
	groundAttachment.Parent = ground

	local groundGlow = createHyperEmitter(
		groundAttachment,
		"VoidHyperGroundGlow",
		VOID_NEEDLE_HYPER_TEXTURES.groundGlow,
		1,
		effectScale
	)
	groundGlow.Color = ColorSequence.new(Color3.new(1, 1, 1))
	groundGlow.Lifetime = NumberRange.new(1)
	groundGlow.Speed = NumberRange.new(1)
	groundGlow.Shape = Enum.ParticleEmitterShape.Box
	groundGlow.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
	groundGlow.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	groundGlow.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	groundGlow.LockedToPart = true
	groundGlow.RotSpeed = NumberRange.new(-240)
	groundGlow.Brightness = 10
	groundGlow.LightEmission = 1
	groundGlow.LightInfluence = 0.2
	groundGlow.Size = NumberSequence.new(10 * sizeScale)
	groundGlow.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.1, 0.74),
		NumberSequenceKeypoint.new(0.15, 0.51),
		NumberSequenceKeypoint.new(0.2, 0.24),
		NumberSequenceKeypoint.new(0.25, 0),
		NumberSequenceKeypoint.new(0.39, 0),
		NumberSequenceKeypoint.new(0.65, 0),
		NumberSequenceKeypoint.new(0.74, 0.25),
		NumberSequenceKeypoint.new(0.85, 0.51),
		NumberSequenceKeypoint.new(0.94, 0.76),
		NumberSequenceKeypoint.new(1, 1),
	})

	local hyperLight = Instance.new("PointLight")
	hyperLight.Name = "VoidHyperLight"
	hyperLight.Color = Color3.new(1, 1, 1)
	hyperLight.Brightness = 0.5 * lightScale
	hyperLight.Range = 12 * (1 + (sizeScale - 1) * 0.25)
	hyperLight.Shadows = true
	markAuraVisual(hyperLight, true)
	hyperLight.Parent = ground

	return {
		root = auraRoot,
		emitters = { spectrum, backdrop, outerWave, innerWave, glyph, spark, groundGlow },
	}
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
	local isMinimalCommonAura = rarity == "Common"
	local anchorPart = isMinimalCommonAura and slotName == "Weapon"
		and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
		or nil
	anchorPart = anchorPart
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild(profile.anchorPart or "")
		or character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
	if not anchorPart or not anchorPart:IsA("BasePart") then return end

	local safeStyle = string.gsub(profile.style or item.id, "%s+", "")
	local attachment = Instance.new("Attachment")
	attachment.Name = "EquipmentAura" .. slotName .. safeStyle
	attachment:SetAttribute("EquipmentAuraRoot", true)
	attachment:SetAttribute("AuraStyle", profile.style)
	attachment:SetAttribute("AuraSlot", slotName)
	attachment:SetAttribute("AuraRarity", rarity)
	attachment:SetAttribute("AuraTier", rarityScale.tier)
	attachment:SetAttribute("UpgradeLevel", upgradeLevel)
	attachment:SetAttribute("FusionRank", fusionRank)
	attachment:SetAttribute("AuraPowerScale", auraPower)
	attachment:SetAttribute("ItemId", item.id)
	attachment:SetAttribute("PrimaryColor", profile.primaryColor)
	attachment:SetAttribute("SecondaryColor", profile.secondaryColor)
	attachment.Parent = anchorPart

	local usesVoidNeedleHyperAura = not isMinimalCommonAura and slotName == "Weapon" and item.id == "void_needle"
	local usesCreatorStoreAura = not isMinimalCommonAura and CreatorAuraLibrary.Supports(item.id)
	local bodyAura = { clouds = {}, flames = {} }
	if not usesCreatorStoreAura and not isMinimalCommonAura then
		bodyAura = createBodyAuraParticles(
			character,
			profile,
			slotName,
			safeStyle,
			rarityScale,
			effectScale,
			sizeScale,
			speedScale
		)
	end
	local minimalEmitter = isMinimalCommonAura
		and createMinimalCommonAura(attachment, profile, slotName, effectScale, sizeScale)
		or nil

	local swirl = Instance.new("ParticleEmitter")
	swirl.Name = "AuraStoreSwirl"
	swirl.Texture = CREATOR_STORE_AURA_TEXTURES.animatedSwirl
	swirl.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, profile.primaryColor),
		ColorSequenceKeypoint.new(0.5, profile.secondaryColor),
		ColorSequenceKeypoint.new(1, profile.primaryColor),
	})
	swirl.Enabled = rarityScale.swirlRate > 0
		and not isMinimalCommonAura
		and not usesVoidNeedleHyperAura
		and not usesCreatorStoreAura
	swirl:SetAttribute("AuraDefaultEnabled", swirl.Enabled)
	swirl.LightEmission = slotName == "Weapon" and 0.88 or 0.68
	swirl.LightInfluence = 0
	swirl.Brightness = 3.6
	swirl.ZOffset = slotName == "Weapon" and -1.05 or -1.2
	swirl.Rate = (isMinimalCommonAura or usesVoidNeedleHyperAura or usesCreatorStoreAura)
		and 0
		or rarityScale.swirlRate * (slotName == "Weapon" and 1 or 0.58) * effectScale
	swirl.Lifetime = NumberRange.new(1.15, 1.32)
	swirl.Speed = NumberRange.new(0)
	swirl.LockedToPart = true
	swirl.Orientation = Enum.ParticleOrientation.FacingCamera
	swirl.Rotation = NumberRange.new(-180, 180)
	swirl.RotSpeed = slotName == "Weapon" and NumberRange.new(12, 28) or NumberRange.new(-24, -10)
	swirl.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
	swirl.FlipbookMode = Enum.ParticleFlipbookMode.Loop
	swirl.FlipbookFramerate = NumberRange.new(18, 24)
	swirl.FlipbookStartRandom = false
	local swirlSize = (slotName == "Weapon" and 5.1 or 4.55) * rarityScale.size * sizeScale
	swirl.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, swirlSize * 0.72),
		NumberSequenceKeypoint.new(0.16, swirlSize),
		NumberSequenceKeypoint.new(0.82, swirlSize * 0.88),
		NumberSequenceKeypoint.new(1, swirlSize * 0.42),
	})
	swirl.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, math.clamp(0.42 - rarityScale.visibility * 0.6, 0.26, 0.42)),
		NumberSequenceKeypoint.new(0.72, math.clamp(0.52 - rarityScale.visibility * 0.45, 0.36, 0.52)),
		NumberSequenceKeypoint.new(1, 1),
	})
	swirl.Parent = attachment

	local hyperAura = nil
	if usesVoidNeedleHyperAura then
		hyperAura = createVoidNeedleHyperAura(character, anchorPart, effectScale, sizeScale, lightScale)
	end
	local creatorStoreAura = nil
	if usesCreatorStoreAura then
		creatorStoreAura = CreatorAuraLibrary.Create(
			character,
			anchorPart,
			item,
			slotName,
			effectScale,
			sizeScale,
			lightScale
		)
	end

	local light = Instance.new("PointLight")
	light.Name = "AuraLight"
	light.Color = profile.primaryColor
	light.Brightness = isMinimalCommonAura and 0.12 * lightScale
		or math.max(1.1, (profile.lightBrightness or 0.2) * 6) * rarityScale.light * lightScale
	light.Range = isMinimalCommonAura and 3
		or (profile.lightRange or 6) * (1 + rarityScale.tier * 0.045) * (1 + (auraPower - 1) * 0.12)
	light.Shadows = false
	markAuraVisual(light, true)
	light.Parent = attachment

	if not isMinimalCommonAura then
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
	end

	character:SetAttribute(slotName .. "AuraStyle", profile.style)
	task.defer(function()
		if not attachment.Parent then return end
		local bodyBurst = math.max(
			2,
			math.floor((2 + rarityScale.tier * 0.75) * rarityScale.burst * effectScale)
		)
		for _, cloud in ipairs(bodyAura.clouds) do
			cloud:Emit(bodyBurst)
		end
		for _, flame in ipairs(bodyAura.flames) do
			flame:Emit(math.max(1, math.floor(bodyBurst * 0.55)))
		end
		if minimalEmitter then
			minimalEmitter:Emit(math.max(1, math.floor(2 * effectScale)))
		end
		if swirl.Enabled then
			swirl:Emit(math.max(1, math.floor(rarityScale.tier * 0.35 * effectScale)))
		end
		if hyperAura and hyperAura.root.Parent then
			for _, emitter in ipairs(hyperAura.emitters) do
				emitter:Emit(math.max(1, math.floor(math.min(emitter.Rate * 0.12, 8))))
			end
		end
		if creatorStoreAura and creatorStoreAura.root.Parent then
			for _, emitter in ipairs(creatorStoreAura.emitters) do
				emitter:Emit(math.max(1, math.floor(math.min(emitter.Rate * 0.16, 10))))
			end
		end
		TweenService:Create(light, TweenInfo.new(0.75, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Brightness = isMinimalCommonAura and 0.04 * lightScale
				or (profile.lightBrightness or 0.2) * rarityScale.light * lightScale,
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
	local bodyPart = findBodyPart(character, slotName, item)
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
	prepareClone(model, item)

	local offset = attachmentOffset(item, bodyPart, slotName)
	model:PivotTo(bodyPart.CFrame * offset)

	if slotName == "Weapon" then
		-- A Motor6D behaves like Roblox's native Tool grip and keeps the handle centered in the palm.
		local characterGrip = Instance.new("Motor6D")
		characterGrip.Name = item.weaponClass == "Bow" and "LeftGrip" or "RightGrip"
		characterGrip.Part0 = bodyPart
		characterGrip.Part1 = model.PrimaryPart
		characterGrip.C0 = offset
		characterGrip.C1 = CFrame.identity
		characterGrip.Parent = model.PrimaryPart
		model.PrimaryPart:SetAttribute("HeldInHand", true)
	else
		local characterWeld = Instance.new("WeldConstraint")
		characterWeld.Name = "CharacterWeld"
		characterWeld.Part0 = bodyPart
		characterWeld.Part1 = model.PrimaryPart
		characterWeld.Parent = model.PrimaryPart
	end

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
