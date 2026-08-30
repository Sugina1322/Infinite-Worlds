local SFXLibrary = {}

SFXLibrary.SoundGroupName = "InfiniteWorldsEffects"
SFXLibrary.MaxConcurrent = 24

-- Creator Store audio is referenced here so sound choices, mix levels, and attribution
-- can be adjusted without touching gameplay code.
SFXLibrary.Cues = {
	UIHover = {
		soundId = "rbxassetid://10066931761",
		source = "RBLX UI Hover 01 (SFX)",
		creator = "Roblox",
		volume = 0.08,
		speedMin = 0.98,
		speedMax = 1.02,
		cooldown = 0.035,
	},
	UISelect = {
		soundId = "rbxassetid://10066968815",
		source = "RBLX UI Select 02 (SFX)",
		creator = "Roblox",
		volume = 0.16,
		cooldown = 0.04,
	},
	UIBack = {
		soundId = "rbxassetid://10066914500",
		source = "RBLX UI Back (SFX)",
		creator = "Roblox",
		volume = 0.14,
		cooldown = 0.08,
	},
	PanelOpen = {
		soundId = "rbxassetid://15675037413",
		source = "Roblox_UI_Paper_Swipe",
		creator = "Roblox",
		volume = 0.13,
		playbackSpeed = 0.94,
		cooldown = 0.2,
	},
	UIError = {
		soundId = "rbxassetid://87519554692663",
		source = "ui-simple-negative-error",
		creator = "AmbientSorcery",
		volume = 0.2,
		cooldown = 0.12,
	},
	RewardChime = {
		soundId = "rbxassetid://82803453482376",
		source = "ui-simple-reward-collect",
		creator = "AmbientSorcery",
		volume = 0.24,
		cooldown = 0.08,
	},
	Equip = {
		soundId = "rbxassetid://138323438407619",
		source = "ui-simple-equip",
		creator = "AmbientSorcery",
		volume = 0.28,
		speedMin = 0.96,
		speedMax = 1.04,
		cooldown = 0.1,
	},
	Coin = {
		soundId = "rbxassetid://8646410774",
		source = "Coin collect",
		creator = "theblu_ejay",
		volume = 0.22,
		cooldown = 0.08,
	},
	MagicSparkle = {
		soundId = "rbxassetid://9126073001",
		source = "Synth Sparkle Tone High Pitch Bell Tone Ding (SFX)",
		creator = "ProSoundEffects",
		volume = 0.27,
		speedMin = 0.94,
		speedMax = 1.04,
		cooldown = 0.08,
	},
	MilestoneGong = {
		soundId = "rbxassetid://1845411462",
		source = "Hollow Gong",
		creator = "APMOfficial",
		volume = 0.25,
		playbackSpeed = 0.94,
		cooldown = 0.8,
		lifetime = 12.5,
	},
	ForgeHammer = {
		soundId = "rbxassetid://175233098",
		source = "hammer_hitting_nail_into_wood",
		creator = "Aethuza",
		volume = 0.34,
		playbackSpeed = 0.88,
		cooldown = 0.16,
	},
	Portal = {
		soundId = "rbxassetid://134847459602515",
		source = "portal open",
		creator = "TheNotSoGloriousFork",
		volume = 0.34,
		playbackSpeed = 0.92,
		cooldown = 0.5,
	},
	PowerCharge = {
		soundId = "rbxassetid://116644751820648",
		source = "[SFX] Lightning Charge 2",
		creator = "Just_Sear",
		volume = 0.36,
		playbackSpeed = 0.9,
		cooldown = 0.3,
	},
	HeavyImpact = {
		soundId = "rbxassetid://74149238738530",
		source = "Ground Slam Impact Shockwave",
		creator = "0FFZ3TI",
		volume = 0.32,
		playbackSpeed = 0.9,
		cooldown = 0.1,
		maxDistance = 100,
	},
	BodyHit = {
		soundId = "rbxassetid://127495971181378",
		source = "Body Hit Impact",
		creator = "NickySergal",
		volume = 0.3,
		speedMin = 0.92,
		speedMax = 1.02,
		cooldown = 0.12,
	},
	CreatureAttack = {
		soundId = "rbxassetid://9125471800",
		source = "Creature Mix Big Spider Attack Vocal Footste (SFX)",
		creator = "ProSoundEffects",
		volume = 0.28,
		speedMin = 0.9,
		speedMax = 1.02,
		cooldown = 0.18,
		maxDistance = 75,
	},
	WeaponImpact = {
		soundId = "rbxassetid://6216173737",
		source = "sword enemy hit general",
		creator = "Seraphim Studio",
		volume = 0.3,
		speedMin = 0.94,
		speedMax = 1.06,
		cooldown = 0.055,
		maxDistance = 90,
	},
	HeavySwing = {
		soundId = "rbxassetid://6241709963",
		source = "Sword Swing Metal Heavy",
		creator = "Aurarus",
		volume = 0.32,
		speedMin = 0.82,
		speedMax = 0.9,
		cooldown = 0.12,
		maxDistance = 85,
	},
	LightSwing = {
		soundId = "rbxassetid://6241709963",
		source = "Sword Swing Metal Heavy",
		creator = "Aurarus",
		volume = 0.24,
		speedMin = 1.08,
		speedMax = 1.18,
		cooldown = 0.09,
		maxDistance = 75,
	},
	SpearSwing = {
		soundId = "rbxassetid://6241709963",
		source = "Sword Swing Metal Heavy",
		creator = "Aurarus",
		volume = 0.24,
		speedMin = 1.18,
		speedMax = 1.26,
		cooldown = 0.08,
		maxDistance = 80,
	},
	KatanaSwing = {
		soundId = "rbxassetid://140180249061198",
		source = "Katana Slash Wind 2",
		creator = "GleonoffG",
		volume = 0.24,
		speedMin = 1.02,
		speedMax = 1.1,
		cooldown = 0.1,
		maxDistance = 80,
	},
	GauntletSwing = {
		soundId = "rbxassetid://132176641904643",
		source = "Punch Swing 1",
		creator = "gpr2H1",
		volume = 0.29,
		speedMin = 0.92,
		speedMax = 1.04,
		cooldown = 0.09,
		maxDistance = 70,
	},
	BowDraw = {
		soundId = "rbxassetid://9125407239",
		source = "Bow Stretches Wood Creaking Ripping Tearing (SFX)",
		creator = "ProSoundEffects",
		volume = 0.22,
		playbackSpeed = 0.94,
		cooldown = 0.2,
		maxDistance = 70,
	},
	BowRelease = {
		soundId = "rbxassetid://7258329846",
		source = "Bow and Arrow Fire",
		creator = "Iogician",
		volume = 0.36,
		speedMin = 0.97,
		speedMax = 1.05,
		cooldown = 0.1,
		maxDistance = 95,
	},
}

SFXLibrary.Sequences = {
	ShopPurchase = {
		{ cue = "Coin" },
		{ cue = "RewardChime", delay = 0.08, volumeScale = 0.8 },
	},
	ForgeSuccess = {
		{ cue = "ForgeHammer" },
		{ cue = "RewardChime", delay = 0.22, volumeScale = 0.85 },
	},
	Salvage = {
		{ cue = "WeaponImpact", playbackSpeed = 0.82, volumeScale = 0.65 },
		{ cue = "Coin", delay = 0.1, volumeScale = 0.75 },
	},
	HeavyHit = {
		{ cue = "WeaponImpact" },
		{ cue = "HeavyImpact", delay = 0.035, volumeScale = 0.6 },
	},
	EnemyDefeat = {
		{ cue = "HeavyImpact", volumeScale = 0.72 },
		{ cue = "RewardChime", delay = 0.12, volumeScale = 0.5 },
	},
	PlayerDefeat = {
		{ cue = "HeavyImpact", volumeScale = 0.48 },
		{ cue = "MilestoneGong", delay = 0.08, playbackSpeed = 0.86, volumeScale = 0.3 },
	},
	LootCommon = {
		{ cue = "Coin", volumeScale = 0.72 },
	},
	LootUncommon = {
		{ cue = "Coin", volumeScale = 0.76 },
		{ cue = "MagicSparkle", delay = 0.05, volumeScale = 0.42 },
	},
	LootRare = {
		{ cue = "RewardChime" },
		{ cue = "MagicSparkle", delay = 0.06, volumeScale = 0.5 },
	},
	LootEpic = {
		{ cue = "RewardChime", playbackSpeed = 0.94, volumeScale = 1.08 },
		{ cue = "MagicSparkle", delay = 0.04, volumeScale = 0.85 },
	},
	LootLegendary = {
		{ cue = "RewardChime", playbackSpeed = 0.9, volumeScale = 1.12 },
		{ cue = "MilestoneGong", delay = 0.06, volumeScale = 0.58 },
		{ cue = "MagicSparkle", delay = 0.12 },
	},
	LootMythic = {
		{ cue = "PowerCharge", playbackSpeed = 1.08, volumeScale = 0.7 },
		{ cue = "MilestoneGong", delay = 0.08, volumeScale = 0.78 },
		{ cue = "MagicSparkle", delay = 0.18, volumeScale = 1.15 },
	},
	Milestone = {
		{ cue = "MilestoneGong", volumeScale = 0.8 },
		{ cue = "RewardChime", delay = 0.16, volumeScale = 0.76 },
	},
	VoidAwakenBurst = {
		{ cue = "HeavyImpact", volumeScale = 1.05 },
		{ cue = "MagicSparkle", delay = 0.08, playbackSpeed = 0.82, volumeScale = 1.1 },
	},
	RiftAwakenBurst = {
		{ cue = "Portal", volumeScale = 1.05 },
		{ cue = "MagicSparkle", delay = 0.05, volumeScale = 1.05 },
	},
}

SFXLibrary.WeaponClassCues = {
	Greatblade = "HeavySwing",
	Fangblade = "LightSwing",
	Needle = "LightSwing",
	Spear = "SpearSwing",
	Katana = "KatanaSwing",
	Gauntlet = "GauntletSwing",
	Bow = "BowRelease",
}

SFXLibrary.RarityEvents = {
	Common = "LootCommon",
	Uncommon = "LootUncommon",
	Rare = "LootRare",
	Epic = "LootEpic",
	Legendary = "LootLegendary",
	Mythic = "LootMythic",
	Secret = "LootMythic",
}

function SFXLibrary.GetWeaponCue(weaponClass)
	return SFXLibrary.WeaponClassCues[weaponClass] or "GauntletSwing"
end

function SFXLibrary.GetLootEvent(rarity)
	return SFXLibrary.RarityEvents[rarity] or "LootCommon"
end

return SFXLibrary
