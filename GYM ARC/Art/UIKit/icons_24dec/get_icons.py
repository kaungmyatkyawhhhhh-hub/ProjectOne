# bigger pictures of the bought 3D UI Pack from Roblox's public thumbnail address. python get_icons.py
import json,urllib.request,time,os
ids=[l.strip() for l in open('../../Bought packs/3D UI Pack asset ids.txt') if l.strip()]
N={'07563910767':'starwings','02433134221':'bag','63089239848':'clock','00858417725':'star_grey','22055590328':'star_green','34385003943':'dumbbell','57758130514':'wing','31924736766':'gear','96008605478':'sound','42337304448':'star_black','89088670356':'screen','69584048529':'scroll','12812403924':'gifts','41386631584':'wand','11772831771':'sack','45131144281':'gem','28719725866':'star_fire','07714179216':'calendar','89842675584':'cash','90095108772':'coins','66628555036':'chest_open','51082928770':'chest','48039577598':'bolt','25393024431':'star_blue','51876852077':'book','13768130850':'treadmill','13783341736':'star_purple','22324878489':'trophy'}
want={i:n for i in ids for k,n in N.items() if i.endswith(k)}
# single icons from the other pack (full ids unknown there): none taken here
left=dict(want)
for go in range(8):
    if not left: break
    u='https://thumbnails.roblox.com/v1/assets?assetIds='+','.join(left)+'&size=420x420&format=Png&isCircular=false'
    try: d=json.load(urllib.request.urlopen(u,timeout=30))['data']
    except Exception as e: print('wait',e);time.sleep(25);continue
    for r in d:
        i=str(r['targetId'])
        if r['state']=='Completed' and i in left:
            try: open(f'pack/{left[i]}.png','wb').write(urllib.request.urlopen(r['imageUrl'],timeout=30).read());del left[i];time.sleep(.4)
            except Exception as e: print(left[i],e)
    time.sleep(6)
print(len(want),'wanted, missing:',list(left.values()))
