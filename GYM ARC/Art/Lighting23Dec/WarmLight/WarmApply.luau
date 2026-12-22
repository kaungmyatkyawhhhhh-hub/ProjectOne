-- WarmApply (23 Dec 2026): Workspace.Gym.WarmLight = painted warm light: one picture per training area (floor) + a wash on the club walls. No lamps.
-- Undo: Workspace.Gym.WarmLight:Destroy(), then every part with attribute PreWarm23Dec gets that colour back.
local id = "rbxassetid://"
local FLOOR = { -- x0 x1 z0 z1 floorY image
	bench = {-108,-34,-64,0, .15, 79252862718648}, dumb = {-159,-83,-61,-7, .15, 111271243369970}, rows = {-52,-10,-92,-22, .15, 84357086751315},
	pit = {18,68,-83,-46, -8.90, 138431019258790}, legs = {78,155,-68,-14, .15, 127638682510892}, pull = {-108,-44,1,19, .12, 91960749034975},
	members = {-103,-45,-125,-68, .12, 91011661018772}, vip = {-160,-104,-125,-68, .12, 122258979989057} }
local WALL = { -- centre, size, face
	membersBrick = {Vector3.new(-74.05,11.02,-124.77), Vector3.new(57.9,22,.05), "Back"}, membersWest = {Vector3.new(-102.86,17.27,-96.5), Vector3.new(.05,9.5,57), "Right"},
	vipStone = {Vector3.new(-132,11.02,-124.77), Vector3.new(56,22,.05), "Back"}, vipWest = {Vector3.new(-159.88,16.77,-96.88), Vector3.new(.05,10.5,57.75), "Right"},
	vipEast = {Vector3.new(-104.12,16.77,-96.88), Vector3.new(.05,10.5,57.75), "Left"} }
local WARM, FLOOR_T, WALL_T = Color3.fromHex("#E3E5E8"), .74, .74 -- 23 Dec owner picked the 15 Dec look: neutral light (was warm #E2C79E .62 .55)
local gym = workspace.Gym if gym:FindFirstChild("WarmLight") then gym.WarmLight:Destroy() end
local f = Instance.new("Folder") f.Name = "WarmLight"
local function make(n, pos, size, face, image, t)
	local p = Instance.new("Part") p.Name = n p.Size = size p.Position = pos p.Anchored = true p.CanCollide = false p.CanQuery = false p.CanTouch = false p.CastShadow = false p.Transparency = 1
	local d = Instance.new("Decal") d.Name = "Warm" d.Face = Enum.NormalId[face] d.Texture = id .. string.format("%.0f", image) d.Color3 = WARM d.Transparency = t d.Parent = p p.Parent = f return p
end
for n, a in pairs(FLOOR) do
	local y = a[5] + .04 -- top face just above the floor on PC; phones show the FloorLight tiles (up to +0.24), so GymMoodClient lifts it there
	local p = make("Floor_" .. n, Vector3.new((a[1]+a[2])/2, y - .025, (a[3]+a[4])/2), Vector3.new(a[2]-a[1], .05, a[4]-a[3]), "Top", a[6], FLOOR_T)
	p:SetAttribute("BaseY", p.Position.Y) p:SetAttribute("PhoneY", p.Position.Y + .23)
end
for n, w in pairs(WALL) do make("Wall_" .. n, w[1], w[2], w[3], 129376001011961, WALL_T).Warm.Color3 = Color3.fromHex("#F0DEC4") end
f.Parent = gym
return "warm " .. #f:GetChildren()
