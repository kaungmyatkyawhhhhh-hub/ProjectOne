# Roads: ground, invisible walls, flyover ramps (31 Dec 2026)
- **Ground over the road while driving fast** (owner: "it always happens when i go fast"). Far or fresh ground is drawn coarse and swells over a road half a stud above it. Cure: the ground under every road is cut 14 studs deep, `tools/yangon/RoadTrench31.luau`. Second run: also under the low end of flyovers (ground less than 6 studs under the deck). Run it again after new road pieces. Undo: only version 3316.
- **Invisible walls** (owner: "the annoying invisible things"). `tools/yangon/WallBoxes31.luau` holds every invisible wall box against the drawn walls: 106 stood in the road with nothing drawn, 87 of them rows in the middle of ten junctions at the foot of a flyover. All gone; the second run says 0. Run it after every road batch.
- **Flyover ramps**: all 71 feet redrawn (batch D): the wall slopes down with a striped end, the pavement runs out beside it, the centre line joins. Judge on pictures: 13 of 20 pass, all better than before. Known faults, lane lines first: `Games/CityLegends/build/roads29/HANDOVER.md`.
- Roundabouts 8 to 24 and the ragged borders between two road surfaces are in.
- **City Hall road**: colour from the photos on the whole map (asphalt 116,110,100, worn lines), red and white kerb only at City Hall and the Sule island. The owner said on 27 Nov that these kerbs are not realistic; every photo of this block shows them. Back: `CityHallRoad31.kerb(true)`.
- **Evening light** was violet, now neutral (`DayCycle.lua`, key 19.4).
- Taken away: guard boxes and black cable discs at the roadside (plain box props), floating coloured lamps in the park fence (left from the video build).
- By hand in Studio, in no tool: ground in front of Bogyoke Market is Concrete (x 34764-35204, z 43128-43424); grass cut under the paving of Green Auto (79 cells); poles of the Mahabandula park fence stand on the ground (`IrlNight21Nov.ParkFence`, 8 studs lower).
- A mesh with a SurfaceAppearance ignores its corner colours: baked shadows only work with a plain picture (TextureID).

## Blind judge, round 5 (31 Dec, version 3343)
Twelve pictures, six real and six ours: all six of ours recognised, **0 of 6**. Closest: the flyover ramp by day, then downtown from the flyover. Reasons, most common first:
1. **Traffic cars look like clean toys**: black windows without a driver, no lamp reflections, no dirt, weak shadow under the tyres.
2. **Copies in a row**: the same shutters, laundry and AC units down a street, the same tree and palm shape.
3. **Light without a source**: at night no pools under lamps, no floodlight fading up City Hall, three flat yellow arches.
4. **Road and grass too even**: no polished wheel tracks, oil line, cracks, soil at the grass edge.
5. **Empty**: every real picture has people, parked cars or stalls.
Extra: the pictures inside the open shops look pasted on.
Next round starts with 1 and 3 (the cheapest per picture).
