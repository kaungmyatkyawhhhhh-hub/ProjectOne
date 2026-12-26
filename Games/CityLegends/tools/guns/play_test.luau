--[[ play_test (26 Dec 2026): one player alone plays the robberies in a Studio Play. Paste on the CLIENT (test store on, PreviewPhone on for the
	phone layout, K.start() done), then call the parts one by one; each gives back a line of what happened:
	  _G.T.foot()  .tp(x, z)  .prompt(name)  .crack(miss?)  .fire(seconds)  .follow(studs behind, seconds, fire?)  .say()  .lay()
	The taps go through the card's own button time; the shots through the FIRE button (its Studio attribute TestPress). ]]
local p = game.Players.LocalPlayer
local RS = game.ReplicatedStorage
local C = p.PlayerScripts.Client
local R = RS.Remotes
local T = { ev = {}, lock = nil }
_G.T = T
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
for _, a in { "Loot", "LootMelt", "Wanted", "Gun", "HasGun", "RobStreak", "Lockup" } do p:GetAttributeChangedSignal(a):Connect(function() if a ~= "Loot" or not p:GetAttribute("LootMelt") then ev(a .. "=" .. tostring(p:GetAttribute(a))) end end) end
local errs = {}
game:GetService("LogService").MessageOut:Connect(function(m, k) if k == Enum.MessageType.MessageError then errs[m:sub(1, 200)] = (errs[m:sub(1, 200)] or 0) + 1 end end)
function T.say() local o = table.concat(T.ev, "\n") T.ev = {} for m, n in errs do o ..= "\nERROR " .. n .. "x " .. m end errs = {} return o .. "\ncash " .. tostring(p:GetAttribute("Cash")) .. " loot " .. tostring(p:GetAttribute("Loot")) .. " wanted " .. tostring(p:GetAttribute("Wanted")) end
function T.foot() p:SetAttribute("TestDrive", nil) if require(C.Driving).isDriving() then require(C.OnFoot).getOut() end for _ = 1, 80 do if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then return "on foot at " .. tostring(p.Character.HumanoidRootPart.Position) end task.wait(0.1) end return "never on foot" end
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
-- taps through the server's own clock; miss = the first tap is off the green
function T.crack(miss, most)
	local o = {}
	for n = 1, most or 6 do
		local w = os.clock()
		while not T.lock and os.clock() - w < 2.5 do task.wait() end
		local l = T.lock
		if not l then break end
		T.lock = nil
		local aim = l.t0 + (if miss and n == 1 then (if l.zone > 0.5 then 0.05 else 0.93) else l.zone) * l.sweep
		while aim < workspace:GetServerTimeNow() + 0.02 do aim += 2 * l.sweep end
		while workspace:GetServerTimeNow() < aim do task.wait() end
		table.insert(o, tostring(R.RobCall:InvokeServer("tap", aim)))
	end
	return table.concat(o, ",")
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
	for _, n in { "GunTile", "Fire", "LockCard", "PayCard", "GetIn", "LootTile", "Toast", "GunMark" } do
		local g = p.PlayerGui:FindFirstChild(n, true)
		if g and g:IsA("GuiObject") then table.insert(o, string.format("%s %s %d,%d %dx%d", n, tostring(g.Visible), g.AbsolutePosition.X, g.AbsolutePosition.Y, g.AbsoluteSize.X, g.AbsoluteSize.Y)) end
	end
	return table.concat(o, "\n")
end
return "ready"
