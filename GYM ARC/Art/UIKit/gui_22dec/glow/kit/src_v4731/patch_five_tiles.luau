-- 23 Dec, v4731: the calls that added Shop, Body, Auras, Gifts, More (run in Edit, in this order; already in the place)

local S=game.ReplicatedStorage.Shared local U=S.UI local P=game.StarterPlayer.StarterPlayerScripts local out={} local todo={}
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
{[[Inventory = { "#46A5FF", "#1A66E0" }, Menu = { "#66728A", "#3A4356" } }]],[[Inventory = { "#46A5FF", "#1A66E0" }, Menu = { "#FFA63D", "#EE7412" },
	Auras = { "#22C8E6", "#0B86B8" }, Gifts = { "#3DDC84", "#159A50" } } -- (23 Dec, the 60-judge winner: Shop, Body, Auras, Gifts, More)]]},
{[[TopAdvent = "i_gift" }]],[[TopAdvent = "i_gift", Auras = "i_flame", Gifts = "i_gift" }]]},
})
patch(U.SideMenu.Round2,{
{[[SideMenu.MaxColumn = 4 ]],[[SideMenu.MaxColumn = 5 ]]},
{[[SideMenu.ColumnIds = { Store = true, Inventory = true, Muscles = true }]],[[HudIcons.Tiles.Auras = { order = 2.6, label = "Auras", accent = Color3.fromHex("#22C8E6") }
HudIcons.Tiles.Gifts = { order = 2.7, label = "Gifts", accent = Color3.fromHex("#3DDC84") }
SideMenu.ColumnIds = { Store = true, Muscles = true, Auras = true, Gifts = true } -- (23 Dec, the panel's winner: ITEMS lives in MORE)
-- before:]]},
})
patch(U.TopBar.Round2,{
{[[local EVENTS = { "Show", "Daily", "Advent" }]],[[local EVENTS = { "Show", "Advent" } -- (23 Dec: DAILY is the Gifts tile on the left, GlowWalk)]]},
{[[if mirror then mirror:SetShown(aside) end]],[[if mirror then mirror:SetShown(aside and t.Name ~= "TopDaily") end]]},
{[[mirror:SetShown(entry.button:GetAttribute("SteppedAside") == true)]],[[mirror:SetShown(id ~= "Daily" and entry.button:GetAttribute("SteppedAside") == true)]]},
{[[entry.button:SetAttribute("Ready", on == true); ]],[[entry.button:SetAttribute("Ready", on == true); if id == "Daily" then UIBus.GiftsReady = on == true end ]]},
})
patch(P.DailyClient,{ {[[dailyPill.Activated:Connect(function() toggle("Rewards") end)]],[[dailyPill.Activated:Connect(function() toggle("Rewards") end)
UIBus.OpenGifts = function() toggle("Rewards") end -- (look E: the Gifts tile)]]} })
patch(P.PlayerOutlineClient,{ {[[	if on and tier > 0 then return MuscleTiers.ColorOf(tier), 0.15 end]],[[	if on and tier > 0 then return MuscleTiers.ColorOf(tier), if CALM and who == player then 0.6 else 0.15 end]]},
{[[local FAR = 120]],[[local CALM = require(Shared.Config.GlowUI).On("Hud") -- (23 Dec, 60 judges: "the red outline round the player": yours is softer in look E)
local FAR = 120]]} })
patch(P.GuideClient,{ {[[	return SideMenu.Button(tile)]],[[	if tile == "AuraTile" then return SideMenu.Button(if require(Shared.Config.GlowUI).On("Hud") then "Auras" else "Inventory") end
	return SideMenu.Button(tile)]]} })
patch(S.Config.Guides,{ {[[legacy = { spurts = 3 } }, tile = "Inventory", reward = 25,
		lines = { "Your first AURA! Tap ITEMS to wear it." } }]],[[legacy = { spurts = 3 } }, tile = "AuraTile", reward = 25,
		lines = { if require(script.Parent.GlowUI).On("Hud") then "Your first AURA! Tap AURAS to wear it." else "Your first AURA! Tap ITEMS to wear it." } }]]} })
patch(U.GlowWalk,{
{[[	Layout.OnViewport(function() build() if order then paint(order) end end)]],[[	Layout.OnViewport(function() build() if order then paint(order) end end)
	-- (23 Dec, the panel's winner) two more tiles on the left: Auras (your auras in ITEMS) and Gifts (the daily rewards)
	local SideMenu = require(script.Parent.SideMenu)
	local auras, gifts = SideMenu.Add("Auras", "Auras"), SideMenu.Add("Gifts", "Gifts")
	SideMenu.SetLocked("Auras", true)
	gifts:SetShown(false)
	auras.Activated:Connect(function() UIBus.OpenInventory:Fire("Auras") end)
	gifts.Activated:Connect(function() if UIBus.OpenGifts then UIBus.OpenGifts() end end)
	task.spawn(function()
		local up, dot = false, false
		while gui.Parent do
			local data = ClientData.Get()
			SideMenu.SetLocked("Auras", type(data) ~= "table" or UIBus.FeatureLocked("Inventory/Auras"))
			local show, ready = not UIBus.InQuietStart(), UIBus.GiftsReady == true
			if show ~= up then up = show gifts:SetShown(show) end
			if ready ~= dot then dot = ready gifts:SetDot(ready) end
			task.wait(1)
		end
	end)]]},
})
for _,t in ipairs(todo) do t[1].Source=t[2] local h=0 for i=1,#t[2] do h=(h*31+t[2]:byte(i))%2147483647 end out[#out+1]=t[1]:GetFullName().." "..#t[2].." "..h end
for _,m in ipairs(S.Config:GetDescendants()) do if m:IsA("ModuleScript") and m.Source:find('tile ~= nil',1,true) then out[#out+1]="tile check "..m.Name end end
for n,v in pairs({FreshPlayer=true,TestGlow=true,TestExisting=true,TestSpurts=8,TestMuscleShare=2,TestDataVersion=0}) do workspace:SetAttribute(n,v) end
return table.concat(out,"\n")

-- ---- next call
local S=game.ReplicatedStorage.Shared local U=S.UI local P=game.StarterPlayer.StarterPlayerScripts local out,todo={},{}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) table.insert(todo,{s,src})
end
patch(U.TopBar.Round2,{
{[[local EVENTS = { "Show", "Advent" } -- (23 Dec: DAILY is the Gifts tile on the left, GlowWalk)]],[[local EVENTS = { "Show" } -- (23 Dec: DAILY and the Christmas presents wait in the Gifts tile on the left, GlowWalk)]]},
{[[if id == "Daily" then UIBus.GiftsReady = on == true end ]],[[if id == "Daily" then UIBus.GiftsReady = on == true end; if id == "Advent" then UIBus.PresentReady = on == true end ]]}})
patch(P.AdventClient.Round2,{{[[pill.Activated:Connect(function()
	if modal.isOpen()]],[[UIBus.OpenPresents = function() openWindow("Calendar") end -- (look E: the Gifts tile)
pill.Activated:Connect(function()
	if modal.isOpen()]]}})
patch(U.GlowWalk,{
{[[gifts.Activated:Connect(function() if UIBus.OpenGifts then UIBus.OpenGifts() end end)]],[[gifts.Activated:Connect(function() -- (what waits first; nothing waiting = the daily rewards)
		if not UIBus.GiftsReady and UIBus.PresentReady and UIBus.OpenPresents then UIBus.OpenPresents() elseif UIBus.OpenGifts then UIBus.OpenGifts() end
	end)]]},
{[[UIBus.GiftsReady == true
]],[[UIBus.GiftsReady == true or UIBus.PresentReady == true
]]},
{[[local function labels()
]],[[-- the screen's own pieces and (for your own name) the hall's ring light: no name ever sits on them
local function walls(camera: Camera)
	local list = {}
	local SideMenu = require(script.Parent.SideMenu)
	local inset = game:GetService("GuiService"):GetGuiInset()
	local pill = gui and gui:FindFirstChild("Pill", true)
	local strips = { pill }
	for _, id in ipairs({ "Store", "Muscles", "Auras", "Gifts" }) do table.insert(strips, SideMenu.VisibleButton(id)) end
	for _, o in ipairs(strips) do
		if o and shown(o) and o.AbsoluteSize.X > 0 then
			local top = o:FindFirstAncestorWhichIsA("ScreenGui")
			local dy = if top and not top.Enabled then nil else inset.Y
			if dy then
				local a, s = o.AbsolutePosition, o.AbsoluteSize
				table.insert(list, { x0 = a.X, y0 = a.Y + dy, x1 = a.X + s.X, y1 = a.Y + dy + s.Y })
			end
		end
	end
	local gym = workspace:FindFirstChild("Gym")
	local halo = gym and gym:FindFirstChild("ArcHalo")
	local ring = halo and halo:FindFirstChild("Ring")
	if ring and ring:IsA("BasePart") then
		local p, on = camera:WorldToViewportPoint(ring.Position)
		if on and p.Z > 0 then
			local k = camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
			table.insert(list, { x0 = p.X - 8.4 * k, y0 = p.Y - 2.5 * k, x1 = p.X + 8.4 * k, y1 = p.Y + 2.5 * k, own = true })
		end
	end
	return list
end
local function labels()
]]},
{[[	local kept = {}
	for _, item in ipairs(list) do
		local free = true]],[[	local kept = walls(camera)
	for _, item in ipairs(list) do
		local free = true
		local own = item.g:IsDescendantOf(player.Character)]]},
{[[		for _, other in ipairs(kept) do
			if math.min]],[[		for _, other in ipairs(kept) do
			if other.own and not own then continue end
			if math.min]]},
})
for _,t in ipairs(todo) do t[1].Source=t[2] out[#out+1]=t[1].Parent.Name.."."..t[1].Name.." "..#t[2] end return table.concat(out,"\n")

-- ---- next call
local S=game.ReplicatedStorage.Shared local U=S.UI local P=game.StarterPlayer.StarterPlayerScripts local out,todo={},{}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s.Name .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src) assert(f, s.Name .. ": " .. tostring(e)) table.insert(todo,{s,src})
end
patch(U.TopBar.Round2,{
{[[local EVENTS = { "Show", "Advent" } -- (23 Dec: DAILY is the Gifts tile on the left, GlowWalk)]],[[local EVENTS = { "Show" } -- (23 Dec: DAILY and the Christmas presents wait in the Gifts tile on the left, GlowWalk)]]},
{[[if id == "Daily" then UIBus.GiftsReady = on == true end ]],[[if id == "Daily" then UIBus.GiftsReady = on == true end; if id == "Advent" then UIBus.PresentReady = on == true end ]]}})
patch(P.AdventClient.Round2,{{[[pill.Activated:Connect(function()
	if modal.isOpen()]],[[UIBus.OpenPresents = function() openWindow("Calendar") end -- (look E: the Gifts tile)
pill.Activated:Connect(function()
	if modal.isOpen()]]}})
patch(U.GlowWalk,{
{[[gifts.Activated:Connect(function() if UIBus.OpenGifts then UIBus.OpenGifts() end end)]],[[gifts.Activated:Connect(function() -- (what waits first; nothing waiting = the daily rewards)
		if not UIBus.GiftsReady and UIBus.PresentReady and UIBus.OpenPresents then UIBus.OpenPresents() elseif UIBus.OpenGifts then UIBus.OpenGifts() end
	end)]]},
{[[UIBus.GiftsReady == true
]],[[UIBus.GiftsReady == true or UIBus.PresentReady == true
]]},
{[[local function labels()
]],[[-- the screen's own pieces and (for your own name) the hall's ring light: no name ever sits on them
local function walls(camera: Camera)
	local list = {}
	local SideMenu = require(script.Parent.SideMenu)
	local inset = game:GetService("GuiService"):GetGuiInset()
	local pill = gui and gui:FindFirstChild("Pill", true)
	local strips = { pill }
	for _, id in ipairs({ "Store", "Muscles", "Auras", "Gifts" }) do table.insert(strips, SideMenu.VisibleButton(id)) end
	for _, o in ipairs(strips) do
		if o and shown(o) and o.AbsoluteSize.X > 0 then
			local top = o:FindFirstAncestorWhichIsA("ScreenGui")
			local dy = if top and not top.Enabled then nil else inset.Y
			if dy then
				local a, s = o.AbsolutePosition, o.AbsoluteSize
				table.insert(list, { x0 = a.X, y0 = a.Y + dy, x1 = a.X + s.X, y1 = a.Y + dy + s.Y })
			end
		end
	end
	local gym = workspace:FindFirstChild("Gym")
	local halo = gym and gym:FindFirstChild("ArcHalo")
	local ring = halo and halo:FindFirstChild("Ring")
	if ring and ring:IsA("BasePart") then
		local p, on = camera:WorldToViewportPoint(ring.Position)
		if on and p.Z > 0 then
			local k = camera.ViewportSize.Y / (2 * p.Z * math.tan(math.rad(camera.FieldOfView) / 2))
			table.insert(list, { x0 = p.X - 8.4 * k, y0 = p.Y - 2.5 * k, x1 = p.X + 8.4 * k, y1 = p.Y + 2.5 * k, own = true })
		end
	end
	return list
end
local function labels()
]]},
{[[	local kept = {}
	for _, item in ipairs(list) do
		local free = true]],[[	local kept = walls(camera)
	for _, item in ipairs(list) do
		local free = true
		local own = item.g:IsDescendantOf(player.Character)]]},
{[[		for _, other in ipairs(kept) do
			if math.min]],[[		for _, other in ipairs(kept) do
			if other.own and not own then continue end
			if math.min]]},
})
for _,t in ipairs(todo) do t[1].Source=t[2] out[#out+1]=t[1].Parent.Name.."."..t[1].Name.." "..#t[2] end return table.concat(out,"\n")

-- ---- next call
local U=game.ReplicatedStorage.Shared.UI local P=game.StarterPlayer.StarterPlayerScripts
local function one(m,a,b) local s=m.Source local i,j=s:find(a,1,true) assert(i and not s:find(a,j+1,true),m.Name) s=s:sub(1,i-1)..b..s:sub(j+1) assert(loadstring(s)) m.Source=s end
one(U.SideMenu.Round2,"\treturn windowOpen\nend","\treturn windowOpen\nend\nfunction SideMenu.DrawerUp(): boolean return drawer ~= nil and drawer.Visible end -- (GlowWalk: the goal pill steps aside)")
one(U.GlowWalk,"local function talk(): boolean return bubbleUp or captionUp() end","local function talk(): boolean return bubbleUp or captionUp() or (Glow.Screen().phone and require(script.Parent.SideMenu).DrawerUp()) end")
one(P.PlayerOutlineClient,"who == player then 0.6 else 0.15","who == player then 0.8 else 0.15")
return "ok"

-- ---- next call
local U=game.ReplicatedStorage.Shared.UI local P=game.StarterPlayer.StarterPlayerScripts
local function one(m,a,b) local s=m.Source local i,j=s:find(a,1,true) assert(i and not s:find(a,j+1,true),m.Name) s=s:sub(1,i-1)..b..s:sub(j+1) assert(loadstring(s)) m.Source=s end
one(U.SideMenu.Round2,"\treturn windowOpen\nend","\treturn windowOpen\nend\nfunction SideMenu.DrawerUp(): boolean return drawer ~= nil and drawer.Visible end -- (GlowWalk: the goal pill steps aside)")
one(U.GlowWalk,"local function talk(): boolean return bubbleUp or captionUp() end","local function talk(): boolean return bubbleUp or captionUp() or (Glow.Screen().phone and require(script.Parent.SideMenu).DrawerUp()) end")
one(P.PlayerOutlineClient,"who == player then 0.6 else 0.15","who == player then 0.8 else 0.15")
return "ok"

-- ---- next call
local m=game.ReplicatedStorage.Shared.UI.GlowWalk local s=m.Source local a=[[	task.spawn(function()
		local n = 0]] local i,j=s:find(a,1,true) assert(i and not s:find(a,j+1,true))
s=s:sub(1,i-1)..[[	-- (a brand new bubble counts at once, not at the next one-second look around)
	for _, home in ipairs({ workspace, player.PlayerGui }) do
		home.DescendantAdded:Connect(function(g)
			if g:IsA("BillboardGui") then
				task.defer(function()
					if g.Parent and not table.find(seen, g) then table.insert(seen, g) end
					pcall(labels)
				end)
			end
		end)
	end
]]..s:sub(i) assert(loadstring(s)) m.Source=s workspace:SetAttribute("FreshPlayer",true) workspace:SetAttribute("TestGlow",true) return #s

-- ---- next call
local m=game.ReplicatedStorage.Shared.UI.GlowWalk local s=m.Source local a=[[	task.spawn(function()
		local n = 0]] local i,j=s:find(a,1,true) assert(i and not s:find(a,j+1,true))
s=s:sub(1,i-1)..[[	-- (a brand new bubble counts at once, not at the next one-second look around)
	for _, home in ipairs({ workspace, player.PlayerGui }) do
		home.DescendantAdded:Connect(function(g)
			if g:IsA("BillboardGui") then
				task.defer(function()
					if g.Parent and not table.find(seen, g) then table.insert(seen, g) end
					pcall(labels)
				end)
			end
		end)
	end
]]..s:sub(i) assert(loadstring(s)) m.Source=s workspace:SetAttribute("FreshPlayer",true) workspace:SetAttribute("TestGlow",true) return #s