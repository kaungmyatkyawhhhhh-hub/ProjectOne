# 30 December: Dala bridge, roads, traffic lanes (saved clean as 3295, then 3300)

**In the game now**
- **Dala bridge** rebuilt from photos: three ramps, towers, cables, lamps, toll gate, traffic both ways. Drove up from the city side: smooth, 0 to 105. 60 fps by day and at night. Tool `tools/yangon/DalaBridge29.luau`.
- **Roads A and B:** the join under flyovers and one roundabout (43 new pieces), road lines of the whole map redrawn (752 pieces). Tool `tools/road_surface/RoadSwap29.luau`.
- **Cars drove inside each other:** on 164 stretches (15,600 pieces) two lanes of one road lay on ONE line. The outer lane now ends there, its cars change into the inner one and back out. Left: 175 pieces, most on Baho Road. Tool `tools/yangon/city/lanes_merge30.py` (without `--write` it only counts).
- **The Central:** green wall gone, lane, hedge and posts from photos; 179 buried old building records cut out. **Sedona:** materials.
- **Sky at dusk** is no longer purple. Roblox dyes the sky from sun clock 18:15, so the sun clock jumps 18.1 to 21.7 at game hour 19.4.
- **Lamp without a pole** (Rider): a keep-out box removed the pole, not its lamp head. Now both go.

- **3300:** softer tyre wear on the bridge, calmer bridge lights, cables no longer end in the air where a venue took their pole (Optima), grass lumps off the roundabout's pavement, Novotel: white wall and trees like the photos, old toy van gone (`PlacesSmall30.luau`); Sedona's round bay is green glass.

**Lessons**
- A see-through picture is drawn in hard steps unless the part has Transparency 0.02. Road wear: only darker than the road, never paler.
- Test switches (`_G`) are gone after the one-button check: load the kit again, or the Play uses the live save store.
- After new road pieces run `PaveSink28`, but plan only squares deeper than 2.4. All of them = 284,323 boxes (built by mistake, removed). 4,765 now.
- Old pieces waiting in ServerStorage cost gigabytes: `done()` as soon as it is judged.
- A new lane height needs every lane on that road checked, not only the ones the brief names.
- Real lattice pictures look like codes to the upload check: leave them out.

**Not done:** 25 more roundabouts (C), 76 flyover feet (D), Baho Road's third lane, own sounds for the bridge. The Burmese name on the toll gate needs a reader.
**Way back:** place version 3286.
