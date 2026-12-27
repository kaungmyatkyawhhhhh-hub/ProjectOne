-- paint_lab (27 Dec 2026): several cars side by side with different paint, for a Play's Client (nothing is kept).
-- _G.client({"paint_lab"}) in Edit, then in the Play: require(game.ReplicatedStorage._T27.paint_lab)() -> _G.LAB
local RS, MS = game:GetService("ReplicatedStorage"), game:GetService("MaterialService")
local P = game:GetService("Players").LocalPlayer
local CarBuilder, Cars = require(RS.Shared.CarBuilder), require(RS.Shared.Cars)
local CarSkin = require(P.PlayerScripts:WaitForChild("Client"):WaitForChild("CarSkin"))
local lab = {}
local hold = Instance.new("Folder")
hold.Name = "_PaintLab"
hold.Parent = workspace
function lab.clear()
	hold:ClearAllChildren()
end
-- look = { color=, metal=, rough=, trim=Color3, shade={part=EditableImage..}, mesh={[SrcName]=id} }
function lab.put(id, at, look)
	local m = CarBuilder.build(Cars.get(id), { anchored = true, interior = false })
	m:SetAttribute("Plate", "2J-5774")
	m.Name = "Lab" .. #hold:GetChildren()
	m:PivotTo(at)
	m.Parent = hold
	CarSkin.apply(m, true)
	look = look or {}
	if look.metal or look.rough then
		local v = MS:FindFirstChild("CL_PaintGloss", true):Clone()
		v.Name = "LabPaint" .. (look.metal or "") .. "_" .. (look.rough or "")
		local old = MS:FindFirstChild(v.Name)
		if old then
			old:Destroy()
		end
		if look.metal then
			v.MetalnessMap = "rbxassetid://" .. look.metal
		end
		if look.rough then
			v.RoughnessMap = "rbxassetid://" .. look.rough
		end
		v.Parent = MS
		look.variant = v.Name
	end
	for _, d in m.Skin:GetDescendants() do
		if d:IsA("BasePart") then
			local src = tostring(d:GetAttribute("SrcName") or "")
			if src:sub(1, 10) == "Body_Paint" then
				if look.variant then
					d.MaterialVariant = look.variant
				end
				if look.color then
					d.Color = look.color
				end
			end
			local sa = d:FindFirstChildOfClass("SurfaceAppearance")
			if look.trim and sa and (src:find("Trim") or src:find("Base") or src:find("Belt")) then
				sa.Color = look.trim
			end
		end
	end
	return m
end
_G.LAB = lab
return lab
