-- (8 Dec, north-star-pack) Shared/Gear additions for the NORTH STAR GAUNTLETS (vault GYM ARC/Art/NorthStarGauntlets).
-- Kinds (one per side, because the left glb is the right one mirrored; Roblox can't mirror a mesh):
GAUNTLET_KINDS = [[
	-- (8 Dec, north-star-pack) NORTH STAR GAUNTLETS: high-detail Blender meshes in ReplicatedStorage.GearMeshes.NSGauntletR /
	-- NSGauntletL. Two kinds per hand: the shell on the hand (fit "hand": the visible hand box) and the cuff on the forearm's
	-- lower end (fit "cuff"). keep = the meshes keep their own colours/materials (no recolour by role). Uniform pieces
	-- (star, ruby, gems, knuckle domes) scale evenly so a flat hand never squashes the star.
	NSGHandR = { mesh = "NSGauntletR", main = "NSG_Shell", fit = "hand", keep = true, parts = { "RightHand" }, group = "hand" },
	NSGHandL = { mesh = "NSGauntletL", main = "NSG_Shell", fit = "hand", keep = true, parts = { "LeftHand" }, group = "hand" },
	NSGCuffR = { mesh = "NSGauntletR", main = "NSG_Cuff", fit = "cuff", keep = true, parts = { "RightLowerArm" }, group = "cuff" },
	NSGCuffL = { mesh = "NSGauntletL", main = "NSG_Cuff", fit = "cuff", keep = true, parts = { "LeftLowerArm" }, group = "cuff" },
]]
