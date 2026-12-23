-- 8. Two faults onboarding saw. Run in Edit, once. All or nothing. Both looks.
-- a) The first trainer card ran under the ROLL AGAIN bar on a phone: it was sized for a screen about 600 high (seen on
--    a simulated phone; a fake 800x600 or the old window size, not known which). The card is now measured from the real screen.
-- b) Dex's Inventory tour ("Boosts you get land here") started on the Auras tab. It waits for the Items tab.
local EDITS = {
	[game.StarterPlayer.StarterPlayerScripts.TrainerClient] = { { "\tlocal units = rollRoot.AbsoluteSize / s\n", [[
	-- (23 Dec: not AbsoluteSize, a screen shown for the first time can still give a wrong, taller size)
	local size = rollRoot.Size
	local units = if size.X.Scale == 0 then Vector2.new(size.X.Offset, size.Y.Offset)
		else require(game:GetService("ReplicatedStorage").Shared.UI.Layout).Screen() / s
]] } },
	[game.ReplicatedStorage.Shared.Config.Guides] = { { '{ id = "Inventory", gui = "Inventory", steps', '{ id = "Inventory", gui = "Inventory", when = "Root.Group.Panel.Body.Items", steps' } },
}
local out = {}
for scr, list in EDITS do
	local src = scr.Source
	for _, e in list do
		local a, b = src:find(e[1], 1, true)
		assert(a and not src:find(e[1], b + 1, true), scr.Name .. ": text not found exactly once: " .. e[1])
		src = src:sub(1, a - 1) .. e[2] .. src:sub(b + 1)
	end
	assert(loadstring(src), scr.Name .. " does not compile")
	out[scr] = src
end
for scr, src in out do scr.Source = src print(scr.Name) end
