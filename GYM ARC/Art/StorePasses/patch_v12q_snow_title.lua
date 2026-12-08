-- v12q (store-design, 7-8 Dec 2026): APPLIED 8 Dec ~04:30 UTC, saved v3130 (with v12r below). Prepared while Studio was frozen.
-- Founder: "hide the snow layer behind/over the preview area of the NORTH STAR window, and fit the gift picker title at all 7 sizes".
-- Apply in Edit with multi_edit, compile-check (loadstring), Play-test 844x390 ... 2560x1440, save.

---------------------------------------------------------------- 1. Kit.Modal title fit (ReplicatedStorage.Shared.UI.Kit)
-- WHY: the title is TextSize 30 + AutomaticSize X and never shrinks: "GIFT NORTH STAR (LIMITED)" ran under the X.
-- WHERE: right after `local close = Kit.CloseButton({ ... Parent = panel })` and the coins block, i.e. before
--        `local modal = { gui = gui, ... }`. Windows with tabs (Store) keep their title as is.
--[[
	-- (v12q, founder: the gift picker's "GIFT NORTH STAR (LIMITED" ran under the X) a title too wide for its header
	-- shrinks to fit left of the coins pill / X (never under 16), and grows back to 30 when there is room
	local function fitTitle()
		if spec.tabs or spec.noTitle then return end
		local limit = (if coins then coins.AbsolutePosition.X else close.AbsolutePosition.X) - 10
		local room = limit - titleHolder.AbsolutePosition.X
		local w = title.AbsoluteSize.X
		if room <= 0 or w <= 0 then return end
		local want = if title.TextSize < 30 and w * 30 / title.TextSize <= room then 30 else title.TextSize
		if w > room then want = math.max(16, math.floor(title.TextSize * room / w)) end
		if want ~= title.TextSize then title.TextSize = want end
	end
	title:GetPropertyChangedSignal("Text"):Connect(function() title.TextSize = 30 task.defer(fitTitle) end)
	title:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fitTitle) end)
	panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() task.defer(fitTitle) end)
	task.defer(fitTitle)
]]

---------------------------------------------------------------- 2. Snow off over the NORTH STAR preview
-- LimitedShop (ReplicatedStorage.Shared.UI.LimitedShop):
--   saveCamera():    player:SetAttribute("HideWorldSnow", true)   -- (v12q) BlizzardClient hides its camera snow
--   restoreCamera(): player:SetAttribute("HideWorldSnow", nil)
-- BlizzardClient (StarterPlayer.StarterPlayerScripts.BlizzardClient, christmas-saturday's; founder asked store-design):
--   in the Heartbeat, after `local camera = Workspace.CurrentCamera`:
--[[
	local hidden = player:GetAttribute("HideWorldSnow") == true -- (v12q) the NORTH STAR window's product shot: no snow over it
	if hidden then
		if emitter.Enabled or ambient > 0 then emitter:Clear() end
		emitter.Enabled, ambient = false, 0
	end
]]
--   and: `local snowOn = on and not hidden and camera ~= nil and ...`
--        `local want = if camera and not hidden and not roofed and ...`
-- (the storm banner / sounds stay; only the flakes round the camera stop while the window is open)

---------------------------------------------------------------- v12r (same hold, saved v3130)
-- 3. Peppermint 30 deg to the right (owner: "the north star peppermint animation needs 30 degrees tilt to the right side")
--    Kit.FancyTitle fit(): the Stripes12 box is now SQUARE: ov.Size = UDim2.fromOffset(W, math.max(lh, W)) (was
--    W x W*sin*cos*1.12). Studio test: a turned UIGradient keeps its true angle only on a square box (a wide box gave ~23 deg
--    and flat ends). Every NORTH STAR title goes through Kit.FancyTitle (Store card, list row, hero, NORTH STAR window, stand
--    header via AuraStandClient / NorthStarTitle), rotation 30 = top of each stripe further right. Checked at 7 sizes +
--    live resize: box square, centred on the words (-0.7 px), visible.
-- 4. LIMITED card empty middle: in Studio the art loads at every size (the 2x2 crop is fine: rect 183,0 / 657x1024), so
--    the owner's black middle = the picture not loaded yet / a failed first fetch. StoreClient (aura-card block):
--    the 7 ANIME pictures preload on every device once the game is in (the general Store preload skips phones and never
--    had them), and healArt12(art, id): if not IsLoaded after 6/8/10/12 s, Image = "rbxassetid://<id>&r=<try>" (tested:
--    the &r= form loads in 0.4 s).
