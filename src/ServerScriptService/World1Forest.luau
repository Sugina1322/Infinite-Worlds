local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local HubLayout = require(script.Parent:WaitForChild("World1HubLayout"))

local Forest = {}

-- Clearings include the full combat arenas, not only their objective markers.
local clearings = {
	{ x = -32.4, z = -61.2, radius = 24 },
	{ x = 53.6, z = -86.2, radius = 27 },
	{ x = 10.6, z = -128.2, radius = 31 },
	{ x = 10.6, z = -186.2, radius = 43 },
	{ x = 10.6, z = -234.2, radius = 26 },
	{ x = 10.6, z = -294.2, radius = 30 },
}

local routes = {
	{ Vector2.new(10.6, -22), Vector2.new(10.6, -310), 9 },
	{ Vector2.new(10.6, -42), Vector2.new(-32.4, -61.2), 8 },
	{ Vector2.new(10.6, -68), Vector2.new(53.6, -86.2), 8 },
}

for _, clearing in HubLayout.Clearings do table.insert(clearings, clearing) end
for _, route in HubLayout.Routes do
	for index = 1, #route.points - 1 do
		table.insert(routes, { route.points[index], route.points[index + 1], 6 })
	end
end

local function isClear(x, z, margin)
	if math.abs(x) < 30 + margin and z > -26 - margin and z < 25 + margin then
		return false
	end
	for _, clearing in ipairs(clearings) do
		if Vector2.new(x - clearing.x, z - clearing.z).Magnitude < clearing.radius + margin then
			return false
		end
	end
	local point = Vector2.new(x, z)
	for _, route in ipairs(routes) do
		local delta = route[2] - route[1]
		local t = math.clamp((point - route[1]):Dot(delta) / delta:Dot(delta), 0, 1)
		if (point - (route[1] + delta * t)).Magnitude < route[3] + margin then
			return false
		end
	end
	return true
end

function Forest.Build(world, decor)
	if world.Name ~= "World1_FracturedGrove" then
		return false
	end
	local assets = ServerStorage:FindFirstChild("GroveForestAssets")
	for _, name in ipairs({ "OakTree", "Fern", "Grass", "MossRock" }) do
		if not assets or not assets:FindFirstChild(name) then
			warn("[World1Forest] Missing " .. name .. " template; keeping the existing scenery")
			return false
		end
	end

	local trees = decor:FindFirstChild("SunlitTrees")
	local foliage = decor:FindFirstChild("GroundFoliage")
	local rocks = decor:FindFirstChild("CliffsAndRocks")
	trees:ClearAllChildren()
	rocks:ClearAllChildren()
	for _, child in ipairs(foliage:GetChildren()) do
		if child.Name:match("^GroveShrub") then
			child:Destroy()
		end
	end
	local previous = decor:FindFirstChild("ShrineUndergrowth")
	if previous then
		previous:Destroy()
	end
	local undergrowth = Instance.new("Folder")
	undergrowth.Name = "ShrineUndergrowth"
	undergrowth.Parent = decor

	local backups = ServerStorage:FindFirstChild("World1VisualBackups") or Instance.new("Folder")
	backups.Name = "World1VisualBackups"
	backups.Parent = ServerStorage
	local legacy = backups:FindFirstChild("ForestLegacyTrees") or Instance.new("Folder")
	legacy.Name = "ForestLegacyTrees"
	legacy.Parent = backups
	for _, model in ipairs(world.Scenery:GetChildren()) do
		if model.Name:match("^InkPine%d+$") or model.Name:match("^DeadJadeTree%d+$") then
			model.Parent = legacy
		end
	end

	local surfaces = { world.Ground, Workspace.Terrain, decor.ValleyUnderlay }
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate then
		table.insert(surfaces, baseplate)
	end
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances = surfaces
	rayParams.RespectCanCollide = true
	local random = Random.new(481516)
	local counts = { OakTree = 0, Fern = 0, Grass = 0, MossRock = 0 }
	local treePositions = {}

	local function groundAt(x, z)
		local hit = Workspace:Raycast(Vector3.new(x, 100, z), Vector3.new(0, -140, 0), rayParams)
		if hit and hit.Normal.Y > 0.78 then
			return hit.Position.Y
		end
		return nil
	end

	local function place(name, parent, x, z, height, angle)
		local y = groundAt(x, z)
		if not y then
			return nil
		end
		local model = assets[name]:Clone()
		local _, size = model:GetBoundingBox()
		model:ScaleTo(model:GetScale() * height / size.Y)
		local bounds, scaledSize = model:GetBoundingBox()
		model:PivotTo(bounds)
		local embed = name == "OakTree" and 0.18 or name == "MossRock" and height * 0.45 or 0.05
		model:PivotTo(CFrame.new(x, y + scaledSize.Y * 0.5 - embed, z) * CFrame.Angles(0, math.rad(angle), 0))
		counts[name] += 1
		model.Name = name .. counts[name]
		model:SetAttribute("ForestAsset", name)
		model:SetAttribute("GroundHeight", y)
		for _, part in ipairs(model:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CanCollide = false
				part.CanTouch = false
				part.CanQuery = false
				part.CastShadow = name == "OakTree"
				if name == "Grass" then
					part.Color = Color3.fromRGB(91, 112, 57):Lerp(Color3.fromRGB(123, 138, 77), random:NextNumber())
				end
			end
		end
		model.Parent = parent
		return model
	end

	local function addTree(x, z, height)
		if not isClear(x, z, 7) then
			return
		end
		for _, position in ipairs(treePositions) do
			if (position - Vector2.new(x, z)).Magnitude < 20 then
				return
			end
		end
		if place("OakTree", trees, x, z, height, random:NextNumber(0, 360)) then
			table.insert(treePositions, Vector2.new(x, z))
		end
	end

	-- Larger guardians frame the shrine; staggered groves continue behind the camps.
	for _, tree in ipairs({
		{ -48, 28, 47 }, { -58, -12, 53 }, { -28, 55, 43 },
		{ 56, -24, 49 }, { 70, 24, 51 }, { 37, 53, 44 },
		{ -86, 43, 54 }, { 104, 48, 56 }, { -81, -40, 46 },
	}) do
		addTree(tree[1], tree[2], tree[3])
	end
	for row = 0, 10 do
		local z = -26 - row * 29
		for _, x in ipairs({ -115, -82, 108, 141 }) do
			addTree(x + random:NextNumber(-8, 8), z + random:NextNumber(-10, 10), random:NextNumber(34, 52))
		end
	end
	for _, point in ipairs({
		{ -47, -104 }, { 64, -132 }, { -49, -157 }, { 69, -191 },
		{ -49, -235 }, { 66, -255 }, { -27, -275 }, { -57, -305 }, { 78, -305 },
	}) do
		addTree(point[1], point[2], random:NextNumber(30, 40))
	end

	-- Each root bed has an irregular low edge, ferns, and a little exposed moss.
	for _, position in ipairs(treePositions) do
		for index = 1, 6 do
			local angle = random:NextNumber(0, math.pi * 2)
			local radius = random:NextNumber(3, 10)
			local x, z = position.X + math.cos(angle) * radius, position.Y + math.sin(angle) * radius
			if isClear(x, z, 3) then
				place(index <= 2 and "Fern" or "Grass", undergrowth, x, z,
					index <= 2 and random:NextNumber(1.8, 3.3) or random:NextNumber(0.7, 1.3),
					random:NextNumber(0, 360))
			end
		end
		place("MossRock", rocks, position.X + 3, position.Y - 2, random:NextNumber(0.35, 0.7), random:NextNumber(0, 360))
	end

	-- Jittered short tufts leave continuous walking lanes and readable arena floors.
	for x = -100, 128, 10 do
		for z = -306, 46, 10 do
			local px, pz = x + random:NextNumber(-3, 3), z + random:NextNumber(-3, 3)
			if isClear(px, pz, 4) and random:NextNumber() < 0.62 then
				place("Grass", undergrowth, px, pz, random:NextNumber(0.65, 1.3), random:NextNumber(0, 360))
			end
		end
	end
	for _, x in ipairs({ -27, -18, 18, 28 }) do
		for _, z in ipairs({ 33, 40, 48 }) do
			if isClear(x, z, 3) then
				place("Grass", undergrowth, x, z, 1.25, random:NextNumber(0, 360))
			end
		end
	end
	for z = -12, -235, -11 do
		for _, x in ipairs({ -58, -81 }) do
			if isClear(x, z, 3) then
				place("Fern", undergrowth, x, z, random:NextNumber(1.4, 2.4), random:NextNumber(0, 360))
			end
		end
	end
	for _, point in ipairs({
		{ -34, 12 }, { -34, -13 }, { -24, 31 }, { 22, 32 },
		{ 48, 12 }, { 42, -22 }, { -17, -31 }, { 32, -37 },
	}) do
		if isClear(point[1], point[2], 1) then
			place("Fern", undergrowth, point[1], point[2], 2.5, random:NextNumber(0, 360))
		end
	end

	for name, count in pairs(counts) do
		decor:SetAttribute(name .. "Count", count)
	end
	decor:SetAttribute("Style", "ChronicleMosswood")
	decor:SetAttribute("Version", 2)
	world:SetAttribute("EnvironmentStyle", "ChronicleMosswood")
	world:SetAttribute("EnvironmentVersion", 2)
	return true
end

return Forest
