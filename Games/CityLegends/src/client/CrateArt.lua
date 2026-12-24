-- the crate pictures: one sheet (tools/market/crate_art.py makes it, 2 x 2 cells of 512 x 416). Upload the sheet and put
-- its id here. While it is "" the crate cards show the front of the container, drawn by MarketKit.container.
-- at = { x, y, w, h } in the sheet: a container without the empty room round it; Car = the white car of the "?" tiles
return {
	sheet = "rbxassetid://105114144892309",
	at = { Basic = { 0, 84, 512, 332 }, Premium = { 512, 84, 512, 332 }, Skyfreight = { 0, 500, 512, 332 }, Car = { 544, 448, 448, 182 } },
}
