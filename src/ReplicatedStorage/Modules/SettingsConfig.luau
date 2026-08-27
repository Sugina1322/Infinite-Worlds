local SettingsConfig = {}

SettingsConfig.Definitions = {
	{
		key = "MasterVolume",
		attribute = "IWSettingMasterVolume",
		kind = "Slider",
		label = "Master Volume",
		description = "Overall volume for the experience.",
		minimum = 0,
		maximum = 1,
		step = 0.05,
		default = 0.8,
		section = "SOUND",
	},
	{
		key = "MusicVolume",
		attribute = "IWSettingMusicVolume",
		kind = "Slider",
		label = "Music Volume",
		description = "World themes and ambient music.",
		minimum = 0,
		maximum = 1,
		step = 0.05,
		default = 0.7,
	},
	{
		key = "EffectsVolume",
		attribute = "IWSettingEffectsVolume",
		kind = "Slider",
		label = "Effects Volume",
		description = "Combat, interface, and world effects.",
		minimum = 0,
		maximum = 1,
		step = 0.05,
		default = 0.9,
	},
	{
		key = "TextScale",
		attribute = "IWSettingTextScale",
		kind = "Slider",
		label = "Interface Text",
		description = "Adjust the size of player-facing text.",
		minimum = 1,
		maximum = 1.25,
		step = 0.01,
		default = 1.12,
		format = "Scale",
		section = "ACCESSIBILITY & EFFECTS",
	},
	{
		key = "DamageFlashEnabled",
		attribute = "IWSettingDamageFlashEnabled",
		kind = "Toggle",
		label = "Damage Flash",
		description = "Show the red screen pulse when you take damage.",
		default = true,
	},
	{
		key = "CombatVfxEnabled",
		attribute = "IWSettingCombatVfxEnabled",
		kind = "Toggle",
		label = "Combat Effects",
		description = "Show weapon arcs, bursts, and impact effects.",
		default = true,
	},
	{
		key = "EquipmentAurasEnabled",
		attribute = "IWSettingEquipmentAurasEnabled",
		kind = "Toggle",
		label = "Equipment Auras",
		description = "Show rarity-based weapon and relic auras.",
		default = true,
	},
	{
		key = "MenuMotionEnabled",
		attribute = "IWSettingMenuMotionEnabled",
		kind = "Toggle",
		label = "Menu Camera Motion",
		description = "Smoothly travel between main-menu camera views.",
		default = true,
	},
}

local byKey = {}
for _, definition in ipairs(SettingsConfig.Definitions) do
	byKey[definition.key] = definition
end

local function roundToStep(value, minimum, step)
	if not step or step <= 0 then
		return value
	end
	return minimum + math.floor(((value - minimum) / step) + 0.5) * step
end

function SettingsConfig.GetDefinition(key)
	return byKey[key]
end

function SettingsConfig.NormalizeValue(key, value)
	local definition = byKey[key]
	if not definition then
		return nil
	end

	if definition.kind == "Toggle" then
		if type(value) ~= "boolean" then
			return definition.default
		end
		return value
	end

	local numberValue = tonumber(value)
	if not numberValue then
		numberValue = definition.default
	end
	numberValue = math.clamp(numberValue, definition.minimum, definition.maximum)
	numberValue = roundToStep(numberValue, definition.minimum, definition.step)
	return math.clamp(numberValue, definition.minimum, definition.maximum)
end

function SettingsConfig.Default()
	local defaults = {}
	for _, definition in ipairs(SettingsConfig.Definitions) do
		defaults[definition.key] = definition.default
	end
	return defaults
end

function SettingsConfig.Sanitize(rawSettings)
	local sanitized = SettingsConfig.Default()
	if type(rawSettings) ~= "table" then
		return sanitized
	end

	for _, definition in ipairs(SettingsConfig.Definitions) do
		if rawSettings[definition.key] ~= nil then
			sanitized[definition.key] = SettingsConfig.NormalizeValue(
				definition.key,
				rawSettings[definition.key]
			)
		end
	end
	return sanitized
end

function SettingsConfig.Merge(currentSettings, patch)
	local merged = SettingsConfig.Sanitize(currentSettings)
	if type(patch) ~= "table" then
		return merged
	end

	for key, value in pairs(patch) do
		if byKey[key] then
			merged[key] = SettingsConfig.NormalizeValue(key, value)
		end
	end
	return merged
end

return SettingsConfig
