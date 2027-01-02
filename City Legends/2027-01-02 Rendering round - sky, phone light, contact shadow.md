# Rendering round (2 Jan 2027, in version 3691)

Owner: "Upgrade the entire rendering pipeline to AAA standards … Preserve gameplay and optimise for real-time performance."

**In the game** (`Config.Render37`, each part has its own switch; workspace attribute `Render37Off` for a comparison):
- Evening sky from a real photographed sky (Poly Haven, Belfast Sunset, CC0), used 16.9 to 19.4 h. It lights and reflects on every car and window: the picture changed more from this than from anything else.
- Fill light for weak phones: with shadows off Roblox **ignores `OutdoorAmbient`**, so shade was flat black. Now it goes into the light itself (`Render37Data.fill`).
- Soft dark patches under poles and trees, wires at least one pixel wide (no crawling), lamp streaks on a wet road.
- Weak phones only get the sky and the fill.

**Off:** streaks in the air at speed (`Speed = false`): nobody has seen them yet.

**Not possible in Roblox today:** temporal anti-aliasing, real motion blur, mirror reflections of the street on the road, a colour table. Roblox does its own anti-aliasing and tone mapping.

**Seen in a Play:** evening 17.4, sun going down 17.7 and 16.8, night 20.5, rain at night, weak-phone mode. No errors. **Not measured yet:** the cost per frame (`tools/perf/frame_cost.luau`).
