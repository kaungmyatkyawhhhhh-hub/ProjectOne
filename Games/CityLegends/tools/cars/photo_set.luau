-- photo_set.luau (27 Dec 2026): everything for pictures of a car in a running Play (client). Goes to ReplicatedStorage._T27
-- with _G.client({ "photo_set" }); in the Play, after the start menu, on foot:
--   require(game.ReplicatedStorage._T27.photo_set)(_G, "lambrini_lp750")
--   _G.hour(13)   _G.put(Vector3.new(35316, 37.9, 27470), _G.dir)   key O   _G.bar(false)   _G.shoot(28, 3, 21, 30)
--   _G.near(fx,fy,fz, tx,ty,tz, fov)  close-ups in car coordinates; _G.seat(yaw, down) the driver's eye (key V first);
--   _G.ov = { {instance, property, value} } written every frame (light tests); _G.gui(false) hides the whole HUD.
return function(G, id)
	local p = game.Players.LocalPlayer
	local RunService = game:GetService("RunService")
	local r
	for _, d in game.ReplicatedStorage:GetDescendants() do
		if d.Name == "SpawnCar" and d:IsA("RemoteEvent") then
			r = d
		end
	end
	r:FireServer(id)
	task.wait(5)
	p:SetAttribute("TestDrive", true)
	G.car = function()
		return workspace.PlayerCars:FindFirstChild(p.Name)
	end
	local c = CFrame.lookAlong(Vector3.new(35342.277, 38.295, 27638.508), Vector3.new(0.6204, 0, -0.7843))
	G.flat = c.LookVector
	G.dir = G.flat:Cross(Vector3.yAxis)
	G.at = function(x, f2)
		local q = c * Vector3.new(x, 0, -f2)
		return Vector3.new(q.X, 35.88 + 1.728, q.Z)
	end
	G.put = function(at, look)
		p:SetAttribute("TestTeleport", CFrame.lookAlong(at + Vector3.new(0, 0.5, 0), look.Unit))
	end
	-- the best photo spot (27 Dec): the corner by Sedona's fence: trees, palms, white fence, an office block and wires behind
	G.spot = { Vector3.new(34690.957, 49.9, 26897.25), Vector3.new(0.12114, 0, -0.99263) }
	local seen = {}
	local function hide(m2)
		for _, d in m2:GetDescendants() do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 1
				d.CastShadow = false
			elseif d:IsA("Decal") then
				d.Transparency = 1
			elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") or d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Beam") then
				d.Enabled = false
			end
		end
	end
	G.near_ = 70 -- traffic nearer than this is hidden
	RunService.Heartbeat:Connect(function()
		local car = G.car()
		if not car then
			return
		end
		local at = car:GetPivot().Position
		if G.noPeople then
			local life = workspace:FindFirstChild("YangonStreetLife")
			for _, box in { workspace:FindFirstChild("Pedestrians"), life and life:FindFirstChild("People") } do
				for _, d in box:GetDescendants() do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = 1
					elseif d:IsA("Decal") then
						d.Transparency = 1
					end
				end
			end
		end
		for _, box in { workspace:FindFirstChild("Traffic") } do
			for _, m2 in box:GetChildren() do
				if m2:IsA("Model") and not seen[m2] and (m2:GetPivot().Position - at).Magnitude < G.near_ then
					seen[m2] = true
					hide(m2)
				end
			end
		end
	end)
	G.shoot = function(yaw, pitch, dist, fov)
		G.eyeAt = nil
		require(p.PlayerScripts:FindFirstChild("PhotoMode", true)).free() -- (2 Jan: the film mode opens with a film shot, the free camera is a button)
		p:SetAttribute("TestPhoto", table.concat({ yaw, pitch, dist, fov }, ","))
	end
	G.near = function(fx, fy, fz, tx, ty, tz, fov)
		local q = G.car():GetPivot()
		G.eyeAt = { CFrame.lookAt(q * Vector3.new(fx, fy, fz), q * Vector3.new(tx, ty, tz)), fov }
	end
	G.seat = function(yaw, down, fov)
		local q = G.car().PrimaryPart.CFrame
		G.eyeAt = { q * CFrame.new(G.car():GetAttribute("Eye")) * CFrame.Angles(0, math.rad(yaw), 0) * CFrame.Angles(-math.rad(down), 0, 0), fov or 60 }
	end
	RunService.PreRender:Connect(function()
		if G.eyeAt then
			local cam = workspace.CurrentCamera
			cam.CFrame = G.eyeAt[1]
			cam.FieldOfView = G.eyeAt[2]
		end
		for _, t in G.ov or {} do
			t[1][t[2]] = t[3]
		end
	end)
	G.bar = function(on)
		local g = p.PlayerGui:FindFirstChild("PhotoMode")
		if g then
			g.Bar.Visible = on
		end
	end
	local off = {}
	G.gui = function(on)
		if on then
			for g in off do
				g.Enabled = true
			end
			off = {}
		else
			for _, g in p.PlayerGui:GetChildren() do
				if g:IsA("ScreenGui") and g.Enabled then
					off[g] = true
					g.Enabled = false
				end
			end
		end
	end
	G.hour = function(h)
		workspace:SetAttribute("PreviewHour", h)
	end
	return "photo set ready"
end
