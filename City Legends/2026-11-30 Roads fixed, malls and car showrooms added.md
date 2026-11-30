---
tags: [city-legends, yangon, roads, bugs, landmark, malls, dealers]
created: 2026-11-30
---
# Roads fixed, malls and car showrooms added (30 Nov 2026)

Owner (29 Nov, night): "ok now fix the broken invisible roads and also other bugs and optimize the game". Then (30 Nov, morning): "take as long as u need to and make the venues like 1:1 real life", "use google maps and make every venues 1:1 replica in the game, Not only the location also the buildings too. Add green auto sales, SOUEAST Arr Mahn Thit (3) and city malls too like hledan, times city, junction square and also find the dealerships or show rooms or workshop and add them too".

**State: all in the place, saved v2528, not published. Nothing was seen in Play (this PC cannot run Play with the place open: Studio alone holds about 19 GB).**

## Roads
- **Whole-map scan** (`tools/yangon/RoadGhostScan.luau`, all 415 road cells, 1,953 meshes, none failed): it finds every road / pavement / deck collision box with no drawn surface over it.
  - Only **43** such boxes in the whole map, one or two at a time. There is no big stretch of invisible road.
  - 42 of them are the only collision under part of a road (removing them would leave a hole), so they were left. Spots (x, y, z): 37932,44,24577; 35327,41,28561; 35773,91,33792; 34329,61,18868; 44543,13,30612; 27616,63,30097; 29075,38,35077; 45504,16,20117; 40178,56,36482; 26115,26,26779; 30720,64,38955; 25811,49,34412; 30676,70,36879; 34171,80,37274; 34548,55,36865; 34512,56,37047; 34452,77,37785; a row at x 35315-35339, z 37823-38199 (7 boxes laid across the road and out over the grass); 32989,82,38980; 33057,99,38574; 26781,54,30721; 36066,22,44264; 43938,17,36017; 45898,35,24575; 42782,12,15408; 35289,86,39780; 35570,57,41463; 33792,29,44244; 29188,67,20372; 33785,102,36371; 37708,51,36227; 22711,16,23920; 27649,65,30411; 46070,33,24584; 27059,50,34059; 33889,110,36862.
- **What was broken:** **717 road and pavement boxes** stood 0.6 to 1.5 studs off the drawn road (wheels sinking into the road, or a step you can't see). All were moved so their top sits 0.1 under the drawn surface, like the rest. Their old positions are kept (attribute `AlignOrigCF`, `T.unalign()` puts them back).
  - Not touched: 1,432 deck boxes over the old ground road under flyovers (meant to be higher), 455 median boxes, and 34 road boxes more than 1.5 off (too big a jump to move blind).
- **Terrain over roads:** 27 of 119,306 carriageway boxes have terrain 0.3 to 1.8 studs over them. Small; not changed.
- **False lead (lesson):** a first test said 2,603 of 4,329 road meshes "failed to download". They are drawn: the test (`ContentProvider:PreloadAsync`) fails on a slow line.

## Malls (`tools/yangon/Malls.luau`, research `build/landmarks/malls_research.md`)
| Mall | Built | From |
|---|---|---|
| Junction Square | 4-storey white block with teal strip windows on its OSM outline; the 90-stud drum at the corner with billboards (made-up adverts), white roof ring, JUNCTION in blue letters on it and the pinwheel on a mast; portal entrance with a white canopy on square columns; the 7-deck car park; plaza with paving, shade trees, water barriers, a van | YouTube walk videos Dec 2025 |
| Hledan Centre | 8 floors: teal glass band over the ground floor, silver panels with small slots above, curved corner; grey slatted canopy on round columns along Pyay Road; blue CB BANK sign on the corner band; raised forecourt with rail, food carts and umbrellas | frames Sep 2026, Dec 2025; CB Bank Feb 2021 |
| M-Tower | 334 studs, blue glass under a white diamond lattice, BLOOM at the base | 2025 photos |
| Times City | residence slab (27 floors, white balcony edges over dark blue glass, blue-lit roof wing), office tower (25 floors) with its whole south-west face an LED screen, tower 3, two low rounded mall blocks with a white roof grid, sky bridge, plaza with palms; TIMES MALL (gold) and JEWELLERY MALL (white on black, LED screen above) | official photos 2023, frames Dec 2025 |

- 8 facade tiles drawn for them (`tools/yangon/city/landmark_textures_malls.py`).
- Hledan Centre's two north corners were pulled 10-12 studs back: OSM put them over a Hledan Road lane.
- Still different: no "Hledan Centre" sign (none seen in any photo); Times City's uab logo, the shop brands and the melting-clock sculpture are left off; Crystal Tower beside Junction Square is not rebuilt; which Times block holds which mall is a guess.

## Car showrooms and workshops (`tools/yangon/Dealers.luau`, research `build/landmarks/dealers_research.md`, 55 photos)
14 built where they really are: Green Auto Car Sale Center (University Avenue), Arr Mahn Thit (3) (473 Pyay Road, near Novotel), Prestige Automobiles, the Kamayut Nissan dealer, TTAS (Kabar Aye), Toyota Mingalar, Super Seven Stars, Prime @ 7 Mile, MMCM, Myo Motor, the Saya San Road MG dealer, JPM Car Sales Center, JY's Auto Repair, Apex Auto Service. Each: a glass showroom, an open car shed or a workshop with roll-up bays, the real fascia colours, the name, display cars, and flags / pylon / guard hut where the photo shows one.
- **Names:** the dealer's name as plain text. Car makers' names are NOT on the signs: the game's cars carry made-up makers, so a maker's showroom shows that name (Apex = Toyota, Horizon = Nissan, Orient = Kia, Bavarica Werkz = BMW, Dream-Build = BYD, Sompact = Suzuki). Makers with no made-up name got the dealer's name or a made-up one (Silverline Motors for MG). Arr Mahn Thit (3) shows its dealer name; the real big "SOUEAST" letters are left off (only CB Bank, Melia and Sedona may show real brands). **Owner's call:** say if SOUEAST should go on it.
- **Fitted to the map:** the map's roads are drawn wider than the real streets, so most lots are shallow. Each building was moved back / sideways and shrunk (to 55% at the least) until nothing stands on a lane (the `Fit` attribute on each model says how much).
- **Not built:** the Hyundai showroom and Capital Automotive (Insein Road): the built map has no ground there yet; the South Okkalapa Soueast dealer: its spot is only known to about 30 m and every fit stood on a lane.
- Arr Mahn Thit (3) may have closed or changed (newest front photo Jul 2022; Google lists a clothes shop there now). Built as photographed.

## Venue fixes (`tools/yangon/VenueFixes30Nov.luau`)
- **The Central:** towers now a bare grey-beige concrete frame with deep balconies (new tile, Image 70897962339117; also on the map's old tower shells, which stood outside the new walls and showed their window pattern); round building and shop glass toned from blue to clear; clipped hedge with steel posts and chains round the letters' lawn; the plan's ground-jet fountain beside the round building. Not built: the bronze Thinker (the mesh maker refuses human figures; the only "thinker" models in the Creator Store are Roblox avatars).
- **Novotel pool:** striped blue-and-white cabanas and square blue parasols (as on the photos); the old white ones are in `ServerStorage.NovotelOld`.
- Checked, left as is: Melia's towers and podium really are cream and blue banded; Sedona's new entrance hides the old columns well enough.

## Lag
Nothing cut. Checked in Edit: all 30 shadow-casting lights are already switched by distance (WorldFx), new lights get the same; the 761 invisible no-collision parts are plant models' root parts (no gain). A real lag pass needs Play profiling on a PC with more free memory (close every other Roblox window first).

## Not tested
Play: nothing (memory). Driving over the 717 moved boxes, walking into the new buildings, the malls' and dealers' look on a phone, night.

## Later the same morning (saved v2536)
- **Night looks** (all shown only at night by WorldFx's LampHalo switch, nothing changes by day):
  - Novotel towers: dark walls with scattered warm rooms instead of day-bright blue windows (34 faces; picture `tools/yangon/city/novotel_tower_night.py`).
  - The three malls: lit strip windows, slots and glass (187 faces; `landmark_textures_malls_night.py`); the Times office LED face glows.
  - The Central towers: balconies lit in a 4 x 4 pattern (158 faces). It still repeats a little at a distance.
- **Times City plaza:** the lot's grass covered the paving; the terrain above the paving inside the site was cut away (old terrain kept, `M.undo("times")` pastes it back). The white spiral "melting clock" sculpture now stands on the plaza (a generated mesh, kept in `ServerStorage.MallsKit`).
- **Dealers:** floors and forecourts sit on the highest ground under them, so the lot's grass no longer shows through.
- Second research passes are running for more malls (Junction City, Taw Win, Dagon Centre, Sule Square, City Mall St John, Ocean) and more showrooms; built next if they come back with places and photos.

## Second pass (saved v2539)
**Six more malls** (`Malls.luau` keys `jcity`, `tawwin`, `dagon`, `sule`, `stjohn`, `tamwe`; research `build/landmarks/malls2_research.md`; all photos are dated YouTube frames, none from Google Maps):
| Mall | Built |
|---|---|
| Junction City | grey panel podium with a screen of white fins; two dark blue glass towers (hotel west, office east, by the satellite), a white stripe and JUNCTION CITY on the east one; covered walkway on dark granite columns; JUNCTION CITY TOWER letters on a stone wall |
| Taw Win Centre | blue-purple ribbon glass with white bands, a magenta band, a dark arcade on granite columns with TAW WIN CENTRE over it, pale green roof |
| Dagon Center I and II | cream walls with green strip glass, a red band, a white entrance canopy, DAGON CENTER in gold on grey stone (OSM outlines sit 15-20 m off the satellite: not moved) |
| Sule Square | dark podium with louvre bands, cream tower with punched windows, a blank white sign panel with a small emblem (no readable name in any photo) |
| City Mall St. John | white and grey panels, a dark canopy band, LED screens at both ends (logo left off), the CTM / ST. JOHN monument |
| City Mall Tamwe | signed so in Jul 2026 (OSM still says Ocean Supercenter): white panel face, rounded dark-glass corner by the flyover with a pink LED screen |

- Not built: Ocean East Point (no photo; the outline covers several houses), Yankin Centre (no exterior photo; maybe under scaffolding).
- The mall tool now pulls any outline corner off the map's lane boxes by itself (City Mall St. John 15 steps, Tamwe 19); one Tamwe corner still touches a lane edge.

**13 more dealers** (`Dealers.luau`, research second pass nos. 18-30): built 10 - Lakeside Motors (made-up name: the Chery showroom in the old Audi building on Pyay Road), Dream-Build Essential Motors, United Diamond Motor (two branches, HORIZON block), Icon Autocar (car wash), Inspire Auto (Geely, on a hill), Union Group (Chery), CDS EV Showroom (name from the Google listing), Innogen (Wuling, with service), 1717 Car Sales Centre. Skipped by the tool: Toyota Taw Win, Prime @ 9 Mile and the IM / Super Seven Stars showroom (north of the built map).

## The game's own named venues (saved v2543)
Research: `build/landmarks/venues2_research.md` (dated YouTube frames 2024-2026).
- **CB Bank head office = the UFC (Union Financial Centre), 46 Maha Bandula Rd x Thein Phyu Rd.** Built at its real spot (`Malls.luau` key `ufc`, `Landmarks.CBBankHeadOffice`): green glass 10-floor tower on a 3-storey wing, blue street band, twin crowns (white UFC on the west half, the real CB Bank rainbow logo on the east half), a second logo at the 3rd floor, the blue entrance fascia with the white logo, sloping glass canopy, steps. The logo is CB Bank's own (Commons vector file, Images 85091990379542 / white 89340051339055).
  - **The game's bank venue was moved into this building on 30 Nov (owner: "Yes, move it"):** see "The bank moved into the UFC" below.
- **Lotte Hotel and Kan Thar Yar Centre:** the game's venues (`tower_aurum`, `tower_crown`) already stand on the real sites, but they are built by game code when the game runs, so their look can only be changed and checked in Play. Real looks are in the research note (Lotte: two light blue-grey glass towers with silver mullions on a curved stone podium, red-and-cream checker forecourt; Kan Thar Yar is by Kandawgyi Lake, not Inya Lake: four blue-grey glass towers on a podium). Not changed.
- **Myanmar Gems Museum:** no photo of the building exists online (only satellite: terracotta hip roofs). Not changed; a photo from the owner is needed. The venue site is also ~330 studs from the real spot (35224, 18355).

## The bank moved into the UFC (owner, 30 Nov: "Yes, move it"; saved v2548)
Research: [[2026-11-30 Research - CB Bank UFC inside and surroundings]] (copy of `build/landmarks/ufc_bank_research.md`) (Google photo Mar 2026, ATM lobby Jan 2023, UFC lobby 2019 / Jan 2024).
- **The game's CB Bank is now the real CB Bank in the UFC's east wing.** `Config.YangonVenues.Sites.bank` = the hall frame inside `Landmarks.CBBankHeadOffice` (`inside = "CBBankHeadOffice"`, 70 x 100, 22 high), and `Bank.buildInside` builds only the inside. The fast travel spot is in Maha Bandula Road's near lane (`kerbDepth`).
- **Inside, from the photos:**
  - A cream stone floor, white ceiling with downlights, a curved bulkhead with a warm cove and a blue LED strip.
  - 6 curved low white service desks with glass dividers and orange customer chairs, and 3 TV screens with the CB Bank logo.
  - A lift on the west wall, and the ATM lobby (6 blue ATMs in white bays, dark grey floor, orange chevron tape) behind an ATM LOBBY sign.
  - Waiting seats, queue ropes, plants and staff desks: cleaned Creator Store pieces in `ServerStorage.VenueKit`.
  - The vault at the back is the game's robbery vault. No photo exists of it. The robbery parts are the same as before (`Bank.vaultParts`).
- **Outside (Studio, `CBBankHeadOffice...CBFront`):**
  - CB's glass shop front in the east half of the ground band, with steel mullions, a blue fascia band, the CURRENCY EXCHANGE | ATM LOBBY | CB BANK UFC sign and an open sliding-glass door.
  - The middle shows the UFC's own closed glass doors.
  - A paved forecourt level with the pavement replaces the sunken lawn, with two steps and 4 planter boxes.
  - The tower's walls now start inside the podium, over the hall's ceiling. The originals are in `ServerStorage.BankMove_backup`.
  - **A `Malls.build("ufc")` rebuild would lose all of this.** Do not re-run it without carrying these over.
- **The old bank lot (38525, 45372) is back to real buildings.** Its pad and keep-out boxes went to `BankMove_backup`, and the 5 buildings it had removed are back as shells. The client kit builds their detail again.
- **Not checked in Play** (this PC can't run Play with the place open): getting in on foot, cracking the vault, the door swing, the alarm and the drive to the drop-off. The Edit build of the hall ran with no errors.

## Street furniture on the malls (owner, 30 Nov: "insert basic items from tool box", "for example benches", "not just for the banks")
- `tools/yangon/VenueDress.luau` (`ClaudeTools.VenueDress`: `kit`, `run`, `undo`) puts benches, bins and planters along each mall's street faces, one piece every 16 studs.
  - The pieces are cleaned Creator Store models in `ServerStorage.StreetPropKit`.
  - They stand 1.5 studs clear of the wall, never on a carriageway or another part, and leave the middle 22 studs of each face free for the entrance.
  - 160 pieces in all, in a `StreetProps` folder per mall.
- **Car showrooms (owner: "Yes, do showrooms"; saved v2550):** `VenueDress.showrooms()` puts the pieces on each showroom's own `Forecourt` slab, against the glass. Each side of the door gets a planter at the end of the front, then a bench with a bin beside it, all facing the road; the middle third stays free for cars. 75 pieces on 22 showrooms. Arr Mahn Thit (3) and United Diamond (University Ave) got none (no free spot). Ground was poking through the Nissan Kamayut and Dream-Build forecourts: cleared.

## Venues checked against Google Maps; the Gems Museum built and the gem venue moved into it (saved v2554)
Owner, 30 Nov: "check google 3d on roads how the enviroments and positions of the locations venues and other stuffs look for a more realisitc yangon map".
- **Google Maps in the built-in browser:**
  - Satellite works at street zoom. Yangon has no real 3D buildings (the tilt view is flat imagery).
  - Each place's photo gallery is usable, and that is where the first photos of the Gems Museum building were found.
  - Compare the game from above with Studio's own camera moved there (`CurrentCamera.CFrame`, wait 4 s). A `screen_capture` with its own camera position shows grass over the roads.
  - Turn off the Atmosphere density for the top-down shot.
- **Positions: game venue vs Google pin.**
  - Dealership (Rider Auto) about 15 studs off, Optima Werkz about 60, Lotte about 95, Kan Thar Yar about 130, CB Bank now inside the UFC: all fine.
  - **The Gems Museum was about 335 studs off.**
- **The Myanma Gems Museum and Gems Mart, built 1:1** (`tools/yangon/GemsMuseum.luau`, `Landmarks.GemsMuseum`, on the map's shell of it; reference `Ref - Gems Museum exterior (Google Maps photo, Jul 2024).png`):
  - A cream block of 5 floors.
  - South face: deep balconies with cream slabs in front of a maroon-brown back wall.
  - East face: tall window bays with maroon bands.
  - The round stair tower at the south-east corner, taller than the roof.
  - The arched porch with MYANMA GEMS MUSEUM AND GEMS MART on blue, and steps.
  - A red tiled roof sloping round a flat middle.
  - Flower beds with red-and-yellow kerbs, a pine, and the Myanmar flag on a pole.
- **The game's gem venue is now its ground floor (the real Gems Mart).**
  - `Config.YangonVenues.Sites.gems.inside = "GemsMuseum"`; `GemShowcase` builds only the inside.
  - Wooden counters with glass cases, a light polished floor, cream walls and a white ceiling, from the Google photos (Jul 2024).
  - The real floor-plan board stands inside the door.
  - The cases, the Legends Heart, the shop desk and the alarm work as before.
  - The fast-travel spot is on the compound drive in front of the porch (`kerbDepth`, `kerbY`, which also work for any other venue).
- **The old gems lot (35023, 18623)** is back to its 9 real buildings: pad and keep-out boxes in `ServerStorage.GemsMove_backup`, ground filled back up. One corner on the lot's edge still has a gap.
- **Not checked in Play:** walking in, smashing a case, the shop and the alarm. The Edit build of the hall ran with no errors.

## Lotte Hotel Yangon and Kantharyar Centre built as the real towers; the penthouses moved into them (owner: "Yes, do the towers"; saved v2558)
- **Tool:** `tools/yangon/RealTowers.luau` (`ClaudeTools.RealTowers`: `build("lotte" | "kty")`, `undo`).
  - Outlines and heights are from `build/landmarks/venues2_research.md` (OSM), checked on Google Maps satellite.
  - New glass tiles from `tools/yangon/city/landmark_textures_towers.py`: tower_lotte 98952184591987, tower_kty_a 129205817500967, tower_kty_b 78472826564730.
- **Lotte** (`Landmarks.LotteHotelYangon`):
  - **Serviced-apartment tower (west), 312 studs (104 m):** light blue-grey glass with fine silver stripes.
    - Open ground floor on dark grey round columns, paved, with a walkway to Pyay Rd.
    - The OSM outline grew 5% so the game's 84-stud penthouse fits inside the wedge.
  - **Hotel tower (east):** a long slab with a rounded lake end, on a curved 3-storey podium (glass under a grey stone band, silver fins on the drive side, grass roof).
  - **Porte-cochère:** a dark flat canopy on round silver columns, LOTTE HOTEL YANGON in white on its fascia, red-and-cream checker pavers, and a round planted island.
  - **Lakeside deck:** grey stone, a turquoise infinity pool with a black rim, 7 palms, black chairs.
  - The old lot's pad is gone; it and the keep-out box are in `ServerStorage.RealTowers_old`.
- **Kantharyar** (`Landmarks.KantharyarCentre`):
  - **Podium:** 66 studs tall over the whole OSM block, with the mall door on Kan Yeiktha Rd.
    - The door has a big flat dark-grey canopy on slim dark columns, KANTHARYAR SHOPPING CENTRE on its top edge, KANTHARYAR on the wall above, and black planters.
  - **NE tower:** blue-grey glass with dark stripes and a dark crown band. The real crown carries a hotel brand, left off.
  - **NW tower:** pale blue glass with stacked corner balconies on its lake face. Photo 01 is taken from the lake looking south, so its left is east.
  - **SW tower:** the residence, with a white balcony grid.
  - **SE tower:** the office.
- **The penthouse towers (`Towers.lua`, sites `tower_aurum` / `tower_crown`) now use the real buildings** (`inside`, `lobby` / `top`, `h`, `roof`):
  - **Lotte:** the glass lobby with lifts and the sales desk stands in the serviced-apartment tower's open ground floor, facing Pyay Rd. The penthouse is in its top floor, where the outer glass is see-through.
    - No roof terrace, because no rooftop shows in any photo; the lift offers Penthouse only.
  - **Kantharyar:** the lobby is just inside the mall door. The penthouse is in the residence tower's top floor, with the roof terrace (pool, telescope, helipad): the real building has a rooftop pool.
  - The game's own tower bodies, plazas, stone piers, gold crown and spire are left off; the real building is the outside.
  - The fast-travel spots are on Pyay Rd and Kan Yeiktha Rd.
- **Not checked in Play:** riding the lifts, buying a penthouse, the party mode and the roof.
  - The Edit build of both runs with no errors.
  - Lobby floors are at 65.0 / 34.6; penthouse floors at 342.9 / 253.5 (Lotte: 1.27 lower since the second pass below, its ground is 63.5).

## Lotte made closer to the real one (owner: "make the lotte hotel 1:1 as real life"; saved v2560)
New references, both in the vault:
- `Ref - Lotte Hotel lakeside pool and hotel tower (Google Maps, owner photo Jun 2022).png`.
- `Ref - Lotte residences tower from Pyay Rd (Google Street View, Jun 2018).jpg`.
- Google satellite at street zoom.
Google Maps shows only a few photos without signing in; Street View works on Pyay Rd.

Changes (`tools/yangon/RealTowers.luau`):
- **Serviced-apartment tower:**
  - The face to Pyay Rd stays flat; the long south-east side is now a smooth curve (bowed outline).
  - The curved part rises 8 studs (about 2 floors) over the flat part, with a dark vertical recess where they meet, as in Street View.
  - The glass is tinted darker blue-grey to match.
- **Hotel tower:** its long south face bows out, with the rounded lake end.
- **Podium:**
  - Drive (north) side: grey stone band with silver fins.
  - Lake sides: glass up to a thin white roof that overhangs, like the pavilion in the photo.
- **Lakeside, moved to the south-east lobe at the water's edge** (the lake is at y 40, the terrace at 52 on a stone base):
  - The 2-storey glass pavilion with mullions, a mid floor, a thin white overhanging roof and warm lights.
  - The long infinity pool with a black rim on the lake edge.
  - White loungers and umbrellas between them.
  - The wooden deck with red bean bags at the east end, and royal palms.
  - The old pool by the hotel's south side is gone; that spot is lawn again.
- **Pyay Rd:**
  - A tan stone boundary wall inside the pavement, with a gap for the walkway and a LOTTE HOTEL YANGON name plate.
  - A row of shade trees on the pavement.
- **Top floor:** the glass round the penthouse is tinted like the rest (30% clear) so it no longer shows as a pale band.
- **Config:** the penthouse site's ground is now 63.5 (the curved outline changed the ground reading).

Still not 1:1:
- The hotel tower's exact floor count and height are estimated (16 floors, about 74 m).
- Night lighting (the LED crown edge in the photo) is not built.
- The drive's oval island is not checked against a photo.

## Myanmar Plaza area checked against Google Maps (owner: "Myanmar Plaza area"; saved v2563)
- **Already matching** (satellite 2026): Myanmar Plaza's outline with the round roof drum, the half-round front court, Sedona, Melia, the road layout and the green median. Inya Lake's edge is OSM's: the lawn strip west of Kabar Aye Pagoda Rd is ~44 m wide in the game, which is plausible.
- **Changed: the lakeside strip west of Kabar Aye Pagoda Rd, z 26900 - 27700** (`tools/yangon/KabarAyeLakeside.luau`, `Yangon1to1.Parks.KabarAyeLakeside`):
  - Reference: `Ref - Kabar Aye Pagoda Rd lakeside strip, fan palms (Google Maps 360 at Lan Ni Lay bus stop).jpg`. The strip is a mown lawn with short fan palms (about 5 m) in rows about 10 m apart, pink-flowering shrubs and white planters, with no round shade trees.
  - 54 fan palms (`StreetPropKit.FanPalm`, cleaned Creator Store model, 15 - 20 studs) and 27 groups of shrubs.
  - Keep-out boxes `kabaraye_lake_<z>` keep the client kit's trees off the lawn only. The pavement, its lamps and the bus stop stay.
- **Next reference:** `Ref - Sedona from Kabar Aye Pagoda Rd at night (Google Maps photo, May 2026).png` (the white tiered-roof building and the dark glass tower with a lit vertical strip and its name on top).
- **Studio trap (30 Nov evening):** after 13 hours open, Studio held 20 GB but only 3 GB in RAM. It stopped drawing terrain and meshes, and calls timed out. A restart is the fix: save, then kill it and start it again with `-task EditPlace`.

## Studio would not reopen the place (30 Nov, 21:28 - 23:03)
- After the memory restart, 4 attempts to open the place failed the same way. Studio joins the Team Create server, waits about 20 minutes (memory stays near 1.7 GB, nothing downloads), then the log reads "Client has been disconnected with reason: Error while sending data, please reconnect" and `OpenPlaceFailure`.
- Roblox's own services were returning 500 / 503 errors all evening (develop.roblox.com, apis.roblox.com), so this is on Roblox's side, not the place. The place is safe: last saved v2563, everything pushed.
- **Waiting for Studio:** `tools/yangon/MPJunctionIsland.luau` (the corner island's toddy palms and rain trees), and pictures of the lakeside fan palms against the 360 photo.
- **To open it again:** start `RobloxStudioBeta.exe -task EditPlace -placeId 121430381830562 -universeId 10769952933`, or open City Legends from Studio's start page. It needs ~30 min and ~20 GB.
