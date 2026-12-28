"""Writes src/client/CarScreensData.lua: tools/moves/screens_measured.json (where every screen, clock, dial and mirror glass
of the 58 cars sits, measured on the models) + the looks below. Change a look or a place here, then run this file."""
import json, os
HERE = os.path.dirname(os.path.abspath(__file__))
M = json.load(open(HERE + "/screens_measured.json"))
PUSH = json.load(open(HERE + "/mirror_push.json")) # mirrors whose own glass bulges: mirror_check.py --write
OUT = HERE + "/../../src/client/CarScreensData.lua"

# the looks. Colours are {r, g, b}; what each field does: CarScreens.lua. One entry per kind of screen, never shared between makers
L = {}
def look(name, **k):
    L[name] = k

W, DIM = (232, 234, 238), (138, 144, 152)
# --- the bull cars' menu with four corner tabs (LP 700, SV, SVJ, 63): one maker's frame, four different first pages
bull = dict(font="TitilliumWeb", bg=(15, 16, 18), boot=(9, 10, 11), fg=W, dim=(150, 160, 172), tab=(56, 66, 82), tab2=(98, 112, 132), sel=(66, 82, 108), round=8, selText=(255, 255, 255), park="plan", top="topH", strip="right")
look("sv", **{**bull, "home": "bullList", "acc": (232, 150, 56), "item": (232, 150, 56), "gauge": ["oil", "water", "oilp"], "gaugeStyle": "round"})
look("lp700", **{**bull, "home": "bullTuner", "acc": (238, 152, 60), "item": (238, 152, 60), "tab": (60, 62, 66), "tab2": (108, 110, 114), "strip": "left"})
look("svj", **{**bull, "home": "bullCar", "acc": (226, 206, 60), "item": (214, 218, 224), "car": "sideB", "carTint": (190, 206, 66), "gauge": ["oil", "water", "power", "volt"], "gaugeStyle": "arc", "sel": (92, 86, 34)})
look("svj63", **{**bull, "home": "bullClock", "acc": (222, 92, 74), "item": (226, 228, 232), "strip": "bottom", "gauge": ["power", "oil", "water", "oilp"], "gaugeStyle": "bars", "sel": (112, 44, 38)})
# --- the ten-cylinder cars before: the maker's shared radio-navigation set
look("lp560", font="Arimo", bg=(16, 15, 28), fg=(236, 236, 244), dim=(150, 148, 178), acc=(150, 130, 236), item=(214, 212, 232), sel=(86, 72, 150), home="violet", hi=(46, 34, 84), lo=(12, 12, 26), key=(70, 60, 116), park="plan", strip="top", radio="RADIO  FM", selText=(255, 255, 255))
look("lp570", font="Arimo", bg=(18, 19, 18), fg=(236, 238, 232), dim=(150, 158, 146), acc=(164, 206, 62), item=(214, 220, 206), sel=(70, 92, 28), home="violet", hi=(46, 52, 42), lo=(13, 15, 13), key=(62, 68, 58), park="plan", strip="bottom", drive="map", radio="RADIO  FM", selText=(255, 255, 255))
look("deck", font="RobotoCondensed", bg=(18, 21, 25), fg=(240, 242, 244), dim=(160, 170, 180), acc=(80, 190, 236), item=(200, 226, 240), sel=(30, 84, 118), home="deck", park="plan", strip="bottom", pick="line")
look("spectrum", font="RobotoCondensed", bg=(13, 17, 23), fg=(240, 242, 244), dim=(150, 160, 172), acc=(86, 226, 150), item=(206, 236, 220), sel=(28, 92, 64), home="spectrum", park="plan", strip="top", selLine=(86, 226, 150))
# --- the upright hexagon screens
hexa = dict(font="Sarpanch", bg=(12, 13, 20), boot=(9, 9, 14), fg=W, dim=(140, 146, 170), park="cam", top="topH", round=3, listAl="l")
look("huracan", **{**hexa, "home": "hexes", "acc": (112, 100, 248), "item": (222, 222, 240), "sel": (58, 50, 150), "car": "hura", "guide": (240, 196, 44)})
look("sterrato", **{**hexa, "home": "hexes", "extra": "slope", "acc": (236, 158, 54), "item": (234, 226, 214), "sel": (124, 78, 22), "car": "hura", "carTint": (206, 200, 178)})
look("sto", **{**hexa, "home": "hexes", "extra": "g", "acc": (70, 162, 246), "item": (216, 226, 238), "sel": (24, 78, 134), "car": "hura", "carTint": (170, 200, 230)})
look("trio", font="Sarpanch", bg=(11, 11, 13), fg=(232, 236, 240), dim=(140, 144, 150), acc=(236, 172, 60))
look("revuelto", font="Sarpanch", bg=(14, 16, 20), fg=W, dim=(146, 156, 170), acc=(242, 144, 46), item=(228, 230, 234), sel=(116, 66, 20), home="portraitRev", park="cam", top="topH", round=5, gauge=["power", "oil", "water", "volt"], gaugeStyle="arc")
look("revueltoPass", font="Sarpanch", bg=(12, 13, 16), fg=W, dim=(140, 150, 164), acc=(242, 144, 46))
look("urus", font="Sarpanch", bg=(13, 14, 18), boot=(9, 9, 12), fg=W, dim=(134, 140, 154), acc=(232, 186, 62), item=(228, 230, 234), sel=(108, 84, 22), home="hexWide", park="cam", top="topS", strip="right", carTint=(228, 206, 120), glow=(210, 200, 180))
look("urusLow", font="Sarpanch", bg=(13, 14, 18), fg=W, dim=(150, 156, 168), acc=(232, 186, 62), style="hexes")
# --- the four rings' first ten-cylinder: grey, white words, a red bar
look("rings", font="Arimo", bg=(16, 16, 18), fg=(238, 238, 240), dim=(168, 170, 176), acc=(196, 34, 34), item=(232, 232, 236), sel=(172, 30, 30), home="mmi", park="plan", strip="top", radio="FM", round=1, planX=0.3)
look("ringsLw", font="Arimo", bg=(15, 15, 17), fg=(238, 238, 240), dim=(168, 170, 176), acc=(206, 44, 38), item=(232, 232, 236), sel=(172, 30, 30), home="mmiMedia", park="plan", strip="left", radio="FM", round=1, planX=0.3)
look("ringsKnob", font="Arimo", bg=(14, 15, 16), fg=(226, 228, 232), dim=(160, 164, 170), acc=(206, 44, 38))
# --- the winged grand tourers: warm metal on dark
look("bentayga", font="Montserrat", bg=(20, 21, 20), fg=(238, 234, 224), dim=(168, 162, 148), acc=(214, 176, 108), item=(228, 222, 208), sel=(92, 72, 40), home="six", park="cam", top="topS", strip="right", listAl="l", glow=(220, 200, 170))
look("bentaygaKnob", font="Montserrat", bg=(16, 16, 16), fg=(238, 234, 224), dim=(168, 162, 148), acc=(214, 176, 108))
look("contgt", font="Montserrat", bg=(26, 23, 20), fg=(240, 234, 222), dim=(172, 162, 146), acc=(222, 192, 140), item=(230, 222, 206), sel=(98, 74, 42), home="cream", park="cam", top="topS", strip="bottom", pick="line")
look("contgtClock", dial="contgt", fg=(236, 236, 232), cap=(190, 186, 176), painted=True)
look("bentaygaClock", dial="bentayga", fg=(236, 234, 226), cap=(198, 176, 128), painted=True)
# --- the star's four
look("gls", font="SourceSansPro", bg=(20, 19, 27), fg=(240, 240, 246), dim=(164, 164, 184), acc=(134, 152, 250), item=(226, 226, 240), sel=(60, 66, 140), home="wide", park="cam", top="topS", strip="left", round=10, car="sideG", listAl="l", glow=(190, 190, 230))
look("s680", font="SourceSansPro", bg=(20, 18, 21), fg=(244, 240, 238), dim=(178, 168, 166), acc=(226, 164, 132), item=(238, 228, 222), sel=(104, 62, 48), home="lounge", park="cam", top="topS", strip="bottom", round=12, glow=(230, 200, 185), px=340)
look("sl65", font="SourceSansPro", bg=(24, 28, 38), fg=(236, 240, 246), dim=(160, 170, 190), acc=(236, 166, 70), item=(222, 228, 238), card=(58, 68, 90), sel=(176, 112, 36), home="command", park="plan", strip="bottom", round=2)
look("sls", font="SourceSansPro", bg=(12, 12, 14), fg=(242, 242, 244), dim=(152, 154, 160), acc=(204, 34, 40), item=(226, 226, 230), sel=(120, 20, 24), home="redLine", park="cam", top="topH", strip="top", gauge=["water", "oil", "power", "volt"], gaugeStyle="arc", hand=(224, 48, 44))
# --- the kidneys' four, each from another year
look("e60", font="Arimo", bg=(38, 42, 52), fg=(238, 240, 244), dim=(170, 178, 190), acc=(240, 156, 64), item=(232, 226, 214), card=(30, 34, 42), sel=(108, 116, 132), selTo=(120, 124, 134), home="cross", park="plan", top="topS", strip="left", round=2, map=(214, 222, 232))
look("f82", font="Arimo", bg=(20, 22, 26), fg=(240, 240, 242), dim=(160, 166, 174), acc=(240, 132, 36), item=(230, 230, 234), sel=(82, 88, 98), home="live", park="cam", top="topS", strip="right", pick="line", listAl="l", gauge=["power", "oil", "boost"], gaugeStyle="round", gaugeName="SPORT DISPLAYS")
look("g20", font="Arimo", bg=(18, 21, 29), fg=(240, 242, 246), dim=(152, 164, 184), acc=(88, 156, 246), acc2=(240, 134, 56), item=(228, 232, 240), sel=(36, 76, 134), home="icons7", park="cam", top="topS", strip="right", mark=(88, 156, 246), listAl="l", round=4)
look("f90", font="Arimo", bg=(18, 19, 22), fg=(240, 240, 242), dim=(158, 162, 170), acc=(226, 62, 50), item=(230, 230, 234), sel=(116, 30, 26), home="tiles6", park="cam", top="topS", strip="right", mark=(80, 160, 246), listAl="l", gauge=["power", "boost", "oil", "stop"], gaugeStyle="bars", round=3)
look("e92Line", font="RobotoMono", bg=(26, 12, 8), fg=(255, 98, 40), dim=(120, 50, 24), acc=(255, 98, 40), lcd=True)
# --- the rest, one by one
look("dbx", font="Montserrat", bg=(17, 20, 22), fg=(238, 242, 240), dim=(158, 172, 170), acc=(62, 168, 150), item=(226, 234, 230), sel=(26, 90, 80), home="split", park="cam", top="topS", strip="bottom", car="sideD", listAl="l", glow=(180, 210, 205))
look("focus", font="Ubuntu", bg=(15, 17, 22), fg=(236, 240, 244), dim=(160, 170, 184), acc=(84, 148, 234), item=(228, 232, 240), sel=(34, 74, 134), home="quad", park="cam", top="topS", strip="top", round=4)
look("focusDial", painted=True, hand=(222, 44, 40), cap=(22, 23, 26), cut=0.64)
look("california", font="TitilliumWeb", bg=(16, 11, 12), fg=(242, 238, 236), dim=(176, 164, 162), acc=(208, 34, 36), item=(236, 228, 226), sel=(126, 22, 24), home="redBlack", park="cam", top="topH", strip="left", round=3)
look("f599", font="RobotoMono", bg=(24, 22, 20), fg=(244, 138, 62), dim=(120, 76, 40), acc=(244, 138, 62), lcd=True)
look("countach", bg=(12, 14, 14), fg=(120, 232, 170), dim=(60, 110, 84), acc=(120, 232, 170), style="deck", lcd=True)
look("lfa", font="Jura", bg=(22, 24, 46), fg=(236, 238, 250), dim=(168, 174, 214), acc=(176, 186, 250), item=(222, 226, 246), sel=(92, 100, 168), home="lilac", park="cam", top="topH", strip="bottom", round=8, listAl="l")
look("lfaCircuit", font="Jura", bg=(22, 24, 46), fg=(236, 238, 250), dim=(168, 174, 214), acc=(240, 170, 96), item=(222, 226, 246), sel=(150, 96, 44), home="lilac", park="cam", top="topH", strip="top", round=8, listAl="l", gauge=["power", "oil", "water", "oilp"], gaugeStyle="round", gaugeName="CIRCUIT")
look("m12c", font="Montserrat", bg=(17, 17, 18), fg=(242, 242, 242), dim=(158, 158, 162), acc=(240, 122, 34), item=(230, 230, 232), sel=(120, 60, 16), home="slim", park="cam", top="topH", round=1, listAl="l", gauge=["power", "boost", "oil", "water"], gaugeStyle="round")
look("gtr", font="RobotoCondensed", bg=(14, 17, 22), fg=(236, 240, 244), dim=(152, 164, 180), acc=(76, 150, 226), item=(226, 232, 240), sel=(30, 72, 118), home="meters", nomap=True, park="cam", top="topH", hand=(236, 60, 48), gauge=["thr", "stop", "power", "boost"], gaugeStyle="bars")
look("zc6", font="Ubuntu", bg=(12, 17, 28), fg=(236, 242, 248), dim=(150, 168, 194), acc=(92, 190, 250), item=(222, 234, 246), sel=(26, 84, 134), home="stage2din", park="plan", strip="right", round=8, selLine=(92, 190, 250))
look("gt3", font="Arimo", bg=(20, 21, 23), fg=(242, 242, 242), dim=(164, 168, 174), acc=(214, 44, 42), item=(232, 232, 234), sel=(84, 90, 98), home="stage", park="cam", top="topH", strip="bottom", mark=(230, 60, 52), round=3, gauge=["power", "oil", "water", "oilp"], gaugeStyle="arc")
look("gt3Clock", dial="gt3", fg=(238, 238, 236), painted=True)
look("cz4a", font="Ubuntu", bg=(15, 17, 26), fg=(238, 238, 242), dim=(156, 162, 184), acc=(244, 152, 50), item=(230, 226, 220), sel=(124, 74, 20), home="amberTabs", park="plan", top="topS", strip="right", round=4)
look("chaser", font="Arimo", bg=(26, 30, 34), fg=(236, 238, 230), dim=(170, 178, 176), acc=(236, 176, 60), item=(224, 228, 220), sel=(34, 62, 150), home="tube", park="plan", top="topS", round=0, map=(206, 226, 216), lcdish=True)
look("chaserLcd", font="Arimo", bg=(20, 30, 28), fg=(112, 226, 192), dim=(60, 110, 96), acc=(112, 226, 192), lcd=True)
look("veyronClock", dial="veyron", fg=(236, 238, 244), painted=True)
look("veyronSClock", dial="veyronS", fg=(28, 29, 32), cap=(60, 62, 66), painted=True)
look("veyronRound", font="Arimo", bg=(14, 14, 16), fg=(236, 232, 228), dim=(170, 170, 174), acc=(238, 64, 46))
look("chironKnob", font="Montserrat", bg=(30, 30, 33), fg=(246, 246, 250), dim=(180, 180, 200), acc=(78, 66, 206))
look("lp560Dial", painted=True, hand=(206, 34, 30), cap=(30, 28, 28))
look("lp570Dial", painted=True, hand=(206, 34, 30), cap=(30, 28, 28))
look("z33Dial", painted=True, font="RobotoCondensed", bg=(26, 16, 10), fg=(246, 138, 54), dim=(150, 90, 44), hand=(244, 122, 44), cap=(20, 20, 22))
look("z33Line", font="RobotoMono", bg=(28, 24, 14), fg=(248, 158, 60), dim=(120, 80, 36), acc=(248, 158, 60), lcd=True)
look("gdbClock", bg=(12, 18, 20), fg=(118, 226, 226), dim=(54, 104, 104), acc=(118, 226, 226), lcd=True)
look("gdbLine", font="RobotoMono", bg=(12, 17, 20), fg=(118, 226, 226), dim=(54, 104, 104), acc=(118, 226, 226), style="two", lcd=True)
look("greenClock", bg=(10, 18, 15), fg=(96, 230, 166), dim=(48, 104, 78), acc=(96, 230, 166), lcd=True)
look("greenLine", font="RobotoMono", bg=(10, 17, 15), fg=(96, 230, 166), dim=(48, 104, 78), acc=(96, 230, 166), lcd=True)
look("greenClimate", font="Arimo", bg=(11, 18, 17), fg=(110, 232, 178), dim=(48, 104, 78), acc=(110, 232, 178), lcd=True)
look("champ", font="RobotoMono", bg=(98, 142, 98), fg=(22, 34, 24), dim=(60, 88, 62), acc=(22, 34, 24), lcd=True, ghost=0.95)
look("ae86Clock", bg=(9, 16, 16), fg=(92, 226, 214), dim=(44, 96, 92), acc=(92, 226, 214), lcd=True, tall=0.68)
look("ct9aClock", bg=(20, 14, 10), fg=(248, 140, 52), dim=(110, 64, 30), acc=(248, 140, 52), lcd=True)
look("ct9aLine", font="RobotoMono", bg=(18, 14, 12), fg=(248, 140, 52), dim=(110, 64, 30), acc=(248, 140, 52), lcd=True)
look("supraLine", font="RobotoMono", bg=(10, 17, 13), fg=(126, 236, 130), dim=(52, 104, 56), acc=(126, 236, 130), lcd=True)

# car -> panel id -> (kind, look, extra fields)
C = {
 "astin_dbx": dict(main=("screen", "dbx")),
 "audy_r8": dict(main=("screen", "rings")),
 "audy_r8_lw": dict(main=("screen", "ringsLw")),
 "audy_r8_4s": dict(k1=("knob", "ringsKnob", dict(n=2)), k2=("knob", "ringsKnob", dict(n=1)), k3=("knob", "ringsKnob", dict(n=2))),
 "bentlee_bentayga": dict(main=("screen", "bentayga"), clock=("needle", "bentaygaClock"), k1=("knob", "bentaygaKnob", dict(n=1)), k2=("knob", "bentaygaKnob", dict(n=2))),
 "bentlee_contgt": dict(main=("screen", "contgt"), clock=("needle", "contgtClock")),
 "bentz_gls": dict(main=("screen", "gls")), "bentz_s680": dict(main=("screen", "s680")), "bentz_sl65bs": dict(main=("screen", "sl65")), "bentz_sls": dict(main=("screen", "sls")),
 "bnw_330i_g20": dict(main=("screen", "g20")), "bnw_m3_e92": dict(radio=("line", "e92Line")), "bnw_m4_f82": dict(main=("screen", "f82")),
 "bnw_m5_e60": dict(main=("screen", "e60")), "bnw_m5_f90": dict(main=("screen", "f90")),
 "bugotti_chiron": {f"k{i}": ("dome", "chironKnob", dict(n=i)) for i in (1, 2, 3, 4)},
 "bugotti_chiron_pursport": {f"k{i}": ("dome", "chironKnob", dict(n=i)) for i in (1, 2, 3, 4)},
 "bugotti_chiron_supersport": {f"k{i}": ("dome", "chironKnob", dict(n=i)) for i in (1, 2, 3, 4)},
 "bugotti_veyron": dict(clock=("needle", "veyronClock", dict(push=0.0045)), d1=("round", "veyronRound", dict(n=1)), d2=("round", "veyronRound", dict(n=2))),
 "bugotti_veyron_sport": dict(clock=("needle", "veyronSClock"), d1=("round", "veyronRound", dict(n=1)), d2=("round", "veyronRound", dict(n=2))),
 "bugotti_veyron_top": dict(clock=("needle", "veyronSClock"), d1=("round", "veyronRound", dict(n=1)), d2=("round", "veyronRound", dict(n=2))),
 "dearb_focus_rs": dict(main=("screen", "focus"), g1=("dial", "focusDial", dict(dial="foOilT", push=0.007)), g2=("dial", "focusDial", dict(dial="foBoost", push=0.007)), g3=("dial", "focusDial", dict(dial="foOilP", push=0.007))),
 "ferrara_599": dict(radio=("line", "f599")), "ferrara_california": dict(main=("screen", "california")),
 "lambrini_countach": dict(radio=("line", "countach")),
 "lambrini_huracan": dict(main=("screen", "huracan")), "lambrini_sterrato": dict(main=("screen", "sterrato")), "lambrini_sto": dict(main=("screen", "sto")),
 "lambrini_lp560": dict(main=("screen", "lp560"), g1=("dial", "lp560Dial", dict(dial="lpVolt", push=0.0045)), g2=("dial", "lp560Dial", dict(dial="lpOilT", push=0.0045)), g3=("dial", "lp560Dial", dict(dial="lpOilP", push=0.0045))),
 "lambrini_lp570": dict(main=("screen", "lp570"), g1=("dial", "lp570Dial", dict(dial="lpOilP", push=0.0045)), g2=("dial", "lp570Dial", dict(dial="lpOilT", push=0.0045)), g3=("dial", "lp570Dial", dict(dial="lpVolt", push=0.0045))),
 "lambrini_lp640": dict(main=("screen", "deck")), "lambrini_lp670": dict(main=("screen", "spectrum")), "lambrini_lp700": dict(main=("screen", "lp700")),
 "lambrini_svj": dict(main=("screen", "svj")), "lambrini_svj63": dict(main=("screen", "svj63")), "lambrini_performante": dict(trio=("trio", "trio")),
 "lambrini_revuelto": dict(main=("screen", "revuelto"), **{"pass": ("pass", "revueltoPass")}),
 "lambrini_urusp": dict(main=("screen", "urus"), lower=("climate", "urusLow")),
 "lexis_lfa": dict(main=("screen", "lfa")), "lexis_lfa_circuit": dict(main=("screen", "lfaCircuit")), "mclaran_12c": dict(main=("screen", "m12c")),
 "nisun_350z": dict(radio=("line", "z33Line"), g1=("dial", "z33Dial", dict(dial="zTrip")), g2=("dial", "z33Dial", dict(dial="zOil")), g3=("dial", "z33Dial", dict(dial="zVolt"))),
 "nisun_gtr": dict(main=("screen", "gtr")),
 "pleiad_gdb": dict(clock=("seg", "gdbClock"), radio=("line", "gdbLine")), "pleiad_zc6": dict(main=("screen", "zc6", dict(push=0.0045))),
 "porsha_gt3": dict(main=("screen", "gt3", dict(push=0.0055)), clock=("needle", "gt3Clock")),
 "ronin_cp9a": dict(clock=("seg", "greenClock"), climate=("climate", "greenClimate"), radio=("line", "greenLine")),
 "ronin_cp9a_champ": dict(clock=("seg", "champ"), radio=("line", "champ")),
 "ronin_ct9a": dict(clock=("seg", "ct9aClock"), radio=("line", "ct9aLine")), "ronin_cz4a": dict(main=("screen", "cz4a")),
 "toyoka_ae86": dict(clock=("seg", "ae86Clock")),
 "toyoka_chaser": dict(main=("screen", "chaser"), climate=("climate", "chaserLcd"), clock=("seg", "chaserLcd")),
 "toyoka_supra_mk4": dict(radio=("line", "supraLine")),
 "lambrini_lp750": dict(main=("screen", "sv")),
}
HIDE = {"bnw_m4_f82": "ScreenLit", "bnw_m5_f90": "ScreenLit", "porsha_gt3": "ScreenLit", "nisun_gtr": "ScreenLit", "bentlee_bentayga": "ScreenLit", "bnw_m5_e60": "Screen3", "lambrini_lp750": "Cabin_Screen"}
WHY = {
 "nisun_r34": "its screen is R34Mfd (stays as it is)", "pleiad_gc8": "the real one has no display and no dash clock in this model",
 "ferrara_458speciale": "the real one shows everything beside the rev counter (the clusters' part)", "ferrara_458spider": "the real one shows everything beside the rev counter (the clusters' part)",
 "audy_r8_4s": "no middle screen on the real one: three knobs with little displays", "lambrini_performante": "three small gauges in one oval glass, no middle screen in this model",
}

# cars with a new inside (tools/cabins): their places come from the cabin itself, over the old measured ones. Written by tools/cabins/screens.py
NEW = json.load(open(HERE + "/screens_cabins.json", encoding="utf-8")) if os.path.exists(HERE + "/screens_cabins.json") else {}
was = {w[1] for k in C.values() for w in k.values()}
for car, n in NEW.items():
    C[car] = {p["id"]: (p["kind"], p["look"], p["x"]) for p in n["panels"]}
    M["P"][car], M["M"][car] = n["panels"], n["mirrors"]
    HIDE.pop(car, None)
    if n.get("why"): WHY[car] = n["why"]
for car, n in NEW.items():
    for k, f in n["looks"].items():
        assert not any(k == w[1] for i, c in C.items() if i != car for w in c.values()), (car, k, "is another car's look: give it a new name")
        look(k, **{a: tuple(b) if isinstance(b, list) and len(b) == 3 and all(isinstance(x, int) for x in b) else b for a, b in f.items()})
for k in was - {w[1] for c in C.values() for w in c.values()}: L.pop(k)

def lua(v):
    if isinstance(v, bool): return "true" if v else "false"
    if isinstance(v, str): return '"%s"' % v
    if isinstance(v, tuple): return "c(%d, %d, %d)" % v
    if isinstance(v, list): return "{ " + ", ".join(lua(x) for x in v) + " }"
    return ("%.4f" % v).rstrip("0").rstrip(".") if isinstance(v, float) else str(v)
def vec(a, n=4):
    return "v(" + ", ".join(("%.*f" % (n, x)).rstrip("0").rstrip(".") if abs(x) > 5e-5 else "0" for x in a) + ")"

o = ['''--!strict
--[[
	CarScreensData: where the screens, dash clocks, small gauges and mirror glasses of the 58 cars are and how they look.
	WRITTEN BY tools/moves/screens_data.py, change it there. Drawn by CarScreens.

	at   metres from the middle of the steering wheel (CFrame SteerMount of the car), x right, y up, z back
	face the way the glass looks, w x h metres, roll degrees, push metres in front of the measured glass
	o    a mirror's outline: 12 strips from top to bottom, left and right edge of each in 00..99 of the width
	has  "screen", "clock", "both", "small" (only little displays or gauges) or "none", with the reason in why
]]

local v, c = Vector3.new, Color3.fromRGB

local Data = {}

Data.LOOKS = {''']
for n, k in L.items():
    o.append("\t%s = { %s }," % (n, ", ".join(f"{a} = {lua(b)}" for a, b in k.items())))
o.append("} :: { [string]: any }\n\nData.CARS = {")
used = set()
for car in sorted(M["M"]):
    P = {p["id"]: p for p in M["P"].get(car, [])}
    rows, kinds = [], set()
    want = C.get(car, {})
    assert set(P) == set(want), (car, set(P) ^ set(want))
    for pid, w in want.items():
        p = P[pid]; kind, lk = w[0], w[1]; x = dict(w[2]) if len(w) > 2 else {}
        assert lk in L, lk
        used.add(lk); kinds.add("screen" if kind == "screen" else "clock" if kind in ("needle", "seg") else "small")
        if abs(p.get("roll", 0)) > 0.05: x["roll"] = round(p["roll"], 2)
        rows.append('\t\t\t{ kind = "%s", look = "%s", at = %s, face = %s, w = %s, h = %s%s },' % (kind, lk, vec(p["at"]), vec(p["f"]), lua(float(p["w"])), lua(float(p["h"])), "".join(f", {a} = {lua(b)}" for a, b in x.items())))
    has = "both" if {"screen", "clock"} <= kinds else "screen" if "screen" in kinds else "clock" if "clock" in kinds else "small" if kinds else "none"
    if car == "nisun_r34": has = "screen"
    o.append("\t%s = {\n\t\thas = \"%s\"," % (car, has))
    if car in WHY: o.append('\t\twhy = "%s",' % WHY[car])
    if car in HIDE: o.append('\t\thide = "%s",' % HIDE[car])
    if rows: o.append("\t\tpanels = {\n" + "\n".join(rows) + "\n\t\t},")
    o.append("\t\tmirrors = {")
    for s in "ILR":
        m = M["M"][car].get(s)
        if m:
            assert len(m["o"]) == 48
            o.append('\t\t\t%s = { at = %s, face = %s, w = %s, h = %s, push = %s, o = "%s" },' % (s, vec(m["at"]), vec(m["f"]), lua(float(m["w"])), lua(float(m["h"])), lua(float(max(m["push"], PUSH.get(car, {}).get(s, 0)))) or "0", m["o"]))
    o.append("\t\t},\n\t},")
o.append("} :: { [string]: any }\n\nreturn Data\n")
assert not set(L) - used, set(L) - used
s = "\n".join(o)
open(OUT, "w", encoding="utf-8", newline="\n").write(s)
print("cars", len(M["M"]), "looks", len(L), "bytes", len(s))
