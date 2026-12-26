-- ON HOLD until the owner has picked a body: two pieces for GymArcCheck, server block and client answer
	-- "north star guy is still using old muscles": nobody in the gym wears a mesh of the old bodies, the stand and the shop's copy of it wear GS24
	table.insert(B, { "oldbody", 45, true, function(b)
		ready(1)
		if ReplicatedStorage.BodyStagesR15:GetAttribute("NewBodies") ~= true then return b.skip("the old bodies are switched on") end
		for _, at in ipairs({ { 26, 4 }, { -60, 60 }, { -78, 119 } }) do -- (the stand and the hall, the town, the Pump Shop)
			b.at = at[1] .. "," .. at[2]
			player.Character:PivotTo(standOn(at[1], at[2]))
			task.wait(3)
			local got = must(ask(8, "oldbody", at[1] == 26))
			if #got.old > 0 then task.wait(3) got = must(ask(8, "oldbody", at[1] == 26)) end
			for _, f in ipairs(got.old) do b.fail(f) end
			b.pass(got.n)
			b.seen = math.max(b.seen or 0, got.n)
		end
		doctor(b, { "preview" }, {}, 8)
		b.note((b.seen or 0) .. " bodies looked at")
	end })

	-- bodies in the world (and the shop's copy of the North Star stand) with a mesh of the old sets, by number: the same mesh is written in three ways
	function do_.oldbody(shop: boolean?)
		local function id(mesh: string): string? return string.match(mesh, "(%d+)%D*$") end
		local new, old = {}, {}
		for _, d in ipairs(ReplicatedStorage.BodyStagesV19:GetDescendants()) do if d:IsA("MeshPart") and d.Name ~= "Head" and d.MeshId ~= "" then new[id(d.MeshId)] = d:FindFirstAncestorWhichIsA("Model").Name end end
		for _, set in ipairs({ "BodyStagesR15", "BodyStages" }) do
			for _, d in ipairs(if ReplicatedStorage:FindFirstChild(set) then ReplicatedStorage[set]:GetDescendants() else {}) do
				if d:IsA("MeshPart") and d.Name ~= "Head" and d.MeshId ~= "" and not new[id(d.MeshId)] then old[id(d.MeshId)] = set end
			end
		end
		local out, n, bodies = {}, 0, {}
		if shop then
			local ok = pcall(function() limited().Open("NorthStar") end)
			if ok then waitFor(4, function() local booth = workspace:FindFirstChild("LimitedPreviewBooth") return booth and booth:FindFirstChild("PreviewBody", true) end) task.wait(0.5) end
		end
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("MeshPart") and d.MeshId ~= "" and d.Transparency < 0.95 then
				local model = d:FindFirstAncestorWhichIsA("Model")
				if d.Name == "UpperTorso" then n += 1 end
				if old[id(d.MeshId)] and model and not string.find(model:GetFullName(), "Statue", 1, true) then bodies[model] = (bodies[model] or 0) + 1 end
			end
		end
		for model, parts in pairs(bodies) do table.insert(out, "old body: " .. model:GetFullName() .. " (" .. parts .. " parts)") end
		if shop then
			local stand = workspace.Gym:FindFirstChild("NorthStarStand")
			local booth = workspace:FindFirstChild("LimitedPreviewBooth")
			for _, m in ipairs({ stand and stand:FindFirstChild("Mannequin") or false, booth and booth:FindFirstChild("PreviewBody", true) or false }) do
				if not m then table.insert(out, "the North Star stand or the shop's copy of its body is not there") continue end
				for _, name in ipairs(BODY) do
					local p = m:FindFirstChild(name)
					if name ~= "Head" and not (p and new[id(p.MeshId)] == "GS24") and not (string.find(name, "Foot") or string.find(name, "Hand")) then table.insert(out, m:GetFullName() .. "." .. name .. " is not the GS24 of BodyStagesV19") end
				end
			end
		end
		shut()
		return { old = out, n = n }
	end
