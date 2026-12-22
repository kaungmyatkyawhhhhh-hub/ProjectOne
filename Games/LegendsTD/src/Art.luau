--!strict
-- Art: ids, icon places, sounds, and how every unit and enemy is put together (joints in the model's own studs).
local V3, rgb = Vector3.new, Color3.fromRGB
local Art = {
	Atlas = "rbxassetid://86855856704398", Plate = "rbxassetid://97881134013772", Sfx = "rbxassetid://133121024373334", Whistle = "rbxassetid://137113885039942",
	Icons = { Llanero = 0, Abuela = 1, Capybara = 2, Gallo = 3, Chupacabra = 4, Silbon = 5, Chest = 6, Coin = 7, Gold = 8, Heart = 9, Note = 10, Mute = 11 },
	Sounds = { click = { 0, 0.08 }, place = { 0.18, 0.48 }, upgrade = { 0.58, 1.31 }, sell = { 1.41, 1.85 }, deny = { 1.95, 2.27 }, pop = { 2.37, 2.47 }, poof = { 2.57, 2.81 }, twang = { 2.91, 3.15 }, slap = { 3.25, 3.36 }, splat = { 3.46, 3.64 }, caw = { 3.74, 4.17 }, bite = { 4.27, 4.385 }, leak = { 4.485, 5.005 }, wave = { 5.105, 6.325 }, clear = { 6.425, 7.415 }, win = { 7.515, 9.435 }, lose = { 9.535, 10.715 }, creak = { 10.815, 11.335 }, prize = { 11.435, 12.685 } } :: any,
}
-- Size = studs in the world per model stud. Shot = what flies, Say = sound
Art.Units = {
	Llanero = { Size = 0.55, High = 6.4, Joints = { ArmR = V3(1.5, 3.75, 0), Head = V3(0, 4.05, 0) }, Move = "throw", Shot = "Pebble", ShotSize = 0.95, Say = "twang", Hit = "pop" },
	Abuela = { Size = 0.55, High = 6.2, Joints = { ArmR = V3(1.5, 3.75, 0), Head = V3(0, 4.05, 0) }, Move = "throw", Shot = "Slipper", ShotSize = 1.3, Spin = true, Say = "twang", Hit = "slap" },
	Capybara = { Size = 0.6, High = 4.5, Joints = { Head = V3(0, 2.5, -0.9) }, Move = "nod", Shot = "Orange", ShotSize = 1.2, Arc = 2.4, Ring = rgb(255, 160, 50), Say = "pop", Hit = "splat" },
	Gallo = { Size = 0.56, High = 5.6, Joints = { Head = V3(0, 3.3, -0.3), ArmL = V3(-1, 3, 0), ArmR = V3(1, 3, 0) }, Move = "crow", Ring = rgb(255, 196, 70), Say = "caw" },
	Chupacabra = { Size = 0.54, High = 6.2, Joints = { Head = V3(0, 3.7, -0.5), Glow = V3(0, 3.7, -0.5), ArmL = V3(-1.1, 3.4, -0.1), ArmR = V3(1.1, 3.4, -0.1) }, Move = "claw", Streak = rgb(255, 80, 70), Say = "bite" },
	Silbon = { Size = 0.31, High = 17.6, Rig = true, Joints = {}, Move = "whistle", Ring = rgb(190, 130, 255), Say = "caw" },
} :: any
Art.Enemies = {
	Sack = { Size = 0.46, Foot = V3(0.5, 0.78, 0), FootSize = 1, Stride = 2.1, High = 4.6, Joints = {} },
	Hat = { Size = 0.46, Foot = V3(0.42, 0.78, 0), FootSize = 0.95, Stride = 2.6, High = 4.4, Hop = 0.55, Joints = {} },
	Big = { Size = 0.5, Foot = V3(0.95, 1.2, 0), FootSize = 1.55, Stride = 2.6, High = 7.2, Joints = { ArmL = V3(-1.8, 3.9, 0), ArmR = V3(1.8, 3.9, 0) } },
} :: any
Art.Levels = { rgb(236, 226, 205), rgb(94, 220, 120), rgb(80, 170, 255), rgb(255, 196, 60) }
function Art.icon(img: any, name: string)
	local i = Art.Icons[name]
	img.Image, img.ImageRectSize, img.ImageRectOffset = Art.Atlas, Vector2.new(244, 244), Vector2.new(i % 4 * 256 + 6, i // 4 * 256 + 6)
end
-- one Sound per name and voice, all cut from one file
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
		for i = 1, 3 do
			local s = Instance.new("Sound")
			s.Name, s.SoundId, s.PlaybackRegionsEnabled, s.PlaybackRegion = "LTD_" .. name, Art.Sfx, true, NumberRange.new(Art.Sounds[name][1], Art.Sounds[name][2])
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
