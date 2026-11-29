--[[
	SedonaLobby (Studio; 2026-11-29). Owner: "Myanmar Plaza, Melia and Sedona interiors are inaccurate" (28 Nov), then
	after the outside look pass: "Yes, do lobbies". The Sedona model is a hollow shell (no floor, no rooms, no way in),
	so the two lobbies are built into it from the hotel's own photos (build/landmarks/sedona/refs/):

	  Garden Wing lobby (sedonamyanmar.com, Sep 2025): double-height hall, cream marble with dark diamond insets, wide dark
	  marble steps up to the Lobby Lounge, a gold elephant on each side, two huge dark teak columns, white carved relief
	  walls, a lit gold band over the lounge, patterned red-brown carpet, club chairs, the pastry case, the "Lobby Lounge"
	  sign box, gold lattice ceiling coffers, crystal chandeliers, a piano, garden windows with blinds.
	  Inya Wing lobby (Dec 2023): beige stone walls and big square piers, cream marble, a wide dark timber staircase that
	  flares at the foot with glass balustrades, a lit ceiling cove, bronze wall lamps, teal wing chairs.

	A way in is cut for each: the collision wall is opened at the door (the pieces either side are put back as invisible
	walls), and the Garden Wing's glazed-base panel (Landmarks.SedonaLook) is split one whole tile wide. The old glass
	ring of the ground storey stays: it reads as the glass doors (it has no collision).
	Everything is in Landmarks.SedonaLobbies; undo() removes it and closes the walls again.
	Run after SedonaLook.build() (a SedonaLook rebuild needs this rebuilt too).
	Needs: ClaudeTools.LandmarkLook; ServerStorage.SedonaKit (Elephant, CrystalChandelier, PastryCase, ClubChair,
	WingChair), NovotelKit (Desk, Sofa, Table, Areca), VenueKit.SuitePiano; materials SedonaRelief, SedonaCarpet,
	SedonaStone, SedonaEmperador, NovoMarble, NovoOakLight.

	local S = require(ServerStorage.ClaudeTools.SedonaLobby:Clone())
	S.build()   -- yields; returns a summary        S.undo()
]]
local ServerStorage = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")

local M = {}
local NAME = "SedonaLobbies"
local TEX_CURTAIN = "rbxassetid://102172112345399"
local GARDEN = { { 34833.6, 26484.5 }, { 34822.3, 26605.3 }, { 34832.6, 26607.2 }, { 34816.0, 26761.7 }, { 34879.9, 26810.7 }, { 34865.3, 26965.5 }, { 35009.5, 27081.4 }, { 35051.6, 27026.2 }, { 34932.8, 26934.8 }, { 34941.3, 26858.1 }, { 35070.5, 26791.8 }, { 35043.8, 26728.0 }, { 34940.5, 26777.4 }, { 34884.1, 26732.5 }, { 34894.6, 26625.3 }, { 34954.6, 26631.3 }, { 34957.3, 26596.8 }, { 34911.9, 26591.4 }, { 34919.7, 26519.7 }, { 34945.5, 26522.4 }, { 34948.4, 26497.2 } }
-- the way each prop looks inside its own bounding box
local FRONTV = {
	Chair = Vector3.xAxis, ChairTeal = Vector3.xAxis, Elephant = -Vector3.zAxis,
	PastryCase = -Vector3.zAxis, ClubChair = -Vector3.zAxis, SuitePiano = -Vector3.zAxis,
	WingChair = Vector3.new(0.5, 0, -0.87).Unit,
}
local CREAM = Color3.fromRGB(255, 240, 214)
local WALNUT = Color3.fromRGB(112, 80, 60)
local TEAK = Color3.fromRGB(78, 50, 38)
local TEX_STONE = "rbxassetid://78002373311346"
local GOLD = Color3.fromRGB(226, 172, 84)
local BRONZE = Color3.fromRGB(110, 84, 60)
local WARM = Color3.fromRGB(255, 226, 170)
local DOORH = 11.5

function M.undo(): string
	local lm = workspace.Yangon1to1.Landmarks
	local n = 0
	local old = lm:FindFirstChild(NAME)
	if old then
		old:Destroy()
		n += 1
	end
	local sed = lm:FindFirstChild("Sedona")
	for _, p in if sed then sed.Collide:GetChildren() else {} do
		if p:GetAttribute("LobbyOff") then
			p.CanCollide = true
			p:SetAttribute("LobbyOff", nil)
			n += 1
		end
	end
	local look = lm:FindFirstChild("SedonaLook")
	for _, p in if look then look:GetDescendants() else {} do
		if p:IsA("BasePart") and p:GetAttribute("LobbyHidden") then
			p.Transparency = 0
			for _, t in p:GetChildren() do
				if t:IsA("Texture") then
					t.Transparency = 0
				end
			end
			p:SetAttribute("LobbyHidden", nil)
			n += 1
		end
	end
	return "undone " .. n
end

function M.build(): string
	M.undo()
	local L = require(ServerStorage.ClaudeTools.LandmarkLook:Clone())
	local lm = workspace.Yangon1to1.Landmarks
	local sed = lm.Sedona
	local root = Instance.new("Model")
	root.Name = NAME
	root:SetAttribute("Built", "2026-11-29")
	root:SetAttribute("Source", "tools/yangon/SedonaLobby.luau")
	local notes = {}
	local MARBLE, RELIEF, CARPET, STONE, EMP, OAK = L.variant("NovoMarble"), L.variant("SedonaRelief"), L.variant("SedonaCarpet"), L.variant("SedonaStone"), L.variant("SedonaEmperador"), L.variant("NovoOakLight")

	-- one room: its frame (x = into the building, z = along the wall), the door cut, the shell; returns its tools
	local function room(def)
		local m = L.folder(root, def.name)
		local U3 = Vector3.new(def.U.X, 0, def.U.Y)
		local V3 = U3:Cross(Vector3.yAxis)
		local door = Vector3.new(def.O.X, def.floor, def.O.Y)
		local doorW = def.doorW
		-- the Garden Wing's glazed-base panel: split one whole tile wide at the door, and put the door on that tile
		local look = lm:FindFirstChild("SedonaLook")
		local wing = look and look:FindFirstChild("GardenWing")
		for _, b in if wing and def.split then wing:GetChildren() else {} do
			if b.Name == "Base" and b:IsA("BasePart") then
				local rel = b.CFrame:PointToObjectSpace(Vector3.new(door.X, b.Position.Y, door.Z))
				local tx = b:FindFirstChildOfClass("Texture")
				if tx and math.abs(rel.Z) < 5 and math.abs(rel.X) < b.Size.X / 2 - 12 then
					local su = tx.StudsPerTileU
					local n = math.max(1, math.round(b.Size.X / su))
					local k = math.clamp(math.floor((rel.X + b.Size.X / 2) / su), 0, n - 1)
					local c = -b.Size.X / 2 + (k + 0.5) * su
					local mid = b.CFrame * Vector3.new(c, 0, 0)
					door = Vector3.new(mid.X, def.floor, mid.Z)
					doorW = su
					for _, piece in { { 0, k }, { k + 1, n } } do
						local len = (piece[2] - piece[1]) * su
						if len > 0.5 then
							local cl = b:Clone()
							cl.Name = "BaseSplit"
							cl.Size = Vector3.new(len, b.Size.Y, b.Size.Z)
							cl.CFrame = b.CFrame * CFrame.new(-b.Size.X / 2 + piece[1] * su + len / 2, 0, 0)
							cl.Parent = m
						end
					end
					b:SetAttribute("LobbyHidden", true)
					b.Transparency = 1
					tx.Transparency = 1
					break
				end
			end
		end
		-- pull the door back onto the wall line (the split moved it along the wall only)
		local R = CFrame.fromMatrix(door, U3, Vector3.yAxis)
		local D, W, H = def.D, def.W, def.H
		local function rb(parent, name, u0, u1, y0, y1, v0, v1, color, mat, props)
			return L.part(parent, name, Vector3.new(u1 - u0, y1 - y0, v1 - v0), R * CFrame.new((u0 + u1) / 2, (y0 + y1) / 2, (v0 + v1) / 2), color, mat, props)
		end
		local function rcyl(parent, name, u, v, y0, y1, d, color, mat, props)
			local p = R * Vector3.new(u, 0, v)
			return L.cyl(parent, name, p.X, p.Z, def.floor + y0, def.floor + y1, d, color, mat, props)
		end
		local function light(u, y, v, range, bright, color)
			local src = L.part(m, "LightSource", Vector3.new(0.4, 0.4, 0.4), R * CFrame.new(u, y, v), WARM, Enum.Material.SmoothPlastic, L.deco({ Transparency = 1 }))
			L.lamp(src, range, bright, color)
		end
		-- a kit piece standing on (u, y, v), its front toward (du, dv); opts: scale, hang, collide, tint, kit
		local function put(name, u, y, v, du, dv, opts)
			local o = opts or {}
			local kit = ServerStorage:FindFirstChild(o.kit or "SedonaKit")
			local src = kit and kit:FindFirstChild(name)
			if not (src and src:IsA("Model")) then
				table.insert(notes, "missing " .. name)
				return nil
			end
			local c = src:Clone()
			if o.scale and o.scale ~= 1 then
				c:ScaleTo(o.scale)
			end
			local d = R:VectorToWorldSpace(Vector3.new(du, 0, dv)).Unit
			local f = FRONTV[name] or Vector3.zAxis
			local rot = CFrame.lookAt(Vector3.zero, d) * CFrame.lookAt(Vector3.zero, f):Inverse()
			local cf, size = c:GetBoundingBox()
			local pos = R * Vector3.new(u, y, v)
			local yc = if o.hang then pos.Y - size.Y / 2 else pos.Y + size.Y / 2
			c:PivotTo(CFrame.new(pos.X, yc, pos.Z) * rot * cf:ToObjectSpace(c:GetPivot()))
			for _, p in c:GetDescendants() do
				if p:IsA("BasePart") then
					p.Anchored = true
					p.CanCollide = o.collide ~= false
					p.CanTouch = false
					p.CastShadow = false
					if o.tint and p:IsA("MeshPart") and p.TextureID ~= "" then
						local sa = p:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
						if sa.ColorMap == "" then
							sa.ColorMap = p.TextureID
						end
						sa.Color = o.tint
						sa.Parent = p
					end
				elseif p:IsA("LuaSourceContainer") then
					p:Destroy()
				end
				for _, tag in CollectionService:GetTags(p) do
					CollectionService:RemoveTag(p, tag)
				end
			end
			c.Parent = m
			return c
		end

		-- the collision wall: open it at the door, put the rest back as invisible walls
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Include
		op.FilterDescendantsInstances = { sed.Collide }
		local opened = 0
		for _, b in workspace:GetPartBoundsInBox(R * CFrame.new(1.5, 6, 0), Vector3.new(9, 9, doorW - 2), op) do
			if b.Size.Y > 8 and b.CanCollide then
				local alongX = b.Size.X >= b.Size.Z
				local axis = if alongX then b.CFrame.XVector else b.CFrame.ZVector
				local len = if alongX then b.Size.X else b.Size.Z
				local s = (door - b.Position):Dot(axis)
				local function piece(c0, c1, y0, y1)
					if c1 - c0 < 0.6 or y1 - y0 < 0.6 then
						return
					end
					local mid, yl = (c0 + c1) / 2, (y0 + y1) / 2 - b.Position.Y
					local size = if alongX then Vector3.new(c1 - c0, y1 - y0, b.Size.Z) else Vector3.new(b.Size.X, y1 - y0, c1 - c0)
					local cf = b.CFrame * (if alongX then CFrame.new(mid, yl, 0) else CFrame.new(0, yl, mid))
					L.part(m, "WallCollide", size, cf, Color3.new(1, 1, 1), Enum.Material.SmoothPlastic, { Transparency = 1, CanCollide = true, CanQuery = true, CanTouch = false, CastShadow = false })
				end
				local bottom, top = b.Position.Y - b.Size.Y / 2, b.Position.Y + b.Size.Y / 2
				piece(-len / 2, s - doorW / 2, bottom, top)
				piece(s + doorW / 2, len / 2, bottom, top)
				piece(s - doorW / 2, s + doorW / 2, def.floor + DOORH, top)
				b.CanCollide = false
				b:SetAttribute("LobbyOff", true)
				opened += 1
			end
		end
		-- partitions of the shell that cross the room
		local inner = 0
		for _, b in workspace:GetPartBoundsInBox(R * CFrame.new((4 + D) / 2, H / 2, 0), Vector3.new(D - 5, H - 2, W * 2 - 2), op) do
			if b.Size.Y > 8 and b.CanCollide then
				b.CanCollide = false
				b:SetAttribute("LobbyOff", true)
				inner += 1
			end
		end
		local corners = 0
		for _, c in { { 3, -W }, { 3, W }, { D, -W }, { D, W } } do
			local p = R * Vector3.new(c[1], 0, c[2])
			if def.split and not L.inside(GARDEN, p.X, p.Z) then
				corners += 1
			end
		end
		table.insert(notes, string.format("%s: door at %.0f, %.0f (%.1f wide), %d wall boxes opened, %d inner boxes off, %d corners outside", def.name, door.X, door.Z, doorW, opened, inner, corners))

		-- shell
		local h2 = doorW / 2
		local wall = { MaterialVariant = def.wallVariant }
		rb(m, "Floor", 3, D, -2.8, 0, -W, W, def.floorColor, Enum.Material.CeramicTiles, { MaterialVariant = MARBLE })
		rb(m, "Threshold", -1.5, 3, -0.8, 0.02, -h2, h2, Color3.fromRGB(150, 110, 90), Enum.Material.CeramicTiles, { MaterialVariant = EMP })
		rb(m, "WallBack", D, D + 1, 0, H, -W - 1, W + 1, def.wallColor, def.wallMat, wall)
		local so = def.sideOpen -- { u0, u1, h, side }: an opening in one side wall (side -1 or 1)
		for _, sd in { -1, 1 } do
			local v0, v1 = math.min(sd * W, sd * (W + 1)), math.max(sd * W, sd * (W + 1))
			if so and so.side == sd then
				rb(m, "WallSide", 2, so.u0, 0, H, v0, v1, def.wallColor, def.wallMat, wall)
				rb(m, "WallSide", so.u1, D, 0, H, v0, v1, def.wallColor, def.wallMat, wall)
				rb(m, "WallSide", so.u0, so.u1, so.h, H, v0, v1, def.wallColor, def.wallMat, wall)
			else
				rb(m, "WallSide", 2, D, 0, H, v0, v1, def.wallColor, def.wallMat, wall)
			end
		end
		rb(m, "WallFront", 2, 3, 0, H, -W, -h2, def.wallColor, def.wallMat, wall)
		rb(m, "WallFront", 2, 3, 0, H, h2, W, def.wallColor, def.wallMat, wall)
		rb(m, "WallFrontHead", 2, 3, DOORH, H, -h2, h2, def.wallColor, def.wallMat, wall)
		rb(m, "Ceiling", 2, D + 1, H, H + 1, -W - 1, W + 1, Color3.fromRGB(248, 244, 234), Enum.Material.SmoothPlastic)
		-- the portal: bronze jambs and a lintel with the name, glass leaves standing open
		for _, s in { -1, 1 } do
			rb(m, "Jamb", -0.9, 3, 0, 13.5, s * h2 - 0.6, s * h2 + 0.6, BRONZE, Enum.Material.SmoothPlastic)
			local v0 = s * (h2 - 0.6)
			rb(m, "DoorLeaf", 0.5, 0.7, 0, DOORH, math.min(v0, v0 - s * doorW * 0.2), math.max(v0, v0 - s * doorW * 0.2), Color3.fromRGB(170, 200, 200), Enum.Material.Glass, L.deco({ Transparency = 0.55 }))
		end
		local lintel = rb(m, "Lintel", -0.9, 3, DOORH, 13.5, -h2 - 0.6, h2 + 0.6, BRONZE, Enum.Material.SmoothPlastic, L.deco())
		L.text(lintel, Enum.NormalId.Left, def.sign, GOLD, 24, Enum.Font.Garamond, 0.2)
		rb(m, "Mat", 3.5, 8, 0, 0.05, -h2 + 2, h2 - 2, Color3.fromRGB(92, 64, 44), Enum.Material.Fabric, L.deco())
		return { m = m, R = R, rb = rb, rcyl = rcyl, put = put, light = light, D = D, W = W, H = H, doorW = doorW }
	end

	---------------------------------------------------------------- the Garden Wing lobby
	do
		local c = room({ name = "GardenLobby", O = Vector2.new(34872.6, 26888.0), U = Vector2.new(0.9956, 0.094), floor = 46.53, D = 60, W = 29, H = 24, doorW = 22, split = true, sign = "SEDONA", sideOpen = { u0 = 9, u1 = 21, h = 11, side = 1 },
			floorColor = Color3.fromRGB(255, 238, 208), wallColor = Color3.fromRGB(250, 246, 236), wallMat = Enum.Material.Plaster, wallVariant = RELIEF })
		local m, rb, rcyl, put, light, W, H = c.m, c.rb, c.rcyl, c.put, c.light, c.W, c.H
		local DARKM = Color3.fromRGB(112, 86, 74) -- (tints the emperador marble)
		local P = 2.5 -- the lounge platform
		local emp = { MaterialVariant = EMP }
		-- entry hall: dark diamond insets, a dark band at the foot of the steps
		for u = 9, 25, 8 do
			for v = -20, 20, 8 do
				L.part(m, "Inset", Vector3.new(1.4, 0.04, 1.4), c.R * CFrame.new(u, 0.02, v) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(96, 66, 50), Enum.Material.SmoothPlastic, L.deco())
			end
		end
		-- the steps (5 x 0.5), the lounge platform with its carpet
		for i = 0, 4 do
			rb(m, "Step", 31 + i, 37, 0, (i + 1) * 0.5, -13, 13, DARKM, Enum.Material.CeramicTiles, emp)
		end
		rb(m, "Platform", 37, 60, 0, P, -W, W, DARKM, Enum.Material.CeramicTiles, emp)
		rb(m, "Carpet", 37.6, 59.6, P, P + 0.06, -W + 0.4, W - 0.4, Color3.fromRGB(196, 150, 128), Enum.Material.Carpet, L.deco({ MaterialVariant = CARPET }))
		-- the dark marble beds on both sides of the steps, a gold elephant on each
		for _, s in { -1, 1 } do
			local v0, v1 = math.min(s * 13, s * W), math.max(s * 13, s * W)
			rb(m, "Bed", 29.5, 37, 0, 3.4, v0, v1, DARKM, Enum.Material.CeramicTiles, emp)
			rb(m, "Pebbles", 30.2, 36.4, 3.4, 3.6, v0 + 0.7, v1 - 0.7, Color3.fromRGB(70, 60, 54), Enum.Material.Slate, L.deco())
			put("Elephant", 33.4, 3.5, s * 21, -1, 0, { scale = 1.25, tint = Color3.fromRGB(236, 170, 70) })
			light(30.6, 7, s * 21, 14, 0.45, Color3.fromRGB(255, 214, 140))
			-- the two huge teak columns at the top of the steps, a gold band at the foot
			rcyl(m, "TeakColumn", 38.6, s * 15, P, H, 5.6, TEAK, Enum.Material.Wood)
			rcyl(m, "ColumnBand", 38.6, s * 15, P, P + 1.8, 6, GOLD, Enum.Material.SmoothPlastic, L.deco())
			rcyl(m, "TeakColumn", 55, s * 9, P, 16, 3.4, TEAK, Enum.Material.Wood)
			rcyl(m, "ColumnBand", 55, s * 9, P, P + 1.2, 3.7, GOLD, Enum.Material.SmoothPlastic, L.deco())
		end
		-- the lounge's lower ceiling, the white beam and the lit gold band over it
		rb(m, "LoungeCeiling", 37, 60, 16, 17, -W, W, Color3.fromRGB(248, 244, 234), Enum.Material.SmoothPlastic, L.deco())
		rb(m, "Beam", 35.4, 37.4, 15, 17.6, -W, W, Color3.fromRGB(250, 248, 240), Enum.Material.SmoothPlastic, L.deco())
		rb(m, "GoldBand", 36.6, 37.4, 17.6, H, -W, W, Color3.fromRGB(232, 176, 86), Enum.Material.Plaster, L.deco())
		rb(m, "GoldCove", 36.2, 36.6, 17.6, 17.9, -W, W, WARM, Enum.Material.Neon, L.deco())
		light(32, 20.5, 0, 30, 0.4, Color3.fromRGB(255, 200, 120))
		-- gold lattice coffers on the lounge ceiling
		local function coffer(u0, u1, v0, v1)
			rb(m, "CofferGold", u0, u1, 15.86, 16, v0, v1, Color3.fromRGB(226, 180, 96), Enum.Material.Plaster, L.deco())
			for _, e in { { u0 - 0.5, u0, v0 - 0.5, v1 + 0.5 }, { u1, u1 + 0.5, v0 - 0.5, v1 + 0.5 }, { u0, u1, v0 - 0.5, v0 }, { u0, u1, v1, v1 + 0.5 } } do
				rb(m, "CofferFrame", e[1], e[2], 15.5, 16, e[3], e[4], Color3.fromRGB(250, 246, 236), Enum.Material.Plaster, L.deco())
			end
			for u = u0 + 2, u1 - 1, 2.2 do
				rb(m, "Lattice", u - 0.12, u + 0.12, 15.74, 15.86, v0, v1, Color3.fromRGB(252, 248, 238), Enum.Material.Plaster, L.deco())
			end
			for v = v0 + 2, v1 - 1, 2.2 do
				rb(m, "Lattice", u0, u1, 15.74, 15.86, v - 0.12, v + 0.12, Color3.fromRGB(252, 248, 238), Enum.Material.Plaster, L.deco())
			end
		end
		coffer(42, 56, -8, 8)
		coffer(43, 55, -24, -14)
		coffer(43, 55, 14, 24)
		put("CrystalChandelier", 49, 16, 0, 0, 1, { scale = 0.6, hang = true, collide = false })
		light(49, 10, 0, 26, 0.35)
		put("CrystalChandelier", 17, H, 0, 0, 1, { scale = 1, hang = true, collide = false })
		light(17, 10, 0, 30, 0.3)
		-- the garden windows behind the lounge: glass, patterned blinds, a dark lattice band
		local win = rb(m, "Windows", 59.6, 60, P + 1.4, P + 9, -W + 2, W - 2, Color3.fromRGB(150, 196, 170), Enum.Material.SmoothPlastic, L.deco())
		L.tex(win, TEX_CURTAIN, 14, 7.6, { Enum.NormalId.Left }, Color3.fromRGB(190, 255, 215), false)
		rb(m, "Blinds", 59.5, 60, P + 9, 14.4, -W + 2, W - 2, Color3.fromRGB(126, 92, 80), Enum.Material.Fabric, L.deco())
		rb(m, "LatticeBand", 59.4, 60, 14.4, 16, -W + 2, W - 2, Color3.fromRGB(84, 56, 40), Enum.Material.WoodPlanks, L.deco())
		-- the lounge: club chairs round marble tables, the piano, the pastry case and the sign box at the top of the steps
		for _, g in { { 44.5, -20 }, { 44.5, 20 }, { 49, 0 }, { 55, -20 } } do
			put("Table", g[1], P, g[2], 0, 1, { kit = "NovotelKit", scale = 1 })
			for k = 0, 3 do
				local a = math.rad(45 + k * 90)
				put("ClubChair", g[1] + math.cos(a) * 4.3, P, g[2] + math.sin(a) * 4.3, -math.cos(a), -math.sin(a), { scale = 1.1 })
			end
		end
		put("SuitePiano", 55, P, 21, -1, -0.4, { kit = "VenueKit", scale = 1 })
		put("PastryCase", 39.4, P, 5.6, -1, 0, { scale = 1.15, tint = Color3.fromRGB(255, 226, 180) })
		rb(m, "SignBase", 38.4, 39.6, P, P + 0.5, -9.4, -4.6, Color3.fromRGB(40, 32, 28), Enum.Material.SmoothPlastic)
		local sign = rb(m, "LoungeSign", 38.5, 39.5, P + 0.5, P + 4, -9.2, -4.8, Color3.fromRGB(255, 240, 210), Enum.Material.SmoothPlastic)
		L.text(sign, Enum.NormalId.Left, "Lobby Lounge", Color3.fromRGB(60, 40, 30), 40, Enum.Font.Garamond, 0)
		light(36.6, P + 2.4, -7, 8, 0.3)
		-- reception along the left wall: a walnut back panel, two desks; sofas along the right wall
		rb(m, "ReceptionPanel", 7, 27, 0, 13, -W, -W + 0.5, WALNUT, Enum.Material.Wood, L.deco({ MaterialVariant = OAK }))
		local plate = rb(m, "ReceptionSign", 13.5, 20.5, 9.6, 11.2, -W + 0.5, -W + 0.62, BRONZE, Enum.Material.SmoothPlastic, L.deco())
		L.text(plate, Enum.NormalId.Back, "RECEPTION", GOLD, 30, Enum.Font.Garamond, 0.2)
		for _, u in { 12, 22 } do
			put("Desk", u, 0, -W + 5, 0, 1, { kit = "NovotelKit", scale = 1.25, tint = Color3.fromRGB(214, 170, 130) })
		end
		for _, p in { { 5.5, -W + 3 }, { 5.5, W - 3 }, { 25.5, W - 3 } } do
			put("Areca", p[1], 0, p[2], 0, 1, { kit = "NovotelKit", scale = 1.7, collide = false })
		end
		---------------------------------------------------------------- the linkway (photo Jan 2024)
		-- A hall off the lobby's right wall, running south toward the Inya Wing inside the Garden Wing's ground floor:
		-- cream marble, tall green fluted glass between timber piers on the street side, dark timber panels on the
		-- other, a white ceiling with downlights, sculpted timber benches and pale wood pebble seats, a lit panel wall
		-- at the end. (Not through the tower: the old model's ground-floor glass rings cross every hall there.)
		local k = L.folder(m, "Linkway")
		local LU0, LU1, LV0, LV1, LH = 5, 31, W + 1, 72, 14
		local op2 = OverlapParams.new()
		op2.FilterType = Enum.RaycastFilterType.Include
		op2.FilterDescendantsInstances = { sed.Collide }
		local off = 0
		for _, b in workspace:GetPartBoundsInBox(c.R * CFrame.new((LU0 + LU1) / 2, LH / 2, (LV0 + LV1) / 2), Vector3.new(LU1 - LU0 - 2, LH - 2, LV1 - LV0 - 2), op2) do
			if b.Size.Y > 8 and b.CanCollide then
				b.CanCollide = false
				b:SetAttribute("LobbyOff", true)
				off += 1
			end
		end
		local out = 0
		for _, q in { { LU0, LV1 }, { LU1, LV1 }, { LU1, LV0 } } do
			local w = c.R * Vector3.new(q[1], 0, q[2])
			if not L.inside(GARDEN, w.X, w.Z) then
				out += 1
			end
		end
		table.insert(notes, string.format("linkway: %d shell partitions off, %d corners outside", off, out))
		local WHITE = Color3.fromRGB(248, 244, 234)
		rb(k, "Floor", LU0, LU1, -2.8, 0, LV0, LV1, Color3.fromRGB(255, 236, 206), Enum.Material.CeramicTiles, { MaterialVariant = MARBLE })
		rb(k, "Ceiling", LU0 - 1, LU1 + 1, LH, LH + 1, LV0, LV1 + 1, WHITE, Enum.Material.SmoothPlastic)
		rb(k, "EndWall", LU0 - 1, LU1 + 1, 0, LH, LV1, LV1 + 1, WALNUT, Enum.Material.Wood, { MaterialVariant = OAK })
		-- the timber side: tall walnut panels with thin brass joints
		rb(k, "TimberSide", LU1, LU1 + 1, 0, LH, LV0, LV1, WALNUT, Enum.Material.Wood, { MaterialVariant = OAK })
		for v = LV0 + 7, LV1 - 3, 7 do
			rb(k, "BrassJoint", LU1 - 0.06, LU1, 0.4, LH - 0.4, v - 0.08, v + 0.08, Color3.fromRGB(196, 150, 96), Enum.Material.SmoothPlastic, L.deco())
		end
		-- the glass side: green fluted glass screens between walnut piers
		rb(k, "GlassSideBack", LU0 - 1, LU0, 0, LH, LV0, LV1, Color3.fromRGB(60, 84, 78), Enum.Material.SmoothPlastic)
		local bay = (LV1 - LV0) / 3
		for i = 0, 2 do
			local v0 = LV0 + i * bay
			rb(k, "Pier", LU0, LU0 + 1.4, 0, LH, v0, v0 + 3, WALNUT, Enum.Material.Wood, { MaterialVariant = OAK })
			local g = rb(k, "FlutedGlass", LU0, LU0 + 0.3, 0.3, LH - 1.6, v0 + 3, v0 + bay, Color3.fromRGB(150, 200, 184), Enum.Material.SmoothPlastic, L.deco())
			L.tex(g, TEX_CURTAIN, 5, LH - 1.9, { Enum.NormalId.Right }, Color3.fromRGB(190, 255, 226), false)
			rb(k, "GlassHead", LU0, LU0 + 0.5, LH - 1.6, LH, v0 + 3, v0 + bay, WALNUT, Enum.Material.Wood, L.deco({ MaterialVariant = OAK }))
		end
		-- sculpted timber benches along the glass, pale wood pebble seats, one orange
		for i, v in { 42, 60 } do
			put("LinkBench", LU0 + 5, 0, v, 0, 1, { scale = 1, tint = Color3.fromRGB(190, 132, 92) })
			put("PebbleSeat", LU0 + 12, 0, v - 3, 1, 0.3 * i, { scale = 1.6 })
			put("PebbleSeat", LU0 + 14.5, 0, v + 3, 1, -0.4, { scale = 1.35, tint = if i == 2 then Color3.fromRGB(255, 150, 90) else nil })
		end
		-- the lit panel wall at the end, downlights, soft light
		for a = 0, 2 do
			for b2 = 0, 2 do
				rb(k, "LitPanel", 10.5 + a * 5, 14.5 + a * 5, 2 + b2 * 3.6, 5 + b2 * 3.6, LV1 - 0.25, LV1, Color3.fromRGB(255, 232, 196), Enum.Material.SmoothPlastic, L.deco())
			end
		end
		light(18, 7, LV1 - 6, 20, 0.4, Color3.fromRGB(255, 214, 160))
		for v = LV0 + 7, LV1 - 5, 10 do
			for _, u in { LU0 + 7, LU1 - 7 } do
				rcyl(k, "Downlight", u, v, LH - 0.06, LH, 1.1, WARM, Enum.Material.Neon, L.deco())
			end
		end
		light(18, 8, 44, 44, 0.3, Color3.fromRGB(255, 236, 204))
		light(18, 8, 62, 30, 0.3, Color3.fromRGB(255, 236, 204))
		for _, p in { { 13, 10, -13 }, { 13, 10, 13 }, { 25, 13, 0 }, { 46, 11, -17 }, { 46, 11, 17 }, { 55, 11, 0 } } do
			light(p[1], p[2], p[3], 44, 0.28, Color3.fromRGB(255, 232, 196))
		end
		task.wait()
	end

	---------------------------------------------------------------- the Inya Wing lobby
	do
		local c = room({ name = "InyaLobby", O = Vector2.new(35194.7, 27043.5), U = Vector2.new(-0.773, -0.634), floor = 41.66, D = 60, W = 33, H = 27, doorW = 20, split = false, sign = "SEDONA  ·  INYA WING",
			floorColor = Color3.fromRGB(255, 232, 198), wallColor = Color3.fromRGB(255, 236, 206), wallMat = Enum.Material.Limestone, wallVariant = STONE })
		local m, rb, rcyl, put, light, W, H = c.m, c.rb, c.rcyl, c.put, c.light, c.W, c.H
		local STONEC = Color3.fromRGB(255, 236, 206)
		local stone = { MaterialVariant = STONE }
		local TIMBER = Color3.fromRGB(84, 56, 42)
		local JOINT = Color3.fromRGB(255, 234, 200)
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") and (p.Name == "WallBack" or p.Name == "WallSide" or p.Name == "WallFront" or p.Name == "WallFrontHead") then
				L.tex(p, TEX_STONE, 34, 27, { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right }, JOINT, false)
			end
		end
		local function faint(part)
			for _, t in part:GetChildren() do
				if t:IsA("Texture") then
					t.Transparency = 0.6
				end
			end
			return part
		end
		for _, p in m:GetChildren() do
			faint(p)
		end
		-- the big square piers with their bronze wall lamps
		for _, s in { -1, 1 } do
			local pier = rb(m, "Pier", 24, 31, 0, H, s * 17 - 3.5, s * 17 + 3.5, STONEC, Enum.Material.Limestone, stone)
			L.tex(pier, TEX_STONE, 28, 27, nil, JOINT, false)
			faint(pier)
			local lampP = rcyl(m, "WallLamp", 23.3, s * 17, 9, 18, 1.2, Color3.fromRGB(236, 176, 124), Enum.Material.SmoothPlastic, L.deco())
			L.lamp(lampP, 18, 0.5, Color3.fromRGB(255, 190, 130))
			rcyl(m, "WallLampCap", 23.3, s * 17, 8.6, 9, 1.5, BRONZE, Enum.Material.SmoothPlastic, L.deco())
			rcyl(m, "WallLampCap", 23.3, s * 17, 18, 18.4, 1.5, BRONZE, Enum.Material.SmoothPlastic, L.deco())
		end
		-- the staircase: 24 timber steps up to the gallery, wider at the foot; glass balustrades with timber rails
		local RISE = 14 / 24
		for i = 0, 23 do
			local half = 7 + math.max(0, 6 - i) * 0.9
			rb(m, "Stair", 30 + i, 31.05 + i, 0, (i + 1) * RISE, -half, half, TIMBER, Enum.Material.WoodPlanks)
		end
		local ang = math.atan2(14 - 3.5, 18)
		for _, s in { -1, 1 } do
			local mid = c.R * CFrame.new(45, (3.5 + 14) / 2, s * 7.1) * CFrame.Angles(0, 0, ang)
			L.part(m, "Balustrade", Vector3.new(21, 3.4, 0.15), mid * CFrame.new(0, 2, 0), Color3.fromRGB(190, 214, 214), Enum.Material.Glass, { Transparency = 0.6, CanTouch = false, CastShadow = false })
			L.part(m, "Handrail", Vector3.new(21, 0.35, 0.5), mid * CFrame.new(0, 3.85, 0), TIMBER, Enum.Material.Wood, L.deco())
		end
		-- the gallery at the top, its glass rail, dark timber under it and two dark doors above
		rb(m, "Gallery", 54, 60, 13, 14, -W, W, STONEC, Enum.Material.Limestone, stone)
		for _, s in { -1, 1 } do
			local v0, v1 = math.min(s * 7.2, s * W), math.max(s * 7.2, s * W)
			rb(m, "GalleryRail", 54, 54.15, 14, 17.4, v0, v1, Color3.fromRGB(190, 214, 214), Enum.Material.Glass, { Transparency = 0.6, CanTouch = false, CastShadow = false })
			rb(m, "GalleryRailTop", 53.9, 54.3, 17.4, 17.7, v0, v1, TIMBER, Enum.Material.Wood, L.deco())
			rb(m, "GalleryPier", 53, 56, 0, 13, s * 21 - 1.5, s * 21 + 1.5, STONEC, Enum.Material.Limestone, stone)
			rb(m, "TimberDoor", 59.5, 60, 14, 24, s * 17 - 5, s * 17 + 5, WALNUT, Enum.Material.Wood, L.deco({ MaterialVariant = OAK }))
			light(57, 9, s * 16, 20, 0.5)
		end
		rb(m, "TimberWall", 59.5, 60, 0, 13, -W, W, WALNUT, Enum.Material.Wood, L.deco({ MaterialVariant = OAK }))
		-- the ceiling: a lower ceiling round a lit cove over the hall
		local CEIL = Color3.fromRGB(248, 244, 234)
		rb(m, "Ceiling2", 3, 9, H - 1.5, H, -W, W, CEIL, Enum.Material.SmoothPlastic, L.deco())
		rb(m, "Ceiling2", 27, 60, H - 1.5, H, -W, W, CEIL, Enum.Material.SmoothPlastic, L.deco())
		rb(m, "Ceiling2", 9, 27, H - 1.5, H, -W, -12, CEIL, Enum.Material.SmoothPlastic, L.deco())
		rb(m, "Ceiling2", 9, 27, H - 1.5, H, 12, W, CEIL, Enum.Material.SmoothPlastic, L.deco())
		for _, e in { { 9, 9.3, -12, 12 }, { 26.7, 27, -12, 12 }, { 9, 27, -12, -11.7 }, { 9, 27, 11.7, 12 } } do
			rb(m, "Cove", e[1], e[2], H - 1.3, H - 1.05, e[3], e[4], WARM, Enum.Material.Neon, L.deco())
		end
		light(18, H - 5, 0, 44, 0.3, Color3.fromRGB(255, 236, 204))
		-- the glazed front beside the doors
		for _, s in { -1, 1 } do
			local v0, v1 = math.min(s * (c.doorW / 2 + 1.5), s * (W - 2)), math.max(s * (c.doorW / 2 + 1.5), s * (W - 2))
			local win = rb(m, "Windows", 3, 3.3, 0.8, 12.6, v0, v1, Color3.fromRGB(170, 206, 200), Enum.Material.SmoothPlastic, L.deco())
			L.tex(win, TEX_CURTAIN, 12, 11.8, { Enum.NormalId.Right }, Color3.fromRGB(215, 255, 235), false)
			rb(m, "BronzeBand", 3, 3.4, 12.6, 16, v0, v1, Color3.fromRGB(196, 150, 96), Enum.Material.SmoothPlastic, L.deco())
		end
		-- reception on the left, the teal wing chairs on the right, palms
		rb(m, "ReceptionPanel", 7, 23, 0, 13, -W, -W + 0.5, WALNUT, Enum.Material.Wood, L.deco({ MaterialVariant = OAK }))
		local plate = rb(m, "ReceptionSign", 11.5, 18.5, 9.6, 11.2, -W + 0.5, -W + 0.62, BRONZE, Enum.Material.SmoothPlastic, L.deco())
		L.text(plate, Enum.NormalId.Back, "RECEPTION", GOLD, 30, Enum.Font.Garamond, 0.2)
		for _, u in { 11, 19.5 } do
			put("Desk", u, 0, -W + 5, 0, 1, { kit = "NovotelKit", scale = 1.25, tint = Color3.fromRGB(226, 196, 160) })
		end
		for _, u in { 12, 19 } do
			put("WingChair", u, 0, W - 4, 0, -1, { scale = 1.25, tint = Color3.fromRGB(110, 170, 190) })
		end
		put("Table", 15.5, 0, W - 9, 0, 1, { kit = "NovotelKit", scale = 0.95 })
		for _, p in { { 6, -W + 3 }, { 6, W - 3 }, { 50, -W + 4 }, { 50, W - 4 } } do
			put("Areca", p[1], 0, p[2], 0, 1, { kit = "NovotelKit", scale = 1.8, collide = false })
		end
		for _, p in { { 13, 11, -15 }, { 13, 11, 15 }, { 40, 19, 0 } } do
			light(p[1], p[2], p[3], 44, 0.32, Color3.fromRGB(255, 236, 204))
		end
	end

	root.Parent = lm
	return string.format("SedonaLobbies built: %d parts; %s", L.count(), table.concat(notes, "; "))
end

return M
