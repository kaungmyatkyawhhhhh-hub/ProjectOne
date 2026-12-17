--!nocheck
-- CL-006 independent ORACLE of the §5b M1 public API (assignment sha256 92e30baa...), written from the spec only.
-- Used (a) to validate the tests (must pass) and (b) with deliberately wrong `variant` flags (each must be caught).
-- NOT part of the implementation under review.
local rbx = require("@lune/roblox")
local CFrame, Vector3 = rbx.CFrame, rbx.Vector3
local M = {}

function M.new(variant)
	variant = variant or {}
	local cfg = {
		L_loaded = 11, L_empty = 8.7, g = variant.g or 50, c = variant.c == nil and 1.4 or variant.c, thetaClamp = 0.6, dt = 1 / 60, railY = 40,
		vMax = 12, accel = 20, trolleyMin = -14, trolleyMax = 28,
		colSpacing = 6.5, tierBase = 8, tierH = 4, weights = variant.weights or { -2, -1, 0, 1, 2 }, pivotX = 13, pivotY = 3,
		rollPerM_deg = 2.5, springPeriod = variant.springPeriod or 0.5, springZeta = 0.4, bobAmp = variant.bobAmp or 0.15, bobHz = 0.25, bobPhase = 0,
		wobbleDeg = variant.noWobble and 0 or 0.5, wobbleHz = 1, wobblePhase = 0, toppleDeg = 18,
	}
	local Impl = { Config = cfg, name = variant.name or "oracle" }
	-- normalised constants for the tests (the adapter fills the same keys from CL-005's Config)
	Impl.K = {
		L_loaded = 11, L_empty = 8.7, rollPerM_deg = 2.5, wobbleDeg = 0.5, bobAmp = 0.15, pivotX = 13, pivotY = 3, railY = 40,
		colSpacing = 6.5, tierBase = 8, tierH = 4, springPeriod = 0.5, springZeta = 0.4, thetaClamp = 0.6, bobHz = 0.25, wobbleHz = 1,
	}

	---------------------------------------------------------------- Crane
	local Crane = {}; Crane.__index = Crane
	function Crane.new(config)
		return setmetatable({ x = -14, v = 0, a_t = 0, th = 0, w = 0, L = config.L_loaded, target = -14, swing = true, cfg = config }, Crane)
	end
	function Crane:setTarget(x) self.target = math.clamp(x, cfg.trolleyMin, cfg.trolleyMax) end
	function Crane:setLength(L) if not variant.constL then self.L = L end end
	function Crane:setSwingEnabled(on) self.swing = on; if not on then self.th = 0; if not variant.swingLeak then self.w = 0 end end end
	function Crane:easeToRest()
		self.easing = { th0 = self.th, k = 0, n = math.floor(0.2 / cfg.dt + 0.5) }
	end
	function Crane:step()
		local dt = cfg.dt
		local rem = self.target - self.x
		local dir = rem >= 0 and 1 or -1
		local vOld = self.v
		if math.abs(rem) < 0.05 and math.abs(self.v) < 0.5 then
			self.x, self.v = self.target, 0
		else
			local stop = self.v * self.v / (2 * cfg.accel) + 0.01
			if math.abs(rem) <= stop and self.v * dir > 0 then
				self.v -= dir * cfg.accel * dt
				if self.v * dir < 0 then self.v = 0 end
			else
				self.v = math.clamp(self.v + dir * cfg.accel * dt, -cfg.vMax, cfg.vMax)
			end
			self.x += self.v * dt
		end
		self.a_t = (self.v - vOld) / dt
		if variant.nondet then self.a_t += (os.clock() % 1e-3) * 1e-3 end
		if self.easing then
			local e = self.easing
			e.k += 1
			if e.k >= e.n then
				self.th = variant.easeNoZero and 1e-4 or 0
				self.w = 0
				self.easing = nil
			else
				local f = e.k / e.n
				if variant.easeCosine then f = 0.5 - 0.5 * math.cos(math.pi * f) end
				self.th = e.th0 * (1 - f)
				self.w = -e.th0 / 0.2
				if not self.swing and not variant.d1Bug then self.th, self.w = 0, 0 end
			end
			return
		end
		if not self.swing then
			self.th = 0
			if not variant.swingLeak then self.w = 0 end
			return
		end
		local acc = -(cfg.g / self.L) * math.sin(self.th) - (variant.aTflip and -1 or 1) * (self.a_t / self.L) * math.cos(self.th) - cfg.c * self.w
		self.w += acc * dt
		self.th += self.w * dt
		if not variant.noClamp then
			if math.abs(self.th) > cfg.thetaClamp then
				self.th = (self.th > 0 and 1 or -1) * cfg.thetaClamp
				if not variant.clampKeepsVel and self.th * self.w > 0 then self.w = 0 end
			end
		end
	end
	function Crane:state() return { x = self.x, v = self.v, a_t = self.a_t, theta = self.th, thetaDot = self.w, L = self.L, easing = self.easing ~= nil } end
	function Crane:containerCFrame()
		local th = self.th
		return CFrame.new(self.x + self.L * math.sin(th), cfg.railY - self.L * math.cos(th), 0) * CFrame.Angles(0, 0, variant.leanWrong and -th / 2 or th / 2)
	end

	---------------------------------------------------------------- Ship
	local Ship = {}; Ship.__index = Ship
	local function rollTarget(M_)
		local s = M_ > 0 and 1 or -1
		local r
		r = -math.rad(cfg.rollPerM_deg * M_)
		return variant.rollFlip and -r or r
	end
	function Ship.new(config, origin)
		return setmetatable({ M = 0, roll = 0, rollVel = 0, bobY = 0, t = 0, target = 0, origin = origin }, Ship)
	end
	function Ship:addLanding(col)
		self.M += cfg.weights[col]
		self.target = rollTarget(self.M)
		return self.M
	end
	function Ship:reset() self.M, self.roll, self.rollVel, self.target, self.toppling, self.rock = 0, 0, 0, 0, nil, nil end
	function Ship:rockUnsafe() if self.toppling then return end self.rock = 0 end
	function Ship:topple()
		local s = self.M > 0 and 1 or -1
		local goal = -s * math.rad(variant.topple17 and 17 or cfg.toppleDeg)
		if variant.rollFlip then goal = -goal end
		self.toppling = { from = self.roll, goal = goal, k = 0, n = math.floor(0.6 / cfg.dt + 0.5) }
	end
	function Ship:step()
		local dt = cfg.dt
		if self.toppling then
			local t = self.toppling
			t.k = math.min(t.k + 1, t.n)
			self.roll = t.from + (t.goal - t.from) * (t.k / t.n)
			self.rollVel = 0
			self.t += dt
			self.bobY = cfg.bobAmp * math.sin(2 * math.pi * cfg.bobHz * self.t + cfg.bobPhase)
			if not variant.toppleSpring then return end
		end
		local w = 2 * math.pi / cfg.springPeriod
		local acc = w * w * (self.target - self.roll) - 2 * cfg.springZeta * w * self.rollVel
		self.rollVel += acc * dt
		self.roll += self.rollVel * dt
		self.t += dt
		self.bobY = cfg.bobAmp * math.sin(2 * math.pi * cfg.bobHz * self.t + cfg.bobPhase)
		if self.rock then self.rock += 1; if self.rock >= math.floor((variant.rockSecs or 1.5) / cfg.dt + 0.5) then self.rock = nil end end
	end
	local function wobbleRoll(self)
		if math.abs(self.M) >= 3 and math.abs(self.M) <= 4 then return math.rad(cfg.wobbleDeg) * math.sin(2 * math.pi * cfg.wobbleHz * self.t + cfg.wobblePhase) end
		return 0
	end
	local function rockRoll(self)
		if not self.rock then return 0 end
		return math.rad(variant.rockAmp or 4) * math.sin(2 * math.pi * (self.rock * cfg.dt) / 0.75)
	end
	function Ship:state() return { M = self.M, roll = self.roll + wobbleRoll(self) + rockRoll(self), rollVel = self.rollVel, bobY = self.bobY, t = self.t, rocking = self.rock ~= nil } end
	function Ship:shipCF()
		local r = self.roll + wobbleRoll(self) + rockRoll(self)
		return CFrame.new(self.origin) * CFrame.new(cfg.pivotX, cfg.pivotY, 0) * CFrame.Angles(0, 0, r) * CFrame.new(-cfg.pivotX, -cfg.pivotY, 0) * CFrame.new(0, self.bobY, 0)
	end
	function Ship:slotCF(col, tier)
		local base = variant.slotIgnoresRoll and (CFrame.new(self.origin) * CFrame.new(0, self.bobY, 0)) or self:shipCF()
		return base * CFrame.new(cfg.colSpacing * (col - 1), cfg.tierBase + cfg.tierH * (tier - 1), 0)
	end
	function Ship.targetColumn(gx)
		local f = variant.round and math.floor((gx + 3.25) / 6.5 + 0.5) or math.floor((gx + 3.25) / 6.5)
		local col = f + 1
		if col < 1 or col > 5 then return nil end
		return col
	end

	---------------------------------------------------------------- Drop
	local Drop = {}; Drop.__index = Drop
	function Drop.new(startCF, col, tier, ship)
		return setmetatable({ start = startCF, col = col, tier = tier, ship = ship, n = 0, phase = 1, s0 = nil, T = nil, tt = 0 }, Drop)
	end
	function Drop:step()
		local dt = cfg.dt
		local slot = self.ship:slotCF(self.col, self.tier)
		if self.phase == 1 then
			self.n += 1
			if not self.s0 then
				local roll = math.atan2(slot.RightVector.Y, slot.RightVector.X)
				self.s0 = (self.start.Position.Y - slot.Position.Y) / math.cos(roll)
				self.T = variant.wrongT and math.sqrt(2 * self.s0 / 100) or math.sqrt(2 * self.s0 / 120)
			end
			local s0 = self.s0
			local target = slot * CFrame.new(0, s0, 0)
			local alpha = math.min(self.n * dt / 0.15, 1)
			local cf = self.start:Lerp(target, alpha)
			if self.n * dt >= 0.15 - 1e-9 then self.phase = 2; self.tt = 0 end
			return cf, false
		end
		self.tt += dt
		local s = math.max(self.s0 * (1 - (self.tt / self.T) ^ 2), 0)
		if self.tt >= self.T - 1e-9 then
			local final = variant.staleLanding and (self.lastSlot or slot) or slot
			return final, true
		end
		self.lastSlot = slot
		return slot * CFrame.new(0, s, 0), false
	end

	Impl.Crane, Impl.Ship, Impl.Drop = Crane, Ship, Drop
	Impl.origin = Vector3.new(0, 0, 0)
	return Impl
end
return M
