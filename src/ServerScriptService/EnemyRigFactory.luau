local ServerStorage = game:GetService("ServerStorage")

local Factory = {}

function Factory.Create(config)
	local template = ServerStorage:WaitForChild("EnemyRigs"):WaitForChild("WorldlingR15")
	local model = template:Clone()
	model.Name = config.name or "Worldling"
	local visual = config.visual
	local bodyColor = visual.bodyColor:Lerp(Color3.fromRGB(122, 130, 113), 0.3)
	local armorColor = visual.armorColor:Lerp(Color3.fromRGB(148, 143, 120), 0.24)
	local coreColor = visual.coreColor
	local mossbound = config.campId == "Mossbound"
	local riftfang = config.campId == "Riftfang"
	local stonebark = config.campId == "Stonebark"
	local boss = config.isBoss == true
	local root = model.HumanoidRootPart
	root.PivotOffset = CFrame.identity
	model.PrimaryPart = root
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = true
	root.CanQuery = true
	root.CanTouch = false
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") and part ~= root then
			part.Color = part.Name:find("Torso") and armorColor or bodyColor
			part.Material = (mossbound or stonebark or boss) and Enum.Material.Wood or Enum.Material.Slate
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.Anchored = false
			part.Massless = true
		end
	end

	local function ornament(parent, name, size, offset, color, material, shape)
		local p = Instance.new(shape == "wedge" and "WedgePart" or "Part")
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.Massless = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		if shape == "ball" then p.Shape = Enum.PartType.Ball end
		p.CFrame = parent.CFrame * offset
		p.Parent = model
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = parent
		weld.Part1 = p
		weld.Parent = p
		return p
	end

	local head, torso = model.Head, model.UpperTorso
	local face = armorColor:Lerp(Color3.fromRGB(190, 194, 159), 0.45)
	ornament(head, "CarvedVisor", Vector3.new(0.94, 0.38, 0.22), CFrame.new(0, 0.02, -0.53), face, Enum.Material.Limestone)
	for _, side in ipairs({ -1, 1 }) do
		ornament(head, "Eye", Vector3.new(0.24, 0.075, 0.055), CFrame.new(side * 0.25, 0.06, -0.66), visual.eyeColor, Enum.Material.Neon)
		ornament(head, "CheekGuard", Vector3.new(0.29, 0.42, 0.24), CFrame.new(side * 0.39, -0.23, -0.47)
			* CFrame.Angles(0, math.rad(side * 18), math.rad(side * 13)), armorColor, Enum.Material.Slate, "wedge")
	end
	local core = ornament(torso, "RiftCore", Vector3.new(0.38, 0.52, 0.2), CFrame.new(0, 0.08, -0.66), coreColor, Enum.Material.Neon, "ball")
	local light = Instance.new("PointLight")
	light.Color = coreColor
	light.Brightness = 0.55
	light.Range = 7
	light.Parent = core
	for _, side in ipairs({ -1, 1 }) do
		local upperArm = model[side == -1 and "LeftUpperArm" or "RightUpperArm"]
		ornament(upperArm, "LayeredPauldron", Vector3.new(boss and 1.1 or 0.82, 0.58, 0.95),
			CFrame.new(side * 0.05, 0.34, 0) * CFrame.Angles(0, 0, math.rad(side * 12)), armorColor, Enum.Material.Slate, "ball")
		ornament(torso, "ChestRib", Vector3.new(0.73, 0.14, 0.15), CFrame.new(side * 0.53, 0.06, -0.63)
			* CFrame.Angles(0, 0, math.rad(side * 24)), face, Enum.Material.Limestone)
		ornament(model.LowerTorso, "Tasset", Vector3.new(0.66, 0.68, 0.12), CFrame.new(side * 0.47, -0.26, -0.55)
			* CFrame.Angles(math.rad(-7), 0, math.rad(side * -5)), armorColor:Lerp(Color3.new(), 0.18), Enum.Material.Fabric)
		if riftfang then
			for index = 1, 3 do
				ornament(upperArm, "RiftSpine", Vector3.new(0.18, 0.55 + index * 0.1, 0.2),
					CFrame.new(side * 0.31, 0.38, (index - 2) * 0.3) * CFrame.Angles(math.rad(12), 0, math.rad(-side * 20)),
					index == 2 and coreColor or visual.secondaryColor, index == 2 and Enum.Material.Neon or Enum.Material.Glass, "wedge")
			end
		end
	end

	if mossbound or stonebark or boss then
		for _, side in ipairs({ -1, 1 }) do
			for index = 1, boss and 3 or 2 do
				ornament(head, "BranchCrown", Vector3.new(0.17, 0.52, 0.2),
					CFrame.new(side * (0.42 + index * 0.16), 0.3 + index * 0.3, 0.02)
						* CFrame.Angles(math.rad(-10), 0, math.rad(-side * 28)),
					armorColor, Enum.Material.Wood, "wedge")
			end
		end
		local library = ServerStorage:FindFirstChild("GroveForestAssets")
		local fern = library and library:FindFirstChild("Fern")
		local source = fern and fern:FindFirstChildWhichIsA("MeshPart", true)
		if source then
			local leaves = source:Clone()
			leaves.Name = "ShoulderMoss"
			leaves.Size *= (boss and 1.25 or 0.85) / leaves.Size.Y
			local shoulder = model.LeftUpperArm
			leaves.CFrame = shoulder.CFrame * CFrame.new(0, 0.6, 0.12) * CFrame.Angles(0, 0, math.rad(20))
			leaves.Anchored = false
			leaves.Massless = true
			leaves.CanCollide = false
			leaves.CanTouch = false
			leaves.CanQuery = false
			leaves.Parent = model
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1 = shoulder, leaves
			weld.Parent = leaves
		end
	end
	local humanoid = model.Humanoid
	humanoid.MaxHealth = config.maxHealth
	humanoid.Health = config.maxHealth
	humanoid.AutoRotate = false
	humanoid.BreakJointsOnDeath = false
	humanoid.AutomaticScalingEnabled = false
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	model:SetAttribute("EnemyRig", "R15Guardian")
	model:SetAttribute("VisualVersion", 5)
	return model
end

return Factory
