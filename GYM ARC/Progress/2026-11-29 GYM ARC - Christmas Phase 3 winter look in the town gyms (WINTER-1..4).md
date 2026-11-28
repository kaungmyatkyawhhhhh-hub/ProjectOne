---
tags: [gym-arc, progress, christmas, map, review-loop]
date: 2026-11-29
---

# Christmas Phase 3: winter look in the 5 town gyms (review rounds WINTER-1 to 4)

Follows [[2026-11-29 GYM ARC - Christmas 2c.1 2c.3 2c.5 (invite canes, notifications, streak + weekly codes)]]. Last save: **v2130** (Studio, not published; pre-save steps done).

## How it switches on and off
- Each gym has a folder `Town.<Gym>.Xmas` with the attribute `XmasDecor`.
- AdventService collects these folders with the Starter Gym's XmasHide/XmasLift parts. Its 30 s loop moves them to ServerStorage while `Advent.Active()` is false, the same switch as `Gym.StarterGym.Xmas`.
- Tested in Play: all 5 folders are present while the event is on, and there are no errors.
- Helpers: `ServerStorage._Builders.XmasGymDecor` (Folder, Tree, Garland, Wreath, Lights, SnowCap).
- No new meshes. Every piece reuses the Starter Gym's low-poly kit: the LandmarkTree with its presents, GarlandMesh, WreathMesh, LightSpan, PresentMesh and a mine Cart.
- 973 parts in total, all anchored, with collision, query and touch off. No new particles (phone FPS).

## Per gym
| Gym | What it got |
|---|---|
| Members | tree 10.6 studs in the back-left corner (-38.5,10.5); garland along the glass header; string lights on the ceiling; 2 wreaths by the +10% GAINS panel |
| VIP | tree 12.7 studs at the far end of the hall (69.5,10.5); garland along the glass; one swag on the marble wall left of the panel; 3 wreaths on the marble wall; 2 neutral fill lights (225,230,240, 0.35, range 14) |
| Golden Era | tree 14 studs in the front-right corner (-115.5,103.8); garlands on the front brick wall, the back wall and the cream wall, plus a wreath above the cream wall. Outside: snow on the roof and cornices, the window ledges, the awning, the belt course and the 4 planter boxes; a garland over the street door |
| Gem Mine | tree 14 studs in the open floor at the far end, off the track (195,140); amethyst baubles (175,115,235); 4 purple crystals around the base; a mine cart full of presents with a warm glow; 3 garlands on the long ceiling beams; a bulb string under the north beam |
| Beach | tree 13 studs on a 10x10 wood deck pad at the street, clear of the palm (23,170.5); garland on the "Beach gym" arch; 5 bulb strings under the pergola; a small garland bow on each entrance palm; 2 piles of 3 presents by the pergola posts |

- All new bulbs are warm gold 255,212,115. In Members and VIP the neon is 20% dimmer.
- Members `Showcase.Entrance.SparkleSource.RubySparkle` is 60% smaller (old size in the attribute `OrigSizeW1`).
- Not decorated: Powerlifting Gym and Hall of Fame (not in the brief's list).

## Review loop (ChatGPT / Gemini)
| Shot | WINTER-1 | WINTER-2 | WINTER-3 | WINTER-4 |
|---|---|---|---|---|
| Members | 8.2 / 8.3 | 8.6 / 8.9 | 8.8 / **9.1** | **9.0 PASS** |
| VIP | 8.0 / 7.8 | 8.5 / 8.5 | **9.0 / 9.0** | - |
| Golden Era inside | 8.3 / 8.4 | 8.9 / **9.1** | (frozen) | - |
| Golden Era street | 8.6 / 8.1 | **9.1 / 9.0** | (frozen) | - |
| Gem Mine | 7.4 / 7.4 | 8.7 / 8.7 | **9.0 / 9.0** | - |
| Beach | 8.1 / 7.6 | 8.7 / 8.8 | 8.8 / **9.1** | **9.0 PASS** |

**Lessons:**
- A tree dropped into a themed room reads as "pasted in". Tie it to the biome: amethyst baubles, crystals, a present-filled mine cart. ChatGPT: "integration, not decoration quantity".
- Never put garlands over signage: the VIP swags across +25% GAINS were removed.
- Keep trees clear of palm canopies from the street view.

Kept on purpose, and told to the reviewers: warm bulbs and red bows in VIP too (Gemini asked for icy white), and the town snowfall dots in Members.

Shots: session folder `review_w1` (W1-W4).

## Still open
- Phase 7: phone FPS and timing, 2-player MEGA GIFT LIFT, launch end to end with TestLaunchIn.
- Phone/tablet HUD sizes; the mine at night.
- Optional: hide the daily streak toast while the CHRISTMAS window is open.
- The winter decor has not been checked at night or on a phone.
