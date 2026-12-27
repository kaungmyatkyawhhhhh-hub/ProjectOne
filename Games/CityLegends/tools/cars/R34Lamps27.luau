-- (owner, 2026-12-27: "gtr r34 dont have tyres, the brakelights look fake") Edit, once per model. The R34's rear lamps: a drawn
-- lens in front of each round lamp (outer = tail + brake, inner ring = tail only, as on the two-door car) and prism reflectors in the bumper.
-- LampFx_TailL/R/L2/R2 hold a SurfaceGui "LampOn" that Driving.tailsLook lights; LampFx_Lens* are the unlit lenses. Pictures: tools/cars/r34_lamps.py
local CM = game.ReplicatedStorage:FindFirstChild("CarModels", true)
local OUT_OFF, OUT_ON, IN_OFF, IN_ON, REFL = "rbxassetid://107847460501134", "rbxassetid://114182813303516", "rbxassetid://133068656938742", "rbxassetid://139762557486920", "rbxassetid://103312899413472"
local GAP = 0.007 -- (0.016 stood off the body when seen from the side)
local SPOTS = { -- measured on the red lens mesh: middle, facing, size, how far the glass bulges
	{ "L", Vector3.new(-0.6165, 0.8380, 2.1893), Vector3.new(-0.257, 0.171, 0.951), 0.216, 0.216, 0.0086, OUT_OFF, OUT_ON },
	{ "R", Vector3.new(0.6200, 0.8375, 2.1893), Vector3.new(0.257, 0.171, 0.951), 0.216, 0.216, 0.0086, OUT_OFF, OUT_ON },
	{ "L2", Vector3.new(-0.4268, 0.8150, 2.2318), Vector3.new(-0.119, 0.187, 0.975), 0.148, 0.148, 0.0054, IN_OFF, IN_ON },
	{ "R2", Vector3.new(0.4303, 0.8150, 2.2318), Vector3.new(0.119, 0.187, 0.975), 0.148, 0.148, 0.0054, IN_OFF, IN_ON },
	{ "ReflL", Vector3.new(-0.2664, 0.5465, 2.3190), Vector3.new(-0.036, 0.005, 0.999), 0.134, 0.082, 0.0051, REFL },
	{ "ReflR", Vector3.new(0.2697, 0.5465, 2.3190), Vector3.new(0.038, -0.002, 0.999), 0.134, 0.082, 0.0049, REFL },
}
local function plate(name: string, s: any, up: number): Part
	local n = s[3].Unit
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(s[4], s[5], 0.004)
	p.CFrame = CFrame.lookAt(s[2], s[2] + n) * CFrame.new(0, 0, -(s[6] + GAP + up))
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Massless = true, false, false, false, false, true
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.new(1, 1, 1)
	p.Transparency = 0.9 -- (CarSkin makes LampFx parts fully clear; an invisible part would be left out)
	return p
end
return function()
	local n = 0
	for _, id in { "nisun_r34", "nisun_r34@doors" } do
		local m = CM[id]
		for _, d in m:GetChildren() do
			if d.Name:match("^LampFx_Tail") or d.Name:match("^LampFx_Lens") then
				d:Destroy()
			end
		end
		for _, s in SPOTS do
			local lens = plate("LampFx_Lens" .. s[1], s, 0)
			local dc = Instance.new("Decal")
			dc.Name = "Lens"
			dc.Face = Enum.NormalId.Front
			dc.Texture = s[7]
			dc.Parent = lens
			lens.Parent = m
			if s[8] then
				local on = plate("LampFx_Tail" .. s[1], s, 0.003)
				if s[1]:sub(2) == "2" then
					on:SetAttribute("Ring", true) -- tail light only: braking doesn't light it
				end
				local g = Instance.new("SurfaceGui")
				g.Name = "LampOn"
				g.Face = Enum.NormalId.Front
				g.LightInfluence = 0
				g.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
				g.CanvasSize = Vector2.new(384, 384)
				g.Enabled = false
				local i = Instance.new("ImageLabel")
				i.Name = "Lit"
				i.BackgroundTransparency = 1
				i.Size = UDim2.fromScale(1, 1)
				i.Image = s[8]
				i.Parent = g
				g.Parent = on
				on.Parent = m
			end
			n += 1
		end
	end
	return n .. " lamp plates"
end
