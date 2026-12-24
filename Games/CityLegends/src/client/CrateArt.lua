-- the crate pictures: one sheet (tools/market/crate_art.py makes it, 2 x 2 cells of 512 x 416). Upload the sheet and put
-- its id here. While it is "" the crate cards show the front of the container, drawn by MarketKit.container
return {
	sheet = "",
	cell = { 512, 416 },
	at = { Basic = { 0, 0 }, Premium = { 1, 0 }, Skyfreight = { 0, 1 } },
}
