# GymArcDoctor checks (one row per owner correction; started 19 Dec 2026)

Code: `Roblox Playbook/Tools/GymArcDoctor.luau` (server) + `GymArcDoctorClient.luau` (client). Run in a screenshot-only Play on temporary data after every save. A FAIL blocks "done".
Rule: a new owner bug report gets a row here and a check that FAILS on it **before** the fix.

| Check | Catches (owner report) | Side | Status |
|---|---|---|---|
| Bodies.Head | head sunk into body (18 Dec) | client | written, not run |
| Bodies.Feet | NPC feet not showing (18 Dec) | client | written, not run |
| Bodies.Waist | torso not connected to legs while deadlifting (18 Dec) | client | written, not run |
| Bodies.Envelope | thing sticking out of elbow (18 Dec) | client | written, not run |
| Bodies.Tiers | neighbouring mesh tiers more than one step apart | client | written, not run |
| Clothes | NPCs naked while loading (18 Dec) | client | written, not run |
| Prompts.Usable | can't talk to Ned; no arm-wrestle prompt; F does nothing (18 Dec) | server | written, not run |
| Prompts.Lock | "Locked" at GS1 but still playable (18 Dec) | server | written, not run |
| UI.Overlap | screen packed; weight options on top of each other (18 Dec) | client | written, not run |
| UI.Centre | nothing covers the middle 50% while lifting | client | written, not run |
| Guide.Arrow | arrows overlap / point the wrong way (18 Dec) | client | written, not run |
| Place.Health | instance count; backups inside the place | server | written, not run |
| NPC.Roam | roaming toggle really stops walkers (v4426) | server | written, not run |
| Lighting.GymLights | "the entire gym lighting never load" (16 Dec): GymLightsClient switched Pro's 89 lamps off while in Starter | client | written, not run (would FAIL before v4215) |
| Lighting.Fill | "it only lights up the one near me" (17 Dec): lamps carried all the light, far ones dropped in Play | client | written, not run (fill 0.69 before v4378 = FAIL, 1.00 after) |
| _todo_ | headless after using a machine (18 Dec) | client | to add |
| _todo_ | trainer goes invisible (18 Dec) | client | to add |
| _todo_ | chest doesn't grow after lots of chest training (18 Dec) | server+client | to add |
| _todo_ | stamina refills during a heavy rep (18 Dec) | server | to add |
| _todo_ | tutorial starts before Play is pressed (18 Dec) | client | to add |
| _todo_ | beaten bosses vanish / bosses not visible from afar (18 Dec) | server | to add |
