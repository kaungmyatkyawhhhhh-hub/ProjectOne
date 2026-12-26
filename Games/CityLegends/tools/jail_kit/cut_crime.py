"""cut_crime.py: takes the old underground lockup out of server/Crime.lua and client/CrimeClient.lua (now server/Jail.lua and
client/JailClient.lua). Once, in the same Studio turn as the new files. python tools/jail_kit/cut_crime.py [look]"""
import sys, re
LOOK = 'look' in sys.argv
def edit(p, cuts, subs):
    s = open(p, encoding='utf-8', newline='').read(); crlf = '\r\n' in s; s = s.replace('\r\n', '\n'); n0 = len(s)
    for a, b, new in cuts:                      # from a up to (not with) b
        assert s.count(a) == 1, (p, s.count(a), a[:70]); i = s.index(a); j = s.index(b, i + len(a)); s = s[:i] + new + s[j:]
    for a, b in subs:
        assert s.count(a) == 1, (p, s.count(a), a[:70]); s = s.replace(a, b)
    print(p, n0, '->', len(s))
    if not LOOK: open(p, 'w', encoding='utf-8', newline='').write(s.replace('\n', '\r\n') if crlf else s)
BAR = '---------------------------------------------------------------------\n'
edit('src/server/Crime.lua', [
    (BAR + '-- The lockup\n', BAR + '-- Arrests\n', ''),
    ('type Inmate = {', 'local catch:', ''),
], [
    ('local LK = CD.Lockup\n', ''),
    ('local OnFoot: any\n', ''),
    ('	OnFoot = require(script.Parent:WaitForChild("OnFoot"))\n', ''),
    ('local PlayerData = require(script.Parent:WaitForChild("PlayerData"))\n', 'local PlayerData = require(script.Parent:WaitForChild("PlayerData"))\nlocal Jail = require(script.Parent:WaitForChild("Jail"))\n'),
    ('	buildLockup()\n', '	Jail.init(ctx, Police, CrimeEvent)\n'),
    ('	Police.lock = lock\n', '	Police.lock = Jail.lock\n'),
    ('inmates[player], catch[player] = nil, nil', 'catch[player] = nil'),
    ('''	  * the lockup: wait, pay bail (the player's choice, no automatic fine), or pick the back door lock while the lamp is
	    green (out with 2 stars). Attributes: Lockup = server time of release, Bail, Picks
''', '''	  * the jail (26 Dec: the real police station, server/Jail.lua): wait, pay bail or get out
'''),
    ('''		local m = inmates[player]
		if what == "bail" and m and not m.moving then
			local profile = PlayerData.get(player)
			if not profile or profile.Cash < m.bail then
				return { ok = false }
			end
			PlayerData.addCash(player, -m.bail)
			task.spawn(release, player, "bail")
			return { ok = true }
		end
		return { ok = false }
''', '''		return if what == "bail" then Jail.bail(player) else { ok = false }
'''),
    ('the robber goes to the lockup', 'the robber goes to jail'),
])
edit('src/client/CrimeClient.lua', [
    ('local call: RemoteFunction\n', 'local function onEvent(info: any)\n', ''),
    ('	if info.kind == "free" then\n', '	elseif info.kind == "atm" then\n', ''),
    ('	player:GetAttributeChangedSignal("Lockup")', 'end\n\nreturn CrimeClient', ''),
], [
    ('	elseif info.kind == "atm" then\n', '	if info.kind == "atm" then\n'),
    ('	call = remotes:WaitForChild("CrimeCall", 20) :: RemoteFunction\n', ''),
    ('	event.OnClientEvent:Connect(onEvent)\n', '	event.OnClientEvent:Connect(onEvent)\n	JailClient.init()\n'),
    ('local CD = require(Shared:WaitForChild("CrimeData"))\n', ''),
    ('local Driving = require(script.Parent:WaitForChild("Driving"))\n', ''),
    ('local OnFoot = require(script.Parent:WaitForChild("OnFoot"))\n', ''),
    ('local DayCycle = require(script.Parent:WaitForChild("DayCycle"))\n', ''),
    ('local Pack = require(script.Parent:WaitForChild("PackKit"))\n', 'local JailClient = require(script.Parent:WaitForChild("JailClient"))\n'),
    ('''local player = Players.LocalPlayer
''', ''),
    ('local Players = game:GetService("Players")\n', ''),
    ('''the lockup on your screen and the crime messages.
	  * attribute Lockup (server time of release): the screen fades, you stand in the lockup, a card shows the time left,
	    the lock you are picking (attribute Picks) and the bail button (attribute Bail)
	  * CrimeEvent: free / spotted / atm (you), robbery''', '''the crime messages (the jail: client/JailClient.lua).
	  * CrimeEvent: atm (you), alarm, robbery'''),
])
