local ProgressionConfig = {}

ProgressionConfig.MAX_UPGRADE_LEVEL = 10
ProgressionConfig.MAX_FUSION_RANK = 5
ProgressionConfig.FUSION_COPY_REQUIREMENT = 3
ProgressionConfig.UPGRADE_DAMAGE_PER_LEVEL = 0.1
ProgressionConfig.FUSION_DAMAGE_PER_RANK = 0.25
ProgressionConfig.UPGRADE_AURA_PER_LEVEL = 0.06
ProgressionConfig.FUSION_AURA_PER_RANK = 0.18

local function wholeNumber(value, minimum, maximum)
	value = tonumber(value) or 0
	return math.clamp(math.floor(value), minimum, maximum)
end

function ProgressionConfig.NormalizeUpgradeLevel(value)
	return wholeNumber(value, 0, ProgressionConfig.MAX_UPGRADE_LEVEL)
end

function ProgressionConfig.NormalizeFusionRank(value)
	return wholeNumber(value, 0, ProgressionConfig.MAX_FUSION_RANK)
end

function ProgressionConfig.GetEffectiveDamage(item, upgradeLevel, fusionRank)
	local baseDamage = math.max(0, tonumber(item and item.damage) or 0)
	local level = ProgressionConfig.NormalizeUpgradeLevel(upgradeLevel)
	local rank = ProgressionConfig.NormalizeFusionRank(fusionRank)
	local multiplier = 1
		+ level * ProgressionConfig.UPGRADE_DAMAGE_PER_LEVEL
		+ rank * ProgressionConfig.FUSION_DAMAGE_PER_RANK
	return math.max(0, math.floor(baseDamage * multiplier + 0.5))
end

function ProgressionConfig.GetAuraPower(upgradeLevel, fusionRank)
	local level = ProgressionConfig.NormalizeUpgradeLevel(upgradeLevel)
	local rank = ProgressionConfig.NormalizeFusionRank(fusionRank)
	return 1
		+ level * ProgressionConfig.UPGRADE_AURA_PER_LEVEL
		+ rank * ProgressionConfig.FUSION_AURA_PER_RANK
end

function ProgressionConfig.GetSalvageFragments(item)
	return math.max(1, math.floor((tonumber(item and item.materialValue) or 1) + 0.5))
end

function ProgressionConfig.GetUpgradeCost(item, currentLevel)
	local level = ProgressionConfig.NormalizeUpgradeLevel(currentLevel)
	if level >= ProgressionConfig.MAX_UPGRADE_LEVEL then
		return nil
	end
	local baseCost = math.max(2, tonumber(item and item.materialValue) or 1)
	return math.max(2, math.floor(baseCost * (1 + level * 0.55) + 0.5))
end

function ProgressionConfig.GetFusionCost(item, currentRank)
	local rank = ProgressionConfig.NormalizeFusionRank(currentRank)
	if rank >= ProgressionConfig.MAX_FUSION_RANK then
		return nil
	end
	local baseCost = math.max(2, math.ceil((tonumber(item and item.materialValue) or 1) * 0.6))
	return math.max(2, math.floor(baseCost * (1 + rank * 0.8) + 0.5))
end

return ProgressionConfig
