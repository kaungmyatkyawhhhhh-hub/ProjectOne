--[[
	NightWindows.luau (Studio, Edit; 26 Dec 2026): lit rooms and shops at night on The Central, the Sedona and Myanmar Plaza, beside the start.
	Pictures: tools/yangon/city/night_windows.py. Run the whole file with execute_luau (it returns what it did); running it
	again replaces its own work. Undo: N.undo().
	  * the towers (The Central, Novotel) and the lit glass of the Novotel and the Meliá had 192 + 29 SurfaceGuis: every one in
	    reach costs time every frame, in view or not (measured: 1.6 ms on the PC). N.towers() puts the same pictures on as
	    Textures and takes the SurfaceGuis out. (Back: place version 2894, or novotelNight / centralNight in VenueFixes30Nov.)
	  * the lit panes of the map cell round the start (Buildings.Night.Cell_19x14) stood 903 studs beside their walls and 42 too
	    high (white squares floating in the sky): back on their walls; the tall towers' panes there are hidden (the towers have
	    their own lit windows). Their colour is calmer (they were burnt out to white).
	  * the rest gets one more Texture over the day picture: tag NightTexture, clear by day, client/WorldFx shows it at night.
]]
local CS = game:GetService("CollectionService")
local L = workspace.Yangon1to1.Landmarks
local WHITE = "rbxassetid://99576478960484"
-- day picture of a tower wall -> night picture, how many day tiles it covers
local TOWERS = {
	["rbxassetid://70897962339117"] = { "rbxassetid://93323912364876", 4 }, -- The Central
	["rbxassetid://71582834479580"] = { "rbxassetid://119253815445326", 2 }, -- Novotel, white and taupe
	["rbxassetid://124788211599817"] = { "rbxassetid://119253815445326", 2 },
}
local ROOM_GLASS = "rbxassetid://128824866822872"
-- lit glass, on the faces that have a day picture: landmark, folder, part, tile (u, v; nil = twice the glass's height)
local GLASS = {
	{ "NovotelYangonMax", "Massing", "FrontSlot", 28, 17 },
	{ "NovotelYangonMax", "Massing", "BoxGlass", 13.75, 22.9 },
	{ "MeliaEntrance", "Overhang", "GlassRibbon", 33.6, 31 },
	{ "MeliaEntrance", "DropOff", "LobbyGlass", 33.6, nil },
}
local FIN = "rbxassetid://135438309113956" -- a warm wash, strong at the foot (night_windows.py fin)
local SHOP = "rbxassetid://75906236450941" -- (the shop units' sides are stone: no shop there)
-- landmark, folder, part -> picture, how many day tiles it covers (u, v), strength, only over this day picture
local ROOMS = {
	{ "SedonaLook", "GardenWing", "Wall", "rbxassetid://73095865820473", 4, 4, 1.1 },
	{ "SedonaLook", "InyaWing", "Wall", "rbxassetid://87094260485533", 4, 4, 1 },
	{ "TheCentral", "Boulevard", "Unit", "rbxassetid://91343309461002", 2, 2, 1, SHOP },
	{ "TheCentral", "Podium", "PodiumFront", "rbxassetid://91343309461002", 2, 2, 1, SHOP },
	{ "TheCentral", "Showroom", "Wall", "rbxassetid://128824866822872", 1, 1, 0.8 },
	{ "TheCentral", "Rotunda", "Glass", "rbxassetid://128824866822872", 1, 1, 0.7 },
	{ "TheCentral", "Canopy", "DrumShopGlass", "rbxassetid://128824866822872", 1, 1, 0.8 },
}
-- Myanmar Plaza: one picture on a whole glass mesh (it lies flat over the box round the mesh): glass, picture, tile, strength
local MALL = {
	{ "GLS", "rbxassetid://116652266690136", Vector2.new(84, 14.2525), 1.2 }, -- the shop windows on the ground (57.01 / 4)
	{ "GLP", "rbxassetid://134289317555113", Vector2.new(120, 60), 1 }, -- the four floors above
}
local FACES = { Front = true, Back = true, Left = true, Right = true }

local PANES = Vector3.new(35838.7305, 126.1300, 26140.8066) -- the low panes' old place
local PANES_BY = Vector3.new(-903.231, -42, -10.037) -- measured against the walls: 787 of 966 panes sit on one

local N = {}
local function panes(right: boolean)
	for _, p in workspace.Yangon1to1.Buildings.Night.Cell_19x14:GetChildren() do
		if p:IsA("BasePart") and p.Size.Y < 200 then
			p.CFrame = p.CFrame.Rotation + (if right then PANES + PANES_BY else PANES)
			p.Color = if right then Color3.fromRGB(112, 98, 80) else Color3.fromRGB(202, 196, 186)
		elseif p:IsA("BasePart") then
			if right then
				CS:RemoveTag(p, "FacadeNight")
				p.Transparency = 1
			else
				p.Transparency = 0
				CS:AddTag(p, "FacadeNight")
			end
		end
	end
end
function N.undo(): number
	local n = 0
	panes(false)
	for _, t in L:GetDescendants() do
		if t:IsA("Texture") and t.Name == "NightTexture" then
			t:Destroy()
			n += 1
		end
	end
	return n
end

local function lay(p: BasePart, face: Enum.NormalId, picture: string, u: number, v: number, strength: number, z: number, color: Color3?): Texture
	local t = Instance.new("Texture") :: any
	t.Name = "NightTexture"
	t.Face = face
	t.TextureContent = Content.fromUri(picture)
	t.Color3 = color or Color3.new(1, 1, 1)
	t.StudsPerTileU, t.StudsPerTileV = u, v
	t.EmissiveMaskContent = Content.fromUri(WHITE)
	t.EmissiveTint = Color3.new(1, 1, 1)
	t.EmissiveStrength = strength
	t.ZIndex = z
	t.Transparency = 1
	t.Parent = p
	CS:AddTag(t, "NightTexture")
	return t
end

function N.towers(): string
	local n, glass, fins, out = 0, 0, 0, 0
	for _, name in { "TheCentral", "NovotelYangonMax" } do
		for _, day in L[name]:GetDescendants() do
			local to = day:IsA("Texture") and day.Name ~= "NightTexture" and FACES[day.Face.Name] and TOWERS[day.Texture]
			if to then
				local t = lay(day.Parent, day.Face, to[1], day.StudsPerTileU * to[2], day.StudsPerTileV * to[2], 1, day.ZIndex + 1)
				t.OffsetStudsU = day.OffsetStudsU + day.StudsPerTileU * (n % to[2]) -- (walls side by side: not the same rooms)
				t.OffsetStudsV = day.OffsetStudsV + day.StudsPerTileV * (n * 3 % to[2])
				n += 1
			end
		end
	end
	for _, r in GLASS do
		for _, day in L[r[1]][r[2]]:GetDescendants() do
			local p = day.Parent :: BasePart
			if day:IsA("Texture") and day.Name ~= "NightTexture" and p.Name == r[3] then
				lay(p, day.Face, ROOM_GLASS, r[4], r[5] or p.Size.Y * 2, 1, day.ZIndex + 1)
				glass += 1
			end
		end
	end
	for _, p in L.NovotelYangonMax.Massing:GetChildren() do
		if p:IsA("BasePart") and p.Name == "BoxFin" then
			local wide = p.Size.X > 1
			lay(p, Enum.NormalId.Back, FIN, p.Size.X, p.Size.Y, 1, 3, if wide then Color3.fromRGB(246, 190, 112) else Color3.fromRGB(255, 206, 130))
			fins += 1
			if wide then
				lay(p, Enum.NormalId.Right, FIN, p.Size.Z, p.Size.Y, 1, 3, Color3.fromRGB(255, 206, 130))
				fins += 1
			end
		end
	end
	for _, name in { "TheCentral", "NovotelYangonMax", "MeliaEntrance" } do
		for _, g in L[name]:GetDescendants() do
			if g:IsA("SurfaceGui") and (g.Name == "NightFace" or string.sub(g.Name, 1, 10) == "TowerNight") then
				g:Destroy()
				out += 1
			end
		end
	end
	return string.format("tower walls %d, lit glass %d, fins %d, SurfaceGuis taken out %d", n, glass, fins, out)
end

function N.run(): string
	N.undo()
	panes(true)
	local out = { N.towers() }
	for _, r in ROOMS do
		local n = 0
		for _, p in L[r[1]][r[2]]:GetDescendants() do
			if not (p:IsA("BasePart") and p.Name == r[3]) then
				continue
			end
			for _, day in p:GetChildren() do
				if day:IsA("Texture") and FACES[day.Face.Name] and day.Name ~= "NightTexture" and day.StudsPerTileU > 8 and (not r[8] or day.Texture == r[8]) then
					local t = Instance.new("Texture") :: any
					t.Name = "NightTexture"
					t.Face = day.Face
					t.TextureContent = Content.fromUri(r[4])
					t.StudsPerTileU, t.StudsPerTileV = day.StudsPerTileU * r[5], day.StudsPerTileV * r[6]
					-- the parts of one wall don't show the same rooms (whole day tiles, so the windows stay in place)
					t.OffsetStudsU = day.OffsetStudsU + day.StudsPerTileU * ((if r[8] then n else n * 3) % r[5])
					t.OffsetStudsV = day.OffsetStudsV + day.StudsPerTileV * ((if r[8] then n // 2 else n) % r[6])
					t.EmissiveMaskContent = Content.fromUri(WHITE)
					t.EmissiveTint = Color3.new(1, 1, 1)
					t.EmissiveStrength = r[7]
					t.ZIndex = day.ZIndex + 1
					t.Transparency = 1
					t.Parent = p
					CS:AddTag(t, "NightTexture")
					n += 1
				end
			end
		end
		table.insert(out, r[2] .. "/" .. r[3] .. " " .. n)
	end
	for _, r in MALL do
		local glass = L.MyanmarCentre.Meshes:FindFirstChild(r[1]) :: MeshPart
		for face in FACES do
			local t = Instance.new("Texture") :: any
			t.Name = "NightTexture"
			t.Face = (Enum.NormalId :: any)[face]
			t.TextureContent = Content.fromUri(r[2])
			t.StudsPerTileU, t.StudsPerTileV = r[3].X, r[3].Y
			t.EmissiveMaskContent = Content.fromUri(WHITE)
			t.EmissiveTint = Color3.new(1, 1, 1)
			t.EmissiveStrength = r[4]
			t.Transparency = 1
			t.Parent = glass
			CS:AddTag(t, "NightTexture")
		end
		table.insert(out, "mall " .. r[1])
	end
	-- the lamps that stand in the place or are cloned from the kit (Config.NightLamps has the same numbers)
	for _, h in CS:GetTagged("LampHalo") do
		if h:IsA("BillboardGui") then
			local a = (h.Parent :: Instance):FindFirstChild("LampLight")
			local l = a and a:FindFirstChildWhichIsA("SpotLight")
			if l then
				h.Size = UDim2.fromScale(5.5, 5.5) -- was 3.2
				l.Brightness = if l.Color.B < 0.6 then 0.4 else 2.7 -- was 2.2 and 5
			end
		end
	end
	-- the night sky (tools/sky/sky_faces.py; was 113595287166988 and 81417786109405, the ground side stays)
	local sky = game.ReplicatedStorage.RivieraSkies.Night
	for _, f in { "SkyboxFt", "SkyboxBk", "SkyboxLf", "SkyboxRt" } do
		(sky :: any)[f] = "rbxassetid://139940005316756"
	end
	sky.SkyboxUp = "rbxassetid://99095587452894"
	return table.concat(out, ", ")
end

return N.run()
