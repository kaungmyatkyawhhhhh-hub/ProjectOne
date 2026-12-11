-- add to ReplicatedStorage.Shared.Config.Sounds (before `return`): the music player's PHONK station
-- (9 Dec, owner: clean and vibey, gym-edit vibe). Roblox-licensed tracks (DistroKid's verified Creator Store uploads, free
-- to use in any experience). volume = a factor on Music.volume: low by default (the Music group is already 0.22).
Sounds.Radio = {
	volume = 0.22, -- (9 Dec Play test: the phonk masters play 2-3x louder than the area music; 0.22 sits level with it)
	ids = { 85735197482652, 95131770144654, 77701977147898, 139266399633943, 125476440612900, 126132092368935,
		102520218856474, 140504265985079, 140158652733698, 74793860481732 },
	names = {
		[85735197482652] = "NIGHT DRIFT",
		[95131770144654] = "AURA PHONK",
		[77701977147898] = "SHADOW PHONK",
		[139266399633943] = "LOST PHONK",
		[125476440612900] = "67 KID PHONK",
		[126132092368935] = "MONTAGEM AURA",
		[102520218856474] = "DRIFT PHONK",
		[140504265985079] = "PHONK TRAP",
		[140158652733698] = "TRAP HOUSE",
		[74793860481732] = "2 PHUT HON",
	},
}
