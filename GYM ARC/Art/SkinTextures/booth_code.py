import sys
# python booth_code.py "A,B@Tmpl,C" [legs]  -> _booth_run.luau
looks=sys.argv[1].split(","); view="legs" if "legs" in sys.argv[2:] else "row"
src=open("SkinBooth.client.luau",encoding="utf-8").read()
src=src.replace("__LOOKS__","{"+",".join('"%s"'%l for l in looks)+"}").replace("__VIEW__",view)
open("_booth_run.luau","w",encoding="utf-8").write(src)
