--!nonstrict
-- Drop: two-phase drop path (assignment §5 Drop, §5b).
-- col and tier are locked by the caller at DROP. The target is read live from
-- ship:slotCF every step, so the container follows the moving hull.
--   Phase 1 (0.15 s): CF = startCF:Lerp(SlotCF * CFrame(0, s0, 0), t / 0.15), linear.
--     s0 = (containerY - SlotCF.Y) / cos(roll), fixed at DROP; cos(roll) is read
--     from the slot's up vector, so it is the live hull roll.
--   Phase 2: s(t) = s0 - 60 t^2 (= s0 (1 - (t/T)^2)), clamped >= 0, T = sqrt(2 s0 / 120).
--   Landing: at t >= T snap exactly to the live SlotCF and report done.

local CFrame = CFrame or require("@lune/roblox").CFrame

local Drop = {}
Drop.__index = Drop

function Drop.new(startCF, col: number, tier: number, ship)
	local cfg = ship.cfg
	local slot = ship:slotCF(col, tier)
	local cosRoll = slot.UpVector.Y
	local s0 = math.max((startCF.Position.Y - slot.Position.Y) / cosRoll, 0)
	local fall = cfg.Drop.FallAccel
	return setmetatable({
		cfg = cfg,
		ship = ship,
		startCF = startCF,
		col = col,
		tier = tier,
		s0 = s0,
		T = math.sqrt(2 * s0 / fall),
		ticks = 0, -- whole steps taken: no float drift in the phase boundary
		phase1Ticks = math.floor(cfg.Drop.Phase1Seconds / cfg.Step + 0.5),
		done = false,
		cf = startCF,
	}, Drop)
end

-- Advances one fixed step. Returns (container CFrame, done).
function Drop:step()
	if self.done then
		return self.ship:slotCF(self.col, self.tier), true
	end
	local ship = self.ship
	local slot = ship:slotCF(self.col, self.tier)
	self.ticks += 1
	local n1 = self.phase1Ticks
	if self.ticks <= n1 then
		local target = slot * CFrame.new(0, self.s0, 0)
		self.cf = self.startCF:Lerp(target, self.ticks / n1)
		return self.cf, false
	end
	local t = (self.ticks - n1) * self.cfg.Step
	if t >= self.T then
		self.done = true
		self.cf = slot -- landing: exactly the live SlotCF
		return self.cf, true
	end
	local s = math.max(self.s0 - 0.5 * self.cfg.Drop.FallAccel * t * t, 0)
	self.cf = slot * CFrame.new(0, s, 0)
	return self.cf, false
end

return Drop
