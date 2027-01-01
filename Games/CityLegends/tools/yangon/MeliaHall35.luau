--!nocheck
--[[ MeliaHall35: the round hall of the Melia Yangon with the reception, 1 Jan 2027 (one example for all hotel insides).
Made by build/swarm35/melia_in/build/pack.py: change tool_head.lua / tool_tail.lua there. What is seen and what is guessed: HANDOVER.md.
NEVER RUN IN STUDIO YET. Order: Stretch35.go() first (drop-off and kerb before the door; its cut is the base of ours), then this.
To take Stretch35 out again: M.undo() first, then S.undo().
First fill IDS. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())    -- reads only: what misses, what is cut, what stays and must be looked at
	print(M.go())      -- old meshes and boxes lose the hall's volume, the hall comes in. Old pieces wait in ServerStorage.MeliaHall35Old
	print(M.light(1))  -- the four lamps stronger or weaker; compare with compare.png
	print(M.check())   -- must say FINE
	print(M.undo())    -- everything back ]]
local M = {}
local IDS = { hall = 74894034062881, cut = 112311660211490, oak = 105677478533129, kit = 84826079424274, marble = 89242654014197, marble_r = 94631776491026, light = 90727588341022, screen = 114821454725622, rods = 118833353825616, plants = 82400387825843 } -- melia_hall35.glb, melia_hall35_cut.glb and pics/<name>.png
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, OLD, RANGE = "MeliaHall35", "MeliaHall35Old", 190
local MARK = NAME -- attribute on every cut piece
local MESH = {
	MH_AFL_WN = { { 34730.9, 43.36, 27782.7 }, { 43.448, 0, 51.241 } },
	MH_AFL_WS = { { 34728.6, 43.36, 27833.8 }, { 48.095, 0, 51.019 } },
	MH_AFL_EN = { { 34776.7, 43.36, 27785.6 }, { 48.095, 0, 45.404 } },
	MH_AFL_ES = { { 34773.5, 43.36, 27834 }, { 41.842, 0, 51.241 } },
	MH_AGL_WN = { { 34726.3, 50.11, 27777.8 }, { 31.843, 13.5, 41.482 } },
	MH_AGL_WS = { { 34715.9, 50.11, 27819.2 }, { 23.671, 13.5, 41.482 } },
	MH_AGL_EN = { { 34761.2, 50.11, 27764.4 }, { 38.124, 13.5, 6.382 } },
	MH_AKT_WN = { { 34726.6, 57.205, 27780.2 }, { 41.851, 27.69, 52.937 } },
	MH_AKT_WS = { { 34724.6, 56.875, 27832.6 }, { 45.702, 28.35, 51.854 } },
	MH_AKT_EN = { { 34770.3, 57.205, 27780.6 }, { 45.702, 27.69, 52.153 } },
	MH_AKT_ES = { { 34768.7, 57.205, 27833.1 }, { 42.358, 27.69, 52.937 } },
	MH_ALG_WN = { { 34730.1, 43.486, 27784 }, { 42.645, 0, 53.842 } },
	MH_ALG_WS = { { 34726.7, 43.486, 27835 }, { 49.333, 0, 48.212 } },
	MH_ALG_EN = { { 34776, 43.486, 27786.8 }, { 49.333, 0, 48.212 } },
	MH_ALG_ES = { { 34772.7, 43.486, 27837.9 }, { 42.645, 0, 53.842 } },
	MH_ANE_WN = { { 34732.9, 56.89, 27784 }, { 37.009, 26.46, 41.708 } },
	MH_ANE_WS = { { 34728, 56.815, 27827.2 }, { 37.278, 26.61, 39.611 } },
	MH_ANE_EN = { { 34772.5, 56.815, 27784.9 }, { 42.113, 26.61, 39.925 } },
	MH_ANE_ES = { { 34770.8, 56.89, 27827.4 }, { 37.879, 26.46, 39.824 } },
	MH_AOK_WN = { { 34730.8, 56.785, 27777 }, { 44.153, 26.85, 55.054 } },
	MH_AOK_WS = { { 34728.9, 56.785, 27828.3 }, { 47.872, 26.85, 47.633 } },
	MH_AOK_EN = { { 34776.8, 56.785, 27779.9 }, { 47.872, 26.85, 49.158 } },
	MH_AOK_ES = { { 34773.8, 56.785, 27832 }, { 41.953, 26.85, 55.054 } },
	MH_ARD_WN = { { 34728.4, 63.16, 27789 }, { 29.664, 2.7, 45.178 } },
	MH_ARD_WS = { { 34728.5, 59.976, 27834.2 }, { 29.468, 9.068, 45.261 } },
	MH_ARD_EN = { { 34758.1, 63.16, 27788.8 }, { 29.664, 2.7, 45.528 } },
	MH_ARD_ES = { { 34755.5, 54.295, 27834.3 }, { 24.395, 20.43, 45.528 } },
	MH_BKT_N = { { 34784.2, 49.285, 27788.8 }, { 27.689, 11.85, 37.382 } },
	MH_BKT_S = { { 34779.5, 49.285, 27826.2 }, { 29.662, 11.85, 37.382 } },
	MH_BOK_N = { { 34796.9, 49.285, 27783.4 }, { 2.28, 11.85, 24.154 } },
	MH_BOK_S = { { 34787.4, 49.285, 27838.1 }, { 7.563, 11.85, 23.735 } },
	MH_BPL_WS = { { 34738.6, 47.41, 27856.7 }, { 23.398, 8.1, 8.307 } },
	MH_BPL_EN = { { 34783, 47.755, 27782.6 }, { 26.786, 3.69, 16.903 } },
	MH_BPL_ES = { { 34775.2, 47.635, 27822.6 }, { 22.733, 3.45, 5.553 } },
	MH_CRD = { { 34754.1, 62.02, 27804.2 }, { 12.708, 17.94, 12.131 } },
	MH_NKT = { { 34755.9, 48.19, 27796.5 }, { 27.007, 9.66, 18.418 } },
	MH_NOK = { { 34752.9, 44.545, 27797.2 }, { 21.315, 2.37, 7.513 } },
	MH_NPL = { { 34752, 47.027, 27804.5 }, { 20.946, 4.245, 19.887 } },
	MH_NSC = { { 34755.9, 48.16, 27792.1 }, { 26.741, 9, 9.416 } },
	MH_SKT = { { 34752.6, 48.19, 27813.3 }, { 27.086, 9.66, 15.916 } },
	MH_SOK = { { 34750.8, 44.545, 27810.4 }, { 20.998, 2.37, 10.382 } },
	MH_SSC = { { 34752.6, 48.16, 27816.6 }, { 26.82, 9, 9.155 } },
}
local TINT = { ARD = { 168, 163, 160 }, BPL = { 137, 129, 122 }, CRD = { 250, 249, 246 }, NPL = { 223, 214, 205 }, NSC = { 217, 213, 209 }, SSC = { 218, 213, 209 } }
local BOX = { -- name, middle, size (into the house, up, along the front), turn
	{ "Floor", { 34752.4, 42.46, 27803.5 }, { 86.4, 1.8, 81.9 }, 0 },
	{ "Floor", { 34740.8, 42.46, 27849.8 }, { 30.9, 1.8, 15 }, 0 },
	{ "Front", { 34706.8, 50.11, 27819.9 }, { 0.9, 13.5, 33.3 }, 0 },
	{ "Front", { 34714.5, 50.11, 27773.6 }, { 0.9, 13.5, 33.9 }, 0 },
	{ "Front", { 34710.6, 54.61, 27797 }, { 0.9, 4.5, 13.8 }, 0 },
	{ "DoorLeaf", { 34711.4, 47.78, 27792.2 }, { 0.36, 8.85, 3.15 }, 0 },
	{ "DoorLeaf", { 34709.8, 47.78, 27801.8 }, { 0.36, 8.85, 3.15 }, 0 },
	{ "SouthGlass", { 34715.8, 50.11, 27838.3 }, { 24, 13.5, 0.75 }, 0 },
	{ "SouthPillar", { 34728.9, 50.11, 27841.7 }, { 3, 13.5, 3.6 }, 0 },
	{ "GardenGlass", { 34739.6, 50.11, 27857.3 }, { 30.9, 13.5, 0.9 }, 0 },
	{ "GardenGlass", { 34726.2, 50.11, 27848.2 }, { 0.9, 13.5, 13.8 }, 0 },
	{ "GarboWall", { 34772.3, 50.11, 27848.2 }, { 32.7, 13.5, 1.35 }, 0 },
	{ "RecessWall", { 34755.6, 50.11, 27852.5 }, { 0.9, 13.5, 15 }, 0 },
	{ "NorthGlass", { 34752.9, 50.11, 27762.5 }, { 72, 13.5, 0.9 }, 0 },
	{ "NorthWall", { 34791.9, 50.11, 27768.9 }, { 9, 13.5, 1.2 }, 0 },
	{ "Pillar", { 34732.9, 50.11, 27759.9 }, { 3.3, 13.5, 3 }, 0 },
	{ "Pillar", { 34748.6, 50.11, 27762.6 }, { 3.3, 13.5, 3 }, 0 },
	{ "Pillar", { 34764.6, 50.11, 27765.2 }, { 3.3, 13.5, 3 }, 0 },
	{ "Pillar", { 34781.6, 50.11, 27774.5 }, { 3.9, 13.5, 3.9 }, 0 },
	{ "EastWall", { 34793.8, 50.11, 27814.8 }, { 1.5, 13.5, 73.5 }, 0 },
	{ "VaseWall", { 34797.5, 50.11, 27777.4 }, { 0.9, 13.5, 15.9 }, 0.3249 },
	{ "BlackPillar", { 34795, 49.36, 27799 }, { 1.5, 12, 3.9 }, 0 },
	{ "BlackPillar", { 34791, 49.36, 27822.5 }, { 1.5, 12, 3.9 }, 0 },
	{ "MarbleFin", { 34786.1, 49.36, 27842.8 }, { 4.5, 12, 3.6 }, 0 },
	{ "Desk", { 34788.4, 45.01, 27809.8 }, { 2.85, 3.3, 24.6 }, 0 },
	{ "DeskTwo", { 34785.4, 45.01, 27828 }, { 2.85, 3.3, 5.1 }, 0 },
	{ "SideDesk", { 34792.9, 44.78, 27788.5 }, { 2.4, 2.85, 4.5 }, 0 },
	{ "Vase", { 34795.4, 45.61, 27782.4 }, { 1.5, 4.5, 1.5 }, 0 },
	{ "Vase", { 34795, 45.61, 27780 }, { 1.5, 4.5, 1.5 }, 0 },
	{ "Vase", { 34794.6, 45.61, 27777.6 }, { 1.5, 4.5, 1.5 }, 0 },
	{ "Vase", { 34794.2, 45.61, 27775.2 }, { 1.5, 4.5, 1.5 }, 0 },
	{ "Column", { 34743.2, 56.86, 27788.7 }, { 4.02, 27, 3.377 }, 0 },
	{ "Column", { 34743.2, 56.86, 27788.7 }, { 4.02, 27, 3.377 }, 0.7854 },
	{ "Column", { 34738.7, 56.86, 27815.3 }, { 4.02, 27, 3.377 }, 0 },
	{ "Column", { 34738.7, 56.86, 27815.3 }, { 4.02, 27, 3.377 }, 0.7854 },
	{ "Column", { 34769, 56.86, 27792.3 }, { 4.02, 27, 3.377 }, 0 },
	{ "Column", { 34769, 56.86, 27792.3 }, { 4.02, 27, 3.377 }, 0.7854 },
	{ "Column", { 34764.3, 56.86, 27820.4 }, { 4.02, 27, 3.377 }, 0 },
	{ "Column", { 34764.3, 56.86, 27820.4 }, { 4.02, 27, 3.377 }, 0.7854 },
	{ "Screen", { 34768.4, 48.16, 27795.4 }, { 0.48, 9.6, 3.201 }, 0.7221 },
	{ "Screen", { 34766.5, 48.16, 27792.9 }, { 0.48, 9.6, 3.201 }, 0.9098 },
	{ "Screen", { 34764.1, 48.16, 27790.8 }, { 0.48, 9.6, 3.201 }, 1.0974 },
	{ "Screen", { 34761.4, 48.16, 27789.2 }, { 0.48, 9.6, 3.201 }, 1.285 },
	{ "Screen", { 34752.2, 48.16, 27787.6 }, { 0.48, 9.6, 3.128 }, 1.8544 },
	{ "Screen", { 34749.2, 48.16, 27788.3 }, { 0.48, 9.6, 3.128 }, 2.0377 },
	{ "Screen", { 34746.3, 48.16, 27789.4 }, { 0.48, 9.6, 3.128 }, 2.2209 },
	{ "Screen", { 34743.8, 48.16, 27791.1 }, { 0.48, 9.6, 3.128 }, 2.4042 },
	{ "Screen", { 34756.2, 48.16, 27820.9 }, { 0.48, 9.6, 3.201 }, -1.285 },
	{ "Screen", { 34759.2, 48.16, 27820.2 }, { 0.48, 9.6, 3.201 }, -1.0974 },
	{ "Screen", { 34762.1, 48.16, 27819 }, { 0.48, 9.6, 3.201 }, -0.9098 },
	{ "Screen", { 34764.7, 48.16, 27817.2 }, { 0.48, 9.6, 3.201 }, -0.7221 },
	{ "Screen", { 34740.1, 48.16, 27813.3 }, { 0.48, 9.6, 3.128 }, -2.4042 },
	{ "Screen", { 34741.9, 48.16, 27815.7 }, { 0.48, 9.6, 3.128 }, -2.2209 },
	{ "Screen", { 34744.2, 48.16, 27817.7 }, { 0.48, 9.6, 3.128 }, -2.0377 },
	{ "Screen", { 34746.9, 48.16, 27819.3 }, { 0.48, 9.6, 3.128 }, -1.8544 },
	{ "Sofa", { 34765.3, 44.02, 27795.5 }, { 2.52, 1.32, 3.333 }, 0.829 },
	{ "SofaBack", { 34766.3, 45.3, 27794.7 }, { 0.84, 1.23, 3.632 }, 0.829 },
	{ "Sofa", { 34763.1, 44.02, 27793.2 }, { 2.52, 1.32, 3.333 }, 1.0559 },
	{ "SofaBack", { 34763.9, 45.3, 27792.2 }, { 0.84, 1.23, 3.632 }, 1.0559 },
	{ "Sofa", { 34760.3, 44.02, 27791.5 }, { 2.52, 1.32, 3.333 }, 1.2828 },
	{ "SofaBack", { 34760.9, 45.3, 27790.3 }, { 0.84, 1.23, 3.632 }, 1.2828 },
	{ "Sofa", { 34752.4, 44.02, 27790.2 }, { 2.52, 1.32, 3.333 }, 1.8588 },
	{ "SofaBack", { 34752.3, 45.3, 27788.9 }, { 0.84, 1.23, 3.632 }, 1.8588 },
	{ "Sofa", { 34749.3, 44.02, 27790.9 }, { 2.52, 1.32, 3.333 }, 2.0857 },
	{ "SofaBack", { 34748.8, 45.3, 27789.7 }, { 0.84, 1.23, 3.632 }, 2.0857 },
	{ "Sofa", { 34746.4, 44.02, 27792.4 }, { 2.52, 1.32, 3.333 }, 2.3126 },
	{ "SofaBack", { 34745.7, 45.3, 27791.3 }, { 0.84, 1.23, 3.632 }, 2.3126 },
	{ "Sofa", { 34755.9, 44.02, 27818.3 }, { 2.52, 1.32, 3.333 }, -1.2828 },
	{ "SofaBack", { 34756, 45.3, 27819.6 }, { 0.84, 1.23, 3.632 }, -1.2828 },
	{ "Sofa", { 34759, 44.02, 27817.5 }, { 2.52, 1.32, 3.333 }, -1.0559 },
	{ "SofaBack", { 34759.4, 45.3, 27818.8 }, { 0.84, 1.23, 3.632 }, -1.0559 },
	{ "Sofa", { 34761.8, 44.02, 27816.1 }, { 2.52, 1.32, 3.333 }, -0.829 },
	{ "SofaBack", { 34762.6, 45.3, 27817.2 }, { 0.84, 1.23, 3.632 }, -0.829 },
	{ "Sofa", { 34743, 44.02, 27813 }, { 2.52, 1.32, 3.333 }, -2.3126 },
	{ "SofaBack", { 34741.9, 45.3, 27813.8 }, { 0.84, 1.23, 3.632 }, -2.3126 },
	{ "Sofa", { 34745.2, 44.02, 27815.2 }, { 2.52, 1.32, 3.333 }, -2.0857 },
	{ "SofaBack", { 34744.4, 45.3, 27816.3 }, { 0.84, 1.23, 3.632 }, -2.0857 },
	{ "Sofa", { 34747.9, 44.02, 27817 }, { 2.52, 1.32, 3.333 }, -1.8588 },
	{ "SofaBack", { 34747.4, 45.3, 27818.2 }, { 0.84, 1.23, 3.632 }, -1.8588 },
	{ "Table", { 34743.7, 44.14, 27796.6 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Table", { 34748.8, 44.14, 27795 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Table", { 34757.2, 44.14, 27794.7 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Table", { 34762.2, 44.14, 27797.2 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Chair", { 34761.9, 44.04, 27799.7 }, { 1.8, 1.35, 1.8 }, 0.6981 },
	{ "Chair", { 34758.9, 44.04, 27796.5 }, { 1.8, 1.35, 1.8 }, 1.1868 },
	{ "Chair", { 34751.3, 44.04, 27795.7 }, { 1.8, 1.35, 1.8 }, 2.0595 },
	{ "Chair", { 34745.8, 44.04, 27799.2 }, { 1.8, 1.35, 1.8 }, 2.7576 },
	{ "Planter", { 34771.3, 45.61, 27789.5 }, { 1.5, 4.5, 1.5 }, 0 },
	{ "Table", { 34741.7, 44.14, 27808.1 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Table", { 34746.1, 44.14, 27811.3 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Table", { 34753.9, 44.14, 27814.2 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Table", { 34759.5, 44.14, 27813.5 }, { 2.16, 1.56, 2.16 }, 0 },
	{ "Chair", { 34760, 44.04, 27811.1 }, { 1.8, 1.35, 1.8 }, -0.6981 },
	{ "Chair", { 34756.1, 44.04, 27813.1 }, { 1.8, 1.35, 1.8 }, -1.1868 },
	{ "Chair", { 34748.6, 44.04, 27811.4 }, { 1.8, 1.35, 1.8 }, -2.0595 },
	{ "Chair", { 34744.6, 44.04, 27806.3 }, { 1.8, 1.35, 1.8 }, -2.7576 },
	{ "Planter", { 34765.6, 45.61, 27823.8 }, { 1.5, 4.5, 1.5 }, 0 },
	{ "FlowerTable", { 34752.9, 44.78, 27804 }, { 3.75, 2.85, 3.3 }, 0 },
	{ "Ropes", { 34784.4, 44.78, 27802.8 }, { 0.24, 2.85, 9.6 }, 0 },
	{ "Ropes", { 34785.6, 44.78, 27803 }, { 2.25, 2.85, 0.24 }, 0 },
	{ "StairFoot", { 34743.4, 49.81, 27844.3 }, { 7.2, 12.9, 0.75 }, 0 },
	{ "Stair", { 34745.1, 49.81, 27850.5 }, { 7.2, 12.9, 10.8 }, 0 },
	{ "Stair", { 34745.1, 49.81, 27850.5 }, { 13.2, 12.9, 6 }, 0 },
	{ "Ceiling", { 34788.7, 55.89, 27810 }, { 10.8, 1.35, 81 }, 0 },
}
local SPOT = {
	outside = { 34708.5, 43.36, 27796.6 },
	door = { 34713.6, 43.36, 27797.5 },
	valet = { 34713.2, 43.36, 27810.2 },
	trolley = { 34772.3, 43.36, 27835.6 },
	queue = { 34783.5, 43.36, 27815.8 },
	guest = { 34782.9, 43.36, 27801.2 },
	worker = { 34791.4, 43.36, 27810.5 },
	sofa = { 34748.6, 43.36, 27798.6 },
	stairfoot = { 34737.1, 43.36, 27842.2 },
	northdoor = { 34787.2, 43.36, 27773.6 },
}
local LAMP = { { 34754.1, 60.16, 27804.2 }, { 34785.2, 53.26, 27809.4 }, { 34771.2, 54.16, 27834.5 }, { 34730.8, 54.76, 27785.1 } }
local INTO = Vector3.new(0.986276, 0, 0.165104) -- from the street door into the house
local MID, HALF = Vector3.new(34751.2, 56.56, 27810.7), Vector3.new(43.5, 14.4, 48.3)
local SIGN = { garbo = { 34772.3, 49.81, 27847.2 }, melia = { 34788.5, 45.94, 27800.3 } }
-- old meshes of Myanmar Centre that reach into the hall: kind, size, middle (after Stretch35) -> what is left (n), or gone
local CUT = {
	{ k = "BKG", s = { 0.4, 17, 27 }, c = { 34762.4, 51.86, 27792.2 } },
	{ k = "BOR", s = { 91.45, 9.311, 90.96 }, c = { 34736.6, 49.55, 27778.8 }, n = "CTM_BOR_0", nc = { 34736.6, 49.55, 27778.8 }, ns = { 91.45, 9.311, 90.96 } },
	{ k = "BRD", s = { 6.7, 5.3, 14.15 }, c = { 34747.9, 49.9, 27833.7 } },
	{ k = "BTP", s = { 122.284, 17, 126.625 }, c = { 34739.3, 51.86, 27789.5 }, n = "CTM_BTP_1", nc = { 34739.3, 50.078, 27789.5 }, ns = { 122.284, 13.436, 126.625 } },
	{ k = "CRG", s = { 17.432, 16.142, 16.514 }, c = { 34719.1, 65.71, 27802.2 } },
	{ k = "CRY", s = { 9.304, 15, 10.034 }, c = { 34716.3, 70.48, 27792.2 } },
	{ k = "CUS", s = { 52.251, 3.771, 111.498 }, c = { 34713.7, 45.25, 27817.3 }, n = "CTM_CUS_2", nc = { 34705.6, 44.896, 27854.4 }, ns = { 36.18, 3.064, 37.223 } },
	{ k = "FAB", s = { 65.071, 2.84, 76.398 }, c = { 34737.5, 44.845, 27780.5 }, n = "CTM_FAB_3", nc = { 34737.2, 44.845, 27778.5 }, ns = { 64.571, 2.84, 72.452 } },
	{ k = "GLC", s = { 49.76, 6.83, 68.125 }, c = { 34741, 49.49, 27771.2 }, n = "CTM_GLC_4", nc = { 34729.2, 51.605, 27737.6 }, ns = { 2.725, 2.6, 0.965 } },
	{ k = "GRA", s = { 22.627, 14.34, 33.261 }, c = { 34739.1, 50.59, 27753.3 }, n = "CTM_GRA_5", nc = { 34731.7, 45.02, 27737.4 }, ns = { 7.757, 3.2, 1.461 } },
	{ k = "GST", s = { 33.424, 39, 39.348 }, c = { 34742.8, 62.86, 27791.9 } },
	{ k = "LEF", s = { 45.6, 3.16, 38.5 }, c = { 34736.3, 48.59, 27791.9 } },
	{ k = "LQG", s = { 50.53, 6.58, 22.4 }, c = { 34703.4, 50.56, 27835.5 }, n = "CTM_LQG_6", nc = { 34692, 50.56, 27835.5 }, ns = { 27.738, 6.576, 22.405 } },
	{ k = "LQR", s = { 40.9, 4.83, 0 }, c = { 34699.9, 51.55, 27824.3 }, n = "CTM_LQR_7", nc = { 34680.6, 50.43, 27824.3 }, ns = { 2.2, 2.593, 0 } },
	{ k = "LT2", s = { 114.39, 29.957, 101.73 }, c = { 34737.4, 58.89, 27786.7 }, n = "CTM_LT2_8", nc = { 34737.4, 58.523, 27786 }, ns = { 114.39, 29.223, 100.16 } },
	{ k = "LWM", s = { 93.917, 16.618, 83.05 }, c = { 34745.7, 63.97, 27782.6 }, n = "CTM_LWM_9", nc = { 34745.7, 59.091, 27780.7 }, ns = { 93.917, 6.86, 79.297 } },
	{ k = "MBL", s = { 124.904, 13.14, 106.586 }, c = { 34736.1, 49.99, 27784.4 }, n = "CTM_MBL_10", nc = { 34736.1, 49.99, 27784.4 }, ns = { 124.904, 13.14, 106.586 } },
	{ k = "MBM", s = { 66.422, 14.143, 40.165 }, c = { 34769.8, 50.43, 27740.2 }, n = "CTM_MBM_11", nc = { 34769.8, 50.43, 27740.2 }, ns = { 66.422, 14.143, 40.165 } },
	{ k = "MCO", s = { 67.788, 0, 40.218 }, c = { 34770.4, 57.5, 27740.2 }, n = "CTM_MCO_12", nc = { 34770.4, 57.5, 27740.2 }, ns = { 67.788, 0, 40.218 } },
	{ k = "MDK", s = { 116.234, 17, 102.725 }, c = { 34734.5, 51.86, 27772.7 }, n = "CTM_MDK_13", nc = { 34734.5, 51.86, 27772.7 }, ns = { 116.234, 17, 102.725 } },
	{ k = "MFL", s = { 67.788, 0, 40.218 }, c = { 34770.4, 43.42, 27740.2 }, n = "CTM_MFL_14", nc = { 34770.4, 43.42, 27740.2 }, ns = { 67.788, 0, 40.218 } },
	{ k = "MIX", s = { 124.904, 31.24, 106.575 }, c = { 34736.1, 59.04, 27784.4 }, n = "CTM_MIX_15", nc = { 34736.1, 59.04, 27784.4 }, ns = { 124.904, 31.24, 106.575 } },
	{ k = "MIX", s = { 91.048, 27.44, 101.044 }, c = { 34729, 57.14, 27787.2 }, n = "CTM_MIX_16", nc = { 34729, 57.14, 27784.8 }, ns = { 91.048, 27.44, 96.281 } },
	{ k = "MIX", s = { 109.314, 27.44, 106.443 }, c = { 34738.1, 57.14, 27784.3 }, n = "CTM_MIX_17", nc = { 34738.1, 57.14, 27781.9 }, ns = { 109.314, 27.44, 101.591 } },
	{ k = "MIX", s = { 31.29, 10.29, 104.883 }, c = { 34775.6, 48.56, 27783.5 }, n = "CTM_MIX_18", nc = { 34782.6, 48.385, 27748.2 }, ns = { 17.28, 9.94, 34.279 } },
	{ k = "OAK", s = { 124.904, 30.863, 106.586 }, c = { 34736.1, 58.83, 27784.4 }, n = "CTM_OAK_19", nc = { 34736.1, 55.883, 27784.4 }, ns = { 124.904, 24.957, 106.586 } },
	{ k = "OAK", s = { 63.876, 8.486, 90.915 }, c = { 34719.6, 47.6, 27811.4 }, n = "CTM_OAK_20", nc = { 34706.2, 45.538, 27843.9 }, ns = { 37.109, 4.361, 25.918 } },
	{ k = "OCH", s = { 9.3, 2.593, 2.3 }, c = { 34738.6, 45.13, 27800.2 } },
	{ k = "ORC", s = { 45.76, 2.01, 38.3 }, c = { 34736.3, 49.13, 27791.9 } },
	{ k = "PLM", s = { 18, 10.61, 20 }, c = { 34743.6, 48.66, 27834.1 } },
	{ k = "RUG", s = { 12.498, 0, 16 }, c = { 34717.3, 43.48, 27792.2 } },
	{ k = "SAG", s = { 32.14, 2.59, 26.95 }, c = { 34708.8, 45.13, 27843.5 }, n = "CTM_SAG_21", nc = { 34708.8, 45.13, 27844 }, ns = { 32.141, 2.593, 25.95 } },
	{ k = "SBK", s = { 15.864, 10.607, 39.3 }, c = { 34716.8, 48.66, 27792.2 } },
	{ k = "SFR", s = { 12, 3.064, 62.5 }, c = { 34715.6, 44.89, 27792.2 } },
	{ k = "SGD", s = { 15.621, 10.018, 39.58 }, c = { 34716.7, 48.66, 27792.2 } },
	{ k = "TEK", s = { 136.346, 39, 154.798 }, c = { 34736.2, 62.86, 27797.5 }, n = "CTM_TEK_22", nc = { 34736.2, 62.86, 27797.5 }, ns = { 136.346, 39, 154.798 } },
	{ k = "TKC", s = { 9, 0, 63 }, c = { 34758.1, 60.36, 27792.2 }, n = "CTM_TKC_23", nc = { 34758.1, 60.36, 27762 }, ns = { 9, 0, 2.683 } },
	{ k = "TRZ", s = { 66.56, 0, 54.79 }, c = { 34701.3, 43.42, 27851.5 }, n = "CTM_TRZ_24", nc = { 34701.3, 43.42, 27851.5 }, ns = { 66.558, 0, 54.791 } },
	{ k = "TUB", s = { 43.089, 2.593, 103.28 }, c = { 34720.5, 45.19, 27820.6 }, n = "CTM_TUB_25", nc = { 34710.9, 45.691, 27866.5 }, ns = { 23.91, 1.591, 11.334 } },
	{ k = "TVL", s = { 35.03, 3.06, 59.63 }, c = { 34756.7, 49.41, 27767.6 }, n = "CTM_TVL_26", nc = { 34756.7, 49.41, 27745.8 }, ns = { 35.03, 3.06, 15.93 } },
	{ k = "WAL", s = { 60.78, 2.65, 111.45 }, c = { 34768.4, 44.69, 27785 }, n = "CTM_WAL_27", nc = { 34776.4, 44.69, 27741.7 }, ns = { 44.734, 2.652, 24.8 } },
	{ k = "WLN", s = { 0, 11.02, 28.2 }, c = { 34774.5, 49.67, 27812.2 } },
	{ k = "WTL", s = { 18, 0, 20 }, c = { 34743.6, 43.42, 27834.1 } },
}
local POLY = { { 34717.3, 27755.8 }, { 34802.1, 27770 }, { 34788.4, 27851.7 }, { 34757.4, 27846.5 }, { 34755, 27860.7 }, { 34723.9, 27855.5 }, { 34726.3, 27841.2 }, { 34703.7, 27837.5 } }
-- how each material looks: tex = picture times the baked corner colours; sa = PBR picture; alpha = see-through
local LOOK = {
	OK = { tex = "oak", shine = 0.05 }, KT = { tex = "kit" }, FL = { sa = "marble", rough = "marble_r" }, LG = { sa = "light", alpha = true, rough = "marble_r" },
	SC = { sa = "screen", alpha = true }, PL = { sa = "plants", alpha = true }, RD = { sa = "rods", alpha = true, glow = 0.8 },
	NE = { neon = C(255, 236, 205) }, GL = { glass = true },
}
local function map() return workspace:FindFirstChild("Yangon1to1") or workspace:FindFirstChild("Yangon") end
local function marks() return map() and map():FindFirstChild("Landmarks") end
local function home() return map() and (map():FindFirstChild("Interiors") or marks()) end
local function hall() return home() and home():FindFirstChild(NAME) end
local function store()
	local s = SS:FindFirstChild(OLD)
	if not s then
		s = Instance.new("Folder")
		s.Name, s.Parent = OLD, SS
	end
	return s
end
local function away(d)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = "Home35", d.Parent, d
	d.Parent = store()
end
local FRAME = CFrame.fromMatrix(MID, INTO, Vector3.yAxis)
local function py() return 0 end
-- (the cutting of blocks: from swarm35/transition/build/placer_template.luau, tested there against shapely)
-- ---------- a polygon against a turned box, in the box's own ground plan
local function plan(cf, size) -- half sizes in the ground plan: which local axes lie flat
	local u = cf.UpVector.Y
	if math.abs(u) > 0.9 then return cf.RightVector, -cf.LookVector, size.X / 2, size.Z / 2, size.Y / 2 end
	if math.abs(cf.RightVector.Y) > 0.9 then return cf.UpVector, -cf.LookVector, size.Y / 2, size.Z / 2, size.X / 2 end
	if math.abs(cf.LookVector.Y) > 0.9 then return cf.RightVector, cf.UpVector, size.X / 2, size.Y / 2, size.Z / 2 end
	return nil
end
local function inside(x, z, p)
	local c, j = false, #p
	for i = 1, #p do
		local a, b = p[i], p[j]
		if (a[2] > z) ~= (b[2] > z) and x < (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2]) + a[1] then c = not c end
		j = i
	end
	return c
end
-- 0 = apart, 1 = crosses, 2 = the box lies wholly in the polygon
local function rel(cx, cz, ax, az, bx, bz, ha, hb, p)
	local j = #p
	for i = 1, #p do
		local x0, z0, x1, z1 = p[j][1] - cx, p[j][2] - cz, p[i][1] - cx, p[i][2] - cz
		local u0, v0, u1, v1 = x0 * ax + z0 * az, x0 * bx + z0 * bz, x1 * ax + z1 * az, x1 * bx + z1 * bz
		local t0, t1, ok = 0, 1, true
		for _, q in { { u0, u1 - u0, ha }, { v0, v1 - v0, hb } } do
			if math.abs(q[2]) < 1e-6 then
				if math.abs(q[1]) >= q[3] then ok = false end
			else
				local a, b = (-q[3] - q[1]) / q[2], (q[3] - q[1]) / q[2]
				t0, t1 = math.max(t0, math.min(a, b)), math.min(t1, math.max(a, b))
			end
		end
		if ok and t1 - t0 > 1e-4 then return 1 end
		j = i
	end
	return if inside(cx, cz, p) then 2 else 0
end
-- a volume: poly, lo, hi; lo / hi over the site's sloping plane when rl / rh, else world heights
local function span(v, x, z) return v.lo + (if v.rl then py(x, z) else 0), v.hi + (if v.rh then py(x, z) else 0) end
local function touches(p, v)
	local a, b, ha, hb, hy = plan(p.CFrame, p.Size)
	if not a then return 0 end
	local q = p.Position
	local lo, hi = span(v, q.X, q.Z)
	local tilt = math.abs(p.CFrame.UpVector.X) * ha + math.abs(p.CFrame.UpVector.Z) * hb
	if q.Y + hy + math.min(tilt, 3) < lo + 0.05 or q.Y - hy - math.min(tilt, 3) > hi - 0.05 then return 0 end
	return rel(q.X, q.Z, a.X, a.Z, b.X, b.Z, ha, hb, v.poly)
end
local STEP = 2.6 -- the finest piece along a slanted edge
local function carve(p, v) -- an upright or lying block loses the volume; the pieces look like it
	local out, home = {}, p.Parent
	local function piece(x0, x1, y0, y1, z0, z1)
		if x1 - x0 < 0.05 or y1 - y0 < 0.05 or z1 - z0 < 0.05 then return end
		table.insert(out, { x0, x1, y0, y1, z0, z1 })
	end
	local up = p.CFrame.UpVector.Y > 0 and 1 or -1
	local h = p.Size.Y / 2
	local function go(x0, x1, z0, z1)
		local c = p.CFrame * V((x0 + x1) / 2, 0, (z0 + z1) / 2)
		local a, b = p.CFrame.RightVector, -p.CFrame.LookVector
		local r = rel(c.X, c.Z, a.X, a.Z, b.X, b.Z, (x1 - x0) / 2, (z1 - z0) / 2, v.poly)
		if r == 0 then piece(x0, x1, -h, h, z0, z1) return end
		local lo, hi = span(v, c.X, c.Z)
		local whole = lo <= c.Y - h - 1 and hi >= c.Y + h + 1
		local wide, deep = x1 - x0, z1 - z0
		if r == 2 and (whole or math.max(wide, deep) < 30) or math.max(wide, deep) <= STEP then
			if r == 1 and not inside(c.X, c.Z, v.poly) then piece(x0, x1, -h, h, z0, z1) return end
			local l0, l1 = (lo - c.Y) * up, (hi - c.Y) * up
			if l0 > l1 then l0, l1 = l1, l0 end
			piece(x0, x1, -h, math.min(h, l0), z0, z1)
			piece(x0, x1, math.max(-h, l1), h, z0, z1)
			return
		end
		if wide >= deep then local m = (x0 + x1) / 2 go(x0, m, z0, z1) go(m, x1, z0, z1)
		else local m = (z0 + z1) / 2 go(x0, x1, z0, m) go(x0, x1, m, z1) end
	end
	go(-p.Size.X / 2, p.Size.X / 2, -p.Size.Z / 2, p.Size.Z / 2)
	-- neighbours become one again: fewer parts
	local again = true
	while again do
		again = false
		for _, ax in { { 1, 2, 3, 4, 5, 6 }, { 5, 6, 3, 4, 1, 2 } } do
			local ix = {}
			for _, q in out do ix[string.format("%.2f %.2f %.2f %.2f %.2f", q[ax[1]], q[ax[3]], q[ax[4]], q[ax[5]], q[ax[6]])] = q end
			local dead = {}
			for _, q in out do
				if dead[q] then continue end
				local n = ix[string.format("%.2f %.2f %.2f %.2f %.2f", q[ax[2]], q[ax[3]], q[ax[4]], q[ax[5]], q[ax[6]])]
				if n and not dead[n] and n ~= q then q[ax[2]], dead[n], again = n[ax[2]], true, true end
			end
			local l = {}
			for _, q in out do if not dead[q] then table.insert(l, q) end end
			out = l
		end
	end
	for _, q in out do
		local c = p:Clone()
		c.Size = V(q[2] - q[1], q[4] - q[3], q[6] - q[5])
		c.CFrame = p.CFrame * CFrame.new((q[1] + q[2]) / 2, (q[3] + q[4]) / 2, (q[5] + q[6]) / 2)
		c:SetAttribute(MARK, true)
		c.Parent = home
	end
	away(p)
	return #out
end
local function missing()
	local out = {}
	for k, v in IDS do if v == 0 then table.insert(out, "id " .. k) end end
	if not marks() then table.insert(out, "the map") return out end
	if not marks():FindFirstChild("MyanmarCentre") then table.insert(out, "MyanmarCentre") end
	if not marks():FindFirstChild("Stretch35") then table.insert(out, "Stretch35 (its go() comes first)") end
	return out
end
local function findCut(e)
	for _, d in marks().MyanmarCentre:GetDescendants() do
		if d:IsA("MeshPart") and not d:GetAttribute(MARK) and d.Name:match("^%w+") == e.k and (d.Size - V(e.s[1], e.s[2], e.s[3])).Magnitude < 0.6 and (d.Position - V(e.c[1], e.c[2], e.c[3])).Magnitude < 1.5 then
			return d
		end
	end
	return nil
end
-- everything of the old building in the hall's volume: blocks to cut, small things that go whole, the rest by name
local function volume(p) -- the unseen floor slab may stay under ours, a visible one may not
	return { poly = POLY, lo = p.Transparency < 1 and 42.6 or 43.5, hi = 71.5 }
end
local function found()
	local block, whole, rest, op = {}, {}, {}, OverlapParams.new()
	op.MaxParts = 0
	for _, p in workspace:GetPartBoundsInBox(FRAME, HALF * 2, op) do
		if p:IsA("Terrain") or not p:IsDescendantOf(marks().MyanmarCentre) or (hall() and p:IsDescendantOf(hall())) then continue end
		if p:IsA("MeshPart") and p:GetAttribute(MARK) then continue end
		local r = touches(p, volume(p))
		if r == 0 then continue end
		if r == 2 and p.Size.Magnitude < 60 or p.Size.Magnitude < 7 then
			table.insert(whole, p)
		elseif p:IsA("Part") and p.Shape == Enum.PartType.Block and math.abs(p.CFrame.UpVector.Y) > 0.95 then
			table.insert(block, p)
		else
			table.insert(rest, p) -- CEL, GLS, MUW, RAL are only here by their box: no triangle of theirs is in the hall
		end
	end
	return block, whole, rest
end
local function names(t)
	local n, out = {}, {}
	for _, p in t do
		local k = (p:IsA("MeshPart") and "mesh " or "") .. p.Name .. (p.Transparency >= 1 and " (box)" or "")
		n[k] = (n[k] or 0) + 1
	end
	for k, v in n do table.insert(out, k .. " x" .. v) end
	table.sort(out)
	return table.concat(out, ", ")
end
function M.look()
	local miss = missing()
	if not marks() then return "no map" end
	local o = { "missing: " .. (#miss == 0 and "nothing" or table.concat(miss, ", ")) }
	for _, e in CUT do
		if not findCut(e) then table.insert(o, ("old mesh not there: %s %.0f %.0f %.0f at %.0f %.0f %.0f"):format(e.k, e.s[1], e.s[2], e.s[3], e.c[1], e.c[2], e.c[3])) end
	end
	local block, whole, rest = found()
	table.insert(o, ("%d blocks to cut: %s"):format(#block, names(block)))
	table.insert(o, ("%d go whole: %s"):format(#whole, names(whole)))
	table.insert(o, ("%d stay or are in the cut list: %s"):format(#rest, names(rest)))
	return table.concat(o, "\n")
end

local function dress(d, name)
	local e, k = MESH[name], name:sub(5, 6)
	local l = LOOK[k]
	for _, x in d:GetChildren() do x:Destroy() end
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = name, true, false, false, false, false
	d.CollisionFidelity, d.RenderFidelity, d.DoubleSided = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise, false
	d.Size, d.CFrame = V(math.max(e[2][1], 0.05), math.max(e[2][2], 0.05), math.max(e[2][3], 0.05)), CFrame.new(e[1][1], e[1][2], e[1][3])
	d.Material, d.Color, d.TextureID = Enum.Material.SmoothPlastic, C(255, 255, 255), ""
	if l.tex then
		d.TextureID = "rbxassetid://" .. IDS[l.tex]
		d.Reflectance = l.shine or 0
	elseif l.sa then
		local s, t = Instance.new("SurfaceAppearance"), TINT[name:sub(4, 6)]
		s.ColorMap = "rbxassetid://" .. IDS[l.sa]
		if l.rough then s.RoughnessMap = "rbxassetid://" .. IDS[l.rough] end
		if l.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
		if t then s.Color = C(t[1], t[2], t[3]) end
		if l.glow then s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. IDS[l.sa]), l.glow end
		s.Parent = d
	elseif l.neon then
		d.Material, d.Color = Enum.Material.Neon, l.neon
	elseif l.glass then
		d.Transparency, d.Color = 0.9, C(190, 205, 208)
	end
end
local function word(parent, name, at, look, size, text, font, color)
	local p, g, t = Instance.new("Part"), Instance.new("SurfaceGui"), Instance.new("TextLabel")
	p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = name, true, false, false, false, false, 1
	p.Size, p.CFrame = V(size.X, size.Y, 0.05), CFrame.lookAt(at, at + look)
	g.Face, g.LightInfluence, g.SizingMode, g.PixelsPerStud, g.Parent = Enum.NormalId.Front, 0.3, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, p
	t.Size, t.BackgroundTransparency, t.Text, t.TextScaled, t.Font, t.TextColor3, t.Parent = UDim2.fromScale(1, 1), 1, text, true, font, color, g
	p.Parent = parent
end

local DN = V(0.98655, 0, 0.16347) -- from the drop-off into the house (swarm35/transition)
function M.go()
	local miss = missing()
	if #miss > 0 then return "nothing changed, missing: " .. table.concat(miss, ", ") end
	M.undo()
	local a, b, new = IS:LoadAsset(IDS.hall), IS:LoadAsset(IDS.cut), {}
	for _, d in a:GetDescendants() do
		local k = d:IsA("MeshPart") and d.Name:match("^MH_[%u_]+")
		if k and MESH[k] then new[k] = d end
	end
	for k in MESH do if not new[k] then return "nothing changed, not in the model: " .. k end end
	for _, e in CUT do if e.n and not b:FindFirstChild(e.n, true) then return "nothing changed, not in the cut model: " .. e.n end end
	local o = {}
	for _, e in CUT do
		local hit = findCut(e)
		if not hit then
			table.insert(o, ("not there: %s at %.0f %.0f %.0f"):format(e.k, e.c[1], e.c[2], e.c[3]))
			continue
		end
		if e.n then
			local r = hit:Clone()
			r:ApplyMesh(b:FindFirstChild(e.n, true))
			r.CollisionFidelity = Enum.CollisionFidelity.Box
			r.Size, r.CFrame = V(e.ns[1], e.ns[2], e.ns[3]), CFrame.new(e.nc[1], e.nc[2], e.nc[3])
			r:SetAttribute(MARK, true)
			r.Parent = hit.Parent
		end
		away(hit)
	end
	b:Destroy()
	local block, whole = found()
	local pieces = 0
	for _, p in whole do away(p) end
	for _, p in block do pieces = pieces + carve(p, volume(p)) end
	local top, near, walls = Instance.new("Model"), Instance.new("Model"), Instance.new("Model")
	top.Name, near.Name, walls.Name = NAME, "Rooms", "Walls"
	near:SetAttribute("Center", MID)
	near:SetAttribute("Range", RANGE)
	near:SetAttribute("NoScale", true)
	for k, d in new do
		dress(d, k)
		d.Parent = near
	end
	a:Destroy()
	for i, q in LAMP do
		local p, l = Instance.new("Part"), Instance.new("PointLight")
		p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = "Lamp", true, false, false, false, false, 1
		p.Size, p.Position = V(0.2, 0.2, 0.2), V(q[1], q[2], q[3])
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = 60, i == 1 and 0.9 or 0.55, C(255, 222, 184), false, p
		l:SetAttribute("Full", l.Brightness)
		CS:AddTag(l, "LODLight")
		p.Parent = near
	end
	local north = -FRAME.ZVector -- along the front, to the mall
	word(near, "Sign", V(SIGN.garbo[1], SIGN.garbo[2], SIGN.garbo[3]), north, Vector2.new(3.6, 1.3), "garbo", Enum.Font.Garamond, C(255, 240, 215))
	word(near, "DeskName", V(SIGN.melia[1], SIGN.melia[2], SIGN.melia[3]), -INTO, Vector2.new(2.4, 0.5), "MELIÁ", Enum.Font.Garamond, C(70, 66, 62))
	for _, q in BOX do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = q[1], true, false, false, 1
		-- turned from `into the house` towards north (v)
		local x = INTO * math.cos(q[4]) + north * math.sin(q[4])
		p.Size, p.CFrame = V(q[3][1], q[3][2], q[3][3]), CFrame.fromMatrix(V(q[2][1], q[2][2], q[2][3]), x, Vector3.yAxis)
		p.Parent = walls
	end
	-- from the drop-off (42.66) to its kerb (43.32, lobby level): one granite step before the door, a ramp for trolleys at the south end
	for _, q in { { "EntryStep", "Part", 27797, 0.75, 42.69, V(1.5, 0.6, 14.8) }, { "EntryRamp", "WedgePart", 27808.6, 2.75, 42.99, V(5, 0.66, 5.5) } } do
		local p = Instance.new(q[2])
		local out = 6.4 + q[4]
		local z = q[3]
		local x = 34711 - 0.1657 * (z - 27797)
		local at = V(x - DN.X * out, q[5], z - DN.Z * out)
		p.Name, p.Anchored, p.CanTouch, p.CastShadow = q[1], true, false, false
		p.Material, p.MaterialVariant, p.Color = Enum.Material.Granite, "YgnGranitePolished", C(128, 123, 116)
		p.Size = q[6]
		p.CFrame = q[2] == "Part" and CFrame.fromMatrix(at, DN, Vector3.yAxis) or CFrame.fromMatrix(at, Vector3.yAxis:Cross(DN), Vector3.yAxis)
		p.Parent = walls
	end
	near.Parent, walls.Parent = top, top
	top:SetAttribute("LitRoom", HALF * 2) -- client/DayCycle: shop light at every hour
	top:SetAttribute("LitAt", FRAME)
	top.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	top.WorldPivot = CFrame.new(MID)
	CS:AddTag(near, "LOD")
	top.Parent = home()
	return ("%s in, %d old meshes cut, %d blocks cut into %d pieces, %d old things parked. %s Now M.check()"):format(NAME, #CUT - #o, #block, pieces, #whole, table.concat(o, "; "))
end
function M.light(k)
	for _, l in hall():GetDescendants() do
		if l:IsA("PointLight") then l.Brightness = l:GetAttribute("Full") * k end
	end
	return "lamps x " .. k
end
function M.check()
	local top, bad = hall(), {}
	if not top then return "not built" end
	local n, want = 0, 0
	for k in MESH do
		want = want + 1 if top.Rooms:FindFirstChild(k) then n = n + 1 end
	end
	if n ~= want then table.insert(bad, n .. " of " .. want .. " meshes") end
	local op, rp = OverlapParams.new(), RaycastParams.new()
	op.RespectCanCollide, rp.RespectCanCollide = true, true
	local PFS = game:GetService("PathfindingService")
	local from = V(SPOT.door[1], SPOT.door[2] + 1, SPOT.door[3])
	for k, q in SPOT do
		do
			local at = V(q[1], q[2], q[3])
			local hit = workspace:Raycast(at + V(0, 5, 0), V(0, -8, 0), rp)
			if not hit or math.abs(hit.Position.Y - at.Y) > 0.2 then table.insert(bad, k .. ": floor at " .. (hit and ("%.2f"):format(hit.Position.Y) or "nothing")) end
			local p = workspace:GetPartBoundsInBox(CFrame.new(at + V(0, 3.1, 0)), V(1.8, 5, 1.8), op)[1]
			if p then table.insert(bad, k .. " is not free: " .. p:GetFullName()) end
			local path = PFS:CreatePath({ AgentRadius = 1, AgentHeight = 5, AgentCanJump = false })
			local ok = pcall(path.ComputeAsync, path, from, at + V(0, 1, 0))
			if not ok or path.Status ~= Enum.PathStatus.Success then table.insert(bad, "no way to " .. k) end
		end
	end
	local block, whole, rest = found()
	if #block + #whole > 0 then table.insert(bad, "still in the hall: " .. names(block) .. " / " .. names(whole)) end
	for _, p in rest do if p.CanCollide then table.insert(bad, "solid old mesh reaches in: " .. p:GetFullName()) end end
	return #bad == 0 and "FINE" or "WRONG:\n" .. table.concat(bad, "\n")
end
function M.undo()
	local n, top, old = 0, hall(), SS:FindFirstChild(OLD)
	if top then top:Destroy() end
	if marks() and marks():FindFirstChild("MyanmarCentre") then
		for _, d in marks().MyanmarCentre:GetDescendants() do if d:GetAttribute(MARK) then d:Destroy() end end
	end
	if old then
		for _, d in old:GetChildren() do
			local h = d:FindFirstChild("Home35")
			if h and h.Value then
				d.Parent = h.Value
				h:Destroy()
				n = n + 1
			end
		end
		if #old:GetChildren() == 0 then old:Destroy() end
	end
	return n .. " old parts back"
end
return M
