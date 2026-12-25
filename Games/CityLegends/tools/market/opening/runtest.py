import strip,sys
d=strip.mods()
for size in sys.argv[1:] or ('phone','pc'): print(size,*strip.test(d,size),sep='\n',flush=True)
