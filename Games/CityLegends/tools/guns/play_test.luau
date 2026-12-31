--[[ Guns and robberies in a Play, by hand (26 Dec 2026). Run in EDIT, in your Studio turn, with the test store on
	(tools/perf/test_store.luau) and _PlayKit in. It puts in three helpers: _GunTest, _GunTestRun, _GunTestServer. MODE = "off" takes them out.
	Why helpers and not pasted code: the command line has its own copy of every module, so there Driving and OnFoot know nothing.
	In the Play, on the client:  local T = game.ReplicatedStorage._T   T:Invoke("foot")  ("look", pos)  ("prompt", name)
		("hand", mistake first?, seconds?)  ("fire", seconds)  ("follow", studs behind the truck, seconds, fire?)  ("lay")  ("say") = what happened since
	On the server:  local S = game.ServerStorage._S   S:Invoke("tp", pos, look)  ("state")  ("cash", n)  ("unloot")
	Names: GunStore, RobAtm; the vault's and the cases' prompts are called ProximityPrompt (their part: VaultPrompt, CashCart1..4, Glass).
	A teleport out of a building with a running shutter costs the bag: that is the rule, not a fault. ]]
local MODE = "on"
local RS, SPS, SSS = game.ReplicatedStorage, game.StarterPlayer.StarterPlayerScripts, game.ServerScriptService
for _, x in { { RS, "_GunTest" }, { SPS, "_GunTestRun" }, { SSS, "_GunTestServer" } } do
	local old = x[1]:FindFirstChild(x[2])
	if old then old:Destroy() end
end
if MODE == "off" then return "helpers out" end
local function put(class, name, parent, source)
	local s = Instance.new(class)
	s.Name, s.Source, s.Parent = name, source, parent
end
put("ModuleScript", "_GunTest", RS, [==[
local p = game.Players.LocalPlayer
local RS = game.ReplicatedStorage
local C = p.PlayerScripts.Client
local R = RS.Remotes
local T = { ev = {}, lock = nil }
local t0 = os.clock()
local function ev(s) table.insert(T.ev, string.format("%.1f %s", os.clock() - t0, s)) end
local function flat(m)
	local o = {}
	for k, v in m do table.insert(o, k .. "=" .. (if type(v) == "table" then "{" .. flat(v) .. "}" else tostring(v))) end
	return table.concat(o, " ")
end
for _, n in { "RobPush", "GunPush", "TruckPush", "BankEvent", "CrimeEvent" } do
	local r = R:FindFirstChild(n)
	if r then r.OnClientEvent:Connect(function(m, ...) if type(m) == "table" then if m.kind == "lock" then T.lock = m end ev(n .. " " .. flat(m)) else ev(n .. " " .. tostring(m)) end end) else ev(n .. " IS NOT THERE") end
end
for _, a in { "Loot", "LootMelt", "Wanted", "Gun", "HasGun", "RobStreak", "Lockup", "Trapped" } do p:GetAttributeChangedSignal(a):Connect(function() if a ~= "Loot" or not p:GetAttribute("LootMelt") then ev(a .. "=" .. tostring(p:GetAttribute(a))) end end) end
local errs = {}
game:GetService("LogService").MessageOut:Connect(function(m, k) if k == Enum.MessageType.MessageError then errs[m:sub(1, 200)] = (errs[m:sub(1, 200)] or 0) + 1 end end)
function T.say() local o = table.concat(T.ev, "\n") T.ev = {} for m, n in errs do o ..= "\nERROR " .. n .. "x " .. m end errs = {} return o .. "\ncash " .. tostring(p:GetAttribute("Cash")) .. " loot " .. tostring(p:GetAttribute("Loot")) .. " wanted " .. tostring(p:GetAttribute("Wanted")) end
function T.foot() p:SetAttribute("TestDrive", nil) if require(C.Driving).isDriving() then require(C.OnFoot).getOut() end for _ = 1, 80 do if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then return "on foot at " .. tostring(p.Character.HumanoidRootPart.Position) end task.wait(0.1) end return "never on foot" end
function T.look(at, back, up)
	local root = p.Character.HumanoidRootPart
	local away = Vector3.new(root.Position.X - at.X, 0, root.Position.Z - at.Z).Unit
	workspace.CurrentCamera.CFrame = CFrame.lookAt(root.Position + away * (back or 9) + Vector3.new(0, up or 3, 0), at)
end
function T.prompt(name, near)
	local best, d = nil, 60
	for _, x in workspace:GetDescendants() do
		if x:IsA("ProximityPrompt") and x.Name == name and x.Enabled and x.Parent:IsA("BasePart") then
			local e = (x.Parent.Position - (near or p.Character.HumanoidRootPart.Position)).Magnitude
			if e < d then best, d = x, e end
		end
	end
	if not best then return "no prompt " .. name end
	T.lock = nil
	local root = p.Character.HumanoidRootPart
	workspace.CurrentCamera.CFrame = CFrame.lookAt(root.Position + (root.Position - best.Parent.Position).Unit * 8 + Vector3.new(0, 4, 0), best.Parent.Position)
	task.wait(0.4)
	best:InputHoldBegin() task.wait(best.HoldDuration + 0.2) best:InputHoldEnd()
	return string.format("%s '%s' at %.0f studs, hold %.1f", best.Name, best.ActionText, d, best.HoldDuration)
end
-- plays the open hand game with the screen's own functions, as a finger would. bad: one mistake first. most: seconds
function T.hand(bad, most)
	local H, HG = require(RS.Shared.HandData), require(C.HandGames)
	local w = os.clock()
	while not HG.open() and os.clock() - w < 3 do task.wait() end
	local g = HG.open()
	if not g then return "no hand game" end
	local start, wrong, tapped, angle, k0, back = os.clock(), bad, 0, 0, 0, 0
	local o = {}
	while HG.open() == g and os.clock() - start < (most or 30) do
		local dt = game:GetService("RunService").RenderStepped:Wait()
		if HG.open() ~= g or g.over then continue end
		local t = workspace:GetServerTimeNow() - g.t0
		if t < 0.1 then continue end
		if g.p.notes then
			for i, n in g.p.notes do
				if g.notes[i] and not g.gone[i] and t - n.t > 0.45 and (not n.red or wrong) then
					if n.red then wrong = false end
					local x, y = H.noteAt(n, t - n.t)
					g.game.down(g, Vector2.new((x - 0.5) * g.w, (0.5 - y) * g.h))
				end
			end
		elseif g.p.turn then
			if g.solved then continue end
			if k0 ~= g.k then k0, angle = g.k, 0 end
			if wrong and g.back then wrong, back = false, os.clock() + 1.5 end
			if g.back or os.clock() < back then angle = 0 continue end
			if not wrong and g.turned > g.p.turn + g.p.half * 0.8 then g.game.up(g) continue end -- (a slow picture: gone past it. Let go, it runs back)
			local want = if wrong then 900 else math.clamp((g.p.turn - angle) * 5, 25, 240)
			angle += want * dt * g.p.dir * (if g.p.dir < 0 then -1 else 1)
			local r = math.rad(angle * g.p.dir)
			g.game.down(g, g.off + Vector2.new(math.sin(r), -math.cos(r)) * 100)
			if not wrong and math.abs(g.turned - g.p.turn) < g.p.half * 0.5 then g.game.up(g) end
		elseif g.p.looks then
			if (H.camera(g.p, t + 0.05) == nil or wrong) and t - tapped > 0.12 then
				if H.camera(g.p, t) == "red" then wrong = false end
				tapped = t
				g.game.down(g, Vector2.zero)
			end
		else
			if g.asked then continue end
			if k0 ~= g.k then k0, angle = g.k, 0 end
			angle = if g.cutting then g.a + 8 else g.a
			local r = H.radius(g.p, angle) + math.sin(t * 7) * g.p.half * 0.5
			if wrong and g.a > 90 then wrong = false r += 0.6 end
			local s = math.rad(g.p.from + g.p.dir * angle)
			g.game.down(g, g.off + Vector2.new(math.sin(s), -math.cos(s)) * r * g.R)
		end
	end
	local cam = workspace.CurrentCamera
	return string.format("%.1f s, closed %s, camera %s, HUD %s, body %s", os.clock() - start, tostring(HG.open() ~= g), cam.CameraType.Name, tostring(require(C.UI).screen():FindFirstChild("HUD", true).Visible), tostring(p.Character and p.Character:FindFirstChild("Head") and p.Character.Head.LocalTransparencyModifier))
end
-- what the open one shows (for a picture): how old, its camera
function T.eye(name, a, b, c) -- another place for the camera, studs: away, up, looks at
	local g = require(C.HandGames).open()
	if not g then return "none open" end
	local look, dir = g.plane.Position, T.lock.dir
	if not dir then local d = p.Character.HumanoidRootPart.Position - look dir = Vector3.new(d.X, 0, d.Z).Unit end
	g.eye = CFrame.lookAt(look + dir * a + Vector3.new(0, b, 0), look + Vector3.new(0, c, 0))
	return "ok " .. tostring(T.lock.what)
end
local function button() return p.PlayerGui:FindFirstChild("FireButton", true) end
function T.fire(s) local b = button() if not b then return "no FIRE" end local seen = b.Parent.Visible b:SetAttribute("TestPress", true) task.wait(s) b:SetAttribute("TestPress", false) return "FIRE shown " .. tostring(seen) end
-- the car runs `back` studs behind the cash truck for s seconds (its way: shared/TruckPath), as a good driver would
function T.follow(back, s, fire)
	local Path, Driving = require(RS.Shared.TruckPath), require(C.Driving)
	local root = Driving.getRoot()
	if not root then return "not in a car" end
	local ends, shots = os.clock() + s, 0
	local conn = game:GetService("RunService").Heartbeat:Connect(function()
		local pos, dir, sps = Path.now(workspace:GetServerTimeNow())
		if pos then
			local at = pos - dir * back + Vector3.new(0, 3, 0)
			root.CFrame = CFrame.lookAt(at, at + dir)
			root.AssemblyLinearVelocity = dir * sps
		end
	end)
	task.wait(0.6)
	if fire then local b = button() if b then b:SetAttribute("TestPress", true) task.wait(0.1) b:SetAttribute("TestPress", false) shots = 1 end end
	while os.clock() < ends and Path.now(workspace:GetServerTimeNow()) do task.wait(0.1) end
	conn:Disconnect()
	root.AssemblyLinearVelocity = Vector3.zero
	return "fired " .. shots .. ", open " .. tostring(workspace:GetAttribute("TruckOpen")) .. ", loot " .. tostring(p:GetAttribute("Loot"))
end
-- where things stand on the screen: x, y, w, h
function T.lay()
	local o = { "screen " .. tostring(workspace.CurrentCamera.ViewportSize) }
	for _, n in { "GunTile", "Fire", "HandGame", "PayCard", "GetIn", "LootTile", "Toast", "GunMark" } do
		local g = p.PlayerGui:FindFirstChild(n, true)
		if g and g:IsA("GuiObject") then table.insert(o, string.format("%s %s %d,%d %dx%d", n, tostring(g.Visible), g.AbsolutePosition.X, g.AbsolutePosition.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y)) end
	end
	return table.concat(o, "\n")
end
return T
]==])
put("LocalScript", "_GunTestRun", SPS, [==[
game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("GunsClient")
local T = require(game.ReplicatedStorage:WaitForChild("_GunTest"))
local b = Instance.new("BindableFunction")
b.Name = "_T"
b.OnInvoke = function(name, ...) local ok, r = pcall(T[name], ...) return if ok then r else "FAIL " .. tostring(r) end
b.Parent = game.ReplicatedStorage
]==])
put("Script", "_GunTestServer", SSS, [==[
local Server = game.ServerScriptService.Server
local PD = require(Server.PlayerData)
require(game.ReplicatedStorage.Shared.RobData).Truck.First = 75 -- (the truck comes sooner)
local F = {}
local function me() return game.Players:GetPlayers()[1] end
game.Players.PlayerAdded:Connect(function(p) -- (past the first drive, no gun yet)
	for _ = 1, 1200 do
		local d = PD.get(p)
		if d and d.Loaded and type(d.Activities) == "table" then d.Claimed, d.Activities.guide, d.Guns, d.Cash = true, 99, nil, 60000 return end
		task.wait(0.05)
	end
end)
function F.state() local d = PD.get(me()) local g = {} for k in d.Guns or {} do table.insert(g, k) end return "cash " .. d.Cash .. ", guns " .. table.concat(g, "+") .. ", loot " .. tostring(me():GetAttribute("Loot")) end
function F.cash(n) PD.addCash(me(), n, false) return F.state() end
function F.unloot() require(Server.Rob).empty(me()) return "ok" end
function F.tp(at, look)
	local p, to = me(), CFrame.lookAt(at, look or at + Vector3.zAxis)
	pcall(function() p:RequestStreamAroundAsync(at, 8) end)
	if p.Character then p.Character:PivotTo(to) return "foot" end
	local car = workspace.PlayerCars:FindFirstChild(p.Name)
	if not car then return "nothing" end
	car.PrimaryPart:SetNetworkOwner(nil) car:PivotTo(to) task.wait(0.3) car.PrimaryPart:SetNetworkOwner(p)
	return "car"
end
local b = Instance.new("BindableFunction")
b.Name = "_S"
b.OnInvoke = function(name, ...) local ok, r = pcall(F[name], ...) return if ok then r else "FAIL " .. tostring(r) end
b.Parent = game.ServerStorage
]==])
return "helpers in"
