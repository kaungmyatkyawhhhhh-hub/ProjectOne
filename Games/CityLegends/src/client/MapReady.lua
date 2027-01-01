--!strict
--[[
	MapReady (client, 1 Jan 2027, owner: "the loading the streets... thing takes so long"): is the place you are put at ready to
	play? Main.client's waitForMap asks it ten times a second. It used to wait until hardly any part came within 800 studs; what
	you need is solid ground under you, the road's own meshes round you, and the nearest buildings.
	  local look = MapReady.at(near, ignore)   look() -> State
	  MapReady.enough(state, seconds, settle)   settle = seconds the ground's picture needs after a jump (0: no jump)
]]
local ContentProvider = game:GetService("ContentProvider")

local MapReady = {}

local AROUND = 200 -- studs: "the nearest"
local PARTS = 120 -- this many parts there = the buildings are in
local PARTS_WAIT = 2.5 -- s: a bridge, a park or the lake side never has that many
local MESH_WAIT = 4 -- s at most for the road's meshes to download
local NO_MESH = 1.5 -- s: no road mesh by now = a place without one (a hall, a yard)

export type State = { ground: boolean, parts: number, meshes: string } -- meshes = "none" | "coming" | "in"

function MapReady.enough(s: State, t: number, settle: number): boolean
	return s.ground
		and t >= settle
		and (s.parts >= PARTS or t >= PARTS_WAIT)
		and (s.meshes == "in" or s.meshes == "none" and t >= NO_MESH or t >= MESH_WAIT)
end

local function over(p: BasePart, at: Vector3): boolean
	local d, h = p.Position - at, p.Size / 2
	return math.abs(d.X) < h.X + AROUND and math.abs(d.Z) < h.Z + AROUND
end

function MapReady.at(near: Vector3, map: Instance?, ignore: { Instance }): () -> State
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = ignore
	rp.RespectCanCollide = true
	rp.IgnoreWater = true
	local op = OverlapParams.new()
	op.MaxParts = PARTS
	local meshes = "none"
	return function(): State
		-- (from just over the spot: a roof or an upper road is not the ground)
		local hit = workspace:Raycast(near + Vector3.new(0, 5, 0), Vector3.new(0, -30, 0), rp)
		if meshes == "none" then
			local roads = map and map:FindFirstChild("Roads")
			local cells = roads and roads:FindFirstChild("Meshes")
			local list: { Instance } = {}
			for _, cell in if cells then cells:GetChildren() else {} do
				for _, p in cell:GetChildren() do
					if p:IsA("MeshPart") and over(p, near) then
						table.insert(list, p)
					end
				end
			end
			if #list > 0 then
				meshes = "coming"
				task.spawn(function()
					pcall(ContentProvider.PreloadAsync, ContentProvider, list)
					meshes = "in"
				end)
			end
		end
		return {
			ground = hit ~= nil and hit.Instance.Name ~= "StreamSafetyFloor",
			parts = #workspace:GetPartBoundsInRadius(near, AROUND, op),
			meshes = meshes,
		}
	end
end

return MapReady
