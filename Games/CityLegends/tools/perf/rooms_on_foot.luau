--[[ (27 Dec 2026) Is every room complete when a player on foot arrives there? Rides every lift by its real button and goes home from
	3 km away, on a player's own screen. A Play on the test store, after DRIVE was pressed, the car stands still and F was pressed (get
	out with the real key: ExitCar called by hand leaves the camera at the car, and no room ever shows). execute_luau:
	1. Server, SIDE = "server"                 finds the lifts, makes ReplicatedStorage._RoomsGo (says which lifts it found)
	2. Client, SIDE = "client" OFF = true      about 90 s: as it was before, every room always in (for comparison)
	3. Client, SIDE = "client" OFF = false     about 90 s: with server/RoomsNear at work
	A line reads: what the server has, how long after the arrival this screen had all of it, and whether the screen was still dark.
	RIGHT = everything came. Then compare the times of both runs: with OFF = false it may not come later than with OFF = true.
	"SERVER LATE" (the room was still filling on the server) is always a fault of RoomsNear.
	Take it out after: the Play's end does that (nothing is changed in Edit). ]]
local RS, CS = game.ReplicatedStorage, game:GetService("CollectionService")
local NAMES = { RewardsInterior = true, SuiteDressing = true, Penthouse = true, Lobby = true, Remodel = true }
local OUT = Vector3.new(34731, 52, 26566) -- the start street: no room anywhere near
local function things(at: Vector3): number -- the pieces of the rooms round a place, on this side
	local n = 0
	for _, g in CS:GetTagged("LOD") do
		local c = g:GetAttribute("Center")
		if c and NAMES[g.Name] and (c - at).Magnitude < 90 then n += #g:GetDescendants() end
	end
	return n
end

if SIDE == "server" then
	local away = game.ServerStorage:FindFirstChild("RoomsAway")
	local lifts = {} -- { id, place in front of its lift down in the lobby }
	local low = {}
	for _, root in { workspace.City, away or workspace.City } do
		for _, p in root:GetDescendants() do
			if p:IsA("ProximityPrompt") and p.Parent:IsA("BasePart") then
				local id = p:GetAttribute("Tower")
				local lobby = id and not string.find(p.ActionText, "Lobby", 1, true)
				if p:HasTag("HotelSuiteLift") then id, lobby = "hotel", true end
				local cf = p.Parent.CFrame
				if id and lobby and p.ObjectText == "Elevator" and (not low[id] or cf.Y < low[id].Y - 1) then low[id] = cf end
			end
		end
	end
	for id, cf in low do
		if id == "hotel" or not string.find(id, "grand_", 1, true) then table.insert(lifts, { id, cf * CFrame.new(0, -1.5, -5) }) end
	end
	table.sort(lifts, function(a, b) return a[1] < b[1] end)
	local f = RS:FindFirstChild("_RoomsGo") or Instance.new("RemoteFunction")
	f.Name = "_RoomsGo"
	f.OnServerInvoke = function(player, what, arg)
		if what == "lifts" then return lifts end
		if what == "off" then workspace:SetAttribute("RoomsNearOff", if arg then true else nil) return true end
		if what == "count" then return things(arg), if away then #away:GetDescendants() else 0 end
		if what == "go" and player.Character then
			pcall(function() player:RequestStreamAroundAsync(arg.Position, 8) end)
			player.Character:PivotTo(arg)
			return true
		end
		return false
	end
	f.Parent = RS
	local l = {}
	for _, x in lifts do table.insert(l, string.format("%s at %d, %d, %d", x[1], x[2].X, x[2].Y, x[2].Z)) end
	return #lifts .. " lifts: " .. table.concat(l, "; ") .. (if away then "" else "  NO RoomsAway: RoomsNear is not running")
end

local me = game.Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local Go = RS:WaitForChild("_RoomsGo", 5)
if not Go then return "run the server call first" end
if not me.Character then return "not on foot: press DRIVE, let the car stand still, then press F (user_keyboard_input)" end
local root = me.Character:WaitForChild("HumanoidRootPart")
local out = { if OFF then "ROOMS ALWAYS IN (as before)" else "ROOMS NEAR" }
local wrong = 0
local dark -- the game's own black screen (UI.fade)
local function isDark(): boolean
	if not (dark and dark.Parent) then
		for _, d in me.PlayerGui:GetDescendants() do
			if d:IsA("Frame") and d.ZIndex == 90 and d.Size == UDim2.fromScale(1, 1) and d.BackgroundColor3 == Color3.new(0, 0, 0) then dark = d end
		end
	end
	return dark ~= nil and dark.BackgroundTransparency < 0.5
end
-- just arrived: how long until everything the server has here is on this screen, and what did the player see meanwhile
local function arrived(name: string, took: number)
	local at, t = root.Position, os.clock()
	local first = things(at)
	local want = Go:InvokeServer("count", at)
	local full, seen, n = nil, nil, first
	while os.clock() - t < 5 do
		n = things(at)
		if not seen and not isDark() then seen = os.clock() - t end
		if n >= want then full = os.clock() - t break end
		task.wait()
	end
	task.wait(1.5)
	local later = Go:InvokeServer("count", at)
	local fell = (root.Position - at).Magnitude > 12
	local ok = full ~= nil and later <= want and not fell -- (the hotel lobby has no such room: 0 of 0 is right)
	if not ok then wrong += 1 end
	table.insert(out, string.format("%s %s: there after %.1f s; server has %d, screen %d at once, all after %s; %s%s%s",
		if ok then "RIGHT" else "WRONG", name, took, want, first, if full then string.format("%.2f s", full) else "MORE THAN 5 s (" .. things(at) .. ")",
		if seen then string.format("picture back after %.2f s", seen) else "screen still dark then",
		if later > want then "  SERVER LATE: " .. later .. " later" else "", if fell then "  FELL" else ""))
end
local function ride(id: string, word: string): boolean
	local p, best = nil, 12
	for _, q in workspace.City:GetDescendants() do
		if q:IsA("ProximityPrompt") and q.Parent:IsA("BasePart") and (if word == "suite" then q:HasTag("HotelSuiteLift") else q:GetAttribute("Tower") ~= nil and string.find(q.ActionText, word, 1, true) ~= nil) then
			local d = (q.Parent.Position - root.Position).Magnitude
			if d < best then p, best = q, d end
		end
	end
	if not p then return false end
	-- (Roblox only shows, and only answers, a button that is on the screen: look at it first)
	local cam, to = workspace.CurrentCamera, p.Parent.Position
	local back = (root.Position - to) * Vector3.new(1, 0, 1)
	for _ = 1, 20 do
		cam.CFrame = CFrame.lookAt(root.Position + back.Unit * 8 + Vector3.new(0, 3, 0), to)
		task.wait()
	end
	task.wait(0.4)
	local from, t = root.Position, os.clock()
	p:InputHoldBegin()
	task.wait(0.1)
	p:InputHoldEnd()
	while (root.Position - from).Magnitude < 30 and os.clock() - t < 9 do task.wait() end
	if (root.Position - from).Magnitude < 30 then
		wrong += 1
		table.insert(out, "WRONG " .. id .. " to " .. word .. ": the button did nothing (press E there by hand)")
		return false
	end
	arrived(id .. " to " .. word, os.clock() - t)
	return true
end

Go:InvokeServer("off", OFF == true)
if OFF then
	local t = os.clock()
	repeat task.wait(0.5) local _, n = Go:InvokeServer("count", OUT) until n < 50 or os.clock() - t > 20
end
for _, l in Go:InvokeServer("lifts") do
	Go:InvokeServer("go", l[2])
	task.wait(5) -- (nobody jumps to a lobby like this in the game: the room gets its time)
	arrived(l[1] .. " lobby (put there)", 5)
	local up = false
	if l[1] == "hotel" then
		up = ride(l[1], "suite")
	else -- (the top floor's button carries its own name: whatever is neither Lobby nor Roof)
		for _, q in workspace.City:GetDescendants() do
			if q:IsA("ProximityPrompt") and q:GetAttribute("Tower") == l[1] and q.ObjectText == "Elevator" and not string.find(q.ActionText, "Lobby", 1, true) and not string.find(q.ActionText, "Roof", 1, true) then
				up = ride(l[1], q.ActionText)
				break
			end
		end
	end
	if not up then table.insert(out, "WRONG " .. l[1] .. ": never got up") wrong += 1 continue end
	ride(l[1], "Roof") -- (not every tower has one)
	ride(l[1], "Lobby")
end
-- the hard one: home from far away, with every room out
Go:InvokeServer("go", CFrame.new(OUT))
local t = os.clock()
local waits = 0
while os.clock() - t < 40 do
	task.wait(1)
	local _, n = Go:InvokeServer("count", OUT)
	waits = n
	if OFF or (n > 6000 and os.clock() - t > 22) then break end
end
local from = root.Position
t = os.clock()
local r = Remotes.HouseCall:InvokeServer("home", "penthouse")
if type(r) == "table" and r.ok then
	while (root.Position - from).Magnitude < 30 and os.clock() - t < 5 do task.wait() end
	arrived(string.format("home from the start street (%d things waited)", waits), os.clock() - t)
else
	table.insert(out, "home not tried: " .. tostring(type(r) == "table" and r.message))
end
Go:InvokeServer("off", false)
table.insert(out, if wrong == 0 then "ALL RIGHT" else wrong .. " WRONG")
return table.concat(out, "\n")
