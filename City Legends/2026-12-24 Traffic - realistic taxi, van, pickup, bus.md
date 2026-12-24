# Traffic: realistic taxi, van, pickup and bus (24 Dec 2026)

The four traffic vehicles we drew in code (white boxes) have new shapes made from real sizes and photos. **Status: files are ready, not uploaded, not in the game yet.** Owner's goal: "max realism and not lag the players in fps and memory and ping".

![[2026-12-24 Traffic - taxi, van, pickup, bus (before and after).jpg]]

## What was built
One script makes everything again: `Games/CityLegends/tools/traffic_cars/build.py` (under 2 minutes). Files: `imports/sync/traffic_cars/traffic_cars.glb` (all four) and `traffic_atlas.png`. These two are not in git; run the script to get them back.

| Vehicle | Triangles (limit) | Parts | Size in metres (long x wide x high, mirrors included) |
|---|---|---|---|
| Taxi wagon `Traffic_A_probox` | 5,812 (6,000) | 6 | 4.21 x 1.95 x 1.65 with the sign |
| High-roof van `Traffic_C_hiace` | 5,668 (6,000) | 6 | 4.85 x 2.13 x 2.10 |
| Pickup `Traffic_H_carry` | 4,158 (6,000) | 6 | 3.40 x 1.76 x 1.97 with the canopy |
| City bus `Traffic_D_ybs` | 5,975 (9,000) | 6 | 11.00 x 2.88 x 3.20 |

- Same names, directions and wheel pivots as today, so the swap needs no code.
- `Body` = paint only, no picture: soft shadows and shut lines are in the corner colours, so the game can tint it per livery.
- `Detail` + 4 wheels = one shared 1024 picture (glass, lamps, grilles, rims, canvas).
- No names, badges or letters. The bus board and front plates are blank.
- Cost: with 28 cars on the road about 9 or 10 are these. That is about 52,000 triangles instead of 6,000, same number of parts, one extra picture.

## Real sizes used
| | Length x width x height (mm) | Wheelbase | Tyre radius used |
|---|---|---|---|
| Probox | 4195 x 1690 x 1510 | 2550 | 0.290 m |
| Hiace long, high roof | 4840 x 1880 x 2105 | 2570 | 0.347 m |
| Carry DA16T | 3395 x 1475 x 1765 | 1905 | 0.268 m |
| Aero City 540 | about 10,990 x 2490 x 3000 (3200 with air-con) | 5400 | 0.525 m |

Sources: Toyota's vehicle lineage pages ([Probox](https://www.toyota-global.com/company/history_of_toyota/75years/vehicle_lineage/car/id60012554A/index.html), [Hiace](https://www.toyota-global.com/company/history_of_toyota/75years/vehicle_lineage/car/id60015464/index.html)), carsales.com.au and Wikipedia (Carry), Wikipedia and truckdeal.com.ph (Aero City). **Not confirmed:** the pickup and bus tyre sizes, and the canopy height (measured from one photo).

## Photos looked at (Wikimedia Commons; looked at only, none used as a picture)
- **Taxi:** Yangon taxi 02, 03, 04 (2016), Taxi in Yangon, Yangon taxis 01, Toyota Probox Van DX (front, rear), 2002 Toyota Probox 01, 02.
- **Van and canopy pickup:** Sule Pagoda - Traffic - Yangon 2 (3 May 2021), Toyota Hiace H200 (China, Bangkok, side and rear views).
- **Pickup:** Yangon taxi 06 (2016), Suzuki Carry Truck KC 4WD DA16T (front, rear).
- **Bus:** YBS buses in Yangon (January to April 2017), Hyundai Aero City (Bangkok, Air Force No.209), Nha Trang bus 08, Hanoi bus 15.

What the photos gave: black bumper corners joined by a strip under the plate and a rubbing strip on the taxi's doors; tall lamps beside the taxi's tailgate; a canvas canopy on hoops with side rails and a step bar on the pickup; the white board over the bus windscreen, two folding doors on the right side, the driver's big window on the left.

## Putting them in the game
1. Import `traffic_cars.glb`, run `TrafficLOD.newSet` as before. Check that `Detail` and the wheels carry the picture as **TextureID** (a SurfaceAppearance hides the soft shadows) and that `Body` has none.
2. **Use RenderFidelity Precise on these four.** `tidy()` sets Automatic, and Roblox then thins the mesh from about 20 studs ([[2026-12-24 Cars - crumpled bodies and wrong lamps]]). In `TrafficLOD.luau`, `T.newSet`, right after `tidy(d)`:
```lua
if d:IsA("MeshPart") then d.RenderFidelity = Enum.RenderFidelity.Precise end
```
3. Optional, puts the number plate in its real place. Without it the plate sits a little low on the taxi and van and floats up to 10 cm behind the panel, because the meshes have box collision and the ray stops at the box. In `TrafficBodies.lua`, `rearPlate`, replace the lines from `if not hit then` to `local pos = ...`:
```lua
local k, inset = m:GetAttribute("PlateK"), m:GetAttribute("PlateIn")
if not hit and not k then
	return nil
end
local pos = if k
	then cf.Position + Vector3.new(0, box.Y * (k - 0.5), box.Z * (inset - 0.5) - 0.06)
	else (hit :: RaycastResult).Position - away + Vector3.new(0, 0, -0.06)
```
Attributes to set on each model (`PlateK`, `PlateIn`): probox 0.402, 0.0254; hiace 0.352, 0.0164; carry 0.300, 0.0162; ybs 0.301, 0.0037.

The van's hitbox grows about 0.6 studs in width (real width; the old one was too narrow). The pickup's grows about 0.7 studs in height (canopy).

## Checks
- Flicker test at game size: 0 pairs of faces closer than 0.05 studs, on all four. 0 faces the wrong way round.
- 3D gate: triangles and views pass. "Sheet" fails: the ChatGPT drawing step was skipped, we worked from photos and real sizes.
- Looked at in Blender with back faces hidden, as Roblox does: six sides, close up, and from a driver's seat at 15, 30 and 60 studs, next to today's cars.
- **Not checked:** anything in Roblox (light, night, phone fps), and nobody but the builder has judged the look.

## Lessons
- **Today's boxes are partly inside out.** The front and rear faces of `yangon_traffic_cars_v2.glb` look inward, so from behind you see into a hollow car unless Studio draws both sides. Found with a ray test from outside on the file; Studio's own copy was not opened. Run that test on every new model.
- **Cut windows, lamps and shut lines into one skin** instead of laying plates on top: nothing can flicker, and the seams are real.
- Big flat triangles smear shading. Keep one extra row of points where a panel starts to bend.

## In the game since 24 Dec (place version 2704)
- **Shared picture now 512 x 512 (133757648423751).** The 1024 one (83133119412406, it came inside the model) failed to load in Play, and the cars were grey.
- Model asset 87588228996962. The four old boxes in `ReplicatedStorage.TrafficModels` are replaced. All parts Precise, plates sit in their frames (`PlateK` / `PlateIn`).
- A Probox has the taxi sign on its roof, so it now always gets the red taxi plate (was half of them).
- **Seen in Play:** day (front, rear, driving), night, plates, wheels turning, bodies stay whole. Low-end: only the numbers were measured.
- **Cost at Myanmar Plaza** (Studio, day / night, before -> after): normal 4.66M -> 4.48M and 4.84M -> 4.37M triangles, low-end 4.10M -> 3.28M and 4.05M -> 3.37M. Draw calls about +4% (2,970 -> 3,089). So no visible extra cost: traffic changes from minute to minute, so read these as "about the same". The falls are NOT from the new cars.
- Sun shadow triangles by day went up, 565k -> 780k to 1,308k. In the one test with their shadows off, about 330k of that was the traffic; the rest was not pinned down. Low-end draws no shadows.
- Not checked: a real phone.
- **Good to know:** the other traffic cars are light copies of our real car models and stay that way; cars are never simplified to save speed. Traffic cars have no working lamps.
