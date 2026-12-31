--[[
	BaseData (shared, 1 Jan 2027, owner: "also make like a criminal base"): the robbers' own place, an old warehouse on a side
	street near Saya San. Every number of server/CriminalBase.lua and client/BaseClient.lua; the building: tools/yangon/CriminalBase33.luau.
	Study and design: vault "City Legends/2027-01-01 Criminal base - study and design.md".
	Places are in the hall's own directions: x along the hall (+ = south), z across it (+ = the street), y over its floor.
]]

local BaseData = {}

BaseData.On = true -- false = no doors, no third drop-off, no bonus: a warehouse that stays shut

-- the middle of the hall's floor, and its turn
BaseData.At = Vector3.new(38755.98, 33.6, 29680.33)
BaseData.Yaw = -1.3709

BaseData.Hall = { x = 76.4, z = 21.4 } -- half its inside
BaseData.Top = 24 -- over the floor: higher is the roof

-- the two roller doors on the street side: x of the middle. In by one, out by the other, or as you like
BaseData.Doors = { -52, 52 }
BaseData.Door = {
	Wide = 18,
	High = 13,
	Z = 22.05, -- the wall
	Half = 13, -- how far from the middle of the door you may come in
	Out = 50, -- it hears you from here (studs before it)
	In = 21, -- ...and from here inside
	Up = 0.7, -- s
	Down = 0.9,
	Stay = 1.2, -- s open after the last one: a police car right behind you still gets in
	Clear = 11, -- studs of the doorway that must be empty
}

BaseData.Wait = 30 -- s: a police player saw you just before you came in: your stars stand still this long
BaseData.Saw = 3 -- s: what "just before" is
BaseData.Cool = 4 -- x as fast the stars run out behind shut doors
BaseData.Watch = 160 -- studs: a police player this close: the lamp at the door nearest to him turns red

-- a bag handed in here: this share on top, at most Most dollars a bag. It counts in the hour's limit like the bag (RobData.Hour)
BaseData.Bonus = 0.1
BaseData.Most = 1000
BaseData.FirstFar = 8000 -- studs: the way arrow brings a robber's first bag here if it isn't further

-- what hangs on the wall: one thing for each kind of robbery, welded from scrap. Colours by how many bags of it came home
BaseData.Kinds = { "bank", "gems", "sedona", "truck", "atm" }
BaseData.Names = { bank = "CB Bank", gems = "Gems Museum", sedona = "Sedona Hotel", truck = "Cash truck", atm = "ATMs" }
BaseData.Ranks = {
	{ at = 1, name = "BRONZE", color = Color3.fromRGB(206, 138, 84) },
	{ at = 10, name = "SILVER", color = Color3.fromRGB(214, 220, 228) },
	{ at = 50, name = "GOLD", color = Color3.fromRGB(255, 204, 92) },
}
BaseData.Bare = Color3.fromRGB(58, 56, 54) -- not yet

-- parked cars, nose to the street; and where you stand up
BaseData.Bays = { { 61, -11 }, { 71.5, -11 } }
BaseData.Stand = { 49, -9 }

local c, s = math.cos(BaseData.Yaw), math.sin(BaseData.Yaw)

-- a place in the city -> the hall's own x, height over its floor, z
function BaseData.to(pos: Vector3): (number, number, number)
	local dx, dz = pos.X - BaseData.At.X, pos.Z - BaseData.At.Z
	return c * dx - s * dz, pos.Y - BaseData.At.Y, s * dx + c * dz
end

function BaseData.from(x: number, y: number, z: number): Vector3
	return Vector3.new(BaseData.At.X + c * x + s * z, BaseData.At.Y + y, BaseData.At.Z - s * x + c * z)
end

-- standing there and looking to the street
function BaseData.toStreet(x: number, y: number, z: number): CFrame
	local p = BaseData.from(x, y, z)
	return CFrame.lookAt(p, p + Vector3.new(s, 0, c))
end

function BaseData.inside(pos: Vector3): boolean
	local x, y, z = BaseData.to(pos)
	if y < -3 or y > BaseData.Top then
		return false
	end
	return math.abs(x) < BaseData.Hall.x and math.abs(z) < BaseData.Hall.z
end

-- the gun store stands in the yard, its door to the street (tools/guns/GunStore.luau, SPOT and LOOK): everybody may walk in there
BaseData.Store = { 0, 67 }

-- which rank n bags are: 0 = none yet
function BaseData.rank(n: number): number
	local r = 0
	for i, row in BaseData.Ranks do
		if n >= row.at then
			r = i
		end
	end
	return r
end

return BaseData
