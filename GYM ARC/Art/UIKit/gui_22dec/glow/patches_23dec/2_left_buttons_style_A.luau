local S=game.ReplicatedStorage.Shared local U=S.UI local todo,out={},{}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) table.insert(todo,{s,src})
end
patch(U.GlowHud,{
{[[Menu = "i_more", TopAdvent = "i_gift", Auras = "i_flame", Gifts = "i_gift" }]],[[Menu = "b_more", TopAdvent = "b_gift", Auras = "b_aura", Gifts = "b_gift" }]]},
{[[local ICON = { Store = "i_shop",]],[[local ICON = { Store = "b_shop",]]},
{[[local TINT = { Store = Colors.Chest, Muscles = Colors.Back, Inventory = Colors.Legs, TopAdvent = Colors.Chest }]],
[[local TINT = { Store = Color3.fromHex("#FF4A5C"), Muscles = Color3.fromHex("#9A5CFF"), Auras = Color3.fromHex("#27B8FF"), Gifts = Color3.fromHex("#2FD673"), Menu = Color3.fromHex("#FFA02E"),
	Inventory = Colors.Legs, TopAdvent = Colors.Chest }
-- (23 Dec) the five menu buttons: their 3D icon pops out of the top. Config/GlowUI.TileStyle picks the look, one letter:
-- A = dark glass, a soft light and an edge in its own colour; B = the icon alone, no box; C = a full-colour box
local POPS = { Store = true, Muscles = true, Auras = true, Gifts = true, Menu = true }
local LOOK = { A = { icon = 0.79, top = -0.2 }, B = { icon = 0.92, top = -0.17 }, C = { icon = 0.82, top = -0.22 } }]]},
{[[	local tint = TINT[id]
	GlowHud.Plate(face, true, nil, tint)
	if tint then]],[[	local tint = TINT[id]
	local style = require(Shared.Config.GlowUI).TileStyle
	local pop = if POPS[id] then LOOK[style] or LOOK.A else nil
	if not (pop and style == "B") then GlowHud.Plate(face, true, nil, tint) end
	if pop and style ~= "B" and style ~= "C" then
		-- its own light, from behind the icon, kept inside the glass
		local inside = New("Frame", { Name = "Inside", ClipsDescendants = true, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 1 }, face)
		New("ImageLabel", { Name = "Glow", Image = Glow.Art.soft, ImageColor3 = tint, ImageTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.24), Size = UDim2.fromScale(1.5, 1.3), ZIndex = 1 }, inside)
	elseif tint and not pop then]]},
{[[	GlowHud.Fill(face, id)
]],[[	if pop and style == "C" then GlowHud.Fill(face, id) end
]]},
{[[Position = UDim2.fromScale(0.5, 0.12), Size = UDim2.fromScale(0.5, 0.5), ZIndex = 4 }, face)
	New("ImageLabel", { Name = "Picture"]],[[Position = UDim2.fromScale(0.5, if pop then pop.top else 0.12), Size = if pop then UDim2.fromScale(pop.icon, pop.icon) else UDim2.fromScale(0.5, 0.5), ZIndex = 4 }, face)
	New("ImageLabel", { Name = "Picture"]]},
{[[TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 5, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.7 })
	label:SetAttribute]],[[TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = if pop then 0.3 else 0.7 })
	label:SetAttribute]]},
{[[		local lit = not entry.locked and entry.active
		Theme.Tween(ring, { ImageColor3 = if lit then EMBER else (tint or WHITE), ImageTransparency = if lit then 0.1 elseif entry.hover then 0.4 elseif tint then 0.62 else 0.86 }, 0.15)]],
[[		if not ring then return end -- (style B has no box)
		local lit = not entry.locked and entry.active
		Theme.Tween(ring, { ImageColor3 = if lit then EMBER else (tint or WHITE), ImageTransparency = if lit then 0.1 elseif entry.hover then (if pop then 0.05 else 0.4) elseif pop then 0.35 elseif tint then 0.62 else 0.86 }, 0.15)]]},
})
patch(U.SideMenu.Round2,{
{[[SideMenu.Gap = 8
]],[[SideMenu.Gap = 8
SideMenu.RowGap = 17 -- (23 Dec) between the column's rows: the icons stand 14 out of their buttons and never touch the one above
SideMenu.ClearTop = { PC = 135, Phone = 118 } -- (23 Dec) from the spawn the FREE WEIGHTS wall sign ends 118 (PC) and 102 (phone) down: the first icon starts under it
]]},
{[[((i - 1) // cols) * (size + gap)))
	end
	local rows =]],[[((i - 1) // cols) * (size + SideMenu.RowGap)))
	end
	local rows =]]},
{[[local barH = rows * size + (rows - 1) * gap
]],[[local barH = rows * size + (rows - 1) * SideMenu.RowGap
]]},
{[[	local topLimit = SideMenu.Top
]],[[	local topLimit = math.max(SideMenu.Top, if compact then SideMenu.ClearTop.Phone - 6 else SideMenu.ClearTop.PC)
]]},
})
for _,t in ipairs(todo) do t[1].Source=t[2] out[#out+1]=t[1].Parent.Name.."."..t[1].Name.." "..#t[2] end
out[#out+1]=S.Config.GlowUI.Source local pre={} for _,d in ipairs(S:GetDescendants()) do if d:IsA("ModuleScript") and (d.Source:find("i_shop",1,true) or d.Source:find("i_flame",1,true) or d.Source:find("i_more",1,true) or d.Source:find("i_gift",1,true)) then pre[#pre+1]=d:GetFullName() end end out[#out+1]=table.concat(pre,"\n") return table.concat(out,"\n")