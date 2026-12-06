import copy,sys,payer_conv_sim as P
m=copy.deepcopy(P.BASE); m["new_players_per_day"]=1150; m["runs"]=20
pp,mult,wtp=float(sys.argv[1]),float(sys.argv[2]),float(sys.argv[3])
m["payer_potential"]=pp; m["wtp_median"]=wtp
for o in m["offers"]: o["impulse"]*=mult
rs=P.run(m)
for k,real in P.REAL_SALES_30D.items(): print(f"{k:28} sim {P.q([r['sales'][k] for r in rs],.5):5.0f} real {real*P.REAL_SCALE:4.0f}")
print("conv",P.q([r['conv'] for r in rs],.5),"arppu",P.q([r['arppu'] for r in rs],.5),"dau",P.q([r['dau'] for r in rs],.5),"earned",P.q([r['earned'] for r in rs],.5))
