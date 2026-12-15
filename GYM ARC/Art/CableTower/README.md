# Cable tower remodel (15 Dec 2026, map review fix #2)
Old part tower: ChatGPT close-up 4.3/10. Mesh frame replaces only the static tower parts; StackBlocks, TopPlate, Bar, Cable, handle, SelectorRod and GuideRods stay as scripted Parts; TowerPost stays invisible (raycast "Post").
- Sheet: sheet_gemini.png. Build: build_cable_tower.py (r1/r2 copies kept). Gate renders: gate/.
- Kit: ServerStorage.GymAssets.CableTower -> each live machine gets a `TowerMesh` model at pivot*CFrame(0,0,TowerPost z)*rot180, Y scaled by TowerPost height/8.
- Live on 8 ProGym machines: Shrugs, BicepCurl, LegCurl, CableWoodchop, CalfRaise, ReverseFly, TricepPushdown, LateralRaise. Hidden parts keep `PreTowerT`; recoloured parts keep `PreTowerColor`.
- Assets: r1 91087816860088, r2 116635810465940, r3 100746998694982 (LIVE, v3978). Frame #3A3D42, housings #4A5058, steel rail #777D83; stack plates #36383B with 10-120 numbers (SurfaceGui `PlateNum` on the user-facing face).
- Unbiased reviews (fresh chat, same neutral prompt): ChatGPT r1 6.5, r2 7.0, r3 7.5; Gemini r3 6.5. STOPPED at r3 (owner).
- Left on the table (if ever reopened): real cable routing top pulley -> carriage, double-pulley swivel, selector pin + lanyard in a plate, bevelled plates with pin holes, welded seams.
- Done. Owner 15 Dec: "after round 3, dont go for another round" -> r3 is the last round, whatever the score.
- Lighting session rule (15 Dec): parts in Gym.Machines / ProGym.ProMachines / StarterGym.Props carry `PhoneMidtone` (phone colour, MobilePerfClient applies it on low-end). When recolouring one, set PhoneMidtone to the new colour lifted ~2x or delete it. ProGym.Machines towers (ours) have none.
