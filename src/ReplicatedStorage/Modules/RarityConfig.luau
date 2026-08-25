local RarityConfig = {}

RarityConfig.Order = {
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythic",
	"Secret",
}

RarityConfig.Colors = {
	Common = Color3.fromRGB(210, 210, 210),
	Uncommon = Color3.fromRGB(91, 214, 120),
	Rare = Color3.fromRGB(92, 169, 255),
	Epic = Color3.fromRGB(184, 103, 255),
	Legendary = Color3.fromRGB(255, 190, 83),
	Mythic = Color3.fromRGB(255, 89, 103),
	Secret = Color3.fromRGB(60, 255, 230),
}

RarityConfig.BaseWeights = {
	Common = 6400,
	Uncommon = 2500,
	Rare = 850,
	Epic = 220,
	Legendary = 28,
	Mythic = 2,
	Secret = 0.1,
}

function RarityConfig.ApplyLuck(baseWeight, rarity, luck)
	local rareMultipliers = {
		Common = 0,
		Uncommon = 0.15,
		Rare = 0.45,
		Epic = 0.9,
		Legendary = 1.55,
		Mythic = 2.4,
		Secret = 3.5,
	}

	local multiplier = 1 + ((luck or 0) / 100) * (rareMultipliers[rarity] or 0)
	return baseWeight * multiplier
end

return RarityConfig
