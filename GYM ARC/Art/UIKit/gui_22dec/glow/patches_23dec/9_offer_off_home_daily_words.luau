-- 9. Two faults seen in Play on v4754 (phone and PC). Run in Edit, once, on v4754 or later. All or nothing.
-- a) GYM BUDDY, COME BACK and "Your friend is lifting" also step away for HOME and the other full screens (not Kit windows).
-- b) DAILY WORKOUT and the other small cards on the right: words, count and bar stop before the minus and arrow buttons.
local UI = game.ReplicatedStorage.Shared.UI
local PADDING = { 'PaddingRight = UDim.new(0, 9), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 5) }), -- (28 Nov',
	'PaddingRight = UDim.new(0, 9 + 24), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 5) }), -- (23 Dec: 24 = the two small buttons on the right) (28 Nov' }
local LINES = { "MaxSize = Vector2.new(math.huge, 28), Parent = text }) -- (two lines at most)", "MaxSize = Vector2.new(math.huge, 42), Parent = text }) -- (three lines at most: the words are narrower since 23 Dec)" }
local TITLE = { "Size = UDim2.new(1, -titleX - 44, 1, 0)", "Size = UDim2.new(1, -titleX - 26, 1, 0)" } -- (the count, "1 / 3", needs about 21)
local WINTER = { "-17 - 40", "-17 - 33" }
local C = game.StarterPlayer.StarterPlayerScripts
local EDITS = {
	[C.AdventClient] = { WINTER },
	[C.AdventClient.Round2] = { WINTER },
	[UI.MiniOffer] = {
		{ 'local function windowUp(): boolean return player:GetAttribute("WindowOpen") == true end\n', [[
local function windowUp(): boolean -- (HOME and the other full screens are not Kit windows)
			local screens = player:FindFirstChild("PlayerGui")
			local home = screens and screens:FindFirstChild("HomeMenu")
			return player:GetAttribute("WindowOpen") == true or (home ~= nil and home.Enabled) or (screens ~= nil and require(script.Parent.UIBus).CoverOpen(screens))
		end
]] },
		{ [[
		player:GetAttributeChangedSignal("WindowOpen"):Connect(function()
			if windowUp() and showing then
				local rest = math.max(endsAt - os.clock(), 6)
				hide()
				if not cameBack then cameBack = true waitFor(rest) end
			end
		end)
]], [[
		local function stepAway()
			if showing and windowUp() then
				local rest = math.max(endsAt - os.clock(), 6)
				hide()
				if not cameBack then cameBack = true waitFor(rest) end
			end
		end
		player:GetAttributeChangedSignal("WindowOpen"):Connect(stepAway)
		local plainShow = show
		show = function(seconds)
			plainShow(seconds)
			task.spawn(function() while showing do task.wait(0.2) stepAway() end end)
		end
]] },
	},
	[UI.RightColumn] = { PADDING, LINES, TITLE },
	[UI.RightColumn.Round2] = { PADDING, LINES, TITLE },
}
local todo, out, problems = {}, {}, {}
for s, list in pairs(EDITS) do
	local src = s.Source
	for n, pair in ipairs(list) do
		local a, b = src:find(pair[1], 1, true)
		if not a or src:find(pair[1], b + 1, true) then table.insert(problems, s.Name .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		else src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1) end
	end
	local ok, err = loadstring(src)
	if not ok then table.insert(problems, s.Name .. " does not compile: " .. tostring(err)) end
	table.insert(todo, { s, src })
end
assert(#problems == 0, "nothing was changed:\n" .. table.concat(problems, "\n"))
for _, t in ipairs(todo) do t[1].Source = t[2] table.insert(out, t[1].Name) end
return table.concat(out, "\n")
