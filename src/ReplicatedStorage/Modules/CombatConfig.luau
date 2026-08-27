local CombatConfig = {}

CombatConfig.ComboResetWindow = 1.15
CombatConfig.VisualDuplicateWindow = 0.3

CombatConfig.Stages = {
	{
		cooldown = 0.46,
		damageMultiplier = 1,
		finisher = false,
	},
	{
		cooldown = 0.46,
		damageMultiplier = 1.12,
		finisher = false,
	},
	{
		cooldown = 0.72,
		damageMultiplier = 1.4,
		finisher = true,
	},
}

CombatConfig.Bow = {
	MaxAmmo = 6,
	ReloadDuration = 1.4,
	MinimumDrawTime = 0.08,
	FullDrawTime = 1.15,
	MaximumDrawTime = 1.65,
	ShotCooldown = 0.2,
	Range = 90,
	AimAssistDegrees = 9,
	HitRadius = 2.8,
	QuickThreshold = 0.32,
	FullThreshold = 0.82,
	Patterns = {
		Quick = {
			stage = 1,
			arrowCount = 1,
			ammoCost = 1,
			pierce = 1,
			spreadDegrees = 0,
			projectileSpeed = 150,
		},
		Power = {
			stage = 2,
			arrowCount = 1,
			ammoCost = 1,
			pierce = 2,
			spreadDegrees = 0,
			projectileSpeed = 175,
		},
		Starburst = {
			stage = 3,
			arrowCount = 3,
			ammoCost = 2,
			pierce = 1,
			centerPierce = 3,
			spreadDegrees = 4.5,
			projectileSpeed = 205,
		},
	},
}

function CombatConfig.GetStage(stage)
	local normalized = math.clamp(math.floor(tonumber(stage) or 1), 1, #CombatConfig.Stages)
	return CombatConfig.Stages[normalized], normalized
end

function CombatConfig.NextStage(previousStage, elapsed)
	if (tonumber(elapsed) or math.huge) > CombatConfig.ComboResetWindow then
		return 1
	end
	return ((math.floor(tonumber(previousStage) or 0)) % #CombatConfig.Stages) + 1
end

function CombatConfig.GetBowChargeAlpha(drawDuration)
	local bow = CombatConfig.Bow
	local duration = math.clamp(tonumber(drawDuration) or 0, 0, bow.MaximumDrawTime)
	local chargeWindow = math.max(0.01, bow.FullDrawTime - bow.MinimumDrawTime)
	return math.clamp((duration - bow.MinimumDrawTime) / chargeWindow, 0, 1)
end

function CombatConfig.GetBowPattern(chargeAlpha)
	local bow = CombatConfig.Bow
	local alpha = math.clamp(tonumber(chargeAlpha) or 0, 0, 1)
	if alpha >= bow.FullThreshold then
		return "Starburst", bow.Patterns.Starburst
	elseif alpha >= bow.QuickThreshold then
		return "Power", bow.Patterns.Power
	end
	return "Quick", bow.Patterns.Quick
end

return CombatConfig
