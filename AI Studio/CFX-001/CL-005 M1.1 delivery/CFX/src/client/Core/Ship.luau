--!nonstrict
-- Ship: balance M, tilt spring, bob, wobble, ShipCF, SlotCF, targeting (§5).
-- Pure logic, fixed 1/60 s steps, no Instances.
-- state().roll is the roll actually used by ShipCF: spring roll + warning wobble.
-- Roll sign: roll = -rad(2.5 * M) is the target, so M > 0 rolls clockwise on
-- screen (+X side down): AT17.

local rbx = if CFrame == nil then require("@lune/roblox") else nil
local CFrame = CFrame or rbx.CFrame
local Vector3 = Vector3 or rbx.Vector3

local Ship = {}
Ship.__index = Ship

function Ship.new(config, origin)
	local s = config.Ship
	Ship.defaultConfig = config -- used by Ship.targetColumn(gx) when no config is passed
	return setmetatable({
		cfg = config,
		origin = origin or Vector3.new(s.Origin.X, s.Origin.Y, s.Origin.Z),
		M = 0,
		springRoll = 0, -- spring part only
		roll = 0, -- spring + wobble (what ShipCF uses)
		rollVel = 0,
		target = 0,
		bobY = 0,
		t = 0,
		toppleTick = nil, -- non-nil once topple() was called; spring is off until reset()
		toppleFrom = 0,
		toppleTo = 0,
		rockTick = nil, -- non-nil while rockUnsafe() is running
	}, Ship)
end

-- Balance after a landing in column `col` (1..5). Returns the new M.
function Ship:addLanding(col: number): number
	local w = self.cfg.Grid.ColumnWeights[col]
	assert(w ~= nil, "addLanding: column out of range")
	self.M += w
	self.target = -math.rad(self.cfg.Ship.TiltDegPerM * self.M)
	return self.M
end

function Ship:reset()
	self.M = 0
	self.target = 0
	self.springRoll = 0
	self.rollVel = 0
	self.roll = 0
	self.toppleTick = nil
	self.rockTick = nil
end

-- Fail animation (§5b): roll goes linearly from its current value to
-- -sign(M) * ToppleDeg over ToppleSeconds, then holds. The spring (and the
-- wobble and any rocking) are off until reset(). With M = 0 the target is 0.
function Ship:topple()
	local s = self.cfg.Ship
	local sign = if self.M > 0 then 1 elseif self.M < 0 then -1 else 0
	self.toppleTick = 0
	self.toppleFrom = self.roll
	self.toppleTo = -sign * math.rad(s.ToppleDeg)
	self.rockTick = nil
end

-- Unsafe departure (§5b): adds RockDeg * sin(2 pi t / RockPeriod) to the spring
-- roll for RockSeconds (two rocks), then 0. state().rocking is true meanwhile.
-- t is the time since this call. Restarts if already rocking; ignored after topple().
function Ship:rockUnsafe()
	if self.toppleTick ~= nil then
		return
	end
	self.rockTick = 0
end

function Ship:step()
	local c = self.cfg
	local s = c.Ship
	local dt = c.Step
	if self.toppleTick ~= nil then
		-- topple: linear ramp then hold; bob continues, spring/wobble/rock off
		local ticks = math.floor(s.ToppleSeconds / dt + 0.5)
		self.toppleTick = math.min(self.toppleTick + 1, ticks)
		self.t += dt
		self.bobY = s.BobAmplitude * math.sin(2 * math.pi * s.BobHz * self.t + s.BobPhase)
		self.roll = self.toppleFrom + (self.toppleTo - self.toppleFrom) * (self.toppleTick / ticks)
		self.springRoll = self.roll
		self.rollVel = if self.toppleTick < ticks then (self.toppleTo - self.toppleFrom) / (ticks * dt) else 0
		return
	end
	-- Roll spring: natural period SpringPeriod, damping ratio DampingRatio,
	-- semi-implicit Euler. roll'' = w^2 (target - roll) - 2 z w roll'
	local w = 2 * math.pi / s.SpringPeriod
	local acc = w * w * (self.target - self.springRoll) - 2 * s.DampingRatio * w * self.rollVel
	self.rollVel += acc * dt
	self.springRoll += self.rollVel * dt
	self.t += dt
	self.bobY = s.BobAmplitude * math.sin(2 * math.pi * s.BobHz * self.t + s.BobPhase)
	local wobble = 0
	local m = math.abs(self.M)
	if m >= s.WobbleMinM and m <= s.WobbleMaxM then
		wobble = math.rad(s.WobbleDeg) * math.sin(2 * math.pi * s.WobbleHz * self.t + s.WobblePhase)
	end
	local rock = 0
	if self.rockTick ~= nil then
		local ticks = math.floor(s.RockSeconds / dt + 0.5)
		self.rockTick += 1
		if self.rockTick >= ticks then
			self.rockTick = nil -- done: exactly 0 again
		else
			rock = math.rad(s.RockDeg) * math.sin(2 * math.pi * (self.rockTick * dt) / s.RockPeriod)
		end
	end
	self.roll = self.springRoll + wobble + rock
end

function Ship:state()
	return {
		M = self.M,
		roll = self.roll,
		rollVel = self.rollVel,
		bobY = self.bobY,
		t = self.t,
		rocking = self.rockTick ~= nil,
	}
end

-- ShipCF = CFrame(O) * CFrame(pivot) * Angles(0,0,roll) * CFrame(-pivot) * CFrame(0, bobY, 0)
function Ship:shipCF()
	local p = self.cfg.Ship.TiltPivot
	return CFrame.new(self.origin)
		* CFrame.new(p.X, p.Y, p.Z)
		* CFrame.Angles(0, 0, self.roll)
		* CFrame.new(-p.X, -p.Y, -p.Z)
		* CFrame.new(0, self.bobY, 0)
end

-- SlotCF(col, tier) = ShipCF * CFrame(6.5 (col-1), 8 + 4 (tier-1), 0), read live.
function Ship:slotCF(col: number, tier: number)
	local g = self.cfg.Grid
	return self:shipCF() * CFrame.new(g.ColumnSpacing * (col - 1), g.TierBaseY + g.TierStep * (tier - 1), 0)
end

-- Targeting (P3): gx = containerWorldX - O.X. Valid for columns 1..5 only and
-- independent of tilt. The grid numbers come from the config of the most recent
-- Ship.new, or from an explicit second argument. As a last resort (Lune only)
-- it loads ../../shared/Config; the Roblox wiring (M3) sets Ship.defaultConfig.
function Ship.targetColumn(gx: number, config)
	local cfg = config or Ship.defaultConfig
	if cfg == nil then
		local ok, shared = pcall(require, "../../shared/Config")
		assert(ok, "Ship.targetColumn: no config available")
		cfg = shared
		Ship.defaultConfig = cfg
	end
	local g = cfg.Grid
	local col = math.floor((gx + g.TargetingOffset) / g.ColumnSpacing) + 1
	if col < 1 or col > g.Columns then
		return nil
	end
	return col
end

return Ship
