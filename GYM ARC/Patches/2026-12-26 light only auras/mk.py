import glob,os,re
P='WORK_FOLDER/';RS='game:GetService("ReplicatedStorage").Shared';
def f(n):return max(glob.glob(P+n+'~*.luau'),key=lambda p:-int(re.search(r'~(\d+)',p)[1]))   # the lower number = the live copy, the higher the older snapshot
Q=[
('GlowUI','S.Config.GlowUI','	MyBody = false,\n','	AuraLight = false, -- (26 Dec, owner "Yes, only light") the six auras with solid parts are light alone (Shared/VFX/LightAura). Off = the auras as they were. Studio: TestAuraLight\n	MyBody = false,\n'),
('AuraVFX','S.VFX.AuraVFX','	-- (22 Dec, "LOADED") a look with its own 3D back piece','''	-- (26 Dec, owner "Yes, only light") the auras that had solid parts are light alone (same handle API)
	do
		local okA, Light = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end)
		if okA and Light.Use(auraName) then
			local okB, handle = pcall(Light.Build, character, auraName, opts)
			if okB and handle then return handle end
			if not okB then warn("[AuraVFX] LightAura: " .. tostring(handle)) end
		end
	end
	-- (22 Dec, "LOADED") a look with its own 3D back piece'''),
('LoadedAura','S.VFX.LoadedAura','	if LoadedAura.Looks[look] == nil then return false end\n','''	if LoadedAura.Looks[look] == nil then return false end
	do -- (26 Dec) drawn as light alone: no solid back piece on the body, in the roll or on a stand
		local okA, Light = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end)
		if okA and Light.Use(look) then return false end
	end
'''),
('NorthStarFX','S.VFX.NorthStarFX','function NorthStarFX.Build(character: Model, opts)\n','''function NorthStarFX.Build(character: Model, opts)
	do -- (26 Dec, owner "Yes, only light") northern lights and a star of light behind you; the dragon and the star are the buyer's own choice; no floor ring
		local okA, Light = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end)
		if okA and Light.Use("north_star") then
			local okB, handle = pcall(Light.Build, character, "north_star", opts)
			if okB and handle then return handle end
			if not okB then warn("[NorthStarFX] LightAura: " .. tostring(handle)) end
		end
	end
'''),
('PolarisCompass','S.VFX.PolarisCompass','		if sg > 0 then\n			if now - floorAt > 0.25 then','		if sg > 0 and not NOFLOOR then\n			if now - floorAt > 0.25 then'),
('PolarisCompass','S.VFX.PolarisCompass','	local floorAt, floorY = -1, nil\n','	local floorAt, floorY = -1, nil\n	local NOFLOOR = (function() local ok, L = pcall(function() return require(script.Parent:FindFirstChild("LightAura") :: any) end) return ok and L.Use("north_star") end)() -- (26 Dec) no light on the floor\n'),
('DragonAura','S.VFX.DragonAura','local wearing = plr:GetAttribute("Aura") == "NorthStar"\n','local wearing = plr:GetAttribute("Aura") == "NorthStar" and plr:GetAttribute("StarProps") ~= "Off" -- (26 Dec: the owner of the aura may hide the dragon)\n'),
('AuraClient','game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("AuraClient", true)','	other:GetAttributeChangedSignal("PumpedUntil"):Connect(function() refresh(other) end)\n','	other:GetAttributeChangedSignal("PumpedUntil"):Connect(function() refresh(other) end)\n	other:GetAttributeChangedSignal("StarProps"):Connect(function() drop(other) refresh(other) end) -- (26 Dec) North Star: dragon and star shown or hidden\n'),
('PlayerData','game:GetService("ServerScriptService").Server.PlayerData','"myAura", "showBelt"','"myAura", "starProps", "showBelt"'),
('AuraService','game:GetService("ServerScriptService").Server.AuraService','	if player:GetAttribute("Aura") ~= worn then player:SetAttribute("Aura", worn) end\n','''	if player:GetAttribute("Aura") ~= worn then player:SetAttribute("Aura", worn) end
	-- (26 Dec) North Star's dragon and star: their owner's choice (Items > Auras). Nothing chosen = shown, as bought
	local saved = PlayerData.Get(player)
	local props = worn == "NorthStar" and saved and saved.settings and saved.settings.starProps or nil
	if player:GetAttribute("StarProps") ~= props then player:SetAttribute("StarProps", props) end
'''),
('ActionService','game:GetService("ServerScriptService").Server.ActionService','		-- (28 Oct) the Settings height: the body is rebuilt at that height\n','		if settings.starProps ~= nil then require(script.Parent.AuraService).Replicate(player) end -- (26 Dec) North Star: dragon and star shown or hidden\n		-- (28 Oct) the Settings height: the body is rebuilt at that height\n'),
('AuraService','game:GetService("ServerScriptService").Server.AuraService','-- (7 Dec, north-star) STARLIGHT: every player within','AuraService.Replicate = replicateWorn\n\n-- (7 Dec, north-star) STARLIGHT: every player within'),
('InventoryClient','game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true)','fire("SetSettings", { myAura = if v then "On" else "Off" }) end) else nil,\n','''fire("SetSettings", { myAura = if v then "On" else "Off" }) end) else nil,
			chip2 = if on and id == "NorthStar" and AuraLight() then (function() -- (26 Dec) the dragon and the star, shown or hidden
				local props = (data.settings or {}).starProps ~= "Off"
				return { text = if props then "Hide dragon" else "Show dragon", fn = function() fire("SetSettings", { starProps = if props then "Off" else "On" }) end }
			end)() else nil,
'''),
('InventoryClient','game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true)','local function aurasEntries(data)\n','''local function AuraLight(): boolean
	local ok, Light = pcall(function() return require(ReplicatedStorage.Shared.VFX:FindFirstChild("LightAura") :: any) end)
	return ok and Light.Use("north_star")
end
local function aurasEntries(data)
'''),
]
Q+=[('Auras','S.Config.Auras','for id, asset in pairs(Auras.Portraits) do\n','''-- (26 Dec, owner "Yes, only light") the picture of an aura that is light alone shows only that light (0 = not uploaded yet: the older picture stays)
local LIGHT_PORTRAITS = { NorthStar = 0, AlterElements = 0, AlterLegend = 0, CandyCaneAura = 0, BlizzardAura = 0, FairyLightsAura = 0 }
if require(script.Parent.GlowUI).On("AuraLight") then
	for id, asset in pairs(LIGHT_PORTRAITS) do if asset ~= 0 then Auras.Portraits[id] = asset end end
end
for id, asset in pairs(Auras.Portraits) do
'''),
('InventoryClient','game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("InventoryClient", true)','lim.Icon or lim.art, RARITY[rarity] or Colors.Gold,','(if AuraLight() and Auras.ById[lim.aura] then Auras.ById[lim.aura].Icon else nil) or lim.Icon or lim.art, RARITY[rarity] or Colors.Gold,')]
# the lift beat of a North Star wearer drew rings and cracks on the floor: gone too
for sig in('local function ring(folder, ground, diameter, color, peak, dur, speed, delay)\n','local function bloom(folder, ground, diameter, dur, speed, color, strength)\n','local function decal(folder, ground, image, diameter, dur, speed, alpha, grow, hold, up, cool)\n','local function hit(folder, ground, d, dur, speed, strength)\n'):
    Q.append(('NorthStar','S.VFX.LiftKits.NorthStar',sig,sig+'	if noFloor() then return end\n'))
Q.append(('NorthStar','S.VFX.LiftKits.NorthStar','-- a flat, invisible floor plate with','''local function noFloor(): boolean -- (26 Dec) no light on the floor when the aura is light alone
	local ok, Light = pcall(function() return require(ReplicatedStorage.Shared.VFX:FindFirstChild("LightAura") :: any) end)
	return ok and Light.Use("north_star")
end
-- a flat, invisible floor plate with'''))
def long(s):
    n=1
    while ']'+'='*n+']' in s or s.endswith(']'+'='*n):n+=1
    return '['+'='*n+'[\n'+s+']'+'='*n+']'
os.makedirs('new',exist_ok=True);cur={}
for n,w,a,b in Q:
    t=cur.get(n) or open(f(n),encoding='utf8').read();c=t.count(a)
    if c!=1:print('!!',n,c,os.path.basename(f(n)),repr(a[:70]))
    os.makedirs('base',exist_ok=True)
    if n not in cur:open(f'base/{n}.luau','w',encoding='utf8',newline='\n').write(t)
    cur[n]=t.replace(a,b,1)
for n,t in cur.items():open(f'new/{n}.luau','w',encoding='utf8',newline='\n').write(t)
s=open('../la/patch.luau',encoding='utf8').read();tail=s[s.rindex('local src, bad = {}, {}'):]
tail=tail.replace('S.UI.IconMenus:FindFirstChild("LookA")','S.VFX:FindFirstChild("LightAura")').replace('look A is already in','the light auras are already in').replace('m.Parent = n[1], n[2], S.UI.IconMenus','m.Parent = n[1], n[2], S.VFX')
L='-- LIGHT ONLY AURAS (owner 26 Dec 2026: "Yes, only light"). Run in Studio (Edit) through MCP execute_luau. Made by mk.py: exact pieces, each must stand once, else NOTHING is written.\n-- GlowUI.Switch.AuraLight is written OFF. Safe to run twice.\n'
L+='local S = game:GetService("ReplicatedStorage").Shared\nlocal SES = game:GetService("ScriptEditorService")\nlocal PIECES = {\n'+''.join('\t{ function() return %s end, %s, %s },\n'%(w,long(a),long(b)) for n,w,a,b in Q)
L+='}\nlocal NEW = {\n\t{ "LightAura", %s },\n}\n'%long(open('LightAura.luau',encoding='utf8').read())+tail
open('patch.luau','w',encoding='utf8',newline='\n').write(L);print(len(Q),'pieces',len(L)//1024,'KB')
