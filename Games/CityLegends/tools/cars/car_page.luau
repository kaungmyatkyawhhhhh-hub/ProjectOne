-- car_page (27 Dec 2026): twelve cars in ONE picture, the fastest way to see a change on every car (5 pictures = all 58).
-- Play's Client, after photo_set (it moves the camera with _G.eyeAt): _G.page(n) noses, _G.page(n, true) tails; then
-- task.wait(4) and a screenshot; _G.page(0) clears. _G.IDS = the list (own list: _G.IDS = { "id", ... }).
return function(G)
	local lab = require(game:GetService("ReplicatedStorage")._T27.paint_lab)()
	if type(lab) == "function" then
		lab = lab()
	end
	lab = _G.LAB or lab
	G.IDS = { "ronin_ct9a","ronin_cz4a","pleiad_gdb","pleiad_zc6","pleiad_gc8","ronin_cp9a","ronin_cp9a_champ","toyoka_ae86","toyoka_chaser","toyoka_supra_mk4","nisun_350z","nisun_r34","nisun_gtr","lexis_lfa","lexis_lfa_circuit","bnw_330i_g20","bnw_m3_e92","bnw_m4_f82","bnw_m5_e60","bnw_m5_f90","bentz_sl65bs","bentz_sls","bentz_gls","bentz_s680","audy_r8","audy_r8_lw","audy_r8_4s","lambrini_lp560","lambrini_lp570","lambrini_lp640","lambrini_lp670","lambrini_lp700","lambrini_lp750","lambrini_svj","lambrini_svj63","lambrini_huracan","lambrini_performante","lambrini_sto","lambrini_sterrato","lambrini_revuelto","lambrini_urusp","lambrini_countach","ferrara_599","ferrara_458spider","ferrara_458speciale","ferrara_california","bugotti_veyron","bugotti_veyron_sport","bugotti_veyron_top","bugotti_chiron","bugotti_chiron_pursport","bugotti_chiron_supersport","mclaran_12c","porsha_gt3","bentlee_contgt","bentlee_bentayga","astin_dbx","dearb_focus_rs" }
	local O = Vector3.new(34690, 75, 26950)
	G.page = function(n, back)
		lab.clear()
		G.eyeAt = nil
		if n == 0 then
			return "clear"
		end
		local names = {}
		for i = 1, 12 do
			local id = G.IDS[(n - 1) * 12 + i]
			if id then
				local col, row = (i - 1) % 4, (i - 1) // 4
				local at = O + Vector3.new((col - 1.5) * 8.6, (1 - row) * 6, 0)
				lab.put(id, CFrame.new(at) * CFrame.Angles(0, if back then 0 else math.pi, 0))
				table.insert(names, id)
				task.wait()
			end
		end
		G.eyeAt = { CFrame.lookAt(O + Vector3.new(0, 4, 38), O + Vector3.new(0, 0, 6)), 34 }
		return table.concat(names, " ")
	end
	return "car page ready"
end
