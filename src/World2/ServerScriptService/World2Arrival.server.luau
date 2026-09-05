local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

if game.PlaceId ~= 119175518903136 then return end

local world = Workspace:WaitForChild("World2_ShatteredReach")
local spawn = world:WaitForChild("Interactives"):WaitForChild("World2Spawn")
assert(spawn:IsA("SpawnLocation"), "World II arrival requires its plaza SpawnLocation")

local legacySpawn = Workspace:FindFirstChild("World2Spawn")
if legacySpawn and legacySpawn:IsA("SpawnLocation") and legacySpawn ~= spawn then
	legacySpawn.Enabled = false
	legacySpawn.CanCollide = false
	legacySpawn.Transparency = 1
end

spawn.Enabled = true
spawn.Neutral = true
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Duration = 0

-- Keep the spawn just above the authored plaza, facing the refuge, rather than below terrain.
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { spawn, legacySpawn }
params.RespectCanCollide = true
local hit = Workspace:Raycast(spawn.Position + Vector3.new(0, 20, 0), Vector3.new(0, -80, 0), params)
if hit then
	local position = hit.Position + Vector3.new(0, spawn.Size.Y * 0.5 + 0.05, 0)
	spawn.CFrame = CFrame.lookAt(position, position + Vector3.new(0, 0, -1))
end

local function onPlayer(player)
	player.RespawnLocation = spawn
	local function onCharacter(character)
		local root = character:WaitForChild("HumanoidRootPart", 10)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not root or not humanoid or player.Character ~= character then return end
		local height = spawn.Size.Y * 0.5 + humanoid.HipHeight + root.Size.Y * 0.5 + 0.1
		character:PivotTo(spawn.CFrame + Vector3.new(0, height, 0))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter, player.Character) end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do task.spawn(onPlayer, player) end
