--!nocheck
-- Minimal repro (CL-006): swing switched OFF during crane:easeToRest() brings theta back. Run from CFX001_CL006/: lune run defects/repro/D1_swing_off_during_ease.luau
-- Uses CL-005's M1.1 delivery (evidence copy, manifest-verified). Expected per CL-004 review / §5 'SwingEnabled=false: theta = theta' = 0 every step'.
local Config = require("../../evidence/cl005_m11_delivery_original/CFX/src/shared/Config")
local Crane = require("../../evidence/cl005_m11_delivery_original/CFX/src/client/Core/Crane")
local cr = Crane.new(Config)
cr:setTarget(28); for _ = 1, 300 do cr:step() end            -- swing it up
cr:easeToRest(); cr:step(); cr:step()
cr:setSwingEnabled(false)
local worst = 0
for i = 1, 10 do cr:step(); local s = cr:state(); worst = math.max(worst, math.abs(s.theta)); print(i + 2, s.theta, s.thetaDot, s.easing) end
print(worst == 0 and "OK: theta stays 0" or ("DEFECT D1: theta returned up to " .. worst .. " rad with swing off"))
