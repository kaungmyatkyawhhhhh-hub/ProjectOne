# Lights at night (29 Dec 2026)
Owner: "The lights are so bad", "not just traffic lights, i meant all the lights". Bar: a post on social media where nobody suspects a game.

## What was wrong, and the rule behind it
- **Traffic cars, first try:** one glow strip per car. It hung in front of the nose, was a thin streak from the side and painted red patches on the road. **Rule: look at a light from the front, the side, three-quarter and behind before showing it. Never a coloured patch on dry asphalt.**
- **Second try:** a round light per lamp, but all at one depth. On sports cars the lamp sits up to a stud further back. **Rule: measure the depth on each car, never one number for all.**
- **Now:** probox, HiAce, YBS and carry share one picture, so one light mask (`tools/traffic_cars/lamp_mask.py`) makes their real lens shapes shine: no parts, no extra draws. The other cars have one small round light on the lens. `client/TrafficLamps` LOOK, AT, OTHERS.
- **Street lamps:** the halo was 5.5 studs wide, a white ball. Now 3.6 studs + 9 pixels: a point near and far (`Config.NightLamps`).
- **Windows:** nearly all orange and burnt out. Now half as strong and close to white (`WorldFx` FACADE_GLOW, FACADE_TINT, NIGHT_TINT, WINDOW_AMBER, WINDOW_YELLOW). In 26 real night photos six in ten lit rooms are cold white.
- **Own car:** the red light on the road behind was far too strong (0.35 to 0.14, braking 1.2 to 0.7).
- **Night itself** darker between the lamps (`DayCycle` R_NIGHT), lamp pools a little stronger (`LampPools` MAIN 0.43, SIDE 0.22). 60 fps at the start junction on the PC; not measured on a phone yet.

## Same day
- **Wires and trees through flyovers** (owner): the fixed map was clean; the game itself put palms, poles and wires there. `YangonRoadside` now looks for a road above or close under each (roadOver, roadAtWire). 70 near and 18 far trees taken out (undo: version 3257). 13 flyovers looked at: nothing crosses.
- **Police without equipment** (owner): handcuffs hung on the guns' off switch. `Config.Guns.Cuffs`: handcuffs always work. Stun gun and pistol stay off until the age rating is answered.
- **PC memory:** Studio held 21 to 25 GB, only 11 to 13 of it the game itself; the rest comes from many test starts and goes only with a restart. A hidden preview copy of the houses (21,000 pieces, never saved) was taken out of Studio. **Rule: restart Studio after about 10 test starts, no big Python job next to a Play.**

## Next, the owner's words
"most part of central, myanmarplaza-melia transition, melia, dala bridge, novotel, sedona, lotte, optima werkz, rider auto, all the gas stations are so unrealistic. it must look realistic to the point where i post on social media and they dont suspect that its a game"
One place at a time, against recent photos from the same spot, judged by somebody who did not build it. Order: 1 Myanmar Plaza to Meliá (new players start there), 2 Meliá, 3 Sedona, 4 Novotel, 5 The Central, 6 gas stations (one kit, many places), 7 Optima Werkz and Rider Auto, 8 Lotte, 9 Dala bridge.
Also open: 17,500 parked cars (calculation stopped to free memory: `tools/yangon/city/parked_1to1.py`), light out of open shops, unlit signs.
