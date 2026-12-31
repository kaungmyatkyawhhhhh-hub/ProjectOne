"""test_prison.py (27 Dec 2026): the REAL shared/PrisonData.lua and server/Jail.lua (and shared/JailData.lua while Config.BigPrison is
false) under plain Lua 5.4 with small stand-ins (fake.lua): lock, start, arrest, bail, time, seen, blackout, the lid, the cable, shut gates,
falling out, leaving in the middle, all four ways walked against the judge. Then the same with the real client/JailClient.lua and
client/PrisonBits.lua on top (does it run, do the hands, the ride and the truck bring him out), and every number against plan.py.
Not proven here: how it looks, sounds and feels (Studio).
  python tools/prison_kit/test_prison.py"""
import os, re, sys, time
from lua_run import run, lua, ROOT
import plan as P
from ways_out import WAYS

t0 = time.time()
BIG = {"JailData": "src/shared/JailData.lua", "PrisonData": "src/shared/PrisonData.lua", "Jail": "src/server/Jail.lua"}
CLIENT = {"JailClient": "src/client/JailClient.lua", "PrisonBits": "src/client/PrisonBits.lua", "Ask": "src/client/Ask.lua"}
bad = 0


def say(name, code, text):
    global bad
    bad += bool(code)
    print("== %s: %s\n%s" % (name, "FAIL" if code else "ok", text))


mid = lambda a: sum(a) / len(a)
C, K = P.CELLS, P.CANTEEN
plan = {
    "cells": [C["x"][0] + C["pitch"] * i + 7.5 for i in range(8)], "bars": C["hall"][0],
    "gates": {"YardGate": (mid(C["yard_passage"][:2]), P.FLOOR, 171.6), "Kitchen1": (K["kitchen_door"]["x"], P.FLOOR, mid(K["kitchen_door"]["z"])),
              "Kitchen2": (P.KITCHEN["out_door"]["x"], P.FLOOR, mid(P.KITCHEN["out_door"]["z"])), "Fence": (P.FENCE["x"], 0., mid(P.FENCE["gate"])),
              "MainIn": (mid(P.GATE["x"]), 0., P.GATE["inner_z"]), "MainOut": (mid(P.GATE["x"]), 0., P.GATE["outer_z"]),
              "Water1": (P.TUNNEL["gates"][0], P.TUNNEL["floor"], mid(P.TUNNEL["z"])), "Water2": (P.TUNNEL["gates"][1], P.TUNNEL["floor"], mid(P.TUNNEL["z"]))},
    "truck": P.TRUCK, "grate": P.GRATE, "fuse": P.POWER["fuse"], "cable": P.CABLE, "towers": P.TOWERS, "cars": P.CARS,
    "tree": P.TREE, "lines": P.LINES,
    "zones": {"canteen": K["box"], "kitchen": P.KITCHEN["box"], "power": P.POWER["box"], "laundry": P.LAUNDRY["box"], "yard": P.YARD, "loading": P.LOADING},
}
files = {"ways.lua": "return " + lua(WAYS), "plan.lua": "return " + lua(plan)}
say("the big prison, judged by the server", *run("test_prison.lua", BIG, files, ["big"]))
say("with the client on top", *run("test_prison.lua", {**BIG, **CLIENT}, files, ["client"]))
say("Config.BigPrison = false: the station's four cells", *run("test_prison.lua", BIG, files, ["old"]))

# what the scripts ask for by name is there
read = lambda p: open(os.path.join(ROOT, p), encoding="utf-8").read()
wrong = []
if not re.search(r"^Config\.BigPrison = true", read("src/shared/Config.lua"), re.M):
    wrong.append("Config.BigPrison is not true")
sounds = read("src/shared/ConfigSounds.lua") + read("src/shared/SoundBank.lua") + read("src/client/Audio.lua")
code = "".join(read(p) for p in list(BIG.values())[1:] + list(CLIENT.values()))
for key in set(re.findall(r'(?:Audio\.play|hear|keep)\((?:if \w+ then )?"(\w+)"', code)) | set(re.findall(r'(?:CellGate|GateSound|GateEnd|SeenSound|OutSound) = "(\w+)"', code)):
    if not re.search(r"\b%s = " % key, sounds):
        wrong.append("no sound " + key)
say("names", len(wrong), "\n".join(wrong) or "Config.BigPrison and every sound key are there")
print("%s, %.0f s" % ("ALL FINE" if not bad else "%d PARTS FAIL" % bad, time.time() - t0))
sys.exit(bool(bad))
