-- TWO SMALL FAULTS check (25 Dec, onboarding on v4890). Run in a Play (Client): TestExisting, TestSpurts 7, TestCoins 1250000 (the Power Bar goal shows), no window open. Must FAIL on v4894.
local player = game.Players.LocalPlayer
local UI = player.PlayerGui
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local function shown(d) while d and not d:IsA("LayerCollector") do if d:IsA("GuiObject") and not d.Visible then return false end d = d.Parent end return d ~= nil and d.Enabled end
-- 1. the bar says what the words say
local card
for _, d in UI:GetDescendants() do if d.Name == "NextGoal" and d:IsA("GuiObject") and d:FindFirstChild("Sub") and d:FindFirstChild("BenchProgress") then card = d end end
local a, b = string.match((string.gsub(card.Sub.Text, ",", "")), "^(%d+) / (%d+) coins")
if not a then say(false, "no coin goal on the card: " .. card.Sub.Text) else
	local fill, track = 0, card.BenchProgress
	for _, d in track:GetDescendants() do if d:IsA("GuiObject") and string.find(string.lower(d.Name), "fill") then fill = math.max(fill, d.Size.X.Scale) end end
	say(math.abs(fill - math.min(a / b, 1)) < 0.03, "goal card: " .. card.Top.Head.Text .. ", " .. card.Sub.Text .. ", bar " .. math.floor(fill * 100 + 0.5) .. "%")
end
-- 2. a held pose's words never lie on a window
local remote = game.ReplicatedStorage:FindFirstChild("Emote", true)
remote:FireServer("FrontDoubleBiceps")
task.wait(1.5)
local name = UI.PoseName:FindFirstChildWhichIsA("TextLabel", true)
say(shown(name), "posing, no window: the words show")
workspace:SetAttribute("TestOpenWindow", "Christmas")
task.wait(1.5)
say(not shown(name) and player:GetAttribute("WindowOpen") == true, "posing, calendar open: words " .. (if shown(name) then "on top of it" else "hidden"))
workspace:SetAttribute("TestOpenWindow", "")
task.wait(1.2)
say(shown(name), "calendar closed: the words are back")
remote:FireServer("")
task.wait(1)
say(not shown(name), "pose let go: the words are gone")
return (if bad == 0 then "ALL PASS\n" else bad .. " FAIL\n") .. table.concat(out, "\n")
