--[[ LookSwap26 (Studio, Edit; 26 Dec 2026, owner: "so many things still look unrealistic"). Runs as often as you like.
	1. Night sky: near-black with a faint warm horizon instead of purple (yangon_night_sky.py).
	2. Far houses: windows that read as glass, not black holes (shell_facades.py).
	3. Six lumps of grass that hung in the air by the flyovers.
	Undo: the old ids are in OLD. ]]
local out = {}
local function id(n) return "rbxassetid://" .. n end

local OLD = {
	sky = { side = 139940005316756, up = 99095587452894, down = 81417786109405 },
	YgnShellWalkup = { 124046514361204, 123250854956954, 90589299640579, 134155771557204 },
	YgnShellShop = { 84262062695439, 114076287979450, 114210179441227, 130013445845015 },
	YgnShellVilla = { 73137567778872, 93338632044807, 137888860522046, 121668212297576 },
}
local NEW = {
	sky = { side = 105088577358262, up = 115933769447426, down = 112696815248659 },
	YgnShellWalkup = { 77145220271642, 117102726849695, 126182769894008, 102326113710943 },
	YgnShellShop = { 85898907811527, 79035312223244, 86721879906908, 126889654055956 },
	YgnShellVilla = { 100081749680803, 109760678376714, 81911405935465, 89795669834067 },
}
local set = UNDO and OLD or NEW

local night = game.ReplicatedStorage:FindFirstChild("RivieraSkies") and game.ReplicatedStorage.RivieraSkies:FindFirstChild("Night")
if night then
	for _, f in { "Bk", "Ft", "Lf", "Rt" } do night["Skybox" .. f] = id(set.sky.side) end
	night.SkyboxUp, night.SkyboxDn = id(set.sky.up), id(set.sky.down)
	table.insert(out, "sky ok")
else
	table.insert(out, "NO NIGHT SKY FOUND")
end

local n = 0
for _, kind in { "YgnShellWalkup", "YgnShellShop", "YgnShellVilla" } do
	for i, pic in set[kind] do
		local v = game:GetService("MaterialService"):FindFirstChild(kind .. (i - 1), true)
		if v then v.ColorMap = id(pic) n += 1 else table.insert(out, "missing " .. kind .. (i - 1)) end
	end
end
table.insert(out, "house pictures " .. n .. " of 12")

local lumps = 0
for _, p in { Vector3.new(34890, 86, 34622), Vector3.new(35042, 86, 34910), Vector3.new(35058, 86, 34946), Vector3.new(31558, 14, 45666), Vector3.new(31586, 14, 45638), Vector3.new(31470, 14, 45574) } do
	local r = Region3.new(p - Vector3.new(8, 8, 8), p + Vector3.new(8, 8, 8)):ExpandToGrid(4)
	local m, o = workspace.Terrain:ReadVoxels(r, 4)
	local any = false
	for x = 1, m.Size.X do for y = 1, m.Size.Y do for z = 1, m.Size.Z do
		if o[x][y][z] > 0 and m[x][y][z] ~= Enum.Material.Air then
			local c = r.CFrame.Position - r.Size / 2 + (Vector3.new(x, y, z) - Vector3.one * 0.5) * 4
			if (c - p).Magnitude < 9 then
				workspace.Terrain:FillBlock(CFrame.new(c), Vector3.one * 4, Enum.Material.Air)
				any = true
			end
		end
	end end end
	if any then lumps += 1 end
end
table.insert(out, "grass lumps cleared " .. lumps)
return table.concat(out, " | ")
