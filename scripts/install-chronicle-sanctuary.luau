-- Edit-mode installer. Geometry and PBR maps come from the user's original FBX.
local RunService = game:GetService("RunService")
assert(not RunService:IsRunning(), "Install the Chronicle in Edit mode")
assert(game.PlaceId == 96282570062874, "This shrine belongs to World I")

local world = workspace:WaitForChild("World1_FracturedGrove")
local storage = game:GetService("ServerStorage")
local backups = storage:FindFirstChild("World1VisualBackups") or Instance.new("Folder")
backups.Name = "World1VisualBackups"
backups.Parent = storage
local version = "OriginalFBX_20260905"
local current = world.Scenery:FindFirstChild("ChronicleSanctuary")
if current and current:GetAttribute("SourceVersion") == version then
    return "Chronicle copy is already installed"
end

local shrine = workspace:FindFirstChild("Chronicle_Roblox_Optimized")
local specs = {
    {"ChronicleSanctuary_1", 135969863495225, Vector3.new(24.011532, 37.387405, 47.843906), Vector3.new(-17.202257, 19.812527, -0.143172)},
    {"ChronicleSanctuary_2", 136069603234791, Vector3.new(30.492195, 42.043774, 48.754616), Vector3.new(2.998282, 22.119175, 0)},
    {"ChronicleSanctuary_3", 93768312086432, Vector3.new(18.320356, 36.498226, 47.524956), Vector3.new(20.047844, 19.381161, -0.309194)},
    {"ChronicleCube", 91676444845967, Vector3.new(7.595942, 7.335309, 8.212668), Vector3.new(0, 7.957381, -12.378632)},
}

if not shrine then
    shrine = Instance.new("Model")
    local ok, err = pcall(function()
        for _, spec in specs do
            local part = game:GetService("AssetService"):CreateMeshPartAsync(
                Content.fromUri("rbxassetid://" .. spec[2]),
                {CollisionFidelity = Enum.CollisionFidelity.PreciseConvexDecomposition}
            )
            part.Name = spec[1]
            local surface = Instance.new("SurfaceAppearance")
            surface.ColorMap = "rbxassetid://106364557821496"
            surface.NormalMap = "rbxassetid://80901429855478"
            surface.RoughnessMap = "rbxassetid://139301236019147"
            surface.MetalnessMap = "rbxassetid://100138133347266"
            surface.Parent = part
            part.Parent = shrine
        end
    end)
    if not ok then
        shrine:Destroy()
        error("Could not load the Chronicle meshes; existing shrine kept: " .. tostring(err))
    end
end

for _, spec in specs do
    local part = assert(shrine:FindFirstChild(spec[1]), "Missing imported mesh " .. spec[1])
    part.Size = spec[3]
    part.CFrame = CFrame.new(spec[4]) * CFrame.Angles(0, math.pi, 0)
    part.PivotOffset = CFrame.identity
    part.Anchored = true
    part.CanCollide = spec[1] ~= "ChronicleCube"
    part.CanQuery = spec[1] ~= "ChronicleCube"
    part.CanTouch = false
    part.CastShadow = true
end
shrine.WorldPivot = CFrame.new(0, 1.097286, 0)

local oldChronicle = world.Interactives:WaitForChild("WorldChronicle")
local oldTablet = assert(oldChronicle:FindFirstChild("ChronicleTablet", true))
local oldPrompt = assert(oldChronicle:FindFirstChild("WorldChroniclePrompt", true))
local motion = assert(oldChronicle:FindFirstChild("ChronicleAmbientMotion")):Clone()
local chronicle = Instance.new("Model")
chronicle.Name = "WorldChronicle"
local cube = Instance.new("Model")
cube.Name = "ChronicleCube"
cube.Parent = chronicle
local tablet = shrine.ChronicleCube
tablet.Name = "ChronicleTablet"
tablet.Parent = cube
cube.PrimaryPart = tablet
local prompt = oldPrompt:Clone()
prompt.RequiresLineOfSight = false
prompt.MaxActivationDistance = 13
prompt.Parent = tablet
for _, name in {"ChronicleLight", "ChronicleMotes"} do
    local effect = oldTablet:FindFirstChild(name)
    if effect then effect:Clone().Parent = tablet end
end
local light = tablet:FindFirstChild("ChronicleLight")
if light then light.Color = Color3.fromRGB(255, 224, 143); light.Range = 18 end
motion.Parent = chronicle

local function lantern(name, position)
    local attachment = Instance.new("Attachment")
    attachment.Name = name
    attachment.Position = shrine.ChronicleSanctuary_2.CFrame:PointToObjectSpace(position)
    attachment.Parent = shrine.ChronicleSanctuary_2
    local glow = Instance.new("PointLight")
    glow.Name = "WarmLanternGlow"
    glow.Color = Color3.fromRGB(255, 216, 139)
    glow.Range = 16
    glow.Brightness = 1.5
    glow.Shadows = true
    glow.Parent = attachment
end
lantern("EntryLanternLeft", Vector3.new(-15, 6.5, 18))
lantern("EntryLanternRight", Vector3.new(15, 6.5, 18))
lantern("InnerLanternLeft", Vector3.new(-9, 7, -8))
lantern("InnerLanternRight", Vector3.new(9, 7, -8))

-- Preserve complete originals before switching the live hierarchy.
local archive = Instance.new("Folder")
archive.Name = "BeforeOriginalFBX_" .. os.time()
archive.Parent = backups
if current then current.Parent = archive end
oldChronicle.Parent = archive
shrine.Name = "ChronicleSanctuary"
shrine:SetAttribute("SourceVersion", version)
shrine:SetAttribute("SourceFile", "d321ef9088ed288fd09e710cca509275.fbx")
shrine:SetAttribute("CenteredAt", Vector3.new(0, 1.097286, 0))
shrine.Parent = world.Scenery
chronicle.Parent = world.Interactives
world:SetAttribute("HasCustomChronicleSanctuary", true)
world:SetAttribute("ChronicleSpawnPosition", Vector3.new(0, 1.65, 14))
local dais = world.Ground:FindFirstChild("SpawnDais")
if dais then
    dais.Transparency = 1
    dais.CanCollide = false
    dais.CanQuery = false
end
local decor = world:FindFirstChild("ModernRPGEnvironment")
local landmarks = decor and decor:FindFirstChild("Landmarks")
local grayArch = landmarks and landmarks:FindFirstChild("InitiateArch")
if grayArch then grayArch.Parent = archive end
local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
if spawn then spawn.CFrame = CFrame.new(0, 1.65, 14) end
return "Original shrine installed at X/Z 0; cube centered; previous shrine archived"
