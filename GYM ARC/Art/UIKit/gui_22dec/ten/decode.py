import json,sys
raw,key,out=sys.argv[1:4];R=json.load(open(raw));K=json.load(open(key));V={j:[K[j][c] for c in s] for j,s in R.items()}
for j,s in R.items(): assert len(set(s))==len(K[j]),j
json.dump(V,open(out,'w'));[print(j,' '.join(v)) for j,v in V.items()]
