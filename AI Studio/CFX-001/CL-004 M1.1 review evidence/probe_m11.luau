local Config = require("./src/shared/Config")
local Crane = require("./src/client/Core/Crane")
local Ship = require("./src/client/Core/Ship")
local c = Crane.new(Config)
c:setTarget(Config.Gantry.TravelMaxX)
for i = 1, 40 do c:step() end
print("theta before ease", c:state().theta)
c:easeToRest()
c:step(); c:step()
c:setSwingEnabled(false)
print("after swing off, theta", c:state().theta, "easing", c:state().easing)
local worst = 0
for i = 1, 12 do c:step(); worst = math.max(worst, math.abs(c:state().theta)) end
print("max |theta| with swing OFF during remaining ease", worst, "easing", c:state().easing)
-- ease from clamp, check monotone & exact
local c2 = Crane.new(Config); c2.theta = Config.Pendulum.MaxTheta; c2:easeToRest()
local prev = c2.theta; local mono = true
for i = 1, 12 do c2:step(); if math.abs(c2.theta) > math.abs(prev) + 1e-12 then mono = false end; prev = c2.theta end
print("ease from clamp monotone", mono, "end", c2.theta, c2.thetaDot, c2.easing)
-- ship: topple during rock, then rock ignored; jump check
local s = Ship.new(Config); for _, col in {5,5,4} do s:addLanding(col) end
for i = 1, 30 do s:step() end
s:rockUnsafe(); for i = 1, 20 do s:step() end
local r0 = s:state().roll; s:topple(); s:step()
print("roll jump at topple (deg)", math.deg(s:state().roll - r0), "rocking", s:state().rocking)
for i = 1, 40 do s:step() end
print("held roll deg", math.deg(s:state().roll), "M", s:state().M)
s:rockUnsafe(); s:step(); print("rock after topple ignored", not s:state().rocking, math.deg(s:state().roll))
-- rock continuity at end
local s2 = Ship.new(Config); for i = 1, 120 do s2:step() end; s2:rockUnsafe()
local maxJump = 0; local last = s2:state().roll
for i = 1, 95 do s2:step(); maxJump = math.max(maxJump, math.abs(s2:state().roll - last)); last = s2:state().roll end
print("max per-step roll change during rock (deg)", math.deg(maxJump))
