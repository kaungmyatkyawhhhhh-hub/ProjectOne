-- offline check of the rep curve: length, biggest step per frame, what taps do
local fs, luau = require("@lune/fs"), require("@lune/luau")
local src = fs.readFile("HeavyLift.luau")
src = src:gsub("return HeavyLift%s*$", "return { H = HeavyLift, plan = plan, endT = endT, lockT = lockT }")
local any; any = setmetatable({}, { __index = function(_, k) return any end, __call = function() return any end })
local stick = { StickingPoint = { BenchPress = 0.31, Squat = 0.44, Deadlift = 0.65 } }
local g = { WaitForChild = function() return any end, GetService = function(_, n) return if n == "Players" then { LocalPlayer = {} } else any end }
local env = setmetatable({ game = g, workspace = any, script = any, Enum = any, Color3 = any, CFrame = any, Vector3 = any, UDim2 = any, Vector2 = any, TweenInfo = any, Instance = any,
	require = function() env_n = (env_n or 0) + 1 return if env_n == 5 then stick else any end }, { __index = getfenv and getfenv() or _G })
env.math, env.setmetatable, env.type, env.ipairs, env.pairs, env.table, env.os, env.tostring, env.string, env.next, env.pcall = math, setmetatable, type, ipairs, pairs, table, os, tostring, string, next, pcall
local M = luau.load(src, { environment = env, injectGlobals = true })()
for _, c in { { "BenchPress", false, 0.3 }, { "Squat", false, 0.6 }, { "Deadlift", true, 0.1 }, { "Curl", true, 0.2 } } do
	for band = 1, 4, 3 do
		for _, taps in { {}, { 1.05, 1.3, 1.6 }, { 0.3, 0.6, 0.9, 1.2, 1.5, 1.8, 2.1 } } do
			local st = { pose = c[1], contract = c[2] }
			st.heavy = M.plan(st, c[3], "lower", band, 0)
			local t, last, jump, ti, done = 0, nil, 0, 1, nil
			while t < 8 do
				if taps[ti] and t >= taps[ti] then M.H.Push(st, t) ti += 1 end
				local d, ph = M.H.Depth(st, t)
				if last then jump = math.max(jump, math.abs(d - last)) end
				last = d
				if ph == "done" then done = t break end
				t += 1 / 60
			end
			print(string.format("%-10s band %d taps %d  lockout %.2f  end %.2f  biggest step %.3f", c[1], band, #taps, M.lockT(st.heavy), done or -1, jump))
		end
	end
end
