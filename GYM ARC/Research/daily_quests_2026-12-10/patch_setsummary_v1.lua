-- SET SUMMARY (owner-approved, 10 Dec 2026, progress-bars; lock chain #2). Study + kid sim:
-- GYM ARC/2026-12-10 GYM ARC - Set summary (study + plan).md, Calc/setsummary_kidsim.py.
-- The existing set-done line (MachineClient: "+12 CHEST · +1 cm taller" beside REP, 1.5 s) becomes a small kit card for
-- ~2.4 s when the moment gate is free. No new top-level local (MachineClient is at 199): a POPUP field + `current` fields.
-- Run in Edit under the Founder lock. DRY = true: anchors + compile only.
local DRY = true

local SES = game:GetService("ScriptEditorService")
local SS = game:GetService("ServerStorage")
local MARK = "SET SUMMARY"
local function R(s) return (s:gsub("¦", "\t")) end
local mc = game:GetService("StarterPlayer").StarterPlayerScripts.MachineClient
local src = SES:GetEditorSource(mc)
assert(not src:find("POPUP.SetSummary", 1, true), "already patched")
local edits = {
	-- 1. a new set forgets the last set's PR
	{ [==[¦¦current.setGain = 0 -- a new set: the "Set done" total starts over too]==],
	  [==[¦¦current.setGain = 0 -- a new set: the "Set done" total starts over too
¦¦current.setPR = nil -- (10 Dec, SET SUMMARY) and its PR line]==] },
	-- 2. remember the set's PR (the banner may or may not show it)
	{ [==[¦if result.pr and current then showPersonalRecord(result.pr) end]==],
	  [==[¦if result.pr and current then
¦¦current.setPR = result.pr -- (10 Dec, SET SUMMARY: the set card's PR line when the banner didn't show it)
¦¦showPersonalRecord(result.pr)
¦end]==] },
	-- 3. the set-done line -> the summary (tiny = the old line)
	{ [==[¦¦POPUP.ScreenText("+" .. Muscles.FormatSmall(current.setGain) .. " " .. group.name
¦¦¦.. (if taller > 0.05 then string.format(" · +%d cm taller", math.max(1, math.floor(taller * 2.54 + 0.5))) else "")) -- (9 Dec, STEP 1: real cm, the body's)]==],
	  [==[¦¦-- (10 Dec, SET SUMMARY) a small kit card when the moment gate is free; the tutorial and Auto Train keep this one line
¦¦POPUP.SetSummary("+" .. Muscles.FormatSmall(current.setGain) .. " " .. group.name,
¦¦¦(if taller > 0.05 then string.format(" · +%d cm taller", math.max(1, math.floor(taller * 2.54 + 0.5))) else ""), -- (9 Dec, STEP 1: real cm, the body's)
¦¦¦player:GetAttribute("AutoLiftOn") == true or autoTrialOn() or UIBus.TutorialRunning())]==] },
	-- 4. the card itself (after showPersonalRecord: prBanner, current, hud in scope)
	{ [==[------------------------------------------------------------------------
-- Lifting (local player)
------------------------------------------------------------------------]==],
	  [==[-- (10 Dec, owner-approved SET SUMMARY; study + kid sim: "2026-12-10 GYM ARC - Set summary (study + plan).md",
-- Calc/setsummary_kidsim.py) the set-done line becomes a small kit card (hud_box) for ~2.4 s, same spot (left of REP, never
-- on a button): the gains big ("+12 CHEST"), "10 REPS · +1 CM TALLER" small under it, and "NEW PR! 135 LB" only when the
-- set had a PR and the PR banner isn't up (never the same value twice). Only when the moment gate is free: on a PR attempt,
-- flex, Growth Spurt or popup the moment is the news and nothing is added. It holds the gate while it shows (gated popups
-- wait). Tutorial and Auto Train: the old one line. Kid sim: the gains read by 89% of kids (the old 1.5 s line: 14%).
function POPUP.SetSummary(main: string, taller: string, tiny: boolean)
	if tiny then POPUP.ScreenText(main .. taller) return end
	local session = current
	task.delay(0.35, function() -- (the last rep's PR comes back from the server a moment later)
		if not current or current ~= session then return end
		if not UIBus.MomentFree("SetSummary", true) then return end
		UIBus.TakeMoment("SetSummary")
		local old = hud.stack:FindFirstChild("SetPopup")
		if old then old:Destroy() end
		local repAt = hud.repButton.Position
		local x, y = repAt.X.Offset - MachineHud.RepSize.X - 10, repAt.Y.Offset - MachineHud.RepSize.Y / 2
		local pr = if session.setPR and not prBanner.Visible then "NEW PR! " .. string.upper(tostring(session.setPR)) else nil
		local card = Theme.Panel({ Name = "SetPopup", Piece = "hud_box", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 1, y),
			Size = UDim2.fromOffset(176, if pr then 66 else 50), Parent = hud.stack })
		Kit.Text({ Name = "Gain", Text = main, Font = "Chunky", Upper = true, TextSize = 18, Position = UDim2.fromOffset(10, 5),
			Size = UDim2.new(1, -20, 0, 22), TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
		Kit.Text({ Name = "Set", Text = FEEL.SetSize .. " REPS" .. taller, Font = "Strong", Upper = true, TextSize = 11, TextColor3 = Colors.Muted,
			Position = UDim2.fromOffset(10, 28), Size = UDim2.new(1, -20, 0, 14), TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
		if pr then
			Kit.GoldText(Kit.Text({ Name = "PR", Text = pr, Font = "Chunky", TextSize = 13, Position = UDim2.fromOffset(10, 45),
				Size = UDim2.new(1, -20, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, Parent = card }))
		end
		local pop = New("UIScale", { Scale = 0.8, Parent = card })
		Theme.Tween(pop, { Scale = 1 }, 0.18, Enum.EasingStyle.Back)
		task.delay(2.4, function()
			if not card.Parent then return end
			Theme.Fade(card, false)
			task.delay(0.7, function() if card.Parent then card:Destroy() end end)
		end)
	end)
end

------------------------------------------------------------------------
-- Lifting (local player)
------------------------------------------------------------------------]==] },
}
for i, e in ipairs(edits) do
	local old, new = R(e[1]), R(e[2])
	local a, b = src:find(old, 1, true)
	assert(a, "edit " .. i .. ": anchor missing")
	assert(not src:find(old, b + 1, true), "edit " .. i .. ": anchor not unique")
	src = src:sub(1, a - 1) .. new .. src:sub(b + 1)
end
local f, err = loadstring(src)
assert(f, "MachineClient compile: " .. tostring(err))
-- order check: SetSummary is defined before the rep code that calls it, after prBanner
local def = src:find("function POPUP.SetSummary", 1, true)
local use = src:find("POPUP.SetSummary(\"+\"", 1, true)
local pb = src:find("local prBanner, prTitle, prInfo", 1, true)
assert(def and use and pb and pb < def and def < use, "order")
if DRY then return "DRY OK (" .. MARK .. "): 4 anchors once, compiles, order ok" end
local backup = SS:FindFirstChild("Backup_SetSummary10Dec") or Instance.new("Folder")
backup.Name = "Backup_SetSummary10Dec"
backup.Parent = SS
if not backup:FindFirstChild(mc.Name) then mc:Clone().Parent = backup end
SES:UpdateSourceAsync(mc, function() return src end)
local check, cerr = loadstring(SES:GetEditorSource(mc))
return "MachineClient patched; compiles: " .. tostring(check ~= nil) .. " " .. tostring(cerr)
