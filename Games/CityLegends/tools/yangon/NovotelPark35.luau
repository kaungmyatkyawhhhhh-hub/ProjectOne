--!nocheck
--[[ NovotelPark35: the car park hall under the Novotel Yangon Max (1 Jan 2027): 105 bays, closed rooms behind a wall in the north, way in from the south ramp.
NO PHOTO of this hall exists: everything inside is guessed (build/swarm35/novotel/STUDY.md). Made by build/swarm35/plaza_in/build/novotel/cut_n.py: change it there.
Goes in AFTER NovotelMax35 (its ramp, its opening a 160..188 in the south wall). First fill IDS. In Studio (Edit):
	local M = loadstring(<this file>)()
	print(M.look())   -- reads only
	print(M.go())     -- builds
	print(M.check())  -- must say FINE
	print(M.undo())   -- everything back (before NovotelMax35.undo)
Nothing old is deleted: it waits in ServerStorage.NovotelPark35Old. No ground is cut: the hall keeps today's floor, walls and slab as its solid shell. ]]
local M = {}
local IDS = {
	rooms = 76182496190401, -- novotel_hall35.glb
	hall = 138409541226992, -- novotel/tex/nv_hall.png
	kit = 113223975443340, kit_e = 131055936814897, -- the same ids as in PlazaPark35: tex/pk_kit.png, pk_kit_e.png
}
local CS, SS, IS = game:GetService("CollectionService"), game:GetService("ServerStorage"), game:GetService("InsertService")
local C, V = Color3.fromRGB, Vector3.new
local NAME, OLD = "NovotelPark35", "NovotelPark35Old"
-- meshes: middle of the first one, size, picture, how far each copy stands from the first (x, z)
local MESH: any = {
	NFLS = { { 27242.876, 54.58, 30024.279 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NCLS = { { 27242.876, 62.42, 30024.279 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NKLS = { { 27253.162, 58.5, 30015.049 }, { 2.478, 7.84, 2.478 }, "NHL", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NTLS = { { 27242.834, 58.49, 30023.568 }, { 29.623, 7.8, 27.104 }, "NKT", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NELS = { { 27314.332, 58.5, 30003.558 }, { 21.533, 7.84, 30.875 }, "NHL", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NULS = { { 27314.291, 58.49, 30003.404 }, { 17.522, 7.8, 22.48 }, "NKT", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NFLN = { { 27250.674, 54.58, 30051.171 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NCLN = { { 27250.674, 62.42, 30051.171 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NKLN = { { 27264.303, 58.5, 30053.466 }, { 2.478, 7.84, 2.478 }, "NHL", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NTLN = { { 27249.755, 58.49, 30052.16 }, { 27.703, 7.8, 27.661 }, "NKT", { { 0, 0 }, { 25.836, -7.492 }, { 51.672, -14.984 }, { 15.597, 53.785 }, { 41.432, 46.293 }, { 67.268, 38.801 }, { 31.193, 107.569 }, { 57.029, 100.077 }, { 82.865, 92.585 } } },
	NELN = { { 27322.131, 58.5, 30030.45 }, { 21.533, 7.84, 30.875 }, "NHL", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NULN = { { 27320.781, 58.49, 30031.564 }, { 14.74, 7.8, 23.901 }, "NKT", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NFRS = { { 27408.167, 54.58, 29976.347 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NCRS = { { 27408.167, 62.42, 29976.347 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { -10.239, 61.277 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NKRS = { { 27394.539, 58.5, 29974.052 }, { 2.478, 7.84, 2.478 }, "NHL", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { -10.239, 61.277 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NTRS = { { 27409.086, 58.49, 29975.358 }, { 27.703, 7.8, 27.661 }, "NKT", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NERS = { { 27358.753, 58.5, 29990.677 }, { 29.12, 7.84, 33.075 }, "NHL", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NURS = { { 27360.102, 58.49, 29988.462 }, { 22.327, 7.8, 23.901 }, "NKT", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NFL = { { 27397.928, 54.58, 30037.624 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 } } },
	NTL = { { 27399.278, 62.126, 30039.757 }, { 26.841, 0.529, 21.416 }, "NKT", { { 0, 0 } } },
	NFRN = { { 27415.966, 54.58, 30003.24 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { -10.239, 61.277 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NCRN = { { 27415.966, 62.42, 30003.24 }, { 33.634, 0, 34.384 }, "NHL", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { -10.239, 61.277 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NKRN = { { 27405.679, 58.5, 30012.47 }, { 2.478, 7.84, 2.478 }, "NHL", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { -10.239, 61.277 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NTRN = { { 27416.007, 58.49, 30003.95 }, { 29.623, 7.8, 27.104 }, "NKT", { { 0, 0 }, { -25.836, 7.492 }, { 15.597, 53.785 }, { -10.239, 61.277 }, { 31.193, 107.569 }, { 5.357, 115.061 } } },
	NERN = { { 27366.551, 58.5, 30017.569 }, { 29.12, 7.84, 33.075 }, "NHL", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NURN = { { 27366.593, 58.49, 30017.778 }, { 25.109, 7.8, 24.792 }, "NKT", { { 0, 0 }, { 15.597, 53.785 }, { 31.193, 107.569 } } },
	NSP = { { 27368.496, 58.5, 30078.415 }, { 191.295, 7.84, 196.187 }, "NHL", { { 0, 0 } } },
	NWL = { { 27345.101, 58.5, 30067.832 }, { 238.051, 7.84, 217.32 }, "NHL", { { 0, 0 } } },
	NKT = { { 27351.033, 58.485, 30069.659 }, { 203.406, 7.81, 161.075 }, "NKT", { { 0, 0 } } },
}
-- solid, unseen: name, middle, size
local BOX: any = {
	{ "Back", 27321.483, 58.5, 29986.387, 201, 7.84, 1 },
	{ "Column", 27253.162, 58.5, 30015.049, 2, 7.84, 2 },
	{ "Column", 27278.998, 58.5, 30007.557, 2, 7.84, 2 },
	{ "Column", 27304.834, 58.5, 30000.065, 2, 7.84, 2 },
	{ "Column", 27264.303, 58.5, 30053.466, 2, 7.84, 2 },
	{ "Column", 27290.138, 58.5, 30045.975, 2, 7.84, 2 },
	{ "Column", 27315.974, 58.5, 30038.483, 2, 7.84, 2 },
	{ "Column", 27268.759, 58.5, 30068.833, 2, 7.84, 2 },
	{ "Column", 27294.595, 58.5, 30061.342, 2, 7.84, 2 },
	{ "Column", 27320.43, 58.5, 30053.85, 2, 7.84, 2 },
	{ "Column", 27279.899, 58.5, 30107.251, 2, 7.84, 2 },
	{ "Column", 27305.735, 58.5, 30099.759, 2, 7.84, 2 },
	{ "Column", 27331.571, 58.5, 30092.267, 2, 7.84, 2 },
	{ "Column", 27284.355, 58.5, 30122.618, 2, 7.84, 2 },
	{ "Column", 27310.191, 58.5, 30115.126, 2, 7.84, 2 },
	{ "Column", 27336.027, 58.5, 30107.634, 2, 7.84, 2 },
	{ "Column", 27295.496, 58.5, 30161.036, 2, 7.84, 2 },
	{ "Column", 27321.331, 58.5, 30153.544, 2, 7.84, 2 },
	{ "Column", 27347.167, 58.5, 30146.052, 2, 7.84, 2 },
	{ "Column", 27394.539, 58.5, 29974.052, 2, 7.84, 2 },
	{ "Column", 27368.703, 58.5, 29981.544, 2, 7.84, 2 },
	{ "Column", 27405.679, 58.5, 30012.47, 2, 7.84, 2 },
	{ "Column", 27379.843, 58.5, 30019.962, 2, 7.84, 2 },
	{ "Column", 27410.135, 58.5, 30027.837, 2, 7.84, 2 },
	{ "Column", 27384.3, 58.5, 30035.329, 2, 7.84, 2 },
	{ "Column", 27421.276, 58.5, 30066.254, 2, 7.84, 2 },
	{ "Column", 27395.44, 58.5, 30073.746, 2, 7.84, 2 },
	{ "Column", 27425.732, 58.5, 30081.621, 2, 7.84, 2 },
	{ "Column", 27399.896, 58.5, 30089.113, 2, 7.84, 2 },
	{ "Column", 27436.872, 58.5, 30120.039, 2, 7.84, 2 },
	{ "Column", 27411.037, 58.5, 30127.531, 2, 7.84, 2 },
	{ "Post", 27363.689, 58.28, 30145.218, 1.1, 7.4, 1.1 },
	{ "Post", 27389.044, 58.28, 30137.865, 1.1, 7.4, 1.1 },
	{ "Hose", 27250.024, 58.58, 30095.715, 0.72, 3.2, 2.5 },
	{ "Hose", 27452.042, 58.58, 30080.864, 0.72, 3.2, 2.5 },
}
-- routes for the check: a, b, free height
local ROUTE: any = {
	drive = { { 167, -12, 5.6 }, { 167, -14.992, 5.6 }, { 167, -17.984, 5.6 }, { 167, -20.976, 5.6 }, { 167, -23.967, 5.6 }, { 167, -26.959, 5.6 }, { 167, -29.951, 5.6 }, { 167, -32.943, 5.6 }, { 167, -35.935, 5.6 }, { 167, -38.927, 5.6 }, { 167, -41.918, 5.6 }, { 167, -44.91, 5.6 }, { 167, -47.902, 5.6 }, { 167, -50.894, 5.6 }, { 167, -53.886, 5.6 }, { 167, -56.878, 5.6 }, { 167, -59.869, 5.6 }, { 167, -62.861, 5.6 }, { 167, -65.853, 5.6 }, { 167, -68.845, 5.6 }, { 167, -71.837, 5.6 }, { 167, -74.829, 5.6 }, { 167, -77.82, 5.6 }, { 167, -80.812, 5.6 }, { 167, -83.804, 5.6 }, { 167, -86.796, 5.6 }, { 167, -89.788, 5.6 }, { 167, -92.78, 5.6 }, { 167, -95.771, 5.6 }, { 167, -98.763, 5.6 }, { 167, -101.755, 5.6 }, { 167, -104.747, 5.6 }, { 167, -107.739, 5.6 }, { 167, -110.731, 5.6 }, { 167, -113.722, 5.6 }, { 167, -116.714, 5.6 }, { 167, -119.706, 5.6 }, { 167, -122.698, 5.6 }, { 167, -125.69, 5.6 }, { 167, -128.682, 5.6 }, { 167, -131.673, 5.6 }, { 167, -134.665, 5.6 }, { 167, -137.657, 5.6 }, { 167, -140.649, 5.6 }, { 167, -143.641, 5.6 }, { 167, -146.633, 5.6 }, { 167, -149.624, 5.6 }, { 167, -152.616, 5.6 }, { 167, -155.608, 5.6 }, { 167, -158.6, 5.6 }, { 248, -158.6, 5.6 }, { 245, -158.6, 5.6 }, { 242, -158.6, 5.6 }, { 239, -158.6, 5.6 }, { 236, -158.6, 5.6 }, { 233, -158.6, 5.6 }, { 230, -158.6, 5.6 }, { 227, -158.6, 5.6 }, { 224, -158.6, 5.6 }, { 221, -158.6, 5.6 }, { 218, -158.6, 5.6 }, { 215, -158.6, 5.6 }, { 212, -158.6, 5.6 }, { 209, -158.6, 5.6 }, { 206, -158.6, 5.6 }, { 203, -158.6, 5.6 }, { 200, -158.6, 5.6 }, { 197, -158.6, 5.6 }, { 194, -158.6, 5.6 }, { 191, -158.6, 5.6 }, { 188, -158.6, 5.6 }, { 185, -158.6, 5.6 }, { 182, -158.6, 5.6 }, { 179, -158.6, 5.6 }, { 176, -158.6, 5.6 }, { 173, -158.6, 5.6 }, { 170, -158.6, 5.6 }, { 167, -158.6, 5.6 }, { 164, -158.6, 5.6 }, { 161, -158.6, 5.6 }, { 158, -158.6, 5.6 }, { 155, -158.6, 5.6 }, { 152, -158.6, 5.6 }, { 149, -158.6, 5.6 }, { 146, -158.6, 5.6 }, { 143, -158.6, 5.6 }, { 140, -158.6, 5.6 }, { 137, -158.6, 5.6 }, { 134, -158.6, 5.6 }, { 131, -158.6, 5.6 }, { 128, -158.6, 5.6 }, { 125, -158.6, 5.6 }, { 122, -158.6, 5.6 }, { 119, -158.6, 5.6 }, { 116, -158.6, 5.6 }, { 113, -158.6, 5.6 }, { 110, -158.6, 5.6 }, { 107, -158.6, 5.6 }, { 104, -158.6, 5.6 }, { 101, -158.6, 5.6 }, { 98, -158.6, 5.6 }, { 95, -158.6, 5.6 }, { 92, -158.6, 5.6 }, { 89, -158.6, 5.6 }, { 86, -158.6, 5.6 }, { 83, -158.6, 5.6 }, { 80, -158.6, 5.6 }, { 250, -102.6, 5.6 }, { 247, -102.6, 5.6 }, { 244, -102.6, 5.6 }, { 241, -102.6, 5.6 }, { 238, -102.6, 5.6 }, { 235, -102.6, 5.6 }, { 232, -102.6, 5.6 }, { 229, -102.6, 5.6 }, { 226, -102.6, 5.6 }, { 223, -102.6, 5.6 }, { 220, -102.6, 5.6 }, { 217, -102.6, 5.6 }, { 214, -102.6, 5.6 }, { 211, -102.6, 5.6 }, { 208, -102.6, 5.6 }, { 205, -102.6, 5.6 }, { 202, -102.6, 5.6 }, { 199, -102.6, 5.6 }, { 196, -102.6, 5.6 }, { 193, -102.6, 5.6 }, { 190, -102.6, 5.6 }, { 187, -102.6, 5.6 }, { 184, -102.6, 5.6 }, { 181, -102.6, 5.6 }, { 178, -102.6, 5.6 }, { 175, -102.6, 5.6 }, { 172, -102.6, 5.6 }, { 169, -102.6, 5.6 }, { 166, -102.6, 5.6 }, { 163, -102.6, 5.6 }, { 160, -102.6, 5.6 }, { 157, -102.6, 5.6 }, { 154, -102.6, 5.6 }, { 151, -102.6, 5.6 }, { 148, -102.6, 5.6 }, { 145, -102.6, 5.6 }, { 142, -102.6, 5.6 }, { 139, -102.6, 5.6 }, { 136, -102.6, 5.6 }, { 133, -102.6, 5.6 }, { 130, -102.6, 5.6 }, { 127, -102.6, 5.6 }, { 124, -102.6, 5.6 }, { 121, -102.6, 5.6 }, { 118, -102.6, 5.6 }, { 115, -102.6, 5.6 }, { 112, -102.6, 5.6 }, { 109, -102.6, 5.6 }, { 106, -102.6, 5.6 }, { 103, -102.6, 5.6 }, { 100, -102.6, 5.6 }, { 97, -102.6, 5.6 }, { 94, -102.6, 5.6 }, { 91, -102.6, 5.6 }, { 88, -102.6, 5.6 }, { 85, -102.6, 5.6 }, { 82, -102.6, 5.6 }, { 79, -102.6, 5.6 }, { 249, -46.6, 5.6 }, { 246, -46.6, 5.6 }, { 243, -46.6, 5.6 }, { 240, -46.6, 5.6 }, { 237, -46.6, 5.6 }, { 234, -46.6, 5.6 }, { 231, -46.6, 5.6 }, { 228, -46.6, 5.6 }, { 225, -46.6, 5.6 }, { 222, -46.6, 5.6 }, { 219, -46.6, 5.6 }, { 216, -46.6, 5.6 }, { 213, -46.6, 5.6 }, { 210, -46.6, 5.6 }, { 207, -46.6, 5.6 }, { 204, -46.6, 5.6 }, { 201, -46.6, 5.6 }, { 198, -46.6, 5.6 }, { 195, -46.6, 5.6 }, { 192, -46.6, 5.6 }, { 189, -46.6, 5.6 }, { 186, -46.6, 5.6 }, { 183, -46.6, 5.6 }, { 180, -46.6, 5.6 }, { 177, -46.6, 5.6 }, { 174, -46.6, 5.6 }, { 171, -46.6, 5.6 }, { 168, -46.6, 5.6 }, { 165, -46.6, 5.6 }, { 162, -46.6, 5.6 }, { 159, -46.6, 5.6 }, { 156, -46.6, 5.6 }, { 153, -46.6, 5.6 }, { 150, -46.6, 5.6 }, { 147, -46.6, 5.6 }, { 144, -46.6, 5.6 }, { 141, -46.6, 5.6 }, { 138, -46.6, 5.6 }, { 135, -46.6, 5.6 }, { 132, -46.6, 5.6 }, { 129, -46.6, 5.6 }, { 126, -46.6, 5.6 }, { 123, -46.6, 5.6 }, { 120, -46.6, 5.6 }, { 117, -46.6, 5.6 }, { 114, -46.6, 5.6 }, { 111, -46.6, 5.6 }, { 108, -46.6, 5.6 }, { 105, -46.6, 5.6 }, { 102, -46.6, 5.6 }, { 99, -46.6, 5.6 }, { 96, -46.6, 5.6 }, { 93, -46.6, 5.6 }, { 90, -46.6, 5.6 }, { 87, -46.6, 5.6 }, { 84, -46.6, 5.6 }, { 81, -46.6, 5.6 }, { 78, -46.6, 5.6 }, { 181, -156.605, 5.6 }, { 181, -153.614, 5.6 }, { 181, -150.622, 5.6 }, { 181, -147.63, 5.6 }, { 181, -144.638, 5.6 }, { 181, -141.646, 5.6 }, { 181, -138.654, 5.6 }, { 181, -135.663, 5.6 }, { 181, -132.671, 5.6 }, { 181, -129.679, 5.6 }, { 181, -126.687, 5.6 }, { 181, -123.695, 5.6 }, { 181, -120.703, 5.6 }, { 181, -117.712, 5.6 }, { 181, -114.72, 5.6 }, { 181, -111.728, 5.6 }, { 181, -108.736, 5.6 }, { 181, -105.744, 5.6 }, { 181, -102.752, 5.6 }, { 181, -99.761, 5.6 }, { 181, -96.769, 5.6 }, { 181, -93.777, 5.6 }, { 181, -90.785, 5.6 }, { 181, -87.793, 5.6 }, { 181, -84.801, 5.6 }, { 181, -81.81, 5.6 }, { 181, -78.818, 5.6 }, { 181, -75.826, 5.6 }, { 181, -72.834, 5.6 }, { 181, -69.842, 5.6 }, { 181, -66.85, 5.6 }, { 181, -63.859, 5.6 }, { 181, -60.867, 5.6 }, { 181, -57.875, 5.6 }, { 181, -54.883, 5.6 }, { 181, -51.891, 5.6 }, { 181, -48.899, 5.6 }, { 181, -45.907, 5.6 }, { 181, -42.916, 5.6 }, { 181, -39.924, 5.6 }, { 181, -36.932, 5.6 }, { 181, -33.94, 5.6 }, { 181, -30.948, 5.6 }, { 181, -27.956, 5.6 }, { 181, -24.965, 5.6 }, { 181, -21.973, 5.6 }, { 181, -18.981, 5.6 }, { 181, -15.989, 5.6 }, { 181, -12.997, 5.6 } },
	stair = { { 181, -121.8, 5 }, { 183.765, -120.671, 5 }, { 186.529, -119.541, 5 }, { 189.294, -118.412, 5 }, { 192.059, -117.282, 5 }, { 194.824, -116.153, 5 }, { 197.588, -115.024, 5 }, { 200.353, -113.894, 5 }, { 203.118, -112.765, 5 }, { 205.882, -111.635, 5 }, { 208.647, -110.506, 5 }, { 211.412, -109.376, 5 }, { 214.176, -108.247, 5 }, { 216.941, -107.118, 5 }, { 219.706, -105.988, 5 }, { 222.471, -104.859, 5 }, { 225.235, -103.729, 5 }, { 228, -102.6, 5 }, { 228, -104.52, 5 }, { 228, -107.4, 5 }, { 228, -110.28, 5 }, { 228, -113.16, 5 }, { 228, -116.04, 5 }, { 228, -118.92, 5 }, { 228, -121.8, 5 } },
}

local LOOK: any = { -- lit = how much of the painted light shows at night (to be judged in the game)
	NHL = { C = "hall", lit = 0.34 }, NKT = { C = "kit", mask = "kit_e", lit = 1.4 },
}
local FRAME = CFrame.fromMatrix(V(27215.6, 54.58, 30211.9), V(0.96044, 0, -0.27851), Vector3.yAxis, V(0.27851, 0, 0.96044))
-- five real lamps without shadows: a, h, b, range, brightness
local LAMP = { { 174, 7, -36, 40, 0.8 }, { 112, 7, -46, 46, 0.7 }, { 226, 7, -46, 46, 0.7 }, { 112, 7, -144, 46, 0.7 }, { 214, 7, -144, 46, 0.7 } }
-- what today's hall shows and the new one shows itself
local GONE: any = {}
for _, n in { "Column", "ColumnBand", "Band", "Lines", "WheelStop", "SprinklerMain", "Duct", "Light", "LightStrip", "ExitSign", "Walkway", "WalkwayBar" } do GONE[n] = true end
local STAY: any = {}
for _, n in { "Slab", "SlabEast", "WallN", "WallW", "WallE", "WallS", "Floor", "Apron", "LiftSign" } do STAY[n] = true end
local function hotel(): any return (workspace :: any).Yangon1to1.Landmarks:FindFirstChild("NovotelYangonMax") end
local function hall(): any local h = hotel() return h and h:FindFirstChild("CarPark") end
local function store(): Instance
	local s = SS:FindFirstChild(OLD)
	if not s then
		s = Instance.new("Folder")
		s.Name, s.Parent = OLD, SS
	end
	return s
end
local function park(i: Instance)
	local h = Instance.new("ObjectValue")
	h.Name, h.Value, h.Parent = i.Name, i.Parent, store()
	i.Parent = h
end
local function sort(): ({ any }, { string })
	local go, other = {}, {}
	for _, d in hall():GetChildren() do
		if GONE[d.Name] or d:IsA("Model") then table.insert(go, d) elseif not STAY[d.Name] then table.insert(other, d.Name) end
	end
	return go, other
end
-- the south wall must be open between a 160 and 188 (NovotelMax35 does that)
local function opened(): boolean
	for _, d in hall():GetChildren() do
		if d.Name == "WallS" and d:IsA("BasePart") then
			local l = d.CFrame:PointToObjectSpace((FRAME * CFrame.new(174, 3, -17.5)).Position)
			if math.abs(l.X) < d.Size.X / 2 and math.abs(l.Z) < 3 + d.Size.Z / 2 then return false end
		end
	end
	return true
end
local function missing(): { string }
	local miss = {}
	for k, v in IDS do if v == 0 then table.insert(miss, "id " .. k) end end
	if not hall() then table.insert(miss, "Landmarks.NovotelYangonMax.CarPark") elseif not opened() then table.insert(miss, "the opening in the south wall: NovotelMax35 first") end
	return miss
end
function M.look(): string
	local miss = missing()
	if not hall() then return "missing: " .. table.concat(miss, ", ") end
	local go, other = sort()
	return ("missing: %s\n%d old pieces of the hall go\nnot known, they stay, look at them: %s"):format(#miss == 0 and "nothing" or table.concat(miss, ", "), #go, #other == 0 and "none" or table.concat(other, ", "))
end
local function dress(d: any, name: string)
	local e = MESH[name]
	local l = LOOK[e[3]]
	d.Name, d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.CastShadow = name, true, false, false, false, false
	d.CollisionFidelity, d.RenderFidelity, d.DoubleSided = Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise, false
	d.Size, d.CFrame, d.TextureID = V(unpack(e[2])), CFrame.new(unpack(e[1])), ""
	d.Material, d.Color = Enum.Material.SmoothPlastic, C(255, 255, 255)
	for _, x in d:GetChildren() do if x:IsA("SurfaceAppearance") then x:Destroy() end end
	local s: any = Instance.new("SurfaceAppearance")
	s.ColorMap = "rbxassetid://" .. IDS[l.C]
	s.EmissiveMaskContent, s.EmissiveStrength = Content.fromUri("rbxassetid://" .. IDS[l.mask or l.C]), l.lit
	s.Parent = d
end
local function solid(name: string, size: Vector3, cf: CFrame, into: Instance): Part
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch, p.CastShadow, p.Transparency, p.Material = name, true, false, false, 1, Enum.Material.Concrete
	p.Size, p.CFrame, p.Parent = size, cf, into
	return p
end
function M.go(): string
	if SS:FindFirstChild(OLD) or hotel():FindFirstChild(NAME) then return "already in: M.undo() first" end
	local miss = missing()
	if #miss > 0 then return "nothing changed, missing: " .. table.concat(miss, ", ") end
	local a, new = IS:LoadAsset(IDS.rooms), {}
	for _, d in a:GetDescendants() do if d:IsA("MeshPart") then new[d.Name] = d end end
	for k in MESH do if not new[k] then a:Destroy() return "nothing changed, no mesh " .. k end end
	local go = sort()
	store()
	for _, d in go do park(d) end
	local top, near = Instance.new("Model"), Instance.new("Model")
	top.Name, near.Name = NAME, "Hall"
	near:SetAttribute("Center", (FRAME * CFrame.new(164, 4, -102)).Position)
	near:SetAttribute("Range", 230)
	near:SetAttribute("NoScale", true)
	near.Parent = top
	for k, e in MESH do
		dress(new[k], k)
		for _, q in e[4] do
			local d = new[k]:Clone()
			d.CFrame += V(q[1], 0, q[2])
			d.Parent = near
		end
	end
	for _, q in LAMP do
		local p = solid("Lamp", V(0.2, 0.2, 0.2), FRAME * CFrame.new(q[1], q[2], q[3]), near)
		p.CanCollide, p.CanQuery = false, false
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = q[4], q[5], C(240, 245, 252), false, p
		CS:AddTag(l, "LODLight")
	end
	local walls = Instance.new("Model")
	walls.Name, walls.Parent = "Walls", top
	for _, q in BOX do solid(q[1], V(q[5], q[6], q[7]), FRAME.Rotation + V(q[2], q[3], q[4]), walls) end
	a:Destroy()
	top.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CS:AddTag(near, "LOD")
	top.Parent = hotel()
	return ("%s in, %d old pieces parked. Now M.check()"):format(NAME, #go)
end
function M.check(): string
	local top, bad, points = hotel():FindFirstChild(NAME), {}, 0
	if not top then return "not built" end
	local rp, op = RaycastParams.new(), OverlapParams.new()
	rp.RespectCanCollide, op.RespectCanCollide = true, true
	for name, way in ROUTE do
		local car, last = name == "drive", nil
		for i, q in way do
			points += 1
			local p = (FRAME * CFrame.new(q[1], 0, q[2])).Position
			local h = workspace:Raycast(p + V(0, 2.5, 0), V(0, -5, 0), rp)
			if not h then table.insert(bad, ("%s: no floor at a %.0f b %.0f"):format(name, q[1], q[2])) continue end
			if math.abs(h.Position.Y - p.Y) > 0.3 then table.insert(bad, ("%s: floor %.2f off at a %.0f b %.0f (%s)"):format(name, h.Position.Y - p.Y, q[1], q[2], h.Instance:GetFullName())) end
			if last and math.abs(h.Position.Y - last) > 0.45 then table.insert(bad, ("%s: step at a %.0f b %.0f"):format(name, q[1], q[2])) end
			last = h.Position.Y
			local nx = way[math.min(i + 1, #way)]
			local d = (FRAME * CFrame.new(nx[1], 0, nx[2])).Position - p
			d = if d.Magnitude > 0.01 then d.Unit else FRAME.LookVector
			local from, tall = h.Position + V(0, (if car then 1.5 else 1.9) + q[3] / 2, 0), q[3]
			for _, x in workspace:GetPartBoundsInBox(CFrame.lookAt(from, from + d), V(if car then 7 else 2, tall, if car then 2 else 1), op) do
				table.insert(bad, ("%s: %s in the way at a %.0f b %.0f"):format(name, x:GetFullName(), q[1], q[2])) break
			end
		end
	end
	return (#bad == 0 and "FINE" or "WRONG:\n" .. table.concat(bad, "\n", 1, math.min(#bad, 25))) .. (" (%d points)"):format(points)
end
function M.undo(): string
	local top, s = hotel():FindFirstChild(NAME), SS:FindFirstChild(OLD)
	if top then top:Destroy() end
	if not s then return "nothing to undo" end
	local k = 0
	for _, h: any in s:GetChildren() do for _, x in h:GetChildren() do x.Parent = h.Value k += 1 end end
	s:Destroy()
	return k .. " old pieces back"
end
return M
