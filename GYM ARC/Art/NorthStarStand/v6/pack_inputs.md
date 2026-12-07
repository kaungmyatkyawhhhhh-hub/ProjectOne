# NORTH STAR PACK stand inputs (from north-star-pack, 8 Dec)
- Install AFTER the founder's publish (founder: hold installs) and after the GearMeshes import is saved.
- Image ids: gauntlets icon 107814008314385, pack icon 86403344265046 (aura icon 137712089409151).
- Keys: NorthStar (799), NorthStarGauntlets 3741250128 (799), NorthStarPack 3741251473 (1,299, 1,598 apart, SAVE 299, parts {NorthStar, NorthStarGauntlets}).
- Gauntlet lines: Max Stamina +50% | Auto Rep Speed +35% | Boost Duration +50% | Rep Glow + Lift FX Custom (Config/Limiteds entry.lines, Limiteds.Perks.NorthStarGauntlets.lines).
- Mannequin: Gear.Build(m, "NSGauntletR", nil, folder); Gear.Build(m, "NSGauntletL", nil, folder); Gear.Fit(m).
- Owner rule: owns one item -> stand offers "COMPLETE THE SET" 799 for the missing key; owns both -> OWNED; pack _State not "on" -> SOLD OUT / ENDED.
- Per-drop table (promised to ABSOLUTE ZERO worker): Limiteds entry `stand = { hero, lift, neon, stats, pack, aura }`, client shows the entry whose window is open.
- Spec: shared notes "north-star-pack spec (store + stand).md".
