--!strict
-- THE FIRST MINUTE, SERVER RULES (onboarding, 26 Dec; offline). Goes to ServerScriptService.Server.FirstMinuteCore.
-- One tick per player, 5 times a second. The server reads the save and decides; the client's messages only say "my scene is over".
-- Everything outside comes in through `d`, so test_server.luau runs the same code without Roblox:
--   d.save(p) -> Flow.Save or nil     d.bench(p) -> on a flat bench?   d.machine(p) -> on any machine?
--   d.seat(p) -> on a bench now?      d.leave(p)    d.race(p, on) = money's FirstNed.Start / Stop    d.racing(p)    d.buy(p) = the POWER BAR for coins
--   d.show(p, step)  the attributes   d.over(p) = saved: never again
local Flow = require("./FirstMinuteFlow") -- (in the game: require(ReplicatedStorage.Shared.FirstMinuteFlow), set by install.luau)
local Core = {}
Core.SeatFor = 5 -- seconds it tries to find a bench, then the child walks

local function enter(p, s, step: string, now: number, d)
	if step == "Ned" and s.step ~= "Race" then s.want, s.wantAt = true, nil end -- (on the bench for Ned; not when they just got off in the race)
	local was = s.step
	s.step, s.since, s.seen = step, now, false
	local save = d.save(p)
	s.from = if save then save.reps else 0
	-- (Done, 26 Dec, fresh review: LIFT was gone and the whole old lift screen came up at once on the bench; now the child stands up. Only from the card: who trains elsewhere when a limit hits stays there)
	if step == "Grow" or step == "Walk" or (step == "Done" and was == "Shop") then d.leave(p) end
	if step == "Race" then d.race(p, true) elseif step == "Walk" then d.race(p, false) end -- (before the client sees the step)
	if step == "Done" then
		if save and save.spurts >= 1 then d.over(p) end
	end
	d.show(p, step)
end

function Core.Join(p, now: number, d)
	local save = d.save(p)
	local step = if save then Flow.Start(save) else "Done"
	if step == "Done" then
		if save and save.fresh and save.spurts >= 1 and not save.over then d.over(p) end -- (else the coin counter stays away)
		return nil
	end
	local s = { t0 = now, reps0 = (save :: any).reps, tryAt = 0, step = "", since = now, from = 0, seen = false, ready = false, want = step == "Bench", wantAt = nil }
	enter(p, s, step, now, d)
	return s
end

local function go(p, s, event: string, now: number, d)
	local save = d.save(p)
	if not save then return end
	local to = Flow.Next(s.step, event, save)
	if to == s.step then return end
	enter(p, s, to, now, d)
end

-- what a client may say, and in which step. Growing, winning, the reps and buying are never taken from here
local MAY = { grow = "Ready", grown = "Grow", shown = "Ned", noBench = "Race", counted = "Coins", buy = "Shop" }
function Core.Say(p, s, event: any, now: number, d)
	if event == "ready" then s.ready = true return end
	if type(event) ~= "string" or MAY[event] ~= s.step then return end
	if event == "grown" then s.seen = true return end -- (waits for the real growth, see Tick)
	if event == "buy" then d.buy(p) return end
	if event == "shown" and not d.bench(p) then return end
	go(p, s, event, now, d)
end

function Core.Respawned(s) s.want, s.wantAt = true, nil end

function Core.Tick(p, s, now: number, d)
	local save = d.save(p)
	if not save or s.step == "Done" then return end
	-- over: grown twice, the bar bought elsewhere, too long, or a phone whose client script never came
	local done = save.reps - s.reps0
	if save.spurts > 1 or (save.bar and (s.step == "Ned" or s.step == "Race" or s.step == "Walk"))
		or done > Flow.MaxReps or now - s.t0 > Flow.MaxSeconds or (not s.ready and done >= 5) then
		enter(p, s, "Done", now, d)
		return
	end
	-- the seat: at the start, after the growth, after a respawn. Never again after the child got off by itself
	if s.want and s.ready and (s.step == "Bench" or s.step == "Ned") then
		s.wantAt = s.wantAt or now
		if d.machine(p) or now - s.wantAt > Core.SeatFor then s.want = false
		elseif now >= s.tryAt then s.tryAt = now + 1 s.want = not d.seat(p) end
	end
	local step = s.step
	if step == "Bench" then
		if save.spurts >= 1 then enter(p, s, Flow.Start(save), now, d) -- (grew some other way)
		elseif save.reps >= save.needReps then go(p, s, "full", now, d) end
	elseif step == "Ready" then
		if save.spurts >= 1 then enter(p, s, Flow.Start(save), now, d) end
	elseif step == "Grow" then
		if s.seen and save.spurts >= 1 then go(p, s, "grown", now, d) end
	elseif step == "Ned" then
		if save.ned then go(p, s, "won", now, d) return end
		if not d.bench(p) then s.since = now end
	elseif step == "Race" then
		if save.ned then go(p, s, "won", now, d) return end
		if not d.bench(p) or not d.racing(p) then go(p, s, "left", now, d) end -- (got off, also when they are on again already: money's race is over)
	elseif step == "Walk" then
		if save.ned then go(p, s, "won", now, d) end
	elseif step == "Shop" then
		if save.bar then go(p, s, "bought", now, d) return end
		if save.reps > s.from + 1 then go(p, s, "lifted", now, d) return end
	end
	local limit = Flow.Limit[s.step]
	if s.step == step and limit and now - s.since > limit then go(p, s, "timeout", now, d) end
end

return Core
