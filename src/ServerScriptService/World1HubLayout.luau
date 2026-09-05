local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Hub = {}
Hub.ForgeCenter = Vector2.new(-47, 10)
Hub.Clearings = {
	{ x = -47, z = 10, radius = 16 },
	{ x = 36, z = 2, radius = 13 },
}
Hub.Routes = {
	{ name = "Arrival", points = { Vector2.new(0, 48), Vector2.new(0, 25) } },
	{ name = "WestWalk", points = { Vector2.new(0, 34), Vector2.new(-34, 34), Vector2.new(-34, -34), Vector2.new(10.6, -42) } },
	{ name = "ForgeApproach", points = { Vector2.new(-34, 24), Vector2.new(-47, 24), Vector2.new(-47, 18) } },
	{ name = "EastWalk", points = { Vector2.new(0, 34), Vector2.new(42, 34), Vector2.new(48, 22), Vector2.new(48, -32), Vector2.new(10.6, -42) } },
	{ name = "ShopApproach", points = { Vector2.new(48, 14), Vector2.new(36, 14), Vector2.new(36, 10) } },
}

function Hub.Apply(world, decor)
	if not world:GetAttribute("HasCustomChronicleSanctuary") then return false end
	local forge = world.Interactives:FindFirstChild("WorldForge")
	local platform = forge and forge:FindFirstChild("ForgePlatform", true)
	local core = forge and forge:FindFirstChild("ForgeCore", true)
	if not platform or not core then return false end
	local parameters = RaycastParams.new()
	parameters.FilterType = Enum.RaycastFilterType.Include
	parameters.FilterDescendantsInstances = { world.Ground, Workspace.Terrain, decor.ValleyUnderlay }
	parameters.RespectCanCollide = true
	local function groundAt(point)
		local hit = Workspace:Raycast(Vector3.new(point.X, 30, point.Y), Vector3.new(0, -60, 0), parameters)
		return hit and hit.Position.Y or 1.097286
	end

	local center = Hub.ForgeCenter
	local destination = Vector3.new(center.X, groundAt(center) + 0.06, center.Y)
	forge:PivotTo(CFrame.new(destination - platform.Position) * forge:GetPivot())
	core:SetAttribute("ApproachPosition", Vector3.new(center.X, groundAt(center) + 0.5, 18))
	forge:SetAttribute("HubPlacementVersion", 1)
	local tablet = world.Interactives.WorldChronicle:FindFirstChild("ChronicleTablet", true)
	if tablet then tablet:SetAttribute("ApproachPosition", Vector3.new(0, 2, 0)) end
	local shop = world.Interactives:FindFirstChild("WorldMerchantShop")
	local shopTarget = shop and shop:FindFirstChild("ShopFocusTarget", true)
	if shopTarget then shopTarget:SetAttribute("ApproachPosition", Vector3.new(36, groundAt(Vector2.new(36, 10)) + 0.5, 10)) end

	local backups = ServerStorage:FindFirstChild("World1VisualBackups") or Instance.new("Folder")
	backups.Name = "World1VisualBackups"
	backups.Parent = ServerStorage
	local legacy = backups:FindFirstChild("PreShrineHubPaths") or Instance.new("Folder")
	legacy.Name = "PreShrineHubPaths"
	legacy.Parent = backups
	local stoneTemplate = world.Ground:FindFirstChild("PathStone5")
	-- These stones led to the old forge through the imported shrine's roots.
	for index = 0, 4 do
		local stone = world.Ground:FindFirstChild("PathStone" .. index)
		if stone then stone.Parent = legacy end
	end
	local old = decor:FindFirstChild("HubPaths")
	if old then old:Destroy() end
	local paths = Instance.new("Folder")
	paths.Name = "HubPaths"
	paths.Parent = decor
	local placed = {}
	for _, route in Hub.Routes do
		local folder = Instance.new("Folder")
		folder.Name = route.name
		folder.Parent = paths
		for index = 1, #route.points - 1 do
			local start, finish = route.points[index], route.points[index + 1]
			local delta = finish - start
			local count = math.max(1, math.ceil(delta.Magnitude / 5.8))
			for step = 0, count do
				local point = start:Lerp(finish, step / count)
				local overlaps = false
				for _, previous in placed do
					if (point - previous).Magnitude < 3.8 then overlaps = true break end
				end
				if overlaps then continue end
				local stone = stoneTemplate and stoneTemplate:Clone() or Instance.new("Part")
				stone:ClearAllChildren()
				stone.Name = "HubPathStone" .. (#placed + 1)
				stone.Size = Vector3.new(7.2, 0.16, 4.5)
				local position = Vector3.new(point.X, groundAt(point) + 0.08, point.Y)
				stone.CFrame = CFrame.lookAt(position, position + Vector3.new(delta.X, 0, delta.Y))
				stone.Material = Enum.Material.Limestone
				stone.Color = Color3.fromRGB(106, 111, 92)
				stone.Anchored = true
				stone.CanCollide = false
				stone.CanQuery = false
				stone.CanTouch = false
				stone.Parent = folder
				table.insert(placed, point)
			end
		end
	end

	local waystones = world.Wayfinding:FindFirstChild("TutorialWaystones")
	local placements = { Vector2.new(-27, 31), Vector2.new(27, 31), Vector2.new(-40, 25), Vector2.new(42, 22), Vector2.new(-28, -31), Vector2.new(42, -25) }
	for index, point in placements do
		local model = waystones and waystones:FindFirstChild("InitiationWaystone" .. index)
		local base = model and model:FindFirstChild("CarvedBase", true)
		if base then
			local position = Vector3.new(point.X, groundAt(point) + base.Size.Y / 2, point.Y)
			model:PivotTo(CFrame.new(position - base.Position) * model:GetPivot())
		end
	end
	local lanterns = decor:FindFirstChild("PathLanterns")
	for index, point in { Vector2.new(-26, 38), Vector2.new(27, -33) } do
		local lantern = lanterns and lanterns:FindFirstChild("WayLantern" .. index)
		if lantern then
			local pivot = lantern:GetPivot()
			lantern:PivotTo(CFrame.new(point.X, pivot.Position.Y, point.Y) * pivot.Rotation)
		end
	end
	world:SetAttribute("HubPathVersion", 1)
	return true
end

return Hub
