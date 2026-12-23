-- 11. "You can afford: ..." stayed up for good after a boss win. Run in Edit, once. All or nothing. No uploads. Both looks.
-- Why: a win scene hides every screen and puts it back later. The note's 6 seconds ended while it was hidden, so putting it back showed it with no timer.
-- Now the button itself goes away when its time is up, and it steps aside for HOME, windows and full screens.
local S = game.StarterPlayer.StarterPlayerScripts.PumpShopClient
local EDITS = {
	{ "\t\t\taffordButton.Visible = not UIBus.TopBusy()\n", [[
			local home = player.PlayerGui:FindFirstChild("HomeMenu")
			affordButton.Visible = not (UIBus.TopBusy() or player:GetAttribute("WindowOpen") == true or (home ~= nil and home.Enabled) or UIBus.CoverOpen(player.PlayerGui))
]] },
	{ "\t\tif affordToken == mine then affordGui.Enabled = false end\n", "\t\tif affordToken == mine then affordGui.Enabled, affordButton.Visible = false, false end\n" },
}
assert(game.PlaceId == 80031260599632, "wrong place")
local src = S.Source
for n, pair in ipairs(EDITS) do
	local a, b = src:find(pair[1], 1, true)
	assert(a and not src:find(pair[1], b + 1, true), "nothing was changed: edit " .. n .. " matches " .. (if a then "twice" else "never"))
	src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1)
end
local ok, err = loadstring(src)
assert(ok or not loadstring(S.Source), "nothing was changed: " .. tostring(err))
S.Source = src
return "PumpShopClient"
