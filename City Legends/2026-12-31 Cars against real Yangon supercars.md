# Cars against real Yangon supercars (31 Dec 2026)
Owner: "the 1st one just look so fake because the shine, gloss, reflections, every detail ... are different", "compare with real life myanmar supercars", "from outside its super tinted like a 5% tint and from interior inside, its super clear", "the logos are wrong, we should redraw the logos again", "some of the cars license places are wrong", "fix car sizes too".
Real cars studied: [Downshift, Burma Rising](https://www.downshiftaus.com/2016/burma-rising/) (orange Aventador, GT-Rs, 911 turbo in Yangon) and Yangon street videos.

| What looked fake | Done |
|---|---|
| Paint too even and grey | One paint surface for gloss colours: metal .60, deeper tone. Reflection comes from the sky: day sky made paler, like Yangon |
| Grey see-through windows | Dark from outside, clear from the driver's seat (key V). Seven cars had windows and lamp covers in one mesh, so their headlights went black: cut apart with `tools/cars/GlassSplit31.luau` |
| Chrome white | Darker chrome by part name |
| Emblems | Redrawn, our own shapes close to the real idea; the star is a star again. 63 cars |
| Plate not in its holder | Rear plate rows of LP560, LP570, R34, GC8 and LC300 measured on the bare car |
| Sizes | All 63 cars are true size: 3 studs a metre, length and height within about 2 % of the real car (compared with remembered figures, not looked up). The dealer screen hid it: its camera stepped back for long cars. Now one distance for every car (`DealerMenu.lua`) |
| Traffic Chaser: no side windows, white lamps and rims | Roblox swaps small glass meshes for a broken simplified copy when RenderFidelity is Automatic, also up close. Glass and lamps are now Precise on all traffic cars: `tools/yangon/TrafficFix31.luau`, run again after a new traffic model |

**Import or not (owner, 31 Dec):** both Precision Type 42 are sold at the dealer, the 4S stays an import. In `CarMeta.lua` and `tools/economy/model.py`.
**Everyday cars wanted:** Mark X, Crown, Land Cruiser, Alphard. Free models with a clean licence: only the Corolla 2014 is good. Crown S210: ask the maker. Land Cruiser 200: 35 dollars. No usable free Mark X or Alphard. List: `Games/CityLegends/build/newcars31/SHORTLIST.md`.
Open: shut lines (Aventador first), brake discs and tyre tread, bright edge lines on the G63, the look of a clean judge.
