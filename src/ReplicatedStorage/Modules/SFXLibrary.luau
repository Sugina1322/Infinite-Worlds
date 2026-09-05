local SFXLibrary = {}

SFXLibrary.SoundGroupName = "InfiniteWorldsEffects"
SFXLibrary.MusicGroupName = "InfiniteWorldsMusic"
SFXLibrary.MaxConcurrent = 36
SFXLibrary.OutputGain = 1.18

-- Long-form music and ambience stay separate from one-shot effects so the
-- Settings menu can control them independently and the client can crossfade.
SFXLibrary.MusicTracks = {
	MainMenu = {
		soundId = "rbxassetid://1846428560",
		source = "Forces Of Nature B",
		creator = "APMOfficial",
		volume = 0.24,
	},
	World1 = {
		soundId = "rbxassetid://9043834850",
		source = "Fantasy Castles",
		creator = "APMOfficial",
		volume = 0.34,
	},
	Boss = {
		soundId = "rbxassetid://9044584201",
		source = "Evil Overlord (A)",
		creator = "APMOfficial",
		volume = 0.43,
	},
}

SFXLibrary.WorldAmbience = {
	soundId = "rbxassetid://9112806209",
	source = "Jungle Dawn 2 (SFX)",
	creator = "ProSoundEffects",
	menuVolume = 0.035,
	worldVolume = 0.11,
	bossVolume = 0.045,
}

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
	DeepBoom = {
		soundId = "rbxassetid://9125484367",
		source = "Deep Hits Big Reverberant Booms Rumbling Tail 2 (SFX)",
		creator = "ProSoundEffects",
		volume = 0.28,
		playbackSpeed = 0.94,
		cooldown = 0.22,
		lifetime = 5,
		maxDistance = 120,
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
	BossRoar = {
		soundId = "rbxassetid://9113980512",
		source = "Creature Mix Giant Crab Monster Roar Growl 2 (SFX)",
		creator = "ProSoundEffects",
		volume = 0.34,
		playbackSpeed = 0.82,
		cooldown = 1.4,
		lifetime = 6,
		maxDistance = 145,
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
	ShopOpen = {
		{ cue = "PanelOpen", volumeScale = 1.05 },
		{ cue = "MagicSparkle", delay = 0.055, playbackSpeedScale = 1.28, volumeScale = 0.18 },
	},
	ShopPurchase = {
		{ cue = "Coin", volumeScale = 1.18 },
		{ cue = "PanelOpen", delay = 0.035, playbackSpeedScale = 1.08, volumeScale = 0.55 },
		{ cue = "RewardChime", delay = 0.1, volumeScale = 0.95 },
	},
	ForgeSuccess = {
		{ cue = "ForgeHammer", playbackSpeedScale = 0.94, volumeScale = 1.15 },
		{ cue = "ForgeHammer", delay = 0.13, playbackSpeedScale = 1.08, volumeScale = 0.72 },
		{ cue = "HeavyImpact", delay = 0.21, playbackSpeedScale = 1.15, volumeScale = 0.3 },
		{ cue = "RewardChime", delay = 0.28, volumeScale = 1.02 },
		{ cue = "MagicSparkle", delay = 0.35, playbackSpeedScale = 1.14, volumeScale = 0.38 },
	},
	Salvage = {
		{ cue = "WeaponImpact", playbackSpeed = 0.82, volumeScale = 0.82 },
		{ cue = "BodyHit", delay = 0.025, playbackSpeedScale = 1.15, volumeScale = 0.32 },
		{ cue = "Coin", delay = 0.11, volumeScale = 0.9 },
	},
	GreatbladeAttack = {
		{ cue = "HeavySwing", volumeScale = 1.28 },
		{ cue = "KatanaSwing", delay = 0.018, playbackSpeedScale = 0.76, volumeScale = 0.34 },
	},
	FangbladeAttack = {
		{ cue = "LightSwing", playbackSpeedScale = 1.04, volumeScale = 1.3 },
		{ cue = "KatanaSwing", delay = 0.018, playbackSpeedScale = 1.16, volumeScale = 0.36 },
	},
	NeedleAttack = {
		{ cue = "LightSwing", playbackSpeedScale = 1.13, volumeScale = 1.2 },
		{ cue = "KatanaSwing", delay = 0.014, playbackSpeedScale = 1.24, volumeScale = 0.42 },
		{ cue = "MagicSparkle", delay = 0.045, playbackSpeedScale = 1.34, volumeScale = 0.18 },
	},
	SpearAttack = {
		{ cue = "SpearSwing", volumeScale = 1.34 },
		{ cue = "KatanaSwing", delay = 0.022, playbackSpeedScale = 1.32, volumeScale = 0.28 },
	},
	KatanaAttack = {
		{ cue = "KatanaSwing", volumeScale = 1.32 },
		{ cue = "LightSwing", delay = 0.016, playbackSpeedScale = 1.2, volumeScale = 0.34 },
	},
	GauntletAttack = {
		{ cue = "GauntletSwing", volumeScale = 1.35 },
		{ cue = "LightSwing", delay = 0.014, playbackSpeedScale = 0.82, volumeScale = 0.27 },
	},
	BowAttack = {
		{ cue = "BowRelease", volumeScale = 1.34 },
		{ cue = "LightSwing", delay = 0.015, playbackSpeedScale = 1.42, volumeScale = 0.24 },
		{ cue = "MagicSparkle", delay = 0.045, playbackSpeedScale = 1.28, volumeScale = 0.2 },
	},
	BareHandsAttack = {
		{ cue = "GauntletSwing", volumeScale = 1.18 },
		{ cue = "LightSwing", delay = 0.012, playbackSpeedScale = 1.18, volumeScale = 0.18 },
	},
	FinisherSwingTail = {
		{ cue = "HeavySwing", delay = 0.018, playbackSpeedScale = 0.82, volumeScale = 0.32 },
		{ cue = "DeepBoom", delay = 0.055, playbackSpeedScale = 1.1, volumeScale = 0.08 },
	},
	BladeImpact = {
		{ cue = "WeaponImpact", volumeScale = 1.22 },
		{ cue = "BodyHit", delay = 0.018, playbackSpeedScale = 1.12, volumeScale = 0.52 },
	},
	MagicBladeImpact = {
		{ cue = "WeaponImpact", volumeScale = 1.2 },
		{ cue = "BodyHit", delay = 0.016, playbackSpeedScale = 1.12, volumeScale = 0.42 },
		{ cue = "MagicSparkle", delay = 0.045, playbackSpeedScale = 0.92, volumeScale = 0.27 },
	},
	GauntletImpact = {
		{ cue = "BodyHit", volumeScale = 1.32 },
		{ cue = "HeavyImpact", delay = 0.022, playbackSpeedScale = 1.22, volumeScale = 0.24 },
	},
	BowImpact = {
		{ cue = "WeaponImpact", playbackSpeedScale = 1.16, volumeScale = 1.1 },
		{ cue = "MagicSparkle", delay = 0.035, playbackSpeedScale = 1.23, volumeScale = 0.24 },
	},
	HeavyHit = {
		{ cue = "WeaponImpact", volumeScale = 1.28 },
		{ cue = "BodyHit", delay = 0.014, playbackSpeedScale = 0.92, volumeScale = 0.78 },
		{ cue = "HeavyImpact", delay = 0.032, volumeScale = 0.7 },
		{ cue = "DeepBoom", delay = 0.05, playbackSpeedScale = 1.08, volumeScale = 0.14 },
	},
	CreatureStrike = {
		{ cue = "CreatureAttack", volumeScale = 1.18 },
		{ cue = "LightSwing", delay = 0.025, playbackSpeedScale = 0.78, volumeScale = 0.34 },
	},
	BossStrike = {
		{ cue = "CreatureAttack", playbackSpeedScale = 0.74, volumeScale = 1.2 },
		{ cue = "HeavySwing", delay = 0.018, playbackSpeedScale = 0.8, volumeScale = 0.62 },
		{ cue = "HeavyImpact", delay = 0.04, playbackSpeedScale = 0.86, volumeScale = 0.22 },
	},
	PlayerDamaged = {
		{ cue = "BodyHit", volumeScale = 1.3 },
		{ cue = "HeavyImpact", delay = 0.018, playbackSpeedScale = 1.28, volumeScale = 0.18 },
	},
	EnemyDefeat = {
		{ cue = "CreatureAttack", playbackSpeedScale = 0.7, volumeScale = 0.38 },
		{ cue = "HeavyImpact", delay = 0.025, volumeScale = 0.8 },
		{ cue = "RewardChime", delay = 0.14, volumeScale = 0.62 },
	},
	PlayerDefeat = {
		{ cue = "HeavyImpact", volumeScale = 0.48 },
		{ cue = "MilestoneGong", delay = 0.08, playbackSpeed = 0.86, volumeScale = 0.3 },
	},
	LootCommon = {
		{ cue = "Coin", volumeScale = 0.9 },
	},
	LootUncommon = {
		{ cue = "Coin", volumeScale = 0.95 },
		{ cue = "MagicSparkle", delay = 0.05, volumeScale = 0.5 },
	},
	LootRare = {
		{ cue = "RewardChime", volumeScale = 1.1 },
		{ cue = "Coin", delay = 0.035, playbackSpeedScale = 1.14, volumeScale = 0.62 },
		{ cue = "MagicSparkle", delay = 0.08, volumeScale = 0.62 },
	},
	LootEpic = {
		{ cue = "RewardChime", playbackSpeed = 0.94, volumeScale = 1.2 },
		{ cue = "PowerCharge", delay = 0.035, playbackSpeedScale = 1.25, volumeScale = 0.28 },
		{ cue = "MagicSparkle", delay = 0.09, volumeScale = 0.92 },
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
		{ cue = "DeepBoom", delay = 0.025, volumeScale = 0.1 },
		{ cue = "RewardChime", delay = 0.16, volumeScale = 0.9 },
	},
	CampCleared = {
		{ cue = "HeavyImpact", volumeScale = 0.64 },
		{ cue = "DeepBoom", delay = 0.025, playbackSpeedScale = 1.12, volumeScale = 0.11 },
		{ cue = "MilestoneGong", delay = 0.08, playbackSpeedScale = 1.08, volumeScale = 0.56 },
		{ cue = "RewardChime", delay = 0.18, volumeScale = 0.82 },
	},
	BossAwaken = {
		{ cue = "BossRoar", volumeScale = 1.05 },
		{ cue = "DeepBoom", delay = 0.04, playbackSpeedScale = 0.9, volumeScale = 0.22 },
		{ cue = "PowerCharge", delay = 0.08, playbackSpeedScale = 0.8, volumeScale = 0.48 },
		{ cue = "MilestoneGong", delay = 0.2, playbackSpeedScale = 0.86, volumeScale = 0.55 },
	},
	BossDefeat = {
		{ cue = "BossRoar", playbackSpeedScale = 0.68, volumeScale = 0.5 },
		{ cue = "HeavyImpact", delay = 0.02, playbackSpeedScale = 0.82, volumeScale = 0.98 },
		{ cue = "DeepBoom", delay = 0.055, playbackSpeedScale = 0.86, volumeScale = 0.22 },
		{ cue = "MilestoneGong", delay = 0.16, volumeScale = 0.82 },
		{ cue = "RewardChime", delay = 0.28, volumeScale = 1.05 },
		{ cue = "MagicSparkle", delay = 0.38, playbackSpeedScale = 0.9, volumeScale = 0.72 },
	},
	WorldEnter = {
		{ cue = "Portal", volumeScale = 0.9 },
		{ cue = "PowerCharge", delay = 0.025, playbackSpeedScale = 1.2, volumeScale = 0.28 },
		{ cue = "MagicSparkle", delay = 0.12, playbackSpeedScale = 1.16, volumeScale = 0.42 },
	},
	PortalComplete = {
		{ cue = "Portal", volumeScale = 1.12 },
		{ cue = "DeepBoom", delay = 0.05, playbackSpeedScale = 1.2, volumeScale = 0.1 },
		{ cue = "MilestoneGong", delay = 0.12, playbackSpeedScale = 1.08, volumeScale = 0.45 },
		{ cue = "MagicSparkle", delay = 0.2, volumeScale = 0.75 },
	},
	EquipWeapon = {
		{ cue = "Equip", volumeScale = 1.18 },
		{ cue = "HeavySwing", delay = 0.035, playbackSpeedScale = 1.24, volumeScale = 0.22 },
	},
	EquipRelic = {
		{ cue = "Equip", playbackSpeedScale = 1.08, volumeScale = 1.12 },
		{ cue = "PowerCharge", delay = 0.04, playbackSpeedScale = 1.35, volumeScale = 0.18 },
		{ cue = "MagicSparkle", delay = 0.085, playbackSpeedScale = 1.12, volumeScale = 0.36 },
	},
	BowReload = {
		{ cue = "BowDraw", playbackSpeedScale = 1.34, volumeScale = 0.7 },
		{ cue = "Equip", delay = 0.34, playbackSpeedScale = 1.18, volumeScale = 0.42 },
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

SFXLibrary.WeaponAttackEvents = {
	Greatblade = "GreatbladeAttack",
	Fangblade = "FangbladeAttack",
	Needle = "NeedleAttack",
	Spear = "SpearAttack",
	Katana = "KatanaAttack",
	Gauntlet = "GauntletAttack",
	Bow = "BowAttack",
}

SFXLibrary.WeaponImpactEvents = {
	Greatblade = "BladeImpact",
	Fangblade = "BladeImpact",
	Needle = "MagicBladeImpact",
	Spear = "BladeImpact",
	Katana = "BladeImpact",
	Gauntlet = "GauntletImpact",
	Bow = "BowImpact",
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

function SFXLibrary.GetWeaponAttackEvent(weaponClass)
	return SFXLibrary.WeaponAttackEvents[weaponClass] or "BareHandsAttack"
end

function SFXLibrary.GetWeaponImpactEvent(weaponClass, isFinisher)
	if isFinisher then
		return "HeavyHit"
	end
	return SFXLibrary.WeaponImpactEvents[weaponClass] or "GauntletImpact"
end

function SFXLibrary.GetLootEvent(rarity)
	return SFXLibrary.RarityEvents[rarity] or "LootCommon"
end

return SFXLibrary
