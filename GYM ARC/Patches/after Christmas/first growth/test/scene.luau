--[[ The first growth on the real StageBodyClient (stand-in world of ../../../2026-12-24 skin clothes/test). Run there:
V19=on REALWAIT=1 FIRST=on MORE="../../../after Christmas/first growth/test/scene" lune run test_skin.luau new bodies fix v19     (FIRST left out = today's script: must FAIL)
WHAT = growth | table | arms | doctor ]]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
return function(c, set)
	local W, wait, me, RS, say = c.W, c.wait, c.me, c.RS, c.say
	local Muscles, Body = c.req(c.config.Muscles), c.req(c.config.Body)
	local CF = roblox.CFrame
	local PARTS = { "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }
	local byMesh = {} for g = 0, 25 do for _, n in PARTS do byMesh[n .. "|" .. set["GS" .. g][n].MeshId] = g end end
	local function size(n) return byMesh[n .. "|" .. me.Character[n].MeshId] end
	local function text() local t = {} for _, p in { "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftUpperLeg", "LeftLowerLeg" } do table.insert(t, tostring(size(p))) end return table.concat(t, "/") end
	local ROWS = { arms = { 6, 7, 8, 9, 9, 10, 11, 11, 12, 13, 14, 14, 15, 16, 17, 17, 18, 19, 20, 20 }, trunk = { 6, 7, 7, 8, 9, 10, 10, 11, 12, 13, 13, 14, 15, 16, 16, 17, 18, 19, 19, 20 }, legs = { 6, 6, 7, 8, 9, 9, 10, 11, 12, 12, 13, 14, 15, 15, 16, 17, 17, 18, 19, 20 } }
	local KIND = { Biceps = "arms", Triceps = "arms", Forearms = "arms", Quads = "legs", Hamstrings = "legs", Glutes = "legs", Calves = "legs" }
	local function wearRow(n) -- what the server sends at growth n
		local o = {} for i, m in Muscles.List do o[i] = string.format("%.3f", Muscles.CurveShare(if n == 0 then 0 else ROWS[KIND[m.id] or "trunk"][n])) end me:SetAttribute("MuscleG", table.concat(o, ","))
	end
	local function height(h) me.Character.Humanoid.BodyHeightScale.Value = Body.DrawScale(h / 60) end
	local S = process.env.WHAT
	if S == "growth" then
		W.DOWNLOAD = 3 -- (a mesh nobody has asked for takes 3 s, as on a phone)
		wearRow(0) wait(12) say(text() == "0/0/0/0/0/0", "a new player stands there as the stock body", text())
		local mixed, last = 0, nil
		W.RunService.PreRender:Connect(function() local z, n = 0, 0 for _, p in PARTS do local g = size(p) if g == 0 then z += 1 elseif g then n += 1 end end if z > 0 and n > 0 then mixed += 1 end end)
		-- GrowthFX (Onboarding.GrowTransformSeconds = 4): the gold glow (GrowthCharge) for .85 s, then it asks the server; the gold figure stands there 1.45 s more
		local function growth(n, h, want) local glow = c.new("Highlight", me.Character, "GrowthCharge") wait(0.85) glow:Destroy() local t0 = W.now() wearRow(n) height(h) repeat wait() until text() == want or W.now() - t0 > 8 return W.now() - t0 end
		local t = growth(1, 64.3, "6/6/6/6/6/6")
		say(t < 1.45, "Growth Spurt 1: size 6 is on before the gold figure goes (1.45 s), its shapes were loaded ahead", string.format("%s after %.2f s", text(), t))
		say(mixed == 0, "never half old, half new", mixed .. " frames") say(process.env.FIRST ~= "on" or me:GetAttribute("BodySizeOn") == 6, "BodySizeOn says 6", tostring(me:GetAttribute("BodySizeOn")))
		wait(6) t = growth(2, 64.9, "7/7/7/7/6/6") say(t < 1.45, "Growth Spurt 2 is on in time as well", string.format("%s after %.2f s", text(), t))
	elseif S == "doctor" then -- the check for the game itself (../GymArcDoctorFirstGrowth.luau): does it pass on the right thing and fail on the wrong one?
		W.DOWNLOAD = 3 local D = c.req(c.module(c.toolsF, "GymArcDoctorFirstGrowth", c.read("../../after Christmas/first growth/GymArcDoctorFirstGrowth.luau")))
		for _, p in me.Character:GetChildren() do if p:IsA("BasePart") and p.Name:find("UpperArm") then p.CFrame = CF.new(p.Position) end end
		local got = {} local function out(st, _, who, t) got[who] = st print("      " .. st .. " " .. who .. ": " .. t) end
		wearRow(0) wait(12) D.Body(out, 0) say(got["size after growth 0"] == "PASS" and got["height after growth 0"] == "PASS", "Doctor: the stock body passes as growth 0")
		D.Body(out, 1) say(got["size after growth 1"] == "FAIL" and got["height after growth 1"] == "FAIL", "Doctor: the stock body fails as growth 1")
		local done = false W.task.spawn(function() D.Watch(out, 1, 20) done = true end)
		local function hide(v) for _, p in me.Character:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = v end end end
		wait(1) local glow = c.new("Highlight", me.Character, "GrowthCharge") wait(0.85) hide(1) glow:Destroy() wearRow(1) height(64.3) wait(1.45) hide(0) wait(5) repeat wait() until done
		say(got["growth 1, the first moment the new body is seen"] == "PASS" and got["growth 1, the new size is on"] == "PASS", "Doctor: the growth is seen in its new size at once")
		-- arms crossed through the body must fail the check of size 0
		wearRow(0) wait(5) for _, s in { "Left", "Right" } do local u = me.Character[s .. "UpperArm"] u.CFrame = CF.new(u.Position) * CF.Angles(0, 0, math.rad(if s == "Left" then 40 else -40)) end D.Body(out, 0)
		say(got["arms of size 0 (stand still)"] == "FAIL", "Doctor: arms wound into the body are caught")
		for _, s in { "Left", "Right" } do local u = me.Character[s .. "UpperArm"] u.CFrame = CF.new(u.Position) end
		-- the walk with the sizes today's server sends (numbers.luau losers): the ranks' extra on arms at 16 and on legs at 17 must be caught, the table must pass
		local function wear(t, a, f, l) local o = {} for i, m in Muscles.List do o[i] = string.format("%.3f", Muscles.CurveShare(if m.id == "Forearms" then f elseif KIND[m.id] == "arms" then a elseif KIND[m.id] == "legs" then l else t)) end me:SetAttribute("MuscleG", table.concat(o, ",")) wait(5) end
		wear(16, 20, 22, 16) height(71.7) D.Body(out, 16) wear(17, 17, 17, 25) height(72.3) D.Body(out, 17)
		say(got["size after growth 16"] == "FAIL" and got["size after growth 17"] == "FAIL" and got["growth 16 to 17, nothing gets smaller"] == "FAIL", "Doctor: today's growths 16 and 17 fail, the shrinking arms too")
		wearRow(16) wait(5) D.Body(out, 16) wearRow(17) wait(5) D.Body(out, 17)
		say(got["size after growth 17"] == "PASS" and got["growth 16 to 17, nothing gets smaller"] == "PASS" and D.Counter(14) == 11 and D.Counter(17) == 15 and D.Counter(25) == 25, "Doctor: the table's growths 16 and 17 pass")
	elseif S == "table" then
		local bad = {} for n = 1, 20 do wearRow(n) wait(5) local a, t, l = ROWS.arms[n], ROWS.trunk[n], ROWS.legs[n] local want = table.concat({ t, t, a, a, l, l }, "/") if text() ~= want then table.insert(bad, n .. ": " .. text() .. " not " .. want) end end
		say(#bad == 0, "the body wears the 20 rows, one after the other", table.concat(bad, "; "))
		bad = {} for _, n in { 3, 9, 14, 18, 2, 1 } do wearRow(n) wait(5) local a, t, l = ROWS.arms[n], ROWS.trunk[n], ROWS.legs[n] local want = table.concat({ t, t, a, a, l, l }, "/") if text() ~= want then table.insert(bad, n .. ": " .. text() .. " not " .. want) end end
		say(#bad == 0, "and in any order", table.concat(bad, "; "))
	elseif S == "arms" then
		local lean, raise, pose, hold = 5, 0, true, false -- (the standing pose: 5 degrees out, elbow 20)
		W.each = function() if not pose then return end for _, s in { "Left", "Right" } do local b = me.Character local u, l = b and b:FindFirstChild(s .. "UpperArm"), b and b:FindFirstChild(s .. "LowerArm") if u and l then
			u[s .. "Shoulder"].Transform = CF.Angles(math.rad(raise), 0, math.rad(if s == "Left" then -lean else lean)) l[s .. "Elbow"].Transform = CF.Angles(math.rad(20), 0, 0) end end end
		local got = {} local fire = W.PreSimulation.Fire
		local function out(s) local down = me.Character[s .. "UpperArm"][s .. "Shoulder"].Transform:VectorToWorldSpace(roblox.Vector3.new(0, -1, 0)) return math.deg(math.asin(math.clamp(if s == "Left" then -down.X else down.X, -1, 1))) end
		W.PreSimulation.Fire = function(self, ...) local r = fire(self, ...) if me.Character and me.Character:FindFirstChild("LeftUpperArm") then got = { out("Left"), out("Right") } end return r end
		local function is(want, what) local lo, hi = 99, -99 for _ = 1, 20 do wait(0.02) lo, hi = math.min(lo, got[1], got[2]), math.max(hi, got[1], got[2]) end say(math.abs(lo - want) < 0.3 and math.abs(hi - want) < 0.3, what, string.format("%.1f to %.1f degrees out", lo, hi)) end
		wearRow(0) wait(6) is(0, "size 0 standing: both arms 5 degrees further in, as in the approved row")
		wait(2) is(0, "still the same two seconds later: nothing adds up")
		pose = false wait(0.5) is(0, "nobody writes the pose any more: no drift") pose = true
		-- (found by the checker) an engine that hands the pose back a hair different, with nobody writing it or only now and then: never further in than straight down
		local noise, every, n = 0, 1, 0 W.PreSimulation:Connect(function() if noise > 0 then for _, s in { "Left", "Right" } do local u = me.Character:FindFirstChild(s .. "UpperArm") if u then u[s .. "Shoulder"].Transform += roblox.Vector3.new(noise, 0, 0) end end end end)
		local each = W.each W.each = function() n += 1 if n % every == 0 then each() end end
		pose = false noise = 1e-6 wait(1.5) is(0, "a hair of difference in the pose handed back, nobody writing: no winding in")
		pose = true every = 6 wait(1) do local lo = 99 for _ = 1, 40 do wait(0.02) lo = math.min(lo, got[1], got[2]) end say(lo > -0.3, "the same with an animation that writes every sixth frame", string.format("%.1f degrees at the furthest in", lo)) end noise, every = 0, 1 wait(0.5)
		raise = 80 wait(0.5) is(5, "a raised arm is left alone") raise = 0
		W.PreSimulation:Connect(function() if hold then Body.HandsPlaced[me.Character] = W.now() end end) hold = true wait(1) is(5, "hands placed by a machine: left alone") hold = false wait(1) is(0, "off the machine: hangs again")
		wearRow(1) wait(5) is(5, "size 6: its own arms, untouched")
		wearRow(0) wait(5) is(0, "back at size 0")
		if process.env.FIRST == "on" then c.config.GrowthSpurts:SetAttribute("FirstGrowth", nil) wait(1) is(5, "switch off: as today") pose = false wait(0.5) is(5, "and the pose is given back") end
	end
end
