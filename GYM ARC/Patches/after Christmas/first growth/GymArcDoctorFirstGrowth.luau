--[[ GymArcDoctorFirstGrowth (26 Dec, body-limbs): the first growth as a player sees it, on this client. The sizes stand here on their own, not read from the patch.
  local D = require(this module)   out(status, code, who, text)
  D.Step(n)              SERVER, temporary data only: you at growth n with muscles at 0 and the rank counter a real save has there (the ranks' old extra went by it).
  D.Body(out, n)         your body after growth n, muscles at 0: every part has its size, none is smaller than at the last call, the height is right. D.Body(out, 0) = a new player: stock body, arms hanging.
  The walk 0 to 25:      for each n: Step(n) on the server, wait 4 s, Body(out, n) on the client. v5026 fails it from growth 1 on by the sizes, and at 17 and 21 parts get smaller.
  D.Watch(out, n, 60)    call it, then do the growth (n = its number) within 60 s. Every frame: the first moment the real body can be seen again after the gold figure
                         it has its new size and height, no part is ever smaller than before, never half stock and half grown. ]]
local Players, RunService, RS = game:GetService("Players"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local M = {}
local ROWS = { arms = { 6, 7, 8, 9, 9, 10, 11, 11, 12, 13, 14, 14, 15, 16, 17, 17, 18, 19, 20 }, trunk = { 6, 7, 7, 8, 9, 10, 10, 11, 12, 13, 13, 14, 15, 16, 16, 17, 18, 19, 19 },
	legs = { 6, 6, 7, 8, 9, 9, 10, 11, 12, 12, 13, 14, 15, 15, 16, 17, 17, 18, 19 },
	height = { 64.3, 64.9, 65.4, 65.9, 66.4, 67.0, 67.5, 68.0, 68.6, 69.1, 69.6, 70.2, 70.7, 71.2, 71.7, 72.3, 72.8, 73.3, 73.9 } }
local PARTS = { UpperTorso = "trunk", LowerTorso = "trunk", LeftUpperArm = "arms", RightUpperArm = "arms", LeftLowerArm = "arms", RightLowerArm = "arms",
	LeftUpperLeg = "legs", RightUpperLeg = "legs", LeftLowerLeg = "legs", RightLowerLeg = "legs" }
local function number(id: any): string return string.match(tostring(id), "(%d%d%d%d+)%D*$") or "" end
local sizeOf: { [string]: number } = {}
local function learn()
	if next(sizeOf) then return end
	for g = 0, 25 do for name in pairs(PARTS) do sizeOf[name .. number((RS :: any).BodyStagesV19["GS" .. g][name].MeshId)] = g end end
end
local function sizes(c: any): { [string]: number? } local t = {} for name in pairs(PARTS) do local p = c:FindFirstChild(name) t[name] = p and sizeOf[name .. number(p.MeshId)] end return t end
local function text(t) return string.format("trunk %s, arms %s/%s, legs %s/%s", tostring(t.UpperTorso), tostring(t.LeftUpperArm), tostring(t.LeftLowerArm), tostring(t.LeftUpperLeg), tostring(t.LeftLowerLeg)) end
local function wrong(t, n: number): string? for name, row in pairs(PARTS) do local want = if n == 0 then 0 else ROWS[row][n] or n if t[name] ~= want then return name .. " is " .. tostring(t[name]) .. ", not " .. want end end return nil end
-- the height the server gave the body, 5'0" = 1 (Config.Body.DrawScale: drawn = the number on the screen)
local function tall(c: any, n: number): (boolean, string)
	local want = if n == 0 then 60 else ROWS.height[n]
	if not want then return true, "" end
	local value = c.Humanoid.BodyHeightScale.Value
	local scale = (require(RS.Shared.Config.Body) :: any).DrawScale(want / 60)
	return math.abs(value - scale) < 0.004, string.format("height scale %.3f, %.3f wanted (%.1f inches)", value, scale, want)
end
function M.Counter(n: number): number local best = 0 for a = 1, 25 do if 6 + math.floor(a * 19 / 25 + 0.5) <= n then best = a end end return best end -- (as PlayerData.AlterForSpurts)
function M.Step(n: number): string
	assert(RunService:IsServer() and RunService:IsStudio() and workspace:GetAttribute("FreshPlayer") == true, "only on the server of a Play with temporary data")
	local admin, name = game:GetService("ServerStorage").Admin, Players:GetPlayers()[1].Name
	admin:Invoke("muscle", name, "all", 0) admin:Invoke("alter", name, M.Counter(n)) admin:Invoke("spurts", name, n)
	return "growth " .. n .. ", rank counter " .. M.Counter(n)
end
local lastN, lastSizes = nil :: number?, nil :: any
function M.Body(out, n: number)
	learn()
	local c: any = Players.LocalPlayer.Character
	local t = sizes(c) local bad = wrong(t, n)
	out(if bad then "FAIL" else "PASS", "FIRSTGROWTH", "size after growth " .. n, text(t) .. (if bad then ": " .. bad else ""))
	if lastSizes and lastN and n > lastN then
		local less = {} for name in pairs(PARTS) do if t[name] and lastSizes[name] and t[name] < lastSizes[name] then table.insert(less, name .. " " .. lastSizes[name] .. " to " .. t[name]) end end
		out(if #less > 0 then "FAIL" else "PASS", "FIRSTGROWTH", "growth " .. lastN .. " to " .. n .. ", nothing gets smaller", table.concat(less, ", "))
	end
	lastN, lastSizes = n, t
	local ok, h = tall(c, n) out(if ok then "PASS" else "FAIL", "FIRSTGROWTH", "height after growth " .. n, h)
	if n > 0 then return end
	-- how far the arms lean out, over a breath of the standing pose
	local most, least = -90, 90
	for _ = 1, 60 do RunService.PreRender:Wait() for side, x in pairs({ Left = -1, Right = 1 }) do
		local upper, trunk = c[side .. "UpperArm"], c.UpperTorso
		local lean = math.deg(math.asin(math.clamp(trunk.CFrame:VectorToObjectSpace(-upper.CFrame.UpVector).X * x, -1, 1))) most, least = math.max(most, lean), math.min(least, lean) end end
	out(if most < 3 and least > -3 then "PASS" else "FAIL", "FIRSTGROWTH", "arms of size 0 (stand still)", string.format("%.1f to %.1f degrees further out than they are modelled (today about 5, wanted about 0; minus = into the body)", least, most))
end
function M.Watch(out, n: number, seconds: number)
	learn()
	local me, t0 = Players.LocalPlayer, os.clock()
	local function seen(c: any): boolean local p = c:FindFirstChild("UpperTorso") return p ~= nil and p.Transparency < 0.98 and p.LocalTransparencyModifier < 0.98 end
	local c: any = me.Character local before = sizes(c)
	while not c:FindFirstChild("GrowthCharge") do if os.clock() - t0 > seconds then out("SKIP", "FIRSTGROWTH", "growth " .. n, "no growth came") return end RunService.PreRender:Wait() end
	local glow, gone, on, first, less, mixed = os.clock(), nil, nil, nil, nil, 0
	while os.clock() - glow < 14 and not (first and on and os.clock() - first[1] > 1) do
		RunService.PreRender:Wait()
		local now, t = os.clock(), sizes(c)
		if not gone and not seen(c) then gone = now end
		if not on and not wrong(t, n) then on = now end
		if gone and not first and seen(c) then local ok, h = tall(c, n) first = { now, wrong(t, n) or (if ok then false else h), text(t) } end
		local z, g = 0, 0 for name in pairs(PARTS) do local s = t[name] if s == 0 then z += 1 elseif s then g += 1 end if s and before[name] and s < before[name] then less = less or name .. " " .. before[name] .. " to " .. s end end
		if z > 0 and g > 0 then mixed += 1 end
	end
	out(if first and not first[2] then "PASS" else "FAIL", "FIRSTGROWTH", "growth " .. n .. ", the first moment the new body is seen",
		if not first then (if gone then "the real body never came back" else "the body was never hidden") else string.format("%s, %.2f s after the gold glow began%s", first[3], first[1] - glow, if first[2] then ": " .. first[2] else ""))
	out(if on then "PASS" else "FAIL", "FIRSTGROWTH", "growth " .. n .. ", the new size is on", if on then string.format("%.2f s after the gold glow began%s", on - glow, if first then string.format(", %.2f s before it is seen", first[1] - on) else "") else text(sizes(c)))
	out(if less then "FAIL" else "PASS", "FIRSTGROWTH", "growth " .. n .. ", nothing gets smaller", less or "")
	out(if mixed > 0 then "FAIL" else "PASS", "FIRSTGROWTH", "growth " .. n .. ", never half stock", mixed .. " frames")
end
return M
