-- Run in Studio after the World I environment has been built.
local world = workspace:WaitForChild("World1_FracturedGrove")
local forge = world.Interactives.WorldForge
local core, platform = forge.ForgeCore, forge.ForgePlatform
assert(world:GetAttribute("HubPathVersion") == 1, "Hub layout has not been applied")
assert(math.abs(core.Position.X - platform.Position.X) < 0.01, "Forge is off-center on X")
assert(math.abs(core.Position.Z - platform.Position.Z) < 0.01, "Forge is off-center on Z")
assert((Vector2.new(core.Position.X, core.Position.Z) - Vector2.new(-47, 10)).Magnitude < 0.01, "Forge moved back inside the shrine")
assert(typeof(core:GetAttribute("ApproachPosition")) == "Vector3", "Missing forge approach")
for index = 0, 4 do
	assert(not world.Ground:FindFirstChild("PathStone" .. index), "Old path still leads into the shrine")
end

local pathfinding = game:GetService("PathfindingService")
local checks = {
	{ "Spawn to Chronicle", Vector3.new(0, 4, 14), Vector3.new(0, 2, 0) },
	{ "Chronicle to Forge", Vector3.new(0, 4, 0), Vector3.new(-47, 2, 18) },
	{ "Forge to Shop", Vector3.new(-47, 4, 18), Vector3.new(36, 2, 10) },
	{ "Forge to Camps", Vector3.new(-47, 4, 18), Vector3.new(10.6, 2, -42) },
	{ "Shop to Camps", Vector3.new(36, 4, 10), Vector3.new(10.6, 2, -42) },
}
local results = {}
for _, check in checks do
	local path = pathfinding:CreatePath({ AgentRadius = 2.5, AgentHeight = 6, AgentCanJump = false, WaypointSpacing = 6 })
	local ok, err = pcall(function() path:ComputeAsync(check[2], check[3]) end)
	local success = ok and path.Status == Enum.PathStatus.Success
	local count = #path:GetWaypoints()
	path:Destroy()
	assert(success, check[1] .. " is blocked: " .. tostring(err))
	table.insert(results, { route = check[1], waypoints = count, passed = true })
end
return results
