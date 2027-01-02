--[[
	JobsData (19 Nov 2026, owner: "u should make jobs like in roblox southwest florida"): the jobs' extra
	tables, kept out of Config.lua (it is at pack_sync.py's 199,000-byte limit). Config.Jobs keeps the
	ranks, pay and posts; this has what each job does, the job vehicles, the post actions and the
	AFK shift rules. Used by server/Jobs.lua, client/JobsClient.lua and client/MainMenu.lua (JOBS tab).
]]

return {
	-- one line per job for the JOBS tab: what you do there
	What = {
		delivery = "Pick up parcels at the dispatch rings and drop them across town.",
		taxi = "Drive to the pickup, then take the fare where they want to go.",
		bus = "Drive the YBS line: stop at each of the 7 real bus stops.",
		police = "Get close to wanted players and hold E to arrest them.",
		tea = "Stand at the counter. Serve customers for tips.",
		fuel = "Work the pumps. Fill customers' tanks for tips.",
		cafe = "Hear the order, mix it, pour to the line, carry it to the table.",
		epc = "Dark street! Find the dead fuse, bring the lamps back.",
		fire = "Take a call, aim the hose, save what burns.",
		valet = "Park the guests' cars without a scratch. Carry bags.",
		janitor = "Mop, throw, scrape: clean the floor before the inspector.",
		dealer = "Find his car, take him for a drive, make the deal.",
		mall = "Work the boutique counter. Serve shoppers for tips.",
	},
	-- the same in a few words, for the tall cards (4 jobs or fewer)
	Short = {
		delivery = "Carry parcels across town",
		taxi = "Take people where they go",
		police = "Catch wanted players",
		tea = "Serve tea for tips",
		cafe = "Mix, pour, carry",
		epc = "Find the dead fuse",
		fire = "Put the fires out",
		janitor = "Mop, throw, scrape",
		dealer = "Find his car, make the deal",
		valet = "Park cars, carry bags",
	},
	-- field jobs' vehicles: an existing car re-painted (fictional livery, no logos), driven only by the
	-- job holder (it is their car slot), gone when they quit. The car's model must have Customs paint
	-- parts (Body_Paint*): the Apex Regent Sport (toyoka_crown) has none and stayed white. shortcut: the
	-- YBS "bus" is the Grand Lounge van, no bus model exists yet; give it a real bus body when one is imported
	Vehicles = {
		bus = { car = "toyoka_alfard", label = "YBS VAN", look = { paint = { 238, 238, 232 }, accent = { 196, 36, 44 }, finish = "gloss", plate = "YBS 36" } },
		taxi = { car = "toyoka_chaser", label = "TAXI", look = { paint = { 236, 186, 34 }, accent = { 24, 24, 26 }, finish = "gloss", plate = "TAXI" } },
		epc = { car = "toyoka_alfard", label = "EPC VAN", look = { paint = { 232, 234, 232 }, accent = { 30, 92, 168 }, finish = "gloss", plate = "EPC" } },
		-- (2 Jan 2027) the rank picks the car (JobRules.vehicle): `from` = from this rank on. No look: the paint is in their picture.
		-- The red van comes when the model is not in ReplicatedStorage.CarModels
		fire = { car = "toyoka_alfard", label = "FIRE VAN", look = { paint = { 186, 12, 12 }, accent = { 240, 240, 236 }, finish = "gloss", plate = "FIRE" }, byRank = {
			{ from = 1, car = "fire_rescue", label = "RESCUE PICK-UP" },
			{ from = 3, car = "fire_pumper", label = "FIRE ENGINE" },
			{ from = 5, car = "fire_ladder", label = "LADDER TRUCK" },
		} },
		police = { car = "toyoka_chaser", label = "PATROL CAR", look = { paint = { 244, 246, 250 }, accent = { 28, 56, 138 }, finish = "gloss", plate = "POLICE" }, byRank = {
			-- (2 Jan 2027, owner: "police can have police toyota mark 2 car, police toyota crown, police toyota hilux") the last one reached comes by itself,
			-- CARS > TEAM picks another
			{ from = 1, car = "police_hilux", label = "POLICE PICK-UP" },
			{ from = 1, car = "police_mark2", label = "PATROL CAR" },
			{ from = 4, car = "police_crown", label = "COMMAND CAR" },
		} },
	},
	VehicleCooldown = 10, -- seconds between two job vehicle spawns
	-- post actions (a prompt at the post, only for the job holder on duty): an NPC customer for a small
	-- tip; at the fuel post a real player's car stopped at the pumps pays double and gets its tank filled
	Serve = {
		tea = { action = "Serve tea", object = "Customer" },
		fuel = { action = "Fill a tank", object = "Pump", car = true },
		mall = { action = "Serve a shopper", object = "Counter" },
	},
	ServeTip = 40, -- x rank pay and Double Pay
	ServeXp = 5,
	ServeCooldown = 20,
	ServeCarRange = 40, -- studs from the fuel post: a player's car there counts as a customer
	-- posts are AFK jobs (owner, 19 Nov): no daily cap. After ShiftCheck seconds in a row at the post a
	-- "Still on shift?" card comes up; no tap in ShiftAnswer seconds: off duty until KEEP WORKING
	ShiftCheck = 2 * 60 * 60,
	ShiftAnswer = 5 * 60,
	-- auto-rejoin before Roblox's 20-minute idle kick, only for a player on duty at a post. NOT officially
	-- approved by Roblox: watch moderation
	RejoinIdle = math.huge, -- (24 Dec: OFF for the first public weeks, Roblox never said yes or no to it; 18 * 60 brings it back) Players.LocalPlayer.Idled's seconds (it fires every ~2 min: 18 is the last before 20)
	RejoinTries = 3,
	RejoinMaxAge = 300, -- teleport data older than this is ignored
}
