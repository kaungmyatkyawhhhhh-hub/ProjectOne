-- 12. Four faults from the first-ten-minutes check of v4778. Run in Edit, once. All or nothing. No uploads.
-- a) Ready to grow while still on a machine: the goal pill said "Tap GROW" with no GROW button there, and a tap teleported you to the bench.
--    Now the pill IS the button: "Tap to GROW", and the tap grows you (gets you off the machine first, like the GROW button does).
-- b) Sam's F prompt flickered: refreshStage switched it on, tick switched it off, twice a second. Now tick alone decides, refreshStage follows.
--    Sam's stays ON while the open tutorial steps lead (coordinator, 23 Dec); the other bosses still wait for the end of the tutorial.
-- c) The cards nobody asked for (Gym Buddy, Come back, Join friend) covered the player on a phone. There they now sit in the top lane; the goal pill steps aside.
-- d) Old look, phone: the tutorial's hint lay over the Growth Spurt card. Now it stops before the card.
local UI = game.ReplicatedStorage.Shared.UI
local C = game.StarterPlayer.StarterPlayerScripts
local PATCH = {
	{ C.ProgressClient.Round2, {
		{ "local function firstGrowthAction(): boolean\n", [[
do -- (23 Dec) the goal pill's tap when you are ready, on a machine or off it: the same as the GROW button
	local tappedAt = -math.huge
	UIBus.GrowNow = function()
		if os.clock() - tappedAt < 1.5 then return end
		tappedAt = os.clock()
		Audio.PlayUI("Click")
		if hallReady then UIBus.OpenHallChoice:Fire() elseif ready then growNow() end
	end
end
local function firstGrowthAction(): boolean
]] },
	} },
	{ UI.GlowWalk, {
		{ [[{ key = "grow", say = "Tap GROW", where]], [[{ key = "grow", say = if player:GetAttribute("LiftHud") == true then "Tap to GROW" else "Tap GROW", where]] },
		{ "\tgo = if inTutorial and action then action elseif", "\tgo = if o.key == \"grow\" and UIBus.GrowNow then UIBus.GrowNow elseif inTutorial and action then action elseif" },
		{ "local function talk(): boolean return bubbleUp or captionUp() or", "local function talk(): boolean return bubbleUp or captionUp() or require(script.Parent.MiniOffer).OnTop() or" },
	} },
	{ C.StoryClient, {
		{ "\t\tentry.prompt.Enabled = want and not (inMatch and inMatch.id == id)\n", "\t\tentry.onStage = want\n\t\tentry.prompt.Enabled = want and entry.promptOk == true and not (inMatch and inMatch.id == id) -- (23 Dec: tick decides, this never switches it on against it)\n" },
		{ "\t\tif entry.prompt then entry.prompt.Enabled = storyReady and", "\t\tif entry.prompt then entry.promptOk = entry.onStage == true and (storyReady or (id == \"Benny\" and not UIBus.InTutorial())) and" },
		{ [[and not (id ~= "Benny" and UIBus.InTutorialChapter()) end --]], [[and not (id ~= "Benny" and UIBus.InTutorialChapter()) entry.prompt.Enabled = entry.promptOk end --]] },
	} },
	{ UI.MiniOffer, {
		{ "function MiniOffer.AnyShowing(): boolean return next(live) ~= nil end\n", [[
function MiniOffer.AnyShowing(): boolean return next(live) ~= nil end
-- (23 Dec) a card up in the phone's top lane (the goal pill steps aside for it)
function MiniOffer.OnTop(): boolean
	for offer in pairs(live) do if offer.onTop then return true end end
	return false
end
]] },
		{ "\tlocal single = #spec.buttons == 1\n", "\tlocal single = #spec.buttons == 1\n\tlocal cardW = CARD_W\n" },
		{ "local scale = card.AbsoluteSize.X / CARD_W\n", "local scale = card.AbsoluteSize.X / cardW\n" },
		{ "\t\t\tcard.Size = UDim2.fromOffset(CARD_W, math.max(68, textBottom + 12))\n", "\t\t\tcard.Size = UDim2.fromOffset(cardW, math.max(68, textBottom + 12))\n" },
		{ "\t\t\tcard.Size = UDim2.fromOffset(CARD_W, rowTop + 32 + 10)\n", "\t\t\tcard.Size = UDim2.fromOffset(cardW, rowTop + 32 + 10)\n" },
		{ "\tfunction api.SetTitle(t) title.Text", [[
	-- (23 Dec: GYM BUDDY lay over the player in the middle of a phone) a card nobody asked for sits under the money there, left of the growth card
	local function place()
		api.onTop = spec.waits == true and require(script.Parent.Glow).Screen().phone
		cardW = if api.onTop then 384 else CARD_W
		card.AnchorPoint = Vector2.new(0.5, if api.onTop then 0 else 1)
		if not api.onTop then card.Position = UDim2.new(0.5, 0, 1, -(barTop() + 6)) return end
		Kit.TopLaneGuis[spec.name] = true
		local scale = math.max(Kit.Scale(), 0.01)
		local wide = root.AbsoluteSize.X / scale
		local edge = require(script.Parent.RightColumn).CardLeft()
		local right = if edge then (edge - root.AbsolutePosition.X) / scale - 2 else wide
		card.Position = UDim2.fromOffset(math.max(math.min(wide / 2, right - cardW / 2), cardW / 2), Kit.UnderTopbar(root))
	end
	function api.SetTitle(t) title.Text]] },
		{ "\t\tcard.Position = UDim2.new(0.5, 0, 1, -(barTop() + 6))\n", "\t\tplace()\n" },
	} },
	{ UI.RightColumn, {
		{ "function RightColumn.IsCollapsed(): boolean\n", [[
-- (23 Dec) screen px of the left edge of what shows here (the card, or the fold tab), nil when nothing does
function RightColumn.CardLeft(): number?
	if not column then return nil end
	local gui = column:FindFirstAncestorOfClass("ScreenGui")
	if not gui or not gui.Enabled or eligibleCount == 0 or boardOpen then return nil end
	if isFolded() then return tab.AbsolutePosition.X + tab.AbsoluteSize.X - TAB.X * Kit.Scale() - 4 end
	return column.AbsolutePosition.X - cardOverhang * Kit.Scale()
end
function RightColumn.IsCollapsed(): boolean
]] },
	} },
	{ UI.Notify, {
		{ "\tband.Visible = bandText.Text ~= \"\" and", "\tplaceLane()\n\tband.Visible = bandText.Text ~= \"\" and" },
		{ "local function applyBand()\n", [[
-- in the middle, or left of the growth card when the card reaches in there (23 Dec: on a phone the hint lay over it)
local function placeLane()
	local root = band.Parent
	local scale = math.max(Kit.Scale(), 0.01)
	local edge = require(script.Parent.RightColumn).CardLeft()
	local over = if edge then (root.AbsolutePosition.X + root.AbsoluteSize.X / 2 - edge) / scale + band.Size.X.Offset / 2 + 8 else 0
	local goal = UDim2.new(0.5, -math.max(0, math.ceil(over)), 0, Notify.Top)
	if band.Position ~= goal then band.Position = goal end
end

local function applyBand()
]] },
		{ "local function placeLane()\n\tband.Position = UDim2.new(0.5, 0, 0, Notify.Top)\nend\n\n", "" },
	} },
}
assert(game.PlaceId == 80031260599632, "wrong place")
local out = {}
for _, item in ipairs(PATCH) do
	local s, src = item[1], item[1].Source
	for n, pair in ipairs(item[2]) do
		local a, b = src:find(pair[1], 1, true)
		assert(a and not src:find(pair[1], b + 1, true), "nothing was changed: " .. s:GetFullName() .. " edit " .. n .. " matches " .. (if a then "twice" else "never"))
		src = src:sub(1, a - 1) .. pair[2] .. src:sub(b + 1)
	end
	local ok, err = loadstring(src)
	assert(ok or not loadstring(s.Source), "nothing was changed: " .. s:GetFullName() .. ": " .. tostring(err))
	table.insert(out, { s, src })
end
for _, item in ipairs(out) do item[1].Source = item[2] end
return #out .. " scripts"
