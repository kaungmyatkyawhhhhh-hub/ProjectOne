-- patch_perfectrep.luau (10 Dec 2026, worker lift-fx): PERFECT REP. Run in EDIT mode with the vault file
-- GYM ARC/Art/PerfectRep/PowerRing.luau pasted into NEW_POWERRING below by the runner (or set the Source separately first).
-- Edits: Config/Gains.PowerRing (numbers), Server/PowerRingService.OnLift (the server's rule), MachineClient (Bind back on with
-- an anchor instead of the REP button; the window at EVERY lockout instead of the set's 9th). Each old text must occur exactly
-- once; compile-checked (temp ModuleScript) before anything is written.
local RS, SSS, SPS = game.ReplicatedStorage, game.ServerScriptService, game.StarterPlayer.StarterPlayerScripts
local jobs = {}
local function job(inst, edits) table.insert(jobs, { inst = inst, edits = edits }) end

job(RS.Shared.Config.Gains, {
	{ [==[	Mult = { PERFECT = 3, GOOD = 1.5 },]==], [==[	Mult = { PERFECT = 1.5, GOOD = 1.5 }, -- (10 Dec, PERFECT REP: +50% EXP for that rep; GOOD is no longer sent)
	PerfectEveryMin = 6, PerfectEveryMax = 10, -- (10 Dec, PERFECT REP) a window every 6-10 reps, random
	PerfectWindow = 0.8,    -- s the glow shows; a tap inside it = PERFECT
	PerfectAfterPR = 2,     -- (kid sims) no window for this long after a NEW PERSONAL RECORD (nor on a PR attempt)
	PerfectReady = 0.35,    -- (founder: anti-spam) no tap this long before the window, or it doesn't open (a masher never sees it)
	PerfectMinGap = 0.2,    -- server: s between the window's rep's Lift and the PERFECT Lift (fast RepSpeed reps)]==] },
})

job(SSS.Server.PowerRingService, {
	{ [==[function PowerRingService.OnLift(player, session, data, claim, now: number): (number, string?)
	local gap = now - (session.lastRep or 0)
	if gap > CFG.SetBreak + CFG.BreakSlack then session.ringCount = 0 end
	session.ringCount = (session.ringCount or 0) + 1
	if type(claim) ~= "string" or not RESULTS[claim] then return 1, nil end
	if session.ringCount < CFG.SetSize or not eligible(data, session.machine) then return 1, nil end
	if gap < CFG.MinGap or gap > CFG.MaxGap then return 1, nil end
	session.ringCount = 0
	log(player, claim, "set")
	return CFG.Mult[claim] or 1, claim
end]==], [==[-- (10 Dec, PERFECT REP) the window opens every PerfectEveryMin..Max reps on the client (Shared/UI/PowerRing); the server takes
-- a "PERFECT" / "MISS" claim only when at least PerfectEveryMin reps were counted since the last one taken, and the Lift came
-- PerfectMinGap..MaxGap s after the one before. Worst case (a cheat claiming every window) = one x1.5 rep per 6 reps.
function PowerRingService.OnLift(player, session, data, claim, now: number): (number, string?)
	local gap = now - (session.lastRep or 0)
	session.ringCount = (session.ringCount or 0) + 1
	if type(claim) ~= "string" or not RESULTS[claim] then return 1, nil end
	if session.ringCount <= CFG.PerfectEveryMin or not eligible(data, session.machine) then return 1, nil end
	if gap < CFG.PerfectMinGap or gap > CFG.MaxGap then return 1, nil end
	session.ringCount = 1 -- (this Lift is the first rep after the window)
	log(player, claim, "perfect")
	if claim ~= "PERFECT" then return 1, claim end
	return CFG.Mult.PERFECT or 1, claim
end]==] },
})

job(SPS.MachineClient, {
	{ [==[if false then require(Shared.UI.PowerRing).Bind({ button = hud.repButton, -- (10 Dec: no REP button, so no ring to close onto it)]==],
	  [==[-- (10 Dec, PERFECT REP) the glow sits on your chest (no REP button since 10 Dec: the whole screen is the tap area)
do require(Shared.UI.PowerRing).Bind({ anchor = function()
		local c = player.Character
		local part = c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or c:FindFirstChild("HumanoidRootPart"))
		return part and part.Position
	end,
	say = function(text) if player.Character and current then gainPopup(player.Character, text, 1.2, current.model, Color3.new(1, 1, 1)) end end,]==] },
	{ [==[		return { machine = current.machine, afford = canAffordRep(current.machine),]==],
	  [==[		return { machine = current.machine, afford = canAffordRep(current.machine),
			prAttempt = liftTier(current.machine) > (((ClientData.Get().machines or {})[current.machine.id] or {}).best or 1), -- (kid sims: no PERFECT on a PR attempt)]==] },
	{ [==[	if current.reps % FEEL.SetSize == FEEL.SetSize - 1 and require(Shared.UI.PowerRing).StartSet() then current.queued = false end]==],
	  [==[	-- (10 Dec, PERFECT REP) every 6-10 reps (random) a window at this lockout; a tap queued before it doesn't start the rep
	if require(Shared.UI.PowerRing).Lockout() then current.queued = false end]==] },
})

-- the new PowerRing module (the runner sets this before running: NEW_POWERRING = <vault file text>)
local NEW_POWERRING = _G.LIFTFX_NEW_POWERRING
assert(type(NEW_POWERRING) == "string" and #NEW_POWERRING > 1000, "set _G.LIFTFX_NEW_POWERRING to the vault PowerRing.luau first")

-- apply to strings, compile-check all, then write all
local out = {}
for _, j in ipairs(jobs) do
	local s = j.inst.Source
	for _, e in ipairs(j.edits) do
		local old, new = e[1], e[2]
		local a, b = string.find(s, old, 1, true)
		assert(a, j.inst.Name .. " not found: " .. string.sub(old, 1, 70))
		assert(not string.find(s, old, b + 1, true), j.inst.Name .. " found twice: " .. string.sub(old, 1, 70))
		s = string.sub(s, 1, a - 1) .. new .. string.sub(s, b + 1)
	end
	table.insert(out, { inst = j.inst, src = s })
end
table.insert(out, { inst = RS.Shared.UI.PowerRing, src = NEW_POWERRING })
for _, o in ipairs(out) do
	local probe = Instance.new("ModuleScript")
	probe.Source = "do return {} end" .. string.char(10) .. o.src
	local ok, err = pcall(require, probe)
	probe:Destroy()
	assert(ok, "compile failed in " .. o.inst.Name .. ": " .. tostring(err))
end
for _, o in ipairs(out) do o.inst.Source = o.src end
return "perfect rep patched: " .. #out .. " scripts, compile ok"
