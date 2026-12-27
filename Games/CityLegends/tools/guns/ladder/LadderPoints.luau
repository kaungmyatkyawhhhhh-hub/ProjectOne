-- LadderPoints: written by tools/guns/ladder/run.py, never by hand. Studs, counted from where the hand holds the tool
-- (the kit's 0,0,0; muzzle to -Z, right side +X), as the Muzzle numbers in ../kit/GunKitPlace.luau.
return {
	StunGun = {
		Grip = Vector3.new(0, 0, 0),
		OffHand = Vector3.new(0, 0.2, -0.2),
		Muzzle = Vector3.new(0, 0.56, -1.173),
		ContactTop = Vector3.new(0, 0.653, -1.167),
		ContactLow = Vector3.new(0, 0.467, -1.167),
		Parts = {
			StunCell = { Pivot = Vector3.new(0, 0.56, -0.4) }, -- glows
		},
	},
	Handcuffs = {
		Grip = Vector3.new(0, 0, 0),
		OffHand = Vector3.new(-0, -0.556, -1.14),
		Muzzle = Vector3.new(0, -0.434, -1.539),
		Parts = {
			CuffJaw = { Pivot = Vector3.new(-0, -0.328, -1.214), ShutDeg = 30 }, -- turn about the tool's X to shut
		},
	},
	Shotgun = {
		Grip = Vector3.new(0, 0, 0),
		OffHand = Vector3.new(0, 0.32, -1.353),
		Muzzle = Vector3.new(0, 0.653, -1.967),
		Shell = Vector3.new(0.18, 0.613, -0.573),
		Parts = {
			ShotgunPump = { Pivot = Vector3.new(0, 0.407, -1.353), Travel = 0.22 }, -- slides back along +Z
		},
	},
	Smg = {
		Grip = Vector3.new(0, 0, 0),
		OffHand = Vector3.new(0, 0.2, -0.72),
		Muzzle = Vector3.new(0, 0.573, -1.54),
		Shell = Vector3.new(0.173, 0.633, -0.7),
		Parts = {
			SmgMag = { Pivot = Vector3.new(0, 0.333, -0.72) }, -- straight down out of the well
			SmgBolt = { Pivot = Vector3.new(0, 0.633, -0.76), Travel = 0.133 }, -- slides back along +Z
		},
	},
	Rifle = {
		Grip = Vector3.new(0, 0, 0),
		OffHand = Vector3.new(0, 0.36, -1.547),
		Muzzle = Vector3.new(0, 0.587, -2.527),
		Shell = Vector3.new(0.16, 0.663, -0.54),
		Parts = {
			RifleMag = { Pivot = Vector3.new(0, 0.333, -0.88) }, -- hooks in at the front: turn about X, then down
			RifleBolt = { Pivot = Vector3.new(0.12, 0.663, -0.647), Travel = 0.227 }, -- slides back along +Z
		},
	},
}
