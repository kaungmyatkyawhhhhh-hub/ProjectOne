# makes the pieces for all_in_one.luau: python gen_all.py <out folder>. Paste piece by piece in Edit (Studio can't read files); each answers with a sum, compare with the list printed here
import os,re,sys
V=os.path.join(os.path.dirname(os.path.abspath(__file__)),"..",".."); P=V+"/Patches/"; O=sys.argv[1]; os.makedirs(O,exist_ok=True)
rd=lambda f: open(f,encoding="utf-8").read().replace("\r\n","\n")
q=lambda s: "[====[\n"+s+"]====]"
M=P+"after Christmas/first minute (money)/src/"; L=P+"2026-12-26 first minute (lifting)/"; B=P+"after Christmas/first growth/"; H=P+"2026-12-26 first minute (menus)/"; A=V+"/Art/VFX/first minute/"; ON=P+"2026-12-26 first minute (onboarding)/"
def summ(s):
    a=0
    for c in s.encode(): a=(a*31+c)%1000003
    return f"{len(s.encode())}:{a}"
core=rd(ON+"FirstMinuteCore.luau"); r='require("./FirstMinuteFlow") -- (in the game: require(ReplicatedStorage.Shared.FirstMinuteFlow), set by install.luau)'
assert core.count(r)==1; core=core.replace(r,'require(game:GetService("ReplicatedStorage").Shared.FirstMinuteFlow)')
SRC={"FirstMinute":("Shared.Config","ModuleScript",rd(M+"FirstMinute.luau")),"FirstNed":("Server","ModuleScript",rd(M+"FirstNed.luau")),
 "FirstLift":("Shared","ModuleScript",rd(L+"FirstLift.luau")),"FirstRace":("Shared","ModuleScript",rd(L+"FirstRace.luau")),
 "FirstMinuteFX":("Shared.VFX","ModuleScript",rd(A+"FirstMinuteFX.luau")),"First":("Shared.UI.IconMenus","ModuleScript",rd(H+"First.luau")),
 "FirstMinuteFlow":("Shared","ModuleScript",rd(ON+"FirstMinuteFlow.luau")),"FirstMinuteCore":("Server","ModuleScript",core),
 "FirstMinuteServer":("ServerScriptService","Script",rd(ON+"FirstMinuteServer.server.luau")),"FirstMinuteClient":("StarterPlayer.StarterPlayerScripts","LocalScript",rd(ON+"FirstMinuteClient.client.luau"))}
w=lambda f,s: open(O+"/"+f,"w",encoding="utf-8",newline="\n").write(s)
nested="local out = {} for _, s in E do for _, p in s[2] do table.insert(out, { s[1], p[1], p[2] }) end end\n"
end=lambda n: f'shared.FM.edits.{n} = out\nlocal all = "" for _, e in out do all ..= e[1] .. e[2] .. e[3] end\nreturn #out .. " edits " .. shared.FMsum(all)\n'
head=""
w("e_money.luau",head+"local E = (function()\n"+rd(M+"edits.luau")+"\nend)()\n"+nested+end("money"))
w("e_bodies.luau",head+"local E = (function()\n"+rd(B+"edits.luau")+"end)()\n"+nested+end("bodies"))
sys.argv=["x"]; g=rd(L+"gen_patch.py"); ns={}; exec(g[g.index("E = {"):g.index("def q(s)")],ns)
LP={"MachineClient":"Client.MachineClient","MachineService":"Server.MachineService","LiftSoul":"Shared.UI.LiftSoul"}
w("e_lifting.luau",head+"local out = {\n"+"".join(f'{{ "{LP[k]}", {q(a)}, {q(b)} }},\n' for k,l in ns["E"].items() for a,b in l)+"}\n"+end("lifting"))
w("e_auras.luau",head+"local E = (function()\n"+rd(A+"growth_edits.luau")+'end)()\nlocal out = {} for _, p in E do table.insert(out, { "Shared.VFX.GrowthFX", p[1], p[2] }) end\n'+end("auras"))
w("e_menus.luau",head+"local E = (function()\n"+rd(H+"hooks.luau")+'end)()\nlocal out = {} for _, p in E do table.insert(out, { if p[1] == "Calm" then "Shared.UI.IconMenus.Calm" else "Shared.UI." .. p[1], p[2], p[3] }) end\n'+end("menus"))
w("e_onboarding.luau",head+"local out = (function()\n"+rd(ON+"order_edits.luau")+"end)()\n"+end("onboarding"))
w("order.luau",head+'shared.FM.order = { "money", "bodies", "lifting", "auras", "menus", "onboarding" }\nshared.FM.new = {\n'+"".join(f'{{ "{p}", "{n}", "{c}" }},\n' for n,(p,c,s) in SRC.items())+"}\nreturn #shared.FM.new\n")
for n,(p,c,s) in SRC.items():
    assert "]====]" not in s; w("s_"+n+".luau",head+f"shared.FM.src.{n} = {q(s)}\nreturn shared.FMsum(shared.FM.src.{n})\n"); print(n,summ(s))
