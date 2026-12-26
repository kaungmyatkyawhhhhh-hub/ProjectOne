-- LOOK A, leftovers of the old look. Run in a Play on the CLIENT (execute_luau), after workspace:SetAttribute("TestIconLookA", true) in Edit.
-- Opens every window by itself (TestOpenWindow), reads what is on the screen, prints one line per window: PASS or what is left. Without the look it has to FAIL.
local RS, Players = game:GetService("ReplicatedStorage"), game:GetService("Players")
local gui = Players.LocalPlayer.PlayerGui
local Art = require(RS.Shared.Config.IconArt)
local OLD = {} -- pictures only the old look uses
for _, set in ipairs({ Art.Pack, Art.Own }) do for name, id in pairs(set) do OLD[string.match(tostring(id), "%d+") or ""] = name end end
for _, name in ipairs({ "brushed", "rubber", "relief", "rim" }) do OLD[string.match(Art.Shape[name] or "", "%d+") or ""] = name end
for digits, name in pairs(Art.Old2New()) do OLD[digits] = name .. " (bought or older icon)" end -- (every picture of Config/UI, HudIcons, Boosts, the packs: also the small ones beside a number)
for _, id in pairs(Art.Real) do OLD[string.match(id, "%d+") or ""] = nil end
OLD[""] = nil
local LEAVE = { TopbarStandard = true, TopbarCentered = true, TouchGui = true, Chat = true, BubbleChat = true, Freecam = true, AdminPanel = true }
local function seen(o)
	local at = o
	while at and at ~= gui do
		if at:IsA("GuiObject") and not at.Visible or at:IsA("LayerCollector") and not at.Enabled then return false end
		at = at.Parent
	end
	return o.AbsoluteSize.X > 1
end
local function look()
	local left, n = {}, 0
	for _, screen in ipairs(gui:GetChildren()) do
		if not screen:IsA("LayerCollector") or LEAVE[screen.Name] or not screen.Enabled then continue end
		for _, o in ipairs(screen:GetDescendants()) do
			if not o:IsA("GuiObject") or not seen(o) then continue end
			n += 1
			local why
			if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and o.TextTransparency < 0.95 and not string.find(o.FontFace.Family, "Oswald") then why = "letters " .. (string.match(o.FontFace.Family, "([%w]+)%.json") or "?")
			elseif (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageTransparency < 0.95 then
				local old = OLD[string.match(o.Image, "%d+") or ""]
				if old then why = "old picture " .. old end
			end
			if why then left[screen.Name .. "/" .. o.Name .. ": " .. why] = true end
		end
	end
	local out = {}
	for line in pairs(left) do table.insert(out, line) end
	table.sort(out)
	return out, n
end
local WINDOWS = { "", "Store", "HomeMenu", "DailyQuests", "Inventory", "Emotes", "MusclesScreen", "Christmas", "XmasPass", "Trainers", "Ranks", "Road", "StarTrack", "Profile", "Settings", "Codes", "Updates", "Crew", "PumpShop",
	"MealShop", "ArmLadder", "StarterPack", "WinterLifts", "GiftPicker", "DumbbellPicker", "LaunchInfo", "LikeReward", "AuraRoll", "GeneticsScreen", "SpurtNeeds" }
local bad = {}
for _, name in ipairs(WINDOWS) do
	workspace:SetAttribute("TestOpenWindow", "")
	task.wait(0.35)
	if name ~= "" then workspace:SetAttribute("TestOpenWindow", name) task.wait(1) end
	local left, n = look()
	if #left > 0 then table.insert(bad, name) end
	print(string.format("%s %s (%d on screen)%s", if #left == 0 then "PASS" else "FAIL", if name == "" then "walking" else name, n, if #left > 0 then ": " .. table.concat(left, "; ", 1, math.min(#left, 6)) .. (if #left > 6 then " +" .. #left - 6 else "") else ""))
end
workspace:SetAttribute("TestOpenWindow", "")
local empty = {}
for name, id in pairs(Art.Real) do if id == "" then table.insert(empty, name) end end
print(if #empty == 0 then "PASS every picture has its id" else "FAIL no id: " .. table.concat(empty, ", "))
return if #bad == 0 and #empty == 0 then "LOOK A: PASS" else "LOOK A: FAIL in " .. table.concat(bad, ", ")
