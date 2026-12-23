-- Run in Play on the Client. Real clicks first: open Top Lifters, then open the Store (new look on, phone size too). Must FAIL before patch 3, PASS after.
local p = game.Players.LocalPlayer
local pg = p.PlayerGui
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local lb = pg.Leaderboard
say(not (lb.Enabled and p:GetAttribute("WindowOpen") == true), "Top Lifters is not over an open window")
if lb.Enabled then
	local q = lb.Panel
	say(q.AbsolutePosition.X + q.AbsoluteSize.X <= lb.AbsolutePosition.X + lb.AbsoluteSize.X, "Top Lifters stays inside the safe area")
end
local c = pg.UnlockBanner:FindFirstChild("Card", true)
say(not (c.Visible and c.GroupTransparency > 0.98), "no empty unlock box")
local seen = false
for _, stage in ipairs(pg:GetDescendants()) do
	if stage.Name == "Stage" and stage:FindFirstChild("Coins") and stage:FindFirstChild("Tabs") and stage:FindFirstChild("Title") then
		seen = true
		local t = stage.Title
		local k = t.AbsoluteSize.X / math.max(t.Size.X.Offset, 1)
		say(not t.Visible or t.AbsolutePosition.X + t.TextBounds.X * math.min(k, 1) <= stage.Tabs.AbsolutePosition.X, "Store title is clear of the tabs")
	end
end
table.insert(out, if seen then "Store was open" else "NOTE Store not open: title not checked")
return (if bad == 0 then "PASS\n" else "FAIL\n") .. table.concat(out, "\n")
