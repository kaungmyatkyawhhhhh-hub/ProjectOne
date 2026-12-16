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
end

function Ship:step()
	local c = self.cfg
	local s = c.Ship
	local dt = c.Step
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
	self.roll = self.springRoll + wobble
end

function Ship:state()
	return { M = self.M, roll = self.roll, rollVel = self.rollVel, bobY = self.bobY, t = self.t }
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
