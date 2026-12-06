import json,urllib.request as u,os,sys,time
OUT=sys.argv[1]
G={'10769199336':'GYM ARC','10770904982':'Gym Monster','6443367640':'Gym Star','10131026507':'Power Lifters','1268927906':'Muscle Legends','5972059550':'Gym League','10271723279':'Ultimate Gym','9328395720':'Untitled Lifting','10020612607':'+1 Muscle AW','8669550197':'Muscle Transform','10775840886':'Anime Gym','5070804550':'UGG',
'383310974':'Adopt Me','10563114921':'Steal An Egg','3317771874':'Pet Sim 99','994732206':'Blox Fruits','10776692342':'Snipe Animals','7326934954':'99 Nights','10775233577':'Grow Wings','7436755782':'Grow a Garden','10775691788':'Throw Egg','10773149360':'Half Punch','5750914919':'Fisch','10773618503':'Ragdoll'}
def g(url): return json.load(u.urlopen(u.Request(url,headers={'User-Agent':'Mozilla/5.0'})))
ids=','.join(G)
d=g(f'https://thumbnails.roblox.com/v1/games/multiget/thumbnails?universeIds={ids}&countPerUniverse=5&defaults=true&size=768x432&format=Png&isCircular=false')['data']
meta={}
for e in d:
  uid=str(e['universeId']); n=G[uid].replace(' ','_')
  meta[n]=[]
  for i,t in enumerate(e['thumbnails']):
    if t.get('imageUrl'):
      p=os.path.join(OUT,f'{n}_{i}.png'); open(p,'wb').write(u.urlopen(t['imageUrl']).read()); meta[n].append(p)
  print(n,len(meta[n]))
ic=g(f'https://thumbnails.roblox.com/v1/games/icons?universeIds={ids}&size=256x256&format=Png&isCircular=false')['data']
for e in ic:
  n=G[str(e['targetId'])].replace(' ','_')
  if e.get('imageUrl'): open(os.path.join(OUT,f'icon_{n}.png'),'wb').write(u.urlopen(e['imageUrl']).read())
