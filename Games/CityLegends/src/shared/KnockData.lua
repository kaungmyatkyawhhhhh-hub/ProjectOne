-- KnockData (27 Dec 2026): the numbers of client/Knock: street things a car knocks over. Only a picture, the car feels nothing.
-- Off switch: Config.KnockPoles. Sounds: tools/sound/bank_events.json (Knock...).
local KnockData = {
	MinSpeed = 3, -- studs/s: slower cars push nothing over
	Below = 8, -- the foot may be this far under / over the middle of the car (a flyover's lamps are not the street's)
	Above = 5,
	Moving = 6, -- so many things fall at once (weak phones 3): the oldest lies down at once
	MovingLow = 3,
	CarsEvery = 0.1, -- s between two looks at other players' cars, and how far off
	CarsRange = 200,
	Restore = 40, -- s on the ground; then it stands again as soon as nobody sees it, or it is Far, and no car is Clear studs near
	Far = 450,
	Clear = 30,
	Gravity = 90, -- how fast it falls (studs/s2: a little quicker than real)
	Kick = { 1.2, 0.025, 6 }, -- turn speed at the hit: least, per stud/s of the car, most (rad/s)
	Slide = { 0.08, 14 }, -- the foot is pushed along: per stud/s, most (studs)
	Turn = { 20, 38 }, -- degrees away from the car's own way: hit in the middle, hit with a corner (it lies beside the car, not in it)
	Bounce = { 0.28, 0.9, 2 }, -- share of the speed that comes back, most (rad/s), how often
	TreeHigh = 24, -- a leaf tree up to this high and wide falls; bigger ones only shake and drop leaves
	TreeWide = 42,
	PalmHigh = 46,
	LensOff = { R = Color3.fromRGB(52, 8, 8), Y = Color3.fromRGB(56, 38, 4), G = Color3.fromRGB(6, 40, 22) },
}

-- h: height (none: the piece's own); r: how near the car must come; near: loose parts this close to the foot go with it;
-- push: share of Slide; plate: it has a flat sign, across;
-- shake: degrees, it stays up; legs: posts this far left and right of the middle
KnockData.Kinds = {
	lamp = { h = 28, r = 0.6, push = 1, hit = "KnockPole", land = "KnockPoleLand", sparks = 10 },
	pole = { h = 27, r = 0.6, push = 0.6, near = 1.6, wires = true, hit = "KnockPole", land = "KnockPoleLand", sparks = 14 },
	signal = { h = 21, r = 0.7, push = 0.8, hit = "KnockPole", land = "KnockPoleLand", sparks = 12 },
	park = { h = 13, r = 0.5, push = 1, near = 1, hit = "KnockPole", land = "KnockPoleLand", sparks = 6 },
	sign = { h = 9, r = 0.3, push = 1, near = 2.2, plate = true, hit = "KnockSign", land = "KnockSign", sparks = 4 },
	tree = { r = 0.9, push = 0.3, hit = "KnockTree", land = "KnockTreeLand", leaves = 16 },
	palm = { r = 0.7, push = 0.3, hit = "KnockTree", land = "KnockTreeLand", leaves = 8 },
	big = { r = 1.4, shake = 1.2, hit = "KnockLeaves", leaves = 20 },
	trafo = { h = 28, r = 0.6, shake = 0.6, legs = 3.75, hit = "KnockPole", sparks = 16 },
}

-- the kit's pieces: the one part that stands for the whole thing -> its kind
KnockData.Lead = {
	SMT_lamp1 = "lamp", SMT_lamp2 = "lamp",
	SCO_ppolea = "pole", SCO_ppoleb = "pole", SCO_ppolebl = "pole", SCO_ppolel = "pole",
	SMT_sig6 = "signal", SMT_sig8 = "signal", SMT_sig10 = "signal",
	SMT_spole = "sign", SMT_busp = "sign",
	SCO_trafo = "trafo",
}
KnockData.Trees = { OKA_ot1 = "tree", OKA_op1 = "palm", OKA_op2 = "palm" }

return KnockData
