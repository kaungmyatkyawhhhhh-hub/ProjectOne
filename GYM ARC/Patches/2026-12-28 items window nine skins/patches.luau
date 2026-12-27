-- GYM ARC, Items window (part 1, already in v5224) and nine real skins (part 2, 28 Dec). Run in Edit, command bar.
-- Every old text must be found exactly once; a third text means: replace up to there. Script names are unique in the game.
local SES = game:GetService("ScriptEditorService")
local function find(name) for _, r in {game.ReplicatedStorage, game.ServerScriptService, game.StarterPlayer, game.ReplicatedFirst} do for _, d in r:GetDescendants() do if d.Name == name and d:IsA("LuaSourceContainer") then return d end end end end
local function patch(name, list) local m = find(name) assert(m, name) local s = m.Source for i, p in list do local a, z = s:find(p[1], 1, true) assert(a, name .. " not found " .. i) assert(not s:find(p[1], z + 1, true), name .. " twice " .. i) if p[3] then z = s:find(p[3], a, true) - 1 end s = s:sub(1, a - 1) .. p[2] .. s:sub(z + 1) end SES:UpdateSourceAsync(m, function() return s end) end

local PART1 = function()
patch("InventoryClient", {
{[=[
Alters = "Items", Skins = "Items",]=], [=[
Alters = "Skins", Skins = "Skins",]=]},
{[=[
local TABS = { "Items", ]=], [=[
local TABS = { "Items", "Skins", ]=]},
{[=[
local TAB_LIST = { { id = "Items", text = "Items" }, ]=], [=[
local TAB_LIST = { { id = "Items", text = "Items" }, { id = "Skins", text = "Skins" }, ]=]},
{[=[
local built = { Items = {},]=], [=[
local built = { Items = {}, Skins = {},]=]},
{[=[
grids.Auras = newGrid(]=], [=[
grids.Skins = newGrid("Grid", pages.Skins, 0)
grids.Auras = newGrid(]=]},
{[=[
function refresh()
]=], [=[
-- (27 Dec, owner "Yes, build it": 103 boxes were too many) the Bag: food first, then ONE box per kind of gear, then the Christmas things. Skins have their own page
local KINDS = { { "Belt", "Belt" }, { "Wraps", "Wraps" }, { "Headband", "Headband" }, { "Shaker", "Shaker" }, { "Deck", "Skateboard" }, { "Wheels", "Wheels" }, { "Bag", "Gym Bag" } }
local function rgb(c): Color3? return if typeof(c) == "Color3" then c elseif type(c) == "string" then Color3.fromHex(c) else nil end
local function kindOf(key: string): (string?, Color3?)
	local a, b = string.match(key, "^(%a+):(.+)$")
	if a == "cos" then local item = Cosmetics.ById[b] return item.style, item.color end
	if a == "gear" then
		local id, level = string.match(b, "^(%a+):(.+)$")
		for _, l in ipairs(PumpShop.GearLevels) do if l.id == level then return id, rgb(l.color) end end
	end
	return nil
end
local function bagEntries(data)
	local food, last, kinds, out = {}, {}, {}, {}
	for _, e in ipairs(itemsEntries(data)) do
		local kind, dot = kindOf(e.key)
		if string.find(e.key, "^skin:") or string.find(e.key, "^alter:") or string.find(e.key, "^top:") or string.find(e.key, "^shorts:") then continue -- (27 Dec: tops and shorts change nothing since everybody wears the one dark outfit; what you own stays in the save)
		elseif string.find(e.key, "^boost:") then table.insert(food, e)
		elseif kind then
			e.dot = dot
			local k = kinds[kind] or { options = {} }
			kinds[kind] = k
			table.insert(k.options, e)
			if e.equipped then k.equipped = true end
			local row = e.tip and e.tip.rows and e.tip.rows[1]
			if row then k.perk = row.value .. " " .. string.gsub(row.label, " strength", "") .. ", always" end -- (the belt's and the wraps' boost counts worn or not)
		else table.insert(last, e) end
	end
	for _, e in ipairs(food) do table.insert(out, e) end
	for _, k in ipairs(KINDS) do
		local box = kinds[k[1]]
		if box then box.key, box.name = "kind:" .. k[1], k[2] table.insert(out, box) end
	end
	for _, e in ipairs(last) do table.insert(out, e) end
	return out
end
local HOW = { Store = "In the Shop" }
local function skinsEntries(data)
	local worn = Alters.WornVariant(data)
	local wornAlter = if worn then 0 else tonumber(Alters.State(data).equipped) or 0
	local mine, other = {}, {}
	for _, v in ipairs(Alters.SkinList(data)) do
		local own = Alters.OwnsVariant(data, v.id)
		local e = skinEntry(v, v == worn)
		e.look, e.perk, e.mean = "Alter_" .. v.id, v.bonus or "Looks only", rgb(v.plain)
		if not own then e.dim, e.main = true, { text = HOW[v.how] or v.how or "Not yet", style = "Disabled" } end
		table.insert(if own then mine else other, e)
	end
	for n, alter in ipairs(Alters.List) do
		if alter.textures and Alters.OwnsSkin(data, n) then
			local e = alterEntry(n, n == wornAlter)
			e.name, e.look, e.perk = alter.name, "Alter_" .. alter.id, "Looks only"
			local m = if type(alter.mean) == "table" and type(alter.mean[1]) == "table" then alter.mean[1] else alter.mean
			e.mean = if m then Color3.fromRGB(m[1], m[2], m[3]) else rgb(alter.placeholder)
			table.insert(mine, e)
		end
	end
	table.move(other, 1, #other, #mine + 1, mine)
	return mine
end
function refresh()
]=]},
{[=[
elseif tab == "Auras" then]=], [=[
elseif tab == "Skins" then
		show("Skins", {})
	elseif tab == "Auras" then]=]},
{[=[
tabs = { { id = "Items", text = "Items" }, ]=], [=[
tabs = { { id = "Items", text = "Items" }, { id = "Skins", text = "Skins" }, ]=]},
{[=[
return if id == "Items" then itemsEntries(data) elseif]=], [=[
return if id == "Items" then bagEntries(data) elseif id == "Skins" then skinsEntries(data) elseif]=]},
{[=[
function refresh()
	if not ClientData.IsLoaded() then return end
]=], [=[
local drawnElsewhere = require(Shared.Config.GlowUI).On("IconItems") -- (28 Dec: IconMenus.Items draws this window when it opens; the old cards were still made at join, over 100 of them that nobody sees)
function refresh()
	if not ClientData.IsLoaded() then return end
]=]},
{[=[
	for name, page in pairs(pages) do page.Visible = name == tab end
]=], [=[
	if drawnElsewhere then return end
	for name, page in pairs(pages) do page.Visible = name == tab end
]=]},
{[=[
	local before = refresh
	refresh = function()]=], [=[
	-- (28 Dec) the old window's own parts: hidden for good, so they need not exist
	for _, name in ipairs({ "Body", "TitleRow", "HeaderPlate", "HudPlateFace", "Band", "Tooltip" }) do
		local part = modal.panel:FindFirstChild(name)
		if part then part:Destroy() end
	end
	local before = refresh
	refresh = function()]=]},
})
patch("Items", {
{[=[
	local at = Vector2.zero
]=], [=[
	-- (27 Dec) a box of the Bag that holds one KIND: the one worn (or the first); in the big card the colour you tapped
	local pickedOption = {}
	local function wornOf(box) for _, o in ipairs(box.options) do if o.equipped then return o end end return box.options[1] end
	local function optionOf(box)
		if not box.options then return box end
		for _, o in ipairs(box.options) do if o.key == pickedOption[box.key] then return o end end
		return wornOf(box)
	end
	local TONE = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.45, 1), NumberSequenceKeypoint.new(1, 1) })
	local function dots(face, box, now)
		local New = require(script.Parent.Parent.Glow).New
		local n = #box.options
		local per = if n <= 5 then n else math.ceil(n / 2)
		for i, o in ipairs(box.options) do
			local row, col = (i - 1) // per, (i - 1) % per
			local many = if row == 0 then per else n - per
			local step = 50
			local cx, cy = 138 + (col - (many - 1) / 2) * step, (if n <= 5 then 180 else 160) + row * 44
			local _, b = M.Tap(face, o.key, cx - 24, cy - 22, 48, 44, function()
				M.Sound(api, "Select")
				pickedOption[box.key] = o.key
				api.refresh()
			end)
			if o == now then New("UICorner", { CornerRadius = UDim.new(1, 0) }, New("Frame", { Name = "Ring", ZIndex = 1, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFD257"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(40, 40) }, b)) end
			local dark = New("Frame", { Name = "Edge", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#12151C"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 34), ZIndex = 2 }, b)
			New("UICorner", { CornerRadius = UDim.new(1, 0) }, dark)
			local dot = New("Frame", { Name = "Dot", BackgroundTransparency = 0, BackgroundColor3 = o.dot or Color3.new(1, 1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(29, 29), ZIndex = 3 }, b)
			New("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
			local light = New("Frame", { Name = "Light", BackgroundTransparency = 0, BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), ZIndex = 4 }, dot)
			New("UICorner", { CornerRadius = UDim.new(1, 0) }, light)
			New("UIGradient", { Rotation = 70, Transparency = TONE }, light)
			if o.equipped then M.Icon(b, "check", 26, 22, 20, { ZIndex = 5 }) end
		end
	end
	-- (27 Dec) SKINS: you, big and live, wearing the one you tapped; beside you every skin as a small piece of its surface
	local player = game:GetService("Players").LocalPlayer
	local tried, before, trial = nil, nil, nil -- trial = the card you tapped (Wear and Take off end it)
	local function try(look: string?)
		if tried == nil and look then before = player:GetAttribute("Alter") end
		if look == tried then return end
		tried = nil -- (its own change is not the server's)
		player:SetAttribute("Alter", if look then look else before) -- (this screen only)
		tried = look
	end
	Items.StopTry = function()
		trial = nil
		if tried then try(nil) end
	end
	player:GetAttributeChangedSignal("Alter"):Connect(function() -- (the server put another skin on you meanwhile: that one stays)
		if tried and player:GetAttribute("Alter") ~= tried then tried, before = nil, nil end
	end)
	local function lookNow(character): string
		local arm = character:FindFirstChild("RightLowerArm")
		local names = {}
		for _, d in ipairs(if arm then arm:GetDescendants() else {}) do table.insert(names, d.Name) end
		return tostring(player:GetAttribute("Alter")) .. tostring(character:GetAttribute("SkinDrawn")) .. #character:GetDescendants() .. table.concat(names, ",")
	end
	local function you(face)
		local Glow = require(script.Parent.Parent.Glow)
		local view = Glow.New("ViewportFrame", { Name = "Live", Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(290, 240) }, face)
		local function draw(character)
			Glow.Avatar(view, character, 1)
			local world = view:FindFirstChildOfClass("WorldModel")
			local copy = world and world:FindFirstChildOfClass("Model")
			local head, hand = copy and copy:FindFirstChild("Head"), copy and copy:FindFirstChild("LeftHand")
			if not (head and hand) then return end
			local top, low = head.Position.Y + head.Size.Y * 1.05, hand.Position.Y - hand.Size.Y * 0.9
			local tall = (top - low) * 1.02
			local middle = Vector3.new(0, top - tall / 2, 0)
			local camera = view.CurrentCamera
			camera.CFrame = CFrame.lookAt(middle + CFrame.Angles(0, math.rad(10), 0) * Vector3.new(0, 0, -tall / 2 / math.tan(math.rad(camera.FieldOfView / 2))), middle)
		end
		task.spawn(function()
			local last = nil
			for _ = 1, 40 do if view:IsDescendantOf(game) then break end task.wait(0.05) end
			while view:IsDescendantOf(game) do
				local character = player.Character
				if character then
					local sig = lookNow(character)
					if sig ~= last then
						if last then task.wait(0.35) end
						last = lookNow(character)
						pcall(draw, character)
					end
				end
				task.wait(0.15)
			end
		end)
	end
	local function skinsPage(stage, entries)
		local New = require(script.Parent.Parent.Glow).New
		local now = chosen(entries)
		if trial == now.key then try(now.look) end
		local face = M.Card(stage, "SkinYou", 19, 66, 300, 307, M.Of("Picked"), nil, nil, { at = { 150, 110 } })
		you(face)
		-- (a skin's pictures take a moment the first time: after half a second you see that it is coming; the ones you own are fetched while the page is open)
		local SkinReady = require(Shared.SkinReady) :: any
		local sign = M.Text(face, "Loading", 24, 12, 164, 276, C.White, nil, { Name = "Loading", Visible = false })
		task.spawn(function()
			local since, ahead = os.clock(), if require(Shared.LowEnd).IsLowEnd() then 0 else 12
			for _ = 1, 40 do if face:IsDescendantOf(game) then break end task.wait(0.05) end
			while face:IsDescendantOf(game) do
				local want = if trial == now.key then now.look else player:GetAttribute("Alter")
				local coming = type(want) == "string" and not SkinReady.Is(want)
				sign.Visible = coming and os.clock() - since > 0.5
				sign.Text = "Loading" .. string.rep(".", math.floor(os.clock() * 3) % 4)
				if not coming then
					local asked = 0 -- (three at a time; asking also keeps the ones before)
					for i, e in ipairs(entries) do
						if i > ahead or e.dim or asked >= 3 then break end
						if not SkinReady.Is(e.look) then asked += 1 end
					end
				end
				task.wait(0.2)
			end
		end)
		New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.55, 0.25), NumberSequenceKeypoint.new(1, 0.1) }) },
			New("Frame", { Name = "Dark", BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#12151C"), Position = UDim2.fromOffset(5, 185), Size = UDim2.fromOffset(290, 60) }, face))
		local fresh = trial ~= now.key and not now.equipped -- (nothing tapped, nothing worn)
		M.Text(face, if fresh then "Tap a skin!" else now.name, 28, 12, 196, 276)
		if not fresh then M.Text(face, now.perk, 17, 12, 226, 276, C.Coin) end
		local able = now.main.fn ~= nil and now.main.style ~= "Disabled"
		if not fresh then M.Button(face, "Main", if not able then "off" elseif now.main.style == "Red" then "glass" else "green", ACT[now.main.text] or now.main.text, 27, 14, 250, 272, 46, function()
			api.click()
			picked.Skins = now.key
			tried, before, trial = nil, nil, nil
			now.main.fn()
		end) end
		for i, e in ipairs(entries) do
			local x, y = 327 + (i - 1) % 8 * 63, 66 + (i - 1) // 8 * 62
			local _, b = M.Tap(stage, e.key, x, y, 58, 58, function()
				M.Sound(api, "Select")
				picked.Skins, trial = e.key, e.key
				api.refresh()
			end)
			if e == now and not fresh then New("UICorner", { CornerRadius = UDim.new(0, 12) }, New("Frame", { Name = "Ring", ZIndex = 1, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFD257"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(62, 62) }, b)) end
			local cell = IconArt.Skins.at[string.sub(e.look, 7)]
			local ready = cell ~= nil and IconArt.Skins.image ~= ""
			local chip = New("ImageLabel", { Name = "Chip", Image = if ready then IconArt.Skins.image else "", ImageRectOffset = if cell then Vector2.new(cell[1] * 128, cell[2] * 128) else Vector2.zero, ImageRectSize = Vector2.new(128, 128),
				ImageColor3 = if e.dim then Color3.fromRGB(105, 108, 118) else Color3.new(1, 1, 1), BackgroundTransparency = if ready then 1 else 0, BackgroundColor3 = e.mean or Color3.new(1, 1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(56, 56), ZIndex = 2 }, b)
			New("UICorner", { CornerRadius = UDim.new(0, 9) }, chip)
			if e.dim then M.Icon(b, "lock", 18, 17, 22, { ZIndex = 5 }) elseif e.equipped then M.Icon(b, "check", 33, 33, 26, { ZIndex = 5 }) end
		end
	end
	local at = Vector2.zero
]=]},
{[=[
	local at = Vector2.zero
	local api
]=], [=[
	local at = Vector2.zero
]=]},
{[=[
	local pickedOption = {}
]=], [=[
	local api
	local pickedOption = {}
]=]},
{[=[
if now then table.insert(out, note(now, 1)) end]=], [=[
if now then table.insert(out, note(now, 1)) if now.options then table.insert(out, optionOf(now).key .. tostring(optionOf(now).equipped)) end end table.insert(out, tostring(trial))]=]},
{[=[
			local now = chosen(entries)
			local cols]=], [=[
			if ctx.tab() == "Skins" then return skinsPage(stage, entries) end
			Items.StopTry()
			local box = chosen(entries)
			local now = optionOf(box)
			local cols]=]},
{[=[
colorOf(entry), entry == now, function()]=], [=[
colorOf(entry), entry == box, function()]=]},
{[=[
{ picked = entry == now, calm]=], [=[
{ picked = entry == box, calm]=]},
{[=[
else picture(face, entry, 30, 6, 104) end]=], [=[
else picture(face, if entry.options then wornOf(entry) else entry, 30, 6, 104) end]=]},
{[=[
local f = facts(now)]=], [=[
if box.options and #box.options > 1 then dots(face, box, now) end
			local f = if box.options then {} else facts(now)]=]},
{[=[
local line = note(now, #f)]=], [=[
local line = if box.options then "" else note(now, #f)
			if box.perk then M.Text(face, box.perk, 16, 16, if #box.options > 5 then 227 else 216, 244, C.Coin) end]=]},
{[=[
picked[ctx.tab()] = now.key -- (the cards]=], [=[
picked[ctx.tab()] = box.key -- (the cards]=]},
{[=[
		key = function()
]=], [=[
		closed = function() -- (27 Dec: the window shuts while you try a skin on = your own look is back)
			Items.StopTry()
			picked.Skins = nil
		end,
		key = function()
]=]},
{[=[
			Items.StopTry()
			local box]=], [=[
			Items.StopTry()
			picked.Skins = nil
			local box]=]},
{[=[
		local own = IconArt.For(entry.key,]=], [=[
		local alive = LIVE[entry.key]
		if alive and M.On("Live") then
			local view = thing(parent, alive, x, y, s)
			if view then return view end
		end
		local own = IconArt.For(entry.key,]=]},
{[=[
		if own then return M.Icon(parent, own, x, y, s, props) end]=], [=[
		if own then
			if string.find(entry.key, "^cos:") or string.find(entry.key, "^gear:") then props.ImageColor3 = Color3.new(1, 1, 1) end -- (its picture has its own colour)
			return M.Icon(parent, own, x, y, s, props)
		end]=]},
{[=[
local ART = { Items = "shaker", Auras]=], [=[
local ART = { Items = "shaker", Skins = "dumbbell_red", Auras]=]},
{[=[
	local function picture(parent, entry, x, y, s)
]=], [=[
	-- (27 Dec) what you wear and has no still picture: the real thing out of the game, live
	local LIVE = { ["seasonal:SantaHat"] = { "XmasItems", "SantaHat", turn = 200 }, ["seasonal:FrostScarf"] = { "XmasItems", "FrostScarf", turn = 195 }, ["limited:NorthStarGauntlets"] = { "GearMeshes", "NSGauntletR", "NSGauntletL", turn = 25 } }
	local function thing(parent, what, x: number, y: number, s: number): ViewportFrame?
		local folder = game:GetService("ReplicatedStorage"):FindFirstChild(what[1])
		local model = Instance.new("Model")
		for i = 2, #what do
			local one = folder and folder:FindFirstChild(what[i])
			if not one then model:Destroy() return nil end
			local group = Instance.new("Model")
			for _, part in ipairs(one:GetDescendants()) do
				if part:IsA("BasePart") and part.Transparency < 1 then
					local copy = part:Clone()
					for _, d in ipairs(copy:GetDescendants()) do if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer") or d:IsA("BasePart") then d:Destroy() end end
					copy.Anchored = true
					copy.Parent = group
				end
			end
			if #what > 2 then
				local cf, size = group:GetBoundingBox()
				group:PivotTo(CFrame.new((i - 2.5) * size.Z * 1.15, 0, 0) * CFrame.Angles(0, math.rad(if i == 2 then 90 else -90), 0) * cf:ToObjectSpace(group:GetPivot()).Rotation)
			end
			group.Parent = model
		end
		local cf, size = model:GetBoundingBox()
		local view = require(script.Parent.Parent.Glow).New("ViewportFrame", { Name = "Icon", Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(s, s), Ambient = Color3.fromRGB(165, 168, 180), LightColor = Color3.fromRGB(255, 246, 232) }, parent)
		model.Parent = view
		local camera = Instance.new("Camera")
		camera.FieldOfView = 20
		local far = math.max(size.X, size.Y, size.Z) * 0.62 / math.tan(math.rad(10))
		local at = CFrame.Angles(0, math.rad(what.turn), 0) * CFrame.Angles(math.rad(-14), 0, 0) * Vector3.new(0, 0, far)
		camera.CFrame = CFrame.lookAt(cf.Position + at, cf.Position)
		view.LightDirection = (camera.CFrame.RightVector * 0.6 - camera.CFrame.UpVector + camera.CFrame.LookVector * 1.2).Unit
		camera.Parent = view
		view.CurrentCamera = camera
		return view
	end
	local function picture(parent, entry, x, y, s)
]=]},
{[=[
	local tried, before, trial = nil, nil, nil]=], [=[
	local function small(): boolean -- (28 Dec: a phone or a slow device, about 1 GB free)
		local LowEnd = require(Shared.LowEnd)
		return LowEnd.IsLowEnd() or LowEnd.IsPhone()
	end
	local tried, before, trial = nil, nil, nil]=]},
{[=[
		tried = nil -- (its own change is not the server's)
]=], [=[
		if tried and tried ~= before and small() then require(Shared.SkinReady).LetGo(tried) end -- (a phone holds the one skin you try, not all of them)
		tried = nil -- (its own change is not the server's)
]=]},
{[=[
			local head, hand = copy and copy:FindFirstChild("Head")]=], [=[
			local humanoid = copy and copy:FindFirstChildOfClass("Humanoid")
			local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
			if animator and small() then -- (a phone: at most 30 pictures of you a second)
				task.spawn(function()
					local t0 = os.clock()
					while copy:IsDescendantOf(game) do
						for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
							track:AdjustSpeed(0)
							if track.Length > 0 then track.TimePosition = (os.clock() - t0) % track.Length end
						end
						task.wait(1 / 30)
					end
				end)
			end
			local head, hand = copy and copy:FindFirstChild("Head")]=]},
{[=[
			for _ = 1, 40 do if view:IsDescendantOf(game) then break end task.wait(0.05) end
			while view]=], [=[
			task.wait() -- (the copy of you gets a frame of its own)
			for _ = 1, 40 do if view:IsDescendantOf(game) then break end task.wait(0.05) end
			while view]=]},
{[=[
if require(Shared.LowEnd).IsLowEnd() then 0 else 12]=], [=[
if small() then 0 else 12]=]},
{[=[
		local now = chosen(entries)
		if trial == now.key then try(now.look) end
]=], [=[
		local now, fresh, words = nil, false, nil
]=]},
{[=[
		local fresh = trial ~= now.key and not now.equipped -- (nothing tapped, nothing worn)
		M.Text(face, if fresh then "Tap a skin!" else now.name, 28, 12, 196, 276)
		if not fresh then M.Text(face, now.perk, 17, 12, 226, 276, C.Coin) end
		local able = now.main.fn ~= nil and now.main.style ~= "Disabled"
		if not fresh then M.Button(face, "Main", if not able then "off" elseif now.main.style == "Red" then "glass" else "green", ACT[now.main.text] or now.main.text, 27, 14, 250, 272, 46, function()
			api.click()
			picked.Skins = now.key
			tried, before, trial = nil, nil, nil
			now.main.fn()
		end) end
		for i, e in ipairs(entries) do
			local x, y = 327 + (i - 1) % 8 * 63, 66 + (i - 1) // 8 * 62
			local _, b = M.Tap(stage, e.key, x, y, 58, 58, function()
				M.Sound(api, "Select")
				picked.Skins, trial = e.key, e.key
				api.refresh()
			end)
			if e == now and not fresh then New("UICorner", { CornerRadius = UDim.new(0, 12) }, New("Frame", { Name = "Ring", ZIndex = 1, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFD257"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(62, 62) }, b)) end
			local cell = IconArt.Skins.at[string.sub(e.look, 7)]
			local ready = cell ~= nil and IconArt.Skins.image ~= ""
			local chip = New("ImageLabel", { Name = "Chip", Image = if ready then IconArt.Skins.image else "", ImageRectOffset = if cell then Vector2.new(cell[1] * 128, cell[2] * 128) else Vector2.zero, ImageRectSize = Vector2.new(128, 128),
				ImageColor3 = if e.dim then Color3.fromRGB(105, 108, 118) else Color3.new(1, 1, 1), BackgroundTransparency = if ready then 1 else 0, BackgroundColor3 = e.mean or Color3.new(1, 1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(56, 56), ZIndex = 2 }, b)
			New("UICorner", { CornerRadius = UDim.new(0, 9) }, chip)
			if e.dim then M.Icon(b, "lock", 18, 17, 22, { ZIndex = 5 }) elseif e.equipped then M.Icon(b, "check", 33, 33, 26, { ZIndex = 5 }) end
		end
	end
]=], [=[
		local ring, buttons = New("Frame", { Name = "Ring", ZIndex = 1, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromHex("#FFD257"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(62, 62) }), {}
		New("UICorner", { CornerRadius = UDim.new(0, 12) }, ring)
		local function paint()
			now = chosen(entries)
			if trial == now.key then try(now.look) end
			fresh = trial ~= now.key and not now.equipped -- (nothing tapped, nothing worn)
			if words then words:Destroy() end
			words = New("Frame", { Name = "Words", Size = UDim2.fromScale(1, 1) }, face)
			M.Text(words, if fresh then "Tap a skin!" else now.name, 28, 12, 196, 276)
			ring.Parent = if fresh then nil else buttons[now.key]
			if fresh then return end
			M.Text(words, now.perk, 17, 12, 226, 276, C.Coin)
			local able = now.main.fn ~= nil and now.main.style ~= "Disabled"
			M.Button(words, "Main", if not able then "off" elseif now.main.style == "Red" then "glass" else "green", ACT[now.main.text] or now.main.text, 27, 14, 250, 272, 46, function()
				api.click()
				picked.Skins = now.key
				tried, before, trial = nil, nil, nil
				now.main.fn()
			end)
		end
		paint()
		local function square(i, e)
			local x, y = 327 + (i - 1) % 8 * 63, 66 + (i - 1) // 8 * 62
			local _, b = M.Tap(stage, e.key, x, y, 58, 58, function()
				M.Sound(api, "Select")
				picked.Skins, trial = e.key, e.key
				paint()
			end)
			buttons[e.key] = b
			if e == now and not fresh then ring.Parent = b end
			local cell = IconArt.Skins.at[string.sub(e.look, 7)]
			local ready = cell ~= nil and IconArt.Skins.image ~= ""
			local chip = New("ImageLabel", { Name = "Chip", Image = if ready then IconArt.Skins.image else "", ImageRectOffset = if cell then Vector2.new(cell[1] * 128, cell[2] * 128) else Vector2.zero, ImageRectSize = Vector2.new(128, 128),
				ImageColor3 = if e.dim then Color3.fromRGB(105, 108, 118) else Color3.new(1, 1, 1), BackgroundTransparency = if ready then 1 else 0, BackgroundColor3 = e.mean or Color3.new(1, 1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(56, 56), ZIndex = 2 }, b)
			New("UICorner", { CornerRadius = UDim.new(0, 9) }, chip)
			if e.dim then M.Icon(b, "lock", 18, 17, 22, { ZIndex = 5 }) elseif e.equipped then M.Icon(b, "check", 33, 33, 26, { ZIndex = 5 }) end
		end
		task.spawn(function()
			task.wait()
			for i, e in ipairs(entries) do
				if i % 9 == 1 then task.wait() end
				if not face:IsDescendantOf(game) then return end
				square(i, e)
			end
		end)
	end
]=]},
{[=[
				local want = if trial == now.key]=], [=[
				if not now then task.wait() continue end
				local want = if trial == now.key]=]},
{[=[
local out = { tostring(picked[ctx.tab()]) }]=], [=[
local skins = ctx.tab() == "Skins" -- (that page follows your taps by itself)
			local out = { if skins then "" else tostring(picked[ctx.tab()]) }]=]},
{[=[
			local now = chosen(list())
			if now then]=], [=[
			local now = not skins and chosen(list())
			if now then]=]},
{[=[
 table.insert(out, tostring(trial))
]=], [=[

]=]},
{[=[
			for i, entry in ipairs(entries) do
				local face = M.Card(grid,]=], [=[
			local alive = {}
			local function sight()
				local top, tall = grid.CanvasPosition.Y, grid.Size.Y.Offset
				for _, one in ipairs(alive) do
					local on = one.y + 150 > top and one.y < top + tall
					if on and not one.view then
						one.view = picture(one.face, one.entry, 30, 6, 104)
						if one.view and one.z then one.view.ZIndex = one.z end
						one.z = one.view and one.view.ZIndex
					elseif not on and one.view then
						one.view:Destroy()
						one.view = nil
					end
				end
			end
			local function card(i, entry)
				local face = M.Card(grid,]=]},
{[=[
				else picture(face, if entry.options]=], [=[
				elseif LIVE[entry.key] then
					table.insert(alive, { face = face, entry = entry, y = 10 + (i - 1) // cols * 157 })
					sight()
				else picture(face, if entry.options]=]},
{[=[
			grid.CanvasPosition = at
]=], [=[
			grid.CanvasPosition = at
			local first, last = at.Y // 157 * cols + 1, (at.Y // 157 + 3) * cols
			for i = first, math.min(last, #entries) do card(i, entries[i]) end
			grid:GetPropertyChangedSignal("CanvasPosition"):Connect(sight)
			task.spawn(function()
				for i, entry in ipairs(entries) do
					if i >= first and i <= last then continue end
					if i % cols == 1 then task.wait() end
					if not grid:IsDescendantOf(game) then return end
					card(i, entry)
				end
			end)
]=]},
{[=[
BackgroundTransparency = if ready then 1 else 0, BackgroundColor3 = e.mean]=], [=[
BackgroundTransparency = 0, BackgroundColor3 = e.mean]=]},
{[=[
			New("UICorner", { CornerRadius = UDim.new(0, 9) }, chip)
			if e.dim then]=], [=[
			New("UICorner", { CornerRadius = UDim.new(0, 9) }, chip)
			if ready then table.insert(chips, chip) end
			if e.dim then]=]},
{[=[
		local function square(i, e)
]=], [=[
		local chips = {} -- (each shows its plain colour until the sheet is here)
		local function square(i, e)
]=]},
{[=[
				square(i, e)
			end
]=], [=[
				square(i, e)
			end
			while chips[1] and not chips[1].IsLoaded do
				task.wait(0.1)
				if not face:IsDescendantOf(game) then return end
			end
			for _, chip in ipairs(chips) do chip.BackgroundTransparency = 1 end
]=]},
{[=[
				local coming = type(want) == "string" and not SkinReady.Is(want)
				sign.Visible = coming and os.clock() - since > 0.5]=], [=[
				local coming = type(want) == "string" and not SkinReady.Is(want)
				if want ~= last then last, tapped = want, os.clock() end
				-- (the sign stays until you SEE the skin on yourself here, not only until its pictures are there)
				local seen = type(want) ~= "string"
				local live = face:FindFirstChild("Live", true)
				for _, d in ipairs(if live and not seen then live:GetDescendants() else {}) do
					if d:GetAttribute("Skin") == want then seen = true break end
				end
				sign.Visible = not seen and os.clock() - since > 0.5 and os.clock() - tapped < 25]=]},
{[=[
			local since, ahead = os.clock(), if small() then 0 else 12]=], [=[
			local since, ahead = os.clock(), if small() then 0 else 12
			local last, tapped = nil, os.clock()]=]},
{[=[
			if o.equipped then M.Icon(b, "check", 26, 22, 20, { ZIndex = 5 }) end
		end]=], [=[
			if o.equipped then M.Icon(b, "check", 26, 22, 20, { ZIndex = 5 }) end
			-- (each colour's picture, a point behind its dot: it is here when you tap, instead of an empty card for a second)
			local own = IconArt.For(o.key, nil)
			if own and o ~= now then M.Icon(b, own, 23, 21, 2, { ZIndex = 1 }) end
		end]=]},
})
patch("BodySkin", {
{[=[
function BodySkin.For(alter: any): Instance?]=], [=[
-- (27 Dec, owner: "never a full bare statue") the older skins (Gold, Jade, ...) on a PLAYER: the same parts as the new ones, so the dark top, the long
-- pants, the face and the hair stay on. Their one limb picture fits every limb. BodySkin.Older = the ones it is on for; nil = all. An NPC keeps his own look
BodySkin.Older = nil :: { [string]: boolean }?
local older: { [string]: Instance } = {}
local function olderSkin(alter: string): Instance?
	local stages, all = RS:FindFirstChild("BodyStagesR15"), RS:FindFirstChild("SkinStages")
	local own = all and all:FindFirstChild(alter)
	if not (own and own:IsA("SurfaceAppearance") and stages and stages:GetAttribute("NewBodies") == true and stages:FindFirstChild("GS0")) then return nil end
	if BodySkin.Older and not BodySkin.Older[alter] then return nil end
	if not older[alter] then
		local set = Instance.new("Folder")
		set.Name = alter
		for _, n in { "UpperArm", "LowerArm", "StockRightArm", "StockLeftArm", "StockRightFoot", "StockLeftFoot" } do
			local one = own:Clone()
			one.Name = n
			one.Parent = set
		end
		older[alter] = set
	end
	return older[alter]
end
function BodySkin.For(alter: any, person: boolean?): Instance?
	return BodySkin.New(alter) or (if person and type(alter) == "string" then olderSkin(alter) else nil)
end
function BodySkin.New(alter: any): Instance?]=]},
})
patch("StageBodyClient", {
{[=[
st.bodySkin = BodySkin.For(st.shows)]=], [=[
st.bodySkin = BodySkin.For(st.shows, typeof(player) == "Instance")]=]},
})
patch("Body", {
{[=[
Body.TankShop = {]=], [=[
Body.TankSale = false -- (27 Dec, owner: everybody wears the one dark outfit, a bought top changed nothing) the mirror sells nothing; who bought one gets the coins back once (CosmeticService)
Body.TankShop = {]=]},
})
patch("TownService", {
{[=[
	wire(town, "TankTopPrompt", "OpenTankTop")]=], [=[
	local mirror = town:FindFirstChild("TankTopPrompt", true)
	if mirror and require(ReplicatedStorage.Shared.Config.Body).TankSale == false then mirror:Destroy() mirror = nil end -- (27 Dec: nothing to sell there)
	if mirror then wire(town, "TankTopPrompt", "OpenTankTop") end]=]},
})
patch("CosmeticService", {
{[=[
	local entry = Body.TankEntry(payload.id)
]=], [=[
	if Body.TankSale == false then return end
	local entry = Body.TankEntry(payload.id)
]=]},
{[=[
function CosmeticService.Start()
]=], [=[
-- (27 Dec, owner "Yes, build it") a bought tank top changes nothing any more: its coins come back, once (flag cosmetics.tops27). A saved "Top_<id>" was always
-- bought, at this same price (old PUMP SHOP and mirror: 1,000, gold 1,500; the free white one is never saved). It stays owned
local function refundTops(player)
	local data = PlayerData.WaitFor(player)
	if not data or not player.Parent or Body.TankSale ~= false then return end
	local state = stateOf(data)
	if state.tops27 then return end
	local back = 0
	for _, entry in ipairs(Body.TankShop) do if entry.price > 0 and state.owned["Top_" .. entry.id] == true then back += entry.price end end
	state.tops27 = true -- (flag and coins in one step: never one without the other)
	if back > 0 then PlayerData.AddCoins(player, back, "TankTopRefund") end
	PlayerData.SetTable(player, "cosmetics", state)
	if back > 0 then event(player, "TopsRefund", { coins = back }) end
end
CosmeticService.RefundTops = refundTops -- (GymArcCheck)
function CosmeticService.Start()
	Players.PlayerAdded:Connect(function(player) task.spawn(refundTops, player) end)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(refundTops, player) end
]=]},
})
patch("PlayerData", {
{[=[
or string.find(reason, "TimedReward", 1, true))]=], [=[
or string.find(reason, "TimedReward", 1, true) or string.find(reason, "Refund", 1, true))]=]},
})
patch("PumpShopClient", {
{[=[
	if kind ~= "GearSimpler" then return end
]=], [=[
	if kind == "TopsRefund" then -- (27 Dec) the coins for bought tank tops, once
		task.spawn(function()
			UIBus.WaitForGameplay(4)
			Notify.Reward("COINS BACK!", "Tank tops are gone from the shop. +" .. Kit.Format(tonumber(info and info.coins) or 0) .. " COINS", "coin", Colors.Gold, "QuestClaim", "tops27")
		end)
		return
	end
	if kind ~= "GearSimpler" then return end
]=]},
{[=[
		task.spawn(function()
			UIBus.WaitForGameplay(4)
			Notify.Reward("COINS BACK!", "Tank tops are gone from the shop. +" .. Kit.Format(tonumber(info and info.coins) or 0) .. " COINS", "coin", Colors.Gold, "QuestClaim", "tops27")
		end)
]=], [=[
		Notify.Gift("Tank tops are gone. +" .. Kit.Format(tonumber(info and info.coins) or 0) .. " coins back!") -- (Notify.Reward is muted: nobody would see it)
]=]},
})
patch("GymArcCheck", {
{[=[
		b.note(string.format("%d icon names have their real picture, %d pictures drawn in this run", names, got.count))
]=], [=[
		b.note(string.format("%d icon names have their real picture, %d pictures drawn in this run", names, got.count))
		-- (27 Dec, owner "Yes, build it": 103 boxes, one picture for many things) the Items window with everything owned: each card its own picture, at most 32
		-- boxes, all skins at once on a phone; and a bought tank top's coins come back once
		ready(3)
		local C, held, tags = ReplicatedStorage.Shared.Config, {}, {}
		local function fill(key: string, change)
			held[key] = data()[key] or {}
			local t = table.clone(held[key])
			change(t)
			PlayerData.SetTable(player, key, t)
		end
		fill("cosmetics", function(t)
			t.owned = table.clone(t.owned or {})
			for _, item in ipairs(require(C.Cosmetics).Items) do t.owned[item.id] = t.owned[item.id] or true end
			for _, x in ipairs(require(C.Body).ShortsColors) do t.owned["Shorts_" .. x.id] = true end
			for _, x in ipairs(require(C.Body).Tops) do t.owned["Top_" .. x.id] = true end
		end)
		fill("xmas", function(t)
			t.unlocks, t.off = table.clone(t.unlocks or {}), { SantaHat = true, BlizzardCrown = true, FrostScarf = true, BlizzardBoard = true }
			for _, item in ipairs(require(C.Seasonal).Items) do t.unlocks[item.id] = true end
			t.unlocks.Gingerbread, t.unlocks.FrostTitan = true, true
		end)
		fill("alter", function(t) t.highest, t.variants = 30, {} for _, v in ipairs(require(C.Alters).Variants) do t.variants[v.id] = true end end)
		fill("olympian", function(t) t.earned = true end)
		fill("items", function(t) for _, item in ipairs(require(C.Boosts).Items) do t[item.id] = 3 end end)
		for _, l in ipairs(require(C.Limiteds).List) do
			local n = "Limited_" .. l.key
			if player:GetAttribute(n) == nil then table.insert(tags, n) player:SetAttribute(n, 7) end
		end
		task.wait(1)
		local good, why = pcall(function()
			for _, size in ipairs({ false, Vector2.new(844, 390) }) do
				set("TestPhoneSize", if size then size else nil)
				task.wait(0.6)
				local w = must(ask(25, "itemsWindow"))
				for _, line in ipairs(w.bad) do b.fail((if size then "phone: " else "PC: ") .. line) end
				b.pass(w.good)
				b.note(string.format("%s: %d boxes, %d skins", if size then "phone" else "PC", w.boxes, w.skins))
			end
		end)
		set("TestPhoneSize", nil)
		local one = {}
		for _, aura in ipairs(require(C.Auras).List) do
			b.want(not one[aura.Icon], aura.name .. " and " .. tostring(one[aura.Icon]) .. " have the same picture")
			one[aura.Icon] = aura.name
		end
		for key, t in pairs(held) do PlayerData.SetTable(player, key, t) end
		for _, n in ipairs(tags) do player:SetAttribute(n, nil) end
		if not good then error(why, 0) end
		local back = require(game:GetService("ServerScriptService").Server.CosmeticService).RefundTops
		if b.want(back, "bought tank tops: no coins back") then
			local before, was = data().cosmetics or {}, data().coins
			local t = table.clone(before)
			t.owned, t.tops27 = table.clone(t.owned or {}), nil
			for id in pairs(t.owned) do if string.find(id, "^Top_") then t.owned[id] = nil end end
			t.owned.Top_TankRed, t.owned.Top_TankGold = true, true
			PlayerData.SetTable(player, "cosmetics", t)
			back(player)
			back(player) -- (a second join)
			local got2 = data().coins - was
			b.want(got2 >= 2500 and got2 < 3000, "a red (1,000) and a gold (1,500) top bought: " .. got2 .. " coins came back")
			b.want(data().cosmetics.tops27 == true, "the save has no flag: the coins would come again")
			PlayerData.SetTable(player, "cosmetics", before)
			PlayerData.AddCoins(player, -got2, "AdminCheck")
		end
]=]},
{[=[
	table.insert(B, { "icons", 20, true,]=], [=[
	table.insert(B, { "icons", 80, true,]=]},
{[=[
and x.Image ~= "" and x.AbsoluteSize.X > 60 then art = x end end]=], [=[
and x.Image ~= "" and x.AbsoluteSize.X > 60 or x:IsA("ViewportFrame") and x.Name == "Icon" and x:FindFirstChildWhichIsA("BasePart", true) then art = x end end]=]},
{[=[
	function do_.bag()
]=], [=[
	function do_.itemsWindow()
		local bad, good, boxes, skins = {}, 0, 0, 0
		for _, tab in ipairs({ "Items", "Auras" }) do
			UIBus.OpenInventory:Fire(tab)
			if not waitFor(4, function() local g = shown("Grid") return g and #g:GetChildren() > 0 end) then table.insert(bad, tab .. ": no cards") continue end
			task.wait(0.8)
			local seen, n, none, twice = {}, 0, {}, {}
			for _, card in ipairs((shown("Grid") :: Instance):GetChildren()) do
				if not card:IsA("GuiObject") then continue end
				n += 1
				local sign = nil
				for _, x in ipairs(card:GetDescendants()) do
					if x.Name ~= "Icon" or not x.Parent or x.Parent.Name ~= "Face" then continue end
					if x:IsA("ImageLabel") and x.Image ~= "" and x.AbsoluteSize.X > 60 then sign = x.Image elseif x:IsA("ViewportFrame") and x:FindFirstChildWhichIsA("BasePart", true) then sign = "live " .. card.Name end
				end
				if not sign then table.insert(none, card.Name) elseif seen[sign] then table.insert(twice, card.Name .. " = " .. seen[sign]) else good += 1 seen[sign] = card.Name end
			end
			if tab == "Items" then
				boxes = n
				if n > 32 then table.insert(bad, "the Bag has " .. n .. " boxes, 32 is the most") else good += 1 end
			end
			if #none > 0 then table.insert(bad, tab .. ": " .. #none .. " cards without a picture: " .. table.concat(none, ", ", 1, math.min(5, #none))) end
			if #twice > 0 then table.insert(bad, tab .. ": " .. #twice .. " cards share a picture: " .. table.concat(twice, ", ", 1, math.min(5, #twice))) end
		end
		UIBus.OpenInventory:Fire("Skins")
		local you = waitFor(4, function() return shown("SkinYou") end)
		if you then
			task.wait(0.5)
			local stage = (shown("SkinYou") :: any).Parent
			local low, high, pieces, blank = stage.AbsolutePosition, stage.AbsolutePosition + stage.AbsoluteSize, {}, 0
			for _, chip in ipairs(stage:GetDescendants()) do
				if chip.Name ~= "Chip" then continue end
				local a, z = chip.AbsolutePosition, chip.AbsolutePosition + chip.AbsoluteSize
				if chip.Image == "" or pieces[tostring(chip.ImageRectOffset)] then blank += 1 end
				pieces[tostring(chip.ImageRectOffset)] = true
				if a.X >= low.X - 1 and a.Y >= low.Y - 1 and z.X <= high.X + 1 and z.Y <= high.Y + 1 and chip.AbsoluteSize.X >= 40 then skins += 1 end
			end
			if blank > 0 then table.insert(bad, blank .. " skin squares without a picture of their own") end
			local Alters, all = require(ReplicatedStorage.Shared.Config.Alters), 0
			for _, v in ipairs(Alters.SkinList(require(ReplicatedStorage.Shared.ClientData).Get())) do if v then all += 1 end end
			for _, x in ipairs(Alters.List) do if x.textures then all += 1 end end
			if skins < all or all < 34 then table.insert(bad, "skins on the screen at once: " .. skins .. " of " .. all) else good += 1 end
		else table.insert(bad, "no page with all skins") end
		shut()
		return { bad = bad, good = good, boxes = boxes, skins = skins }
	end
	function do_.bag()
]=]},
{[=[
		UIBus.OpenInventory:Fire("Items")
		local find = shown
]=], [=[
		UIBus.OpenInventory:Fire("Skins") -- (27 Dec: the skins have their own page in the Items window)
		local find = shown
]=]},
{[=[
		local function first(): GuiObject?
			local grid, best = find("Grid"), nil
			for _, x in ipairs(if grid then grid:GetChildren() else {}) do
				if x:IsA("GuiObject") and x.Visible and (not best or x.Position.Y.Offset < best.Position.Y.Offset or (x.Position.Y.Offset == best.Position.Y.Offset and x.Position.X.Offset < best.Position.X.Offset)) then best = x end
			end
			return best
		end
]=], [=[
]=]},
{[=[
		if want(waitFor(4, function() return first() end), "the Items window shows no cards") then
			local card = first()
			if not any then
				want(card and find(key) and not says(card, "WEARING"), "with nothing on: an owned old skin is not in Items, or a card says WEARING")
				shut()
				return { fails = fails, passes = passes }
			end
			if want(card and card.Name == key, "the first card in Items is " .. tostring(card and card.Name) .. " | want the skin you wear") then
				-- (the window may still be sliding in, and is drawn again when the skin's pictures come)
				want(waitFor(3, function() return says(find(key), "WEARING") end), "its card does not say WEARING")
				want(waitFor(5, function()
					local mine = find(key)
					for _, x in ipairs(if mine then drawn(mine) else {}) do if x.Name == "Icon" and x.IsLoaded then return true end end
					return false
				end), "its card has no picture")
				want(says(find("Picked"), "Take off"), "no Take off button beside it")
			end
		end
]=], [=[
		if want(waitFor(4, function() return find("SkinYou") and find(key) end), "the SKINS page does not show it") then
			if not any then
				want(waitFor(3, function() return says(find("SkinYou"), "Tap a skin!") end) and not says(find("SkinYou"), "Take off"), "with nothing on: the page says you wear a skin")
				shut()
				return { fails = fails, passes = passes }
			end
			-- (the page may still be sliding in, and is drawn again when the skin's pictures come)
			want(waitFor(3, function() return says(find("SkinYou"), "Take off") end), "no Take off button under you")
			want((find(key) :: Instance):FindFirstChild("Ring", true), "the skin you wear has no gold ring")
			want(waitFor(5, function() local chip = (find(key) :: Instance):FindFirstChild("Chip", true) return chip and chip.Image ~= "" and chip.IsLoaded end), "its square has no picture")
		end
]=]},
{[=[
		local mine = find(key)
		want(mine and not says(mine, "WEARING") and says(find("Picked"), "Wear"), "after Take off the window does not offer Wear")
]=], [=[
		want(waitFor(3, function() return says(find("SkinYou"), "Tap a skin!") end), "after Take off the page still says you wear it")
]=]},
{[=[
waitFor(4, function() task.wait(0.6) local now = lookOf()]=], [=[
waitFor(12, function() task.wait(1.6) local now = lookOf()]=]},
{[=[
			for _, card in ipairs((shown("Grid") :: Instance):GetChildren()) do
				if not card:IsA("GuiObject") then continue end
				n += 1]=], [=[
			local grid, live = shown("Grid") :: any, {} -- (28 Dec: a 3D piece is there only while its card is on the screen)
			for y = 0, grid.AbsoluteCanvasSize.Y, math.max(60, grid.AbsoluteSize.Y * 0.5) do
				grid.CanvasPosition = Vector2.new(0, y)
				task.wait(0.1)
				for _, v in ipairs(grid:GetDescendants()) do
					if v.Name == "Icon" and v:IsA("ViewportFrame") and v:FindFirstChildWhichIsA("BasePart", true) then
						while v.Parent ~= grid do v = v.Parent :: any end
						live[v.Name] = true
					end
				end
			end
			for _, card in ipairs(grid:GetChildren()) do
				if not card:IsA("GuiObject") then continue end
				n += 1]=]},
{[=[
				if not sign then table.insert(none, card.Name) elseif]=], [=[
				if live[card.Name] then sign = "live " .. card.Name end
				if not sign then table.insert(none, card.Name) elseif]=]},
{[=[
		else table.insert(bad, "no page with all skins") end
		shut()
]=], [=[
		else table.insert(bad, "no page with all skins") end
		-- (28 Dec, owner: "most players will be playing on low end devices with like 1gb of ram free") nothing of the window may stay when it is shut
		local gui = game:GetService("Players").LocalPlayer.PlayerGui.Inventory
		local open = #gui:GetDescendants()
		shut()
		waitFor(3, function() return #gui:GetDescendants() < 100 end)
		local left = #gui:GetDescendants()
		if left >= 100 then table.insert(bad, "shut, the Items window still keeps " .. left .. " GUI things (at most 100)") else good += 1 end
		if open > 1500 then table.insert(bad, "open, the Items window has " .. open .. " GUI things (at most 1500)") else good += 1 end
]=]},
{[=[
	function do_.copies(): number]=], [=[
	function do_.gift(text: string): boolean -- (28 Dec: the one line for a gift at the join)
		local band = game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("Notifications", 5)
		local label = band and band:FindFirstChild("Text", true)
		return waitFor(12, function() return label ~= nil and label.Parent.Visible and string.find(label.Text, text, 1, true) ~= nil end) == true
	end
	function do_.copies(): number]=]},
{[=[
			b.want(data().cosmetics.tops27 == true, "the save has no flag: the coins would come again")]=], [=[
			b.want(data().cosmetics.tops27 == true, "the save has no flag: the coins would come again")
			b.want(must(ask(20, "gift", "coins back!")), "the coins came back without a word: no line on the screen")]=]},
{[=[
		return waitFor(12, function() return label ~= nil and label.Parent.Visible and string.find(label.Text, text, 1, true) ~= nil end) == true]=], [=[
		return waitFor(30, function() return label ~= nil and label.Parent.Visible and string.find(string.lower(label.Text), text, 1, true) ~= nil end) == true -- (the next-step pointer goes first)]=]},
{[=[
must(ask(20, "gift", "coins back!"))]=], [=[
must(ask(35, "gift", "coins back!"))]=]},
{[=[
		local band = game:GetService("Players").LocalPlayer.PlayerGui:WaitForChild("Notifications", 5)
		local label = band and band:FindFirstChild("Text", true)
		return waitFor(30, function() return label ~= nil and label.Parent.Visible]=], [=[
		return waitFor(30, function()
			local band = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Notifications") -- (made when the first line comes)
			local label = band and band:FindFirstChild("Text", true)
			return label ~= nil and label.Parent.Visible]=]},
{[=[
string.find(string.lower(label.Text), text, 1, true) ~= nil end) == true -- (the next-step pointer goes first)]=], [=[
string.find(string.lower(label.Text), text, 1, true) ~= nil -- (the next-step pointer goes first)
		end) == true]=]},
})
patch("AlterLookClient", {
{[=[
	for _, def in ipairs(look.pieces or {}) do
]=], [=[
	local dressed = require(game:GetService("ReplicatedStorage").Shared.VFX.BodySkin).For(other:GetAttribute("Alter"), true) ~= nil
	for _, def in ipairs(look.pieces or {}) do
		if def.core and dressed then continue end -- (27 Dec: the skins leave the dark top on, a lamp on the chest poked through it)
]=]},
})
patch("Shop", {
{[=[
if not name or not BodySkin.For(name) then return end]=], [=[
if not name or not BodySkin.For(name, true) then return end]=]},
{[=[
			local skin = BodySkin.For(name)
]=], [=[
			local skin = BodySkin.For(name, true)
]=]},
{[=[
	if not name or not BodySkin.For(name, true) then return end
	local Glow = require(script.Parent.Parent.Glow)]=], [=[
	-- (28 Dec) until you stand there in it: the skin's own square, never another item's picture (Inferno showed the Pumped tub)
	local sheet = require(Shared.Config.IconArt).Skins
	local cell = variant and sheet.at[variant.id]
	if cell and sheet.image ~= "" then
		badge.Visible = false
		badge = require(script.Parent.Parent.Glow).New("ImageLabel", { Name = "Chip", Image = sheet.image, ImageRectOffset = Vector2.new(cell[1] * 128, cell[2] * 128), ImageRectSize = Vector2.new(128, 128), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(box * 0.62, box * 0.62), ZIndex = badge.ZIndex }, parent)
	end
	if not name or not BodySkin.For(name, true) then return end
	local Glow = require(script.Parent.Parent.Glow)]=]},
})
patch("IconArt", {
{[=[
-- a picture's older name -> the real object that takes its place
]=], [=[
-- (27 Dec, owner "Yes, build it") one picture style for all gear, every colour and level its own (items_one_style/build, 42 plain objects)
for name, id in pairs({ bag_Black = "rbxassetid://129523211657386", bag_Gold = "rbxassetid://108617413697772", bag_Red = "rbxassetid://123854066950040", band_Blue = "rbxassetid://123279001075795", band_Gold = "rbxassetid://127496100424575", band_Green = "rbxassetid://106103904450690", band_Red = "rbxassetid://86735399198442", band_White = "rbxassetid://98845306484859", belt_Basic = "rbxassetid://137805806361792", belt_Black = "rbxassetid://94839519410574", belt_Brown = "rbxassetid://86634558471151", belt_Champion = "rbxassetid://78415420765325", belt_Diamond = "rbxassetid://107069767633013", belt_Elite = "rbxassetid://89197452393914", belt_Pro = "rbxassetid://120976431040487", belt_Red = "rbxassetid://127055809823177", belt_Star = "rbxassetid://128051382516395", blizzard_Board = "rbxassetid://104644643954282", blizzard_Crown = "rbxassetid://98025327237517", deck_Coral = "rbxassetid://94264882028848", deck_Mint = "rbxassetid://96184118758967", deck_Ocean = "rbxassetid://97853618815762", deck_Stripe = "rbxassetid://135066625072706", deck_Sunny = "rbxassetid://78375766461188", shaker_Black = "rbxassetid://132184786083641", shaker_Gold = "rbxassetid://134027216089187", shaker_Pink = "rbxassetid://130687306828400", shaker_Teal = "rbxassetid://127290183482844", shaker_White = "rbxassetid://140325729007455", wheels_Fast = "rbxassetid://118366829645902", wheels_Faster = "rbxassetid://109550391054595", wheels_Fastest = "rbxassetid://125440677982382", wraps_Basic = "rbxassetid://84149016407212", wraps_Black = "rbxassetid://138506135564266", wraps_Champion = "rbxassetid://112732368592956", wraps_Diamond = "rbxassetid://88233889854287", wraps_Elite = "rbxassetid://139491878819290", wraps_Pro = "rbxassetid://109531797558194", wraps_Red = "rbxassetid://72937785394751", wraps_Ruby = "rbxassetid://121669423270236", wraps_Star = "rbxassetid://115146893615064", wraps_Yellow = "rbxassetid://121656300793075", }) do IconArt.Real[name] = id end
-- every skin a small piece of its material, cut out of one sheet (8 across, 128 each): id of the skin = { column, row }
IconArt.Skins = { image = "rbxassetid://81408587512673", at = { Inferno = { 0, 0 }, Frostbite = { 1, 0 }, Zombie = { 2, 0 }, BlackMarble = { 3, 0 }, Patina = { 4, 0 }, RoseGold = { 5, 0 }, Olympian = { 6, 0 }, Gingerbread = { 7, 0 }, FrostTitan = { 0, 1 }, Clay = { 1, 1 }, Sandstone = { 2, 1 }, Granite = { 3, 1 }, Marble = { 4, 1 }, Obsidian = { 5, 1 }, Bronze = { 6, 1 }, Iron = { 7, 1 }, Steel = { 0, 2 }, Chrome = { 1, 2 }, Gold = { 2, 2 }, Jade = { 3, 2 }, Ruby = { 4, 2 }, Sapphire = { 5, 2 }, Amethyst = { 6, 2 }, Diamond = { 7, 2 }, FrostSkin = { 0, 3 }, StormSkin = { 1, 3 }, Lava = { 2, 3 }, ToxicSkin = { 3, 3 }, Plasma = { 4, 3 }, Pumped = { 5, 3 }, Shredded = { 6, 3 }, Tanned = { 7, 3 }, Vascular = { 0, 4 }, Peak = { 1, 4 } } }
-- a picture's older name -> the real object that takes its place
]=]},
{[=[
IconArt.Thing = { Shake = "f_Shake",]=], [=[
IconArt.Thing = { ["cos:BagBlack"] = "bag_Black", ["cos:BagGold"] = "bag_Gold", ["cos:BagRed"] = "bag_Red", ["cos:BandBlue"] = "band_Blue", ["cos:BandGold"] = "band_Gold", ["cos:BandGreen"] = "band_Green", ["cos:BandRed"] = "band_Red", ["cos:BandWhite"] = "band_White", ["gear:Belt:Basic"] = "belt_Basic", ["cos:BeltBlack"] = "belt_Black", ["cos:BeltBrown"] = "belt_Brown", ["gear:Belt:Champion"] = "belt_Champion", ["gear:Belt:Diamond"] = "belt_Diamond", ["gear:Belt:Elite"] = "belt_Elite", ["gear:Belt:Pro"] = "belt_Pro", ["cos:BeltRed"] = "belt_Red", ["cos:Belt_Star"] = "belt_Star", ["seasonal:BlizzardBoard"] = "blizzard_Board", ["seasonal:BlizzardCrown"] = "blizzard_Crown", ["cos:DeckCoral"] = "deck_Coral", ["cos:DeckMint"] = "deck_Mint", ["cos:DeckOcean"] = "deck_Ocean", ["cos:DeckStripe"] = "deck_Stripe", ["cos:DeckSunny"] = "deck_Sunny", ["cos:ShakerBlack"] = "shaker_Black", ["cos:ShakerGold"] = "shaker_Gold", ["cos:ShakerPink"] = "shaker_Pink", ["cos:ShakerTeal"] = "shaker_Teal", ["cos:ShakerWhite"] = "shaker_White", ["cos:WheelsFast"] = "wheels_Fast", ["cos:WheelsFaster"] = "wheels_Faster", ["cos:WheelsFastest"] = "wheels_Fastest", ["gear:Wraps:Basic"] = "wraps_Basic", ["cos:WrapsBlack"] = "wraps_Black", ["gear:Wraps:Champion"] = "wraps_Champion", ["gear:Wraps:Diamond"] = "wraps_Diamond", ["gear:Wraps:Elite"] = "wraps_Elite", ["gear:Wraps:Pro"] = "wraps_Pro", ["cos:WrapsRed"] = "wraps_Red", ["cos:Wraps_Ruby"] = "wraps_Ruby", ["cos:Wraps_Star"] = "wraps_Star", ["cos:WrapsYellow"] = "wraps_Yellow",
	Shake = "f_Shake",]=]},
})
patch("Auras", {
{[=[
Icon = "rbxassetid://115970929548218" },]=], [=[
Icon = "rbxassetid://135589645525373" },]=]},
{[=[
Icon = "rbxassetid://96786298540401" },]=], [=[
Icon = "rbxassetid://120640635204340" },]=]},
{[=[
for id, asset in pairs(Auras.Portraits) do
]=], [=[
-- (27 Dec, owner "Yes, build it") each aura its own shape of light, the same picture in every window (items_one_style/build)
Auras.Portraits = { AbsoluteZero = 135589645525373, AlterElements = 91893774346725, AlterGem = 122309474076340, AlterHuman = 121516738919197, AlterLegend = 135445061822370, AlterMetal = 89565484708436, AlterStone = 100032772472974, BlizzardAura = 135452187378416, BloodMoon = 77874724136371, CandyCaneAura = 79179555526729, Ember = 87943748988171, FairyLightsAura = 88994819218605, Frost = 131873943867851, Galaxy = 93219908460476, Golden = 96288992907181, Inferno = 115090935563325, Neon = 116538227603852, NorthStar = 98174324515887, Royal = 98044220968635, Shadow = 129634070213667, StarDiamond = 130790477575999, StarGold = 116386834626335, StarSilver = 105877948586258, Storm = 99510900113208, Titan = 112684488413514, Toxic = 74661973532503, Void = 92897521515948, Whiteout = 120640635204340 }
for id, asset in pairs(Auras.Portraits) do
]=]},
})
patch("NorthStarArt", {
{[=[
-- (27 Dec) North Star is light only: its dragon pictures (71989822316056, tile 121062051191196) are out; the picture of the Golden aura stands in until the owner says yes to a new picture
]=], [=[
-- (27 Dec) North Star is light only: its dragon pictures (71989822316056, tile 121062051191196) are out; its own shape of light, as in Config.Auras
]=]},
{[=[
aura = id(90239115477470), tile = id(90239115477470)]=], [=[
aura = id(98174324515887), tile = id(98174324515887)]=]},
{[=[
auraId = if on then 90239115477470 else nil]=], [=[
auraId = if on then 98174324515887 else nil]=]},
})
patch("Limiteds", {
{[=[
		art = "rbxassetid://115970929548218", Icon = "rbxassetid://115970929548218", rarity]=], [=[
		art = "rbxassetid://135589645525373", Icon = "rbxassetid://135589645525373", rarity]=]},
{[=[
hero = 115970929548218,]=], [=[
hero = 135589645525373,]=]},
{[=[
art = "rbxassetid://96786298540401", Icon = "rbxassetid://96786298540401"]=], [=[
art = "rbxassetid://120640635204340", Icon = "rbxassetid://120640635204340"]=]},
{[=[
drop = "AbsoluteZero", art = "rbxassetid://115970929548218", Icon = "rbxassetid://115970929548218"]=], [=[
drop = "AbsoluteZero", art = "rbxassetid://135589645525373", Icon = "rbxassetid://135589645525373"]=]},
})
patch("StoreClient", {
{[=[
local AURA_CARD = { Inferno = "rbxassetid://122851464439927", BloodMoon = "rbxassetid://95395430910260", Void = "rbxassetid://122517848509733",
	Neon = "rbxassetid://101587918420739", Galaxy = "rbxassetid://137420632449963", Royal = "rbxassetid://87293738535628", NorthStar = (require(game.ReplicatedStorage.Shared.Config.NorthStarArt).aura or "rbxassetid://78949783980427") }
]=], [=[
-- (27 Dec, owner "Yes, build it") the aura's own shape of light, the same picture as in ITEMS > AURAS
local AURA_CARD = {}
for _, id in ipairs({ "NorthStar", "Inferno", "BloodMoon", "Void", "Neon", "Galaxy", "Royal" }) do AURA_CARD[id] = "rbxassetid://" .. Auras.Portraits[id] end
]=]},
{[=[
	local ANIME = { NorthStar = require(game.ReplicatedStorage.Shared.Config.NorthStarArt).auraId or 78949783980427, Inferno = 122851464439927, BloodMoon = 95395430910260, Void = 122517848509733,
		Neon = 101587918420739, Galaxy = 137420632449963, Royal = 87293738535628 } -- (9 Dec r2: = AURA_CARD)
]=], [=[
	local ANIME = {} -- (27 Dec: = AURA_CARD)
	for _, id in ipairs({ "NorthStar", "Inferno", "BloodMoon", "Void", "Neon", "Galaxy", "Royal" }) do ANIME[id] = Auras.Portraits[id] end
]=]},
{[=[
	local ANIME9G = { NorthStar = require(game.ReplicatedStorage.Shared.Config.NorthStarArt).auraId or 78949783980427, Inferno = 122851464439927, BloodMoon = 95395430910260, Void = 122517848509733,
		Neon = 101587918420739, Galaxy = 137420632449963, Royal = 87293738535628 } -- (9 Dec: real renders)
]=], [=[
	local ANIME9G = {} -- (27 Dec: = AURA_CARD)
	for _, id in ipairs({ "NorthStar", "Inferno", "BloodMoon", "Void", "Neon", "Galaxy", "Royal" }) do ANIME9G[id] = Auras.Portraits[id] end
]=]},
})
patch("SkinReady", {
{[=[
-- what a body wears on this screen:]=], [=[
-- nobody needs it now: its piece goes and its pictures may leave the memory (28 Dec, a phone tries skins on one after the other)
function SkinReady.LetGo(name: string)
	lastLook[name] = -math.huge
end

-- what a body wears on this screen:]=]},
})
patch("SkinAheadClient", {
{[=[
	for i = #Alters.Variants, 1, -1 do
]=], [=[
	if LowEnd.IsLowEnd() or LowEnd.IsPhone() then return list end -- (28 Dec, owner: most players have a phone with about 1 GB free: only the one you wear)
	for i = #Alters.Variants, 1, -1 do
]=]},
{[=[
local MOST, MOST_PHONE = 6, 2
]=], [=[
local MOST = 6
]=]},
{[=[
#list < (if LowEnd.IsLowEnd() then MOST_PHONE else MOST) then]=], [=[
#list < MOST then]=]},
{[=[
A phone holds the worn one and one more, a PC six:]=], [=[
A phone holds only the worn one, a PC six:]=]},
})
patch("GlowStore", {
{[=[
				px, py, box = cx, cy, size
				Glow.Image(inside]=], [=[
				if tag and entry.isAura then cx, cy, size = cx + 2, cy + size * 0.13, size * 0.8 end -- (28 Dec: the light stands under its sticker, not behind it)
				px, py, box = cx, cy, size
				Glow.Image(inside]=]},
})
end
local PART2 = function()
patch("Alters", {
{[=[
function Alters.SkinName(n: number): string?
	local alter = Alters.Get(n)
]=], [=[
-- (28 Dec, owner: "only the robux paid and limited and exclusive skins") the 25 old looks of Alters.List are never worn, shown or
-- loaded. The saves keep them (data.alter: highest, bought, equipped) and the gains still count `highest`. true = they are back
Alters.OldSkins = false
function Alters.SkinName(n: number): string?
	if not Alters.OldSkins then return nil end
	local alter = Alters.Get(n)
]=]},
})
patch("PlayerData", {
{[=[
	if n < 0 or not Alters.OwnsSkin(data, n) then return false end
	data.alter = alterWith(data, { highest = state.highest or 0, equipped = n }]=], [=[
	if n < 0 or n > 0 and not Alters.OldSkins or not Alters.OwnsSkin(data, n) then return false end
	data.alter = alterWith(data, { highest = state.highest or 0, equipped = n }]=]},
{[=[
else alterWith(data, { equipped = 0 }, { "variant" })]=], [=[
else alterWith(data, if Alters.OldSkins then { equipped = 0 } else {}, { "variant" }) -- (28 Dec: an old look under it is never worn, so it stays in the save)]=]},
})
patch("SkinAheadClient", {
{[=[
	for n = #Alters.List, 1, -1 do
		if Alters.OwnsSkin(data, n) then add(Alters.SkinName(n)) end
	end
]=], [=[
]=]},
})
patch("Preload", {
{[=[
			if alter.textures then for _, map]=], [=[
			if Alters.OldSkins and alter.textures then for _, map]=]},
{[=[
		for n = 1, 30 do
			local theme = AlterThemes.Get(n)
]=], [=[
		for n = 1, 30 do
			if n ~= require(Config.HallOfFame).RequiredAlter then continue end -- (28 Dec: the pictures of the other old looks are never shown)
			local theme = AlterThemes.Get(n)
]=]},
})
patch("MuscleRig", {
{[=[
		if alter.textures and (not wanted or wanted[index]) then addSet(alter.textures) end]=], [=[
		if Alters.OldSkins and alter.textures and (not wanted or wanted[index]) then addSet(alter.textures) end]=]},
})
patch("Progression", {
{[=[
		for n = 1, math.min(last, 25) do]=], [=[
		for n = 1, if Alters.OldSkins then math.min(last, 25) else 0 do -- (28 Dec, owner: "only the robux paid and limited and exclusive skins")]=]},
})
patch("ProfileService", {
{[=[
	local skinTotal, skins = Alters.LastAvailable(data), 0
]=], [=[
	local skinTotal, skins = 0, 0
	for _, variant in ipairs(Alters.SkinList(data)) do
		skinTotal += 1
		if Alters.OwnsVariant(data, variant.id) then skins += 1 end
	end
]=], [=[
	-- the badges: BETA TESTER]=]},
})
patch("Guides", {
{[=[
	{ key = "Inventory/Alters", silent = true, need = { alter = 1 }, when = "Growth Spurt 7", tease = "New skins unlock as you grow. Reach Growth Spurt 7!" },
]=], [=[
]=]},
})
patch("StoreClient", {
{[=[
"A new look for your " .. base.name .. " body."]=], [=[
"A new look for your body."]=]},
})
patch("PumpShopClient", {
{[=[
local altersPanel = AltersPanel.Build(modal.body, { mode = "shop", columns = 3, onClose = function() modal.close() end })]=], [=[
local altersPanel = if Alters.OldSkins then AltersPanel.Build(modal.body, { mode = "shop", columns = 3, onClose = function() modal.close() end })
	else { frame = New("Frame", { Name = "Alters", Visible = false, Parent = modal.body }), refresh = function() end, selectNext = function() end } -- (28 Dec: the old looks are gone, their 26 hidden tiles too)]=]},
})
patch("InventoryClient", {
{[=[
-- (a Body Alter's skin, the old kind that came with growing]=], [=[
]=], [=[
local function itemsEntries(data)
]=]},
{[=[
	local wornAlter = if wornSkin then 0 else tonumber(Alters.State(data).equipped) or 0
	if wornSkin]=], [=[
	if wornSkin]=]},
{[=[
	if wornAlter > 0 and Alters.SkinName(wornAlter) then table.insert(list, alterEntry(wornAlter, true)) end
]=], [=[
]=]},
{[=[
	for n, alter in ipairs(Alters.List) do
		if n ~= wornAlter and alter.textures and Alters.OwnsSkin(data, n) then table.insert(list, alterEntry(n, false)) end
	end
]=], [=[
]=]},
{[=[
local HOW = { Store = "In the Shop" }
]=], [=[
local SEASON = { Halloween = "HALLOWEEN", Christmas = "CHRISTMAS" }
local function skinsEntries(data) -- (28 Dec, owner: "only the robux paid and limited and exclusive skins")
	local worn = Alters.WornVariant(data)
	local mine, other = {}, {}
	for _, v in ipairs(Alters.SkinList(data)) do
		local own = Alters.OwnsVariant(data, v.id)
		local e = skinEntry(v, v == worn)
		e.look, e.perk, e.mean = "Alter_" .. v.id, v.bonus or "Looks only", rgb(v.plain)
		e.gives, e.exclusive, e.robux = Alters.SkinPerks[v.id] or {}, v.exclusive or v.unlock == "Olympian", if v.event or v.unlock then nil else v.robux
		e.how = SEASON[v.event or ""] or (if v.unlock == "Xmas" then SEASON.Christmas elseif v.unlock == "Olympian" then "TOP 3" else "SHOP")
		if not own then
			e.dim = true
			e.main = if Alters.VariantOnSale(v) then { text = "Go to Shop", style = "Green", fn = function()
				modal.close()
				UIBus.OpenShop:Fire("Skins", v.product)
			end } else { text = if v.unlock then v.how else "Not on sale", style = "Disabled" }
		end
		table.insert(if own then mine else other, e)
	end
	table.move(other, 1, #other, #mine + 1, mine)
	return mine
end
]=], [=[
local drawnElsewhere =]=]},
{[=[
v.bonus or "Looks only", rgb(v.plain)]=], [=[
string.gsub(v.bonus or "Looks only", " · ", ", "), rgb(v.plain)]=]},
})
patch("Items", {
{[=[
	local function lookNow(character): string
]=], [=[
	-- (a skin is on when a piece of the arm says so: the arm's shape and your attribute change seconds earlier)
	local function wears(of: Instance?): string
		local arm = of and of:FindFirstChild("RightLowerArm", true)
		for _, d in ipairs(if arm then arm:GetDescendants() else {}) do
			if d:GetAttribute("Skin") then return d:GetAttribute("Skin") end
		end
		return ""
	end
	local function landed(character): boolean
		local want = player:GetAttribute("Alter")
		return wears(character) == (if type(want) == "string" then want else "")
	end
	local function lookNow(character): string
		local arm = character:FindFirstChild("RightLowerArm")
		local names = {}
		for _, d in ipairs(if arm then arm:GetDescendants() else {}) do table.insert(names, d.Name) end
		return wears(character) .. tostring(character:GetAttribute("SkinDrawn")) .. #character:GetDescendants() .. table.concat(names, ",")
	end
]=], [=[
	local function you(face)
]=]},
{[=[
					if sig ~= last then
						if last then]=], [=[
					if sig ~= last and (last == nil or landed(character)) then -- (until the skin is on, the picture before it stays: always a whole you)
						if last then]=]},
{[=[
os.clock() - since > 0.5 and os.clock() - tapped < 25
]=], [=[
os.clock() - since > 0.5
]=]},
{[=[
M.Text(face, "Loading", 24, 12, 164, 276, C.White, nil, { Name = "Loading", Visible = false })
]=], [=[
M.Text(face, "Loading", 20, 12, 10, 276, C.White, nil, { Name = "Loading", Visible = false }) -- (its own place, above you: never over the name)
]=]},
{[=[
		local ring, buttons = New("Frame", { Name = "Ring", ZIndex = 1,]=], [=[
		local ring, buttons = New("Frame", { Name = "Chosen", ZIndex = 8, Size = UDim2.fromScale(1, 1) }), {}
		New("UICorner", { CornerRadius = UDim.new(0, 10) }, ring)
		New("UIStroke", { Thickness = 3, Color = Color3.fromHex("#FFD257"), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, ring)
]=], [=[
		local function paint()
]=]},
{[=[
		local function square(i, e)
]=], [=[
		local GIVES = { { "exp", "star_blue" }, { "coins", "coins" }, { "autoRep", "bolt" } }
		local function square(i, e) -- (its material, its name, how you get it, what it gives)
			local x, y = 327 + (i - 1) % 3 * 169, 66 + (i - 1) // 3 * 105
			local card = M.Card(stage, e.key, x, y, 163, 97, M.Of("Bars"), nil, function()
				M.Sound(api, "Select")
				picked.Skins, trial = e.key, e.key
				paint()
			end, { calm = true, at = { 36, 40 } })
			buttons[e.key] = card
			if e == now and not fresh then ring.Parent = card end
			local cell = IconArt.Skins.at[string.sub(e.look, 7)]
			local ready = cell ~= nil and IconArt.Skins.image ~= ""
			local chip = New("ImageLabel", { Name = "Chip", Image = if ready then IconArt.Skins.image else "", ImageRectOffset = if cell then Vector2.new(cell[1] * 128, cell[2] * 128) else Vector2.zero, ImageRectSize = Vector2.new(128, 128),
				ImageColor3 = if e.dim then Color3.fromRGB(165, 168, 178) else Color3.new(1, 1, 1), BackgroundTransparency = 0, BackgroundColor3 = e.mean or Color3.new(1, 1, 1),
				Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(54, 54), ZIndex = 2 }, card)
			New("UICorner", { CornerRadius = UDim.new(0, 9) }, chip)
			if ready then table.insert(chips, chip) end
			if e.dim then M.Icon(card, "lock", 24, 24, 22, { Name = "Lock", ZIndex = 5 }) elseif e.equipped then M.Icon(card, "check", 40, 38, 26, { Name = "Check", ZIndex = 5 }) end
			local top = if e.exclusive then 24 else 14
			M.Text(card, e.name, 17, 68, top, 90, nil, Enum.TextXAlignment.Left, { Name = "Title" })
			if e.robux then require(script.Parent.Parent.Pieces).Icon("robux", C.Coin, { Name = "Robux", Position = UDim2.fromOffset(68, top + 22), Size = UDim2.fromOffset(16, 16), ZIndex = 3, Parent = card }):SetAttribute("KeepColor", true) end
			M.Text(card, if e.robux then tostring(e.robux) else e.how, 15, if e.robux then 88 else 68, top + 21, if e.robux then 70 else 90, C.Coin, Enum.TextXAlignment.Left, { Name = "How" })
			if e.exclusive then
				local tag = New("Frame", { Name = "Exclusive", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -5, 0, 4), Size = UDim2.fromOffset(84, 18), ZIndex = 3 }, card)
				M.Plate(tag, "red", 18)
				M.Text(tag, "Exclusive", 12, 0, 2, 84, C.White, nil, { ZIndex = 5 })
			end
			local at = 8
			for _, g in ipairs(GIVES) do
				local much = e.gives and e.gives[g[1]]
				if much then
					M.Icon(card, IconArt.Small(g[2]), at, 70, 18)
					M.Text(card, "+" .. math.floor(much * 100 + 0.5) .. "%", 14, at + 19, 72, 32, nil, Enum.TextXAlignment.Left)
					at += 51
				end
			end
			if at == 8 then M.Text(card, "Looks only", 14, 10, 72, 140, C.Quiet, Enum.TextXAlignment.Left) end
		end
]=], [=[
		task.spawn(function()
			task.wait()
			for i, e in ipairs(entries) do
]=]},
{[=[
				if i % 9 == 1 then task.wait() end
]=], [=[
				if i % 3 == 1 then task.wait() end
]=]},
{[=[
			grid:GetPropertyChangedSignal("CanvasPosition"):Connect(sight)
]=], [=[
			grid:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				at = grid.CanvasPosition -- (drawn again, the page stays where you scrolled it)
				sight()
			end)
]=]},
{[=[
			if now then table.insert(out, note(now, 1)) if]=], [=[
			if now then table.insert(out, (string.gsub(note(now, 1), "^On for .+", "On for"))) if]=]},
{[=[
			elseif line ~= "" and not now.chip2 then M.Text(face, line, 17, 16, 218, 244, C.Coin) end
]=], [=[
			elseif line ~= "" and not now.chip2 then
				local clock = M.Text(face, line, 17, 16, 218, 244, C.Coin)
				if string.sub(line, 1, 6) == "On for" then -- (only the clock runs; the page is not made again every second)
					task.spawn(function()
						while task.wait(1) and clock:IsDescendantOf(game) do
							for _, e in ipairs(list()) do if e.key == now.key then clock.Text = note(e, #f) end end
						end
					end)
				end
			end
]=]},
{[=[
Size = UDim2.fromOffset(54, 54), ZIndex = 2 }, card)]=], [=[
Size = UDim2.fromOffset(54, 54) }, card)]=]},
{[=[
{ Name = "Chosen", ZIndex = 8, Size]=], [=[
{ Name = "Chosen", ZIndex = 1000000, Size]=]},
{[=[
M.Icon(card, "lock", 24, 24, 22, { Name = "Lock", ZIndex = 5 })]=], [=[
M.Icon(card, "lock", 22, 22, 26, { Name = "Lock" })]=]},
{[=[
M.Icon(card, "check", 40, 38, 26, { Name = "Check", ZIndex = 5 })]=], [=[
M.Icon(card, "check", 40, 38, 26, { Name = "Check" })]=]},
{[=[
M.Text(card, e.name, 17, 68, top, 90,]=], [=[
M.Text(card, e.name, 16, 67, top, 93,]=]},
{[=[
Size = UDim2.fromOffset(84, 18), ZIndex = 3 }, card)]=], [=[
Size = UDim2.fromOffset(84, 18) }, card)]=]},
{[=[
M.Text(tag, "Exclusive", 12, 0, 2, 84, C.White, nil, { ZIndex = 5 })]=], [=[
M.Text(tag, "Exclusive", 12, 0, 1, 84, C.White)]=]},
{[=[
Size = UDim2.fromOffset(16, 16), ZIndex = 3, Parent = card }):SetAttribute("KeepColor", true) end]=], [=[
Size = UDim2.fromOffset(16, 16), ZIndex = 999999, Parent = card }):SetAttribute("KeepColor", true) end]=]},
{[=[
M.Text(face, "Loading", 20, 12, 10, 276, C.White, nil, { Name = "Loading", Visible = false }) -- (its own place, above you: never over the name)]=], [=[
M.Text(face, "Loading", 17, 12, 8, 100, C.White, Enum.TextXAlignment.Left, { Name = "Loading", Visible = false }) -- (its own place, the free corner beside your head: never over you or the name)]=]},
{[=[
				tried, before, trial = nil, nil, nil
				now.main.fn()
]=], [=[
				if now.dim then Items.StopTry() else tried, before, trial = nil, nil, nil end -- (Go to Shop: a skin that is not yours comes off again)
				now.main.fn()
]=]},
{[=[
			local x, y = 327 + (i - 1) % 3 * 169, 66 + (i - 1) // 3 * 105
			local card = M.Card(stage, e.key, x, y, 163, 97,]=], [=[
			local row = (i - 1) // 3 -- (Zombie is only here if it is yours: the last row fills the width, no empty place)
			local n = math.min(3, #entries - row * 3)
			local w = (501 - (n - 1) * 6) / n
			local x, y = 327 + (i - 1) % 3 * (w + 6), 66 + row * 105
			local card = M.Card(stage, e.key, x, y, w, 97,]=]},
{[=[
M.Text(card, if e.robux then tostring(e.robux) else e.how, 15, if e.robux then 88 else 68, top + 21, if e.robux then 70 else 90, C.Coin,]=], [=[
M.Text(card, if e.robux and e.dim then tostring(e.robux) elseif e.robux then "Yours" else e.how, 15, if e.robux and e.dim then 88 else 68, top + 21, if e.robux and e.dim then 70 else 90, C.Coin,]=]},
{[=[
			if e.robux then require(script.Parent.Parent.Pieces).Icon(]=], [=[
			if e.robux and e.dim then require(script.Parent.Parent.Pieces).Icon(]=]},
{[=[
Position = UDim2.new(1, -5, 0, 4), Size = UDim2.fromOffset(84, 18) }, card)
				M.Plate(tag, "red", 18)
				M.Text(tag, "Exclusive", 12, 0, 1, 84, C.White)]=], [=[
Position = UDim2.new(1, -5, 0, 3), Size = UDim2.fromOffset(88, 21) }, card)
				M.Plate(tag, "red", 21)
				M.Text(tag, "Exclusive", 14, 0, 1, 88, C.White)]=]},
{[=[
local top = if e.exclusive then 24 else 14]=], [=[
local top = if e.exclusive then 26 else 14]=]},
})
patch("GymArcCheck", {
{[=[
			for _, v in ipairs(Alters.SkinList(require(ReplicatedStorage.Shared.ClientData).Get())) do if v then all += 1 end end
			for _, x in ipairs(Alters.List) do if x.textures then all += 1 end end
			if skins < all or all < 34 then]=], [=[
			-- (28 Dec, owner: "there is suppose to be only the robux paid and limited and exclusive skins") the 9 real ones, none of the 25 old looks
			local real = {}
			for _, v in ipairs(Alters.Variants) do real["skin:" .. v.id] = true all += 1 end
			local cards, strange = {}, {}
			for _, x in ipairs(stage:GetDescendants()) do
				if x:IsA("GuiButton") and (string.find(x.Name, "^skin:") or string.find(x.Name, "^alter:")) then
					if real[x.Name] and not cards[x.Name] then cards[x.Name] = true else table.insert(strange, x.Name) end
				end
			end
			if #strange > 0 then table.insert(bad, #strange .. " skins that should not be there: " .. table.concat(strange, ", ", 1, math.min(4, #strange))) else good += 1 end
			for name in pairs(real) do if not cards[name] then table.insert(bad, name .. " is owned and not on the page") end end
			if skins ~= all then]=]},
{[=[
		UIBus.OpenInventory:Fire("Skins")
		local you = waitFor(4, function() return shown("SkinYou") end)
]=], [=[
		-- (28 Dec) a running boost: the page is not made again every second, and it stays where you scrolled it
		do
			local me = game:GetService("Players").LocalPlayer
			UIBus.OpenInventory:Fire("Items")
			local grid = waitFor(4, function() return shown("Grid") end) :: any
			task.wait(0.8)
			local old = me:GetAttribute("Item_GymMeal")
			me:SetAttribute("Item_GymMeal", workspace:GetServerTimeNow() + 300)
			if waitFor(3, function() return shown("boost:GymMeal") end) then
				task.wait(1.5)
				grid = shown("Grid") :: any
				grid.CanvasPosition = Vector2.new(0, 200)
				task.wait(2.5)
				local now = shown("Grid") :: any
				if not now or now.CanvasPosition.Y < 150 then table.insert(bad, "with a boost running the Bag jumps back to the top") else good += 1 end
			else table.insert(bad, "no Gym Meal in the Bag") end
			me:SetAttribute("Item_GymMeal", old)
		end
		-- (28 Dec: a picture of you without a head) you are a whole person in every frame of the page
		local whole, headless, firstSeen, opened = 0, 0, nil, os.clock()
		local watch = game:GetService("RunService").RenderStepped:Connect(function()
			local live = game:GetService("Players").LocalPlayer.PlayerGui.Inventory:FindFirstChild("Live", true)
			local world = live and live:FindFirstChildOfClass("WorldModel")
			local model = world and world:FindFirstChildOfClass("Model")
			if not model then return end
			local head = model:FindFirstChild("Head")
			if head and head:IsA("BasePart") and head.Transparency < 0.5 and head.Size.Y > 0.3 then whole += 1 firstSeen = firstSeen or os.clock() - opened else headless += 1 end
		end)
		UIBus.OpenInventory:Fire("Skins")
		local you = waitFor(4, function() return shown("SkinYou") end)
		waitFor(3, function() return whole > 30 end)
		watch:Disconnect()
		if headless > 0 or whole == 0 then table.insert(bad, "the SKINS page: " .. headless .. " frames with a you without a head, " .. whole .. " whole") else good += 1 end
		if firstSeen and firstSeen > 0.6 then table.insert(bad, string.format("the SKINS page shows you only after %.2f s", firstSeen)) end
]=]},
{[=[
			local got = must(ask(34, "skin", case[2], case[3], Alters.List[15].id))
]=], [=[
			do -- (28 Dec, owner: only the real skins) Gold in an old save: never on you, never on the page, and still in the save afterwards
				local old = table.clone(data().alter or {})
				old.equipped, old.variant = case[2], nil
				PlayerData.SetTable(player, "alter", old)
				require(game:GetService("ServerScriptService").Server.BodyService).Rebuild(player)
				task.wait(1)
			end
			local got = must(ask(95, "skin", case[2], case[3], Alters.List[15].id))
]=]},
{[=[
			b.want(d.variant == nil and (tonumber(d.equipped) or 0) == 0, case[1] .. ": the save still wears " .. tostring(d.variant or d.equipped) .. " (it is back after a rejoin)")
]=], [=[
			b.want(d.variant == nil, case[1] .. ": the save still wears " .. tostring(d.variant) .. " (it is back after a rejoin)")
			b.want((tonumber(d.equipped) or 0) == case[2], case[1] .. ": the old look in the save was changed to " .. tostring(d.equipped))
]=]},
{[=[
		local any = alter > 0 or id ~= nil
		if alter > 0 then Remotes.PlayerAction:FireServer("EquipAlter", alter) end
		if id then task.wait(0.6)]=], [=[
		local any = id ~= nil
		if alter > 0 then -- (an old look: the server says no, your body stays)
			Remotes.PlayerAction:FireServer("EquipAlter", alter)
			task.wait(2)
			want(player:GetAttribute("Alter") == nil and differs(before, lookOf()) == nil, "an old look (number " .. alter .. ") still goes on")
		end
		if id then task.wait(0.6)]=]},
{[=[
local key = if id then "skin:" .. id else "alter:" .. alterId]=], [=[
local key = if id then "skin:" .. id else nil]=]},
{[=[
return find("SkinYou") and find(key) end), "the SKINS page does not show it") then
]=], [=[
return find("SkinYou") and (not key or find(key)) end), "the SKINS page does not show it") then
			task.wait(0.5)
			want(not find("alter:" .. alterId), "the old look " .. alterId .. " is on the SKINS page")
]=]},
{[=[
:FindFirstChild("Ring", true), "the skin you wear has no gold ring")
]=], [=[
:FindFirstChild("Chosen", true), "the skin you wear has no gold ring")
			-- (28 Dec, the separate checker: the picture stayed one skin behind) from one skin to the next, the picture of you follows
			local function pictured(): string?
				local live = find("SkinYou") and (find("SkinYou") :: Instance):FindFirstChild("Live", true)
				for _, x in ipairs(if live then live:GetDescendants() else {}) do if x:GetAttribute("Skin") then return x:GetAttribute("Skin") end end
				return nil
			end
			if id == "Gingerbread" then
				want(waitFor(25, function() return pictured() == "Alter_Gingerbread" end), "the picture of you does not wear Gingerbread: " .. tostring(pictured()))
				Remotes.PlayerAction:FireServer("EquipVariant", "FrostTitan")
				want(waitFor(25, function() return pictured() == "Alter_FrostTitan" end), "from Gingerbread to Frost Titan: the picture of you still wears " .. tostring(pictured()))
			end
]=]},
{[=[
if id then Remotes.PlayerAction:FireServer("EquipVariant", nil) else Remotes.PlayerAction:FireServer("EquipAlter", 0) end]=], [=[
Remotes.PlayerAction:FireServer("EquipVariant", nil)]=]},
{[=[
			local old = me:GetAttribute("Item_GymMeal")
			me:SetAttribute("Item_GymMeal", workspace:GetServerTimeNow() + 300)
			if waitFor(3, function() return shown("boost:GymMeal") end) then
]=], [=[
			local top, runs = nil, nil -- (the first box is the picked one)
			for _, x in ipairs(if grid then grid:GetChildren() else {}) do
				if x:IsA("GuiObject") and (not top or x.AbsolutePosition.Y * 9 + x.AbsolutePosition.X < top.AbsolutePosition.Y * 9 + top.AbsolutePosition.X) then top = x end
			end
			local id = top and string.match(top.Name, "^boost:(.+)$")
			if id then runs = if id == "Shake" then "ShakeEnds" else "Item_" .. id end
			local old = runs and me:GetAttribute(runs)
			if runs then
				me:SetAttribute(runs, workspace:GetServerTimeNow() + 300)
]=]},
{[=[
			else table.insert(bad, "no Gym Meal in the Bag") end
			me:SetAttribute("Item_GymMeal", old)
]=], [=[
				me:SetAttribute(runs, old)
			else table.insert(bad, "no food in the first box of the Bag") end
]=]},
{[=[
			local live = game:GetService("Players").LocalPlayer.PlayerGui.Inventory:FindFirstChild("Live", true)
			local world]=], [=[
			local card = game:GetService("Players").LocalPlayer.PlayerGui.Inventory:FindFirstChild("SkinYou", true)
			local live = card and card:FindFirstChild("Live", true)
			local world]=]},
{[=[
				old.equipped, old.variant = case[2], nil
]=], [=[
				old.equipped, old.variant = case[2], nil
				old.variants = table.clone(old.variants or {})
				old.variants.Inferno, old.variants.Frostbite = true, true
]=]},
{[=[
			if id == "Gingerbread" then
				want(waitFor(25, function() return pictured() == "Alter_Gingerbread" end), "the picture of you does not wear Gingerbread: " .. tostring(pictured()))
				Remotes.PlayerAction:FireServer("EquipVariant", "FrostTitan")
				want(waitFor(25, function() return pictured() == "Alter_FrostTitan" end), "from Gingerbread to Frost Titan: the picture of you still wears " .. tostring(pictured()))
			end
]=], [=[
			if id == "Gingerbread" then
				local Ready = require(ReplicatedStorage.Shared.SkinReady) :: any
				Ready.LetGo("Alter_Inferno") -- (not loaded, like the first time you tap it)
				Ready.LetGo("Alter_Frostbite")
				for _, next in ipairs({ "Inferno", "Frostbite" }) do
					Remotes.PlayerAction:FireServer("EquipVariant", next)
					want(waitFor(28, function() return pictured() == "Alter_" .. next end), "you put on " .. next .. ", the picture of you still wears " .. tostring(pictured()))
				end
			end
]=]},
{[=[
table.insert(B, { "skins", 60, true,]=], [=[
table.insert(B, { "skins", 150, true,]=]},
{[=[
			else table.insert(bad, "no food in the first box of the Bag") end
]=], [=[
			else table.insert(bad, "no food in the first box of the Bag: " .. (if top then top.Name else "no box")) end
]=]},
{[=[
			local grid, live = shown("Grid") :: any, {} -- (28 Dec:]=], [=[
			local grid, live = waitFor(3, function() return shown("Grid") end) :: any, {}
			if not grid then table.insert(bad, tab .. ": the page is gone again") continue end -- (28 Dec:]=]},
{[=[
			local grid = waitFor(4, function() return shown("Grid") end) :: any
			task.wait(0.8)
			local top, runs]=], [=[
			local grid = nil :: any
			waitFor(6, function()
				grid = shown("Grid")
				for _, x in ipairs(if grid then grid:GetChildren() else {}) do if string.find(x.Name, "^boost:") then return true end end
				return false
			end)
			task.wait(0.8)
			grid = shown("Grid") :: any
			local top, runs]=]},
{[=[
				if chip.Image == "" or pieces[tostring(chip.ImageRectOffset)] then]=], [=[
				local plate = chip.Parent and chip.Parent:FindFirstChild("Fill") -- (behind the card's own plate nobody sees it)
				if chip.Image == "" or pieces[tostring(chip.ImageRectOffset)] or plate and plate.ZIndex > chip.ZIndex then]=]},
{[=[
local card = game:GetService("Players").LocalPlayer.PlayerGui.Inventory:FindFirstChild("SkinYou", true)]=], [=[
local card = game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("SkinYou", true) -- (on a PC the open window hangs on PlayerGui.MenuPlate, not in Inventory)]=]},
{[=[
and not string.find(path, "PlayerGui.Settings", 1, true) then]=], [=[
and not string.find(path, "PlayerGui.Settings", 1, true) and not string.find(path, "Body.Grid.codes.Icon", 1, true) then]=]},
{[=[
2 Shop X closes it]=], [=[
2 Shop X closes it   3 Items, SKINS: a skin with a lock, Go to Shop, X = your own body is back (attribute Alter as before)]=]},
})
patch("ProfileClient", {
{[=[
{ "lvl", "MUSCLE EXP" }, { "alter", "ALTER" }, { "gene", "GENE" },]=], [=[
{ "lvl", "MUSCLE EXP" }, { "gene", "GENE" }, -- (28 Dec: "ALTER 15 GOLD" gone, the old looks are no more)]=]},
{[=[
CellSize = UDim2.new(0.25, -6, 0, 48)]=], [=[
CellSize = UDim2.new(1 / 3, -6, 0, 48)]=]},
})
patch("UI", {
{[=[
with the heaviest weights (Alter 15+).",
		"Gem alters 16-20: Jade, Ruby, Sapphire, Amethyst and Diamond, each with its own crystal look.",]=], [=[
with the heaviest weights.",]=]},
{[=[
"Hall of Fame: enter now or keep going. From Alter 20 it gives 2 stars and 1 extra Legacy card.",
]=], [=[
"Hall of Fame: enter now or keep going.",
]=]},
{[=[
		"Run Cards from your alters, and the Star Track in the Hall of Fame.",
		"New setting: Alter Effects (All / Mine / Off).",
]=], [=[
		"The Star Track in the Hall of Fame.",
]=]},
{[=[
is open on the east beach. At Alter 15 you can enter it and start a new run.]=], [=[
is open on the east beach. Enter it and start a new run.]=]},
})
patch("SettingsClient", {
{[=[
"alterFx", "Alter Effects"]=], [=[
"alterFx", "Skin Effects"]=]},
})
patch("HallOfFameService", {
{[=[
			if entry.a then table.insert(line2, "ALTER " .. entry.a) end
]=], [=[
]=]},
})
patch("SkinsPanel", {
{[=[
VariantBadge.Paint(badge, variant, { emblemScale = 0.62, zIndex = 8, ring = 2 })]=], [=[
VariantBadge.Paint(badge, variant, { emblemScale = 0.62, zIndex = 8, ring = 2 })
		do -- (28 Dec) the same picture as in Items and the Shop: its material (Inferno showed a "PUMPED FOREVER" tub, Olympian nothing)
			local Art = require(ReplicatedStorage.Shared.Config.IconArt).Skins
			local cell = Art and Art.at[variant.id]
			if cell and Art.image ~= "" then
				map.Image, map.ImageRectSize, map.ImageRectOffset = Art.image, Vector2.new(128, 128), Vector2.new(cell[1] * 128, cell[2] * 128)
				badge.Visible = false
			end
		end]=]},
{[=[
		if variant.exclusive then
			rarityLabel.Visible = false]=], [=[
		if variant.exclusive or variant.unlock == "Olympian" then
			rarityLabel.Visible = false]=]},
{[=[
Art.image, Vector2.new(128, 128), Vector2.new(cell[1] * 128, cell[2] * 128)]=], [=[
Art.image, Vector2.new(98, 98), Vector2.new(cell[1] * 128 + 15, cell[2] * 128 + 15) -- (without its round corners)]=]},
})
patch("HallOfFameClient", {
{[=[
Keep growing: Alters 16-25 and heavier plates are next.]=], [=[
Keep growing: heavier plates are next.]=]},
{[=[
muscles and alters start over]=], [=[
and muscles start over]=]},
})
end
-- PART1() -- only on a place older than v5224
PART2()
