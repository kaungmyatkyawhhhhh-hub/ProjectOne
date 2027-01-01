import sys,json,os,time
ROOT=os.path.dirname(os.path.abspath(__file__))
# item: (name, price, screens that show a buy button)
BASE={
 'vip':('VIP',299,['best','p_vip']),'2xexp':('2x EXP forever',249,['best','p_2xexp']),'autorep':('Auto Rep',249,['best','p_autorep']),
 '2xcoins':('2x Coins forever',149,['best','p_2xcoins']),'pumped':('Pumped',39,['best','p_pumped']),
 'royal':('Royal',299,['auras','auras_down']),'inferno':('Inferno',149,['auras','p_inferno']),'frostbite':('Frostbite',149,['auras']),
 'blackmarble':('Black Marble',249,['auras','auras_down']),'patina':('Patina',199,['auras','auras_down']),'rosegold':('Rose Gold',299,['auras_down']),
 'stamina':('Stamina 15 min',49,['boosts','p_stamina']),'2xexp15':('2x EXP 15 min',15,['boosts']),'pump':('Pump 30 min',25,['boosts']),
 'trainer':('Trainer slot',99,['boosts']),'party':('Party 2x for all',99,['boosts']),'dna':('DNA',99,['boosts','p_dna']),
 'coins15k':('15K coins',99,['boosts_down']),'coins45k':('45K coins',249,['boosts_down']),'coins150k':('150K coins',699,['boosts_down']),
 'dna3':('DNA x3',249,['boosts_down']),'dna10':('DNA x10',699,['boosts_down']),
 'starter':('Starter Pack',29,['packs','packs_down','p_starter']),'auto2x':('Auto Rep + 2x EXP',349,['packs','p_auto2x']),
 'vipcoins':('VIP + 2x Coins',329,['packs','packs_down']),'xmas':('Christmas Pass',399,['packs_down']),
}
TABS=['best','auras','boosts','packs']
def cfg(v):
    p=os.path.join(ROOT,v,'cfg.json')
    c={'items':{k:list(x) for k,x in BASE.items()},'down':['auras','boosts','packs'],'details':{'best':['vip','2xexp','autorep','2xcoins','pumped'],'auras':['inferno'],'boosts':['stamina','dna'],'packs':['starter','auto2x']}}
    if os.path.exists(p):
        j=json.load(open(p)); c['items'].update(j.pop('items',{})); c.update(j)
    return c
def main():
    pid,cmd,*a=sys.argv[1:]
    v=pid.split('_')[0]; f=os.path.join(ROOT,'logs',pid+'.json'); C=cfg(v)
    if cmd=='start':
        if os.path.exists(f): print('already started'); return show(json.load(open(f)),C,v)
        s={'id':pid,'start':int(a[0]),'wallet':int(a[0]),'screen':'walk','min':0,'bar':0,'bought':[],'log':[],'ask':None,'done':False}
    else: s=json.load(open(f))
    if s['done']: print('Your play time is over.'); return
    arg=a[0].lower() if a else ''
    s['log'].append([s['min'],s['screen'],cmd,' '.join(a)])
    if cmd=='go':
        s['ask']=None
        opts=choices(s,C)
        if arg not in opts: print('You cannot do that here.')
        elif arg=='leave': s['done']=True
        elif arg in('train','keep-lifting'):
            s['screen']='lift'; s['min']+=5
            have=[b['key'] for b in s['bought']]
            g=25*(2 if ('2xexp' in have or 'auto2x' in have) else 1)*(1.15 if 'pumped' in have else 1); s['bar']+=g
            auto='Auto Rep lifted for you while you watched. ' if('autorep' in have or 'auto2x' in have or 'autohour' in have or s.get('try')==1) else 'You tapped for every rep. Your stamina ran out twice and you had to wait for it. '
            if s.get('try')==1: s['try']=2; auto='Auto Rep lifted for you for the 3 free minutes. Then the free try ended and you tapped again. '
            if s.get('try')==1: s['try']=2; auto='Auto Rep lifted for you for the 3 free minutes. Then the free try ended and you tapped again. '
            print('You lifted for about 5 minutes, moving between machines. '+auto+'You got a little bigger.')
            while s['bar']>=100: s['bar']-=100; print('GROWTH SPURT! Your whole body got taller and bigger.')
            print('Growth Spurt bar: %d%%.'%s['bar'])
        elif arg=='stop-lifting' or arg=='close': s['screen']='walk'
        elif arg=='shop': s['screen']=C.get('shop_opens','best'); s['min']+=0.5
        elif arg=='try-free': s['try']=1; s['screen']='lift'; print('Auto Rep is on for 3 minutes, free. Keep lifting to see it.')
        elif arg=='try-free': s['try']=1; s['screen']='lift'; print('Auto Rep is on for 3 minutes, free. Keep lifting to see it.')
        elif arg=='tap-auto': s['screen']='p_autorep'
        elif arg=='tap-plus-coins': s['screen']='boosts_down'
        elif arg=='muscles': s['screen']='muscles'; s['min']+=0.5
        elif arg=='scroll-down': s['screen']+='_down'
        elif arg=='scroll-up': s['screen']=s['screen'].replace('_down','')
        elif arg=='back': s['screen']=s.get('tab','best')
        elif arg.startswith('look-'): s['tab']=s['screen']; s['screen']='p_'+arg[5:]
        else: s['screen']=arg
    elif cmd=='buy':
        it=C['items'].get(arg)
        if not it or s['screen'] not in it[2]: print('There is no buy button for that on this screen.')
        elif arg in [b['key'] for b in s['bought']]: print('You already have it.')
        elif it[1]>s['wallet']: print('Not enough Robux: %s costs %d, you have %d.'%(it[0],it[1],s['wallet'])); s['log'].append([s['min'],s['screen'],'short',arg])
        else: s['ask']=arg; print('Roblox window: Buy %s for %d Robux? Your balance after this will be %d. Answer with: yes  or  no'%(it[0],it[1],s['wallet']-it[1]))
    elif cmd in('yes','no'):
        if not s['ask']: print('Nothing to answer.')
        elif cmd=='yes':
            it=C['items'][s['ask']]; s['wallet']-=it[1]; s['bought'].append({'key':s['ask'],'name':it[0],'price':it[1],'min':s['min'],'screen':s['screen']}); print('Bought %s. %s'%(it[0],C.get('msg',{}).get(s['ask'],''))); s['ask']=None
        else: print('Cancelled.'); s['ask']=None
    if s['min']>=20 and not s['done']: print('(About 20 minutes have passed. You may still finish what you are doing, then leave.)')
    if s['min']>=30: s['done']=True
    json.dump(s,open(f,'w'))
    if s['done']: print('You left the game. Robux left: %d'%s['wallet'])
    else: show(s,C,v)
def choices(s,C):
    x=s['screen']
    if x=='walk': return ['train','shop','muscles','leave']
    if x=='lift': return ['keep-lifting','stop-lifting','tap-auto','tap-plus-coins','leave']
    if x=='muscles': return ['close','leave']
    o=[t for t in TABS if t!=x]+['close']
    if x.startswith('p_'): return ['back']+o+(['try-free'] if x=='p_autorep' and C.get('tryfree') and not s.get('try') else [])+(['try-free'] if x=='p_autorep' and C.get('tryfree') and not s.get('try') else [])
    b=x.replace('_down','')
    if x.endswith('_down'): o.append('scroll-up')
    elif b in C['down']: o.append('scroll-down')
    return o+['look-'+k for k in C['details'].get(b,[])]
def show(s,C,v):
    x=s['screen']
    print('PICTURE OF YOUR SCREEN: '+os.path.join(ROOT,v,x+'.jpg'))
    print('Minutes played: %s   Your Robux: %d'%(s['min'],s['wallet']))
    print('You can: go '+' | go '.join(choices(s,C)))
    b=[k for k,i in C['items'].items() if x in i[2]]
    if b: print('Buy buttons here: buy '+' | buy '.join(b))
main()
