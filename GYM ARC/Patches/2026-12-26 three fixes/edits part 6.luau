-- 27 Dec, on v5094, saved as v5102. Seven steps, each was run on its own in Edit (every step has its own locals). Don't run them again.

--======== part5f
--PATCH part5f
local SES=game:GetService("ScriptEditorService") local G=game.ServerScriptService.Server.GymGoerService local src=G.Source
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
once("local function loop(state, all)\n",[==[
-- (26 Dec) an error in one turn must not end his loop for good (he would stand there for ever and keep a machine reserved)
local function try(state, turn, ...)
	local ok, done = pcall(turn, state, ...)
	if ok then return done end
	warn("[GymGoerService]", state.npc.Name, done)
	for model, npc in pairs(reserved) do if npc == state.npc then reserved[model] = nil end end
	state.walking = false
	return false
end

local function loop(state, all)
]==])
local a=string.find(src,"\t\t\tlocal roll = rng:NextNumber()\n\t\t\tlocal done\n",1,true) assert(a) local e=string.find(src,"\t\t\tstate.free = true\n\t\t\ttask.wait(done and",a,true) assert(e)
local mid=string.sub(src,a,e-1)
for _,p in ipairs({{"cornerStand(state)","try(state, cornerStand)"},{"arenaStand(state)","try(state, arenaStand)"},{"train(state)","try(state, train)"},{"goToSpot(state, \"Water\")","try(state, goToSpot, \"Water\")"},{"chat(state, all)","try(state, chat, all)"},{"poseNow(state)","try(state, poseNow)"},{"goToSpot(state, \"Rest\")","try(state, goToSpot, \"Rest\")"}}) do local x,y=string.find(mid,"done = "..p[1],1,true) assert(x,p[1]) mid=string.sub(mid,1,x-1).."done = "..p[2]..string.sub(mid,y+1) end
src=string.sub(src,1,a-1)..mid..string.sub(src,e)
assert(loadstring(src)) SES:UpdateSourceAsync(G,function() return src end) if G.Source~=src then G.Source=src end return #src

--======== part6a
--PATCH part6a
local SES=game:GetService("ScriptEditorService") local S=game.ReplicatedStorage.Shared local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(s) assert(loadstring(src),s.Name) SES:UpdateSourceAsync(s,function() return src end) if s.Source~=src then s.Source=src end end
local D=S.VFX.DragonAura src=D.Source
local x=string.find(src,"\tif r.neckUp then -- the neck climbs in front",1,true) local y=string.find(src,"\tlocal pts, dist = {}, {}\n",x,true) assert(x and y)
src=string.sub(src,1,x-1)..[==[
	if r.neckUp then
		-- (27 Dec, owner on the October body: "This is bad": his neck stuck out sideways, the tail star floated) he lies close:
		-- his head beside the player's own head and never in front of the face (hx: head or hat, then his cheek), the body round
		-- the back of the neck on the shoulders, the tail down the front of the other shoulder. No torso width in it any more:
		-- the box round the big torso says nothing about where the shoulders are
		local hx = math.max(r.headH * 0.62, (r :: any).hatOut or 0) + 0.95 * r.scale + 0.1
		local hz = d.headZ
		local y = d.shoulder + br * 0.6 + breath
		ctrl = {
			Vector3.new(hx + swayX * 0.5, y + 0.55 + bobY, hz - 0.35),
			Vector3.new(hx, y + 0.2 + bobY * 0.5, hz + 0.05),
			Vector3.new(hx * 0.95, y, hz + 0.75),
			Vector3.new(hx * 0.55, y, zn),
			Vector3.new(0, y - 0.05, zn + 0.1),
			Vector3.new(-hx * 0.6, y, zn),
			Vector3.new(-hx * 0.98, y, hz + 0.6),
			Vector3.new(-hx * 1.0, y - 0.05, hz - 0.4),
			Vector3.new(-hx * 0.98 + 0.05 * flick, y - 0.75, zf * 0.8 - br * 0.6),
			Vector3.new(-hx * 0.9 + 0.12 * math.sin(t * 2.3 - 0.9), y - 2.1, zf - br * 0.55),
			Vector3.new(-hx * 0.8 + 0.2 * math.sin(t * 2.3 - 1.2), y - 3.4, zf - br * 0.45),
		}
	end
]==]..string.sub(src,y)
once("\t\tr.dr = { part = tp,",[==[
		-- (the shoulder line: a little over the bottom of the head, where the neck goes into it)
		local isHead = hd and hd:IsA("BasePart")
		local headZ = if isHead then (tinv * hd.CFrame).Z else 0
		local under = if isHead then (tinv * hd.CFrame).Y - hd.Size.Y / 2 else thi.Y
		r.dr = { headZ = headZ, shoulder = math.min(thi.Y, under + 0.25), part = tp,]==])
once("1, 1.35) end -- v7: longer on wide shoulders, so the tail still drapes","1, 1.12) end -- v7: longer on wide shoulders, so the tail still drapes (27 Dec: was up to 1.35)")
put(D)
src=S.VFX.PolarisCompassXmas.Source once("back = 1.9, down = 0.4","back = 1.1, down = 0.4") once("the compass rides the upper torso, 1.9 studs off the back","the compass rides the upper torso, 1.1 studs off the back (27 Dec: was 1.9, on the deep October chest it hung far behind him)") put(S.VFX.PolarisCompassXmas)
src=S.UI.LimitedLive.Source
once("\tif self.items.fists then\n\t\tfor _, n in ipairs({ \"LeftHand\", \"RightHand\" }) do\n\t\t\tlocal a = body:FindFirstChild(n)\n\t\t\tif a then corners(a.CFrame, a.Size * 1.5, pts) end\n\t\tend\n\tend","\tfor _, n in ipairs({ \"LeftHand\", \"RightHand\" }) do -- (27 Dec: always, so no hand is cut off)\n\t\tlocal a = body:FindFirstChild(n)\n\t\tif a then corners(a.CFrame, a.Size * (if self.items.fists then 1.5 else 1.1), pts) end\n\tend")
once("-- head and hat, the dragon's head and, with the fists on, both hands always fit","-- head and hat, the dragon's head and both hands always fit")
put(S.UI.LimitedLive)

--======== part6b
--PATCH part6b
local SES=game:GetService("ScriptEditorService") local S=game.ReplicatedStorage.Shared local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(s) assert(loadstring(src),s.Name) SES:UpdateSourceAsync(s,function() return src end) if s.Source~=src then s.Source=src end end
src=S.Gear.Source
once("-- (measured on the 25 shapes: front 1.25 to 1.6 half depths, back 1)","-- (27 Dec: measured again on the October body's meshes at belt height: its lower back reaches 1 (small) to 1.75 (size 25) half depths behind, the belt sank into it)")
once("local front = if def.thin then 1.33 + 0.3 * deep else 1.34 + 0.65 * deep","local front = if def.thin then 1.33 + 0.3 * deep else math.max(1.2, 1.2 + 0.45 * deep)\n\t\t\tlocal back = math.max(1.06, (if def.thin then 1.03 else 1.08) + 1.08 * deep)")
once("w, d = size.X * 1.1, size.Z * (front + 1.06) / 2","w, d = size.X * math.max(1.1, 1.06 + 0.26 * deep), size.Z * (front + back) / 2")
once("size.Z * (front - 1.06) / 4)","size.Z * (front - back) / 4)")
once("local h = if def.thin then math.max(w * 0.095, 0.12) else w * 0.45 --","local h = if def.thin then math.max(w * 0.095, 0.12) else math.min(w, size.X * 1.1) * 0.45 --")
once("local h = s.Y * (if def.low then 0.14 else 0.40)","local deepR = if body:GetAttribute(\"NewBody\") then s.Z * 1.06 else r -- (27 Dec) a big forearm is wider than deep\n\t\tlocal h = s.Y * (if def.low then 0.14 else 0.40)")
once("return CFrame.new(mid.X, y, mid.Z), Vector3.new(r, h, r)\n\telseif def.fit == \"knee\"","return CFrame.new(mid.X, y, mid.Z), Vector3.new(r, h, deepR)\n\telseif def.fit == \"knee\"")
put(S.Gear)
src=S.VFX.PolarisCompassXmas.Source once("back = 1.1, down = 0.4","back = 0.65, down = 0.4") once("1.1 studs off the back (27 Dec","0.65 studs off the back (27 Dec") put(S.VFX.PolarisCompassXmas)
return "ok"

--======== part6c
--PATCH part6c
local SES=game:GetService("ScriptEditorService") local S=game.ReplicatedStorage.Shared local V=game.ServerScriptService.Server local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(s) assert(loadstring(src),s.Name) SES:UpdateSourceAsync(s,function() return src end) if s.Source~=src then s.Source=src end end
src=S.Gear.Source
once("math.max(1.2, 1.2 + 0.45 * deep)","1.34 + 0.6 * deep") once("(if def.thin then 1.03 else 1.08) + 1.08 * deep","(if def.thin then 1.03 + 1.08 * deep else 1.1 + 1.2 * deep)") put(S.Gear)
src=V.LimitedService.Source
once("-- what every client sees\nlocal function show(",[==[
-- (27 Dec) no offer running = no stand: it goes away by itself when the last one ends (it used to stay with "Over" on it) and
-- comes back when a new one starts
local STANDS = { "NorthStarStand", "NorthStarStandV6" }
local function stand()
	local on = testOn()
	for _, item in ipairs(Limiteds.List) do on = on or Limiteds.InWindow(item, now()) end
	local gym, store = Workspace:FindFirstChild("Gym"), game:GetService("ServerStorage")
	if not gym then return end
	for _, name in ipairs(STANDS) do
		local model = gym:FindFirstChild(name) or store:FindFirstChild(name)
		local home = if on then gym else store
		if model and model.Parent ~= home then model.Parent = home end
	end
end
-- what every client sees
local function show(]==])
once("\tfor _, item in ipairs(Limiteds.List) do show(item, 0, item.stock) end\n\t-- (8 Dec) Studio-only","\tfor _, item in ipairs(Limiteds.List) do show(item, 0, item.stock) end\n\tpcall(stand)\n\ttask.spawn(function() while task.wait(5) do pcall(stand) end end)\n\t-- (8 Dec) Studio-only")
put(V.LimitedService)
src=V.MirrorService.Source
once("look = workspace.Gym.NorthStarStand.Mannequin:GetAttribute(\"MuscleG\")","look = (workspace.Gym:FindFirstChild(\"NorthStarStand\") or game:GetService(\"ServerStorage\").NorthStarStand).Mannequin:GetAttribute(\"MuscleG\")") put(V.MirrorService)
src=S.UI.LimitedShop.Source
once("local function attr(key, field)",[==[
-- (27 Dec) the offer is over: its page doesn't open any more and an open one closes (it stood there with nothing to buy)
local function over(drop: string?): boolean
	local now = Workspace:GetServerTimeNow()
	for _, it in ipairs(drop and itemsOf(drop) or {}) do if Limiteds.InWindow(it, now) then return false end end
	return true
end
local function attr(key, field)]==])
once("\t\tif #list == 0 then return false end\n\t\tlocal function rank(it)","\t\tif #list == 0 or over(drop) then return false end\n\t\tlocal function rank(it)")
once("if string.sub(name, 1, 8) == \"Limited_\" then page.paint() end end","if string.sub(name, 1, 8) ~= \"Limited_\" then return end if set[1] and over(set[1].drop or set[1].key) then LimitedShop.Close() else page.paint() end end")
put(S.UI.LimitedShop)
local ST=game.StarterPlayer.StarterPlayerScripts.StoreClient src=ST.Source
once("return serial == nil and state ~= \"on\" and state ~= \"soldout\" and state ~= \"ended\"","return serial == nil and state ~= \"on\" and state ~= \"soldout\" -- (27 Dec: an ended one is gone from the shop too; owners keep their card)")
once("if ok and type(LimitedShop) == \"table\" then LimitedShop.Open(lim.key) return end","if ok and type(LimitedShop) == \"table\" and LimitedShop.Open(lim.key) then return end -- (over: an owner's card is picked like any other)")
put(ST)
-- the checks
local C=game.ReplicatedStorage.Tools.GymArcCheck src=C.Source
once("\ttable.insert(B, { \"roam\", 150, false, function(b)",[==[
	-- (27 Dec, owner: "This is bad") what is worn fits the body: the North Star dragon close beside the head, never before the face,
	-- his star on the back, and a belt that goes round the back too (the lower back's depth measured on the body's meshes)
	table.insert(B, { "wear", 60, false, function(b)
		ready(1)
		local Limited = require(game:GetService("ServerScriptService").Server.LimitedService)
		local Cosmetics = require(game:GetService("ServerScriptService").Server.CosmeticService)
		local had = player:GetAttribute("Limited_NorthStar") ~= nil
		if not had then Limited.AdminGive(player, "NorthStar") end
		pcall(Cosmetics.Grant, player, "BeltRed", true)
		for _, size in ipairs({ { 0, 1 }, { 12, 1.3 }, { 25, 1.73 } }) do
			b.at = "Growth Spurt " .. size[1]
			admin:Invoke("spurts", player.Name, size[1])
			task.wait(5)
			local g = must(ask(6, "wear"))
			b.want(g.belt and g.belt >= size[2], string.format("size %d: the belt's back reaches %s, the lower back %.2f: it sinks in", size[1], tostring(g.belt), size[2]))
			b.want(g.dragon and g.dragon.X <= 2.1, string.format("size %d: the dragon's head is %s to the side | at most 2.1", size[1], tostring(g.dragon and g.dragon.X)))
			b.want(g.dragon and (g.dragon.X >= 1.1 or g.dragon.Z > 0), string.format("size %d: the dragon's head is before the face (%s)", size[1], tostring(g.dragon)))
			b.want(g.star and g.star <= 1.1, string.format("size %d: the star hangs %s behind the back | at most 1.1", size[1], tostring(g.star)))
			b.note(string.format("%d: belt %.2f, dragon %.1f aside, star %.1f off", size[1], g.belt or -1, g.dragon and g.dragon.X or -1, g.star or -1))
		end
		if not had then Limited.AdminTake(player, "NorthStar") end
	end })
	-- (27 Dec) an offer that ends leaves nothing behind: no stand, no page, no card for who doesn't own it; a new one brings the stand back
	table.insert(B, { "offer", 60, false, function(b)
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		local gym, old = workspace.Gym, {}
		for _, item in ipairs(Limiteds.List) do old[item] = item.endsAt end
		local function ends(inSeconds: number)
			local t = os.time() + inSeconds
			for item in pairs(old) do item.endsAt = t end
			must(ask(4, "offerEnds", t))
		end
		local function standIs(on: boolean): boolean
			return waitFor(14, function() return (gym:FindFirstChild("NorthStarStand") ~= nil) == on and (gym:FindFirstChild("NorthStarStandV6") ~= nil) == on end)
		end
		ends(3600)
		b.want(standIs(true), "an offer runs, but its stand isn't there")
		must(ask(4, "offerPage"))
		ends(-5)
		b.want(standIs(false), "the offer is over, but its stand is still there")
		b.want(waitFor(30, function() return ReplicatedStorage:GetAttribute("Limited_NorthStar_State") == "ended" end), "the state isn't \"ended\" 30 s after the end")
		task.wait(1)
		local g = must(ask(8, "offerLeft"))
		b.want(not g.open, "the page of the offer is still open after its end")
		b.want(not g.opens, "the page of the offer can still be opened after its end")
		b.want(player:GetAttribute("Limited_NorthStar") ~= nil or #g.cards == 0, "still in the shop: " .. table.concat(g.cards, ", "))
		for item, t in pairs(old) do item.endsAt = t end
		ask(4, "offerEnds", nil)
	end })
	table.insert(B, { "roam", 150, false, function(b)]==])
once("\tfunction do_.faces()",[==[
	function do_.wear()
		local c = player.Character
		local torso, low, head = c.UpperTorso, c.LowerTorso, c.Head
		local out: any = {}
		local belt = c:FindFirstChild("GearBelt", true)
		local ring = belt and belt:FindFirstChild("Belt_Leather")
		if ring then out.belt = (low.CFrame:PointToObjectSpace(ring.Position).Z + ring.Size.Z / 2) / (low.Size.Z / 2) end
		local function nearest(name: string): BasePart?
			local best, dist = nil, 12
			for _, folder in ipairs({ "DragonFX", "AuraLocal" }) do
				for _, p in ipairs(workspace:FindFirstChild(folder) and workspace[folder]:GetDescendants() or {}) do
					if p.Name == name and p:IsA("BasePart") and (p.Position - torso.Position).Magnitude < dist then best, dist = p, (p.Position - torso.Position).Magnitude end
				end
			end
			return best
		end
		local dragon, star = nearest("Head"), nearest("NSC_StarMain")
		if dragon then
			local p = torso.CFrame:PointToObjectSpace(dragon.Position) - torso.CFrame:PointToObjectSpace(head.Position)
			out.dragon = Vector3.new(math.abs(p.X), p.Y, p.Z)
		end
		if star then out.star = torso.CFrame:PointToObjectSpace(star.Position).Z - torso.Size.Z / 2 end
		return out
	end
	local offerOld = nil
	function do_.offerEnds(t: number?)
		local Limiteds = require(ReplicatedStorage.Shared.Config.Limiteds)
		if not offerOld then offerOld = {} for _, item in ipairs(Limiteds.List) do offerOld[item] = item.endsAt end end
		for item, was in pairs(offerOld) do item.endsAt = t or was end
		return true
	end
	function do_.offerPage() return { open = require(ReplicatedStorage.Shared.UI.LimitedShop).Open("NorthStar") } end
	function do_.offerLeft()
		local Shop = require(ReplicatedStorage.Shared.UI.LimitedShop)
		local out = { open = Shop.IsOpen(), opens = Shop.Open("NorthStar") == true, cards = {} }
		if out.open or out.opens then Shop.Close() end
		for _, d in ipairs(player.PlayerGui:GetDescendants()) do
			if d:IsA("GuiObject") and d.Name == "Aura_NorthStar" and d.Visible then table.insert(out.cards, d:GetFullName()) end
		end
		return out
	end
	function do_.faces()]==])
put(C)
local o={} for _,p in ipairs({{game.StarterPlayer,"skat"},{S,"NoSkat"},{S,"NO SKAT"}}) do for _,s in ipairs(p[1]:GetDescendants()) do if s:IsA("LuaSourceContainer") then local n=0 for l in (s.Source.."\n"):gmatch("(.-)\n") do n+=1 if l:lower():find("no skat") or l:lower():find("skate outside") or l:find("not in here") then table.insert(o,s.Name..n..": "..l:sub(1,200)) end end end end end
return "ok\n"..table.concat(o,"\n"):sub(1,2500)

--======== part6d
--PATCH part6d
local SES=game:GetService("ScriptEditorService") local S=game.ReplicatedStorage.Shared local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(s) assert(loadstring(src),s.Name) SES:UpdateSourceAsync(s,function() return src end) if s.Source~=src then s.Source=src end end
local C=game.ReplicatedStorage.Tools.GymArcCheck src=C.Source
once("\t\t\tlocal g = must(ask(6, \"wear\"))\n","\t\t\tlocal g = must(ask(6, \"wear\"))\n\t\t\tfor _ = 1, 8 do if g.dragon and g.star and g.belt then break end task.wait(1) g = must(ask(6, \"wear\")) end -- (after a new body the dragon is built again)\n")
once("if d:IsA(\"GuiObject\") and d.Name == \"Aura_NorthStar\" and d.Visible then table.insert(out.cards, d:GetFullName()) end",[==[if not (d:IsA("GuiObject") and d.Name == "Aura_NorthStar") then continue end
			local up: any, seen = d, true
			while up and up ~= player.PlayerGui do
				if (up:IsA("GuiObject") and not up.Visible) or (up:IsA("LayerCollector") and not up.Enabled) then seen = false end
				up = up.Parent
			end
			if seen then table.insert(out.cards, d:GetFullName()) end]==])
once("\t\tif out.open or out.opens then Shop.Close() end\n","\t\tif out.open or out.opens then Shop.Close() end\n\t\trequire(ReplicatedStorage.Shared.UI.UIBus).OpenShop:Fire(\"Auras\")\n\t\ttask.wait(1.5)\n")
once("\t\t\tif seen then table.insert(out.cards, d:GetFullName()) end\n\t\tend\n","\t\t\tif seen then table.insert(out.cards, d:GetFullName()) end\n\t\tend\n\t\trequire(ReplicatedStorage.Shared.UI.UIBus).CloseAllPanels:Fire()\n")
put(C)

--======== part6e
--PATCH part6e
local SES=game:GetService("ScriptEditorService") local S=game.ReplicatedStorage.Shared local src
local function once(a,t) local x,y=string.find(src,a,1,true) assert(x,"no "..a) assert(not string.find(src,a,y+1,true),"twice "..a) src=string.sub(src,1,x-1)..t..string.sub(src,y+1) end
local function put(s) assert(loadstring(src),s.Name) SES:UpdateSourceAsync(s,function() return src end) if s.Source~=src then s.Source=src end end
local SB,DO for _,d in ipairs(game.StarterPlayer:GetDescendants()) do if d.Name=="StageBodyClient" then SB=d end end DO=S.DarkOutfit
src=DO.Source
once("DarkOutfit.Shoes = ","DarkOutfit.Trunk = Color3.fromRGB(66, 66, 70) -- (27 Dec, owner: \"from top view, the shirt isnt there\") the tank's picture has no cloth on top of the shoulders\nDarkOutfit.Shoes = ")
once("\tif drawn ~= long then character:SetAttribute(\"LongPantsDrawn\"",[==[	-- (27 Dec) the trunk under the tank is cloth too: the picture's bare places (shoulders, neckline) show the top's grey, not skin. Only with the
	-- game's own tank (a bought gym fit keeps its look), not under a skin. Attribute TopOff = true on this module: as before.
	local trunk, tank = character:FindFirstChild("UpperTorso"), character:FindFirstChildOfClass("Shirt")
	if trunk and trunk:IsA("BasePart") and not trunk:FindFirstChild("BodySkin") then
		local cloth = long and tank ~= nil and tank.Name ~= "GymArcFit" and not script:GetAttribute("TopOff")
		if cloth then
			if trunk.Color ~= DarkOutfit.Trunk and not (drawn and DarkOutfit.Tinted[trunk]) then trunk.Color = DarkOutfit.Trunk end
		elseif skin and trunk.Color == DarkOutfit.Trunk then
			trunk.Color = skin
		end
	end
	if drawn ~= long then character:SetAttribute("LongPantsDrawn"]==])
put(DO)
src=SB.Source
once("for n in pairs(PANTS_PARTS) do st.baseColor[n] = nil end end","for n in pairs(PANTS_PARTS) do st.baseColor[n] = nil end st.baseColor.UpperTorso = nil end")
put(SB)
local C=game.ReplicatedStorage.Tools.GymArcCheck src=C.Source
once("require(ReplicatedStorage.Shared.UI.UIBus).CloseAllPanels:Fire()\n\t\treturn out","require(ReplicatedStorage.Shared.UI.UIBus).CloseAllPanels()\n\t\treturn out")
once("\t\tlocal out: any = {}\n\t\tlocal belt = c:FindFirstChild(\"GearBelt\", true)","\t\tlocal out: any = { bareTop = torso.Color == head.Color }\n\t\tlocal belt = c:FindFirstChild(\"GearBelt\", true)")
once("\t\t\tb.want(g.belt and g.belt >= size[2]","\t\t\tb.want(not g.bareTop, string.format(\"size %d: no shirt seen from above, the shoulders are bare\", size[1]))\n\t\t\tb.want(g.belt and g.belt >= size[2]")
once("then through += 1 break end","then through += 1 hit[box.model.Name .. \" on the way to \" .. machines[i].Name] = true break end")
once("local points, through, noWay = 0, 0, 0\n","local points, through, noWay = 0, 0, 0\n\t\tlocal hit: { [string]: boolean } = {}\n")
once("string.format(\"ways go through machines: %d of %d points\", through, points))","(function() local t = {} for k in pairs(hit) do table.insert(t, k) end return string.format(\"ways go through machines: %d of %d points: %s\", through, points, table.concat(t, \", \")) end)())")
put(C) return "ok"

--======== part6f
--PATCH part6f
local SES=game:GetService("ScriptEditorService") local s=game.ReplicatedStorage.Shared.DarkOutfit
local x,n=string.gsub(s.Source,"Trunk = Color3.fromRGB%(66, 66, 70%)","Trunk = Color3.fromRGB(82, 82, 86)") assert(n==1) assert(loadstring(x)) SES:UpdateSourceAsync(s,function() return x end) if s.Source~=x then s.Source=x end
