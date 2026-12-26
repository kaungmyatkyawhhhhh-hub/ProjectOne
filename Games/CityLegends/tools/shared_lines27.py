"""One-off (26 Dec 2026): the lines the swarm's new scripts need in files other sessions had open.
  python tools/shared_lines27.py        says what fits (writes nothing)      ... write   puts them in
Run it when those sessions have committed; each piece is put in once (a piece that is already there is skipped)."""
import os, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src")
E = [
 ("client/Main.client.lua", [
  ('\tlocal models = ReplicatedStorage:FindFirstChild("CarModels", true)',
   '\t-- (26 Dec) and its own recordings\n\tif ok and type(got) == "table" and got.Claimed ~= false then\n\t\ttask.spawn(Audio.loadCar, got.Selected)\n\tend\n\tlocal models = ReplicatedStorage:FindFirstChild("CarModels", true)'),
  ('startStep("PedHits", function()',
   'startStep("Look27", function()\n\trequire(script.Parent:WaitForChild("Look27")).apply() -- (26 Dec) clear near air, tighter glow, dark patches under people\nend)\nstartStep("PedHits", function()'),
  ('startStep("Chauffeur", ChauffeurClient.init)',
   'startStep("LivingMap", function()\n\trequire(script.Parent:WaitForChild("LivingMap")).start(WorldFx.qualityScale) -- (26 Dec) birds, leaves, wind, night sound\nend)\nstartStep("Chauffeur", ChauffeurClient.init)'),
 ]),
 ("shared/Config.lua", [
  ("ReflectionsLow = 0.8,", "ReflectionsLow = 1,"),
  ("Config.Guns = {", "Config.LivingMap = true -- (26 Dec) birds, leaves, wind, night sound; false = off, the old wind sound plays\nConfig.Guns = {"),
 ]),
 ("shared/ConfigSounds.lua", [
  ('\t\tStreetRoar = "rbxassetid://118487038419336",',
   '\t\tStreetRoar = "rbxassetid://118487038419336",\n\t\tRain = "rbxassetid://9112855439", -- rain on a street (Pro Sound Effects); its volume: client/Weather'),
 ]),
 ("client/GunsClient.lua", [
  ('local Audio = require(script.Parent:WaitForChild("Audio"))\n',
   'local Audio = require(script.Parent:WaitForChild("Audio"))\nlocal SoundPlay = require(script.Parent:WaitForChild("SoundPlay"))\n'),
  ('local lastScare = 0\nlocal function looks(', 'local lastScare = 0\nlocal myGun = "kite" -- (the last one I fired: its hit has its own sound)\nlocal function looks('),
  ('\tAudio.play(if id == "monsoon" then "GunHeavy" else "GunLight", gun.volume * (if who == player then 1 else 0.8), 0.96 + math.random() * 0.08,',
   '\tif who == player then\n\t\tmyGun = id\n\tend\n\t-- (another pitch every shot: 0.92 to 1.08, SoundPlay)\n\tlocal shot = if id == "monsoon" then "GunHeavy" else "GunLight"\n\tAudio.play(shot, gun.volume * (if who == player then 1 else 0.8), if SoundPlay.has(shot) then 1 else SoundPlay.pitch(shot),'),
  ('\t\telse\n\t\t\tAudio.play("tick", 0.35, 1.7)\n\t\tend',
   '\t\telse\n\t\t\tAudio.play("tick", 0.35, 1.7 * SoundPlay.pitch("HitTick"))\n\t\tend\n\t\tSoundPlay.play(if myGun == "monsoon" then "GunHitHeavy" else "GunHitLight", 1, 1, m.at) -- (nothing while the bank has it off)'),
 ]),
 ("client/HandGames.lua", [('hit("RobCrack", 0.9, 0.95 + math.random() * 0.1)', 'hit("RobCrack", 0.9)')]),
 ("client/Minimap.lua", [
  ('local Activities = require(script.Parent:WaitForChild("Activities"))\n',
   'local Activities = require(script.Parent:WaitForChild("Activities"))\nlocal GoalLight = require(script.Parent:WaitForChild("GoalLight"))\n'),
  ('\tif pos and not noBeam then\n',
   '\tif pos and not noBeam and GoalLight.On then\n\t\tGoalLight.set("waypoint", pos)\n\telse\n\t\tGoalLight.clear("waypoint")\n\tend\n\tif pos and not noBeam and not GoalLight.On then\n'),
 ]),
 ("client/Minimap.lua", [ # the pins wear the colour of what they lead to: green = where the light stands
  ('\tlocal wayBlip = pin(Color3.fromRGB(74, 234, 172))\n\tlocal targetBlip = pin(Color3.fromRGB(255, 214, 40))\n',
   '\tlocal wayBlip = pin(GoalLight.COLOR)\n\tlocal targetBlip = pin(GoalLight.COLOR) -- (green = where the goal light stands; the other one is white)\n'),
  ('\t\tif wp then\n\t\t\tplace(wayBlip, wp, true)\n',
   '\t\tif wp then\n\t\t\tlocal white = targetBlip.Visible or dropBlip.Visible\n\t\t\tif wayBlip:GetAttribute("White") ~= white then\n\t\t\t\twayBlip:SetAttribute("White", white)\n\t\t\t\twayBlip.ImageColor3 = if white then Pack.WHITE else GoalLight.COLOR\n\t\t\tend\n\t\t\tplace(wayBlip, wp, true)\n'),
 ]),
 ("client/BankClient.lua", [
  ('local Pack = require(script.Parent:WaitForChild("PackKit"))\n',
   'local Pack = require(script.Parent:WaitForChild("PackKit"))\nlocal GoalLight = require(script.Parent:WaitForChild("GoalLight"))\n'),
  ("\t\tUI.dropAt = drop -- (the map's green $: client/Minimap)\n",
   "\t\tUI.dropAt = drop -- (the map's green $: client/Minimap)\n\t\tif drop then\n\t\t\tGoalLight.set(\"dropoff\", drop) -- (the same place again costs nothing)\n\t\telse\n\t\t\tGoalLight.clear(\"dropoff\")\n\t\tend\n"),
  ('\t\t\t\td.LocalTransparencyModifier = if on then 0 else 1\n', '\t\t\t\td.LocalTransparencyModifier = if on and not (d.Name == "Beam" and GoalLight.On) then 0 else 1\n'),
  ('Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = arrow })', 'Position = UDim2.fromScale(0.5, 0.5), ImageColor3 = if GoalLight.On then GoalLight.COLOR else Pack.WHITE, ZIndex = 2, Parent = arrow })'),
 ]),
]
write, bad = "write" in sys.argv, 0
only = [a for a in sys.argv[1:] if a.endswith(".lua")]
for name, pairs in E:
    if only and not any(name.endswith(o) for o in only): continue
    path = os.path.join(ROOT, name)
    raw = open(path, encoding="utf-8", newline="").read(); t = raw.replace("\r\n", "\n"); said = []
    for old, new in pairs:
        if new in t: said.append("there"); continue
        n = t.count(old)
        if n != 1: said.append(f"{n} TIMES: {old.strip()[:70]}"); bad += 1; continue
        t = t.replace(old, new); said.append("fits")
    print(name, "|", ", ".join(said))
    if write and not any("TIMES" in s for s in said):
        open(path, "w", encoding="utf-8", newline="").write(t.replace("\n", "\r\n") if "\r\n" in raw else t)
print("ALL FIT" if not bad else f"{bad} do not fit"); sys.exit(1 if bad else 0)
