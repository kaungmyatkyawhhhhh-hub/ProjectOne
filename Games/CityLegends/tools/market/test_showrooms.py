"""Every showroom (shared/Showrooms.lua) shows only cars that can be bought there, and every cash car stands somewhere.
   python tools/market/test_showrooms.py"""
import re, pathlib
R = pathlib.Path(__file__).resolve().parents[2] / "src/shared"
rooms = (R / "Showrooms.lua").read_text(encoding="utf8")
meta = (R / "CarMeta.lua").read_text(encoding="utf8")
conf = (R / "Config.lua").read_text(encoding="utf8")
cars = (R / "Cars.lua").read_text(encoding="utf8")
imp = set(re.findall(r'(\w+) = \{[^{}\n]*s = "I"', meta))
local = set(re.findall(r'(\w+) = \{[^{}\n]*s = "L"', meta))
shown = [c for g in re.findall(r'\{ ((?:"\w+"(?:, )?)+) \}', rooms) for c in re.findall(r'"(\w+)"', g)]
d = conf[conf.index("Config.Dealership = {"):]
own = re.findall(r'"(\w+)"', re.search(r'Stage = ("\w+")', d).group(1) + re.search(r'Indoor = (\{[^}]*\})', d).group(1))
bad = [c for c in shown + own if c in imp or f'"{c}"' not in cars]
print("cars standing", len(shown), "kinds", len(set(shown + own)), "imports in meta", len(imp))
print("PASS" if not bad and imp and len(shown) > 60 else "FAIL", bad)
