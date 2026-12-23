-- lune run enter_check.luau : Enter / Leave with stand-ins for the player, the camera and StageBodyClient's twice-a-second reset
local fs, luau, rbx = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local V3 = rbx.Vector3
local Vec = setmetatable({}, { __index = function(_, k) return if k == "zero" then V3.new() elseif k == "yAxis" then V3.new(0, 1, 0) else V3[k] end })
local CF = { new = rbx.CFrame.new, Angles = rbx.CFrame.Angles, lookAt = function(eye, at, up)
	local back = (eye - at).Unit
	local right = (up or V3.new(0, 1, 0)):Cross(back).Unit
	return rbx.CFrame.fromMatrix(eye, right, back:Cross(right), back)
end }
local delayed, wallSide = {}, 0
local player = { CameraMinZoomDistance = 0.5, CameraMaxZoomDistance = 128 }
local cam = { CameraType = "Custom", CFrame = CF.lookAt(V3.new(0, 7, 12), V3.new(0, 4, 0)), Focus = CF.new(0, 4, 0) }
local services = { Players = { LocalPlayer = player }, StarterPlayer = { CameraMinZoomDistance = 0.5, CameraMaxZoomDistance = 128 } }
local env = { CFrame = CF, Vector3 = Vec, workspace = { CurrentCamera = cam, Raycast = function(_, from, dir, params) return if wallSide ~= 0 and dir.X * wallSide > 1 then {} else nil end },
	game = { GetService = function(_, n) return services[n] end }, Enum = { CameraType = { Custom = "Custom" }, RaycastFilterType = { Exclude = 1, Include = 2 } },
	RaycastParams = { new = function() return {} end }, task = { delay = function(_, f) table.insert(delayed, f) end, spawn = function(f) table.insert(delayed, f) end, wait = function() end } }
local V = luau.load(luau.compile(fs.readFile(require("@lune/process").args[1] or "LiftView.luau")), { environment = env })()
local at = {}
local hum = { CameraOffset = V3.new(), Parent = true, RootPart = { Size = V3.new(2, 2, 1) }, FindFirstChild = function() return nil end,
	GetAttribute = function(_, k) return at[k] end, SetAttribute = function(_, k, v) at[k] = v end }
local char = { FindFirstChildOfClass = function() return hum end }
local model = { GetPivot = function() return CF.new() end, GetAttribute = function() return nil end }
local function stageLoop() hum.CameraOffset = V3.new() + (at.LiftViewShift or V3.new()) end -- the patched line
local function flush() local d = delayed delayed = {} for _, f in d do f() end end
local function settle() -- Roblox's camera next frame: same direction, its own focus, the held zoom
	hum.CameraOffset = hum.CameraOffset
	local f = V.Focus(hum.RootPart.CFrame, 2, hum.CameraOffset)
	cam.CFrame, cam.Focus = CF.new(f - cam.CFrame.LookVector * player.CameraMinZoomDistance) * (cam.CFrame - cam.CFrame.Position), CF.new(f)
end
local up180, lie = CF.Angles(0, math.pi, 0), CF.lookAt(V3.new(0, 2.35, -0.6), V3.new(0, 3.35, -0.6), V3.new(0, 0, -1))
local function ok(c, m) assert(c, "FAIL " .. m) print("ok   " .. m) end
-- lying: the view must still hold after the reset loop
hum.RootPart.CFrame = lie
V.Enter(model, "Crunch", char) settle() stageLoop() settle()
local hips = lie:PointToWorldSpace(V3.new(0, -0.8, 0))
ok(V.Judge(cam.CFrame, 70, 16 / 9, lie, "Crunch", hips).ok, "crunch view holds after StageBodyClient's reset")
at.LiftViewShift = nil stageLoop() settle()
ok(not V.Judge(cam.CFrame, 70, 16 / 9, lie, "Crunch", hips).ok, "without the patched line it would fail (the checker's bug 1)")
-- quick off and on, then off: offset, limits and zoom back
delayed = {} V.Leave() hum.CameraOffset = V3.new()
cam.CFrame, cam.Focus = CF.lookAt(V3.new(0, 7, 12), V3.new(0, 4, 0)), CF.new(0, 4, 0)
V.Enter(model, "Crunch", char) settle() V.Enter(model, "HipThrust", char) settle() flush()
ok(player.CameraMinZoomDistance == 0.5 and player.CameraMaxZoomDistance == 128, "zoom limits back after a quick re-entry")
V.Leave() ok(hum.CameraOffset.Magnitude < 1e-4 and at.LiftViewShift == nil, "camera offset back after getting off")
ok(math.abs(player.CameraMinZoomDistance - math.sqrt(9 + 144)) < 0.01, "zoom goes back to what it was before both")
flush() ok(player.CameraMinZoomDistance == 0.5, "limits free again")
-- not placed yet: ask again, touch nothing
local asked, before = 0, cam.CFrame
hum.RootPart.CFrame = CF.new(0, 3, 0) -- still looks at the machine
for _, p in { "Crunch", "PushUp", "Squat" } do V.Enter(model, p, char, function() asked += 1 end) end flush()
ok(asked == 3 and cam.CFrame == before, "body not on the machine yet: waits, camera untouched")
-- squat from behind: turned to the side, away from a wall; from the front: untouched
hum.RootPart.CFrame = CF.new(0, 3, 0) * up180
for _, wall in { 0, 1, -1 } do
	wallSide = wall
	cam.CFrame, cam.Focus = CF.lookAt(V3.new(1, 7, -12), V3.new(0, 4, 0)), CF.new(0, 4, 0)
	V.Enter(model, "Squat", char)
	ok(V.Judge(cam.CFrame, 70, 16 / 9, hum.RootPart.CFrame, "Squat", V3.new()).ok and cam.CFrame.Position.X * wall <= 0, "squat from behind turns to the side, wall " .. wall)
end
cam.CFrame = CF.lookAt(V3.new(1, 7, 12), V3.new(0, 4, 0)) before = cam.CFrame
V.Enter(model, "Squat", char) ok(cam.CFrame == before, "squat from the front is left alone")
-- (onboarding, 23 Dec) getting off: the tilt goes back too, unless you turned the camera yourself
local function tilt() return math.deg(math.asin(-cam.CFrame.LookVector.Y)) end
local function start() V.Leave() delayed = {} wallSide = 0 hum.CameraOffset = V3.new() cam.CFrame, cam.Focus = CF.lookAt(V3.new(0, 7, 12), V3.new(0, 4, 0)), CF.new(0, 4, 0) hum.RootPart.CFrame = lie end
start() local was = tilt()
V.Enter(model, "BenchPress", char) settle() V.Enter(model, "Crunch", char) settle() local on = tilt() V.Leave()
ok(on > 45 and math.abs(tilt() - was) < 1, string.format("tilt goes back after getting off: %.0f before, %.0f on the bench, %.0f after", was, on, tilt()))
start() V.Enter(model, "BenchPress", char) settle()
cam.CFrame = CF.lookAt(cam.Focus.Position + V3.new(5, 2, 0), cam.Focus.Position) local mine = tilt() V.Leave()
ok(math.abs(tilt() - mine) < 1, "a camera you turned yourself stays")
-- (onboarding, 23 Dec) a tower between you and the camera: turned until you are seen; no tower in the way: untouched
local tower = { GetPivot = model.GetPivot, GetAttribute = function(_, k) return if k == "Stack" then true else nil end,
	GetDescendants = function() return { { IsA = function() return true end, Transparency = 0, Size = V3.new(1.8, 5.84, 0.62), CFrame = CF.new(0, 4.3, 2.8) } } end } -- (the real tower's panel)
start() hum.RootPart.CFrame = CF.new(0, 3, 0) hum.RootPart.Anchored = true before = cam.CFrame
V.Enter(tower, "Woodchop", char)
ok(cam.CFrame ~= before and math.abs(cam.CFrame.Position.X) >= 3, "woodchop from the stack side turns past the tower")
cam.CFrame = CF.lookAt(V3.new(12, 7, 0), V3.new(0, 4, 0)) before = cam.CFrame
V.Enter(tower, "Woodchop", char) ok(cam.CFrame == before, "woodchop with a free view is left alone")
print("ALL OK")
