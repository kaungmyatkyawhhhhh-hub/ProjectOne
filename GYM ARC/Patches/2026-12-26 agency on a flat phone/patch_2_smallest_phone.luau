-- TRAINER AGENCY, THE SMALLEST PHONE (26 Dec, menus; after patch.luau). On 568 x 320 the two rows gave 63 px cards, too low for the
-- chance. Now a screen whose cards would be under 70 px gets the one row too, about 100 px high. One script: TrainerClient.
-- Run in Edit (with the Founder lock); nothing is written if an old text is missing or there twice. Way back: UNDO = true.
local UNDO = false
local EDITS = {
	{ "\t\tmodal.pool.oneRow = half < 90 and wide >= 80\n",
		"\t\tlocal px = math.max(Kit.Scale() * Kit.PanelScale, 0.3)\n\t\tmodal.pool.oneRow = (half < 90 or tile * px < 70) and wide >= 80 -- (under 66 px a card drops the chance: every player must see it)\n" },
	{ "math.clamp(2 * half + CELL_GAP, 96, 126) end", "math.clamp(2 * half + CELL_GAP, 96, math.max(126, math.floor(100 / px))) end" },
}
local function patched(source: string, undo: boolean): string
	for i, edit in ipairs(EDITS) do
		local old, new = edit[if undo then 2 else 1], edit[if undo then 1 else 2]
		local a, b = string.find(source, old, 1, true)
		assert(a and b and not string.find(source, old, b + 1, true), ("edit %d: old text missing or there twice, nothing written"):format(i))
		source = string.sub(source, 1, a - 1) .. new .. string.sub(source, b + 1)
	end
	return source
end
if game == nil then return { patched = patched } end -- (test_2.luau)
local target = game:GetService("StarterPlayer").StarterPlayerScripts.TrainerClient
local source = patched(target.Source, UNDO)
assert(loadstring(source), "does not compile, nothing written")
target.Source = source
return ("TrainerClient ok, %d characters"):format(#source)
