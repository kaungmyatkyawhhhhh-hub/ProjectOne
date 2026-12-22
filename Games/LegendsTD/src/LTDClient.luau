--!strict
-- LTDClient: plays what the server announces. For now: the boss entrance (the rest of the match screen comes next).
local LTD = game:GetService("ReplicatedStorage"):WaitForChild("LTD")
local Boss = require(LTD:WaitForChild("BossScene")) :: any
local Act, Fx = LTD:WaitForChild("Act") :: RemoteEvent, LTD:WaitForChild("Fx") :: RemoteEvent
local function entrance()
	Boss.play(function()
		Act:FireServer("Skip")
	end)
end
Fx.OnClientEvent:Connect(function(list: { any })
	for _, e in list do
		if e.t == "boss" then
			task.spawn(entrance)
		end
	end
end)
-- Studio only: a button to watch the entrance until the match screen is built
if game:GetService("RunService"):IsStudio() then
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn = "TestButton", false
	local b = Instance.new("TextButton")
	b.Size, b.Position, b.AnchorPoint = UDim2.fromOffset(230, 54), UDim2.new(0.5, 0, 1, -24), Vector2.new(0.5, 1)
	b.BackgroundColor3, b.TextColor3, b.TextSize = Color3.fromRGB(200, 48, 52), Color3.new(1, 1, 1), 20
	b.FontFace, b.Text = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy), "WATCH ENTRANCE"
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	b.Activated:Connect(entrance)
	b.Parent = gui
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
