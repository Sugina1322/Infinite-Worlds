local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local lastHealth = {}
local animating = setmetatable({}, {__mode = "k"})

local function findWorldlingNear(position)
	local npcs = workspace:FindFirstChild("NPCs")
	if not npcs then return end
	local best, bestDistance
	for _, model in ipairs(npcs:GetChildren()) do
		if model:IsA("Model") and string.find(string.lower(model.Name), "worldling", 1, true) then
			local core = model.PrimaryPart or model:FindFirstChild("Core") or model:FindFirstChildWhichIsA("BasePart")
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if core and humanoid and humanoid.Health > 0 then
				local distance = (core.Position - position).Magnitude
				if distance <= 18 and (not bestDistance or distance < bestDistance) then
					best, bestDistance = model, distance
				end
			end
		end
	end
	return best
end

local function makeSlash(origin, targetPosition, angle, delayTime)
	task.delay(delayTime, function()
		local direction = targetPosition - origin
		if direction.Magnitude < 0.1 then return end
		local slash = Instance.new("Part")
		slash.Name = "WorldlingAttackArc"
		slash.Anchored = true
		slash.CanCollide = false
		slash.CanQuery = false
		slash.CanTouch = false
		slash.CastShadow = false
		slash.Material = Enum.Material.Neon
		slash.Color = Color3.fromRGB(255, 74, 62)
		slash.Transparency = 0.1
		slash.Size = Vector3.new(0.12, 0.16, 3.8)
		slash.CFrame = CFrame.lookAt(origin, targetPosition) * CFrame.Angles(0, 0, angle)
		slash.Parent = workspace
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = slash
		TweenService:Create(slash, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			CFrame = slash.CFrame * CFrame.new(0, 0, -1.6) * CFrame.Angles(0, 0, math.rad(26)),
			Size = Vector3.new(0.04, 0.05, 6.2),
			Transparency = 1,
		}):Play()
		Debris:AddItem(slash, 0.28)
	end)
end

local function findMotor(model, pattern)
	for _, descendant in ipairs(model:GetDescendants()) do
		if descendant:IsA("Motor6D") and string.find(string.lower(descendant.Name), pattern, 1, true) then
			return descendant
		end
	end
end

local function animateWorldling(worldling, target)
	if animating[worldling] then return end
	local core = worldling.PrimaryPart or worldling:FindFirstChild("Core") or worldling:FindFirstChildWhichIsA("BasePart")
	local root = target and target:FindFirstChild("HumanoidRootPart")
	if not core or not root then return end
	animating[worldling] = true

	local originalSize = core.Size
	local originalColor = core.Color
	local leftMotor = findMotor(worldling, "left")
	local rightMotor = findMotor(worldling, "right")
	local leftBase = leftMotor and leftMotor.C0
	local rightBase = rightMotor and rightMotor.C0
	local windup = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local strike = TweenInfo.new(0.09, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local recover = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

	TweenService:Create(core, windup, {
		Size = Vector3.new(originalSize.X * 1.14, originalSize.Y * 0.86, originalSize.Z * 1.14),
		Color = Color3.fromRGB(255, 116, 86),
	}):Play()
	if leftMotor then TweenService:Create(leftMotor, windup, {C0 = leftBase * CFrame.Angles(0, 0, math.rad(-42))}):Play() end
	if rightMotor then TweenService:Create(rightMotor, windup, {C0 = rightBase * CFrame.Angles(0, 0, math.rad(42))}):Play() end
	task.wait(0.11)

	TweenService:Create(core, strike, {
		Size = Vector3.new(originalSize.X * 0.86, originalSize.Y * 1.18, originalSize.Z * 0.86),
		Color = Color3.fromRGB(255, 49, 49),
	}):Play()
	if leftMotor then TweenService:Create(leftMotor, strike, {C0 = leftBase * CFrame.Angles(math.rad(-18), 0, math.rad(58))}):Play() end
	if rightMotor then TweenService:Create(rightMotor, strike, {C0 = rightBase * CFrame.Angles(math.rad(-18), 0, math.rad(-58))}):Play() end

	local origin = core.Position + Vector3.new(0, math.max(0.6, core.Size.Y * 0.25), 0)
	makeSlash(origin, root.Position + Vector3.new(0, 1.2, 0), math.rad(42), 0)
	makeSlash(origin, root.Position + Vector3.new(0, 1.2, 0), math.rad(-42), 0.035)
	task.wait(0.09)

	TweenService:Create(core, recover, {Size = originalSize, Color = originalColor}):Play()
	if leftMotor then TweenService:Create(leftMotor, recover, {C0 = leftBase}):Play() end
	if rightMotor then TweenService:Create(rightMotor, recover, {C0 = rightBase}):Play() end
	task.wait(0.26)
	animating[worldling] = nil
end

local function hookCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 8)
	local root = character:WaitForChild("HumanoidRootPart", 8)
	if not humanoid or not root then return end
	lastHealth[humanoid] = humanoid.Health
	humanoid.HealthChanged:Connect(function(health)
		local previous = lastHealth[humanoid] or health
		lastHealth[humanoid] = health
		if health < previous and health > 0 then
			local worldling = findWorldlingNear(root.Position)
			if worldling then
				task.spawn(animateWorldling, worldling, character)
			end
		end
	end)
	humanoid.Destroying:Connect(function()
		lastHealth[humanoid] = nil
	end)
end

local function hookPlayer(player)
	player.CharacterAdded:Connect(hookCharacter)
	if player.Character then task.spawn(hookCharacter, player.Character) end
end

Players.PlayerAdded:Connect(hookPlayer)
for _, player in ipairs(Players:GetPlayers()) do hookPlayer(player) end
