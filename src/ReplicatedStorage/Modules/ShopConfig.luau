local ShopConfig = {}

ShopConfig.Offers = {
	{
		id = "crimson_gourd",
		order = 1,
		name = "Crimson Gourd",
		subtitle = "A draught for the wounded",
		description = "Restores up to 60 health immediately. It cannot be offered while your health is already full.",
		cost = 20,
		effect = "Heal",
		amount = 60,
		effectLabel = "RESTORE 60 HEALTH",
		seal = "I",
		accent = Color3.fromRGB(174, 57, 43),
	},
	{
		id = "fortune_incense",
		order = 2,
		name = "Fortune Incense",
		subtitle = "Smoke that bends the next reveal",
		description = "Permanently grants 3 Luck. Luck improves the odds of rarer random drops from future Worldling defeats.",
		cost = 50,
		effect = "Luck",
		amount = 3,
		effectLabel = "+3 PERMANENT LUCK",
		seal = "II",
		accent = Color3.fromRGB(92, 151, 119),
	},
	{
		id = "war_drum_blessing",
		order = 3,
		name = "War Drum Blessing",
		subtitle = "A vow carried into battle",
		description = "Adds 5 attack power for five minutes. Further offerings extend the remaining duration without stacking the power.",
		cost = 90,
		effect = "DamageBuff",
		amount = 5,
		duration = 300,
		effectLabel = "+5 ATTACK FOR 5 MINUTES",
		seal = "III",
		accent = Color3.fromRGB(205, 157, 75),
	},
}

local offersById = {}
for _, offer in ipairs(ShopConfig.Offers) do
	offersById[offer.id] = offer
end

function ShopConfig.GetById(offerId)
	return offersById[offerId]
end

return ShopConfig
