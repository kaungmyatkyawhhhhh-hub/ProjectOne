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
	-- _G.wheels({ ids }) = only the wheels: front left and rear left of up to 12 cars, two of them a car, seen from the side
	G.wheels = function(ids)
		lab.clear()
		if G.wheelBox then
			G.wheelBox:Destroy()
		end
		local box = Instance.new("Model")
		box.Name = "WheelPage"
		G.wheelBox = box
		local names = {}
		for i, id in ids do
			local far = CFrame.new(O + Vector3.new(0, 60, 0))
			lab.put(id, far)
			task.wait(0.3)
			for _, m in workspace.CurrentCamera:GetDescendants() do
				local src = m:IsA("BasePart") and tostring(m:GetAttribute("SrcName"))
				local w = src and (src:match("^(FL)_") or src:match("^(RL)_"))
				if w and not m:IsDescendantOf(box) and (m.Position - far.Position).Magnitude < 14 then
					local tyre = nil
					for _, o in m.Parent:GetChildren() do
						if tostring(o:GetAttribute("SrcName")):find("^" .. w .. "_Tyre") then
							tyre = o
						end
					end
					if tyre then
						local n = (i - 1) * 2 + (if w == "FL" then 0 else 1)
						local at = O + Vector3.new(0, 6.2 - (n // 6) * 3.1, (n % 6 - 2.5) * 3.1)
						local c = m:Clone()
						c.Anchored = true
						c.CFrame = (m.CFrame - tyre.Position) + at
						c.Parent = box
					end
				end
			end
			lab.clear()
			table.insert(names, id)
		end
		box.Parent = workspace.CurrentCamera
		local mid = O + Vector3.new(0, 6.2 - 3.1 * ((math.ceil(#ids / 3) - 1) / 2), 0)
		G.eyeAt = { CFrame.lookAt(mid + Vector3.new(-22, 0, 0), mid), 30 }
		return table.concat(names, " ")
	end
	return "car page ready"
end
