--[[
	TravelSpots (shared)
	The places the main menu's world map shows and fast travels to (owner, 2026-11-02): each venue
	(WestLayout.places: Rider Auto, Optima Werkz, the bank, the towers, the hotel, Legends Rewards,
	the gem showcase, and Monaco's own spots), Legends Realty, the races' starts and the delivery
	dispatches. Each spot: an id, a name, its symbol (MenuArt.venues), a line on what you do there,
	and where you arrive: on the road outside, facing the way on (cf). Your own house is added by the
	server (Houses.homeSpot); its id is "home".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local WestLayout = require(Shared:WaitForChild("WestLayout"))
local ActivityData = require(Shared:WaitForChild("ActivityData"))

local TravelSpots = {}

-- at: where its sign lies on the map (nil = at cf); look = a sight: a waypoint, no fast travel; big = its name shows first
export type Spot = { id: string, name: string, icon: string, info: string, cf: CFrame, at: Vector3?, look: boolean?, big: boolean? }

local INFO = {
	dealership = "Buy new cars, test drive them",
	customs = "Paint, wheels and tuning",
	bank = "The vault: rob it, if you dare",
	tower = "The penthouse: visitors welcome",
	hotel = "Suites and the valet",
	pagoda = "A pagoda: please drive slowly",
	bridge = "The bridge over the Yangon River",
	hall = "A landmark of Yangon",
	park = "Green space in the city",
	mall = "A shopping mall",
	base = "Bring your loot here: 10% more, and nobody can catch you inside",
	guns = "Buy a gun once, take it back for free",
	rewards = "Daily rewards, gifts and wheel spins",
	gems = "Rare gems and flex items",
	realty = "Buy a house, pick a lot",
	hairpin = "The roof terrace over the Grand Hairpin",
	race = "Race the clock or other players",
	delivery = "Pick up delivery jobs",
	palace = "The old town on the rock",
	stadium = "The bay's stadium",
	harbour = "The harbour front",
	marina = "Park by the yachts",
	ygn_optima = "The car meet: tuners and supercars",
	ygn_novotel = "The hotel by the Pyay Road flyover",
	ygn_mmplaza = "The big mall and its towers",
	ygn_roundabout = "Round the Hanthawaddy Roundabout",
	ygn_newroad = "The flyover on New Road",
	ygn_university = "Down University Avenue",
	highway = "Mountain bends and long straights",
	lookout = "A view over the whole bay",
	home = "Your house",
	service = "Oil, tyres, brakes, engine and body repair",
	police = "Patrol cars start here. Caught robbers sit in its jail",
	taxi = "Taxi drivers start here",
	fuel = "Fuel, fast chargers and a car wash",
	ggfest = "GG Gaming Fest, 21-22 Nov: the GG Quest",
}

local function iconFor(id: string): string
	if string.sub(id, 1, 6) == "tower_" then
		return "tower"
	end
	local map = { ygn_optima = "race", ygn_novotel = "hotel", ygn_mmplaza = "harbour", ygn_roundabout = "lookout", ygn_newroad = "lookout", ygn_university = "lookout", y1_mmplaza = "mall", y1_sedona = "hotel", y1_roundabout = "lookout", y1_kabaaye = "pagoda", y1_sule = "pagoda", y1_bogyoke = "mall", y1_botataung = "pagoda", ggfest = "race", old_rock = "palace", mountain = "lookout", stadium = "stadium", harbour = "harbour", dealership = "dealership", customs = "customs", bank = "bank", hotel = "hotel", rewards = "rewards", gems = "gems", beach = "beach" }
	return map[id] or "harbour"
end

local cache: { Spot }? = nil

function TravelSpots.list(): { Spot }
	if cache then
		return cache
	end
	local list: { Spot } = {}
	for _, pl in WestLayout.places() do
		local icon = iconFor(pl.id)
		table.insert(list, { id = pl.id, name = pl.name, icon = icon, info = INFO[pl.id] or INFO[icon] or "", cf = pl.cf, big = icon == "pagoda" or icon == "mall" })
	end
	local realty = if Config.MadeUpVenues then WestLayout.rivieraSite("realty") else nil
	if realty then
		-- (the pavilion's own lot is smaller than a venue's: its size from the site)
		local site = WestLayout.siteData("realty")
		local depth = if site and type(site.size) == "number" then site.size else WestLayout.Lot
		table.insert(list, { id = "realty", name = "Legends Realty", icon = "realty", info = INFO.realty, cf = WestLayout.kerbFor(realty, depth) })
	end
	-- (2026-11-04) the marina car park on the harbour's east quay (Workspace.Riviera.Marina)
	local riv = workspace:FindFirstChild("Riviera")
	if riv and riv:FindFirstChild("Marina") then
		local at = Vector3.new(13990, 8, 742)
		table.insert(list, { id = "marina", name = "Marina Parking", icon = "harbour", info = INFO.marina, cf = CFrame.lookAt(at, at + Vector3.new(0.608, 0, 0.794)) })
	end
	-- (2026-11-04) the Grand Hairpin Hotel: on its drive, facing the door
	if riv then
		local at = Vector3.new(10670, 40.5, 750)
		table.insert(list, { id = "hairpin_hotel", name = "Grand Hairpin Hotel", icon = "hotel", info = INFO.hairpin, cf = CFrame.lookAt(at, at + Vector3.new(-1, 0, 0)) })
	end
	-- (2026-11-04) the Riviera Highway (the mountain highway west of the town): its valley straight
	local okH, hw = pcall(function()
		return require(script.Parent:WaitForChild("RivieraHighway", 2)) :: any
	end)
	if riv and okH and type(hw) == "table" and hw.spot then
		table.insert(list, { id = "highway", name = "Riviera Highway", icon = "lookout", info = INFO.highway, cf = CFrame.lookAt(hw.spot.at + Vector3.new(0, 3, 0), hw.spot.at + Vector3.new(0, 3, 0) + hw.spot.dir) })
	end
	-- (2026-11-06) all the races start from the Racing Hub
	if Config.MadeUpVenues or Config.activeMap() ~= "Yangon" then
		table.insert(list, { id = "racing_hub", name = Config.Activities.Hub.Name, icon = "race", info = INFO.race, cf = ActivityData.hubSpot or Config.Activities.Hub.Spot })
	else
		-- (1 Jan 2027) each race starts on its own street: 25 studs before its ring, facing it
		for _, r in ActivityData.races do
			local at = r.ring - r.startDir * 25 + Vector3.new(0, 3, 0)
			table.insert(list, { id = "race_" .. r.id, name = r.name, icon = "race", info = INFO.race, cf = CFrame.lookAt(at, at + r.startDir) })
		end
	end
	-- (2026-11-07) Legends Service and the Riviera Fuel stations
	for _, w in (Config :: any).Service.Places do -- (1 Jan 2027: the real workshops)
		table.insert(list, { id = w.id, name = w.name, icon = "service", info = INFO.service, cf = w.arrive })
	end
	for _, st in (Config :: any).Fuel.Stations do
		-- (only the stations of a map in the place: Monaco's are kept in ServerStorage since Yangon step 11)
		local here = workspace:FindFirstChild(Config.mapAt(st.arrive.Position))
		if here then
			table.insert(list, { id = st.id, name = st.name, icon = "fuel", info = INFO.fuel, cf = st.arrive })
		end
	end
	-- (1 Jan 2027) every showroom sells cars
	if Config.activeMap() == "Yangon" then
		for _, room in require(Shared:WaitForChild("Showrooms")).List do
			table.insert(list, { id = room.id, name = room.name, icon = "dealership", info = INFO.dealership, cf = room.arrive })
		end
	end
	-- (1 Jan 2027) the landmarks and the malls (shared/MapPlaces)
	if Config.activeMap() == "Yangon" then
		for i, m in require(Shared:WaitForChild("MapPlaces")).List do
			table.insert(list, { id = "sight_" .. i, name = m.name, icon = m.kind, info = if m.kind == "hotel" then "A hotel of Yangon" else INFO[m.kind] or "", cf = CFrame.new(m.road), at = m.at, look = true, big = m.big })
		end
	end
	-- (26 Dec) the City Police station with the jail
	local JailData = require(Shared:WaitForChild("JailData"))
	if JailData.On and Config.activeMap() == "Yangon" then
		table.insert(list, { id = "police", name = JailData.Name, icon = "police", info = INFO.police, cf = JailData.Arrive })
		table.insert(list, { id = "taxirank", name = "Taxi Rank", icon = "taxi", info = INFO.taxi, cf = JailData.spot(-190, 0.12, -1, -1, 0) })
	end
	-- (the dispatch's own spot on the pavement: CityLayout's lane search only knows the old city)
	for k, dsp in ActivityData.dispatch do
		table.insert(list, { id = "job_" .. k, name = dsp.name, icon = "delivery", info = INFO.delivery, cf = CFrame.new(dsp.pos) })
	end
	cache = list
	return list
end

function TravelSpots.get(id: string): Spot?
	for _, s in TravelSpots.list() do
		if s.id == id and not s.look then -- (the server travels to these)
			return s
		end
	end
	return nil
end

TravelSpots.INFO = INFO

return TravelSpots
