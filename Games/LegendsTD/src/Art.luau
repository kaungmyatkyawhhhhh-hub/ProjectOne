--!strict
-- Art: ids, icon places, sounds, and how every unit and enemy is put together (joints in the model's own studs).
local V3, rgb = Vector3.new, Color3.fromRGB
local Art = {
	Atlas = "rbxassetid://88776862360582", Plate = "rbxassetid://97881134013772", Sfx = "rbxassetid://133121024373334", Whistle = "rbxassetid://137113885039942",
	Icons = { Llanero = 0, Abuela = 1, Capybara = 2, Gallo = 3, Chupacabra = 4, Silbon = 5, Chest = 6, Coin = 7, Gold = 8, Heart = 9, Note = 10, Mute = 11, Yaga = 12 },
	Sfx2 = "rbxassetid://94534565963175", Sfx3 = "rbxassetid://126702295643281", -- names in Second and Third are cut from these files
	Sounds = { click = { 0, 0.08 }, place = { 0.18, 0.48 }, upgrade = { 0.58, 1.31 }, sell = { 1.41, 1.85 }, deny = { 1.95, 2.27 }, pop = { 2.37, 2.47 }, poof = { 2.57, 2.81 }, twang = { 2.91, 3.15 }, slap = { 3.25, 3.36 }, splat = { 3.46, 3.64 }, caw = { 3.74, 4.17 }, bite = { 4.27, 4.385 }, leak = { 4.485, 5.005 }, wave = { 5.105, 6.325 }, clear = { 6.425, 7.415 }, win = { 7.515, 9.435 }, lose = { 9.535, 10.715 }, creak = { 10.815, 11.335 }, prize = { 11.435, 12.685 } } :: any,
}
-- Size = studs in the world per model stud. Shot = what flies, Say = sound
Art.Units = {
	Llanero = { Size = 0.55, High = 6.4, Joints = { ArmR = V3(1.5, 3.75, 0), Head = V3(0, 4.05, 0) }, Move = "throw", Shot = "Pebble", ShotSize = 0.95, Say = "twang", Hit = "pop" },
	Abuela = { Size = 0.55, High = 6.2, Joints = { ArmR = V3(1.5, 3.75, 0), Head = V3(0, 4.05, 0) }, Move = "throw", Shot = "Slipper", ShotSize = 1.3, Spin = true, Say = "twang", Hit = "slap" },
	Capybara = { Size = 0.6, High = 4.5, Joints = { Head = V3(0, 2.5, -0.9) }, Move = "nod", Shot = "Orange", ShotSize = 1.2, Arc = 2.4, Ring = rgb(255, 160, 50), Say = "pop", Hit = "splat" },
	Gallo = { Size = 0.56, High = 5.6, Joints = { Head = V3(0, 3.3, -0.3), ArmL = V3(-1, 3, 0), ArmR = V3(1, 3, 0) }, Move = "crow", Ring = rgb(255, 196, 70), Say = "caw" },
	Chupacabra = { Size = 0.54, High = 6.2, Joints = { Head = V3(0, 3.7, -0.5), Glow = V3(0, 3.7, -0.5), ArmL = V3(-1.1, 3.4, -0.1), ArmR = V3(1.1, 3.4, -0.1) }, Move = "claw", Streak = rgb(255, 80, 70), Say = "bite" },
	Silbon = { Size = 0.31, High = 17.6, Rig = "Rig", Joints = {}, Move = "whistle", Ring = rgb(190, 130, 255), Say = "caw", Pitch = 1.5 },
	Yaga = { Size = 0.235, High = 22, Rig = "Hut", Joints = {}, Move = "throw", Shot = "Pestle", ShotSize = 0.95, Arc = 2.2, Spin = true, Ring = rgb(150, 214, 255), Say = "twang", Pitch = 0.7, Hit = "stomp" },
} :: any
Art.Enemies = {
	-- Dust = colour of the puff, Heavy = big and loud, Arms = how the arms move, Roll = how far it rocks
	Broom = { Size = 0.46, Stride = 2.4, High = 5.4, Hop = 0.9, Roll = 13, Joints = {}, Dust = rgb(226, 190, 120) },
	Goose = { Size = 0.46, Foot = V3(0.42, 0.72, 0.1), FootPart = "WebFoot", FootSize = 1, Stride = 2.4, High = 4.6, Hop = 0.8, Arms = "flap", Joints = { ArmL = V3(-0.8, 2.1, 0), ArmR = V3(0.8, 2.1, 0) }, Dust = rgb(250, 252, 255) },
	Mortar = { Size = 0.5, Stride = 3, High = 8.2, Hop = 0.7, Roll = 8, Arms = "pound", Joints = {}, Heavy = true, Dust = rgb(170, 178, 200) },
	Sack = { Dust = rgb(214, 166, 112), Size = 0.46, Foot = V3(0.5, 0.78, 0), FootSize = 1, Stride = 2.1, High = 4.6, Joints = {} },
	Hat = { Dust = rgb(240, 208, 130), Size = 0.46, Foot = V3(0.42, 0.78, 0), FootSize = 0.95, Stride = 2.6, High = 4.4, Hop = 0.55, Joints = {} },
	Big = { Dust = rgb(214, 166, 112), Heavy = true, Arms = "swing", Size = 0.5, Foot = V3(0.95, 1.2, 0), FootSize = 1.55, Stride = 2.6, High = 7.2, Joints = { ArmL = V3(-1.8, 3.9, 0), ArmR = V3(1.8, 3.9, 0) } },
} :: any
-- the colour of each unit's attack, and how wide the tail behind its shot is
for k, c in { Llanero = rgb(255, 214, 110), Abuela = rgb(255, 120, 170), Capybara = rgb(255, 150, 40), Gallo = rgb(255, 196, 60), Chupacabra = rgb(255, 58, 58), Silbon = rgb(176, 96, 255), Yaga = rgb(110, 190, 255) } do
	Art.Units[k].Tone, Art.Units[k].Tail = c, ({ Llanero = 0.75, Abuela = 0.9, Capybara = 0.9, Yaga = 2 } :: any)[k]
end
-- how big they stand at home, how wide their stone is, what you hear when you tap them
Art.Home = {
	Silbon = { Size = 0.57, Stone = 1.3, Whistle = true },
	Yaga = { Size = 0.46, Stone = 1.65, Say = "cluck" },
} :: any
Art.Maps = { Plains = "rbxassetid://105092638712734", Forest = "rbxassetid://113151129145613", Lobby = "rbxassetid://93868531039854" } :: any -- photos of our own maps (art/maps)
Art.Stars = "rbxassetid://126214968431104" -- left = won, right = empty (art/stars.py)
Art.Levels = { rgb(236, 226, 205), rgb(94, 220, 120), rgb(80, 170, 255), rgb(255, 196, 60) }
Art.Cards = { Silbon = "rbxassetid://137282163138475", Yaga = "rbxassetid://96526452584721", ["Silbon!"] = "rbxassetid://121184701409103", EndlessSilbon = "rbxassetid://111773869379746", EndlessYaga = "rbxassetid://127149353654840" } :: any -- a picture for every gamemode (art/cards/make_cards.py)
Art.Bodies = "rbxassetid://73892654955123" -- whole figures, all stand on the lower edge (art/bodies.py)
function Art.body(img: any, name: string)
	local i = table.find({ "Llanero", "Abuela", "Capybara", "Gallo", "Chupacabra", "Silbon", "Yaga" }, name) :: number - 1
	img.Image, img.ImageRectSize, img.ImageRectOffset = Art.Bodies, Vector2.new(333, 333), Vector2.new(i % 3 * 341 + 4, i // 3 * 341 + 4)
end
Art.Atlas2 = "rbxassetid://113662136314760" -- signs for the menus (art/ui_icons.py)
Art.Signs = { Sword = 0, Bolt = 1, Target = 2, Lock = 3, Check = 4, Clock = 5, Exit = 6, Shield = 7 } :: any
function Art.icon(img: any, name: string)
	local i = Art.Icons[name]
	if not i then
		i = Art.Signs[name]
		img.Image, img.ImageRectSize, img.ImageRectOffset = Art.Atlas2, Vector2.new(252, 252), Vector2.new(i % 4 * 256 + 2, i // 4 * 256 + 2)
		return
	end
	img.Image, img.ImageRectSize, img.ImageRectOffset = Art.Atlas, Vector2.new(244, 244), Vector2.new(i % 4 * 256 + 6, i // 4 * 256 + 6)
end
local Third = { splash = { 0, 0.87 }, bubble = { 0.97, 1.89 }, drum = { 1.99, 2.91 }, knock = { 3.01, 3.33 }, flap = { 3.43, 3.64 }, bowl = { 3.74, 5.36 } } :: any -- cut from Sfx3
local Second = { honk = { 0, 0.37 }, cluck = { 0.47, 1.31 }, stomp = { 1.41, 2.03 }, jump = { 2.13, 2.65 }, door = { 2.75, 3.06 }, snow = { 3.16, 3.47 }, rise = { 3.57, 5.19 } } :: any
-- how far a hit throws (0 to 1): there within three frames, then back. now = where it is, since = seconds since the hit
function Art.punch(now: number, since: number, dt: number): number
	return if since < 0.05 then now + (1 - now) * math.min(1, dt * 40) else now * math.exp(-dt * 13)
end
-- one Sound per name and voice, all cut from two files
local bank, last = {} :: any, {} :: any
function Art.sound(name: string, volume: number?, pitch: number?)
	local now = os.clock()
	if now - (last[name] or 0) < 0.05 then
		return
	end
	last[name] = now
	local b = bank[name]
	if not b then
		b = { at = 0, list = {} }
		bank[name] = b
		local cut = Art.Sounds[name] or Second[name] or Third[name]
		for i = 1, 3 do
			local s = Instance.new("Sound")
			s.Name, s.SoundId, s.PlaybackRegionsEnabled, s.PlaybackRegion = "LTD_" .. name, if Art.Sounds[name] then Art.Sfx elseif Second[name] then Art.Sfx2 else Art.Sfx3, true, NumberRange.new(cut[1], cut[2])
			s.Parent = game:GetService("SoundService")
			b.list[i] = s
		end
	end
	b.at = b.at % 3 + 1
	local s = b.list[b.at]
	s.Volume, s.PlaybackSpeed = volume or 0.5, pitch or 1
	s:Play()
end
return Art
