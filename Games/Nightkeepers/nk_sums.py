"""Length and checksum of source files, the same sum as the Luau one-liner in INSTALL.md. Usage: python nk_sums.py [file ...]"""
import glob, os, sys, zlib
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), "src"))
for f in sys.argv[1:] or sorted(glob.glob("*.luau") + glob.glob("NKUI/*.luau")):
    b = open(f, "rb").read(); print(f.replace("\\", "/"), len(b), zlib.adler32(b))
