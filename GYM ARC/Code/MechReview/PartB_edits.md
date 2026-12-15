# Mechanics review part B: edits applied in Studio (15 Dec 2026)

## PlateRack (append before `function PlateRack.BestStep`)
```lua
-- (15 Dec, mechanics review 2: INTENSITY) load a share of LOAD BEST (share), or the working max (workMax, the PR attempt);
-- over LOAD BEST is capped by what you can lift fresh (Stamina.FreshLimit), like the server's TOO HEAVY
function PlateRack.ApplyTarget(share: number?, workMax: boolean?): boolean
	local s = state()
	if not s or s.per ~= 2 or s.tutorial then return false end
	local list = platesFor(s)
	local budget = staminaBudget(s)
	local _, best = PlateLook.Best(s.machine.tiers[1].weight, budget, s.owned, s.barK)
	local cap = if workMax then s.machine.tiers[s.work].weight else best * (share or 1)
	if cap > best then
		local St = require(Shared.Config.Stamina)
		cap = math.min(cap, St.FreshLimit(s.machine, s.work, ClientData.Get().growthSpurts))
	end
	cap = math.max(cap, s.machine.tiers[1].weight)
	local side, total = PlateLook.Best(s.machine.tiers[1].weight, cap, s.owned, s.barK)
	counts, loadOrder = {}, {}
	for _, p in ipairs(side) do
		local key = if p.tier then "f" .. p.tier else "s" .. p.lb
		counts[key] = (counts[key] or 0) + 1
		table.insert(loadOrder, key)
	end
	loadTier = PlateRack.StepOf(s.machine, total)
	pending = { tier = loadTier, t = os.clock() }
	publish(s, list)
	ctx.select(loadTier)
	PlateRack.Refresh()
	return true
end

-- the load on the bar / LOAD BEST (nil off a bar or in the tutorial): Config/Intensity.Of reads it
function PlateRack.Ratio(): number?
	local s = state()
	if not s or s.per ~= 2 or s.tutorial then return nil end
	local _, best = PlateLook.Best(s.machine.tiers[1].weight, staminaBudget(s), s.owned, s.barK)
	local cur = ctx.current()
	local actual = cur and cur.model and cur.model:GetAttribute("LoadoutTotal")
	if type(actual) ~= "number" or best <= 0 then return 1 end
	return actual / best
end

-- a PR attempt is possible: your working max is above your best on this machine
function PlateRack.CanPR(): boolean
	local s = state()
	if not s or s.per ~= 2 or s.tutorial then return false end
	local p = ClientData.Get().machines[s.machine.id]
	return s.work > ((p and p.best) or 1)
end

function PlateRack.Machine() local cur = ctx and ctx.current() return cur and cur.machine end
function PlateRack.Panel() return ui and ui.panel end
```

## MachineService
- `actions.PRArm(player, on)`: `session.prAttempt = on == true`; player attribute `PRAttemptArmed`.
- After the rep's xp, clear `session.prAttempt` and `PRAttemptArmed` (one rep only).
- `leave()`: clear `PRAttemptArmed`.
- Bar intensity base = the LOAD BEST budget, the same as PlateRack's `staminaBudget`:
  `max(first, min(WeightBudget(machine, work, gs, max / BestReps), FreshLimit * MaxSingle.RampStart))`.

## PRAttempt
- `PRAttempt.Arm(on)` makes the next manual rep a forced attempt. It skips the 3 min start, the 3 min gap, the once-per-tier rule and the owned-plate tier; it still needs a real record (tier above best, not over the working max).
- A forced attempt is a TIMING challenge:
  - a mark sweeps on the ActiveRep track (`ActiveRep.Cue`), 0.9 s cycles;
  - a tap within 0.12 s of the mark = a drive (+1/3 of the lift); a miss sags it;
  - one tap per cycle; 3 drives in 7 s = LOCKED OUT. The real rep then sets the PR (PrRewards pays, the PR banner shows).
- The bar shakes and tilts like a max-out the whole time.
- A failed forced attempt sends `PRArm false`, so the plain lift after it pays as WORKING.

## Final rule after the Play test (v4076)
- WORKING = your working max's weight (`machine.tiers[work].weight`), on BOTH sides. This is the zones' own line (RepLoadRatio 1).
- I tried LOAD BEST (the stamina budget made of owned plates) first and dropped it. The client capped it by owned plates and the load tier, the server didn't, and a real Working set read as Light.
- The tabs load: Light 0.65 x, Working 1.0 x, Heavy 1.15 x (at least one plate step over, capped by FreshLimit), PR = the working max. The server classifies the real load: Light < 0.8, Heavy > 1.0.
- `PlateRack.Panel()` = the open rack, else the CHANGE WEIGHT button; the row sits right-aligned just above it.
- Studio test switch: `workspace.TestActiveReps = true` turns the tutorial gates off for MachineService intensity, ActiveRep and PlateRack. It is cleared before every save.
