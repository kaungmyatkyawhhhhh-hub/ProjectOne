import json,re,collections
k=json.load(open('key.json'))
res={}
for line in open('answers.txt',encoding='utf-8'):
    m=re.match(r'(\S+) FIRST: (\w) \| WHY: (.*) \| SECOND: (\w)',line.strip())
    rid,f,why,s=m.groups()
    row=k[rid]['row']
    res[rid]={'seg':k[rid]['seg'],'first':row[f],'second':row[s],'why':why}
json.dump(res,open('results.json','w'),indent=1)
segs=['young_casual','sim_grinders','real_gym','anime_dark','girls_social']
print('variant | total first | top2 |',' | '.join(segs))
for v in ['A2','V1','V2','V3']:
    r={a:b for a,b in res.items() if a.startswith(v+'_')}
    tot=sum(x['first']=='GYMARC' for x in r.values())
    t2=sum('GYMARC' in (x['first'],x['second']) for x in r.values())
    per=[sum(x['first']=='GYMARC' for x in r.values() if x['seg']==s) for s in segs]
    print(v,tot,'/20 |',t2,'/20 |',per)
for v in ['A2','V1','V2','V3']:
    c=collections.Counter(x['first'] for a,x in res.items() if a.startswith(v+'_'))
    print(v,dict(c))
print('--- non-ours firsts by segment')
for a,x in sorted(res.items()):
    if x['first']!='GYMARC': print(a,x['seg'],x['first'],'|',x['why'])
