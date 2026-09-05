local Config = {}

Config.IdleAnimation = "rbxassetid://507766666"
Config.WalkAnimation = "rbxassetid://507777826"
Config.FadeTime = 0.22

function Config.Attack(enemyId, serial)
	local slam = enemyId == "GroveWarden" and serial % 3 == 0
	local quick = enemyId == "RiftfangWorldling"
	return {
		variant = slam and "Slam" or (serial % 2 == 0 and "Left" or "Right"),
		windup = slam and 0.5 or (quick and 0.25 or 0.34),
		hitTime = slam and 0.68 or (quick and 0.36 or 0.47),
		duration = slam and 1.25 or (quick and 0.84 or 1.02),
	}
end

local function angle(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end

local function poses(variant)
	if variant == "Slam" then
		return {
			Root = CFrame.new(0, -0.12, 0), Waist = angle(-14), Neck = angle(10),
			RightShoulder = angle(155, 0, 12), LeftShoulder = angle(155, 0, -12),
			RightElbow = angle(50), LeftElbow = angle(50),
			RightHip = angle(16), LeftHip = angle(16), RightKnee = angle(-28), LeftKnee = angle(-28),
		}, {
			Root = CFrame.new(0, -0.22, -0.3), Waist = angle(26), Neck = angle(-12),
			RightShoulder = angle(62, 0, 8), LeftShoulder = angle(62, 0, -8),
			RightElbow = angle(18), LeftElbow = angle(18),
			RightHip = angle(22), LeftHip = angle(22), RightKnee = angle(-38), LeftKnee = angle(-38),
		}
	end
	local side = variant == "Left" and -1 or 1
	local active = side == -1 and "Left" or "Right"
	local guard = side == -1 and "Right" or "Left"
	return {
		Waist = angle(-5, side * -24, side * -4), Neck = angle(4, side * 14),
		[active .. "Shoulder"] = angle(20, side * -35, side * 25),
		[active .. "Elbow"] = angle(78),
		[guard .. "Shoulder"] = angle(32, 0, -side * 8),
		[guard .. "Elbow"] = angle(58),
	}, {
		Root = CFrame.new(0, -0.045, -0.16), Waist = angle(9, side * 27, side * 3), Neck = angle(-4, side * -12),
		[active .. "Shoulder"] = angle(78, side * 22, side * -18),
		[active .. "Elbow"] = angle(12),
		[guard .. "Shoulder"] = angle(20, 0, -side * 7),
		[guard .. "Elbow"] = angle(66),
	}
end

local function smooth(t)
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

function Config.SampleAttack(profile, elapsed)
	if elapsed < 0 or elapsed >= profile.duration then return {}, 0 end
	local windup, strike = poses(profile.variant)
	local result = {}
	local blend, weight
	if elapsed < profile.windup then
		blend, weight = 0, smooth(elapsed / profile.windup)
	elseif elapsed < profile.hitTime then
		blend, weight = smooth((elapsed - profile.windup) / (profile.hitTime - profile.windup)), 1
	else
		blend, weight = 1, 1 - smooth((elapsed - profile.hitTime) / (profile.duration - profile.hitTime))
	end
	for name, value in pairs(windup) do
		result[name] = value:Lerp(strike[name] or CFrame.identity, blend)
	end
	for name, value in pairs(strike) do
		if not result[name] then result[name] = CFrame.identity:Lerp(value, blend) end
	end
	return result, weight
end

return Config
