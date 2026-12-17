--!nocheck
-- usage (from CFX001_CL006/): lune run tests/run_m1.luau
-- CFX_VARIANT=<name> picks a deliberately wrong oracle (harness validation). CFX_IMPL=<path to adapter module> binds CL-005's code (later).
local process = require("@lune/process")
local T = require("./lib/T")
local V = {
	oracle = {}, wrong_period = { g = 40 }, no_damping = { c = 0 }, roll_flip = { rollFlip = true }, round_targeting = { round = true },
	no_clamp = { noClamp = true }, clamp_keeps_vel = { clampKeepsVel = true }, swing_leak = { swingLeak = true }, lean_wrong = { leanWrong = true },
	at_flip = { aTflip = true }, const_L = { constL = true }, slot_ignores_roll = { slotIgnoresRoll = true }, wrong_T = { wrongT = true },
	stale_landing = { staleLanding = true }, wrong_weights = { weights = { -2, -1, 1, 1, 2 } }, spring_fast = { springPeriod = 0.3 }, no_wobble = { noWobble = true },
	bob_big = { bobAmp = 0.3 }, nondet = { nondet = true },
	topple_17 = { topple17 = true }, topple_spring = { toppleSpring = true }, ease_cosine = { easeCosine = true }, ease_no_zero = { easeNoZero = true },
	d1_bug = { d1Bug = true }, rock_big = { rockAmp = 5 }, rock_long = { rockSecs = 2.5 },
}
local Impl
local implPath = process.env.CFX_IMPL
if implPath and implPath ~= "" then
	Impl = require(implPath)()
	Impl.name = "CL-005 implementation"
else
	local OracleAPI = require("../ref/OracleAPI")
	local name = process.env.CFX_VARIANT or "oracle"
	assert(V[name], "unknown variant " .. name)
	local variant = table.clone(V[name]); variant.name = name
	Impl = OracleAPI.new(variant)
end
require("./m1_api_tests")(Impl)
if process.env.CFX_EXTRA == "1" then require("./m11_extra_tests")(Impl) end
local s = T.summary(process.env.CFX_OUT)
if s.FAIL + s.ERROR > 0 then process.exit(1) end
