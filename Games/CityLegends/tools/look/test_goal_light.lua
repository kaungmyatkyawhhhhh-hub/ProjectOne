-- test_goal_light.lua: see test_goal_light.py. arg: 1 = folder of converted modules, 2 = roblox.lua
local R = dofile(arg[2])
local loaded = {}
function require(name)
	if loaded[name] == nil then
		loaded[name] = assert(loadfile(arg[1] .. "/" .. name .. ".lua"))()
	end
	return loaded[name]
end
local bad = 0
local function check(ok, what)
	if not ok then bad = bad + 1 end
	print((ok and "ok    " or "FAIL  ") .. what)
end

-- fake places, Beams, camera and road
CFrame = { new = function(p) return { Position = p } end, fromMatrix = function(p, x, y, z) return { Position = p, X = x, Y = y, Z = z } end }
local make, beams, places = Instance.new, {}, {}
Instance.new = function(class, parent)
	local o = make(class, parent)
	if class == "Beam" or class == "Attachment" then
		o.p._loose = true
		table.insert(class == "Beam" and beams or places, o)
	end
	return o
end
workspace.p.Terrain = make("Folder")
local rays, hit = 0, nil
workspace.p.Raycast = function() rays = rays + 1 return hit end
local V = Vector3.new
local function eye(x, z) R.cam.p.CFrame = { Position = V(x, 20, z) } end
local function alive(list)
	local n, last = 0, {}
	for _, o in ipairs(list) do if not o.p._dead then n = n + 1 last[n] = o end end
	return n, last
end
local function near(a, b) return math.abs(a - b) < 1e-6 end
local function see(b, i) return b.p.Transparency.Keypoints[i].Value end

local Config = { NightLamps = { Glow = "the lamp glow" } }
loaded.Config = Config
local road = make("Folder") road.Name = "Collide"
local roads = make("Folder") roads.Name = "Roads" road.Parent = roads
local map = make("Folder") roads.Parent = map
Config.mapRoot = function() return map end
local G = require("GoalLight")
local open = V(100, 5, 1000) -- (no holy place there)

eye(100, 0)
R.run(1)
check(#beams == 0 and #places == 0, "no goal: nothing is made")

G.set("run", open)
local n, two = alive(beams)
local column, spot = two[1], two[2]
check(n == 2 and alive(places) == 4, "a goal: 2 Beams, 4 attachments, at once")
check(near(column.p.Width0, 40) and near(column.p.Width1, 24), "1000 studs away: 40 wide at the foot, 24 at the top")
check(near(see(column, 1), 0.1) and near(see(column, 2), 0.3) and near(see(column, 3), 1), "solid at the foot, gone at the top")
check(near(see(spot, 1), 0.25) and spot.p.Texture == Config.NightLamps.Glow, "the ground light: 0.25 see-through, the lamp glow picture")
check(column.p.Attachment1.p.CFrame.Position.Y - column.p.Attachment0.p.CFrame.Position.Y == 160, "160 high")
eye(100, -3000) R.run(0.5)
check(near(column.p.Width0, 60), "4000 studs away: never wider than 60")
eye(100, 900) R.run(0.5)
check(near(column.p.Width0, 6), "100 studs away: never narrower than 6")
eye(100, 955) R.run(0.5)
check(column.p.Enabled and near(see(column, 1), 0.55), "45 studs away: half of the column")
eye(100, 980) R.run(0.5)
check(column.p.Enabled == false and near(see(spot, 1), 0.25), "20 studs away: no column, the ground light stays")

G.set("waypoint", V(5000, 5, 1000))
check(alive(beams) == 2 and column.p.Attachment0.p.CFrame.Position.X == 100, "a waypoint beside a run: still one light, on the run")
G.set("dropoff", V(-900, 5, 1000))
check(alive(beams) == 2 and column.p.Attachment0.p.CFrame.Position.X == -900, "the robbers' drop-off goes before the run")
G.clear("dropoff")
check(column.p.Attachment0.p.CFrame.Position.X == 100, "drop-off done: back on the run")
G.clear("run")
check(column.p.Attachment0.p.CFrame.Position.X == 5000, "run done: on the waypoint")
G.clear("waypoint")
check(alive(beams) == 0 and alive(places) == 0, "no goal left: all of it destroyed at once")
local was = #beams
R.run(2)
check(#beams == was and alive(places) == 0, "and nothing comes back")

eye(100, 500) hit = nil rays = 0
G.set("run", open) R.run(3)
check(rays >= 3 and rays <= 5, "road not streamed in: one look a second (" .. rays .. " in 3 s)")
hit = { Position = V(100, 7.5, 1000), Normal = V(0.6, 0.98, 0).Unit } R.run(1.2)
local _, t = alive(beams)
check(near(t[1].p.Attachment0.p.CFrame.Position.Y, 7.5), "road there: the light stands on it")
hit.Normal = V(0.1, 1, 0).Unit rays = 0 R.run(3)
check(rays == 0, "found once: no more looking")
G.clear("run")
G.set("run", open)
_, t = alive(beams)
local a, b = t[2].p.Attachment0.p.CFrame, t[2].p.Attachment1.p.CFrame
check(near((b.Position - a.Position):Dot(hit.Normal), 0) and near(a.Y:Dot(hit.Normal), 0) and near(a.X:Dot(a.Y), 0) and near((b.Position - a.Position).Magnitude, 48), "the ground light lies along the slope, 48 long")
hit = nil
local holy = V(33054, 100, 37087) -- (Shwedagon)
eye(33054, 36000) G.set("run", holy)
check(near(see(t[1], 1), 0.55) and near(see(t[2], 1), 0.625), "beside a pagoda: half as strong")

-- the same call every frame costs nothing; the loop looks 5 times a second
local looks, at = 0, R.cam.p.CFrame
R.cam.p.CFrame = nil
rawset(R.cam.p, "_kids", setmetatable({}, { __len = function() return 0 end }))
local real = getmetatable(R.cam).__index
getmetatable(R.cam).__index = function(o, k) if o == R.cam and k == "CFrame" then looks = looks + 1 return at end return real(o, k) end
for _ = 1, 100 do G.set("run", holy) end
check(looks == 0, "the same goal again does nothing")
R.run(4)
check(looks >= 18 and looks <= 21, "5 looks a second (" .. looks .. " in 4 s)")
getmetatable(R.cam).__index = real
R.cam.p.CFrame = at

G.clear("run") G.set("run", open) R.run(3)
check(alive(beams) == 2, "cleared and set in one moment: one light, one loop")
G.clear("run") G.clear("run") R.run(1)
G.On = false
G.set("run", open)
check(alive(beams) == 0, "switch off: no light")
check(not pcall(G.set, "nonsense", open), "a wrong key is an error")
print(bad == 0 and "ALL PASS" or bad .. " FAILED")
os.exit(bad == 0 and 0 or 1)
