-- ApplyA (23 Dec 2026): the owner's pick, the 15 Dec look with the blind 7.2 (v4024): charcoal floor, dark base, real lamps, neutral light. Run in Edit
-- (then WarmApply.luau for the painted light, then the GymMoodClient block). Every changed value is kept as attribute PreA_<Property>. Undo: UndoA.luau
local K = 1.15 -- today's floor a touch above 15 Dec's #2C2D30, so machine edges read on a phone
local LAMP = Color3.fromHex("#F5EDE2")
local n = { part = 0, decal = 0, lamp = 0, pm = 0 }
local function set(i, prop, v) if i:GetAttribute("PreA_" .. prop) == nil then i:SetAttribute("PreA_" .. prop, i[prop]) end i[prop] = v end
local function mul(c, k) return Color3.new(math.min(1, c.R * k), math.min(1, c.G * k), math.min(1, c.B * k)) end
local function cool(c) local l = (c.R + c.G + c.B) / 3 return Color3.new(l * .98, l, l * 1.05) end -- same brightness, no brown
local function setPM(p, c) if p:GetAttribute("PreA_PM") == nil then p:SetAttribute("PreA_PM", p:GetAttribute("PhoneMidtone")) end p:SetAttribute("PhoneMidtone", c) n.pm += 1 end
for _, root in ipairs({ workspace.Gym, workspace.ProGym, workspace.Town }) do
	for i, d in ipairs(root:GetDescendants()) do
		if i % 2000 == 0 then task.wait() end
		if d:IsA("BasePart") then
			local s, p = d:GetAttribute("S1_Color"), d:GetAttribute("PreLight23Dec")
			if s or p then
				local floor = s ~= nil
				local c = if floor then mul(s, K) else (if p.R > p.B then cool(p) else p)
				set(d, "Color", c) n.part += 1
				local v = d:GetAttribute("PreLightVariant23Dec") if v then set(d, "MaterialVariant", v) end
				local pm = d:GetAttribute("PhoneMidtone")
				if pm then local q = if typeof(pm) == "Color3" then pm else Color3.fromHex(pm) if q.R > q.B then setPM(d, cool(q)) end end
			end
		elseif d:IsA("Decal") then
			local s = d:GetAttribute("S1_Color") if s then set(d, "Color3", s) n.decal += 1 end
		elseif d:IsA("Light") and not d:GetAttribute("AccentCut17Dec") then
			local b = d:GetAttribute("PreEven16Dec") or d:GetAttribute("PreFill17Dec")
			if b then set(d, "Brightness", b) n.lamp += 1 end
			if d:GetAttribute("S1_Color") then set(d, "Color", d:GetAttribute("S1_Color")) end
		end
	end
end
for _, p in ipairs(workspace.Town.MembersGym.Shell.WestWall:GetChildren()) do -- was dead black
	if p.Name == "Acoustic" or p.Name == "Concrete" then set(p, "Color", Color3.fromHex("#4A4E56")) end end
return game.HttpService:JSONEncode(n)
