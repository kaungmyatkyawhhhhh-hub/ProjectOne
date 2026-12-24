-- the crate pictures: one sheet of 1024 x 1024 (tools/market/crate_art.py makes it from renders of our own container,
-- tools/market/container). A new sheet needs its new id here.
-- at = { x, y, w, h } in the sheet: the three containers, Car = the dark car of the "?" tiles (all in their own colours),
-- Glow, Flare, Spill (light on the ground), Dust and Spark are white: tint them
return {
	sheet = "rbxassetid://105114144892309",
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
}
