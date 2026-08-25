local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local SCAN_INTERVAL = 0.4
local MAX_RENDER_DISTANCE = 220

-- Persistent signatures layer over replicated particles so every equipped item reads at a glance.
local STYLE_CONFIG = {
	["Ashen Resolve"] = {
		count = 2, radius = 1.45, height = -1.55, speed = 0.72,
		size = 0.16, bob = 0.22, trail = 0.24, motion = "LowOrbit",
	},
	["Prismatic Flow"] = {
		count = 3, radius = 1.35, height = 0.05, speed = 1.35,
		size = 0.14, bob = 0.5, trail = 0.18, motion = "CrystalHelix", block = true,
	},
	["Null Veil"] = {
		count = 2, radius = 1.5, height = -0.5, speed = 0.88,
		size = 0.18, bob = 0.32, trail = 0.28, motion = "CounterOrbit",
	},
	["Verdant Ward"] = {
		count = 3, radius = 1.2, height = 0.05, speed = 0.52,
		size = 0.14, bob = 0.46, trail = 0.22, motion = "WardOrbit",
	},
	["Ember Crown"] = {
		count = 3, radius = 1.25, height = -1.55, speed = 1.12,
		size = 0.14, bob = 0.7, trail = 0.16, motion = "RisingEmbers",
	},
	["Tempest Mantle"] = {
		count = 3, radius = 1.4, height = 0.62, speed = 2.05,
		size = 0.11, bob = 0.18, trail = 0.12, motion = "StormOrbit",
	},
}

local RARITY_CONFIG = {
	Common = { tier = 1, countBonus = 1, size = 1, trail = 1, light = 0.9, span = 4.2, radius = 0.96, visibility = 0 },
	Uncommon = { tier = 2, countBonus = 1, size = 1.05, trail = 1.06, light = 1, span = 4.45, radius = 1, visibility = 0.015 },
	Rare = { tier = 3, countBonus = 2, size = 1.12, trail = 1.15, light = 1.15, span = 4.75, radius = 1.03, visibility = 0.03 },
	Epic = { tier = 4, countBonus = 3, size = 1.18, trail = 1.26, light = 1.32, span = 5, radius = 1.06, visibility = 0.05 },
	Legendary = { tier = 5, countBonus = 4, size = 1.27, trail = 1.4, light = 1.55, span = 5.3, radius = 1.1, visibility = 0.07 },
	Mythic = { tier = 6, countBonus = 6, size = 1.38, trail = 1.58, light = 1.85, span = 5.6, radius = 1.14, visibility = 0.09 },
}

local oldRoot = Workspace:FindFirstChild("_LocalEquipmentAuraVisuals")
if oldRoot then
	oldRoot:Destroy()
end

local visualRoot = Instance.new("Folder")
visualRoot.Name = "_LocalEquipmentAuraVisuals"
visualRoot.Archivable = false
visualRoot.Parent = Workspace

local active = {}

local function destroyState(volume)
	local state = active[volume]
	if not state then return end
	if state.folder then
		state.folder:Destroy()
	end
	active[volume] = nil
end

local function createNode(parent, config, rarityConfig, progressionConfig, primaryColor, secondaryColor, slotName, index)
	local nodeSize = config.size * rarityConfig.size * progressionConfig.size
	local node = Instance.new("Part")
	node.Name = "AuraSignature" .. index
	node.Anchored = true
	node.CanCollide = false
	node.CanTouch = false
	node.CanQuery = false
	node.CastShadow = false
	node.Material = Enum.Material.Neon
	node.Color = index % 2 == 0 and secondaryColor or primaryColor
	node.Transparency = math.clamp((slotName == "Relic" and 0.2 or 0.1) - rarityConfig.visibility - progressionConfig.visibility, 0.025, 0.22)
	node.Shape = config.block and Enum.PartType.Block or Enum.PartType.Ball
	node.Size = config.block
		and Vector3.new(nodeSize * 0.72, nodeSize * 2.5, nodeSize * 0.72)
		or Vector3.one * nodeSize
	node.Parent = parent

	local top = Instance.new("Attachment")
	top.Position = Vector3.new(0, nodeSize * 0.48, 0)
	top.Parent = node

	local bottom = Instance.new("Attachment")
	bottom.Position = Vector3.new(0, -nodeSize * 0.48, 0)
	bottom.Parent = node

	local trail = Instance.new("Trail")
	trail.Name = "AuraTrail"
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Color = ColorSequence.new(primaryColor, secondaryColor)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.16),
		NumberSequenceKeypoint.new(0.55, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.WidthScale = NumberSequence.new({
		NumberSequenceKeypoint.new(0, (0.8 + rarityConfig.tier * 0.08) * progressionConfig.trail),
		NumberSequenceKeypoint.new(1, 0),
	})
	trail.Lifetime = config.trail * rarityConfig.trail * progressionConfig.trail
	trail.FaceCamera = true
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.MinLength = 0.015
	trail.Parent = node

	if index == 1 then
		local light = Instance.new("PointLight")
		light.Name = "SignatureLight"
		light.Color = primaryColor
		light.Brightness = (slotName == "Relic" and 0.28 or 0.4) * rarityConfig.light * progressionConfig.light
		light.Range = (slotName == "Relic" and 3 or 3.6) * (0.9 + rarityConfig.tier * 0.08) * progressionConfig.range
		light.Shadows = false
		light.Parent = node
	end

	return {
		part = node,
		trail = trail,
		baseTransparency = node.Transparency,
	}
end

local function createState(volume)
	local style = volume:GetAttribute("AuraStyle")
	local config = STYLE_CONFIG[style]
	if not config then return end

	local rarity = volume:GetAttribute("AuraRarity") or "Common"
	local rarityConfig = RARITY_CONFIG[rarity] or RARITY_CONFIG.Common
	local auraPower = math.clamp(tonumber(volume:GetAttribute("AuraPowerScale")) or 1, 1, 2.5)
	local progressionConfig = {
		size = 1 + (auraPower - 1) * 0.18,
		trail = 1 + (auraPower - 1) * 0.25,
		light = 1 + (auraPower - 1) * 0.35,
		range = 1 + (auraPower - 1) * 0.08,
		span = 1 + (auraPower - 1) * 0.08,
		radius = 1 + (auraPower - 1) * 0.06,
		visibility = (auraPower - 1) * 0.025,
	}
	local progressionNodeBonus = math.clamp(math.floor((auraPower - 1) * 2 + 0.5), 0, 3)
	local nodeCount = config.count + rarityConfig.countBonus + progressionNodeBonus
	local primaryColor = volume:GetAttribute("PrimaryColor")
	local secondaryColor = volume:GetAttribute("SecondaryColor")
	if typeof(primaryColor) ~= "Color3" then
		primaryColor = Color3.fromRGB(232, 185, 92)
	end
	if typeof(secondaryColor) ~= "Color3" then
		secondaryColor = primaryColor
	end

	local folder = Instance.new("Folder")
	folder.Name = tostring(volume:GetAttribute("AuraSlot") or "Equipment") .. string.gsub(style, "%s+", "")
	folder.Parent = visualRoot

	local nodes = {}
	for index = 1, nodeCount do
		nodes[index] = createNode(
			folder,
			config,
			rarityConfig,
			progressionConfig,
			primaryColor,
			secondaryColor,
			volume:GetAttribute("AuraSlot"),
			index
		)
	end

	active[volume] = {
		folder = folder,
		nodes = nodes,
		config = config,
		rarityConfig = rarityConfig,
		progressionConfig = progressionConfig,
		nodeCount = nodeCount,
		style = style,
		rarity = rarity,
		phase = math.random() * math.pi * 2,
	}
end

local function scanCharacters()
	local desired = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character then
			for _, child in ipairs(character:GetChildren()) do
				if child:IsA("BasePart") and child:GetAttribute("EquipmentAuraRoot") then
					desired[child] = true
					if not active[child] then
						createState(child)
					end
				end
			end
		end
	end

	for volume in pairs(active) do
		if not desired[volume] or not volume:IsDescendantOf(Workspace) then
			destroyState(volume)
		end
	end
end

local function localPosition(state, index, now)
	local config = state.config
	local rarityConfig = state.rarityConfig
	local progressionConfig = state.progressionConfig
	local phaseOffset = (index - 1) * (math.pi * 2 / state.nodeCount)
	local angle = now * config.speed + state.phase + phaseOffset
	local radius = config.radius * rarityConfig.radius * progressionConfig.radius
	local span = rarityConfig.span * progressionConfig.span
	local y = math.sin(angle * 0.72 + phaseOffset * 0.5) * span * 0.5

	if config.motion == "LowOrbit" then
		y = math.sin(now * 0.78 + phaseOffset) * span * 0.48
	elseif config.motion == "CounterOrbit" then
		local direction = index % 2 == 0 and -1 or 1
		angle = now * config.speed * direction + state.phase + phaseOffset
		y = math.sin(now * 0.92 + phaseOffset * 1.25) * span * 0.5
	elseif config.motion == "CrystalHelix" then
		y = math.sin(angle * 0.92 + phaseOffset * 0.7) * span * 0.5
	elseif config.motion == "WardOrbit" then
		y = math.sin(now * 0.64 + phaseOffset) * span * 0.47
	elseif config.motion == "RisingEmbers" then
		local rise = (now * config.speed * 0.3 + (index - 1) / state.nodeCount + state.phase / (math.pi * 2)) % 1
		angle = now * config.speed * 0.72 + state.phase + phaseOffset
		radius *= 0.82 + (1 - rise) * 0.2
		y = -span * 0.52 + rise * span * 1.04
	elseif config.motion == "StormOrbit" then
		radius += math.sin(now * 15 + index * 5.1) * 0.13
		y = math.sin(now * 2.45 + phaseOffset) * span * 0.48
	end

	radius *= 1 + math.sin(now * 1.8 + index * 1.7) * 0.06
	return Vector3.new(
		math.cos(angle) * radius,
		y,
		math.sin(angle) * radius * 0.82
	)
end

local function updateState(volume, state, now, camera)
	local visible = volume.Parent ~= nil
	if visible and camera then
		visible = (camera.CFrame.Position - volume.Position).Magnitude <= MAX_RENDER_DISTANCE
	end

	local center = volume.CFrame.Position
	for index, nodeState in ipairs(state.nodes) do
		local node = nodeState.part
		local worldPosition = volume.CFrame:PointToWorldSpace(localPosition(state, index, now))
		if state.config.block then
			node.CFrame = CFrame.lookAt(worldPosition, center, volume.CFrame.UpVector)
				* CFrame.Angles(0, 0, now * 0.85 + index)
		else
			node.CFrame = CFrame.new(worldPosition)
		end
		node.Transparency = visible and nodeState.baseTransparency or 1
		nodeState.trail.Enabled = visible
	end
end

scanCharacters()
local nextScanAt = 0

RunService.RenderStepped:Connect(function()
	local now = time()
	if now >= nextScanAt then
		nextScanAt = now + SCAN_INTERVAL
		scanCharacters()
	end

	local camera = Workspace.CurrentCamera
	for volume, state in pairs(active) do
		if volume.Parent then
			updateState(volume, state, now, camera)
		end
	end
end)
