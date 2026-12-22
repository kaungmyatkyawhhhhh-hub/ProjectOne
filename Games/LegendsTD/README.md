# Legends tower defense (first legend: El Silbón), started 22 Dec 2026
Replaces Nightkeepers, which the owner scrapped on 22 Dec ("just scrap the current game"): it looked like Halloween, and finding hidden monsters was "like a chore".
Path (owner): Toilet Tower Defense style, with legends as the characters. **Beat the legend, then own the legend.**
- `src/`: Config, Sim, LTDServer = same as in Studio place "TDS Test". `ltd_sync.py` rebuilds src from what was sent to Studio.
- `art/silbon.py`: the El Silbón model, run with Blender in the background. `art/silbon_v2.jpg` = how he looks. 8,458 triangles, 8 separate parts.
- Rules: characters and props are Blender meshes, never Roblox blocks. No Halloween look. Old legends only, no internet monsters with a creator. Crates are free, odds shown. His boss powers are ours, not the legend.
- Method and cutscene recipe: [[2026-12-22 Watch study - How people use Opus 5.6 for Roblox (4 TikToks)]]
- Difficulty checked only with a simple bot (16 games per setting, before the last boss change). Not tested by a person.
- **Owner, 22 Dec:** "for the game mechanics and visuals i think tower defense simulator has the lead". So TDS is the benchmark for mechanics and visuals; collecting legends (the Toilet Tower Defense part) is our twist.
- **Owner, 22 Dec:** "no what? TDS is not low poly?" I had called it low-poly from memory. What their 22 Dec trailer and a current match show:
  - **Characters:** Roblox proportions, big simple shapes with rounded edges, then 3+ layers of modelled detail (belt, buckle, pouches, cuffs, trim). Hardly any skin or cloth texture. Eyes glow.
  - **Maps:** the road is sunk with a raised edge and glowing arrows; bricks and planks are modelled and vary a little; lamps, houses, posters and string lights fill the space.
  - **Light:** cool dark world, warm subject. One bright thing per picture, and it is what you should look at.
  - The trailer is made for show; the match footage looks plainer. Judge our game against the match.
- **Built 22 Dec:** the plains map (`art/kit.py`, `src/map_*.luau`) and the boss entrance (`BossScene`, `Rig`): 6.4 s, the player's own avatar in it, SKIP button, the match waits. The whistle and drum are ours (`art/sound/whistle.py`).
- Checked: PC and phone size pictures, whole run at about 60 frames a second in Studio, everything put back after, starts by itself in wave 8. Not checked: sound by ear, a real phone, two players, reduced motion.
- To do: walking enemies, units you can see, the buttons to place and upgrade, crate, his walk and fight moves.
