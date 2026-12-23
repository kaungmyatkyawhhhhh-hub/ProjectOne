-- Run in Edit, after v4742. Three faults from onboarding's check. Compiles everything before writing; changes nothing if one edit doesn't fit.
-- 1 Top Lifters closes when a window opens and stays inside the phone's safe area. 2 The Store title steps aside when the tabs need its room.
-- 3 The "New: ... unlocked" box is hidden for real after it fades (its outline is not part of the fade).
local P = game.StarterPlayer.StarterPlayerScripts
local EDITS = {
	[P.LeaderboardClient] = {
		{ "\tpanel.Position = UDim2.fromOffset(right, top)\n",
			"\t-- (23 Dec) `right` is measured on the whole screen, the gui starts after the phone's notch: without this it ran off the edge\n"
			.. "\tpanel.Position = UDim2.fromOffset(math.min(right - gui.AbsolutePosition.X, gui.AbsoluteSize.X - 6), top)\n" },
		{ "local function setOpen(on)\n\tif open == on then return end\n",
			"local function setOpen(on)\n\tif on and player:GetAttribute(\"WindowOpen\") == true then return end -- (never over a window: it hid the X)\n\tif open == on then return end\n" },
		{ "\t\trefresh()\n\t\tgui.Enabled = true\n",
			"\t\tgui.Enabled = true -- (first: a gui that is off reports a false size)\n\t\trefresh()\n\t\ttask.defer(refresh)\n" },
		{ "ranksButton.Activated:Connect(function()\n",
			"player:GetAttributeChangedSignal(\"WindowOpen\"):Connect(function()\n\tif player:GetAttribute(\"WindowOpen\") == true then setOpen(false) end\nend)\nranksButton.Activated:Connect(function()\n" },
	},
	[P.UnlockGateClient] = {
		{ "card.GroupTransparency = 1\ncard.Parent = root\n", "card.GroupTransparency = 1\ncard.Visible = false -- (its outline is not part of the fade: hide the card itself)\ncard.Parent = root\n" },
		{ "\tgui.Enabled = true\n\tcard.Position = UDim2.new(0.5, 0, 0, 50)\n", "\tgui.Enabled = true\n\tcard.Visible = true\n\tcard.Position = UDim2.new(0.5, 0, 0, 50)\n" },
		{ "\t\tout.Completed:Wait()\n\t\tgui.Enabled = false\n", "\t\tout.Completed:Wait()\n\t\tcard.Visible = false\n\t\tgui.Enabled = false\n" },
	},
	[game.ReplicatedStorage.Shared.UI.GlowStore] = {
		{ "\t\tGlow.Text(stage, \"Store\",", "\t\tlocal title = Glow.Text(stage, \"Store\"," },
		{ "\t\tGlow.Glass(row, 0.8)\n\t\tlocal tx = 5\n",
			"\t\tGlow.Glass(row, 0.8)\n\t\ttitle.Visible = x - gap - tw >= titleX + widthOf(\"Store\", if ph then 26 else 40) + 6 -- (narrow phone: the tabs need the room)\n\t\tlocal tx = 5\n" },
	},
}
local todo, out = {}, {}
for s, list in pairs(EDITS) do
	local src = s.Source
	for n, pair in ipairs(list) do
		local a, b = src:find(pair[1], 1, true)
		assert(a and not src:find(pair[1], b + 1, true), s.Name .. " edit " .. n .. " matches " .. (if a then "twice" else "never") .. ": nothing was changed")
		src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1)
	end
	local ok, err = loadstring(src)
	assert(ok, s.Name .. " does not compile, nothing was changed: " .. tostring(err))
	table.insert(todo, { s, src })
end
for _, t in ipairs(todo) do t[1].Source = t[2] table.insert(out, t[1].Name) end
return table.concat(out, "\n")
