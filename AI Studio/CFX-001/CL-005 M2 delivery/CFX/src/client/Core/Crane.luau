--!nonstrict
-- Crane: trolley + pendulum, fixed step 1/60 s (assignment §5, §5b).
-- Pure logic: no Instances, no wait(). All numbers come from the injected config.
-- Definitions (binding, §5b):
--   a_t = (v_new - v_old) / dt of the trolley's world-X velocity, every step,
--         the snap step included.
--   Clamp: if |theta| > MaxTheta after a step, theta = sign * MaxTheta and, if
--          thetaDot points outward (theta * thetaDot > 0), thetaDot = 0.

local CFrame = CFrame or require("@lune/roblox").CFrame

local Crane = {}
Crane.__index = Crane

local function sign(x: number): number
	if x > 0 then
		return 1
	elseif x < 0 then
		return -1
	end
	return 0
end

function Crane.new(config)
	return setmetatable({
		cfg = config,
		x = config.Trolley.StartX,
		v = 0,
		a_t = 0,
		target = config.Trolley.StartX,
		theta = 0,
		thetaDot = 0,
		L = config.Rope.LLoaded,
		swing = true,
		easing = false,
		easeTick = 0,
		easeTheta0 = 0,
	}, Crane)
end

function Crane:setTarget(x: number)
	local g = self.cfg.Gantry
	self.target = math.clamp(x, g.TravelMinX, g.TravelMaxX)
end

-- Carries theta and thetaDot over unchanged.
function Crane:setLength(L: number)
	self.L = L
end

function Crane:setSwingEnabled(on: boolean)
	self.swing = on
	if not on then
		self.theta, self.thetaDot = 0, 0
	end
end

-- Starts the hoist ease (§5b): theta goes linearly to 0 over Hoist.EaseSeconds
-- with the pendulum frozen; at the end theta = thetaDot = 0 exactly. step()
-- advances it (the trolley keeps moving meanwhile); state().easing is true until done.
-- Calling it while an ease is running does nothing.
function Crane:easeToRest()
	if self.easing then
		return
	end
	self.easing = true
	self.easeTick = 0
	self.easeTheta0 = self.theta
end

function Crane:_stepEase(dt: number)
	local ticks = math.floor(self.cfg.Hoist.EaseSeconds / dt + 0.5)
	self.easeTick += 1
	if self.easeTick >= ticks then
		self.theta, self.thetaDot = 0, 0
		self.easing = false
		return
	end
	local seconds = ticks * dt
	self.theta = self.easeTheta0 * (1 - self.easeTick / ticks)
	self.thetaDot = -self.easeTheta0 / seconds
	if not self.swing then
		-- D1 (CL-004 M1.1 review): swing switched off during the ease keeps
		-- theta at 0; the ease still counts its 12 ticks (decision 4).
		self.theta, self.thetaDot = 0, 0
	end
end

function Crane:_stepTrolley(dt: number)
	local t = self.cfg.Trolley
	local vOld = self.v
	local remaining = self.target - self.x
	local dist = math.abs(remaining)
	if dist < t.SnapDistance and math.abs(vOld) < t.SnapSpeed then
		self.x = self.target
		self.v = 0
	else
		local dir = sign(remaining)
		local vs = vOld * dir -- speed toward the target (negative: moving away)
		local v
		if vs < 0 then
			v = vOld + dir * t.Accel * dt -- brake, then head for the target
		elseif dist <= vs * vs / (2 * t.Accel) + t.DecelMargin then
			v = dir * math.max(vs - t.Accel * dt, 0) -- decelerate, never reverse
		else
			v = vOld + dir * t.Accel * dt
		end
		self.v = math.clamp(v, -t.MaxSpeed, t.MaxSpeed)
		self.x += self.v * dt
	end
	self.a_t = (self.v - vOld) / dt
end

function Crane:_stepPendulum(dt: number)
	if self.easing then
		self:_stepEase(dt)
		return
	end
	if not self.swing then
		self.theta, self.thetaDot = 0, 0
		return
	end
	local p = self.cfg.Pendulum
	local L = self.L
	-- theta'' = -(g/L) sin(theta) - (a_t/L) cos(theta) - c theta'   (semi-implicit Euler)
	local acc = -(p.Gravity / L) * math.sin(self.theta) - (self.a_t / L) * math.cos(self.theta) - p.Damping * self.thetaDot
	self.thetaDot += acc * dt
	self.theta += self.thetaDot * dt
	if math.abs(self.theta) > p.MaxTheta then
		self.theta = sign(self.theta) * p.MaxTheta
		if self.theta * self.thetaDot > 0 then
			self.thetaDot = 0
		end
	end
end

function Crane:step()
	local dt = self.cfg.Step
	self:_stepTrolley(dt)
	self:_stepPendulum(dt)
end

function Crane:state()
	return {
		x = self.x,
		v = self.v,
		a_t = self.a_t,
		theta = self.theta,
		thetaDot = self.thetaDot,
		L = self.L,
		easing = self.easing,
	}
end

-- Container centre (x + L sin th, pivotY - L cos th, 0); roll th/2 so the
-- container leans toward the rope (CCW on screen for th > 0), AT37.
function Crane:containerCFrame()
	local th, L = self.theta, self.L
	local pivotY = self.cfg.Gantry.TrolleyPivotY
	return CFrame.new(self.x + L * math.sin(th), pivotY - L * math.cos(th), 0) * CFrame.Angles(0, 0, th / 2)
end

return Crane
