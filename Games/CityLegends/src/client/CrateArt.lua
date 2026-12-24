-- the crate pictures: one sheet of 1024 x 1024 (tools/market/crate_art.py makes it from renders of our own container,
-- tools/market/container). A new sheet needs its new id here.
-- at = { x, y, w, h } in the sheet: the three containers, Car = the dark car of the "?" tiles (all in their own colours),
-- Glow, Flare, Spill (light on the ground), Dust and Spark are white: tint them
return {
	sheet = "rbxassetid://74059688495978",
	at = {
		Basic = { 0, 0, 512, 332 },
		Premium = { 512, 0, 512, 332 },
		Skyfreight = { 0, 336, 512, 332 },
		Car = { 516, 340, 504, 290 },
		Glow = { 0, 672, 352, 352 },
		Flare = { 356, 672, 320, 320 },
		Spill = { 680, 672, 344, 180 },
		Dust = { 680, 856, 200, 168 },
		Spark = { 884, 856, 140, 24 },
	},
	-- the 3D container of the opening (tools/market/container/container.glb): ReplicatedStorage[kit] holds its 9 MeshParts.
	-- box = each one's middle and size, x, y, z: the doors at z 0 look to +Z, the ground is y 0. hinge = the doors turn round
	-- the upright line at x +-hinge[1], z -hinge[2] (the pins stand in front of the posts: further in, the hinges cut
	-- through the post and show inside). room = { floor y, back wall z } inside it
	kit = "CrateKit",
	box = {
		Frame = { 0, 4.4, -10.3, 8.38, 8.8, 20.68 },
		Trim = { 0, 4.4, 0.075, 8.094, 8.568, 0.05 },
		Walls = { 0, 4.6, -10.5, 8.18, 8.2, 20 },
		Inside = { 0, 4.51, -10.16, 7.62, 7.78, 20.08 },
		DoorL = { -1.785, 4.38, -0.24, 3.49, 7.52, 0.28 },
		SteelL = { -2.035, 4.42, 0.13, 3.99, 8.12, 0.34 },
		DoorR = { 1.785, 4.38, -0.24, 3.49, 7.52, 0.28 },
		SteelR = { 2.035, 4.42, 0.13, 3.99, 8.12, 0.34 },
		Ground = { 0, 0, -1, 56, 0.05, 56 },
	},
	hinge = { 4, -0.12 },
	room = { 0.62, -20 },
	-- the opening's surfaces (MaterialVariants): painted steel, and our wet concrete (tools/market/container/WetFloor.luau
	-- makes it in the place). sky = the lamps that paint and glass mirror there, a sky of our own (wet_floor.py)
	steel = "YgnSteelPainted",
	floor = "CrateWetConcrete",
	sky = { up = "rbxassetid://127006218364368", side = "rbxassetid://105331256429489", down = "rbxassetid://78315596455636" },
}
