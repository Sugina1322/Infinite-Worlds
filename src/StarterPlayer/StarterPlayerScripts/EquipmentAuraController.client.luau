local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer

local SCAN_INTERVAL = 0.4
local MAX_RENDER_DISTANCE = 220

-- These are the audited Creator Store visual layers replicated by the server.
-- This controller only handles visibility; it does not generate the aura itself.
local REPLICATED_AURA_NAMES = {
	WeaponAura = true,
	WeaponAuraLight = true,
	AuraStoreCloud = true,
	AuraStoreFlame = true,
	AuraStoreSwirl = true,
	AuraLight = true,
}

local oldGeometry = Workspace:FindFirstChild("_LocalEquipmentAuraVisuals")
if oldGeometry then
	oldGeometry:Destroy()
end

local function equipmentAurasEnabled()
	return localPlayer:GetAttribute("IWSettingEquipmentAurasEnabled") ~= false
end

local function characterIsNearCamera(character)
	local camera = Workspace.CurrentCamera
	local root = character:FindFirstChild("HumanoidRootPart")
	if not camera or not root then
		return true
	end
	return (camera.CFrame.Position - root.Position).Magnitude <= MAX_RENDER_DISTANCE
end

local function applyAuraVisibility(instance, visible)
	local isAuraVisual = instance:GetAttribute("EquipmentAuraVisual") == true
		or REPLICATED_AURA_NAMES[instance.Name]
		or (instance:IsA("Highlight") and string.find(instance.Name, "EquipmentAura", 1, true) == 1)
	if not isAuraVisual then return end
	if instance:IsA("ParticleEmitter")
		or instance:IsA("Beam")
		or instance:IsA("Trail")
		or instance:IsA("Light")
		or instance:IsA("Highlight")
	then
		instance.Enabled = visible and instance:GetAttribute("AuraDefaultEnabled") ~= false
	end
end

local function syncReplicatedAuras()
	local settingEnabled = equipmentAurasEnabled()
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character then
			local visible = settingEnabled and characterIsNearCamera(character)
			for _, descendant in ipairs(character:GetDescendants()) do
				applyAuraVisibility(descendant, visible)
			end
		end
	end
end

Workspace.DescendantAdded:Connect(function(instance)
	if not equipmentAurasEnabled() then
		applyAuraVisibility(instance, false)
	end
end)

localPlayer:GetAttributeChangedSignal("IWSettingEquipmentAurasEnabled"):Connect(syncReplicatedAuras)

syncReplicatedAuras()
local elapsed = 0
RunService.Heartbeat:Connect(function(deltaTime)
	elapsed += deltaTime
	if elapsed < SCAN_INTERVAL then return end
	elapsed = 0
	syncReplicatedAuras()
end)
