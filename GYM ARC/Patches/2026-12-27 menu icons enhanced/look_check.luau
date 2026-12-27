-- LOOK A, leftovers of the old look. A ModuleScript for one Play: put it in ReplicatedStorage.Tools as LookCheckTemp (Edit), take it out before the save.
-- Play with TestIconLookA = true, then on the CLIENT (execute_luau): return require(game.ReplicatedStorage.Tools.LookCheckTemp).Run()
-- Opens every window by itself, reads what is on the screen, one line per window: PASS, or what is left (old letters, old picture, cut text, window did not open).
-- Without the look it has to FAIL. First .Play(), then close Coach Dex's trainer card. More, the gift picker and the dumbbell picker have no TestOpenWindow name: tap them, then .Look().
local Check = {}
local RS, Players = game:GetService("ReplicatedStorage"), game:GetService("Players")
local player = Players.LocalPlayer
local gui = player.PlayerGui
local LEAVE = { TopbarStandard = true, TopbarCentered = true, TouchGui = true, Chat = true, BubbleChat = true, Freecam = true, AdminPanel = true }
local WINDOWS = { "", "Store", "DailyQuests", "Inventory", "Emotes", "MusclesScreen", "Christmas", "XmasPass", "Trainers", "Ranks", "Road", "StarTrack", "Profile", "Settings", "Codes", "Updates", "Crew", "PumpShop",
	"MealShop", "ArmLadder", "StarterPack", "WinterLifts", "LaunchInfo", "LikeReward", "AuraRoll", "GeneticsScreen", "SpurtNeeds" }
local function old()
	local Art, OLD = require(RS.Shared.Config.IconArt), {} -- pictures only the old look uses
	for _, set in ipairs({ Art.Pack, Art.Own }) do for name, id in pairs(set) do OLD[string.match(tostring(id), "%d+") or ""] = name end end
	OLD[string.match(Art.Shape.relief or "", "%d+") or ""] = "relief"
	for digits, name in pairs(Art.Old2New()) do OLD[digits] = name .. " (bought or older icon)" end
	for _, id in pairs(Art.Real) do OLD[string.match(id, "%d+") or ""] = nil end
	OLD[""] = nil
	return OLD
end
local function seen(o)
	local at = o
	while at and at ~= gui do
		if at:IsA("GuiObject") and not at.Visible or at:IsA("LayerCollector") and not at.Enabled or at:IsA("CanvasGroup") and at.GroupTransparency > 0.95 then return false end
		at = at.Parent
	end
	return o.AbsoluteSize.X > 1
end
function Check.Look()
	local OLD, left, n = old(), {}, 0
	for _, screen in ipairs(gui:GetChildren()) do
		if not screen:IsA("LayerCollector") or LEAVE[screen.Name] or not screen.Enabled then continue end
		for _, o in ipairs(screen:GetDescendants()) do
			if not o:IsA("GuiObject") or not seen(o) then continue end
			n += 1
			local why
			if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and o.TextTransparency < 0.95 then
				if not string.find(o.FontFace.Family, "Oswald") then why = "letters " .. (string.match(o.FontFace.Family, "([%w]+)%.json") or "?")
				elseif not o.TextFits and (o.TextBounds.X > o.AbsoluteSize.X + 3 or o.TextBounds.Y > o.AbsoluteSize.Y + 4) then why = "cut text '" .. string.sub(o.ContentText, 1, 24) .. "'" end
			elseif (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageTransparency < 0.95 then
				local was = OLD[string.match(o.Image, "%d+") or ""]
				if was and not (screen.Name == "Settings" and o.AbsoluteSize.X < 34) then why = "old picture " .. was end -- (Settings keeps its gold line icons, 27 Dec)
			end
			if why then left[screen.Name .. "/" .. o.Name .. ": " .. why] = true end
		end
	end
	local out = {}
	for line in pairs(left) do table.insert(out, line) end
	table.sort(out)
	return out, n
end
function Check.Play()
	local t = os.clock()
	while player:GetAttribute("AutoPlay") == nil and os.clock() - t < 40 do task.wait(0.2) end
	task.wait(1)
	if player:GetAttribute("MenuPlayed") ~= true then player:SetAttribute("PlayPressed", true) end
	while player:GetAttribute("MenuPlayed") ~= true and os.clock() - t < 60 do task.wait(0.2) end
	task.wait(4)
	return player:GetAttribute("MenuPlayed") == true
end
function Check.Shut()
	require(RS.Shared.UI.UIBus).CloseAllPanels()
	-- (Genetics is not in that list: without this its camera stays and looks like a frozen game)
	local gene = gui:FindFirstChild("GeneticsScreen")
	if gene and gene.Enabled then player:SetAttribute("OnMachine", true) task.wait(0.5) player:SetAttribute("OnMachine", nil) end
	workspace:SetAttribute("TestOpenWindow", "-")
	workspace:SetAttribute("TestOpenWindow", "")
	task.wait(0.4)
end
function Check.Open(name)
	Check.Shut()
	if name == "" then return true end
	workspace:SetAttribute("TestOpenWindow", name)
	task.wait(1.2)
	return player:GetAttribute("WindowOpen") == true or (gui:FindFirstChild(name) and gui[name]:IsA("ScreenGui") and gui[name].Enabled) or false
end
function Check.Run(names, lines)
	assert(player:GetAttribute("MenuPlayed") == true, "first .Play(): the title is still up")
	local bad, sheet = 0, {}
	for _, name in ipairs(names or WINDOWS) do
		local open = Check.Open(name)
		local left, n = Check.Look()
		if not open then table.insert(left, 1, "DID NOT OPEN") end
		if #left > 0 then bad += 1 end
		table.insert(sheet, string.format("%s %s (%d)%s", if #left == 0 then "PASS" else "FAIL", if name == "" then "walking" else name, n, if #left > 0 then ": " .. table.concat(left, "; ", 1, math.min(#left, lines or 4)) .. (if #left > (lines or 4) then " +" .. #left - (lines or 4) else "") else ""))
	end
	Check.Shut()
	for name, id in pairs(require(RS.Shared.Config.IconArt).Real) do if id == "" then bad += 1 table.insert(sheet, "FAIL no id: " .. name) end end
	table.insert(sheet, if bad == 0 then "LOOK A: PASS" else "LOOK A: FAIL, " .. bad)
	return table.concat(sheet, "\n")
end
return Check
