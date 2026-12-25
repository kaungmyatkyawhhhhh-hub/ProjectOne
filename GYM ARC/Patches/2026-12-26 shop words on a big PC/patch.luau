-- THE SHOP'S WORDS ON A BIG PC (26 Dec, menus). Every word has a largest size (UITextSizeConstraint), and Roblox counts it in screen
-- px: UIScale doesn't touch it. So at 1920 x 1080 the cards were twice as big and the words were not. Now it grows with the window.
-- Only the Shop, only above scale 1, never on a phone. One script: Shared.UI.GlowStore. Run in Edit (with the Founder lock); it writes
-- nothing if the old text is missing or there twice. Way back: UNDO = true.
local UNDO = false
local OLD = "\t\tui = new\n\t\tif on then GuiService.SelectedObject = stage:FindFirstChild(on, true)"
local NEW = [[
		-- (26 Dec) a word's largest size is in screen px: on a big PC it grows with the window, so the words fill their cards as on a small one
		local fit = stage:FindFirstChildOfClass("UIScale")
		local grown = s.scale * (if fit then fit.Scale else 1)
		if grown > 1 and not s.phone then
			for _, limit in ipairs(stage:GetDescendants()) do
				if limit:IsA("UITextSizeConstraint") then limit.MaxTextSize = math.floor(limit.MaxTextSize * grown + 0.5) end
			end
		end
]] .. OLD
local function patched(source: string, undo: boolean): string
	local old, new = if undo then NEW else OLD, if undo then OLD else NEW
	local a, b = string.find(source, old, 1, true)
	assert(a and b and not string.find(source, old, b + 1, true), "old text missing or there twice, nothing written")
	assert(undo or not string.find(source, NEW, 1, true), "already in")
	return string.sub(source, 1, a - 1) .. new .. string.sub(source, b + 1)
end
if game == nil then return { patched = patched } end -- (offline test)
local target = game:GetService("ReplicatedStorage").Shared.UI.GlowStore
local source = patched(target.Source, UNDO)
assert(loadstring(source), "does not compile, nothing written")
target.Source = source
return ("GlowStore ok, %d characters"):format(#source)
