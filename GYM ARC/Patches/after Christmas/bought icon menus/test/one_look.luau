-- ONE LOOK check. Run in a Play (Client) through MCP execute_luau, on temporary data. Opens every window and says PASS or FAIL for each.
-- FAIL: a word in another letter style, no steel surface of ours, a light ray, or a coloured stud plate from the packs. Must FAIL with Config/GlowUI IconRest = false.
local Shared = game.ReplicatedStorage.Shared
local Art, Glow = require(Shared.Config.IconArt), require(Shared.UI.Glow)
local you = game.Players.LocalPlayer
local all = you.PlayerGui
local RAYS = {}
for _, set in { Art.Shape, Glow.Art } do for name, id in set do if string.find(string.lower(name), "ray") or string.find(string.lower(name), "burst") then RAYS[id] = name end end end
for _, id in { "103636065559879", "81830109060357", "86858601572392", "137707277473864", "108905013997821", "119799434717551", "87140139650976", "139803040080540", "107302177992670", "109674139313437", "116953938622323", "137341489257396", "111650198313825", "91670010831646", "72330459516867" } do RAYS["rbxassetid://" .. id] = "stud plate" end
local OURS = { [Art.Shape.brushed] = true, [Art.Shape.rubber] = true }
local function shown(item, root) while item and item ~= root do if item:IsA("GuiObject") and not item.Visible then return false end item = item.Parent end return item == root end
local function judge(root)
	local words, other, steel, wrong, say = 0, 0, 0, {}, {}
	for _, d in root:GetDescendants() do
		if d:IsA("GuiObject") and shown(d, root) then
			if d:IsA("TextLabel") and string.find(d.Text, "%w") and d.TextTransparency < 1 then
				words += 1
				if not string.find(d.FontFace.Family, "LuckiestGuy") then other += 1 if #say < 3 then table.insert(say, d.Text) end end
			elseif d:IsA("ImageLabel") and d.ImageTransparency < 1 then
				if OURS[d.Image] then steel += 1 end
				if RAYS[d.Image] then table.insert(wrong, RAYS[d.Image]) end
			end
		end
	end
	return other == 0 and steel > 0 and #wrong == 0, string.format("%d words, %d in other letters %s, %d steel, %s", words, other, table.concat(say, " / "), steel, if #wrong > 0 then "RAYS OR STUDS " .. table.concat(wrong, ",") else "no rays")
end
local out, bad = {}, 0
for _, name in { "MoreMenu", "Store", "Inventory", "DailyQuests", "Christmas", "WinterLifts", "XmasPass", "StarTrack", "Road", "Ranks", "Trainers", "Emotes", "Codes", "Settings", "LikeReward", "MusclesScreen", "AuraRoll", "PumpShop", "MealShop", "SpurtNeeds", "Profile", "Updates", "GeneticsScreen", "Crew" } do
	workspace:SetAttribute("TestOpenWindow", "")
	task.wait(0.4)
	workspace:SetAttribute("TestOpenWindow", name)
	task.wait(1.6)
	local plate, flat = all:FindFirstChild("MenuPlate"), all:FindFirstChild(name)
	local root = plate or (if flat and flat.Enabled then flat else nil)
	local ok, text = false, "did not open"
	if root then ok, text = judge(root) end
	if not ok then bad += 1 end
	table.insert(out, (if ok then "PASS " else "FAIL ") .. name .. (if plate then " (tilts): " else " (flat): ") .. text)
end
workspace:SetAttribute("TestOpenWindow", "")
return bad .. " of 24 fail\n" .. table.concat(out, "\n")
