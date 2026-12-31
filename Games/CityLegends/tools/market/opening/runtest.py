import strip,sys
d=strip.mods()
ok=True
for size in sys.argv[1:] or ('phone','pc'):
    out=strip.test(d,size); print(size,*out,sep='\n',flush=True)
    ok=ok and bool(__import__('re').match(r'[1-9]\d* checks, 0 wrong',out[-1])) # (31 Dec: a part that stops counts as wrong, no checks at all too)
sys.exit(not ok)
