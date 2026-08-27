-- Keeps player-facing text readable across screen and world-space interfaces.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local SettingsConfig = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("SettingsConfig"))
local textScaleDefinition = SettingsConfig.GetDefinition("TextScale")
local TEXT_SCALE_ATTRIBUTE = textScaleDefinition.attribute

local function getTextScale()
	return SettingsConfig.NormalizeValue(
		"TextScale",
		player:GetAttribute(TEXT_SCALE_ATTRIBUTE) or textScaleDefinition.default
	)
end

local SKIPPED_SCREEN_GUIS = {
	CustomLoadingScreen = true, -- ReplicatedFirst sizes this before player scripts run.
	Freecam = true,
	TouchGui = true,
}

local tracked = setmetatable({}, { __mode = "k" })

local function isTextObject(object)
	return object:IsA("TextLabel")
		or object:IsA("TextButton")
		or object:IsA("TextBox")
end

local function readableTextSize(size)
	return math.max(1, math.floor(size * getTextScale() + 0.5))
end

local function shouldManage(object)
	if object.TextScaled or object:GetAttribute("IWKeepTextSize") == true then
		return false
	end

	local screenGui = object:FindFirstAncestorWhichIsA("ScreenGui")
	return not (screenGui and SKIPPED_SCREEN_GUIS[screenGui.Name])
end

local function applyReadableSize(object, authoredSize, state)
	local targetSize = readableTextSize(authoredSize)
	state.authoredSize = authoredSize
	state.lastAppliedSize = targetSize

	if object.TextSize == targetSize then
		return
	end

	state.applying = true
	object.TextSize = targetSize
	state.applying = false
end

local function trackTextObject(object)
	if tracked[object] or not isTextObject(object) then
		return
	end

	local state = {
		applying = false,
		authoredSize = object.TextSize,
		lastAppliedSize = nil,
	}
	tracked[object] = state

	if shouldManage(object) then
		applyReadableSize(object, object.TextSize, state)
	end

	object:GetPropertyChangedSignal("TextSize"):Connect(function()
		if state.applying or not shouldManage(object) then
			return
		end

		local authoredSize = object.TextSize
		if authoredSize == state.lastAppliedSize then
			return
		end
		applyReadableSize(object, authoredSize, state)
	end)

	object:GetPropertyChangedSignal("TextScaled"):Connect(function()
		if shouldManage(object) then
			local authoredSize = object.TextSize
			if authoredSize == state.lastAppliedSize then
				authoredSize = state.authoredSize
			end
			applyReadableSize(object, authoredSize, state)
		end
	end)
end

local function observeRoot(root)
	for _, descendant in ipairs(root:GetDescendants()) do
		trackTextObject(descendant)
	end

	root.DescendantAdded:Connect(trackTextObject)
end

observeRoot(playerGui)
observeRoot(Workspace)

player:GetAttributeChangedSignal(TEXT_SCALE_ATTRIBUTE):Connect(function()
	for object, state in pairs(tracked) do
		if object.Parent and shouldManage(object) then
			applyReadableSize(object, state.authoredSize, state)
		end
	end
end)
