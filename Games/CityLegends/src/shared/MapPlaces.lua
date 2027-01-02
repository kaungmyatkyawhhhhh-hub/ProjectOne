--[[
	MapPlaces (shared; 1 Jan 2027, owner: "landmarks like shwedagon pagoda, dala bridge should show on the map too", "malls should be on
	map too"). Names and spots: OpenStreetMap (tools/yangon/city/map_places.py makes the lines and the signs' picture). `at` = where its
	sign lies on the map, `road` = where a waypoint leads. `big` = its name shows first. Used by TravelSpots (the menu's map) and Minimap.
]]
export type Place = { name: string, kind: string, big: boolean, at: Vector3, road: Vector3 }
local MapPlaces = {}
-- the signs of our own (white, the kit's outline): 128 px each. A mall is the kit's bag, a hotel the kit's key
MapPlaces.SHEET = "rbxassetid://116063914182490"
MapPlaces.CELL = { pagoda = 0, bridge = 1, hall = 2, park = 3 } :: { [string]: number }
MapPlaces.COLOR = {
	pagoda = Color3.fromRGB(255, 205, 80),
	bridge = Color3.fromRGB(120, 200, 255),
	hall = Color3.fromRGB(196, 176, 150),
	park = Color3.fromRGB(110, 200, 120),
	mall = Color3.fromRGB(255, 130, 200),
	hotel = Color3.fromRGB(255, 200, 120),
	base = Color3.fromRGB(255, 120, 70),
	guns = Color3.fromRGB(214, 92, 84),
} :: { [string]: Color3 }
-- signs from the kit (client/PackKit)
MapPlaces.ICON = { mall = "bag", hotel = "key", base = "garage", guns = "crate" } :: { [string]: string }
local function P(name: string, kind: string, big: number, x: number, z: number, rx: number, ry: number, rz: number): Place
	return { name = name, kind = kind, big = big == 1, at = Vector3.new(x, ry, z), road = Vector3.new(rx, ry, rz) }
end
MapPlaces.List = {
	P("Shwedagon Pagoda", "pagoda", 1, 33063, 37181, 33715, 113, 36989),
	P("Chaukhtatgyi Pagoda", "pagoda", 1, 37639, 32748, 37750, 65, 32578),
	P("Dala Bridge", "bridge", 1, 31290, 46700, 31500, 12, 45690),
	P("City Hall", "hall", 1, 36330, 44950, 36487, 17, 44958),
	P("Secretariat", "hall", 1, 38250, 44740, 38262, 11, 44388),
	P("Central Station", "hall", 1, 36800, 42700, 36776, 16, 42492),
	P("Strand Hotel", "hall", 0, 37260, 46680, 37291, 29, 46681),
	P("Independence Monument", "hall", 0, 36225, 45552, 35994, 18, 45547),
	P("National Museum", "hall", 0, 30695, 40367, 30562, 57, 40407),
	P("Martyrs' Mausoleum", "hall", 0, 32427, 35820, 32345, 74, 35926),
	P("Yangon University", "hall", 0, 28190, 27750, 28064, 55, 27709),
	P("Karaweik", "hall", 1, 38935, 38217, 38940, 29, 39059),
	P("Central Fire Station", "hall", 0, 35908, 44576, 35953, 16, 44560),
	P("Waziya Cinema", "hall", 0, 36310, 43588, 36261, 37, 43587),
	P("Bogyoke Aung San Stadium", "hall", 0, 36560, 42002, 36274, 33, 42017),
	P("Thuwunna Stadium", "hall", 0, 44949, 29547, 44515, 5, 29453),
	P("Yangon Zoo", "park", 0, 36177, 39142, 36356, 37, 38533),
	P("People's Park", "park", 0, 31500, 37500, 31893, 85, 37349),
	P("Lotte Hotel", "hotel", 0, 29135, 21880, 28683, 57, 21781),
	P("Melia", "hotel", 0, 34690, 27740, 34585, 33, 27726),
	P("Central Boulevard", "mall", 0, 35100, 25250, 34919, 35, 25223),
	P("Junction City", "mall", 1, 34487, 43593, 34491, 29, 43449),
	P("Sule Square", "mall", 1, 35877, 44119, 35826, 29, 44118),
	P("Junction Square", "mall", 1, 27075, 30931, 26754, 54, 31036),
	P("Hledan Center", "mall", 1, 26850, 27927, 26854, 35, 27854),
	P("Times City", "mall", 1, 26400, 31150, 26233, 56, 31400),
	P("Dagon Centre", "mall", 0, 29354, 35266, 29354, 37, 35366),
	P("Taw Win Centre", "mall", 0, 30608, 41617, 30881, 42, 41539),
	P("City Mall St John", "mall", 0, 31372, 42291, 31229, 51, 42342),
	P("Ocean Tamwe", "mall", 0, 39741, 32890, 39748, 25, 32810),
	P("Tamwe Plaza", "mall", 0, 41306, 32965, 41293, 17, 33036),
	P("Gamone Pwint", "mall", 0, 38136, 45950, 38205, 19, 45953),
	P("Yuzana Plaza", "mall", 0, 41466, 38666, 41351, 20, 38564),
	P("United Living Mall", "mall", 0, 40572, 37336, 40507, 35, 37325),
	P("Inno City", "mall", 0, 38754, 18703, 38825, 8, 18828),
	P("Junction Zawana", "mall", 0, 45405, 27456, 45359, 19, 27386),
	P("Waizayantar Center", "mall", 0, 43213, 28544, 43190, 19, 28465),
	P("AKK Shopping Center", "mall", 0, 46479, 26916, 46439, 12, 26838),
	P("City Mall Thingangyun", "mall", 0, 48856, 17168, 48946, 2, 16978),
	P("Culture Valley", "mall", 0, 31660, 37157, 31798, 79, 37101),
} :: { Place }
-- (1 Jan 2027) the robbers' hideout (shared/BaseData) and the gun store in its yard, only while guns are on
table.insert(MapPlaces.List, P("Hideout", "base", 1, 38756, 29680, 38648, 34, 29649))
if (require(script.Parent:WaitForChild("Config")) :: any).Guns.On then
	table.insert(MapPlaces.List, P("GUN STORE", "guns", 1, 38690, 29694, 38667, 34, 29698))
end

return MapPlaces
