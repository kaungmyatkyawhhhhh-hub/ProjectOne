-- Edit-mode: adds a Studio-only join probe (ReplicatedFirst.JoinFlashProbe). It logs, from the first client frame for 20 s,
-- every change in what can draw: each PlayerGui ScreenGui (Enabled, DisplayOrder, GuardSkip), the loading screen's cover
-- (its back/picture transparency) and the CoreGui types. Output lines start "[JoinProbe] t=" (seconds since the first frame).
-- Remove after the study: ReplicatedFirst.JoinFlashProbe:Destroy()
local RF = game:GetService("ReplicatedFirst")
local old = RF:FindFirstChild("JoinFlashProbe") if old then old:Destroy() end
local s = Instance.new("LocalScript")
s.Name = "JoinFlashProbe"
game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return [===[
if not game:GetService("RunService"):IsStudio() then return end
local Players, StarterGui, RunService = game:GetService("Players"), game:GetService("StarterGui"), game:GetService("RunService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local t0 = os.clock()
local last = {}
local CORE = { "PlayerList", "Backpack", "Chat", "EmotesMenu", "Health" }
local function say(k, v)
	if last[k] ~= v then last[k] = v print(string.format("[JoinProbe] t=%.2f %s = %s", os.clock() - t0, k, tostring(v))) end
end
local conn
conn = RunService.RenderStepped:Connect(function()
	if os.clock() - t0 > 20 then conn:Disconnect() return end
	for _, c in ipairs(CORE) do
		local ok, on = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, Enum.CoreGuiType[c])
		say("Core." .. c, ok and on)
	end
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") then
			local vis = 0
			if g.Enabled then for _, ch in ipairs(g:GetChildren()) do if ch:IsA("GuiObject") and ch.Visible then vis += 1 end end end
			say("Gui." .. g.Name, if g.Enabled then string.format("ON (order %d, %d visible%s)", g.DisplayOrder, vis, if g:GetAttribute("GuardSkip") then ", GuardSkip" else "") else "off")
		end
	end
	local ls = pg:FindFirstChild("LoadingScreen")
	local back = ls and ls:FindFirstChild("Back")
	say("Cover", if not ls then "gone" elseif back and back:IsA("GuiObject") then string.format("back %.1f", back.BackgroundTransparency) else "on")
	for _, a in ipairs({ "MenuReady", "PlayPressed", "MenuPlayed", "LoadingDone", "WindowOpen", "AutoPlay" }) do say("Attr." .. a, player:GetAttribute(a)) end
end)
]===] end)
s.Parent = RF
print("JoinFlashProbe added")
