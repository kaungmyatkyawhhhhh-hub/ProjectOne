--!strict
--[[
	CabinSeats: where the eyes of everybody in a car are (written by tools/cabins/surfaces/seats.py + seats_lua.py).
	Studs from the middle of the car's steering wheel (the attribute SteerMount), x right, y up, z back.
	eye = the driver's, rear = a rear passenger's (x: how far from the car's middle line, on both sides; the wheel's own x is added there).
	A car that is not here: the driver's eye, mirrored and moved back.
]]
local v = Vector3.new
local CabinSeats = {}

CabinSeats.Rows = {
	nisun_350z = { eye = v(0.00, 0.84, 1.59) },
	bnw_330i_g20 = { eye = v(0.00, 0.92, 1.52), rear = v(1.04, 0.76, 4.31) },
	bnw_m3_e92 = { eye = v(-0.00, 0.83, 1.52), rear = v(1.03, 0.83, 4.13) },
	bnw_m3_f80 = { eye = v(-0.00, 0.77, 1.81), rear = v(1.04, 0.77, 4.42) },
	bnw_m4_f82 = { eye = v(-0.00, 0.72, 1.82), rear = v(1.04, 0.72, 4.27) },
	bnw_m5_e60 = { eye = v(0.00, 0.92, 1.52), rear = v(1.04, 0.91, 4.47) },
	bentz_cla45 = { eye = v(-0.01, 0.89, 1.37), rear = v(1.04, 0.89, 4.10) },
	bentz_cls63s = { eye = v(0.00, 0.84, 1.48), rear = v(1.08, 0.84, 4.91) },
	toyoka_supra_mk4 = { eye = v(0.00, 0.92, 1.39), rear = v(0.98, 0.92, 4.09) },
	nisun_r34 = { eye = v(0.00, 1.03, 1.51), rear = v(0.93, 1.03, 3.53) },
	lexis_lx570 = { eye = v(-0.00, 1.31, 1.34), rear = v(1.10, 1.31, 4.30) },
	bentz_g63 = { eye = v(-0.00, 1.32, 1.34), rear = v(1.05, 1.32, 4.18) },
	nisun_gtr = { eye = v(0.00, 0.82, 1.40), rear = v(1.05, 0.82, 3.86) },
	nisun_gtr_nismo = { eye = v(0.00, 0.82, 1.40), rear = v(1.05, 0.82, 3.86) },
	bentz_sl65bs = { eye = v(-0.00, 0.93, 1.52) },
	lambrini_lp570 = { eye = v(0.00, 0.81, 1.52) },
	audy_r8 = { eye = v(-0.01, 0.81, 1.52) },
	audy_r8_lw = { eye = v(-0.00, 0.84, 1.52) },
	audy_r8_4s = { eye = v(-0.00, 0.82, 1.52) },
	mclaran_12c = { eye = v(0.00, 0.80, 1.52) },
	ferrara_599 = { eye = v(0.00, 0.83, 1.52) },
	bentz_sls = { eye = v(-0.00, 0.85, 1.52) },
	porsha_gt3 = { eye = v(-0.00, 0.88, 1.52) },
	bentlee_contgt = { eye = v(-0.00, 0.86, 1.52), rear = v(1.16, 0.76, 4.12) },
	bentlee_bentayga = { eye = v(-0.00, 0.98, 1.52), rear = v(1.10, 0.98, 4.69) },
	lambrini_lp700 = { eye = v(0.00, 0.79, 1.52) },
	lexis_lfa = { eye = v(0.00, 0.85, 0.80) },
	lexis_lfa_circuit = { eye = v(0.00, 0.85, 0.78) },
	lambrini_lp750 = { eye = v(-0.00, 0.80, 1.52) },
	lambrini_lp560 = { eye = v(-0.00, 0.83, 1.52) },
	lambrini_huracan = { eye = v(0.00, 0.79, 1.52) },
	lambrini_performante = { eye = v(0.00, 0.80, 1.52) },
	lambrini_sto = { eye = v(0.00, 0.82, 1.52) },
	lambrini_sterrato = { eye = v(0.00, 0.82, 1.52) },
	lambrini_revuelto = { eye = v(-0.00, 0.79, 1.52) },
	lambrini_lp670 = { eye = v(-0.00, 0.74, 1.52) },
	lambrini_urusp = { eye = v(0.00, 0.81, 1.52), rear = v(1.12, 0.75, 4.33) },
	ferrara_458spider = { eye = v(-0.00, 0.80, 1.52) },
	ferrara_458speciale = { eye = v(-0.00, 0.80, 1.52) },
	lambrini_svj = { eye = v(0.00, 0.79, 1.52) },
	lambrini_svj63 = { eye = v(0.00, 0.80, 1.52) },
	lambrini_lp640 = { eye = v(-0.00, 0.69, 1.52) },
	bentz_gls = { eye = v(0.00, 1.11, 1.52), rear = v(1.12, 0.84, 5.22) },
	bentz_s680 = { eye = v(0.00, 0.99, 1.52), rear = v(1.11, 0.79, 5.16) },
	lambrini_countach = { eye = v(-0.00, 0.77, 1.52) },
	toyoka_chaser = { eye = v(0.00, 0.93, 1.55), rear = v(1.08, 0.93, 4.66) },
	astin_dbx = { eye = v(0.00, 0.86, 1.52), rear = v(1.11, 0.75, 4.32) },
	ferrara_california = { eye = v(0.00, 0.84, 1.52) },
	bugotti_veyron = { eye = v(-0.00, 0.79, 1.52) },
	bugotti_chiron = { eye = v(0.00, 0.79, 1.52) },
	bugotti_chiron_pursport = { eye = v(-0.00, 0.78, 1.52) },
	bugotti_chiron_supersport = { eye = v(0.00, 0.79, 1.52) },
	bnw_m5_f90 = { eye = v(-0.00, 0.95, 1.52), rear = v(1.13, 0.71, 4.38) },
	dearb_focus_rs = { eye = v(0.00, 0.92, 1.52), rear = v(1.04, 0.92, 4.38) },
	toyoka_ae86 = { eye = v(0.00, 0.80, 1.59), rear = v(0.94, 0.80, 3.79) },
	ronin_cp9a = { eye = v(0.01, 0.84, 1.25), rear = v(0.98, 0.84, 3.95) },
	ronin_cp9a_champ = { eye = v(0.01, 0.83, 1.24), rear = v(1.00, 0.83, 3.95) },
	ronin_ct9a = { eye = v(0.00, 0.90, 1.33), rear = v(1.10, 0.90, 4.08) },
	ronin_cz4a = { eye = v(0.00, 0.76, 1.24), rear = v(1.00, 0.76, 4.26) },
	pleiad_gc8 = { eye = v(0.00, 0.92, 1.37), rear = v(1.01, 0.92, 4.03) },
	pleiad_gdb = { eye = v(0.00, 0.81, 1.10), rear = v(1.00, 0.81, 3.83) },
	pleiad_zc6 = { eye = v(0.00, 0.87, 1.49), rear = v(0.98, 0.87, 3.64) },
	fire_pumper = { eye = v(0.00, 1.00, 1.52), rear = v(1.50, 1.02, 4.05) },
	fire_rescue = { eye = v(0.00, 1.00, 1.52), rear = v(1.26, 1.08, 3.87) },
	fire_ladder = { eye = v(0.00, 1.15, 1.75), rear = v(1.72, 1.17, 4.66) },
	police_hilux = { eye = v(0.00, 1.13, 1.70), rear = v(1.26, 1.07, 3.26) },
	police_mark2 = { eye = v(0.00, 0.93, 1.59), rear = v(1.14, 0.84, 4.32) },
	police_crown = { eye = v(0.00, 0.96, 1.25), rear = v(1.08, 0.93, 3.83) },
} :: { [string]: { eye: Vector3, rear: Vector3? } }

-- seat 1 = front passenger, 2 = behind the driver, 3 = behind the front passenger (server/OnFoot). In the root's space.
-- mount = the middle of the steering wheel in the root's space; eye = the car's own Eye attribute (for a car without a row)
function CabinSeats.eyeAt(id: string, seat: number, eye: Vector3, mount: Vector3?): Vector3
	local r = CabinSeats.Rows[id]
	local d = if r and mount then mount + r.eye else eye
	local side = if d.X < 0 then -1 else 1 -- (where the driver sits)
	if seat == 1 then
		return v(-d.X, d.Y, d.Z)
	end
	local x = math.abs(d.X) * 0.95 * (if seat == 2 then side else -side)
	if r and r.rear then
		return v(x, d.Y + r.rear.Y - r.eye.Y, d.Z + r.rear.Z - r.eye.Z)
	end
	return v(x, d.Y - 0.1, d.Z + 2.8)
end

return CabinSeats
