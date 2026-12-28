import json,re,collections
def R(p): return open(p,encoding="utf-8",newline="").read()
def W(p,s,nl): open(p,"w",encoding="utf-8",newline="").write(s.replace("\n",nl))
def L(p): s=R(p); return s.replace("\r\n","\n"),("\r\n" if "\r\n" in s else "\n")
def one(s,a,b): assert s.count(a)==1,(s.count(a),a[:80]); return s.replace(a,b)
# bank
p="tools/sound/bank_events.json"; raw=R(p); d=json.loads(raw)
old=["GunLight","GunHeavy","GunHitLight","GunHitHeavy","GunReload","GunReloadHeavy"]
json.dump({k:d[k] for k in old},open("tools/guns/real28/old_bank_events.json","w",encoding="utf-8"),indent=1,ensure_ascii=False)
for k in old: del d[k]
ind=re.search(r"\n( +)\"",raw); W(p,json.dumps(d,indent=len(ind[1]) if ind else None,ensure_ascii=False)+("\n" if raw.endswith("\n") else ""),"\n")
p="src/shared/SoundBank.lua"; s,nl=L(p)
i=s.index("\tGunLight = {"); j=s.index("\tRobStart = {"); s=s[:i]+s[j:]
rows=L("tools/guns/real28/sound_rows.lua")[0]; rows=rows[rows.index("return {\n")+9:]; rows=rows[:rows.index("\n}\n")+1]
s=one(s,"\t-- bank>>\n","\t-- bank>>\n\n\t-- (28 Dec, owner: \"if a sound is from real life, then find the real life audio\") the guns, stun gun and handcuffs, by hand:\n\t-- tools/guns/real28/sound_rows.lua, vault \"City Legends/Guns against the real ones/sounds.md\"\n"+rows)
W(p,s,nl)
# data
p="src/shared/GunData.lua"; s,nl=L(p)
add={"kite":'away = "GunLightAway", shell = "GunShell", steps = { { 0.55, "GunMagIn" }, { 0.95, "GunSlide" } }',
"monsoon":'away = "GunHeavyAway", shell = "GunShellHeavy", drawn = "GunDrawLong", steps = { { 0.45, "GunReloadHeavy" }, { 0.9, "GunReloadHeavy" }, { 1.35, "GunReloadHeavy" }, { 1.8, "GunPump" } }',
"cicada":'away = "GunFastAway", shell = "GunShell", drawn = "GunDrawLong", tail = "GunFastTail", steps = { { 0.8, "GunMagInFast" }, { 1.4, "GunBoltFast" } }',
"padauk":'away = "GunFarAway", shell = "GunShell", drawn = "GunDrawLong", steps = { { 1, "GunMagInFar" }, { 1.75, "GunBoltFar" } }'}
for g,t in add.items():
    m=re.search(r"\n\t\t%s = \{.*\},"%g,s); l=m[0]; assert l.endswith(" },"),l[-40:]; s=s.replace(l,l[:-3]+",\n\t\t\t"+t+" },")
s=one(s,"		-- shot, hit, load = its sounds (Config.Sounds)\n","		-- shot, hit, load = its sounds (Config.Sounds). SoundBank only: away = the shot from far off, shell = the case on the ground,\n		-- drawn = it comes out, tail = the street after a burst, steps = the reload after `load`: { s, sound }\n")
W(p,s,nl)
# client
p="src/client/GunsClient.lua"; s,nl=L(p)
s=one(s,"local function looks(who: Player,","""local lastShot: { [Player]: number } = {} -- (the street answers after the last shot of a burst)
-- the reload, step by step, as long as that gun is still in hand
local function steps(id: string)
	Audio.play(G.Guns[id].load, 0.4)
	for _, step in G.Guns[id].steps or {} do
		task.delay(step[1], function()
			if (if Driving.isDriving() then current else gunOut()) == id then
				SoundPlay.play(step[2], 0.4)
			end
		end)
	end
end
local function looks(who: Player,""")
s=one(s,"""	local shot = gun.shot
	local at =""","""	local far = who ~= player and gun.away and (camera().CFrame.Position - from).Magnitude > 110 and SoundPlay.has(gun.away)
	local shot = if far then gun.away else gun.shot
	local at =""")
s=one(s,"""	if gun.pump and (who""","""	if gun.shell and who == player then
		task.delay((gun.pump or 0) + 0.5, SoundPlay.play, gun.shell, 1)
	end
	if gun.tail then
		local mine = os.clock()
		lastShot[who] = mine
		task.delay(gun.gap * 1.5, function()
			if lastShot[who] == mine then
				lastShot[who] = nil
				SoundPlay.play(gun.tail, gun.volume, 1, at)
			end
		end)
	end
	if gun.pump and (who""")
s=one(s,"		Audio.play(gun.load, 0.4)\n","		steps(id)\n")
s=one(s,"		Audio.play(G.Guns[id].load, 0.4)\n		task.delay(G.Guns[id].reload, paintBar)","		steps(id)\n		task.delay(G.Guns[id].reload, paintBar)")
s=one(s,"""	local to: Vector3
	if a then""","""	local to: Vector3
	local wall: Enum.Material? = nil -- (what a shot that aims at nobody hits)
	if a then""")
s=one(s,"		to = if hit then hit.Position else origin + dir * 200\n","		to = if hit then hit.Position else origin + dir * 200\n		wall = if hit then hit.Material else nil\n")
s=one(s,"		sparks(to, id == \"monsoon\")\n","		sparks(to, id == \"monsoon\")\n		if wall then\n			SoundPlay.play(ON[wall] or \"GunOnWall\", 0.5, 1, to)\n		end\n")
s=one(s,"local function shoot(inCar: boolean)","""local ON = {
	[Enum.Material.Glass] = "GunOnGlass",
	[Enum.Material.Metal] = "GunOnMetal",
	[Enum.Material.DiamondPlate] = "GunOnMetal",
	[Enum.Material.CorrodedMetal] = "GunOnMetal",
}
-- FIRE pressed on foot: a click while it is loading
local function squeeze()
	firing = true
	local id = gunOut()
	if id and G.Guns[id].steps and os.clock() < (readyAt[id] or 0) then
		SoundPlay.play("GunEmpty", 0.4)
	end
end
local function shoot(inCar: boolean)""")
s=one(s,"""else "GunDraw", 0.35)""","""else G.Guns[id].drawn or "GunDraw", 0.35)""")
a,b=s.split("local loading = false\n",1) if s.count("local loading = false\n")==1 else (None,None)
b=b.replace("			firing = true\n","			squeeze()\n").replace("				firing = true\n","				squeeze()\n"); s=a+"local loading = false\n"+b
W(p,s,nl)
