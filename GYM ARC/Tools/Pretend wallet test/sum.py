import json,glob,sys,re,collections,os
v=sys.argv[1]; R=os.path.dirname(os.path.abspath(__file__)); tot=0;w=0;pay=0;items=collections.Counter()
for f in sorted(glob.glob(R+'/logs/'+v+'_p*.json')):
    s=json.load(open(f)); sp=s['start']-s['wallet']; tot+=sp; w+=s['start']; pay+=sp>0
    for b in s['bought']: items[b['name']]+=1
    scr=[]; 
    for l in s['log']:
        if l[1] not in scr: scr.append(l[1])
    print(s['id'],s['start'],'spent',sp,[(b['name'],b['price'],'min',b['min'],b['screen']) for b in s['bought']],'done',s['done'],'| saw',' '.join(scr))
print('TOTAL',tot,'of',w,'= %.0f%%'%(100*tot/w),'payers',pay,dict(items))
