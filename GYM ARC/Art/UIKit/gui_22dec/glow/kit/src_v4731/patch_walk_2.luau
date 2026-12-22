-- run after patch_walk.luau, in this order (Edit, once). Applied in v4727.
local U=game.ReplicatedStorage.Shared.UI local out={}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) s.Source = src
	local h=0 for i=1,#src do h=(h*31+src:byte(i))%2147483647 end out[#out+1]=s.Name.." "..#src.." "..h
end
local w=U.GlowWalk.Source
local a=w:find('local function hide(g: BillboardGui',1,true) local b=w:find('local function labels()',1,true)
patch(U.GlowWalk,{
{'local x = if wide then left + (right - left) / 2 else screen.size.X / 2','local x = if wide then math.clamp(screen.size.X / 2, left + w / 2 + 9, right - w / 2 - 9) else screen.size.X / 2'},
{'UDim2.fromOffset(wide, 12 * k) })','UDim2.fromOffset(wide, 8 * k) })'},
{'Size = UDim2.fromOffset(50 * k, 48 * k) }, pill)','Size = UDim2.fromOffset(60 * k, 50 * k) }, pill)'},
{'local HIDDEN = 0.5 -- (studs:',"local HIDDEN = 0.4 -- (studs, not OwnTagClient's 0.5:"},
{w:sub(a,b-1),[[
-- WalkMax = its real reach, kept for good: OwnTagClient hides tags the same way and may save our 0.4 as "the old reach"
local hidden: { [BillboardGui]: boolean } = {}
local function hide(g: BillboardGui, on: boolean)
	if not g:IsA("BillboardGui") then return end
	hidden[g] = if on then true else nil
	if on then
		if g.MaxDistance ~= HIDDEN and not g:GetAttribute("EdgeMax") then
			g:SetAttribute("WalkMax", g.MaxDistance)
			g.MaxDistance = HIDDEN
		end
	elseif g.MaxDistance == HIDDEN then
		g.MaxDistance = g:GetAttribute("WalkMax") or 40
	end
end
]]},
{'local reach = g:GetAttribute("WalkMax") or g.MaxDistance','local reach = if g.MaxDistance == HIDDEN then g:GetAttribute("WalkMax") or 40 else g.MaxDistance'},
{'local pad = if item.g:GetAttribute("WalkMax") then 8 else 1','local pad = if hidden[item.g] then 8 else 1'},
{'if g:IsA("BillboardGui") then table.insert(list, g) end end','if g:IsA("BillboardGui") or g.Name == "MachineSignInside" then table.insert(list, g) end end'},
{'local function rect(g: BillboardGui, camera: Camera)\n',[[
local function rect(g: any, camera: Camera)
	if g:IsA("SurfaceGui") then -- (the machine sign: a glass diamond, always kept)
		local face = g.Adornee or g.Parent
		if not face or not face:IsA("BasePart") then return nil end
		local p, on = camera:WorldToViewportPoint(face.Position)
		if not on or p.Z <= 0 then return nil end
		local r = math.max(face.Size.X, face.Size.Y) * 0.5 * camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
		return p.X - r, p.Y - r, p.X + r, p.Y + r, face.Position
	end
]]},
{'local FIRST = { MachineSignPrompt = 0,','local FIRST = { MachineSignInside = 0, MachineSignPrompt = 0.1,'},
})
patch(U.GuidePath,{
{[[		dots[i].Size, dots[i].Color = Vector3.new(0.42, 0.05, 1.35), Color3.fromHex("#FFD98A")
	end
end]],[[		dots[i].Size, dots[i].Color = Vector3.new(0.34, 0.05, 1.3), Color3.fromHex("#FFD98A")
	end
end
local RIBBON = if GLOW then 3.4 else PATH.RibbonWidth]]},
{[[Width0 = PATH.RibbonWidth, Width1 = PATH.RibbonWidth, FaceCamera = false,]],[[Width0 = RIBBON, Width1 = RIBBON, FaceCamera = false,]]},
{[[		Enabled = false, Parent = ribbonHolder })
	ribbon[i] =]],[[		Enabled = false, Parent = ribbonHolder })
	if GLOW then -- (soft light round each dash, no ribbon)
		beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = require(script.Parent.Parent.Config.GlowUI).Art.soft, Enum.TextureMode.Stretch, 1, 0
		beam.Color = ColorSequence.new(Color3.fromHex("#FFC24A"))
	end
	ribbon[i] =]]},
{[[	-- ease from where the shown ones are now (a first path: no easing)]],[[	if GLOW then
		new.ribbon = {}
		for k, c in ipairs(new.chevrons) do
			local s0, s1 = math.max(c.s - 2, 0), math.min(c.s + 2, pathLength)
			new.ribbon[k] = { p0 = pointAt(s0) + Vector3.new(0, 0.06, 0), p1 = pointAt(s1) + Vector3.new(0, 0.06, 0), s0 = s0, s1 = s1 }
		end
	end
	-- ease from where the shown ones are now (a first path: no easing)]]},
{[[local GOAL_NEAR = 6]],[[local GOAL_NEAR = if GLOW then 9 else 6]]},
{[[Width0 = 1.6, Width1 = width * 0.8, FaceCamera = true,
		Segments = 1,]],[[Width0 = 3, Width1 = width * 1.3, FaceCamera = true,
		Segments = 1, Texture = soft, TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0,]]},
{[[NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.75, 0.88), NumberSequenceKeypoint.new(1, 1)]],[[NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(1, 1)]]},
})
for n,v in pairs({FreshPlayer=true,TestGlow=true,TestExisting=true,TestSpurts=8,TestMuscleShare=2,TestDataVersion=0}) do workspace:SetAttribute(n,v) end
return table.concat(out,"\n")

---------------- next call
local U=game.ReplicatedStorage.Shared.UI local P=game.StarterPlayer.StarterPlayerScripts local out={}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) s.Source = src
	local h=0 for i=1,#src do h=(h*31+src:byte(i))%2147483647 end out[#out+1]=s.Name.." "..#src.." "..h
end
patch(U.GlowWalk,{
{'else screen.size.X / 2\n\tlocal y','else math.min(screen.size.X / 2, right - w / 2 - 8)\n\tlocal y'},
{'(UIBus.PickOpen ~= nil and UIBus.PickOpen()) or bubbleUp or captionUp()\nend',[[(UIBus.PickOpen ~= nil and UIBus.PickOpen())
end
-- someone is talking: only the pill steps aside, the light path stays
local function talk(): boolean return bubbleUp or captionUp() end]]},
{'local quiet = busy()','local quiet = busy() or talk()'},
{'o.key ~= order.key) and not busy() then','o.key ~= order.key) and not busy() and not talk() then'},
{'	gui.Enabled = show\n','	gui.Enabled = show and not talk()\n'},
})
patch(U.GuidePath,{ {'if wantedTarget ~= target then break end','if wantedOwner ~= "Goal" then break end'} })
patch(P.ActiveBoostsClient.Round2,{ {[[	local layout = tostring(open)]],[[	if not open and isUp(strip) then top = math.floor((strip.AbsolutePosition.Y + strip.AbsoluteSize.Y - origin.Y) / scale) + 3 end
	local layout = tostring(open)]]} })
patch(P.NameplateClient,{ {'ImageColor3 = Color3.fromHex("#0B0D12"), ImageTransparency = 0.35','ImageColor3 = Color3.fromHex("#0B0D12"), ImageTransparency = 0.1'} })
return table.concat(out,"\n")

---------------- next call
local U=game.ReplicatedStorage.Shared.UI local out={}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) s.Source = src
	local h=0 for i=1,#src do h=(h*31+src:byte(i))%2147483647 end out[#out+1]=s.Name.." "..#src.." "..h
end
local w=U.GlowWalk.Source
local a=w:find('local function hide(g: BillboardGui',1,true) local b=w:find('local function labels()',1,true)
patch(U.GlowWalk,{
{'local x = if wide then left + (right - left) / 2 else screen.size.X / 2','local x = if wide then math.clamp(screen.size.X / 2, left + w / 2 + 9, right - w / 2 - 9) else screen.size.X / 2'},
{'UDim2.fromOffset(wide, 12 * k) })','UDim2.fromOffset(wide, 8 * k) })'},
{'Size = UDim2.fromOffset(50 * k, 48 * k) }, pill)','Size = UDim2.fromOffset(60 * k, 50 * k) }, pill)'},
{'local HIDDEN = 0.5 -- (studs:',"local HIDDEN = 0.4 -- (studs, not OwnTagClient's 0.5:"},
{w:sub(a,b-1),[[
-- WalkMax = its real reach, kept for good: OwnTagClient hides tags the same way and may save our 0.4 as "the old reach"
local hidden: { [BillboardGui]: boolean } = {}
local function hide(g: BillboardGui, on: boolean)
	if not g:IsA("BillboardGui") then return end
	hidden[g] = if on then true else nil
	if on then
		if g.MaxDistance ~= HIDDEN and not g:GetAttribute("EdgeMax") then
			g:SetAttribute("WalkMax", g.MaxDistance)
			g.MaxDistance = HIDDEN
		end
	elseif g.MaxDistance == HIDDEN then
		g.MaxDistance = g:GetAttribute("WalkMax") or 40
	end
end
]]},
{'local reach = g:GetAttribute("WalkMax") or g.MaxDistance','local reach = if g.MaxDistance == HIDDEN then g:GetAttribute("WalkMax") or 40 else g.MaxDistance'},
{'local pad = if item.g:GetAttribute("WalkMax") then 8 else 1','local pad = if hidden[item.g] then 8 else 1'},
{'if g:IsA("BillboardGui") then table.insert(list, g) end end','if g:IsA("BillboardGui") or g.Name == "MachineSignInside" then table.insert(list, g) end end'},
{'local function rect(g: BillboardGui, camera: Camera)\n',[[
local function rect(g: any, camera: Camera)
	if g:IsA("SurfaceGui") then -- (the machine sign: a glass diamond, always kept)
		local face = g.Adornee or g.Parent
		if not face or not face:IsA("BasePart") then return nil end
		local p, on = camera:WorldToViewportPoint(face.Position)
		if not on or p.Z <= 0 then return nil end
		local r = math.max(face.Size.X, face.Size.Y) * 0.5 * camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
		return p.X - r, p.Y - r, p.X + r, p.Y + r, face.Position
	end
]]},
{'local FIRST = { MachineSignPrompt = 0,','local FIRST = { MachineSignInside = 0, MachineSignPrompt = 0.1,'},
})
patch(U.GuidePath,{
{[[		dots[i].Size, dots[i].Color = Vector3.new(0.42, 0.05, 1.35), Color3.fromHex("#FFD98A")
	end
end]],[[		dots[i].Size, dots[i].Color = Vector3.new(0.34, 0.05, 1.3), Color3.fromHex("#FFD98A")
	end
end
local RIBBON = if GLOW then 3.4 else PATH.RibbonWidth]]},
{[[Width0 = PATH.RibbonWidth, Width1 = PATH.RibbonWidth, FaceCamera = false,]],[[Width0 = RIBBON, Width1 = RIBBON, FaceCamera = false,]]},
{[[		Enabled = false, Parent = ribbonHolder })
	ribbon[i] =]],[[		Enabled = false, Parent = ribbonHolder })
	if GLOW then -- (soft light round each dash, no ribbon)
		beam.Texture, beam.TextureMode, beam.TextureLength, beam.TextureSpeed = require(script.Parent.Parent.Config.GlowUI).Art.soft, Enum.TextureMode.Stretch, 1, 0
		beam.Color = ColorSequence.new(Color3.fromHex("#FFC24A"))
	end
	ribbon[i] =]]},
{[[	-- ease from where the shown ones are now (a first path: no easing)]],[[	if GLOW then
		new.ribbon = {}
		for k, c in ipairs(new.chevrons) do
			local s0, s1 = math.max(c.s - 2, 0), math.min(c.s + 2, pathLength)
			new.ribbon[k] = { p0 = pointAt(s0) + Vector3.new(0, 0.06, 0), p1 = pointAt(s1) + Vector3.new(0, 0.06, 0), s0 = s0, s1 = s1 }
		end
	end
	-- ease from where the shown ones are now (a first path: no easing)]]},
{[[local GOAL_NEAR = 6]],[[local GOAL_NEAR = if GLOW then 9 else 6]]},
{[[Width0 = 1.6, Width1 = width * 0.8, FaceCamera = true,
		Segments = 1,]],[[Width0 = 3, Width1 = width * 1.3, FaceCamera = true,
		Segments = 1, Texture = soft, TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0,]]},
{[[NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.75, 0.88), NumberSequenceKeypoint.new(1, 1)]],[[NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(1, 1)]]},
})
for n,v in pairs({FreshPlayer=true,TestGlow=true,TestExisting=true,TestSpurts=8,TestMuscleShare=2,TestDataVersion=0}) do workspace:SetAttribute(n,v) end
return table.concat(out,"\n")

---------------- next call
local U=game.ReplicatedStorage.Shared.UI local P=game.StarterPlayer.StarterPlayerScripts local out={}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) s.Source = src
	local h=0 for i=1,#src do h=(h*31+src:byte(i))%2147483647 end out[#out+1]=s.Name.." "..#src.." "..h
end
patch(U.GlowWalk,{
{'else screen.size.X / 2\n\tlocal y','else math.min(screen.size.X / 2, right - w / 2 - 8)\n\tlocal y'},
{'(UIBus.PickOpen ~= nil and UIBus.PickOpen()) or bubbleUp or captionUp()\nend',[[(UIBus.PickOpen ~= nil and UIBus.PickOpen())
end
-- someone is talking: only the pill steps aside, the light path stays
local function talk(): boolean return bubbleUp or captionUp() end]]},
{'local quiet = busy()','local quiet = busy() or talk()'},
{'o.key ~= order.key) and not busy() then','o.key ~= order.key) and not busy() and not talk() then'},
{'	gui.Enabled = show\n','	gui.Enabled = show and not talk()\n'},
})
patch(U.GuidePath,{ {'if wantedTarget ~= target then break end','if wantedOwner ~= "Goal" then break end'} })
patch(P.ActiveBoostsClient.Round2,{ {[[	local layout = tostring(open)]],[[	if not open and isUp(strip) then top = math.floor((strip.AbsolutePosition.Y + strip.AbsoluteSize.Y - origin.Y) / scale) + 3 end
	local layout = tostring(open)]]} })
patch(P.NameplateClient,{ {'ImageColor3 = Color3.fromHex("#0B0D12"), ImageTransparency = 0.35','ImageColor3 = Color3.fromHex("#0B0D12"), ImageTransparency = 0.1'} })
return table.concat(out,"\n")