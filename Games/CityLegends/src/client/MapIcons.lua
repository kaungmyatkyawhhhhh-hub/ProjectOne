--[[
	MapIcons (client, 1 Jan 2027, owner: "i dont like the icons, it should be like jailbreak icons in the map"): our own full-colour
	pictures for both maps and the filter row. One sheet, 128 px a picture, 8 across, drawn by tools/map/make_sheet.py. A robbery has
	three: name = open, name_busy = red, name_closed = grey with a clock.
	MapIcons.set(img, "bank", "busy")
]]
local MapIcons = {}
MapIcons.SHEET = "rbxassetid://102645247545400" -- (apply.py --sheet writes the uploaded picture's id here)
MapIcons.CELL = {
	bank = 0, bank_busy = 1, bank_closed = 2, gem = 3, gem_busy = 4, gem_closed = 5,
	drop = 6, drop_busy = 7, drop_closed = 8, atm = 9, atm_busy = 10, atm_closed = 11,
	truck = 12, truck_busy = 13, truck_closed = 14, lights = 15, lights_busy = 16, lights_closed = 17,
	police = 18, prison = 19, hideout = 20, guns = 21, home = 22, cars = 23,
	fuel = 24, mall = 25, pagoda = 26, bridge = 27, hall = 28, park = 29,
	hotel = 30, service = 31, customs = 32, camera = 33, ramp = 34, board = 35,
	crate = 36, race = 37, tower = 38, realty = 39, gift = 40, pin = 41,
	parcel = 42, taxi = 43, bus = 44, cafe = 45, tea = 46, epc = 47,
	fire = 48, janitor = 49, key = 50, valet = 51,
} :: { [string]: number }

function MapIcons.set(img: any, name: string, state: string?)
	local cell = (if state then MapIcons.CELL[name .. "_" .. state] else nil) or MapIcons.CELL[name] or MapIcons.CELL.pin
	img.Image = MapIcons.SHEET
	img.ImageRectSize = Vector2.new(128, 128)
	img.ImageRectOffset = Vector2.new(cell % 8 * 128, cell // 8 * 128)
end

return MapIcons
