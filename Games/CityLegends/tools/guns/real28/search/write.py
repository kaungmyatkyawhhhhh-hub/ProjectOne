import json
from build import names
from recipe import E
O=json.load(open('built.json'))
n=lambda v:('%.3f'%v).rstrip('0').rstrip('.')
clean=lambda s:' '.join(s.split())
H='''-- sound_rows.lua (28 Dec 2026): the gun, stun gun and handcuff sounds, in the format of src/shared/SoundBank.lua. Proposal: src/ is untouched.
-- All real recordings from Pro Sound Effects on Roblox, by id. NOBODY HAS LISTENED YET: chosen by the library's own words and by measuring.
-- To put in: 1. take GunLight, GunHeavy, GunHitLight, GunHitHeavy, GunReload and GunReloadHeavy out of tools/sound/bank_events.json and run
--    python tools/sound/make_bank.py write   2. copy the rows below to just after "-- bank>>" in SoundBank.lua   3. the texts at the end
--    of this file (GunData and the few lines of code). Rows marked (new) stay silent until those lines are in.
-- volume: the layer's middle by the old rule (loudest 2 ms), then every take equally loud over 250 Hz (what a phone plays).
-- from / to: the bang itself, measured. Pitch 0.92 to 1.08: SoundPlay does it.
-- Note: https://github is not needed; table and ids to listen to: vault "City Legends/Guns against the real ones/sounds.md"
return {
'''
H=H.replace("-- Note: https://github is not needed; table and ids to listen to: vault","-- The table and the ids to listen to: vault")
TODAY={'GunLight','GunHeavy','GunFast','GunFar','GunHitLight','GunHitHeavy','GunHitFast','GunHitFar','GunReload','GunReloadHeavy','GunReloadFast','GunReloadFar','GunPump','GunDraw','StunShot','StunHit','StunSparks','StunLoad','StunReady','StunSafe','CuffsDraw','CuffsClick','CuffsLock','CuffsSlip'}
r=[]
for k,e in E.items():
    r.append('\t-- '+('' if k in TODAY else '(new) ')+e['why'])
    f=['on = true','level = "%s"'%e.get('level','Feedback')]+['%s = %s'%(x,n(e[x])) for x in('max','gap','ear','near') if x in e]
    r.append('\t%s = { %s, layers = {'%(k,', '.join(f)))
    for l,ts in zip(e['layers'],O[k]):
        r.append('\t\t{ -- '+l['name'])
        for t in ts:
            assert t['vol']<=10,(k,t)
            r.append('\t\t\t{ id = %s, volume = %s, speed = %s, from = %s, to = %s }, -- %s'%(t['id'],n(t['vol']),n(t['speed']),n(t['frm']),n(t['to']),clean(names[t['id']])))
        r.append('\t\t},')
    r.append('\t} },')
D=r'''}

--[[
===== GunData.lua, as text (add to each gun's line; nothing is taken away) =====
kite     away = "GunLightAway", shell = "GunShell",      steps = { { 0.55, "GunMagIn" }, { 0.95, "GunSlide" } }
monsoon  away = "GunHeavyAway", shell = "GunShellHeavy", drawn = "GunDrawLong",
         steps = { { 0.45, "GunReloadHeavy" }, { 0.9, "GunReloadHeavy" }, { 1.35, "GunReloadHeavy" }, { 1.8, "GunPump" } }
cicada   away = "GunFastAway",  shell = "GunShell",      drawn = "GunDrawLong", tail = "GunFastTail",
         steps = { { 0.8, "GunMagInFast" }, { 1.4, "GunBoltFast" } }
padauk   away = "GunFarAway",   shell = "GunShell",      drawn = "GunDrawLong",
         steps = { { 1.0, "GunMagInFar" }, { 1.75, "GunBoltFar" } }
shot, hit and load keep their names. load is the first step (the magazine out, the first shell), steps are seconds after it.

===== GunsClient.lua, the lines that make the new rows heard (not run in a Play) =====
1. looks(): the shot from far away. Instead of `local shot = gun.shot`:
	local cam = workspace.CurrentCamera.CFrame.Position
	local shot = if who ~= player and gun.away and (cam - from).Magnitude > 110 and SoundPlay.has(gun.away) then gun.away else gun.shot
2. looks(), after the shot: the shell, and the street after a burst of the Cicada
	if gun.shell and who == player then
		task.delay(0.5, SoundPlay.play, gun.shell, 1)
	end
	if gun.tail then
		local mine = os.clock()
		lastShot[who] = mine -- (local lastShot: { [Player]: number } = {} above looks)
		task.delay(gun.gap * 1.5, function()
			if lastShot[who] == mine then
				lastShot[who] = nil
				SoundPlay.play(gun.tail, gun.volume, 1, at)
			end
		end)
	end
3. The two places that play gun.load (fire at 0 bullets, and reload()), after it:
	for _, step in gun.steps or {} do -- (in reload(): G.Guns[id].steps)
		task.delay(step[1], function()
			if gunOut() == id then
				SoundPlay.play(step[2], 0.4)
			end
		end)
	end
4. The empty click, where fire stops because it is loading (once a press, not while the finger stays down):
	if t < (readyAt[id] or 0) then SoundPlay.play("GunEmpty", 0.4) end
5. cycle(), out: `"GunDraw"` becomes `G.Guns[id].drawn or "GunDraw"`
6. What a shot that hits no target hits (own shots only; `hit` is the raycast fire already makes):
	local GLASS = { [Enum.Material.Glass] = true }
	local METAL = { [Enum.Material.Metal] = true, [Enum.Material.DiamondPlate] = true, [Enum.Material.CorrodedMetal] = true }
	if hit and not gun.stun then
		SoundPlay.play(if GLASS[hit.Material] then "GunOnGlass" elseif METAL[hit.Material] then "GunOnMetal" else "GunOnWall", 0.5, 1, hit.Position)
	end
]]
'''
open('D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/build/guns28/sound_rows.lua','w',encoding='utf-8',newline='\n').write(H+'\n'.join(r)+'\n'+D)
