# Indoor light and roof shadows (24 Dec 2026)

**Problem:** at noon the floors inside the bank and the gem hall were pure white. Two causes:
1. Normal phones and PC: `ShadowTrim` had switched off the shadow of every flat part, roofs too, so the sun shone through them. Fixed: a flat part at least 12 studs both ways with 5 studs of open space under it keeps its shadow.
2. Low-end phones draw no shadows at all, so nothing can keep the sun out. Fixed in `DayCycle.lua` (`underRoof`): on foot inside a building the sun goes down to 15% and the sky light by a third, in about a second.

**What counts as inside:** a solid roof within 80 studs overhead, and something on at least 3 of 4 sides. A flyover, an awning or a bus shelter is open on two sides, so they don't count. Five short rays, four times a second, only with shadows off and only on foot.

**Checked in Play (low-end, 1 pm), sun strength:** gem hall 0.61 (was 4.10), bank 0.61, under a flyover 4.10, pavement by Myanmar Plaza 4.10. Gem hall also looked at in normal mode.

**Not checked:** the other venues, and a real phone.

**Lesson:** never switch a roof's shadow off to save time. A roof's shadow IS the indoor light.
