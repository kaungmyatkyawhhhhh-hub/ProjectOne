--!strict
--[[
	PlaceUses (shared, 1 Jan 2027, owner: "the stores / cafes / the places in malls that are used for a purpose should be
	interactable"): every shop front of our two malls with a real use, one prompt each. Written from the map data by
	the spot lists of build/swarm33/jobs; pos = before the front, on that floor.
	  * eat: buys the ONE thing of the place for cash, into your hand (server/Places, client/PlacesClient); no page, nowhere twice
	  * gems: the gem shop's own page; homes: the furniture and homes page; work: takes the cafe job
	Only shop windows, on purpose without a prompt, because the game has nothing for them: clothes, shoes, watches, glasses, scent,
	phones, flowers, books, salon, kids. The bank counters belong to the robberies. Off = On here.
]]
local P = { On = true, Reach = 14, Every = 4 } -- studs; seconds between two buys

export type Place = { id: string, name: string, pos: Vector3, use: string, label: string?, price: number?, look: string? }
-- label: the English words on the prompt (LangUI finds the Burmese ones in Strings) | look: the thing of ReplicatedStorage.WorkKit in the hand
P.List = {
	{ id = "gems", name = "FOREVER GEMS", pos = Vector3.new(34758.7, 43.41, 27317.0), use = "gems" },
	{ id = "beanleaf", name = "The Coffee Bean & Tea Leaf", pos = Vector3.new(34853.9, 43.41, 27377.4), use = "eat", label = "Latte", price = 120, look = "Coffee" },
	{ id = "market", name = "marketplace by City Mart", pos = Vector3.new(34868.7, 59.91, 27349.3), use = "eat", label = "Cola", price = 60, look = "Glass" },
	{ id = "spicy", name = "The Spicy House", pos = Vector3.new(34868.7, 89.91, 27317.0), use = "eat", label = "Spicy curry", price = 180, look = "Bowl" },
	{ id = "fish", name = "The Manhattan FISH MARKET", pos = Vector3.new(34853.9, 89.91, 27289.0), use = "eat", label = "Fish and rice", price = 240, look = "Bowl" },
	{ id = "canyon", name = "BLACK CANYON COFFEE", pos = Vector3.new(34828.4, 89.91, 27272.8), use = "eat", label = "Black coffee", price = 110, look = "Coffee" },
	{ id = "janjan", name = "JanJanJan", pos = Vector3.new(34799.0, 89.91, 27272.8), use = "eat", label = "Ramen", price = 210, look = "Bowl" },
	{ id = "gong", name = "Gong cha", pos = Vector3.new(34773.5, 89.91, 27289.0), use = "eat", label = "Bubble tea", price = 130, look = "Tea" },
	{ id = "kokofu", name = "Ko Ko Fu", pos = Vector3.new(34758.7, 89.91, 27317.0), use = "eat", label = "Fried rice", price = 170, look = "Bowl" },
	{ id = "kfc", name = "KFC", pos = Vector3.new(34758.7, 89.91, 27349.3), use = "eat", label = "Fried chicken", price = 190, look = "Box" },
	{ id = "pizza", name = "The Pizza Company", pos = Vector3.new(34799.0, 89.91, 27393.6), use = "eat", label = "Pizza slice", price = 220, look = "Box" },
	{ id = "thai", name = "THAI EXPRESS", pos = Vector3.new(34828.4, 89.91, 27393.6), use = "eat", label = "Pad thai", price = 200, look = "Bowl" },
	{ id = "yoo", name = "Yoogane", pos = Vector3.new(34853.9, 89.91, 27377.4), use = "eat", label = "Grilled meat and rice", price = 230, look = "Bowl" },
	{ id = "ykko", name = "YKKO", pos = Vector3.new(34868.7, 89.91, 27349.3), use = "eat", label = "Kyay oh", price = 160, look = "Bowl" },
	{ id = "crumb", name = "CRUMB", pos = Vector3.new(34979.9, 45.35, 25226.3), use = "eat", label = "Croissant", price = 90, look = "Box" },
	{ id = "teahouse", name = "TEA HOUSE", pos = Vector3.new(35007.8, 45.35, 25238.4), use = "eat", label = "Milk tea", price = 70, look = "Tea" },
	{ id = "gelato", name = "GELATO", pos = Vector3.new(35047.2, 45.35, 25171.9), use = "eat", label = "Gelato", price = 100, look = "Cone" },
	{ id = "noodle", name = "NOODLE BAR", pos = Vector3.new(35050.9, 45.35, 25145.2), use = "eat", label = "Mohinga", price = 80, look = "Bowl" },
	{ id = "terrace", name = "ORIGIN COFFEE", pos = Vector3.new(34968.3, 46.05, 25454.3), use = "work" },
	{ id = "juice", name = "JUICE CO", pos = Vector3.new(34952.5, 45.35, 25419.6), use = "eat", label = "Orange juice", price = 110, look = "Glass" },
	{ id = "origin", name = "ORIGIN CAFE", pos = Vector3.new(34997.9, 45.47, 25110.6), use = "eat", label = "Flat white", price = 140, look = "Coffee" },
} :: { Place }
P.ById = {} :: { [string]: Place }
for _, p in P.List do
	P.ById[p.id] = p
end
return P
