-- ONE screen of the icon menus. Run in Studio (Edit) through MCP execute_luau after 0_modules.luau. Every piece must be found exactly once, else nothing is written.
local S = game:GetService("ReplicatedStorage").Shared
local C = game:GetService("StarterPlayer").StarterPlayerScripts
-- LAST SHORT TURN (25 Dec), live in v4994 with 18_tab_edge. The resize loop in Dress. (The refusal in the Christmas Pass and Starter Pack was tested first and already worked, so nothing was added there)
local PATCH = {
	-- (a) "Maximum event re-entrancy depth exceeded": a size event changed sizes, which fired the next. Now measured in the event, written once per frame in the layout step, as Theme.Overlay does
	{ S.UI.IconMenus.Dress, {
		{ "	if list then list:GetPropertyChangedSignal(\"AbsoluteContentSize\"):Connect(fit) end\n	local function watch(item) if item:IsA(\"TextLabel\") then item:GetPropertyChangedSignal(\"TextBounds\"):Connect(fit) end end\n",
			"	local LayoutStep = require(script.Parent.Parent.Layout)\n	local function later() LayoutStep.Dirty(fit) end -- (25 Dec: never write a size inside a size event)\n	if list then list:GetPropertyChangedSignal(\"AbsoluteContentSize\"):Connect(later) end\n	local function watch(item) if item:IsA(\"TextLabel\") then item:GetPropertyChangedSignal(\"TextBounds\"):Connect(later) end end\n" },
		{ "	button:GetPropertyChangedSignal(\"Size\"):Connect(fit)\n", "	button:GetPropertyChangedSignal(\"Size\"):Connect(later)\n" },
		{ "			button:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(function() local st = state[button] if st then st.refit(0) end end)\n",
			"			local LayoutStep = require(script.Parent.Parent.Layout)\n			local function resized() local st = state[button] if st and st.face.Parent then st.refit(0) end end\n			button:GetPropertyChangedSignal(\"AbsoluteSize\"):Connect(function() LayoutStep.Dirty(resized) end) -- (25 Dec: as above)\n" },
		{ "		w = math.ceil(w)\n		if math.abs(button.Size.X.Offset - w) > 0.5 then button.Size = UDim2.new(0, w, button.Size.Y.Scale, button.Size.Y.Offset) end\n",
			"		w = math.ceil(w - 0.05)\n		local more = button.Size.X.Offset - w\n		if more < -0.5 or more > 6 then button.Size = UDim2.new(0, w, button.Size.Y.Scale, button.Size.Y.Offset) end -- (25 Dec: a few px too wide is fine; shrinking by 1 to 5 px made the word and the button chase each other for ever)\n" },
	} },
}
local bad, ready = {}, {}
for _, item in ipairs(PATCH) do
	local where, src = item[1], item[1].Source
	for i, p in ipairs(item[2]) do
		local a, b = string.find(src, p[1], 1, true)
		if not a then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": not found")
		elseif string.find(src, p[2], 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": already in")
		elseif string.find(src, p[1], b + 1, true) then table.insert(bad, where:GetFullName() .. " piece " .. i .. ": found twice")
		else src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(bad, where:GetFullName() .. ": " .. tostring(err)) end
	table.insert(ready, { where, src })
end
if #bad > 0 then return "NOTHING WRITTEN\n" .. table.concat(bad, "\n") end
for _, r in ipairs(ready) do
	-- (a script over 200,000 letters cannot be set through .Source)
	if #r[2] >= 200000 then game:GetService("ScriptEditorService"):UpdateSourceAsync(r[1], function() return r[2] end) else r[1].Source = r[2] end
end
return "patched " .. #ready .. " scripts"
