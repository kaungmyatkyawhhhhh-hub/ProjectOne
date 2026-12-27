-- 2026-12-27T15:12:30.802Z
local RS=game.ReplicatedStorage local C=RS.Tools.GymArcCheck local src=C.Source
local before=#src
local BLOCK=[==[
	-- (27 Dec, owner "Yes, build them") the calm auras are light only: nothing solid, nothing on the floor, half while lifting, gone in first
	-- person, the white line round you off, and a moment on the big rep. Then the ABSOLUTE ZERO offer: nothing of it shows while it is off
	table.insert(B, { "calm", 150, false, function(b)
		ready(1)
		for _, look in ipairs({ "north_star", "absolute_zero", "whiteout" }) do
			b.at = look
			local g = must(ask(20, "calm", look))
			b.want(g.light > 10, look .. ": no light round the body")
			b.want(g.solid == "", look .. ": solid things worn: " .. g.solid)
			b.want(g.floor == "", look .. ": light on the floor or cards in the air: " .. g.floor)
			b.want(g.line >= 0.8, string.format("%s: the white line round you still shows (%.2f clear)", look, g.line))
			b.want(g.lift > 0.4 and g.lift < 0.6, string.format("%s: %.2f of the light while lifting | about half", look, g.lift))
			b.want(g.first == 0, string.format("%s: %.0f lights a second in first person | none", look, g.first))
			b.want(g.moment, look .. ": no moment on the big rep")
			b.note(string.format("%s %.0f a second", look, g.light))
		end
		b.at = "offer off"
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		local az, wo = Limiteds.ByKey.AbsoluteZero, Limiteds.ByKey.Whiteout
		b.want(az and wo, "ABSOLUTE ZERO or WHITEOUT is not in Config.Limiteds")
		if not (az and wo) then return end
		local gym = workspace.Gym
		local off = az.startsAt == math.huge
		if off then
			local g = must(ask(8, "azLeft"))
			b.want(not g.opens and #g.cards == 0, "the offer is off, but it shows: " .. table.concat(g.cards, ", "))
			b.want(ReplicatedStorage:GetAttribute("Limited_AbsoluteZero_State") == "off", "the offer is off, but its state is " .. tostring(ReplicatedStorage:GetAttribute("Limited_AbsoluteZero_State")))
		end
		-- on for a moment, on this test server only
		b.at = "offer on"
		local was = { az.startsAt, az.endsAt }
		for _, item in ipairs({ az, wo }) do item.startsAt, item.endsAt = os.time() - 5, os.time() + 3600 end
		must(ask(4, "azOn", true))
		b.want(waitFor(14, function() return gym:FindFirstChild("NorthStarStandV6") ~= nil end), "the offer runs, but its stand isn't there")
		b.want(waitFor(14, function() return ReplicatedStorage:GetAttribute("Limited_AbsoluteZero_State") == "on" end), "the offer runs, but its state isn't \"on\"")
		local p = must(ask(45, "azPage"))
		b.want(p.stand == "absolute_zero", "the stand's body wears " .. tostring(p.stand))
		b.want(p.standLight, "the stand's body has no light")
		b.want(p.cards == "AbsoluteZero, Whiteout", "the page sells: " .. p.cards)
		b.want(p.live, "your picture on the page has no light round it")
		b.want(p.title, "the page's name isn't ABSOLUTE ZERO")
		-- owned: worn, its perks count, and the bag has it
		local Limited = require(game:GetService("ServerScriptService").Server.LimitedService)
		local had, stamina = player:GetAttribute("Aura"), player:GetAttribute("MaxStamina")
		if Limited.AdminGive(player, "AbsoluteZero") then
			b.want(waitFor(4, function() return player.Character and player.Character:GetAttribute("EquippedAura") == "absolute_zero" end), "bought, but not worn")
			b.want(require(ReplicatedStorage.Shared.Config.Auras).Perk("AbsoluteZero", "maxStamina") == 0.6, "its stamina perk is missing")
			b.note("max stamina " .. tostring(stamina) .. " -> " .. tostring(player:GetAttribute("MaxStamina")))
			Limited.AdminTake(player, "AbsoluteZero")
		end
		for _, item in ipairs({ az, wo }) do item.startsAt, item.endsAt = was[1], was[2] end
		must(ask(4, "azOn", false))
		b.want(waitFor(20, function() return gym:FindFirstChild("NorthStarStandV6") == nil end), "the offer is off again, but its stand is still there")
	end })
]==]
local CL=[==[
	-- (27 Dec) the calm auras: what is really round the body
	function do_.calm(look: string)
		local c = player.Character
		local root, folder = c.HumanoidRootPart, workspace:FindFirstChild("AuraLocal")
		local function near(p) return p:IsA("BasePart") and (p.Position - root.Position).Magnitude < 14 end
		local function rate(): number
			local sum = 0
			for _, at in ipairs({ c, folder }) do for _, e in ipairs(at:GetDescendants()) do
				if e:IsA("ParticleEmitter") and e.Name == "CalmLight" and near(e.Parent) then sum += e.Rate end
			end end
			return sum
		end
		player:SetAttribute("AuraPreview", look)
		task.wait(2)
		folder = workspace:FindFirstChild("AuraLocal")
		local out = { light = rate(), line = 1 }
		local solid, floor = {}, {}
		for _, at in ipairs({ c:FindFirstChild("NorthStarDragon", true) or Instance.new("Folder"), folder }) do for _, d in ipairs(at:GetDescendants()) do
			if d:IsA("BasePart") and near(d) and d.Transparency < 0.95 then solid[d.Name] = true end
			local p = d:FindFirstAncestorWhichIsA("BasePart")
			if p and near(p) and (d:IsA("LayerCollector") or d:IsA("Light") or d:IsA("Beam") or d:IsA("Trail")) and (d :: any).Enabled then floor[d.Name] = true end
		end end
		local function list(t) local l = {} for k in pairs(t) do table.insert(l, k) end table.sort(l) return table.concat(l, ", ", 1, math.min(#l, 6)) end
		out.solid, out.floor = list(solid), list(floor)
		local h = c:FindFirstChild("PlayerOutline")
		if h and h.Enabled then out.line = h.OutlineTransparency end
		local ok, Calm = pcall(function() return require(ReplicatedStorage.Shared.VFX.CalmAura) end)
		local rig = ok and Calm.Of(c) or nil
		local before = rig and rig.moments or 0
		player:SetAttribute("PumpMeter", 0.5)
		task.wait(0.6)
		out.lift = rate() / math.max(out.light, 1)
		player:SetAttribute("PumpMeter", 1)
		task.wait(0.8)
		out.moment = rig ~= nil and rig.moments > before
		player:SetAttribute("PumpMeter", nil)
		local mode = player.CameraMode
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		task.wait(1.5)
		out.first = rate()
		player.CameraMode = mode
		local zoom = player.CameraMinZoomDistance
		player.CameraMinZoomDistance = 12
		task.wait(0.5)
		player.CameraMinZoomDistance = zoom
		player:SetAttribute("AuraPreview", nil)
		return out
	end
	local azOld = nil
	function do_.azOn(on: boolean)
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		for _, key in ipairs({ "AbsoluteZero", "Whiteout" }) do
			local item = Limiteds.ByKey[key]
			azOld = azOld or { item.startsAt, item.endsAt }
			if on then item.startsAt, item.endsAt = os.time() - 5, os.time() + 3600 else item.startsAt, item.endsAt = azOld[1], azOld[2] end
		end
		return true
	end
	function do_.azLeft()
		local Shop, UIBus = require(ReplicatedStorage.Shared.UI.LimitedShop), require(ReplicatedStorage.Shared.UI.UIBus)
		local out = { opens = Shop.Open("AbsoluteZero") == true, cards = {} }
		if out.opens then Shop.Close() end
		UIBus.OpenShop:Fire("Auras")
		task.wait(1.5)
		for _, d in ipairs(player.PlayerGui:GetDescendants()) do
			local names = d:IsA("GuiObject") and (d.Name == "Aura_AbsoluteZero" or d.Name == "Aura_Whiteout") or d:IsA("TextLabel") and (string.find(string.lower(d.Text), "absolute zero") or string.find(string.lower(d.Text), "whiteout"))
			local up: any, seen = d, names and true or false
			while seen and up and up ~= player.PlayerGui do
				if (up:IsA("GuiObject") and not up.Visible) or (up:IsA("LayerCollector") and not up.Enabled) then seen = false end
				up = up.Parent
			end
			if seen then table.insert(out.cards, d:GetFullName()) end
		end
		UIBus.CloseAllPanels()
		return out
	end
	function do_.azPage()
		local Shop = require(ReplicatedStorage.Shared.UI.LimitedShop)
		local out = { cards = "", live = false, title = false }
		local stand = workspace.Gym:WaitForChild("NorthStarStand", 10)
		for _ = 1, 34 do if stand and stand:GetAttribute("EquippedAura") == "absolute_zero" then break end task.wait(1) end
		out.stand = stand and stand:GetAttribute("EquippedAura")
		task.wait(1)
		out.standLight = stand ~= nil and stand:FindFirstChild("CalmLight", true) ~= nil
		if Shop.Open("AbsoluteZero") then
			task.wait(4)
			local names = {}
			for _, d in ipairs(player.PlayerGui:GetDescendants()) do
				if d.Name == "Offers" and d:IsA("Frame") then for _, card in ipairs(d:GetChildren()) do if card:IsA("GuiObject") then table.insert(names, card.Name) end end end
				if d.Name == "CalmPicture" then out.live = true end
				if d:IsA("TextLabel") and d.Name == "Title" and string.lower(d.Text) == "absolute zero" then out.title = true end
			end
			table.sort(names)
			out.cards = table.concat(names, ", ")
			Shop.Close()
		end
		return out
	end
]==]
local a=src:find('\ttable.insert(B, { "roam", 150, false, function(b)',1,true) assert(a,"roam")
src=src:sub(1,a-1)..BLOCK:gsub("^\n","")..src:sub(a)
local a2=src:find("\tfunction do_.faces()",1,true) assert(a2,"faces")
src=src:sub(1,a2-1)..CL:gsub("^\n","")..src:sub(a2)
local old='		b.want(g.dragon and g.dragon.X <= 2.1'
C.Source=src
game:GetService("ServerStorage"):FindFirstChild("x")
local S=game:GetService("ScriptEditorService") pcall(function() S:UpdateSourceAsync(C,function() return src end) end)
workspace:SetAttribute("FreshPlayer",true)
return before,#src,S:GetEditorSource(C)==C.Source, loadstring and "" or ""

-- ==================== next patch ====================
-- 2026-12-27T15:17:03.246Z
-- PATCH calm auras, 27 Dec 2026
local RS=game.ReplicatedStorage local V,Cfg,UI=RS.Shared.VFX,RS.Shared.Config,RS.Shared.UI local P=game.StarterPlayer.StarterPlayerScripts
local new,order={}, {}
local function rep(s,old,with,n) local src=new[s] or s.Source if not new[s] then order[#order+1]=s end
 local a,b=src:find(old,1,true) assert(a,s.Name.." not found: "..old:sub(1,70)) assert(n=="first" or not src:find(old,b+1,true),s.Name.." twice: "..old:sub(1,70))
 new[s]=src:sub(1,a-1)..with..src:sub(b+1) end
local function cut(s,from,to,with) local src=new[s] or s.Source if not new[s] then order[#order+1]=s end local a=src:find(from,1,true) assert(a,s.Name.." cut from "..from) local _,b=src:find(to,a,true) assert(b,s.Name.." cut to "..to) new[s]=src:sub(1,a-1)..with..src:sub(b+1) end
-- 1 North Star
rep(V.NorthStarFX,'local NorthStarFX = {}\n','local Calm = require(script.Parent.CalmAura)\nlocal NorthStarFX = {}\nNorthStarFX.LightOnly = true -- (27 Dec 2026, owner: "Yes, build them") North Star is light only now (CalmAura); everything below is the old one with the star, wreath and dragon. false brings it back\n')
rep(V.NorthStarFX,'function NorthStarFX.Build(character: Model, opts)\n','function NorthStarFX.Build(character: Model, opts)\n\tif NorthStarFX.LightOnly then return Calm.Build(character, "north_star", opts) end\n')
-- 2 AuraVFX
rep(V.AuraVFX,'local PRESETS = {\n','local Calm = require(script.Parent.CalmAura)\nlocal PRESETS = {\n')
rep(V.AuraVFX,'noFlare = true, noRibbons = true },\n','noFlare = true, noRibbons = true },\n\t-- (27 Dec) light only, all of it in Shared/VFX/CalmAura; these rows make the names known (and are the fallback)\n\tabsolute_zero = { set = "frost",  main = C(60,140,255),  hot = C(225,245,255), noFlare = true, noRibbons = true },\n\twhiteout   = { set = "frost",     main = C(200,215,235), hot = C(255,255,255), noFlare = true, noRibbons = true },\n')
rep(V.AuraVFX,'function AuraVFX.Build(character, auraName, opts)\n','function AuraVFX.Build(character, auraName, opts)\n\tif Calm.Has(auraName) then\n\t\tlocal okC, light = pcall(Calm.Build, character, auraName, opts)\n\t\tif okC and light then return light end\n\t\tif not okC then warn("[AuraVFX] CalmAura: " .. tostring(light)) end\n\tend\n')
-- 3 North Star lift kit: its loose gold pieces become the aura's own burst
rep(V.LiftKits.NorthStar,'\tsparks(folder, ground + Vector3.new(0, 0.6 * s, 0), if mine then (calm and 4 or 8) else 4, s, speed)\n','\trequire(ReplicatedStorage.Shared.VFX.CalmAura).Moment(character) -- (27 Dec) light only: no loose gold pieces\n')
-- 5 lift set
rep(Cfg.LiftFX,'\t-- (7 Dec) Frost Shatter in the Frost Titan colours','\t-- (27 Dec) ABSOLUTE ZERO: light only (LiftKits.AbsoluteZero): the aura itself answers each rep; its own sounds below\n\tAbsoluteZero = {\n\t\tname = "ABSOLUTE ZERO", line = "the light stands still, then flares",\n\t\tc1 = Color3.fromHex("EAF8FF"), c2 = Color3.fromHex("6FD3F7"), c3 = Color3.fromHex("1E46B4"),\n\t\tspikes = 0, spikeMode = "rise", bits = 0, bitMaterial = Enum.Material.Neon, softLines = true,\n\t\tlightOnly = true, custom = "AbsoluteZero",\n\t},\n\t-- (7 Dec) Frost Shatter in the Frost Titan colours')
-- 6 config
rep(Cfg.Auras,'short = "Exclusive", Icon = "rbxassetid://85878618078587" },\n}\n','short = "Exclusive", Icon = "rbxassetid://85878618078587" },\n\t-- (27 Dec, owner: "Yes, build them") the ABSOLUTE ZERO offer (Config/Limiteds, off until its start is set). Light only: Shared/VFX/CalmAura\n\t{ id = "AbsoluteZero", vfx = "absolute_zero", liftfx = "AbsoluteZero", name = "Absolute Zero", rarity = "Exclusive", style = "frost", colors = { c("#6FD3F7"), c("#FFFFFF") },\n\t\tunlock = { type = "limited", key = "AbsoluteZero" }, how = "LIMITED: max 100, two weeks only", short = "Exclusive", Icon = "rbxassetid://125380789655331" },\n\t{ id = "Whiteout", vfx = "whiteout", name = "Whiteout", rarity = "Exclusive", style = "frost", colors = { c("#E8F4FF"), c("#B8C4D6") },\n\t\tunlock = { type = "limited", key = "Whiteout" }, how = "LIMITED: max 100, two weeks only", short = "Exclusive", Icon = "rbxassetid://134907645592909" },\n}\n')
rep(Cfg.Auras,'NorthStar = 4, CandyCaneAura = 3','NorthStar = 4, AbsoluteZero = 4, Whiteout = 3, CandyCaneAura = 3')
rep(Cfg.Auras,'\t\t\t { "Starlight (30 studs)", "+10% EXP" }, { "Lift VFX", "Custom" } } },\n}\n','\t\t\t { "Starlight (30 studs)", "+10% EXP" }, { "Lift VFX", "Custom" } } },\n\t-- (8 Dec plan, built 27 Dec) progress + stamina, where North Star is EXP + coins; no offline coins, nothing for posing or arm wrestling\n\tAbsoluteZero = { exp = 0.80, progress = 0.30, maxStamina = 0.60, autoRep = 0.25, boostTime = 0.40,\n\t\ttext = "+80% EXP, +30% Spurt + 3 perks",\n\t\tlines = { { "Muscle EXP", "+80%" }, { "Spurt Progress", "+30%" }, { "Max Stamina", "+60%" }, { "Auto Rep Speed", "+25%" }, { "Boost Duration", "+40%" } } },\n\tWhiteout = { exp = 0.25, maxStamina = 0.20, text = "+25% EXP, +20% Max Stamina",\n\t\tlines = { { "Muscle EXP", "+25%" }, { "Max Stamina", "+20%" } } },\n}\n')
rep(Cfg.Limiteds,'Limiteds.List = {\n','-- (27 Dec 2026) THE ABSOLUTE ZERO OFFER IS OFF. To start it: set the attribute AbsoluteZeroStart on ReplicatedStorage to the time of the publish\n-- (a Unix time, DateTime.now().UnixTimestamp); it runs 14 days from there. 0 or nothing = off. The pack has its own switch, AbsoluteZeroPackOn = true\n-- (its product still costs 1,299 and shows the old halo: change that on the Creator Hub first).\nlocal shared_ = game:GetService("ReplicatedStorage")\nlocal azStart = tonumber(shared_:GetAttribute("AbsoluteZeroStart")) or 0\nlocal azFrom = if azStart > 0 then azStart else math.huge\nlocal azTo = azFrom + 14 * 24 * 3600\nlocal azPack = shared_:GetAttribute("AbsoluteZeroPackOn") == true\n\nLimiteds.List = {\n')
rep(Cfg.Limiteds,'page = { name = "Dragon", title = { 330, 250, 380 }, snow = true }, -- (page: its name on the limited page, the part of its picture that is the title\'s icon)','page = { name = "Aura", snow = true }, -- (page: its name on the limited page; 27 Dec: no dragon any more)')
rep(Cfg.Limiteds,'\t\ttext = "The North Star aura + the North Star Gauntlets together. Takes one numbered copy of each.",\n\t\tstartsAt = 0, endsAt = 1798358400 },\n}\n','\t\ttext = "The North Star aura + the North Star Gauntlets together. Takes one numbered copy of each.",\n\t\tstartsAt = 0, endsAt = 1798358400 },\n\t-- ABSOLUTE ZERO (plan: vault Research/2026-12-08 ABSOLUTE ZERO drop plan; no halo). Light only, Shared/VFX/CalmAura\n\t{ key = "AbsoluteZero", product = "Limited_AbsoluteZero", id = 3741461967, price = 799, stock = 100,\n\t\taura = "AbsoluteZero", name = "Absolute Zero", kind = "Aura", drop = "AbsoluteZero", page = { name = "Aura", snow = true },\n\t\tart = "rbxassetid://125380789655331", Icon = "rbxassetid://125380789655331", rarity = "Exclusive", perk = "+80% EXP, +60% STAMINA",\n\t\ttext = "A calm ice light: +80% EXP, +30% Spurt Progress, +60% Max Stamina, +25% Auto Rep Speed, Boosts +40% longer. At most 100 will ever exist, and it is never sold again after {ends}.",\n\t\tstand = { hero = 125380789655331, neon = "#6FD3F7", stats = "AbsoluteZero", aura = "AbsoluteZero", pack = if azPack then "AbsoluteZeroPack" else nil },\n\t\tstartsAt = azFrom, endsAt = azTo },\n\t{ key = "Whiteout", product = "Limited_Whiteout", id = 3741462512, price = 299, stock = 100,\n\t\taura = "Whiteout", name = "Whiteout", kind = "Aura", drop = "AbsoluteZero", page = { name = "Whiteout", snow = true },\n\t\tart = "rbxassetid://134907645592909", Icon = "rbxassetid://134907645592909", rarity = "Exclusive", perk = "+25% EXP, +20% STAMINA",\n\t\ttext = "A soft white light: +25% EXP, +20% Max Stamina. At most 100 will ever exist, and it is never sold again after {ends}.",\n\t\tstartsAt = azFrom, endsAt = azTo },\n\t{ key = "AbsoluteZeroPack", product = "Limited_AbsoluteZeroPack", id = if azPack then 3741462388 else 0, -- (id 0 = shows nowhere, sells nothing)\n\t\tprice = 1299, includes = { "AbsoluteZero", "Whiteout" }, drop = "AbsoluteZero", art = "rbxassetid://125380789655331", Icon = "rbxassetid://125380789655331",\n\t\tname = "Absolute Zero Pack", kind = "Pack",\n\t\ttext = "Absolute Zero + Whiteout together. Takes one numbered copy of each.",\n\t\tstartsAt = if azPack then azFrom else math.huge, endsAt = if azPack then azTo else math.huge },\n}\n')
-- 7 white line
rep(P.PlayerOutlineClient,'local MuscleTiers = require(Shared.Config.MuscleTiers)\n','local MuscleTiers = require(Shared.Config.MuscleTiers)\nlocal CalmAura = require(Shared.VFX.CalmAura)\n')
rep(P.PlayerOutlineClient,'-- the outline\'s colour and transparency for this player\nlocal function look(who: Player, on: boolean): (Color3, number)\n','-- (27 Dec) an aura is worn: your own line is off (it drew a hard white edge through the light), round a calm aura on others it is faint\nlocal function auraClear(who: Player): number\n\tlocal worn = who.Character and who.Character:GetAttribute("EquippedAura")\n\tif who == player then return if worn or player:GetAttribute("AuraPreview") then 1 else 0 end\n\treturn if CalmAura.Has(worn) then 0.8 else 0\nend\n-- the outline\'s colour and transparency for this player\nlocal function look(who: Player, on: boolean): (Color3, number)\n')
rep(P.PlayerOutlineClient,'\t\t\tlocal color, transparency = look(p, on)\n','\t\t\tlocal color, transparency = look(p, on)\n\t\t\ttransparency = math.max(transparency, auraClear(p))\n')
-- 8 the picture on the page
local LL=UI.LimitedLive
rep(LL,'YOU (own head, hair, hat, clothes; the VIP card\'s way, Glow.Avatar) wearing the item: the dragon at rest on the shoulders, the\n-- star wreath behind the head, the fists on the hands. It never wakes the dragon and never uses the stand\'s figure.','YOU (own head, hair, hat, clothes; the VIP card\'s way, Glow.Avatar) wearing the item: the aura\'s light behind you (CalmAura.Picture;\n-- 27 Dec: no dragon, no wreath), the fists on the hands. It never uses the stand\'s figure.')
cut(LL,'-- THE ONE NUMBER for the star wreath','local OVER = 0.55 -- halo height over the middle of the head, in heads (the drawing)\n','')
cut(LL,'local GROUP = { NSC_StarMain','	return { model = m, step = step, aim = aim }\nend\n','')
rep(LL,'\tif self.dragon then self.dragon.model:Destroy() self.dragon = nil end\n\tif self.wreath then self.wreath.model:Destroy() self.wreath = nil end\n','')
rep(LL,'\tlocal wide, top = hatOf(self.body, head)\n','\tlocal _, top = hatOf(self.body, head)\n')
cut(LL,'\tif items.dragon then\n','self.wreath = wreath(self.body, self.tall, self.world)\n\tend\n','')
rep(LL,'\tif self.dragon then self.dragon.step(dt) end\n\tif self.wreath then self.wreath.step(self.t) end\n','\tif self.light then self.light.step(dt) end\n')
rep(LL,'-- head and hat, the dragon\'s head and both hands always fit','-- head and hat and both hands always fit')
cut(LL,'\tif self.dragon then\n\t\tlocal p = self.dragon.model.Head\n','pts)\n\tend\n','')
rep(LL,'\tif self.wreath then self.wreath.aim(at, self.t) end\n','')
rep(LL,'\tif self.view then self.view:Destroy() end\n','\tif self.view then self.view:Destroy() end\n\tif self.light then self.light.Destroy() self.light = nil end\n')
rep(LL,'\t\tif it.aura and string.find(string.lower(it.aura), "north", 1, true) then want.dragon = true end\n','\t\tlocal look = Auras.LookOf(it.aura and Auras.ById[it.aura])\n\t\tif CalmAura.Has(look) then want.light = want.light or look end\n')
rep(LL,'assert(want.dragon or want.fists,','assert(want.light or want.fists,')
rep(LL,'\t\ttable.insert(live.conns, view:GetPropertyChangedSignal("AbsoluteSize")','\t\tif want.light then\n\t\t\tlive.light = CalmAura.Picture(frame, want.light, opts.phone)\n\t\t\tlive.light.step(1)\n\t\tend\n\t\ttable.insert(live.conns, view:GetPropertyChangedSignal("AbsoluteSize")')
rep(LL,'local Shared = ReplicatedStorage:WaitForChild("Shared")\n','local Shared = ReplicatedStorage:WaitForChild("Shared")\nlocal Auras = require(Shared.Config.Auras)\nlocal CalmAura = require(Shared.VFX.CalmAura)\n')
-- 9 the stand
rep(P.StandV6Client,'\tstand:SetAttribute("EquippedAura", st.aura)\n','\tlocal worn = AurasCfg and AurasCfg.ById[st.aura]\n\tstand:SetAttribute("EquippedAura", if worn then AurasCfg.LookOf(worn) else st.aura)\n')
rep(P.AuraStandClient,'pcall(AuraVFX.Build, body, preset, { others = true })','pcall(AuraVFX.Build, body, preset, { others = not require(Shared.VFX.CalmAura).Has(preset) }) -- (27 Dec: a calm aura as bright as its owner sees it)')
-- 10 pictures: no dragon
rep(Cfg.NorthStarArt,'return { aura = id(71989822316056), tile = id(121062051191196),','-- (27 Dec) North Star is light only: its dragon pictures (71989822316056, tile 121062051191196) are out; the gold orb stands in until the owner says yes to a new picture\nreturn { aura = id(72969190443545), tile = id(72969190443545),')
rep(Cfg.NorthStarArt,'auraId = if on and 71989822316056 > 0 then 71989822316056 else nil }','auraId = if on then 72969190443545 else nil }')
-- checks: what is worn
local G=RS.Tools.GymArcCheck
rep(G,'if g.dragon and g.star and g.belt then break end','if g.belt then break end')
cut(G,'\t\t\tb.want(g.dragon and g.dragon.X <= 2.1','g.star and g.star or -1))\n' and 'g.star or -1))\n','\t\t\tb.want(not g.dragon and not g.star, string.format("size %d: North Star still wears its dragon or star", size[1]))\n\t\t\tb.note(string.format("%d: belt %.2f", size[1], g.belt or -1))\n')
-- new kit
local kit=V.LiftKits:FindFirstChild("AbsoluteZero") or Instance.new("ModuleScript") kit.Name="AbsoluteZero"
kit.Source=[==[
-- Shared.VFX.LiftKits.AbsoluteZero (27 Dec 2026): the lift effects of ABSOLUTE ZERO are its own light, nothing else (no ice pieces, no floor light).
-- A rep: two small licks at the hands. A CRITICAL or the end of a set: the light stands still, then flares. Sounds: Config.LiftFX.Sfx
local Calm = require(script.Parent.Parent.CalmAura)
local Kit = {}
function Kit.Rep(character): boolean
	local h = Calm.Of(character)
	if h then h:Pulse() end
	return true
end
function Kit.Critical(character): boolean Calm.Moment(character) return true end
Kit.Finish = Kit.Critical
return Kit
]==]
kit.Parent=V.LiftKits
local S=game:GetService("ScriptEditorService") local out={}
for _,s in order do local src=new[s] local before=#s.Source s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]=s.Name.." "..before.."->"..#src.." same="..tostring(S:GetEditorSource(s)==src) end
RS:SetAttribute("AbsoluteZeroStart",0) RS:SetAttribute("AbsoluteZeroPackOn",false)
for _,m in {Cfg.Limiteds,Cfg.Auras,Cfg.LiftFX,Cfg.NorthStarArt,V.CalmAura,V.AuraVFX,V.NorthStarFX,kit,V.LiftKits.NorthStar,UI.LimitedLive} do local ok,e=pcall(require,m:Clone()) if not ok then out[#out+1]="REQ "..m.Name..": "..tostring(e) end end
return table.concat(out,"\n")

-- ==================== next patch ====================
-- 2026-12-27T15:19:55.636Z
local RS=game.ReplicatedStorage local C=RS.Tools.GymArcCheck local src=C.Source
local function rep(old,with) local a,b=src:find(old,1,true) assert(a,old:sub(1,60)) assert(not src:find(old,b+1,true),"twice") src=src:sub(1,a-1)..with..src:sub(b+1) end
rep('player.CameraMode = Enum.CameraMode.LockFirstPerson\n\t\ttask.wait(1.5)','player.CameraMode = Enum.CameraMode.LockFirstPerson\n\t\ttask.wait(3)')
rep('for _, card in ipairs(d:GetChildren()) do if card:IsA("GuiObject") then table.insert','for _, card in ipairs(d:GetChildren()) do if require(ReplicatedStorage.Shared.Config.Limiteds).ByKey[card.Name] then table.insert')
rep('local p = must(ask(45, "azPage"))\n\t\tb.want(p.stand == "absolute_zero", "the stand\'s body wears " .. tostring(p.stand))\n\t\tb.want(p.standLight, "the stand\'s body has no light")','local p = must(ask(45, "azPage", not off))\n\t\t-- (a stand that was away when you joined stays undressed; in a real server the offer runs from the first second: set AbsoluteZeroStart in Edit to test it)\n\t\tif off then b.note("stand\'s body not looked at (the offer was off at the start)") else\n\t\t\tb.want(p.stand == "absolute_zero", "the stand\'s body wears " .. tostring(p.stand))\n\t\t\tb.want(p.standLight, "the stand\'s body has no light")\n\t\tend')
rep('function do_.azPage()','function do_.azPage(dressed: boolean)')
rep('for _ = 1, 34 do if stand and','for _ = 1, if dressed then 34 else 0 do if stand and')
C.Source=src local S=game:GetService("ScriptEditorService") pcall(function() S:UpdateSourceAsync(C,function() return src end) end)
RS:SetAttribute("AbsoluteZeroStart",DateTime.now().UnixTimestamp-600)
local out={} for i,l in src:split("\n") do if l:find("still held 10 s",1,true) or l:find("function do_.held") then for j=i-10,i+3 do out[#out+1]=j..": "..(src:split("\n")[j]):sub(1,250) end end end
return table.concat(out,"\n")

-- ==================== next patch ====================
-- 2026-12-27T15:22:17.738Z
local RS=game.ReplicatedStorage local C=RS.Tools.GymArcCheck local src=C.Source
local function rep(old,with) local a,b=src:find(old,1,true) assert(a,old:sub(1,60)) assert(not src:find(old,b+1,true),"twice") src=src:sub(1,a-1)..with..src:sub(b+1) end
rep('function do_.calm(look: string)','function do_.calmLight(look: string)')
rep('ask(20, "calm", look)','ask(20, "calmLight", look)')
rep('b.want(waitFor(20, function() return gym:FindFirstChild("NorthStarStandV6") == nil end), "the offer is off again','b.want(not off or waitFor(20, function() return gym:FindFirstChild("NorthStarStandV6") == nil end), "the offer is off again')
C.Source=src local S=game:GetService("ScriptEditorService") pcall(function() S:UpdateSourceAsync(C,function() return src end) end)
return #src

-- ==================== next patch ====================
-- 2026-12-27T15:27:05.833Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService") local out={}
local function patch(s,list) local src=s.Source for _,p in list do local a,b=src:find(p[1],1,true) assert(a,s.Name..": "..p[1]:sub(1,60)) if p[3] then src=src:gsub(p[1]:gsub("%p","%%%0"),(p[2]:gsub("%%","%%%%"))) else assert(not src:find(p[1],b+1,true),"twice "..p[1]:sub(1,60)) src=src:sub(1,a-1)..p[2]..src:sub(b+1) end end
 s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]=s.Name.." "..#src.." "..tostring(S:GetEditorSource(s)==src) end
patch(RS.Shared.VFX.CalmAura,{
 {'self._player:GetAttribute("PumpMeter") ~= nil,','(self._player:GetAttribute("OnMachine") or self._player:GetAttribute("PumpMeter")) ~= nil,'},
 {'add(D, if few then 14 else 26, 0.17, 1 + i)','add(D, if few then 18 else 34, 0.2, 1 + i)'},
 {'p.x = 0.5 + side * (if D.tex == GLINT then 0.47 else 0.4)','p.x = 0.5 + (if D.tex == GLINT then side * 0.47 else math.sign(side) * 0.12 + side * 0.28)'},
 {'p.y = random:NextNumber(if D.tex == GLINT then 0.05 else 0.3 + 0.25 * math.abs(side), 0.95)','p.y = random:NextNumber(if D.tex == GLINT then 0.05 else 0.3, if D.tex == GLINT then 0.95 else 0.88)'},
})
patch(RS.Tools.GymArcCheck,{{'\t\tplayer:SetAttribute("PumpMeter", 0.5)\n','\t\tlocal riding = player:GetAttribute("OnMachine")\n\t\tplayer:SetAttribute("OnMachine", true) -- (from the first second on the machine: PumpMeter only comes with the first rep)\n'},
 {'\t\tplayer:SetAttribute("PumpMeter", nil)\n\t\tlocal mode','\t\tplayer:SetAttribute("PumpMeter", nil)\n\t\tplayer:SetAttribute("OnMachine", riding)\n\t\tlocal mode'}})
patch(RS.Shared.Config.Limiteds,{{'drop = "AbsoluteZero", page = { name = "Aura", snow = true }','drop = "AbsoluteZero", page = { name = "Absolute Zero", snow = true }'},
 {'page = { name = "Aura", snow = true }, -- (page: its name on the limited page; 27 Dec: no dragon any more)','page = { name = "North Star", snow = true }, -- (page: its name on the limited page; 27 Dec: no dragon any more)'},
 {'rbxassetid://125380789655331','rbxassetid://74261206142711',true},{'hero = 125380789655331','hero = 74261206142711'}})
patch(RS.Shared.Config.Auras,{{'rbxassetid://125380789655331','rbxassetid://74261206142711'}})
for _,d in game:GetDescendants() do if d:IsA("LuaSourceContainer") and not d:IsDescendantOf(game.ServerStorage) then local ok,t=pcall(function() return d.Source end) if ok and t:find("125380789655331",1,true) then out[#out+1]="left "..d:GetFullName() end end end
return table.concat(out,"\n")

-- ==================== next patch ====================
-- 2026-12-27T15:31:06.654Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService") local out={}
for s,list in {[RS.Shared.Config.Limiteds]={{"74261206142711","115970929548218"},{"134907645592909","96786298540401"}},[RS.Shared.Config.Auras]={{'Icon = "rbxassetid://74261206142711" },\n\t{ id = "Whiteout"','Icon = "rbxassetid://115970929548218" },\n\t{ id = "Whiteout"'},{"134907645592909","96786298540401"}},[RS.Shared.Config.NorthStarArt]={{"72969190443545","90239115477470"},{"the gold orb stands in","the picture of the Golden aura stands in"}}} do
 local src=s.Source for _,p in list do local n local a=p[1]:gsub("%p","%%%0") src,n=src:gsub(a,(p[2]:gsub("%%","%%%%"))) out[#out+1]=s.Name.." "..n end s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]=tostring(S:GetEditorSource(s)==src) end
return table.concat(out," ")

-- ==================== next patch ====================
-- 2026-12-27T15:34:39.891Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService") local out={}
local function patch(s,list) local src=s.Source for _,p in list do local a,b=src:find(p[1],1,true) assert(a,s.Name..": "..p[1]:sub(1,60)) assert(not src:find(p[1],b+1,true),"twice "..p[1]:sub(1,60)) src=src:sub(1,a-1)..p[2]..src:sub(b+1) end
 s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]=s.Name.." "..#src.." "..tostring(S:GetEditorSource(s)==src) end
patch(RS.Shared.VFX.DragonAura,{{'\tlocal function on(): boolean return Big.Centre and Big.Centre() == "dragon" end\n','\t-- (27 Dec) North Star is light only: no dragon, not from the sweep below either (it looks at who wears North Star, not at the aura\'s own code)\n\tlocal okN, North = pcall(function() return require(ReplicatedStorage.Shared.VFX.NorthStarFX) end)\n\tlocal lightOnly = okN and North.LightOnly == true\n\tlocal function on(): boolean return not lightOnly and Big.Centre and Big.Centre() == "dragon" end\n'}})
patch(RS.Tools.GymArcCheck,{
 {'\t\tif star then out.star = torso.CFrame:PointToObjectSpace(star.Position).Z - torso.Size.Z / 2 end\n','\t\tif star then out.star = torso.CFrame:PointToObjectSpace(star.Position).Z - torso.Size.Z / 2 end\n\t\tout.things = {} -- (every solid thing the aura folders hold near you)\n\t\tfor _, folder in ipairs({ "DragonFX", "AuraLocal" }) do\n\t\t\tfor _, p in ipairs(workspace:FindFirstChild(folder) and workspace[folder]:GetDescendants() or {}) do\n\t\t\t\tif p:IsA("BasePart") and p.Transparency < 1 and (p.Position - torso.Position).Magnitude < 12 and #out.things < 8 then table.insert(out.things, p.Name) end\n\t\t\tend\n\t\tend\n'},
 {'b.want(not g.dragon and not g.star, string.format("size %d: North Star still wears its dragon or star", size[1]))','b.want(not g.dragon and not g.star and #g.things == 0, string.format("size %d: North Star still wears solid things: %s", size[1], if #g.things > 0 then table.concat(g.things, ", ") else "dragon or star"))'},
})
-- who else looks at the worn aura by name
for _,s in game:GetDescendants() do if s:IsA("LuaSourceContainer") and not s:IsDescendantOf(game.ServerStorage) and not s:IsDescendantOf(game.ServerScriptService) then for i,l in s.Source:split("\n") do if l:find('GetAttribute("Aura")',1,true) then out[#out+1]=s:GetFullName()..":"..i..": "..l:sub(1,150) end end end end
return table.concat(out,"\n")

-- ==================== next patch ====================
-- 2026-12-27T15:55:55.075Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService") local out={}
local function patch(s,list) local src=s.Source for _,p in list do local a,b=src:find(p[1],1,true) assert(a,s.Name..": "..p[1]:sub(1,60)) assert(not src:find(p[1],b+1,true),"twice "..p[1]:sub(1,60)) src=src:sub(1,a-1)..p[2]..src:sub(b+1) end
 s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]=s.Name.." "..#src.." "..tostring(S:GetEditorSource(s)==src) end
patch(RS.Tools.GymArcCheck,{
 {'\t\t\tb.want(g.moment, look .. ": no moment on the big rep")\n','\t\t\tb.want(g.moment, look .. ": no moment on the big rep")\n\t\t\tb.want(g.reps == "", look .. ": its lift effects put things on the floor or round you: " .. g.reps)\n'},
 {'\t\tlocal riding = player:GetAttribute("OnMachine")\n\t\tplayer:SetAttribute("OnMachine", true)','\t\t-- a rep, a CRITICAL and a set\'s end with its own lift kit (27 Dec: a second checker found North Star\'s gold rings and its glowing crack on the floor)\n\t\tout.reps = ""\n\t\tlocal kit = ({ north_star = "NorthStar", absolute_zero = "AbsoluteZero" })[look]\n\t\tif kit then\n\t\t\tlocal made = {}\n\t\t\tlocal c2 = workspace.DescendantAdded:Connect(function(d)\n\t\t\t\tlocal home = workspace:FindFirstChild("LiftVFX")\n\t\t\t\tif home and d:IsA("BasePart") and d:IsDescendantOf(home) then made[d.Name] = true end\n\t\t\tend)\n\t\t\trequire(ReplicatedStorage.Shared.VFX.LiftFX).Preview(c, kit, true, false)\n\t\t\ttask.wait(4)\n\t\t\tc2:Disconnect()\n\t\t\tout.reps = list(made)\n\t\tend\n\t\tbefore = rig and rig.moments or 0\n\t\tlocal riding = player:GetAttribute("OnMachine")\n\t\tplayer:SetAttribute("OnMachine", true)'},
})
return table.concat(out,"\n")

-- ==================== next patch ====================
-- 2026-12-27T15:56:07.905Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService") local out={} local Srv=game.ServerScriptService.Server
local function patch(s,list) local src=s.Source for _,p in list do local a,b=src:find(p[1],1,true) assert(a,s.Name..": "..p[1]:sub(1,60)) assert(not src:find(p[1],b+1,true),"twice "..p[1]:sub(1,60)) src=src:sub(1,a-1)..p[2]..src:sub(b+1) end
 s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]=s.Name.." "..#src.." "..tostring(S:GetEditorSource(s)==src) end
patch(RS.Shared.VFX.LiftKits.NorthStar,{
 {'function Kit.Rep(character, set, api) return ask(character, api, true, 1) end\nfunction Kit.Critical(character, set, api, isLocal) return ask(character, api, isLocal ~= false, 3) end\nfunction Kit.Finish(character, set, api)\n',
 '-- (27 Dec) North Star is light only: no ring, press, dust or crack on the floor. A rep = two small licks at the hands, a CRITICAL or a set\'s end = one burst of its own light\nlocal okN, North = pcall(require, ReplicatedStorage.Shared.VFX:WaitForChild("NorthStarFX"))\nlocal lightOnly = okN and North.LightOnly == true\nlocal Calm = require(ReplicatedStorage.Shared.VFX.CalmAura)\nlocal function shine(character, big: boolean): boolean\n\tlocal h = Calm.Of(character)\n\tif h then if big then h:Burst() else h:Pulse() end end\n\treturn true\nend\nfunction Kit.Rep(character, set, api) if lightOnly then return shine(character, false) end return ask(character, api, true, 1) end\nfunction Kit.Critical(character, set, api, isLocal) if lightOnly then return shine(character, true) end return ask(character, api, isLocal ~= false, 3) end\nfunction Kit.Finish(character, set, api)\n\tif lightOnly then return shine(character, true) end\n'},
})
patch(Srv.ProfileService,{{'of = #Auras.List }','of = aurasOf() }'}})
do local s=Srv.ProfileService local src=s.Source local a=src:find("local function count",1,true) or src:find("function ProfileService.",1,true) assert(a) 
 src=src:sub(1,a-1)..'-- how many auras there are to collect (27 Dec: a limited one whose offer has not started yet does not count)\nlocal function aurasOf(): number\n\tlocal ByKey, n = require(game:GetService("ReplicatedStorage").Shared.Config.Limiteds).ByKey, 0\n\tfor _, aura in ipairs(Auras.List) do\n\t\tlocal item = aura.unlock and aura.unlock.type == "limited" and ByKey[aura.unlock.key]\n\t\tif not (item and item.startsAt == math.huge) then n += 1 end\n\tend\n\treturn n\nend\n'..src:sub(a)
 s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) out[#out+1]="Profile "..tostring(S:GetEditorSource(s)==src).." auras local before: "..tostring((src:find("local Auras",1,true) or 1e9)<a) out[#out+1]=src:sub(a-120,a+60) end
patch(Srv.LimitedService,{
 {'\tif not item or not store then return nil end\n\tlocal outcome, serial\n','\tif not item or not store or item.startsAt == math.huge then return nil end -- (27 Dec) an offer that is switched off sells nothing: Roblox pays the money back\n\tlocal outcome, serial\n'},
 {'\tif not item or not store or not PlayerData.Get(player) then return false end\n\tpurchaseId = tostring(purchaseId or "")\n','\tif not item or not store or not PlayerData.Get(player) then return false end\n\tif item.startsAt == math.huge then return false end -- (27 Dec) switched off: nothing is given, Roblox pays the money back\n\tpurchaseId = tostring(purchaseId or "")\n'},
})
return table.concat(out,"\n")

-- ==================== next patch ====================
-- 2026-12-27T15:57:51.338Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService") local out={}
local s=RS.Tools.GymArcCheck local src=s.Source
local function r(a1,b1) local a,b=src:find(a1,1,true) assert(a,a1:sub(1,50)) assert(not src:find(a1,b+1,true),"twice") src=src:sub(1,a-1)..b1..src:sub(b+1) end
r('\t\tlocal out = { light = rate(), line = 1 }\n','\t\tlocal out = { light = rate(), line = 1 }\n\t\tdo\n\t\t\tlocal okC, C = pcall(function() return require(ReplicatedStorage.Shared.VFX.CalmAura) end)\n\t\t\tlocal h = okC and C.Of(c)\n\t\t\tout.why = string.format("camera %.1f from the head, %s", (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude, if h then "light built, hidden " .. tostring(h._hidden) .. ", lod " .. h._lod .. ", body see-through " .. c.UpperTorso.LocalTransparencyModifier else "no light built")\n\t\tend\n')
r('look .. ": no light round the body")','look .. ": no light round the body (" .. g.why .. ")")')
r('\t\ttask.wait(0.5)\n\t\tplayer.CameraMinZoomDistance = zoom\n\t\tplayer:SetAttribute("AuraPreview", nil)','\t\tlocal t1 = os.clock()\n\t\trepeat task.wait(0.2) until (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude > 8 or os.clock() - t1 > 4\n\t\tplayer.CameraMinZoomDistance = zoom\n\t\tplayer:SetAttribute("AuraPreview", nil)')
s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) return #src

-- ==================== next patch ====================
-- 2026-12-27T16:00:48.392Z
local RS=game.ReplicatedStorage local S=game:GetService("ScriptEditorService")
local s=RS.Tools.GymArcCheck local src=s.Source
local function r(a1,b1) local a,b=src:find(a1,1,true) assert(a,a1:sub(1,50)) assert(not src:find(a1,b+1,true),"twice") src=src:sub(1,a-1)..b1..src:sub(b+1) end
r('\t\ttask.wait(3)\n\t\tout.first = rate()\n','\t\tlocal t2 = os.clock() -- (a scene at the end of the tutorial may hold the camera for some seconds)\n\t\trepeat task.wait(0.2) until (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude < 1.5 or os.clock() - t2 > 9\n\t\ttask.wait(0.6)\n\t\tout.first = rate()\n')
r('\t\trepeat task.wait(0.2) until (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude > 8 or os.clock() - t1 > 4\n','\t\trepeat task.wait(0.2) until (workspace.CurrentCamera.CFrame.Position - c.Head.Position).Magnitude > 8 or os.clock() - t1 > 9\n')
s.Source=src pcall(function() S:UpdateSourceAsync(s,function() return src end) end) return #src