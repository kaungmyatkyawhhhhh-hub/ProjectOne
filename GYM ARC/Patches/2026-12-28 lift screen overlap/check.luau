-- Run in Play, Client, while the lift screen is up (picking or lifting). Measures the real pieces, in the drawing's px.
-- Returns "PASS ..." or the list of faults. Run for each TestPhoneSize (568x320, 844x390, 1024x768, window) and both screens.
local gui = game.Players.LocalPlayer.PlayerGui.LiftSoul
local screen = gui.Screen
local k = screen.AbsoluteSize.X / screen.Size.X.Offset
local left = screen.LeftSide
local me = left.Me
local function r(o) local p, s = (o.AbsolutePosition - screen.AbsolutePosition) / k, o.AbsoluteSize / k return { x = p.X, y = p.Y, x2 = p.X + s.X, y2 = p.Y + s.Y } end
local function hit(a, b, gap) return a.x < b.x2 + gap and b.x < a.x2 + gap and a.y < b.y2 + gap and b.y < a.y2 + gap end
local face = r(me)
local scale = (face.x2 - face.x) / 126
local cx, cy, radius = (face.x + face.x2) / 2, (face.y + face.y2) / 2, (face.x2 - face.x) / 2
local ring = radius + 10 * scale
local function nearest(a) return math.sqrt((math.clamp(cx, a.x, a.x2) - cx) ^ 2 + (math.clamp(cy, a.y, a.y2) - cy) ^ 2) end
local flame, word = r(left.PumpFlame), r(left.Pump)
local textW = left.Pump.TextBounds.X / k
local words = { x = word.x, y = word.y, x2 = word.x + textW, y2 = word.y2 }
local plate, auto = r(me.Number), r(left.Auto)
local lock, autoWord = r(left.Auto.Lock), r(left.Auto:FindFirstChildWhichIsA("TextLabel"))
local bad = {}
local function want(ok, text) if not ok then table.insert(bad, text) end end
want(nearest(flame) >= ring + 3, string.format("heart on the face ring (%.0f px inside)", ring + 3 - nearest(flame)))
want(nearest(words) >= ring + 3, "pump words on the face ring")
want(words.x - flame.x2 >= 5, string.format("heart and words gap %.0f, want 5", words.x - flame.x2))
for i, d in ipairs(me.Sweat:GetChildren()) do
	local a = r(d) local dx, dy, h = (a.x + a.x2) / 2 - cx, (a.y + a.y2) / 2 - cy, (a.x2 - a.x) / 2 * 1.15
	want(math.sqrt(dx * dx + dy * dy) + h <= radius - 3, "sweat drop " .. i .. " sticks out of the face circle")
end
local acx, acy, reach = (auto.x + auto.x2) / 2, (auto.y + auto.y2) / 2, 0 -- AUTO is a CIRCLE: its square let the padlock poke out
for _, part in ipairs(left.Auto.Lock:GetDescendants()) do
	if part:IsA("GuiObject") then
		local q = r(part) local rad = math.min(q.x2 - q.x, q.y2 - q.y) * 0.25
		for _, px in ipairs({ q.x + rad, q.x2 - rad }) do for _, py in ipairs({ q.y + rad, q.y2 - rad }) do reach = math.max(reach, math.sqrt((px - acx) ^ 2 + (py - acy) ^ 2) + rad) end end
	end
end
want(reach <= (auto.x2 - auto.x) / 2, "padlock sticks out of the AUTO circle")
want(lock.x2 - lock.x <= 28, "padlock too big")
want(plate.y >= face.y2 - 8 * scale, string.format("energy box covers the face (%.0f px)", face.y2 - 8 * scale - plate.y))
want((plate.y2 + 3 * scale) * k + screen.AbsolutePosition.Y <= workspace.CurrentCamera.ViewportSize.Y + 1, "energy box off the screen")
for name, other in pairs({ words = words, heart = flame }) do
	want(not hit(other, auto, 2) and not hit(other, autoWord, 0), name .. " on AUTO")
	local shelf = screen:FindFirstChild("Pick") and screen.Pick.Visible and screen.Pick:FindFirstChild("Shelf")
	if shelf then want(not hit(other, r(shelf), 0), name .. " on the plate shelf") end
end
-- anything else drawn in this corner (answers "what is the round thing behind the face?")
local others = {}
for _, g in ipairs(game.Players.LocalPlayer.PlayerGui:GetDescendants()) do
	if g:IsA("GuiObject") and not g:IsDescendantOf(left) then
		local shown, p = true, g
		while p and p:IsA("GuiObject") do if not p.Visible then shown = false end p = p.Parent end
		local sg = g:FindFirstAncestorWhichIsA("ScreenGui")
		if shown and sg and sg.Enabled and (g.BackgroundTransparency < 1 or (g:IsA("ImageLabel") and g.ImageTransparency < 0.9 and g.Image ~= "")) and g.Name ~= "TopShade" then
			local q, s = g.AbsolutePosition, g.AbsoluteSize
			local o = { x = q.X, y = q.Y, x2 = q.X + s.X, y2 = q.Y + s.Y }
			local mine = { x = face.x * k + screen.AbsolutePosition.X, y = face.y * k + screen.AbsolutePosition.Y, x2 = face.x2 * k + screen.AbsolutePosition.X, y2 = face.y2 * k + screen.AbsolutePosition.Y }
			if s.X < 500 and hit(o, mine, 0) then table.insert(others, g:GetFullName():match("PlayerGui%.(.+)")) end
		end
	end
end
return (if #bad == 0 then "PASS" else "FAIL " .. table.concat(bad, "; ")) .. " | other screen pieces behind the face: " .. (if #others == 0 then "none" else table.concat(others, ", "))
