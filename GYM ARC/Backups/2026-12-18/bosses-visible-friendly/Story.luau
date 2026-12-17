-- STORY (owner, 1 Nov: "storyline instead of the plain ending ... bullies are harsh ... voice-overs ... every chapter ends on a
-- cliffhanger ... the bullies arm wrestle you and beating one unlocks the next gym"; vault: "2026-11-01 GYM ARC Storyline
-- plan" OWNER DECISIONS). One BULLY per gym, the biggest person in it, each bigger than the last. A chapter per bully:
--   * he stands by his own arm wrestling table (Workspace.StoryTables, attribute Bully = his id) and won't let you pass
--   * once you meet the OLD requirement (Growth Spurt / Alter) he calls you out (a short scene: his voice + captions)
--   * beat him at arm wrestling -> the next gym opens (old requirement AND the bully); lose -> rematch any time
--   * the win ends on a CLIFFHANGER: the next bully's voice, or Coach Dex hiding something
-- Gate rule: a gym needs its old requirement AND its bully beaten. A player who already had a gym when the story came
-- keeps it (data.story.open, set once per save: PlayerData, storyV). The Hall of Fame is never gated (its rule never
-- moves): Vince is the finale and points at it.
-- Server: StoryService (+ ArmWrestleService.StartStory); client: StoryClient. Saved: data.story = { beaten = { [id] = true },
-- open = { [gym] = true }, seen = { ["<id>:<beat>"] = true } }, data.storyV = 1 once the save was checked.
-- Live switch: Creator Hub Configs "Story_Enabled" (default Story.Enabled). Off = the old gym rules, no bullies.
local RunService = game:GetService("RunService")
local LiveSwitches = require(script.Parent.Parent.LiveSwitches)

local Story = {}

Story.Enabled = true
Story.Version = 1 -- data.storyV: the save was checked for gyms it keeps
function Story.On(): boolean
	if RunService:IsStudio() and workspace:GetAttribute("TestStoryOff") == true then return false end
	return LiveSwitches.Get("Story_Enabled", Story.Enabled) == true
end

-- Voices: Roblox text to speech on the player's device (AudioTextToSpeech, like Shared/VFX/TrainerStories). VoiceId from
-- the Roblox list (1 British male, 3 / 5 US male, 7 Australian male, 8 Australian female, 11 host). Pitch in semitones.
Story.Voices = {
	Narrator = { id = "1", pitch = -2, speed = 0.92 },
	Dex = { id = "5", pitch = -4, speed = 0.94 },
	Benny = { id = "3", pitch = 2, speed = 1.08 },
	Coral = { id = "8", pitch = 0, speed = 1.0 },
	Dante = { id = "5", pitch = -3, speed = 0.95 },
	Hank = { id = "7", pitch = -4, speed = 0.92 },
	Magnus = { id = "1", pitch = -6, speed = 0.86 },
	Vince = { id = "11", pitch = -2, speed = 0.97 },
	Flint = { id = "7", pitch = -5, speed = 0.9 },
	Ruby = { id = "3", pitch = 1, speed = 1.15 },
	Onyx = { id = "1", pitch = -7, speed = 0.85 },
}
Story.VoiceVolume = 2.2
-- (owner, 1 Nov: "remove voiceovers in the storyline for now") off: no voice at all, the captions and bubbles stay.
-- true = the TTS voices (and any recordings below) again.
Story.VoicesOn = false
-- (owner, 1 Nov: "the voice overs sound so ai ... sound like voice actors") RECORDED lines: a real voice actor's take,
-- uploaded as audio, plays instead of the text-to-speech. Key = the line exactly as written below, value = its audio
-- asset id. A line with no recording keeps the TTS voice. (The list to record: vault note "GYM ARC Storyline voice
-- lines to record".) e.g. ["Move, twig. These weights are for real lifters."] = "rbxassetid://123456789",
Story.Recorded = {
}
Story.RecordedVolume = 1.4
Story.SpeakerNames = { Dex = "Coach Dex", Narrator = "" }

Story.PromptDistance = 10
Story.MeetDistance = 26 -- studs: the first time you come this close to a bully he speaks (his opening line)
Story.TauntSeconds = 4.5 -- a bubble line over his head

-- Harsh but kid-safe (Roblox Community Standards): trash talk about being small / weak / new, never body-shaming, swearing,
-- threats, family / race / gender. Each line is short (captions on a phone) and under 300 characters (the TTS limit).
-- need: the OLD requirement ({ spurts = n } or { alter = n }); gym = the gym he opens (nil: the finale);
-- height = his height in inches (16 Dec, owner: 'npcs look so huge': bosses 5'6"-5'11", under 6'0"; 60 in = stock Roblox 5'0") (GymGoerService GYM_GIANTS reads it); coins = the first win's reward.
-- scenes: lists of { who, line }; who = a Voices key ("Self" = the bully himself).
Story.Bullies = {
	{
		-- (16 Dec, owner: the bosses become sound-alike gym-bro parodies; the id / statId stay = the save slot) SAM SULKY:
		-- young, quiet, a soft giant bulk who eats between sets. Few words. Our own lines, no catchphrases.
		id = "Benny", name = "Sam Sulky", chapter = 1, title = "THE QUIET BULK", home = "Main", homeName = "the gym",
		gym = nil, gymName = nil, need = { spurts = 1 }, gains = 1.10, zone = "MiddleBench", signature = "Bench", height = 70, coins = 900, statId = "beatBenny",
		meet = { { "Self", "...Move. Eating." }, { "Dex", "Ignore him, kid. Train with me and he'll eat those words." } },
		early = "Growth Spurt first. Then talk.",
		callout = { { "Self", "You? Me? ...Okay." } },
		prematch = "Quick one. Food's getting cold.",
		taunts = { "Too easy. Back to my rice.", "Noodle arms. Eat more.", "Come back after lunch. Lots of lunches." },
		defeat = "...Huh. You got strong. Respect.",
		rematch = "Again? Fine. Then I eat.",
		cliff = { { "Coral", "Beat Sam? Cute. See you, rookie." } },
	},
	{
		-- ZAZZ: the lean aesthetic prince of the mirror lights; party energy, our own words
		id = "Coral", name = "Zazz", chapter = 2, title = "THE AESTHETIC PRINCE", home = "Main", homeName = "the gym",
		gym = nil, gymName = nil, need = { spurts = 5 }, gains = 1.50, zone = "EastCables", signature = "PullUp", height = 67, coins = 1450, statId = "beatCoral",
		meet = { { "Self", "Beat Sam? Cute. Now try the prince." } },
		early = "Hit Growth Spurt 5, then step into my lights.",
		callout = { { "Self", "Growth Spurt 5? Getting shredded, huh?" }, { "Self", "Nobody gets stronger without beating me. Show me that grip." } },
		prematch = "Pose ready? Let's go.",
		taunts = { "Not aesthetic enough. Yet.", "Train more, then come back. Maybe.", "The mirror says I win." },
		defeat = "Okay... you've got grip. You're stronger now: x1.50!",
		rematch = "Back for another photo finish?",
		cliff = { { "Dante", "Zazz too? Beginner's luck." }, { "Dante", "Classic strength is built at the squat rack." } },
	},
	{
		-- CHRIS BUMSTEED: the classic physique, tiny waist, perfect form
		id = "Dante", name = "Chris Bumsteed", chapter = 3, title = "THE CLASSIC", home = "Main", homeName = "the gym",
		gym = nil, gymName = nil, need = { spurts = 10 }, gains = 1.90, zone = "WestRacks", signature = "Squat", height = 69, coins = 2150, statId = "beatDante",
		meet = { { "Self", "Everyone starts tiny. Most of them stay tiny." } },
		early = "Growth Spurt 10 first. That's the classic rule.",
		callout = { { "Self", "I've been watching you. You beat Sam. You beat Zazz." }, { "Self", "Want to get stronger? Go through me." } },
		prematch = "Clean form. Let's see yours.",
		taunts = { "Told you. Most stay tiny.", "My warm-up is heavier than you.", "Cute arm. Come back with a classic one." },
		defeat = "Impossible... You're not tiny anymore.",
		rematch = "A rematch? I like your nerve.",
		cliff = { { "Dex", "You beat Chris? Then Arnie will come for you." }, { "Dex", "Kid... there's something I never told you about Arnie." } },
	},
	{
		-- ARNIE STRONGEGGER: the Golden Era oak who trained with Dex back in the day
		id = "Hank", name = "Arnie Strongegger", chapter = 4, title = "THE GOLDEN OAK", home = "Main", homeName = "the gym",
		gym = nil, gymName = nil, need = { spurts = 15 }, gains = 2.30, zone = "WestPlatforms", signature = "Deadlift", height = 70, coins = 4000, statId = "beatHank",
		meet = { { "Self", "So you're Dex's new project. Back in the golden days, he trained ME." } },
		early = "Reach Growth Spurt 15. Then we talk, kid.",
		callout = { { "Self", "Dex trained me first, on the old beach. Then I got bigger than him." }, { "Self", "Pull my arm down and you'll lift like the old days." } },
		prematch = "Dex couldn't beat me either.",
		taunts = { "Heavy, isn't it? That's old-school strength.", "Go back to Dex. Tell him I said hi.", "You're lifting feathers. I lift oak trees." },
		defeat = "Huh. Dex trained you right. Better than he trained me.",
		rematch = "Back again? Dex must be proud.",
		cliff = { { "Magnus", "Arnie, beaten? Then it's leg day." }, { "Magnus", "Come on, kid. My quads are waiting." } },
	},
	{
		-- JAY CUTTER: pure mass, quads like tree trunks
		id = "Magnus", name = "Jay Cutter", chapter = 5, title = "THE QUAD STOMPER", home = "Main", homeName = "the gym",
		gym = nil, gymName = nil, need = { spurts = 20 }, gains = 2.70, zone = "Front", signature = "OverheadPress", height = 67, coins = 8000, statId = "beatMagnus",
		meet = { { "Self", "See these legs? Built them one plate at a time." } },
		early = "Growth Spurt 20, kid. Not one rep less.",
		callout = { { "Self", "You want real size? It's earned, plate by plate." }, { "Self", "So move me." } },
		prematch = "Brace yourself.",
		taunts = { "Like pushing a wall, yeah?", "Train legs. Then return.", "My quads lift more than you." },
		defeat = "Moved me... Take the gold. You earned it.",
		rematch = "Again? Good. Two sets is better than one.",
		cliff = { { "Onyx", "Jay fell? Then come to the heavy end!" }, { "Dex", "Ronnie is the last one, kid. Growth Spurt 25." } },
	},
	-- (14 Dec replan) Vince, Flint and Ruby are cut: 6 bosses, one every 5 Growth Spurts. Saves keep their wins and Ruby Wraps;
	-- Vince's gold aura moved to Magnus, Flint's gem plates to Onyx. Their rows: ServerStorage.Replan_Before14Dec.Story.
	{
		-- RONNIE COLDMAN: the Mass Monarch, the biggest of all, cheerful and loud, Christmas red; our own hype lines
		id = "Onyx", name = "Ronnie Coldman", chapter = 6, title = "THE MASS MONARCH", home = "Main", homeName = "the gym",
		gym = nil, gymName = nil, need = { spurts = 25 }, height = 71, coins = 60000, statId = "beatOnyx", finale = true, gains = 3.00, zone = "CentreAisle", signature = "LegPress",
		meet = { { "Self", "Ho ho HEAVY! Welcome to the heavy end, little lifter!" } },
		early = "Reach Growth Spurt 25. Then the Monarch will notice you!",
		callout = { { "Self", "Growth Spurt 25! Look at you, getting big!" }, { "Self", "Beat me and this gym crowns you its champion." } },
		prematch = "Cold hands, heavy arm! Let's go!",
		taunts = { "Ho ho! Too heavy for you!", "More plates, little lifter!", "Eat, train, come back bigger!" },
		defeat = "The crown... is yours, champ! Take my gem plates.",
		rematch = "Again? The Monarch is always ready!",
		-- (14 Dec replan: the finale; World 2's door comes later)
		cliff = { { "Onyx", "This gym was the warm-up. A bigger one is waiting!" }, { "Dex", "A new world, kid. Rest up. Something big is coming." } },
	},
}
-- where each one stands (his feet), by his table (Workspace.StoryTables.BullyTable_<id>, placed in Studio 1 Nov), and Coach
-- Dex's counter: the client streams these in for a scene and puts the BEAT HIM marker there
-- (14 Dec replan) ONE ARM-WRESTLE STAGE: every boss fights at Benny's old table by the spawn (ReplicatedStorage.StoryTables:
-- all six tables sit there; a client shows only the one in use). The bosses themselves roam the main gym as regulars
-- (GymGoerService, attribute BossRoam); the next boss you can fight waits here at the stage on your screen (StoryClient).
Story.Stage = Vector3.new(-6.9, 0.95, -106) -- (15 Dec levels: the arm wrestling arena moved to the back hall, Hall of Champions; was (-127, 0.95, 10.9)) -- (15 Dec facility: the arena is front-left behind the street glass (ChatGPT masterplan); was (-3.4, 0.95, -102)) -- (14 Dec layout: the stage is the ARENA at the end of the main aisle, back hall; was (-6.9, 0.75, -28)) -- (on the raised stage, Workspace.Gym.ArmWrestleStage)
Story.Spots = {
	Benny = Story.Stage, Coral = Story.Stage, Dante = Story.Stage, Hank = Story.Stage, Magnus = Story.Stage, Onyx = Story.Stage,
	Dex = Vector3.new(24.9, 0.15, -6.3),
}
-- (owner, 1 Nov: "Benny's first bully moment at spawn must NOT take the camera away. He walks up and talks while the
-- player can still move. Any bully cutscene must be 5 seconds or less and skippable.")
Story.SceneMax = 4        -- seconds: the longest a story camera shot may run (26 Nov, Phase 2d: 5 -> 4)
Story.SkipAfter = 1       -- a tap skips it after this (26 Nov: Onboarding.CutsceneSkipAfter)
-- (owner, 2 Nov: "make it so that u cant skip cutscenes so u know the full story") the call-outs, cliffhangers and a
-- bully's defeat play to the end (they stay SceneMax seconds or less); true brings the tap-to-skip back
-- (26 Nov, Christmas brief Phase 2d item 7: "CutsceneSkipAfter = 1 for EVERY cutscene"; skipping still gives everything)
Story.Skippable = true
Story.ApproachRange = 60  -- Benny walks up to a new player this close to him
-- (3 Nov, GEM update) the Gem Mine is underground: a far client has only the low-detail terrain there (no cave). Its
-- bullies call you out when you're this close (studs), and speak as a voice over you from farther than FarShot.
Story.CalloutNear = 70
Story.FarShot = 140
Story.ApproachStop = 7    -- and stops this far from them (5 Dec founder: was 4.5; a giant Benny stopped 2.6 studs away, in your face and between you and the camera)

Story.ById = {}
Story.ByGym = {} -- [gym he opens] = bully
for _, bully in ipairs(Story.Bullies) do
	Story.ById[bully.id] = bully
	if bully.gym then Story.ByGym[bully.gym] = bully end
end

-- arm wrestling STRENGTH (owner: "strength decides, clicks only keep you in it"): a player's power grows with the ladder
-- (Growth Spurts, alters, Hall of Fame stars; the best run counts), times the arm look (Social.Strength: 1..1.5 with
-- trained biceps and forearms). A bully's power = Edge x the power at his requirement with untrained arms, so you beat
-- him the moment you're allowed to if you keep tapping, and quicker with trained arms.
Story.Edge = 0.92
function Story.BasePower(spurts: number, alter: number, stars: number): number
	return 1 + math.max(0, spurts) + 2 * math.max(0, alter) + 4 * math.max(0, stars)
end
local MAX_SPURTS = 25 -- (14 Dec replan: 25 Growth Spurts)
function Story.PowerOf(data): number
	if type(data) ~= "table" then return 1 end
	local fame = type(data.fame) == "table" and data.fame or {}
	local peak = type(fame.peak) == "table" and fame.peak or {}
	local spurts = math.max(tonumber(data.growthSpurts) or 0, tonumber(peak.spurts) or 0)
	local alter = math.max(type(data.alter) == "table" and tonumber(data.alter.highest) or 0, tonumber(peak.alter) or 0)
	-- (15 Dec, mechanics review 2) a POWER gene adds arm power (Config.Genetics SpecOf)
	local okG, Genetics = pcall(require, script.Parent.Genetics)
	local genePower = if okG and Genetics.SpecOf and type(data.genetics) == "table" then (Genetics.SpecOf(data.genetics).power or 0) else 0
	return Story.BasePower(spurts, alter, tonumber(fame.stars) or 0) * (1 + genePower)
end
function Story.BullyPower(bully): number
	local need = bully.need
	local spurts = if need.alter then MAX_SPURTS else (need.spurts or 0)
	return Story.Edge * Story.BasePower(spurts, need.alter or 0, 0)
end

-- (3 Nov, GEM update) a bully with an `event` only exists once that LiveEvents unlock is out (before it: not on any screen,
-- no card, the story ends at Vince as before)
-- (`who` 4 Nov: a save / Player for an admin's early GEM update, Config/LiveEvents.EarlyFor)
function Story.Available(bully, who: any?): boolean
	return bully.event == nil or require(script.Parent.LiveEvents).Unlocked(bully.event, who)
end
-- his cliffhanger lines (Vince's new ending once the Gem Mine is out)
function Story.CliffOf(bully, who: any?)
	if bully.cliffGem and require(script.Parent.LiveEvents).Unlocked("GemAlters", who) then return bully.cliffGem end
	return bully.cliff or {}
end

-- the save's story table (never nil)
function Story.StateOf(data)
	local s = type(data) == "table" and data.story
	return if type(s) == "table" then s else {}
end
function Story.Beaten(data, id: string): boolean
	local beaten = Story.StateOf(data).beaten
	return type(beaten) == "table" and beaten[id] == true
end

-- has this save met the bully's OLD requirement (he'll wrestle you)?
function Story.NeedMet(data, bully): boolean
	if type(data) ~= "table" then return false end
	local need = bully.need
	if not Story.Available(bully, data) then return false end
	-- (3 Nov) the Gem Mine's bullies: the alter you have, or the best run's (fame.peak); Hall of Fame stars alone don't do it
	if bully.event then
		local fame = type(data.fame) == "table" and data.fame or {}
		local peak = type(fame.peak) == "table" and tonumber(fame.peak.alter) or 0
		local highest = type(data.alter) == "table" and tonumber(data.alter.highest) or 0
		return math.max(highest, peak) >= (need.alter or 0)
	end
	if require(script.Parent.HallOfFame).Unlocked(data) then return true end
	if need.spurts and (tonumber(data.growthSpurts) or 0) < need.spurts then return false end
	if need.alter and (type(data.alter) ~= "table" or (tonumber(data.alter.highest) or 0) < need.alter) then return false end
	-- (15 Dec, Silver's Gym item 7) and his powerlifting TOTAL (Story.GateTotals)
	if need.total and Story.TotalOf(data) < need.total then return false end
	return true
end

-- (15 Dec, Silver's Gym study item 7: bosses gated by TOTAL) a boss also needs your powerlifting total (best squat +
-- bench + deadlift, LiftRanks.Bests, the same number as your rank). Set a bit under the total players have at his
-- Growth Spurt (rank ladder pacing), so it is a goal on his tag ("N LB TOTAL", "LOCKED · N LB TO GO"), rarely a wall.
-- Benny has none: he is the tutorial's first fight. GateLines: his one-line taunt when you walk near him still locked
-- (StoryClient).
Story.GateTotals = { Coral = 300, Dante = 1200, Hank = 2000, Magnus = 3000, Onyx = 4000 }
Story.GateLines = {
	Benny = "Lift something first. Then find me.",
	Coral = "Total 300, then step into my lights.",
	Dante = "1,200 total. Not a pound less.",
	Hank = "Come back when you can total 2,000, kid.",
	Magnus = "A 3,000 total, then we talk legs.",
	Onyx = "Only a 4,000 total wrestles the Monarch. Keep stacking!",
}
function Story.TotalOf(data): number
	if type(data) ~= "table" then return 0 end
	local ok, total = pcall(function()
		local _, t = require(script.Parent.LiftRanks).Bests(data, require(script.Parent.Machines).List)
		return t
	end)
	return if ok and type(total) == "number" then total else 0
end
function Story.NeedText(bully): string
	if bully.need.alter then return "Alter " .. bully.need.alter end
	return "Growth Spurt " .. tostring(bully.need.spurts or 0)
end

-- the bully gate of a gym (Machines.GymUnlock key, "Strongman", "GoldenEra"): true when it doesn't stop this save
-- (story off, the save not checked yet, no bully for it, he's beaten, or the save kept the gym)
function Story.GatePassed(data, gym: string): boolean
	if not Story.On() then return true end
	if type(data) ~= "table" or data.storyV ~= Story.Version then return true end
	local bully = Story.ByGym[gym]
	if not bully then return true end
	local state = Story.StateOf(data)
	if type(state.open) == "table" and state.open[gym] == true then return true end
	return Story.Beaten(data, bully.id)
end

-- Machines.GymLevel's cap: the Growth Spurt count stops just under the first Growth Spurt gym whose bully still stands
-- (unlock = Machines.GymUnlock). math.huge = no cap.
Story.SpurtGyms = { "Beach", "Pro", "Powerlifting" }
function Story.GymCap(data, unlock): number
	do return math.huge end -- (14 Dec replan: one main gym, no gym gates; bosses give a strength multiplier instead)
	for _, gym in ipairs(Story.SpurtGyms) do
		if unlock[gym] and not Story.GatePassed(data, gym) then return unlock[gym] - 1 end
	end
	return math.huge
end

-- the locked line for a gym whose old requirement is met but whose bully isn't beaten (nil otherwise)
function Story.LockText(data, gym: string): string?
	if Story.GatePassed(data, gym) then return nil end
	local bully = Story.ByGym[gym]
	return "Beat " .. bully.name .. " at arm wrestling"
end

-- (owner, 1 Nov: the requirement labels "Opens at Growth Spurt / Alter ..." -> "Beat {name} to unlock") a gym's lock label
-- while the story is on (nil when it's off or the gym has no bully: the old label stays)
function Story.UnlockText(gym: string): string?
	local bully = Story.ByGym[gym]
	if not bully or not Story.On() then return nil end
	return "Beat " .. bully.name .. " to unlock"
end

-- the chapter you're on: the first bully not beaten (nil = the story is done)
function Story.Current(data)
	for _, bully in ipairs(Story.Bullies) do
		if not Story.Available(bully, data) then return nil end -- (3 Nov: the Gem chapters wait for the update)
		if not Story.Beaten(data, bully.id) then return bully end
	end
	return nil
end

-- (14 Dec replan, owner: "we can just give them more strength multiplier") every boss you beat raises ONE strength
-- multiplier: the best `gains` of the bosses beaten (Benny x1.10 ... Onyx x3.00). Members / VIP multiply on top.
function Story.Multiplier(data): number
	local best = 1
	for _, bully in ipairs(Story.Bullies) do
		if bully.gains and Story.Beaten(data, bully.id) then best = math.max(best, bully.gains) end
	end
	return best
end

-- (15 Dec, Silver's Gym item 7) the TOTAL gates onto the bosses (need.total, Story.NeedMet)
for _, bully in ipairs(Story.Bullies) do
	if Story.GateTotals[bully.id] then bully.need.total = Story.GateTotals[bully.id] end
	bully.gate = Story.GateLines[bully.id]
end

return Story
