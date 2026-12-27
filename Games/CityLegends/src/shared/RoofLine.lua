--!strict
-- How high the drawn roof is over the driver's head, in studs from the car's root (the root is at half the car's height).
-- Measured on the real meshes of every car by tools/cars/RoofOverDriver.luau (27 Dec 2026): hair came out through roofs that
-- slope down behind the driver. A car without a roof or without a measurement is not in here: then half its height counts.
return {
	nisun_350z = 1.73,
	bnw_330i_g20 = 1.94,
	bnw_m3_e92 = 2.09,
	bnw_m4_f82 = 1.99,
} :: { [string]: number }
