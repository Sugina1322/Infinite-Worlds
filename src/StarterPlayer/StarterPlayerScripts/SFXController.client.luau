local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local modules = ReplicatedStorage:WaitForChild("Modules")
local ItemDatabase = require(modules:WaitForChild("ItemDatabase"))
local SFXLibrary = require(modules:WaitForChild("SFXLibrary"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local clientSignals = ReplicatedStorage:WaitForChild("ClientSignals")

local CombatStateUpdated = remotes:WaitForChild("CombatStateUpdated")
local LootDropped = remotes:WaitForChild("LootDropped")
local WeaponAttackBroadcast = remotes:WaitForChild("WeaponAttackBroadcast")
local WorldInteraction = remotes:WaitForChild("WorldInteraction")
local CombatAttackAnimation = clientSignals:WaitForChild("CombatAttackAnimation")
local PlaySFX = clientSignals:WaitForChild("PlaySFX")

local random = Random.new()
local activeCount = 0
local lastPlayedAt = {}
local cleanupBySound = setmetatable({}, { __mode = "k" })
local boundButtons = setmetatable({}, { __mode = "k" })
local bowDrawSound = nil
local characterDeathConnection = nil

local function getOrCreateEffectsGroup()
	local current = SoundService:FindFirstChild(SFXLibrary.SoundGroupName)
	if current and current:IsA("SoundGroup") then
		return current
	end

	local group = Instance.new("SoundGroup")
	group.Name = SFXLibrary.SoundGroupName
	group.Parent = SoundService
	return group
end

local effectsGroup = getOrCreateEffectsGroup()

local emitterFolder = Workspace:FindFirstChild("_IWClientSFXEmitters")
if not emitterFolder then
	emitterFolder = Instance.new("Folder")
	emitterFolder.Name = "_IWClientSFXEmitters"
	emitterFolder.Parent = Workspace
end

local function characterRoot(character)
	return character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
end

local function makeEmitter(position)
	local emitter = Instance.new("Part")
	emitter.Name = "SFXEmitter"
	emitter.Size = Vector3.new(0.1, 0.1, 0.1)
	emitter.Transparency = 1
	emitter.Anchored = true
	emitter.CanCollide = false
	emitter.CanQuery = false
	emitter.CanTouch = false
	emitter.Position = position
	emitter.Parent = emitterFolder
	return emitter
end

local function resolveParent(options)
	local requested = options and options.parent
	if typeof(requested) == "Instance" and requested.Parent then
		if requested:IsA("BasePart") or requested:IsA("Attachment") then
			return requested, nil, true
		elseif requested:IsA("Model") then
			local root = characterRoot(requested)
			if root then
				return root, nil, true
			end
		end
	end

	local position = options and options.position
	if typeof(position) == "Vector3" then
		local emitter = makeEmitter(position)
		return emitter, emitter, true
	end

	return SoundService, nil, false
end

local function cleanSound(sound)
	local cleanup = cleanupBySound[sound]
	if cleanup then
		cleanup()
	elseif sound and sound.Parent then
		sound:Destroy()
	end
end

local function playCue(cueName, options)
	local cue = SFXLibrary.Cues[cueName]
	if not cue or activeCount >= SFXLibrary.MaxConcurrent then
		return nil
	end

	options = type(options) == "table" and options or {}
	local cooldownKey = tostring(options.cooldownKey or cueName)
	local now = os.clock()
	if now - (lastPlayedAt[cooldownKey] or -math.huge) < (cue.cooldown or 0) then
		return nil
	end
	lastPlayedAt[cooldownKey] = now

	local parent, disposableParent, isSpatial = resolveParent(options)
	local sound = Instance.new("Sound")
	sound.Name = "IW_" .. cueName
	sound.SoundId = cue.soundId
	sound.Volume = math.clamp(
		(cue.volume or 0.25)
			* (SFXLibrary.OutputGain or 1)
			* (tonumber(options.volumeScale) or 1),
		0,
		2
	)
	local baseSpeed = tonumber(options.playbackSpeed)
		or cue.playbackSpeed
		or random:NextNumber(cue.speedMin or 1, cue.speedMax or cue.speedMin or 1)
	sound.PlaybackSpeed = math.clamp(baseSpeed * (tonumber(options.playbackSpeedScale) or 1), 0.5, 2)
	sound.SoundGroup = effectsGroup
	sound:SetAttribute("IWAudioCategory", "Effects")
	if isSpatial then
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = cue.minDistance or 5
		sound.RollOffMaxDistance = cue.maxDistance or 85
		sound.EmitterSize = cue.emitterSize or 2.5
	end
	sound.Parent = parent

	local cleaned = false
	local function cleanup()
		if cleaned then return end
		cleaned = true
		cleanupBySound[sound] = nil
		activeCount = math.max(0, activeCount - 1)
		if disposableParent and disposableParent.Parent then
			disposableParent:Destroy()
		elseif sound.Parent then
			sound:Destroy()
		end
	end

	cleanupBySound[sound] = cleanup
	activeCount += 1
	sound.Ended:Once(cleanup)
	task.delay(cue.lifetime or 7, cleanup)
	sound:Play()
	return sound
end

local function copyOptions(options)
	local result = {}
	for key, value in pairs(type(options) == "table" and options or {}) do
		result[key] = value
	end
	return result
end

local function playEvent(eventName, options)
	local sequence = SFXLibrary.Sequences[eventName]
	if not sequence then
		return playCue(eventName, options)
	end

	local baseKey = tostring((options and options.cooldownKey) or eventName)
	for index, layer in ipairs(sequence) do
		local layerData = layer
		local function playLayer()
			local layerOptions = copyOptions(options)
			layerOptions.cooldownKey = baseKey .. ":" .. tostring(index) .. ":" .. layerData.cue
			layerOptions.volumeScale = (tonumber(layerOptions.volumeScale) or 1) * (layerData.volumeScale or 1)
			if layerData.playbackSpeed then
				layerOptions.playbackSpeed = layerData.playbackSpeed
			end
			if layerData.playbackSpeedScale then
				layerOptions.playbackSpeedScale = (tonumber(layerOptions.playbackSpeedScale) or 1)
					* layerData.playbackSpeedScale
			end
			playCue(layerData.cue, layerOptions)
		end

		if (layerData.delay or 0) > 0 then
			task.delay(layerData.delay, playLayer)
		else
			playLayer()
		end
	end
	return nil
end

local function guiButtonIsVisible(button)
	if not button.Active then return false end
	local ancestor = button
	while ancestor and ancestor ~= playerGui do
		if ancestor:IsA("GuiObject") and not ancestor.Visible then
			return false
		elseif ancestor:IsA("LayerCollector") and not ancestor.Enabled then
			return false
		end
		ancestor = ancestor.Parent
	end
	return ancestor == playerGui
end

local function buttonSelectCue(button)
	local name = string.lower(button.Name)
	if string.find(name, "close", 1, true)
		or string.find(name, "back", 1, true)
		or string.find(name, "cancel", 1, true)
		or string.find(name, "dismiss", 1, true) then
		return "UIBack"
	end
	return "UISelect"
end

local function bindButton(button)
	if boundButtons[button] or button:GetAttribute("DisableSFX") == true then return end
	boundButtons[button] = true
	local lastPointerPressAt = -math.huge
	local function playHover()
		if guiButtonIsVisible(button) then
			playCue("UIHover")
		end
	end
	local function playSelection()
		if button.Parent then
			playCue(buttonSelectCue(button))
		end
	end
	button.MouseEnter:Connect(playHover)
	button.SelectionGained:Connect(playHover)
	button.MouseButton1Down:Connect(function()
		if guiButtonIsVisible(button) then
			lastPointerPressAt = os.clock()
			playSelection()
		end
	end)
	button.Activated:Connect(function()
		-- Activated covers keyboard/gamepad; pointer input already sounded on button-down.
		if os.clock() - lastPointerPressAt > 0.16 then
			playSelection()
		end
	end)
end

for _, descendant in ipairs(playerGui:GetDescendants()) do
	if descendant:IsA("GuiButton") then
		bindButton(descendant)
	end
end
playerGui.DescendantAdded:Connect(function(descendant)
	if descendant:IsA("GuiButton") then
		bindButton(descendant)
	end
end)

local function equippedWeapon()
	return ItemDatabase.GetById(player:GetAttribute("EquippedWeaponId"))
end

local function stopBowDraw()
	if bowDrawSound then
		cleanSound(bowDrawSound)
		bowDrawSound = nil
	end
end

local function syncBowDraw()
	if player:GetAttribute("LocalBowCharging") == true then
		local item = equippedWeapon()
		if item and item.weaponClass == "Bow" and not bowDrawSound then
			bowDrawSound = playCue("BowDraw", {
				parent = characterRoot(player.Character),
				cooldownKey = "LocalBowDraw",
			})
		end
	else
		stopBowDraw()
	end
end

player:GetAttributeChangedSignal("LocalBowCharging"):Connect(syncBowDraw)
local function bindCharacterSounds(character)
	stopBowDraw()
	if characterDeathConnection then
		characterDeathConnection:Disconnect()
		characterDeathConnection = nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
	if humanoid then
		characterDeathConnection = humanoid.Died:Connect(function()
			playEvent("PlayerDefeat", {
				parent = characterRoot(character),
				cooldownKey = "LocalPlayerDefeat",
			})
		end)
	end
end

if player.Character then
	task.spawn(bindCharacterSounds, player.Character)
end
player.CharacterAdded:Connect(bindCharacterSounds)

CombatAttackAnimation.Event:Connect(function(comboStage, chargeAlpha)
	local item = equippedWeapon()
	local weaponClass = item and item.weaponClass
	if weaponClass == "Bow" then
		stopBowDraw()
	end
	local stage = tonumber(comboStage) or 1
	playEvent(SFXLibrary.GetWeaponAttackEvent(weaponClass), {
		parent = characterRoot(player.Character),
		cooldownKey = "LocalWeaponSwing",
		volumeScale = stage >= 3 and 1.16 or (0.98 + (tonumber(chargeAlpha) or 0) * 0.2),
	})
	if stage >= 3 and weaponClass ~= "Bow" then
		playEvent("FinisherSwingTail", {
			parent = characterRoot(player.Character),
			cooldownKey = "LocalWeaponFinisher",
			volumeScale = weaponClass == "Greatblade" and 1.15 or 0.82,
		})
	end
end)

WeaponAttackBroadcast.OnClientEvent:Connect(function(actor, itemId, comboStage, attackData)
	if actor == player or typeof(actor) ~= "Instance" or not actor:IsA("Player") then return end
	local item = ItemDatabase.GetById(itemId or actor:GetAttribute("EquippedWeaponId"))
	local weaponClass = item and item.weaponClass
	local stage = tonumber(comboStage) or 1
	playEvent(SFXLibrary.GetWeaponAttackEvent(weaponClass), {
		parent = characterRoot(actor.Character),
		cooldownKey = "RemoteWeaponSwing:" .. tostring(actor.UserId),
		volumeScale = stage >= 3 and 1.12
			or (type(attackData) == "table" and 0.96 + (tonumber(attackData.chargeAlpha) or 0) * 0.18 or 0.96),
	})
	if stage >= 3 and weaponClass ~= "Bow" then
		playEvent("FinisherSwingTail", {
			parent = characterRoot(actor.Character),
			cooldownKey = "RemoteWeaponFinisher:" .. tostring(actor.UserId),
			volumeScale = weaponClass == "Greatblade" and 1.08 or 0.78,
		})
	end
end)

CombatStateUpdated.OnClientEvent:Connect(function(state)
	if type(state) ~= "table" then return end
	local enemyDamage = tonumber(state.enemyDamage) or 0
	if enemyDamage > 0 then
		local enemyName = string.lower(tostring(state.enemyName or ""))
		local isBoss = string.find(enemyName, "warden", 1, true) ~= nil
		playEvent(isBoss and "BossStrike" or "CreatureStrike", {
			position = state.enemyPosition,
			cooldownKey = "EnemyAttack:" .. tostring(state.enemyName),
		})
		playEvent("PlayerDamaged", {
			parent = characterRoot(player.Character),
			cooldownKey = "LocalPlayerDamaged",
			volumeScale = isBoss and 1.16 or 1,
		})
		return
	end

	if state.hitConfirmed == true then
		local item = equippedWeapon()
		local weaponClass = item and item.weaponClass
		local hitEvent = SFXLibrary.GetWeaponImpactEvent(weaponClass, state.finisher == true)
		playEvent(hitEvent, {
			position = state.enemyPosition,
			cooldownKey = "ConfirmedHit:" .. tostring(state.comboStage or 1),
			volumeScale = state.projectile == true and (0.94 + (tonumber(state.chargeAlpha) or 0) * 0.16) or 1,
		})
		if tonumber(state.health) and state.health <= 0 then
			local enemyName = string.lower(tostring(state.enemyName or ""))
			if not string.find(enemyName, "warden", 1, true) then
				task.delay(0.06, function()
					playEvent("EnemyDefeat", {
						position = state.enemyPosition,
						cooldownKey = "EnemyDefeat:" .. tostring(state.enemyName),
					})
				end)
			end
		end
	end
end)

LootDropped.OnClientEvent:Connect(function(drop)
	if type(drop) ~= "table" then return end
	playEvent(SFXLibrary.GetLootEvent(drop.rarity), {
		cooldownKey = "Loot:" .. tostring(drop.itemId or drop.rarity),
	})
	if (tonumber(drop.luckGained) or 0) > 0 and drop.rarity ~= "Mythic" and drop.rarity ~= "Secret" then
		task.delay(0.18, function()
			playCue("MagicSparkle", {
				volumeScale = 0.28,
				playbackSpeed = 1.12,
				cooldownKey = "LuckGain",
			})
		end)
	end
end)

WorldInteraction.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" then return end
	if payload.kind == "Milestone" then
		local title = string.upper(tostring(payload.title or ""))
		local eventName = "Milestone"
		if string.find(title, "WARDEN AWAKENS", 1, true) then
			eventName = "BossAwaken"
		elseif string.find(title, "WARDEN FALLEN", 1, true) then
			eventName = "BossDefeat"
		elseif string.find(title, "CAMP BROKEN", 1, true) then
			eventName = "CampCleared"
		elseif string.find(title, "PATH MASTERED", 1, true)
			or string.find(title, "WORLD I COMPLETE", 1, true) then
			eventName = "PortalComplete"
		end
		playEvent(eventName, { cooldownKey = "Milestone:" .. title })
	elseif payload.kind == "Tutorial" or payload.kind == "Story" or payload.kind == "Message" then
		playCue("PanelOpen", { cooldownKey = "ChronicleOpen" })
	elseif payload.kind == "OpenShop" then
		playEvent("ShopOpen", {
			cooldownKey = "ShopOpen",
		})
	end
end)

for _, signalName in ipairs({ "OpenInventory", "OpenShop", "OpenSettings" }) do
	local signal = clientSignals:WaitForChild(signalName)
	if signal:IsA("BindableEvent") then
		signal.Event:Connect(function()
			playCue("PanelOpen", { cooldownKey = "PanelOpen" })
		end)
	end
end

PlaySFX.Event:Connect(function(eventName, options)
	if type(eventName) == "string" then
		playEvent(eventName, options)
	end
end)

local previousWeaponId = player:GetAttribute("EquippedWeaponId")
local previousRelicId = player:GetAttribute("EquippedRelicId")
local function bindEquipmentSound(attributeName, previousValue)
	player:GetAttributeChangedSignal(attributeName):Connect(function()
		local currentValue = player:GetAttribute(attributeName)
		if currentValue == previousValue.value then return end
		previousValue.value = currentValue
		if player:GetAttribute("PlayerDataLoaded") == true and player:GetAttribute("IWGameplayStarted") == true then
			if currentValue then
				playEvent(attributeName == "EquippedRelicId" and "EquipRelic" or "EquipWeapon", {
					parent = characterRoot(player.Character),
					cooldownKey = "EquipmentChanged:" .. attributeName,
				})
			else
				playCue("UIBack", { cooldownKey = "EquipmentChanged:" .. attributeName })
			end
		end
	end)
end

bindEquipmentSound("EquippedWeaponId", { value = previousWeaponId })
bindEquipmentSound("EquippedRelicId", { value = previousRelicId })

player:GetAttributeChangedSignal("BowReloading"):Connect(function()
	if player:GetAttribute("BowReloading") == true and player:GetAttribute("IWGameplayStarted") == true then
		playEvent("BowReload", {
			parent = characterRoot(player.Character),
			cooldownKey = "LocalBowReload",
		})
	end
end)

player:GetAttributeChangedSignal("IWGameplayStarted"):Connect(function()
	if player:GetAttribute("IWGameplayStarted") == true then
		playEvent("WorldEnter", { cooldownKey = "WorldEnter", volumeScale = 0.82 })
	end
end)
