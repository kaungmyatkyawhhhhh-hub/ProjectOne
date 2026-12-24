import strip,sys
d=strip.mods()
for size in sys.argv[1:] or ('phone','pc'): print(size,flush=True); strip.lua(d,size,TEST='1',TIER='Common')
