--!strict
--[[
	Showrooms (shared, 1 Jan 2027; owner: "put cars in the dealerships and show rooms too, also u can buy cars from any
	showrooms"): every car dealer of the map, where its door and road are, and the cars that stand in it.
	  * server/Dealership: buying, selling and test drives count as "at the dealer" in any of them; a car starts at `arrive`
	  * client/ShowroomCars: builds the cars of the nearest one, on this player's machine only
	  * TravelSpots and Minimap: a sign on the map each
	The halls are tools/yangon/Dealers.luau's (their doorway: tools/yangon/ShowroomDoors.luau). Rider Auto Premium Exclusive
	builds its own cars (Dealership.lua). Only cars sold for cash stand here: an Import can't be bought (tools/market/test_showrooms.py).
]]
export type Room = {
	id: string,
	name: string,
	at: CFrame, -- on the floor in the middle, looking out to the road
	size: Vector2, -- width along the road, depth
	door: Vector2, -- the doorway: its middle left (-) or right (+) of the middle, its width
	arrive: CFrame, -- on the nearest lane (or the forecourt), where a bought or tested car starts
	cars: { string },
	slots: { CFrame }?, -- open yards: the places by hand
}

local function look(x: number, y: number, z: number, dx: number, dz: number): CFrame
	local p = Vector3.new(x, y, z)
	return CFrame.lookAt(p, p + Vector3.new(dx, 0, dz))
end

local function hall(id: string, name: string, at: CFrame, w: number, d: number, doorX: number, doorW: number, arrive: CFrame, cars: { string }): Room
	return { id = id, name = name, at = at, size = Vector2.new(w, d), door = Vector2.new(doorX, doorW), arrive = arrive, cars = cars }
end

local Showrooms = {}

local yard = look(28387, 71, 33731, 0.257, 0.966)
Showrooms.List = {
	-- Rider Auto, the first showroom (Ma Kyee Kyee Street): under the lit ceiling, noses to the yard, like the photos
	{ id = "sr_rider", name = "Rider Auto Sanchaung", at = yard, size = Vector2.new(46, 88), door = Vector2.new(0, 16), arrive = look(28388, 70.2, 33776.5, -1, 0.01),
		cars = { "nisun_r34", "toyoka_supra_mk4", "pleiad_gdb", "nisun_350z", "ronin_ct9a" },
		slots = {
			look(28402.7, 71, 33734.7, -0.966, 0.257), look(28400.9, 71, 33727.9, -0.966, 0.257), look(28399.1, 71, 33721.2, -0.966, 0.257),
			look(28397.3, 71, 33714.4, -0.966, 0.257), look(28395.5, 71, 33707.6, -0.966, 0.257),
		} },
	{ id = "sr_green", name = "Green Auto Car Sale Center", at = look(30990, 61.1, 28512, 0.45, -0.89), size = Vector2.new(60, 80), door = Vector2.new(0, 16), arrive = look(31021.2, 60.5, 28469.6, 0.886, 0.464),
		cars = { "lexis_lx570", "bentz_gls", "toyoka_chaser", "bentz_g63" },
		slots = { look(30989.6, 61.11, 28501.6, -0.559, 0.829), look(30979.9, 61.1, 28495.4, -0.358, 0.934), look(31017.3, 60.75, 28529.9, -0.891, -0.454), look(30988.6, 60.99, 28530.4, -0.052, 0.999) } },
	hall("sr_soueast_amt", "Arr Mahn Thit (3)", look(27440, 58.98, 29733, 0.9613, -0.2755), 36, 55, 4.5, 8.9, look(27506.1, 58.6, 29718.8, 0.270, 0.963), { "toyoka_ae86", "bnw_330i_g20", "pleiad_zc6" }),
	hall("sr_ttas", "TTAS", look(35080, 88.56, 30635.65, 1, 0), 121.3, 132, 17.35, 17.3, look(35235.2, 87.6, 30663.7, -0.197, 0.980), { "lexis_lx570", "toyoka_supra_mk4", "toyoka_chaser", "toyoka_ae86", "bentz_g63", "nisun_gtr" }),
	hall("sr_prestige", "Prestige Automobiles", look(27323, 57.13, 29397, 0.9613, -0.2755), 111, 102, -9.2, 18.5, look(27409.2, 55.5, 29363.4, 0.218, 0.976), { "bnw_330i_g20", "bentz_s680", "bentlee_contgt", "bentlee_bentayga", "bentz_cls63s", "bentz_gls" }),
	hall("sr_orient", "Super Seven Stars", look(30425, 72.39, 16794, 1, 0), 115, 102, 0, 16.4, look(30578.4, 70, 16804.8, -0.186, 0.982), { "nisun_gtr", "lexis_lx570", "bentz_cla45", "pleiad_gc8", "audy_r8" }),
	hall("sr_dreambuild", "Prime Automotive", look(30784, 63.49, 16421, -1, 0), 53, 41, 0, 10.6, look(30711.4, 62.8, 16413.5, 0.208, -0.978), { "bentz_cla45", "nisun_350z" }),
	hall("sr_mingalar", "Apex Mingalar", look(23726.37, 19.73, 25673.09, 0.7071, -0.7071), 94, 66, 0, 18.9, look(23775.4, 18.2, 25622.6, 0.765, 0.644), { "toyoka_chaser", "lexis_lx570", "toyoka_supra_mk4", "toyoka_ae86", "lexis_lx570" }),
	hall("sr_nissan", "Horizon Kamayut", look(27655.54, 67.48, 30477.44, 0.9613, -0.2755), 110, 64, -9.1, 18.3, look(27716.7, 66.4, 30450.5, 0.266, 0.964), { "nisun_r34", "nisun_350z", "nisun_gtr_nismo", "nisun_gtr", "nisun_r34", "nisun_350z" }),
	hall("sr_inspire", "Inspire Auto", look(35204, 97.46, 33450, -0.9851, -0.1720), 57, 60, 0, 19, look(35130.9, 96.9, 33435, 0.277, -0.961), { "ronin_cz4a", "pleiad_gdb", "bentz_cls63s" }),
	hall("sr_essential", "Essential Motors", look(30391.85, 73.25, 17227.94, 0.9848, 0.1739), 57, 66, 0, 19, look(30498.8, 71.3, 17245.9, -0.166, 0.986), { "audy_r8_lw", "bentz_cla45", "bentlee_contgt" }),
	hall("sr_udm_parami", "United Diamond Motor Parami", look(38544, 19.16, 19217, 0.9400, -0.3413), 51, 69, 0, 17, look(38612.7, 17.7, 19191.7, 0.363, 0.932), { "nisun_350z", "nisun_r34", "nisun_gtr" }),
	hall("sr_union", "Union Group", look(42261.77, 27.13, 25858.74, 0.9400, -0.3413), 75, 75, -9.4, 18.8, look(42307.1, 26, 25832.3, 0.353, 0.936), { "ronin_cp9a", "pleiad_zc6", "lexis_lx570", "bentz_g63" }),
	hall("sr_cds", "CDS EV Showroom", look(24020, 19.18, 25781, -0.9397, 0.3419), 72, 78, -9, 18, look(23945.9, 17.7, 25816.6, -0.274, -0.962), { "bnw_330i_g20", "bentz_cls63s", "audy_r8" }),
	hall("sr_silverline", "Silverline Motors", look(36152, 81.15, 30338, -1, 0), 108, 81, -9, 18, look(36073.6, 80.4, 30342.1, 0.240, -0.971), { "lambrini_urusp", "ferrara_458spider", "audy_r8_lw", "bentlee_contgt", "bentz_s680" }),
	hall("sr_jpm", "JPM Car Sales Center", look(35319, 57.23, 29001, -0.3436, 0.9391), 84, 57, -10.5, 21, look(35313.7, 55.2, 29048.7, -0.970, -0.242), { "toyoka_chaser", "lexis_lx570", "bentz_gls", "nisun_350z" }),
	hall("sr_s1717", "1717 Car Sales Centre", look(47364.42, 24.56, 26166.76, -0.7187, -0.6953), 75, 90, 9.4, 18.7, look(47308.2, 23.3, 26099.3, 0.697, -0.717), { "bentz_g63", "ronin_cz4a", "toyoka_chaser" }),
	hall("sr_lakeside", "Lakeside Motors", look(28121.37, 39.86, 23850.83, 0.9848, 0.1739), 78, 120, 9.7, 19.5, look(28222.9, 36.3, 23878.7, -0.186, 0.982), { "audy_r8", "bentlee_bentayga", "nisun_gtr", "bentz_cla45" }),
	-- (its road has no lane near: out on the forecourt)
	hall("sr_mmcm", "MMCM", look(41942.89, 21.39, 25341.72, 0.9400, -0.3413), 116, 54, 0, 16.5, look(41975, 21.1, 25330, 0.3413, 0.9400), { "ronin_cp9a", "ronin_ct9a", "ronin_cz4a", "pleiad_gc8", "pleiad_gdb", "pleiad_zc6" }),
	hall("sr_sompact", "Myo Motor", look(40333, 33.35, 29375, -1, 0), 64, 64, 0, 21.2, look(40275.4, 31.9, 29376.2, -0.113, -0.994), { "toyoka_ae86", "pleiad_gdb", "nisun_350z" }),
	hall("sr_innogen", "Innogen", look(38066.44, 57.50, 26319.14, 0.1720, 0.9851), 99, 90, -8.2, 16.5, look(38077, 57.2, 26378, 0.1720, 0.9851), { "bentz_s680", "lambrini_urusp", "ferrara_458spider", "bentz_cls63s", "bentlee_contgt" }),
	hall("sr_udm_univ", "United Diamond Motor University", look(33678, 69.94, 28667, 0.6016, -0.7988), 42, 48, 0, 14, look(33720.3, 66.2, 28611.2, 0.789, 0.614), { "nisun_r34", "nisun_gtr" }),
} :: { Room }

-- where its cars stand: a row behind the glass, turned to the door and leaving it free, then the row behind
function Showrooms.slots(room: Room): { CFrame }
	if room.slots then
		return room.slots
	end
	local list: { CFrame } = {}
	local w, d, doorX = room.size.X / 2 - 8.5, room.size.Y / 2, room.door.X
	local function stand(x: number, z: number, turn: number)
		if #list < #room.cars and math.abs(x) <= w then
			table.insert(list, room.at * CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(turn), 0))
		end
	end
	-- (the first three are all a phone builds: the two at the door and the one you walk up to)
	local beside, back = room.door.Y / 2 + 7.6, -d + math.min(38, d * 2 - 12.5)
	for k = 0, 9 do
		stand(doorX - beside - k * 17, -d + 13, -30)
		stand(doorX + beside + k * 17, -d + 13, 30)
		if d * 2 > 47 then
			if k == 0 then
				stand(doorX, back, 20)
			else
				stand(doorX - k * 20, back, -20)
				stand(doorX + k * 20, back, 20)
			end
		end
	end
	return list
end

-- the showroom this place is at (reach = studs past its walls), or nil
function Showrooms.near(pos: Vector3, reach: number): Room?
	for _, room in Showrooms.List do
		local p = room.at:PointToObjectSpace(pos)
		if math.abs(p.X) < room.size.X / 2 + reach and math.abs(p.Z) < room.size.Y / 2 + reach and math.abs(p.Y) < 30 then
			return room
		end
	end
	return nil
end

return Showrooms
