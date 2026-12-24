-- WALKING SCREEN BUTTONS check (25 Dec, owner "Use A"). Run in a Play (Client) through MCP execute_luau, on temporary data, with no window open.
-- Must FAIL on v4878 (red bag button, grey dumbbell, own backpack, three gems), PASS after it.
local UI = game.Players.LocalPlayer.PlayerGui
local BASKET, DUMBBELL = "88678567800678", "118330562502493" -- (the two uploads of 25 Dec)
local WANT = { { "Store", BASKET, "Shop", "Store" }, { "Muscles", DUMBBELL, "Body", "MusclesScreen" }, { "Inventory", "79466628555036", "Items", "Inventory" }, { "Menu", "88251876852077", "More" } }
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local function shown(d) while d and not d:IsA("LayerCollector") do if d:IsA("GuiObject") and not d.Visible then return false end d = d.Parent end return d ~= nil and d.Enabled end
local seen = {}
for _, w in WANT do
	local button = nil
	for _, d in UI:GetDescendants() do if d.Name == w[1] and d:IsA("GuiButton") and d:FindFirstChild("Face") and d.Face:FindFirstChild("Icon") and d.Face:FindFirstChild("Label") then button = d break end end
	if not button then say(false, w[3] .. ": no button") continue end
	local face = button.Face
	local icon, fill, word = face.Icon, face:FindFirstChild("Fill"), face.Label
	say(string.find(icon.Image, w[2], 1, true) ~= nil and icon.IsLoaded, w[3] .. " icon " .. icon.Image .. " loaded " .. tostring(icon.IsLoaded))
	say(not seen[icon.Image], w[3] .. ": a picture of its own")
	seen[icon.Image] = true
	say(face:FindFirstChild("Relief", true) == nil, w[3] .. ": no weight plate behind the icon")
	say(icon.AbsolutePosition.Y + icon.AbsoluteSize.Y <= word.AbsolutePosition.Y + 1.5, w[3] .. ": the icon ends above the word")
	if w[1] == "Store" and fill then
		local c = fill:FindFirstChildOfClass("UIGradient").Color.Keypoints[2].Value
		say(c.R > 0.9 and c.G > 0.6 and c.B < 0.2, "Shop is gold, main colour #" .. c:ToHex())
	end
end
-- the same picture in the title bar of the window
for _, w in WANT do
	if not w[4] then continue end -- (More opens by its button only: look at it by hand)
	workspace:SetAttribute("TestOpenWindow", "")
	task.wait(0.6)
	workspace:SetAttribute("TestOpenWindow", w[4])
	task.wait(2)
	local ok, found = false, "none"
	for _, d in UI:GetDescendants() do
		if d:IsA("ImageLabel") and shown(d) and (d.Name == "TitleIcon" or d.Name == "BandIcon" or d.Name == "TitleArt") then
			found = d.Name .. " " .. d.Image
			if string.find(d.Image, w[2], 1, true) then ok = true break end
		end
	end
	say(ok, w[3] .. " title bar: " .. found)
end
workspace:SetAttribute("TestOpenWindow", "")
return (if bad == 0 then "ALL PASS\n" else bad .. " FAIL\n") .. table.concat(out, "\n")
