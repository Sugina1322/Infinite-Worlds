local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local interaction = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("WorldInteraction")

interaction.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" or payload.kind ~= "Message" then return end
	if playerGui:FindFirstChild("WorldObjectiveGui") then return end
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = payload.title or "World Travel",
				Text = payload.text or "",
				Duration = 6,
			})
		end)
		if ok then break end
		task.wait(0.25)
	end
end)
