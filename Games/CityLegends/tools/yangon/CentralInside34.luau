--!nocheck
--[[ CentralInside34: the inside of The Central (Kaba Aye Pagoda Road), 1 Jan 2027. ORIGIN Coffee in the round corner (after 21 photos of 2020)
and The Central Sweets beside it (after 10 photos of 2018); what is seen and what is guessed: build/swarm34/central_in/THINK.md.
Made by build/swarm34/central_in/pack34.py: change the numbers there, not here. First fill IDS. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())    -- reads only: what it found, what misses, what stands in the rooms
	print(M.go())      -- builds both rooms, swaps three shell meshes, opens the walls, puts the terrace counter away
	print(M.check())   -- must say FINE
	print(M.sounds())  -- the two room sounds, AFTER somebody listened to them
	print(M.undo())    -- everything back as it was
Nothing old is deleted: it waits in ServerStorage.CentralInside34Old. The bank (CentralBank33) is not touched. ]]
local M = {}
-- model ids (the two .glb files) and picture ids (pics/<name>.png)
local IDS = {
	rooms = 120876849975651, shell = 99968682018157, -- central_in34.glb, central_shell34.glb
	teak = 74888990299569, teak_n = 133289564973558, teak_r = 82708103458373, kit = 73033609061852, kit_n = 114309370293970, kit_r = 128916188118683, kit_m = 104749650427916,
	terrazzo = 84813374125365, terrazzo_r = 106619900974101, stripes = 102167806508311, stripes_r = 82748292740334, leaf = 78962317662635, shade = 82151796170336,
}
local CS, SS, IS, MS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService"), game:GetService("MaterialService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, OLD, RANGE = "CentralInside34", "CentralInside34Old", 170
local ALONG, INTO = V(-0.10561, 0, 0.99441), V(0.99441, 0, 0.10561) -- down the street, into the block
local MESH = {
	C34_AFL = { { 34971.283, 46.1, 25457.499 }, { 42.808, 0, 49.399 } },
	C34_AGW = { { 34972.658, 54.07, 25459.867 }, { 33.037, 7.44, 37.283 } },
	C34_AGZ = { { 34969.184, 52.05, 25457.802 }, { 38.61, 11.96, 48.792 } },
	C34_AKT = { { 34971.283, 51.65, 25457.499 }, { 42.808, 12.6, 49.399 } },
	C34_ALS = { { 34979.042, 52.16, 25459.979 }, { 21.953, 5.38, 11.19 } },
	C34_ASH = { { 34974.855, 46.16, 25452.828 }, { 34.667, 0, 40.122 } },
	C34_ATK = { { 34973.688, 51.367, 25454.836 }, { 32.659, 10.575, 40.802 } },
	C34_BFM = { { 34977.733, 46.1, 25408.547 }, { 44.535, 0, 55.511 } },
	C34_FR = { { 34955.388, 56.015, 25421.421 }, { 7.371, 3.17, 67.36 } },
	C34_BGW = { { 34979.229, 54.16, 25408.178 }, { 38.199, 7.22, 53.619 } },
	C34_BGZ = { { 34973.88, 50.2, 25406.843 }, { 36.859, 8.26, 50.516 } },
	C34_BKT = { { 34976.246, 51.6, 25408.297 }, { 44.895, 12.5, 54.51 } },
	C34_BLF = { { 34975.358, 49.899, 25393.205 }, { 33.101, 2.398, 21.92 } },
	C34_BLS = { { 34985.088, 52.655, 25407.938 }, { 26.475, 6.49, 51.829 } },
	C34_BSH = { { 34976.311, 46.16, 25409.579 }, { 32.13, 0, 50.634 } },
	C34_BWC = { { 34975.511, 51.975, 25408.17 }, { 34.062, 11.75, 54.682 } },
	C34_BWP = { { 34957.147, 56.125, 25419.635 }, { 2.666, 3.45, 25.109 } },
	C34_GLA = { { 35115.466, 166.975, 25153.299 }, { 334.376, 243.25, 710.382 } },
	C34_FAR = { { 34969.181, 52.05, 25431.864 }, { 38.607, 12, 100.664 } },
	C34_STL = { { 35114.801, 65.25, 25274.592 }, { 337.687, 38.4, 423.059 } },
	C34_SGN = { { 35016.338, 55.66, 25280.172 }, { 122.778, 8.48, 431.994 } },
}
-- plain walls: name, middle, size (along the street, up, into the block), material, colour
local PART = {
	{ "ConcreteWall", { 34968.539, 51.885, 25434.044 }, { 0.3, 12.17, 26.4 }, "YgnPaintClean", { 150, 146, 139 } },
	{ "BlackWall", { 34990.821, 51.885, 25456.221 }, { 39.7, 12.17, 0.3 }, "YgnWoodPainted", { 40, 39, 40 } },
	{ "BlackHead", { 34954.427, 56.1, 25444.16 }, { 22.7, 3.4, 0.23 }, "YgnWoodPainted", { 40, 39, 40 } },
	{ "BlackPier", { 34951.689, 51.96, 25456.113 }, { 1.55, 11.68, 3.15 }, "YgnWoodPainted", { 40, 39, 40 } },
	{ "BlackPier", { 34955.468, 50.235, 25433.787 }, { 1.85, 8.23, 0.25 }, "YgnWoodPainted", { 40, 39, 40 } },
	{ "Ceiling", { 34977.733, 57.975, 25408.547 }, { 51.65, 0.25, 39.3 }, "YgnPaintClean", { 255, 255, 252 } },
	{ "NorthWall", { 34980.476, 51.875, 25382.718 }, { 0.3, 12.15, 39.3 }, "YgnPaintClean", { 255, 250, 230 } },
	{ "SouthWall", { 34974.992, 51.875, 25434.352 }, { 0.25, 12.15, 39.3 }, "YgnPaintClean", { 255, 250, 230 } },
	{ "KitchenWall", { 34994.341, 51.925, 25408.878 }, { 0.3, 12.05, 6.4 }, "YgnPaintClean", { 246, 232, 204 } },
	{ "KitchenWall", { 34992.862, 51.925, 25422.8 }, { 0.3, 12.05, 6.4 }, "YgnPaintClean", { 246, 232, 204 } },
	{ "KitchenBack", { 34996.788, 51.885, 25416.605 }, { 39.85, 12.17, 0.3 }, "YgnPaintClean", { 246, 232, 204 } },
	{ "KitchenWall", { 34995.352, 51.925, 25396.516 }, { 0.3, 12.05, 7 }, "YgnPaintClean", { 246, 232, 204 } },
}
-- what the player touches: name, middle, size, own turn
local BOX = {
	{ "Bollard", { 34951.23, 46.53, 25442.684 }, { 0.6, 3.76, 0.6 }, 0 },
	{ "Bar", { 34976.937, 47.685, 25465.567 }, { 1.6, 3.17, 3.5557 }, 2.80428 },
	{ "Bar", { 34973.81, 47.685, 25465.993 }, { 1.6, 3.17, 3.7832 }, 2.98982 },
	{ "Bar", { 34970.627, 47.685, 25465.835 }, { 1.6, 3.17, 3.6214 }, -3.09744 },
	{ "Bar", { 34967.857, 47.685, 25465.059 }, { 1.6, 3.17, 3.1835 }, -2.83105 },
	{ "Bar", { 34965.852, 47.685, 25463.716 }, { 1.6, 3.17, 2.7315 }, -2.44734 },
	{ "Bar", { 34964.775, 47.685, 25461.922 }, { 1.6, 3.17, 2.576 }, -1.9695 },
	{ "Bar", { 34964.667, 47.685, 25459.827 }, { 1.6, 3.17, 2.7351 }, -1.50428 },
	{ "Bar", { 34965.538, 47.685, 25457.697 }, { 1.6, 3.17, 2.9669 }, -1.09284 },
	{ "Bar", { 34967.316, 47.685, 25455.914 }, { 1.6, 3.17, 3.1645 }, -0.70757 },
	{ "Bar", { 34969.816, 47.685, 25454.827 }, { 1.6, 3.17, 3.3799 }, -0.33861 },
	{ "Bar", { 34972.769, 47.685, 25454.649 }, { 1.6, 3.17, 3.6191 }, -0.00683 },
	{ "Bar", { 34975.828, 47.685, 25455.408 }, { 1.6, 3.17, 3.7476 }, 0.27583 },
	{ "Bar", { 34978.581, 47.685, 25456.933 }, { 1.6, 3.17, 3.5981 }, 0.53012 },
	{ "Bar", { 34980.622, 47.685, 25458.886 }, { 1.6, 3.17, 3.1069 }, 0.80905 },
	{ "Bar", { 34981.665, 47.685, 25460.846 }, { 1.6, 3.17, 2.4201 }, 1.20399 },
	{ "Island", { 34973.015, 47.585, 25461.018 }, { 1.6, 2.97, 4.8 }, 0 },
	{ "Stringer", { 34963.137, 47, 25439.454 }, { 2.8, 1.8, 0.6 }, 0 },
	{ "Stringer", { 34969.004, 47, 25440.077 }, { 2.8, 1.8, 0.6 }, 0 },
	{ "Step", { 34966.013, 45.75, 25440.312 }, { 1.1, 1.4, 6.5 }, 0 },
	{ "Step", { 34966.129, 45.95, 25439.218 }, { 1.1, 1.8, 6.5 }, 0 },
	{ "Step", { 34966.435, 46.15, 25436.335 }, { 4.7, 2.2, 6.5 }, 0 },
	{ "Stair", { 34970.152, 47.52, 25436.604 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34971.097, 48.14, 25436.704 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34972.042, 48.76, 25436.804 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34972.987, 49.38, 25436.905 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34973.931, 50, 25437.005 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34974.876, 50.62, 25437.105 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34975.821, 51.24, 25437.206 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34976.765, 51.86, 25437.306 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34977.71, 52.48, 25437.406 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34978.655, 53.1, 25437.507 }, { 4.45, 0.7, 0.95 }, 0 },
	{ "Stair", { 34980.271, 53.05, 25437.678 }, { 4.45, 0.8, 2.3 }, 0 },
	{ "StairEnd", { 34981.605, 51.975, 25437.895 }, { 4.6, 11.75, 0.4 }, 0 },
	{ "Guard", { 34970.628, 48.617, 25438.992 }, { 0.2, 5.0332, 2.4 }, 0 },
	{ "Guard", { 34973.014, 49.4, 25439.246 }, { 0.2, 6.5995, 2.4 }, 0 },
	{ "Guard", { 34975.401, 50.183, 25439.499 }, { 0.2, 8.1658, 2.4 }, 0 },
	{ "Guard", { 34977.738, 50.95, 25439.747 }, { 0.2, 9.6995, 2.3 }, 0 },
	{ "Wall", { 34985.544, 51.975, 25440.576 }, { 0.2, 11.75, 13.4 }, 0 },
	{ "Bench", { 34980.643, 46.735, 25441.514 }, { 2.6, 1.27, 22.55 }, 0 },
	{ "Bench", { 34980.748, 47.675, 25440.52 }, { 0.6, 3.15, 22.55 }, 0 },
	{ "Table", { 34971.174, 47.25, 25443.324 }, { 1.2, 2.3, 1.2 }, 0 },
	{ "Table", { 34975.648, 47.25, 25443.799 }, { 1.2, 2.3, 1.2 }, 0 },
	{ "Table", { 34980.123, 47.25, 25444.275 }, { 1.2, 2.3, 1.2 }, 0 },
	{ "Table", { 34984.598, 47.25, 25444.75 }, { 1.2, 2.3, 1.2 }, 0 },
	{ "Table", { 34989.073, 47.25, 25445.225 }, { 1.2, 2.3, 1.2 }, 0 },
	{ "Store", { 34957.522, 51.975, 25435.991 }, { 5.9, 11.75, 4.9 }, 0 },
	{ "Sacks", { 34961.627, 47.675, 25436.629 }, { 6.3, 3.15, 2.6 }, 0 },
	{ "Column", { 34959.832, 51.975, 25470.579 }, { 2.3, 11.75, 2.3 }, 0 },
	{ "Glass", { 34949.896, 51.6, 25459.03 }, { 0.3, 12.5, 5.4637 }, 1.4587 },
	{ "Glass", { 34950.521, 51.6, 25464.275 }, { 0.3, 12.5, 5.3691 }, 1.23224 },
	{ "Glass", { 34952.29, 51.6, 25469.2 }, { 0.3, 12.5, 5.3629 }, 1.00756 },
	{ "Glass", { 34955.117, 51.6, 25473.598 }, { 0.3, 12.5, 5.361 }, 0.78002 },
	{ "Glass", { 34958.857, 51.6, 25477.253 }, { 0.3, 12.5, 5.364 }, 0.55638 },
	{ "Glass", { 34963.318, 51.6, 25479.985 }, { 0.3, 12.5, 5.3654 }, 0.33076 },
	{ "Glass", { 34968.28, 51.6, 25481.648 }, { 0.3, 12.5, 5.3688 }, 0.10458 },
	{ "Glass", { 34973.486, 51.6, 25482.155 }, { 0.3, 12.5, 5.3591 }, -0.122 },
	{ "Glass", { 34978.675, 51.6, 25481.49 }, { 0.3, 12.5, 5.3697 }, -0.34456 },
	{ "Glass", { 34983.583, 51.6, 25479.683 }, { 0.3, 12.5, 5.3592 }, -0.57271 },
	{ "Glass", { 34987.21, 51.6, 25477.443 }, { 0.3, 12.5, 3.4165 }, -0.79606 },
	{ "Glass", { 34954.969, 49.975, 25436.827 }, { 4.3, 8.75, 0.4 }, 0 },
	{ "Glass", { 34953.435, 49.975, 25451.27 }, { 8.45, 8.75, 0.4 }, 0 },
	{ "Leaf", { 34956.927, 49.35, 25439.458 }, { 0.16, 6.5, 3.85 }, 0 },
	{ "Leaf", { 34956.122, 49.35, 25447.035 }, { 0.16, 6.5, 3.85 }, 0 },
	{ "Shelf", { 34988.308, 47.4, 25471.843 }, { 6.7, 2.6, 1.3 }, 0 },
	{ "Floor", { 34972.892, 45.075, 25447.026 }, { 24.6, 2.05, 37.8 }, 0 },
	{ "Floor", { 34971.367, 45.075, 25466.122 }, { 13.9, 2.05, 35 }, 0 },
	{ "Floor", { 34971.321, 45.075, 25476.023 }, { 6, 2.05, 22 }, 0 },
	{ "Floor", { 34952.896, 45.075, 25459.011 }, { 6, 2.05, 5.3637 }, 1.4587 },
	{ "Floor", { 34953.44, 45.075, 25463.583 }, { 6, 2.05, 5.2691 }, 1.23224 },
	{ "Floor", { 34954.982, 45.075, 25467.875 }, { 6, 2.05, 5.2629 }, 1.00756 },
	{ "Floor", { 34957.44, 45.075, 25471.7 }, { 6, 2.05, 5.261 }, 0.78002 },
	{ "Floor", { 34960.701, 45.075, 25474.887 }, { 6, 2.05, 5.264 }, 0.55638 },
	{ "Floor", { 34964.587, 45.075, 25477.266 }, { 6, 2.05, 5.2654 }, 0.33076 },
	{ "Floor", { 34968.907, 45.075, 25478.714 }, { 6, 2.05, 5.2688 }, 0.10458 },
	{ "Floor", { 34973.437, 45.075, 25479.156 }, { 6, 2.05, 5.2591 }, -0.122 },
	{ "Floor", { 34977.966, 45.075, 25478.575 }, { 6, 2.05, 5.2697 }, -0.34456 },
	{ "Floor", { 34982.233, 45.075, 25477.004 }, { 6, 2.05, 5.2592 }, -0.57271 },
	{ "Floor", { 34985.3, 45.075, 25475.13 }, { 6, 2.05, 3.3165 }, -0.79606 },
	{ "Ceiling", { 34972.94, 58.05, 25446.579 }, { 24.3, 0.4, 37.8 }, 0 },
	{ "Ceiling", { 34972.444, 58.05, 25467.343 }, { 17.1, 0.4, 34.4 }, 0 },
	{ "Wall", { 34974.113, 51.475, 25434.586 }, { 0.4, 12.75, 38 }, 0 },
	{ "Wall", { 34990.79, 51.475, 25456.519 }, { 40.3, 12.75, 0.4 }, 0 },
	{ "Wall", { 34951.592, 51.475, 25456.078 }, { 1.5, 12.75, 3.35 }, 0 },
	{ "Wall", { 34955.366, 49.725, 25433.802 }, { 2, 9.25, 0.55 }, 0 },
	{ "Bollard", { 34954.097, 46.53, 25415.686 }, { 0.6, 3.76, 0.6 }, 0 },
	{ "Counter", { 34991.226, 47.685, 25401.508 }, { 10, 3.17, 2.55 }, 0 },
	{ "Counter", { 34989.748, 47.685, 25415.43 }, { 10, 3.17, 2.55 }, 0 },
	{ "Counter", { 34988.27, 47.685, 25429.351 }, { 10, 3.17, 2.55 }, 0 },
	{ "Front", { 34992.434, 51.975, 25390.373 }, { 12.4, 11.75, 1.1 }, 0 },
	{ "Front", { 34990.512, 51.975, 25408.471 }, { 4, 11.75, 1.1 }, 0 },
	{ "Front", { 34989.034, 51.975, 25422.393 }, { 4, 11.75, 1.1 }, 0 },
	{ "Front", { 34987.701, 51.975, 25434.948 }, { 1.25, 11.75, 1.1 }, 0 },
	{ "Front", { 34990.362, 53.55, 25409.888 }, { 51.65, 8.6, 1.1 }, 0 },
	{ "Back", { 34997.472, 51.475, 25410.643 }, { 51.65, 12.75, 0.4 }, 0 },
	{ "Front", { 34960.272, 51.475, 25393.997 }, { 26.4, 12.75, 1.9 }, 0 },
	{ "Glass", { 34957.818, 49.975, 25410.002 }, { 3.95, 8.75, 0.4 }, 0 },
	{ "Glass", { 34956.112, 49.975, 25426.062 }, { 12.15, 8.75, 0.4 }, 0 },
	{ "Leaf", { 34959.797, 49.35, 25412.43 }, { 0.16, 6.5, 3.85 }, 0 },
	{ "Leaf", { 34958.987, 49.35, 25420.057 }, { 0.16, 6.5, 3.85 }, 0 },
	{ "Bench", { 34976.413, 46.785, 25384.046 }, { 2.6, 1.37, 26.3 }, 0 },
	{ "Bench", { 34976.518, 48.31, 25383.052 }, { 0.6, 1.68, 26.3 }, 0 },
	{ "Bench", { 34962.257, 46.785, 25397.174 }, { 18.5, 1.37, 2.6 }, 0 },
	{ "Bench", { 34961.263, 48.31, 25397.069 }, { 18.5, 1.68, 0.6 }, 0 },
	{ "Table", { 34968.421, 47.235, 25385.912 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34973.194, 47.235, 25386.419 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34977.967, 47.235, 25386.926 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34982.74, 47.235, 25387.433 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34987.116, 47.235, 25387.898 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34965.536, 47.235, 25392.243 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34965.061, 47.235, 25396.718 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34964.586, 47.235, 25401.193 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "Table", { 34964.153, 47.235, 25405.27 }, { 1.6, 2.27, 1.6 }, 0 },
	{ "BarTable", { 34978.11, 47.765, 25402.629 }, { 12.8, 3.33, 2.4 }, 0 },
	{ "BarTable", { 34975.607, 47.765, 25426.197 }, { 12.2, 3.33, 2.4 }, 0 },
	{ "Column", { 34970.89, 51.975, 25410.008 }, { 1.9, 11.75, 1.9 }, 0 },
	{ "Column", { 34979.018, 51.975, 25394.077 }, { 1.9, 11.75, 1.9 }, 0 },
	{ "Cart", { 34963.756, 47.715, 25429.363 }, { 2.2, 3.23, 6.1 }, 0 },
	{ "Planter", { 34986.556, 47.425, 25393.168 }, { 1.4, 2.65, 8 }, 0 },
	{ "Rest", { 34986.987, 56.85, 25356.911 }, { 52.2, 33.6, 48 }, 0 },
	{ "Rest", { 35001.507, 56.85, 25410.997 }, { 52.3, 33.6, 7.7 }, 0 },
	{ "Rest", { 34996.821, 56.85, 25446.601 }, { 19.5, 33.6, 9.5 }, 0 },
	{ "Over", { 34956.636, 64, 25418.048 }, { 75.8, 19.3, 1.35 }, 0 },
	{ "Over", { 34977.084, 65.975, 25418.208 }, { 71.8, 15.35, 39.35 }, 0 },
	{ "Over", { 34972.703, 65.975, 25464.906 }, { 22, 15.35, 34.4 }, 0 },
	{ "Floor", { 34977.882, 45.075, 25408.563 }, { 52.25, 2.05, 39.6 }, 0 },
	{ "Ceiling", { 34977.733, 58.05, 25408.547 }, { 51.65, 0.4, 39.3 }, 0 },
	{ "Wall", { 34980.381, 51.475, 25382.657 }, { 0.4, 12.75, 39.5 }, 0 },
	{ "Wall", { 34974.89, 51.475, 25434.367 }, { 0.3, 12.75, 39.5 }, 0 },
}
-- middle, range, brightness, colour
local LIGHT = {
	{ { 34972.926, 53.65, 25460.908 }, 28, 2.0, { 255, 214, 160 } },
	{ { 34977.578, 53.05, 25445.513 }, 22, 1.3, { 255, 214, 160 } },
	{ { 34966.634, 56.25, 25472.81 }, 26, 1.1, { 255, 228, 196 } },
	{ { 34961.689, 55.25, 25443.624 }, 24, 1.5, { 255, 226, 190 } },
	{ { 34967.752, 55.05, 25395.998 }, 30, 1.7, { 255, 236, 210 } },
	{ { 34980.046, 55.05, 25403.337 }, 30, 1.6, { 255, 236, 210 } },
	{ { 34975.945, 55.05, 25423.014 }, 32, 1.8, { 255, 236, 210 } },
	{ { 34993.303, 54.85, 25415.807 }, 26, 1.4, { 255, 236, 210 } },
}
-- where somebody must be able to stand (floor)
local SPOT = {
	{ "worker", { 34969.56, 46.1, 25457.34 } },
	{ "guest", { 34967.54, 46.1, 25452.33 } },
	{ "way in", { 34983.29, 46.1, 25465.76 } },
	{ "bar opening", { 34980.98, 46.1, 25463.55 } },
	{ "cafe door", { 34954.22, 46.1, 25442.93 } },
	{ "inside cafe", { 34957.2, 46.1, 25443.25 } },
	{ "hall", { 34960.07, 46.1, 25416.3 } },
	{ "table 1", { 34970.79, 46.1, 25446.9 } },
	{ "table 2", { 34975.27, 46.1, 25447.38 } },
	{ "table 3", { 34979.74, 46.1, 25447.85 } },
	{ "table 4", { 34984.22, 46.1, 25448.33 } },
	{ "table 5", { 34988.69, 46.1, 25448.8 } },
	{ "counter 1", { 34988.72, 46.1, 25401.24 } },
	{ "counter 2", { 34987.24, 46.1, 25415.16 } },
	{ "counter 3", { 34985.76, 46.1, 25429.08 } },
}
-- how every mesh looks. sa = pictures; two = seen from both sides
local LOOK = {
	TK = { sa = { C = "teak", N = "teak_n", R = "teak_r" } },
	KT = { sa = { C = "kit", N = "kit_n", R = "kit_r", M = "kit_m" } },
	FL = { sa = { C = "terrazzo", R = "terrazzo_r" } },
	FM = { sa = { C = "stripes", R = "stripes_r" } },
	LF = { sa = { C = "leaf" }, alpha = true, two = true },
	SH = { sa = { C = "shade" }, alpha = true },
	LS = { sa = { C = "kit" }, lit = 0.9 },
	FR = { sa = { C = "kit" }, lit = 0.7 },
	GW = { neon = C(255, 214, 160) },
	GZ = { glass = true },
	WC = { paint = C(255, 250, 230) },
	WP = { paint = C(250, 196, 200) },
}
local PICTURE = { C = "ColorMap", N = "NormalMap", R = "RoughnessMap", M = "MetalnessMap" }
local SWAP = { GLA = "C34_GLA", STL = "C34_STL", SGN = "C34_SGN" }
-- the old size of those three: another size means another shell than the one this was measured on
local WAS = { GLA = V(334.376, 243.25, 710.382), STL = V(337.687, 38.4, 423.059), SGN = V(125.439, 8.48, 431.994) }

local function marks()
	local map = workspace:FindFirstChild("Yangon1to1") or workspace:FindFirstChild("Yangon")
	return map and map:FindFirstChild("Landmarks")
end
local function shell()
	local l = marks()
	local h = l and l:FindFirstChild("TheCentral")
	return h and h:FindFirstChild("Central31")
end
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
	h.Name, h.Value, h.Parent = "Home34", d.Parent, d
	d.Parent = store()
end
-- the solid boxes that fill the two rooms: the south block and the round corner
local function solids()
	local south, round = nil, {}
	local s = shell()
	for _, p in (s and s:GetChildren() or {}) do
		if p:IsA("BasePart") and p.Name == "Wall_South" and (p.Position - V(34983.196, 56.825, 25392.61)).Magnitude < 3 then
			south = p
		elseif p:IsA("BasePart") and p.Name == "Wall_Round" then
			table.insert(round, p)
		end
	end
	return south, round
end
local function missing()
	local out = {}
	for k, v in IDS do
		if v == 0 then table.insert(out, "id " .. k) end
	end
	for _, n in { "YgnPaintClean", "YgnWoodPainted" } do
		if not MS:FindFirstChild(n, true) then table.insert(out, "material " .. n) end
	end
	local s = shell()
	if not s then
		table.insert(out, "TheCentral.Central31")
		return out
	end
	for k, size in WAS do
		local p = s:FindFirstChild(k)
		if not p then
			table.insert(out, "mesh " .. k)
		elseif not p:GetAttribute("New34") and (p.Size - size).Magnitude > 0.5 then
			table.insert(out, "mesh " .. k .. " has another size")
		end
	end
	local south, round = solids()
	if not south then table.insert(out, "box Wall_South") end
	if #round == 0 then table.insert(out, "boxes Wall_Round") end
	return out
end
local function frame(at, turn) -- X down the street, turned by `turn` from into-the-block towards down-the-street
	local x = ALONG * math.cos(turn) - INTO * math.sin(turn)
	return CFrame.fromMatrix(at, x, Vector3.yAxis)
end
-- what else stands inside the rooms (visible or solid)
local function inTheWay()
	local op, names, n = OverlapParams.new(), {}, 0
	op.MaxParts = 400
	local mine, old, s = marks():FindFirstChild(NAME), marks():FindFirstChild("CafeCounter33"), shell()
	local zones = { { V(34980.8, 52.2, 25408.7), V(49, 10, 36) }, { V(34973.2, 52.2, 25445.4), V(20, 10, 34) }, { V(34972.9, 52.2, 25462.4), V(14, 10, 26) } }
	for _, z in zones do
		for _, p in workspace:GetPartBoundsInBox(frame(z[1], 0), z[2], op) do
			local own = (mine and p:IsDescendantOf(mine)) or (old and p:IsDescendantOf(old)) or (s and p:IsDescendantOf(s))
			if not own and not p:IsA("Terrain") and (p.Transparency < 1 or p.CanCollide) then
				n = n + 1
				if #names < 8 then table.insert(names, p:GetFullName()) end
			end
		end
	end
	return n, table.concat(names, "; ")
end
M.inTheWay = inTheWay

-- clean wall paint with a fine roller grain (tools: imports/sync/paint34; the other paints are all stained)
local function paint()
	if MS:FindFirstChild("YgnPaintClean", true) then return end
	local old = MS:FindFirstChild("YgnRenderPainted", true)
	local v = old:Clone()
	v.Name, v.StudsPerTile = "YgnPaintClean", 6
	v.ColorMap, v.NormalMap, v.RoughnessMap = "rbxassetid://130704674898716", "rbxassetid://108436083737627", "rbxassetid://102601473546361"
	v.Parent = old.Parent
end
function M.look()
	local miss = missing()
	local south, round = solids()
	local n, who = 0, "no map"
	if marks() then n, who = inTheWay() end
	return ("missing: %s\nsouth box %s, round boxes %d, terrace counter %s\nin the rooms now: %d (%s)"):format(
		#miss == 0 and "nothing" or table.concat(miss, ", "), south and "there" or "NOT FOUND", #round,
		marks() and marks():FindFirstChild("CafeCounter33") and "there" or "not there", n, who)
end

local function dress(d, name)
	local e, l = MESH[name], LOOK[name:sub(-2)]
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = name, true, false, false, false, false
	d.CollisionFidelity, d.RenderFidelity = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise
	d.Size = V(math.max(e[2][1], 0.05), math.max(e[2][2], 0.05), math.max(e[2][3], 0.05))
	d.CFrame, d.TextureID, d.DoubleSided = CFrame.new(e[1][1], e[1][2], e[1][3]), "", l.two == true
	d.Material, d.Color = Enum.Material.SmoothPlastic, C(255, 255, 255)
	for _, x in d:GetChildren() do
		if x:IsA("SurfaceAppearance") then x:Destroy() end
	end
	if l.sa then
		local s = Instance.new("SurfaceAppearance")
		for k, n in l.sa do s[PICTURE[k]] = "rbxassetid://" .. IDS[n] end
		s.Color = (name:sub(-3) == "ATK" and C(188, 156, 124)) or (name:sub(-3) == "AFL" and C(176, 176, 180)) or C(255, 255, 255) -- (seen in the game beside the photo)
		if l.alpha then s.AlphaMode = Enum.AlphaMode.Transparency end
		if l.lit then
			s.EmissiveMaskContent = Content.fromUri("rbxassetid://" .. IDS.kit)
			s.EmissiveStrength = l.lit
		end
		s.Parent = d
	elseif l.neon then
		d.Material, d.Color = Enum.Material.Neon, l.neon
	elseif l.glass then
		d.Transparency, d.Reflectance, d.Color = 0.86, 0.06, C(205, 222, 224)
	elseif l.paint then
		d.Material, d.MaterialVariant, d.Color = MS:FindFirstChild("YgnPaintClean", true).BaseMaterial, "YgnPaintClean", l.paint
	end
end
local function group(name, parent, far)
	local m = Instance.new("Model")
	m.Name = name
	m:SetAttribute("Center", V(34977, 52, 25424))
	m:SetAttribute("Range", RANGE)
	m:SetAttribute("NoScale", true)
	if far then m:SetAttribute("Far", true) m:SetAttribute("Hide", true) end
	m.Parent = parent
	return m
end

function M.go()
	paint()
	local miss = missing()
	if #miss > 0 then return "nothing changed, missing: " .. table.concat(miss, ", ") end
	M.undo()
	local new, loaded = {}, { IS:LoadAsset(IDS.rooms), IS:LoadAsset(IDS.shell) }
	for _, a in loaded do
		for _, d in a:GetDescendants() do
			local k = d:IsA("MeshPart") and d.Name:match("^C34_%u+")
			if k and MESH[k] then new[k] = d end
		end
	end
	for k in MESH do
		if not new[k] then table.insert(miss, k) end
	end
	if #miss > 0 then
		for _, a in loaded do a:Destroy() end
		return "nothing changed, not in the two models: " .. table.concat(miss, ", ")
	end
	local s = shell()
	local top = Instance.new("Model")
	top.Name = NAME
	-- 1. the rooms, seen from near; the old painted panes, seen from far
	local near, far = group("Rooms", top, false), group("FarPanes", top, true)
	for k, d in new do
		if k:match("^C34_[AB]%u%u$") then
			dress(d, k)
			d.Parent = near
		end
	end
	for _, q in PART do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = q[1], true, false, false, false, false
		p.Size, p.CFrame = V(q[3][1], q[3][2], q[3][3]), frame(V(q[2][1], q[2][2], q[2][3]), 0)
		p.Material, p.MaterialVariant, p.Color = MS:FindFirstChild(q[4], true).BaseMaterial, q[4], C(q[5][1], q[5][2], q[5][3])
		p.Parent = near
	end
	for _, q in LIGHT do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = "Lamp", true, false, false, false, false, 1
		p.Size, p.Position = V(0.2, 0.2, 0.2), V(q[1][1], q[1][2], q[1][3])
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = q[2], q[3] * 0.33, C(q[4][1], q[4][2], q[4][3]), false, p
		CS:AddTag(l, "LODLight")
		p.Parent = near
	end
	-- 2. the walls and floors the player touches: always there
	local walls = Instance.new("Model")
	walls.Name, walls.Parent = "Walls", top
	for _, q in BOX do
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency = q[1], true, false, false, 1
		p.Size, p.CFrame = V(q[3][1], q[3][2], q[3][3]), frame(V(q[2][1], q[2][2], q[2][3]), q[4])
		p.Parent = walls
	end
	-- 3. the shell: three meshes without what stood in the doors; they take over everything of the old ones
	for k, n in SWAP do
		local was, d, e = s:FindFirstChild(k), new[n], MESH[n]
		for _, x in d:GetChildren() do x:Destroy() end
		for _, x in was:GetChildren() do x:Clone().Parent = d end
		for a, v in was:GetAttributes() do d:SetAttribute(a, v) end
		d:SetAttribute("New34", true)
		d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
		d.CollisionFidelity, d.RenderFidelity, d.DoubleSided = Enum.CollisionFidelity.Box, was.RenderFidelity, was.DoubleSided
		d.Material, d.MaterialVariant, d.Color, d.TextureID, d.CastShadow = was.Material, was.MaterialVariant, was.Color, was.TextureID, was.CastShadow
		d.Transparency, d.Reflectance = was.Transparency, was.Reflectance
		d.Size, d.CFrame, d.Name = V(e[2][1], e[2][2], e[2][3]), CFrame.new(e[1][1], e[1][2], e[1][3]), k
		if k == "GLA" then
			local f, q = new.C34_FAR, MESH.C34_FAR
			for _, x in f:GetChildren() do x:Destroy() end
			for _, x in d:GetChildren() do x:Clone().Parent = f end
			for a, v in was:GetAttributes() do f:SetAttribute(a, v) end
			f.Anchored, f.CanCollide, f.CanTouch, f.CanQuery, f.CastShadow = true, false, false, false, false
			f.CollisionFidelity, f.RenderFidelity, f.DoubleSided = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise, was.DoubleSided
			f.Material, f.Color, f.TextureID = was.Material, was.Color, was.TextureID
			f.Size, f.CFrame, f.Name = V(q[2][1], q[2][2], q[2][3]), CFrame.new(q[1][1], q[1][2], q[1][3]), "FarPanes"
			for _, t in CS:GetTags(was) do CS:AddTag(f, t) end
			f.Parent = far
		end
		for _, t in CS:GetTags(was) do CS:AddTag(d, t) end
		away(was)
		d.Parent = s
	end
	dress(new.C34_FR, "C34_FR") -- the two name boards stay on the front, near and far
	new.C34_FR.Parent = top
	-- 4. open what was solid; the terrace counter goes
	local south, round = solids()
	table.insert(round, south)
	for _, p in round do
		p:SetAttribute("Was34", p.CanCollide)
		p.CanCollide, p.CanQuery = false, false
	end
	local counter = marks():FindFirstChild("CafeCounter33")
	if counter then away(counter) end
	for _, a in loaded do a:Destroy() end
	top.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	top.WorldPivot = CFrame.new(34977, 46.1, 25424)
	CS:AddTag(near, "LOD")
	CS:AddTag(far, "LOD")
	top.Parent = marks()
	return ("%s in: %d pieces. Now M.check()"):format(NAME, #top:GetDescendants())
end

-- two soft beds, real recordings (Pro Sound Effects on Roblox). Nobody has listened yet.
local BED = {
	{ "HallMurmur", 9112861913, V(34980, 54, 25408), 0.22 },
	{ "CafeMurmur", 9112862744, V(34972, 54, 25457), 0.18 },
}
function M.sounds()
	local top = marks() and marks():FindFirstChild(NAME)
	if not top then return "first M.go()" end
	for _, q in BED do
		local was = top:FindFirstChild(q[1])
		if was then was:Destroy() end
		local p, s = Instance.new("Part"), Instance.new("Sound")
		p.Name, p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency = q[1], true, false, false, false, false, 1
		p.Size, p.Position = V(1, 1, 1), q[3]
		s.SoundId, s.Looped, s.Volume, s.RollOffMode = "rbxassetid://" .. q[2], true, q[4], Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance, s.RollOffMaxDistance, s.Playing, s.Parent = 14, 60, true, p
		p.Parent = top
	end
	return "two room sounds in"
end

function M.check()
	local top, bad, s = marks():FindFirstChild(NAME), {}, shell()
	if not top then return "not built" end
	local near = top:FindFirstChild("Rooms")
	local n = 0
	for _, d in (near and near:GetChildren() or {}) do
		if d:IsA("MeshPart") then n = n + 1 end
	end
	if n ~= 16 then table.insert(bad, n .. " of 16 room meshes") end
	for k in SWAP do
		local p = s:FindFirstChild(k)
		if not (p and p:GetAttribute("New34")) then table.insert(bad, "shell mesh " .. k .. " is the old one") end
	end
	local south, round = solids()
	if not south or south.CanCollide then table.insert(bad, "the south box is still solid") end
	for _, p in round do
		if p.CanCollide then table.insert(bad, "a round box is still solid") break end
	end
	if marks():FindFirstChild("CafeCounter33") then table.insert(bad, "the terrace counter still stands") end
	-- floor and room for a body on every spot, and a way there from the street
	local op, rp = OverlapParams.new(), RaycastParams.new()
	op.RespectCanCollide, rp.RespectCanCollide = true, true
	local PFS = game:GetService("PathfindingService")
	for _, q in SPOT do
		local at = V(q[2][1], q[2][2], q[2][3])
		local hit = workspace:Raycast(at + V(0, 5, 0), V(0, -8, 0), rp)
		if not hit or math.abs(hit.Position.Y - at.Y) > 0.15 then
			table.insert(bad, q[1] .. ": floor at " .. (hit and ("%.2f"):format(hit.Position.Y) or "nothing"))
		end
		local p = workspace:GetPartBoundsInBox(frame(at + V(0, 3.1, 0), 0), V(1.8, 5, 1.8), op)[1]
		if p then table.insert(bad, q[1] .. " is not free: " .. p:GetFullName()) end
		local out = V(34950, 47, 25415)
		if q[1]:find("counter") or q[1] == "hall" then out = V(34950.8, 47, 25415.3) else out = V(34947.8, 47, 25442.2) end
		local path = PFS:CreatePath({ AgentRadius = 1.2, AgentHeight = 5, AgentCanJump = false })
		local ok = pcall(path.ComputeAsync, path, out, at + V(0, 1, 0))
		if not ok or path.Status ~= Enum.PathStatus.Success then table.insert(bad, "no way to " .. q[1]) end
	end
	local k, who = inTheWay()
	if k > 0 then table.insert(bad, k .. " other things in the rooms: " .. who) end
	return (#bad == 0 and "FINE" or "WRONG:\n" .. table.concat(bad, "\n")) .. (" (%d spots)"):format(#SPOT)
end

function M.undo()
	local n, s = 0, shell()
	local top = marks() and marks():FindFirstChild(NAME)
	if top then top:Destroy() end
	local old = SS:FindFirstChild(OLD)
	if old then
		for _, d in old:GetChildren() do
			local h = d:FindFirstChild("Home34")
			if h and h.Value then
				local cur = h.Value:FindFirstChild(d.Name)
				if cur and cur:GetAttribute("New34") then cur:Destroy() end
				d.Parent = h.Value
				h:Destroy()
				n = n + 1
			end
		end
		if #old:GetChildren() == 0 then old:Destroy() end
	end
	if s then
		for _, p in s:GetChildren() do
			local was = p:IsA("BasePart") and p:GetAttribute("Was34")
			if was ~= nil and was ~= false or (p:IsA("BasePart") and p:GetAttribute("Was34") == false) then
				p.CanCollide, p.CanQuery = p:GetAttribute("Was34"), true
				p:SetAttribute("Was34", nil)
			end
		end
	end
	return n .. " old pieces back, the walls are solid again"
end
return M
