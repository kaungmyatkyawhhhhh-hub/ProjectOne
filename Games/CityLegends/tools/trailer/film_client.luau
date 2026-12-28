--!nocheck
-- film_client.luau: the film player of the 30 s trailer. Made by make_trailer.py, change film_client.src.luau, trailer.json or film.json.
-- Client of a Studio test Play, on foot, pasted into execute_luau AFTER stage_server.luau. The steps: README.md beside it.
--   _G.FILM.still(n, t)   freezes shot n at second t of the video and answers when it can be photographed
--   _G.FILM.shot(n, wait) plays one shot (black, then `wait` seconds later the first frame, black after the last)
--   _G.FILM.all(wait)     1 to 14 on one clock. Where the place or the hour changes the clock stands still behind black
--   _G.FILM.stop()        everything back as it was      _G.FILM.done()  the same, and the stage cars go too
--   _G.FILM.log()         what it said since the last call       _G.FILM.speed = 0.25  slow filming
local DATA = {cars={hero={id="lambrini_lp750"},patrol={id="toyoka_chaser",look={paint={244,246,250},accent={28,56,138},finish="gloss",plate="POLICE"},job="police"}},rest={by=0,bx=0,bz=0,pelPitch=0,pelYaw=0,pelRoll=0,chPitch=0,chYaw=0,chRoll=0,nkPitch=0,nkYaw=0,nkRoll=0,hipL=0,hipR=0,abL=3,abR=3,kneeL=0,kneeR=0,ankleL=0,ankleR=0,shL=0,shR=0,shYawL=0,shYawR=0,sabL=6,sabR=6,elL=8,elR=8,wrL=0,wrR=0},anims={lean_crossed_arms={length=1.875,keys={{t=0,pelPitch=7,chPitch=2,nkPitch=-6,nkYaw=0,hipL=4,hipR=20,abL=6,abR=4,kneeL=3,kneeR=30,shL=-14,sabL=16,elL=18,shR=6,sabR=14,elR=20},{t=0.45,pelPitch=8,chPitch=3,chYaw=-4,nkPitch=0,nkYaw=-10,hipL=4,hipR=22,abL=6,abR=4,kneeL=3,kneeR=32,shL=-20,sabL=22,elL=14,shR=-33,shYawR=44,sabR=38,elR=78},{t=1.1,pelPitch=8,chPitch=4,chYaw=4,nkPitch=6,nkYaw=24,hipL=4,hipR=22,abL=6,abR=4,kneeL=3,kneeR=32,shL=-20,sabL=22,elL=14,shR=-35,shYawR=45,sabR=40,elR=80},{t=1.875,pelPitch=8,chPitch=3,chYaw=0,nkPitch=-2,nkYaw=2,hipL=4,hipR=22,abL=6,abR=4,kneeL=3,kneeR=32,shL=-20,sabL=22,elL=14,shR=-35,shYawR=45,sabR=40,elR=80}}},run_bag_look_back={length=0.94,keys={{t=0,by=0.05,pelPitch=-6,chPitch=-10,hipL=48,hipR=-28,kneeL=70,kneeR=22,ankleL=5,ankleR=-22,shL=-38,shR=22,sabL=12,sabR=16,elL=85,elR=70},{t=0.117,by=-0.12,pelPitch=-6,chPitch=-10,hipL=26,hipR=-10,kneeL=18,kneeR=88,ankleL=6,ankleR=-10,shL=-8,shR=6,sabL=12,sabR=16,elL=85,elR=70},{t=0.234,by=0.05,pelPitch=-6,chPitch=-10,chYaw=12,nkYaw=30,hipL=-28,hipR=48,kneeL=22,kneeR=70,ankleL=-22,ankleR=5,shL=42,shR=10,sabL=12,sabR=16,elL=95,elR=70},{t=0.352,by=-0.12,pelPitch=-6,chPitch=-10,chYaw=22,nkYaw=62,hipL=-10,hipR=26,kneeL=88,kneeR=18,ankleL=-10,ankleR=6,shL=10,shR=14,sabL=12,sabR=16,elL=90,elR=70},{t=0.469,by=0.05,pelPitch=-6,chPitch=-10,chYaw=24,nkYaw=68,hipL=48,hipR=-28,kneeL=70,kneeR=22,ankleL=5,ankleR=-22,shL=-38,shR=22,sabL=12,sabR=16,elL=85,elR=70},{t=0.586,by=-0.12,pelPitch=-6,chPitch=-10,chYaw=20,nkYaw=60,hipL=26,hipR=-10,kneeL=18,kneeR=88,ankleL=6,ankleR=-10,shL=-8,shR=6,sabL=12,sabR=16,elL=85,elR=70},{t=0.703,by=0.05,pelPitch=-6,chPitch=-10,chYaw=6,nkYaw=16,hipL=-28,hipR=48,kneeL=22,kneeR=70,ankleL=-22,ankleR=5,shL=42,shR=10,sabL=12,sabR=16,elL=95,elR=70},{t=0.82,by=-0.12,pelPitch=-6,chPitch=-10,hipL=-10,hipR=26,kneeL=88,kneeR=18,ankleL=-10,ankleR=6,shL=10,shR=14,sabL=12,sabR=16,elL=90,elR=70},{t=0.94,by=0.05,pelPitch=-6,chPitch=-10,hipL=48,hipR=-28,kneeL=70,kneeR=22,ankleL=5,ankleR=-22,shL=-38,shR=22,sabL=12,sabR=16,elL=85,elR=70}}},slide_into_seat={length=0.7,keys={{t=0,pelPitch=-6,chPitch=-10,hipL=10,hipR=-14,kneeL=14,kneeR=20,shL=30,shR=45,sabR=22,elL=30,elR=20},{t=0.18,by=-0.5,pelPitch=-8,chPitch=-24,nkPitch=12,hipL=36,hipR=80,abR=20,kneeL=52,kneeR=62,ankleL=8,shL=60,shR=62,sabL=18,sabR=24,elL=20,elR=25},{t=0.38,by=-1.1,pelPitch=4,chPitch=-16,nkPitch=8,hipL=60,hipR=86,abR=8,kneeL=80,kneeR=50,ankleL=4,shL=70,shR=70,sabL=10,elL=25,elR=20},{t=0.55,by=-1.4,pelPitch=12,chPitch=-2,hipL=78,hipR=82,kneeL=46,kneeR=40,shL=66,shR=66,elL=18,elR=18},{t=0.7,by=-1.4,pelPitch=14,hipL=82,hipR=82,kneeL=32,kneeR=32,shL=60,shR=60,elL=16,elR=16}},root={{0,-6.2,0,3.2,-15},{0.18,-5.2,0,1.2,-60},{0.38,-3.6,-0.3,0.4,-45},{0.55,-2.4,-0.9,0.1,-12}}},wave_down_taxi={length=1.875,keys={{t=0,shR=20,elR=20},{t=0.24,chPitch=-4,chYaw=-8,nkYaw=-18,hipL=-6,hipR=16,kneeR=8,shL=12,shR=110,sabR=24,elL=20,elR=40},{t=0.47,by=0.05,chPitch=2,chYaw=-10,nkYaw=-22,hipL=-8,hipR=14,kneeR=6,shL=-10,shR=168,sabR=22,elL=20,elR=14},{t=0.7,chYaw=-10,nkYaw=-22,hipL=-8,hipR=14,kneeR=6,shL=-6,shR=160,sabR=2,elL=20,elR=36,wrR=-10},{t=0.94,by=0.05,chPitch=2,chYaw=-10,nkYaw=-22,hipL=-8,hipR=14,kneeR=6,shL=-10,shR=168,sabR=26,elL=20,elR=12,wrR=10},{t=1.17,chYaw=-10,nkYaw=-22,hipL=-8,hipR=14,kneeR=6,shL=-6,shR=160,sabR=2,elL=20,elR=36,wrR=-10},{t=1.41,by=0.05,chPitch=2,chYaw=-10,nkYaw=-20,hipL=-8,hipR=14,kneeR=6,shL=-10,shR=168,sabR=26,elL=20,elR=12,wrR=10},{t=1.875,chPitch=-3,chYaw=-4,nkYaw=-12,hipL=-2,hipR=6,kneeR=4,shL=4,shR=60,sabR=10,elL=14,elR=30}}},hand_on_wheel={length=1.875,steer={{0,0},{0.3,0.06},{0.47,-0.12},{0.94,-0.85},{1.25,-1},{1.55,-0.75},{1.875,-0.35}}},grip_the_bars={length=1.875,keys={{t=0,chPitch=-4,shL=117,shR=117,sabL=0,sabR=0,elL=36,elR=36,nkYaw=16,kneeL=4,kneeR=4,hipL=4,hipR=4},{t=0.28,chPitch=-12,shL=119,shR=119,sabL=0,sabR=0,elL=57,elR=57,nkPitch=6,nkYaw=20,kneeL=4,kneeR=4,hipL=4,hipR=4},{t=0.469,chPitch=-5,shL=116,shR=116,sabL=0,sabR=0,elL=40,elR=40,nkYaw=4,kneeL=4,kneeR=4,hipL=4,hipR=4},{t=0.55,chPitch=0,nkYaw=-10,kneeL=12,kneeR=12,hipL=10,hipR=10,shL=85,shR=85,sabL=4,sabR=4,elL=105,elR=105},{t=0.68,chPitch=2,nkYaw=-26,kneeL=12,kneeR=12,hipL=10,hipR=10,shL=20,shR=14,sabL=4,sabR=4,elL=105,elR=105},{t=0.82,pelPitch=-6,chPitch=-13,nkPitch=10,nkYaw=8,hipL=38,hipR=10,kneeL=46,kneeR=34,shL=24,shR=-26,sabL=6,sabR=6,elL=85,elR=75},{t=1.875,pelPitch=-6,chPitch=-13,nkPitch=10,nkYaw=8,hipL=38,hipR=10,kneeL=46,kneeR=34,shL=24,shR=-26,sabL=6,sabR=6,elL=85,elR=75}}},run_out={length=0.94,keys={{t=0,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=48,hipR=-28,kneeL=70,kneeR=22,ankleL=5,ankleR=-22,shL=-38,shR=42,sabL=8,sabR=8,elL=85,elR=95},{t=0.117,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=26,hipR=-10,kneeL=18,kneeR=88,ankleL=6,ankleR=-10,shL=-8,shR=10,sabL=8,sabR=8,elL=85,elR=90},{t=0.234,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=-28,hipR=48,kneeL=22,kneeR=70,ankleL=-22,ankleR=5,shL=42,shR=-38,sabL=8,sabR=8,elL=95,elR=85},{t=0.352,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=-10,hipR=26,kneeL=88,kneeR=18,ankleL=-10,ankleR=6,shL=10,shR=-8,sabL=8,sabR=8,elL=90,elR=85},{t=0.469,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=48,hipR=-28,kneeL=70,kneeR=22,ankleL=5,ankleR=-22,shL=-38,shR=42,sabL=8,sabR=8,elL=85,elR=95},{t=0.586,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=26,hipR=-10,kneeL=18,kneeR=88,ankleL=6,ankleR=-10,shL=-8,shR=10,sabL=8,sabR=8,elL=85,elR=90},{t=0.703,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=-28,hipR=48,kneeL=22,kneeR=70,ankleL=-22,ankleR=5,shL=42,shR=-38,sabL=8,sabR=8,elL=95,elR=85},{t=0.82,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=-10,hipR=26,kneeL=88,kneeR=18,ankleL=-10,ankleR=6,shL=10,shR=-8,sabL=8,sabR=8,elL=90,elR=85},{t=0.94,pelPitch=-7,chPitch=-12,nkPitch=12,hipL=48,hipR=-28,kneeL=70,kneeR=22,ankleL=5,ankleR=-22,shL=-38,shR=42,sabL=8,sabR=8,elL=85,elR=95}}}},places={avenue={34690,60,26900},park={32700,200,37700},prison={35136,60,27667}},shots={{n=1,from=0,to=1.875,hour=21,place="avenue",traffic="far",glare=0.6,shake=0.03,roll={{0,0},{1.40625,-3},{1.875,0}},cars={{who="hero",path={{0,34716.4,49.4,26690},{0.23438,34720.8,49.7,26655.1},{0.46875,34725.1,50,26620.2},{0.70312,34729.5,50.3,26585.3},{0.9375,34733.7,50.5,26550.4},{1.17188,34737.8,50.7,26515.5},{1.40625,34742,50.9,26480.6},{1.64062,34746.1,51,26445.7},{1.875,34750.3,51.1,26410.8}},beam="low",driver=true,eng={{0,0.9,1,4},{1.875,1,1,4}}}},props={{who="Traffic_D_ybs",path={{0,34718.7,50.2,26590.7},{0.23438,34720.5,50.3,26576.7},{0.46875,34722.2,50.4,26562.8},{0.70312,34723.8,50.5,26548.8},{0.9375,34725.5,50.6,26534.8},{1.17188,34727.1,50.7,26520.9},{1.40625,34728.8,50.7,26506.9},{1.64062,34730.4,50.8,26492.9},{1.875,34732.1,50.9,26479}}},{who="Traffic_E_toyoka_chaser",white=true,path={{0,34735.8,50,26615.1},{0.23438,34737.6,50.2,26601.1},{0.46875,34739.3,50.3,26587.1},{0.70312,34741,50.4,26573.2},{0.9375,34742.7,50.5,26559.2},{1.17188,34744.4,50.5,26545.3},{1.40625,34746,50.6,26531.3},{1.64062,34747.7,50.7,26517.3},{1.875,34749.3,50.8,26503.4}}}},people={},cam={{0,34724.1,51.6,26668.6,34716.6,51.4,26688,45},{0.23438,34728.4,51.9,26633.9,34721,51.7,26653.1,45},{0.46875,34732.7,52.2,26599.9,34725.4,52,26618.2,45},{0.70312,34736.8,52.4,26566.7,34729.7,52.3,26583.4,45},{0.9375,34740.6,52.6,26534.6,34733.9,52.5,26548.5,47},{1.17188,34744.3,52.8,26503.7,34738.1,52.7,26513.5,52},{1.40625,34747.8,52.9,26474.1,34743.8,53.3,26461.2,57},{1.64062,34750.6,53,26450.3,34749.4,53.5,26409.9,60},{1.875,34753.5,53.1,26426.6,34753.4,53.5,26374.9,60}}},{n=2,from=1.875,to=3.75,hour=21,place="avenue",traffic="far",glare=0.6,low=true,shake=0.012,cars={{who="hero",path={{1.875,34753.9,51.1,26380},{2.34375,34758.9,51.2,26335.8},{2.8125,34763.9,51.2,26291.5},{3.28125,34771.7,51.1,26247.7},{3.75,34779,51,26203.8}},beam="low",driver=true,side={{2.34375,0},{3.28125,-10}},steer="hand_on_wheel",eng={{1.875,0.62,0.5,4},{3.75,0.72,0.6,4}}}},props={},people={},rig={eye={{1.875,-4.9,-0.8,3},{3.75,-4.7,-0.6,1.4}},look={{1.875,-2.2,-0.75,-5.2},{3.75,-2.3,-0.7,-5.4}},fov={{1.875,60},{3.75,55}}}},{n=3,from=3.75,to=5.625,hour=21,place="prison",traffic="off",lamp={at={-2,1.5,0},bright=1.4,range=32,angle=75,color={255,226,190}},prison={rooms={"InsideCells"},lights=true,door={cell=4,keys={{4.21875,0},{4.775,1}}}},cars={},props={},people={{who="player",act="breakout",wait="grip_the_bars",run="run_out",at=3.75,face={-0.62022,0.784428},path={{4.65,35178.99,37.25,27680.17},{4.785,35178.9,36.8,27680.6},{4.9,35178.13,36.3,27681.97},{5.02,35178.03,36.3,27684.69},{5.15625,35178.9,36.3,27687.94},{5.39,35181.58,36.3,27692.61},{5.625,35184.92,36.3,27696.77}}}},cam={{3.75,35176.33,42.9,27687.81,35178.92,41.8,27680.17,30},{4.21875,35176.39,42.7,27688.37,35178.86,41.7,27680.25,33},{4.6875,35177.41,41.2,27691.6,35178.61,40.8,27681.21,50},{5.15625,35183.75,39.8,27697.76,35178.65,40.8,27687.61,56},{5.625,35190.88,39.4,27702.13,35184.02,41.1,27695.81,62}}},{n=4,from=5.625,to=8.90625,kind="crate",cars={},props={},people={},start=5.02,reveal=7.5,crate="Premium",rarity="Legendary",car="lambrini_lp750"},{n=5,from=8.90625,to=11.25,hour=17.1,place="avenue",traffic="far",expo=-0.35,cars={{who="hero",path={{8.90625,34735,46.8,26983.5},{9.375,34684.4,46.8,26979.8},{9.84375,34650.7,46.6,27009.2},{10.3125,34636.2,46.4,27050.7},{10.7812,34629.6,46,27093.1},{11.25,34626,45.6,27135}},beam="low",driver=true,drift={{8.90625,4},{9.35,11},{9.9,11},{10.5,2},{10.9,0}},smoke={{8.90625,1},{10.1,0}},eng={{8.90625,0.8,0.7,2},{9.8,1,1,2},{9.81,0.7,1,3},{10.7,1,1,3},{10.71,0.74,1,4},{11.25,0.86,1,4}}}},props={},people={},cam={{8.90625,34676,49.5,26932,34692,48,26980,52},{9.375,34672,52,26936,34684,49,26992,52},{9.84375,34667,57,26944,34664,53,27040,53},{10.3125,34662,63,26956,34656,58,27100,54},{10.7812,34657,70,26970,34652,64,27180,55},{11.25,34653,76,26984,34652,70,27260,56}}},{n=6,from=11.25,to=12.6562,hour=21,kind="atm",place="avenue",traffic="far",sine=true,cars={},props={},people={},cam={{11.25,34609.2,44.6,27658,34614.1,43.8,27660.7,52},{12.6562,34610.1,44.4,27658.7,34614.1,43.7,27660.7,48}},atm="atm1",lead=1,catch={11.25,11.719,12.188}},{n=7,from=12.6562,to=15,hour=21,place="avenue",traffic="far",lamp={at={-2.5,1.5,0},bright=2.2,range=34,angle=60,color={255,226,190}},low=true,sine=true,cars={{who="hero",path={{12.6562,34606.6,40,27638},{15,34606.6,40,27638}},beam="drl",face={0.132,-0.991},driver={14.29,99},doors={L={{0,1},{14.3,0}}},eng={{12.6562,0,0,0},{14.9,0.3,0.3,1}},off=14.9}},props={},people={{who="player",act="getaway",bag=true,swap=14.29,path={{12.6562,34604.9,39.9,27654.9},{13.106,34599.7,39.9,27647.2},{13.596,34600,40,27640.4}}}},cam={{12.6562,34598.9,42.6,27623.9,34600.8,42.7,27646.3,50},{13.125,34599.1,42.6,27624.5,34601.5,42.7,27644.7,49.1},{13.5938,34599.3,42.6,27625.1,34602.1,42.6,27643.1,48.1},{14.0625,34599.5,42.6,27625.7,34602.8,42.5,27641.5,47.2},{14.5312,34599.7,42.6,27626.2,34603.2,42.4,27640.5,46.2},{15,34599.9,42.6,27626.8,34603.2,42.3,27640.5,45.3}}},{n=8,from=15,to=16.875,hour=21,place="avenue",traffic="far",glare=0.5,shake=0.03,cars={{who="hero",path={{15,34606.7,40.4,27560},{15.4688,34615.7,41.1,27492.6},{15.9375,34624.6,41.9,27425.3},{16.4062,34633.5,42.9,27357.9},{16.875,34642.2,43.9,27290.5}},beam="low",driver=true,eng={{15,0.82,1,4},{16.875,0.95,1,4}}},{who="patrol",path={{15,34593.2,40.1,27606.4},{15.4688,34601.5,40.6,27535.8},{15.9375,34609.9,41.4,27465.3},{16.4062,34618.2,42.4,27394.8},{16.875,34626.3,43.4,27324.2}},beam="low",driver=true,siren=true,eng={{15,0.85,1,3},{16.875,0.95,1,3}}}},props={},people={},cam={{15,34605.4,43.2,27542.7,34606.7,43.3,27568.1,44},{15.4688,34614.3,43.9,27476.2,34615.7,43.9,27500.7,44},{15.9375,34623,44.7,27409.8,34624.6,44.7,27433.3,44},{16.4062,34631.7,45.7,27343.3,34633.4,45.7,27365.9,44},{16.875,34640.2,46.7,27276.9,34642.1,46.7,27298.5,44}}},{n=9,from=16.875,to=18.75,hour=21,place="avenue",traffic="far",cars={{who="hero",path={{16.875,34642.2,43.9,27290.5},{17.3438,34650.6,44.7,27223},{17.8125,34658.9,45.4,27155.6},{18.2812,34667.2,46,27088.1},{18.75,34675.2,46.6,27020.6}},beam="low",driver=true,eng={{16.875,0.95,1,4},{18.75,1,1,4}}},{who="patrol",path={{16.875,34637.8,43.4,27324.2},{17.3438,34646.4,44.3,27256.8},{17.8125,34654.5,45.1,27191},{18.2812,34660.4,45.5,27143},{18.75,34663.6,45.8,27117}},beam="high",driver=true,siren=true,eng={{16.875,0.95,1,3},{17.8,0.9,0,3},{18.75,0.45,0,3}}}},props={{who="Traffic_D_ybs",path={{16.875,34647.2,45.3,27168.3},{17.8125,34652.1,45.7,27129.2},{18.75,34656.9,46,27090.1}},side={{18.32,0},{18.95,4.6}}},{who="Traffic_H_carry",path={{16.875,34665.4,45.1,27183.8},{17.3438,34667.9,45.4,27164.2},{17.8125,34670.3,45.6,27144.7},{18.2812,34672.8,45.7,27125.2},{18.75,34675.2,45.9,27105.6}}}},people={},cam={{16.875,34638.9,107.5,27316.3,34644.2,44.1,27274.6,50},{17.3438,34646.2,108.3,27258.3,34651.4,44.8,27216.6,50},{17.8125,34653.4,108.9,27200.3,34658.5,45.4,27158.6,50},{18.2812,34660.6,109.6,27142.3,34665.7,45.9,27100.6,50},{18.75,34667.6,110.1,27084.2,34672.6,46.4,27042.5,50}}},{n=10,from=18.75,to=20.625,hour=17.1,place="park",traffic="off",cars={},props={},people={},cam={{18.75,32682,180,37660,33107,378,37198,46},{20.625,32706,187,37634,33107,388,37198,45}}},{n=11,from=20.625,to=22.5,hour=17.1,place="avenue",traffic="far",lamp={at={-3,1.5,0},bright=2.4,range=30,angle=70,color={255,226,190}},sine=true,cars={{who="hero",path={{20.625,34593.5,43.8,27289.7},{22.5,34593.5,43.8,27289.7}},beam="drl",face={-0.128,0.992},doors={L={{0,0},{21.094,1}},R={{0,0},{21.094,1}}},off=99}},props={},people={{who="player",act="lean_crossed_arms",at=20.625,face={0.96,0.28},path={{20.625,34596.8,43.7,27294.6}}}},cam={{20.625,34609.5,46.6,27301.5,34594.6,46.6,27288.8,46},{22.5,34606.6,46.4,27299.3,34594.6,46.6,27288.8,44}}},{n=12,from=22.5,to=25.3125,hour=21,place="prison",traffic="off",lamp={at={-3,2,0},bright=3,range=60,angle=60,color={255,226,190}},prison={rooms={"Shell"},cable=true,lamp={i=3,from=4.8}},cars={{who="hero",path={{22.5,35064.27,35.9,27635.41}},beam="low",face={0.62022,-0.784428}}},props={},people={{who="player",act="cable",start=21.77,path={{22.5,35097.07,35.9,27635.85}}}},cam={{22.5,35098.78,69.9,27662.7,35129.58,70.9,27655.19,46},{22.9688,35095.71,67.2,27657.72,35123.16,68.7,27652.02,47},{23.4375,35090.75,63.2,27651.89,35113.05,65.1,27645.94,49},{23.9062,35081.2,56.4,27646.25,35102.31,59.3,27638.08,50},{24.375,35067.67,49.4,27643.2,35090.47,53.1,27630,51},{24.8438,35051.6,44.9,27645.79,35080.98,46.9,27623.14,47},{25.3125,35038.89,42.4,27649.77,35076.44,43.1,27620.82,41}}},{n=13,from=25.3125,to=28.125,hour=21,place="avenue",traffic="far",glare=0.35,shake=0.03,cars={{who="hero",path={{25.3125,34732.6,50.4,26560},{25.7812,34740.8,50.8,26490.2},{26.25,34749.2,51.1,26420.4},{26.7188,34757.2,51.2,26350.5},{27.1875,34765.3,51.2,26280.7},{27.6562,34777.9,51.1,26211.5},{28.125,34788,50.8,26141.9}},beam="low",driver=true,eng={{25.3125,0.75,1,4},{28.125,1.1,1,4}}}},props={},people={},cam={{25.3125,34739.1,53.8,26504.8,34732.6,52.3,26560,40},{25.7812,34747.3,53.8,26436.3,34740.8,52.7,26490.2,40},{26.25,34755,53.8,26370.4,34749.2,53,26420.4,40},{26.7188,34762,53.6,26307.2,34757.2,53.1,26350.5,40},{27.1875,34771.8,53.3,26247,34765.3,53.1,26280.7,40},{27.6562,34781.1,53,26189.5,34777.9,53,26211.5,40},{28.125,34789.1,52.6,26134.4,34788,52.7,26141.9,40}}},{n=14,from=28.125,to=30,kind="logo",cars={},props={},people={},wide=0.56,scale={{28.125,1.06},{28.4,1},{30,1.02}},image="rbxassetid://99124446834448"}}}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
assert(RunService:IsStudio() and RunService:IsClient(), "film_client: only in a test Play in Studio, on the client")
if _G.FILM then
pcall(_G.FILM.stop)
end
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui", 10)
local rad, clamp, abs = math.rad, math.clamp, math.abs
local V3, CF, ANG = Vector3.new, CFrame.new, CFrame.Angles
local UP = Vector3.yAxis
local AWAY = CF(34700, 20000, 27000)
local G = 28
local FILM = { speed = 1, friend = 0, police = 0 }
local lines, told = {}, {}
local function say(text, once)
if once and told[text] then
return
end
told[text] = true
table.insert(lines, text)
print("[FILM] " .. text)
end
function FILM.log()
local all = table.concat(lines, "\n")
table.clear(lines)
return all
end
local function find(parent, name, wait)
local o = parent and parent:WaitForChild(name, wait or 5)
if not o then
say(name .. " is not in " .. (if parent then parent.Name else "nothing") .. ": left out", true)
end
return o
end
local function try(what, f, ...)
local ok, a = pcall(f, ...)
if ok then
return a
end
say(what .. " failed: " .. tostring(a), true)
return nil
end
local modules = {}
local function module(name)
if modules[name] == nil then
local client = find(player:FindFirstChild("PlayerScripts"), "Client")
local m = client and find(client, name, 3)
modules[name] = m and try("loading " .. name, require, m) or false
end
return modules[name] or nil
end
local function smooth(k)
k = clamp(k, 0, 1)
return k * k * (3 - 2 * k)
end
local function curve(T, P, neverBack)
local n = #T
if n == 1 then
return function()
return P[1]
end
end
local D, M = {}, {}
for i = 1, n - 1 do
D[i] = (P[i + 1] - P[i]) / (T[i + 1] - T[i])
end
for i = 2, n - 1 do
local a, b = T[i] - T[i - 1], T[i + 1] - T[i]
if not neverBack then
M[i] = (D[i - 1] * b + D[i] * a) / (a + b)
elseif D[i - 1] * D[i] > 0 then
M[i] = 3 * (a + b) / ((2 * b + a) / D[i - 1] + (b + 2 * a) / D[i])
else
M[i] = 0
end
end
M[1], M[n] = D[1], D[n - 1]
if n > 2 then
local a, b = T[2] - T[1], T[3] - T[2]
M[1] = D[1] + (D[1] - D[2]) * (a / (a + b))
a, b = T[n] - T[n - 1], T[n - 1] - T[n - 2]
M[n] = D[n - 1] + (D[n - 1] - D[n - 2]) * (a / (a + b))
if neverBack then
M[1], M[n] = clamp(M[1], 0, 3 * D[1]), clamp(M[n], 0, 3 * D[n - 1])
end
end
return function(t)
if t <= T[1] then
return P[1] + M[1] * (t - T[1])
elseif t >= T[n] then
return P[n] + M[n] * (t - T[n])
end
local i = 1
while T[i + 1] < t do
i += 1
end
local h = T[i + 1] - T[i]
local u = (t - T[i]) / h
local u2, u3 = u * u, u * u * u
return P[i] * (2 * u3 - 3 * u2 + 1) + M[i] * ((u3 - 2 * u2 + u) * h) + P[i + 1] * (3 * u2 - 2 * u3) + M[i + 1] * ((u3 - u2) * h)
end
end
local function at(keys, t, soft, c)
c = c or 2
if t <= keys[1][1] then
return keys[1][c]
end
for i = 2, #keys do
local a, b = keys[i - 1], keys[i]
if t < b[1] then
local k = (t - a[1]) / (b[1] - a[1])
return a[c] + (b[c] - a[c]) * (if soft then smooth(k) else k)
end
end
return keys[#keys][c]
end
local function wayOf(keys, stop)
local T, P, U, n = {}, {}, { 0 }, #keys
for i, k in keys do
T[i], P[i] = k[1], V3(k[2], k[3], k[4])
if i > 1 then
U[i] = U[i - 1] + math.max((P[i] - P[i - 1]).Magnitude, 0.001)
end
end
if U[n] < 0.5 then
return { long = 0, at = function()
return P[1]
end, run = function()
return 0
end }
end
local shape = curve(U, P)
local S, W, K = { 0 }, { 0 }, { 0 }
for i = 1, n - 1 do
for j = 1, 12 do
local w = U[i] + (U[i + 1] - U[i]) * j / 12
table.insert(S, S[#S] + (shape(w) - shape(W[#W])).Magnitude)
table.insert(W, w)
end
K[i + 1] = S[#S]
end
if stop then
T[n] = stop
end
local run, long = curve(T, K, true), S[#S]
local first, last = (shape(0.05) - P[1]).Unit, (P[n] - shape(U[n] - 0.05)).Unit
return {
long = long,
run = function(t)
return if stop and t > stop then long else run(t)
end,
at = function(s)
if s <= 0 then
return P[1] + first * s
elseif s >= long then
return P[n] + last * (s - long)
end
local lo, hi = 1, #S
while hi - lo > 1 do
local mid = (lo + hi) // 2
if S[mid] <= s then
lo = mid
else
hi = mid
end
end
return shape(W[lo] + (W[hi] - W[lo]) * (s - S[lo]) / (S[hi] - S[lo]))
end,
}
end
local HALF = 4.3
local function groundOf(c, t, plain)
local w = c.way
local s = w.run(t)
local here = w.at(s)
local f
if w.long == 0 then
f = V3(c.face[1], 0, c.face[2]).Unit
else
local half = c.half or HALF
f = (w.at(s + half) - w.at(s - half)).Unit
if c.side then
local ahead = half / math.max((w.run(t + 0.05) - w.run(t - 0.05)) / 0.1, 8)
local right = f:Cross(UP).Unit
here += right * at(c.side, t, true)
f = (f * 2 * half + right * (at(c.side, t + ahead, true) - at(c.side, t - ahead, true))).Unit
end
end
if c.drift and not plain then
f = CFrame.fromAxisAngle(UP, rad(at(c.drift, t, true))) * f
end
return CFrame.lookAt(here, here + f)
end
local function motionOf(c, t)
if c.way.long == 0 then
return 0, 0, 0
end
local e, run = 0.1, c.way.run
local v = (run(t + e) - run(t - e)) / (2 * e)
local a = (run(t + 2 * e) - 2 * run(t) + run(t - 2 * e)) / (4 * e * e)
local f1, f2 = groundOf(c, t + e, true).LookVector, groundOf(c, t - e, true).LookVector
return v, a, math.atan2(f2:Cross(f1).Y, f2:Dot(f1)) / (2 * e)
end
local function bodyOf(c, t, height)
local v, a, turn = motionOf(c, t)
local ground = groundOf(c, t)
local roll, pitch = clamp(-v * turn / G * 1.4, -2.6, 2.6), clamp(a / G * 1.2, -1.5, 1.5)
return ground * ANG(rad(pitch), 0, rad(roll)) * CF(0, height / 2, 0), v, a, turn, ground
end
local function cameraOf(shot, t, hero)
t = clamp(t, shot.from, shot.to)
local long, u = shot.to - shot.from, nil
if shot.sine then
t = shot.from + long * (0.5 - 0.5 * math.cos(math.pi * (t - shot.from) / long))
end
local pos, look, fov, up = nil, nil, 60, UP
if shot.rig and shot.rig.look then
u = (t - shot.from) / long
local function mid(k)
local a, b = k[1], k[2]
return hero.cf * V3(a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u)
end
pos, look, up = mid(shot.rig.eye), mid(shot.rig.look), hero.cf.UpVector
fov = shot.rig.fov[1][2] + (shot.rig.fov[2][2] - shot.rig.fov[1][2]) * u
elseif shot.rig then
u = 0.5 - 0.5 * math.cos(math.pi * (t - shot.from) / long)
local a, b = shot.rig.eye[1], shot.rig.eye[2]
local eye = hero.model:GetAttribute("Eye") or V3(-1.3, 1, 0)
local mount = hero.model:GetAttribute("SteerMount") or CF(eye + V3(0, -0.8, -1.8))
local side = if eye.X < 0 then 1 else -1
pos = hero.cf * (eye + V3((a[2] + (b[2] - a[2]) * u) * side, a[3] + (b[3] - a[3]) * u, a[4] + (b[4] - a[4]) * u))
look, up = hero.cf * mount.Position, hero.cf.UpVector
fov = shot.rig.fov[1][2] + (shot.rig.fov[2][2] - shot.rig.fov[1][2]) * u
else
pos, look, fov = shot.camPos(t), shot.camLook(t), at(shot.cam, t, false, 8)
end
if shot.shake then
local k = shot.shake
pos += V3(math.noise(t * 7, 1.3) * k, math.noise(t * 9, 4.7) * k, math.noise(t * 7, 8.1) * k)
end
return CFrame.lookAt(pos, look, up) * ANG(0, 0, rad(if shot.roll then at(shot.roll, t, true) else 0)), fov, look
end
local JOINTS = {
"Root", "Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist",
"LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle",
}
for _, a in DATA.anims do
for _, k in a.keys or {} do
for ch, rest in DATA.rest do
if k[ch] == nil then
k[ch] = rest
end
end
end
end
local function poseOf(a, t)
local P, keys, i = {}, a.keys, 1
while i < #keys - 1 and keys[i + 1].t < t do
i += 1
end
local k = clamp((t - keys[i].t) / (keys[i + 1].t - keys[i].t), 0, 1)
k = 0.5 - 0.5 * math.cos(math.pi * k)
for ch in DATA.rest do
P[ch] = keys[i][ch] + (keys[i + 1][ch] - keys[i][ch]) * k
end
return P
end
local function A(x, y, z)
return ANG(rad(x), rad(y), rad(z))
end
local function jointsOf(P)
return {
Root = CF(P.bx, 0, P.bz) * A(P.pelPitch, P.pelYaw, P.pelRoll),
Waist = A(P.chPitch, P.chYaw, P.chRoll),
Neck = A(P.nkPitch, P.nkYaw, P.nkRoll),
LeftHip = A(P.hipL, 0, -P.abL),
RightHip = A(P.hipR, 0, P.abR),
LeftKnee = A(-P.kneeL, 0, 0),
RightKnee = A(-P.kneeR, 0, 0),
LeftAnkle = A(P.ankleL, 0, 0),
RightAnkle = A(P.ankleR, 0, 0),
LeftShoulder = A(P.shL, P.shYawL, -P.sabL),
RightShoulder = A(P.shR, P.shYawR, P.sabR),
LeftElbow = A(P.elL, 0, 0),
RightElbow = A(P.elR, 0, 0),
LeftWrist = A(P.wrL, 0, 0),
RightWrist = A(P.wrR, 0, 0),
}
end
local function piecesOf(p, X)
local out = { HumanoidRootPart = CFrame.identity }
for _, j in JOINTS do
local m = p.m[j]
out[m.Part1.Name] = out[m.Part0.Name] * m.C0 * X[j] * m.C1:Inverse()
end
return out
end
local function lowest(p, pieces)
local low = math.huge
for _, name in { "LeftFoot", "RightFoot" } do
local cf, h = pieces[name], p.parts[name].Size / 2
for _, x in { -h.X, h.X } do
for _, z in { -h.Z, h.Z } do
low = math.min(low, (cf * V3(x, -h.Y, z)).Y)
end
end
end
return low
end
local function posed(p, P)
local X = jointsOf(P)
local all = piecesOf(p, X)
local up = math.max(-p.stand - lowest(p, all) + math.max(P.by, 0), P.fly or -9)
if P.sit then
up += (P.sit - p.stand - all.Head.Y - up) * P.sitK
end
X.Root = CF(0, up, 0) * X.Root
return X
end
local function toeOf(o, P, side)
local half = o.parts[side .. "Foot"].Size / 2
return (piecesOf(o, jointsOf(P))[side .. "Foot"] * V3(0, -half.Y, -half.Z)).Z
end
local function gaitOf(o, long, name)
local a = DATA.anims[name]
local keys, g = a.keys, { T = {}, line = {}, per = a.length / long, long = a.length, keys = a.keys }
local half = keys[4].t - keys[2].t
local stay = clamp((toeOf(o, keys[3], "Left") - toeOf(o, keys[2], "Left")) * g.per, 0.05, half * 0.6)
for i = 1, #keys + 1 do
g.T[i] = keys[2].t + half * (i // 2 - 1) + (if i % 2 == 1 then stay else 0)
end
for ch in DATA.rest do
local v = {}
for i = 1, #keys + 1 do
v[i] = (keys[i] or keys[2])[ch]
end
g.line[ch] = curve(g.T, v)
end
g.land, g.off = -o.stand - lowest(o, piecesOf(o, jointsOf(keys[2]))), -o.stand - lowest(o, piecesOf(o, jointsOf(keys[3])))
return g
end
local function runPose(o, g, t)
local P, T, i = {}, g.T, 1
for ch in DATA.rest do
P[ch] = g.line[ch](t)
end
P.by = 0
while i < #T - 1 and T[i + 1] <= t do
i += 1
end
if i % 2 == 0 then
local side = if i % 4 == 2 then "Left" else "Right"
local hip = "hip" .. string.sub(side, 1, 1)
local want = toeOf(o, g.keys[i], side) + (t - T[i]) / g.per
for _ = 1, 3 do
local z = toeOf(o, P, side)
P[hip] += 1
P[hip] += (want - z) / (toeOf(o, P, side) - z) - 1
end
else
local u = (t - T[i]) / (T[i + 1] - T[i])
P.fly = g.off + (g.land - g.off) * u + 0.3 * u * (1 - u)
end
return P
end
local function getaway(p, o, t, car)
local way, slide = p.way, DATA.anims.slide_into_seat
local eye = car.model:GetAttribute("Eye") or V3(-1.3, 1, 0)
if not o.gait then
o.gait, o.slide = gaitOf(o, way.long, "run_bag_look_back"), {}
local T, last = { slide.length }, { [2] = eye.X, [3] = -1.1, [4] = eye.Z - 0.5, [5] = 0 }
for c = 2, 5 do
local v = {}
for i, k in slide.root do
T[i], v[i] = k[1], k[c]
end
T[#slide.root + 1], v[#slide.root + 1] = slide.length, last[c]
o.slide[c] = curve(T, v)
end
end
local begins = p.path[#p.path][1]
local s = clamp(way.run(t), 0, way.long)
local P = runPose(o, o.gait, o.gait.long * s / way.long)
local from = way.at(s)
local f = way.at(s + 1) - way.at(s - 1)
local heading = CFrame.lookAt(from, from + V3(f.X, 0, f.Z))
if t <= begins then
return heading, P
end
local u = math.min(t - begins, slide.length)
local Q, k = poseOf(slide, u), smooth(u / 0.16)
for ch, v in Q do
P[ch] += (v - P[ch]) * k
end
P.by = 0
P.fly = (P.fly or 0) * (1 - k) + o.slide[3](u) * k
P.sit, P.sitK = eye.Y + car.h / 2, smooth((u - 0.4) / 0.28)
local want = groundOf(p.car, t) * CF(o.slide[2](u), 0, o.slide[4](u)) * ANG(0, rad(o.slide[5](u)), 0)
return heading.Rotation:Lerp(want.Rotation, smooth(u / 0.2)) + want.Position, P
end
local function breakout(p, o, t)
local way = p.way
o.out = o.out or gaitOf(o, way.long, p.run)
local s = clamp(way.run(t), 0, way.long)
local P, Q = runPose(o, o.out, o.out.long * s / way.long), poseOf(DATA.anims[p.wait], t - p.at)
Q.ankleL, Q.ankleR = Q.kneeL - Q.hipL - Q.pelPitch, Q.kneeR - Q.hipR - Q.pelPitch
local k = smooth((t - p.path[1][1]) / 0.2)
for ch, v in Q do
P[ch] = v + (P[ch] - v) * k
end
P.fly = P.fly and P.fly * k
local from, f = way.at(s), way.at(s + 1) - way.at(s - 1)
local door = CFrame.lookAt(Vector3.zero, V3(p.face[1], 0, p.face[2]))
return door:Lerp(CFrame.lookAt(Vector3.zero, V3(f.X, 0, f.Z)), k) + from, P
end
local undo = {}
local function later(f)
table.insert(undo, f)
end
local function put(o, key, value)
local was = o[key]
later(function()
o[key] = was
end)
o[key] = value
end
local function attr(o, key, value)
if o:GetAttribute(key) ~= value then
o:SetAttribute(key, value)
end
end
local function putAttr(o, key, value)
local was = o:GetAttribute(key)
later(function()
o:SetAttribute(key, was)
end)
o:SetAttribute(key, value)
end
local veiled = {}
local function veil(model, much)
for _, d in model:GetDescendants() do
if d:IsA("BasePart") then
d.LocalTransparencyModifier = much
if much == 1 and d.CastShadow then
veiled[d], d.CastShadow = true, false
elseif much == 0 and veiled[d] then
veiled[d], d.CastShadow = nil, true
end
elseif d:IsA("Decal") then
d.LocalTransparencyModifier = much
elseif d:IsA("LayerCollector") or d:IsA("Light") or d:IsA("Beam") then
if much == 1 and d.Enabled then
veiled[d], d.Enabled = true, false
elseif much == 0 and veiled[d] then
veiled[d], d.Enabled = nil, true
end
end
end
end
local lowered = {}
local function lowLight(by)
local pools = workspace:FindFirstChild("LampPools")
for _, b in if pools then pools:GetDescendants() else {} do
if b:IsA("Beam") then
for _, a in { b.Attachment0, b.Attachment1 } do
local was = lowered[a]
if by and (not was or (a.WorldPosition - was).Magnitude > 0.001) then
a.WorldPosition -= V3(0, by, 0)
lowered[a] = a.WorldPosition
elseif not by and was then
if (a.WorldPosition - was).Magnitude < 0.001 then
a.WorldPosition += V3(0, 0.11, 0)
end
lowered[a] = nil
end
end
end
end
end
local shots = {}
for _, s in DATA.shots do
shots[s.n] = s
if s.cam then
local T, P, L = {}, {}, {}
for i, k in s.cam do
T[i], P[i], L[i] = k[1], V3(k[2], k[3], k[4]), V3(k[5], k[6], k[7])
end
s.camPos, s.camLook = curve(T, P), curve(T, L)
end
for _, list in { s.cars, s.props, s.people } do
for _, c in list do
c.way = wayOf(c.path, c.stop)
end
end
end
local S = { mode = "off", shot = nil, t = 0, cam = CFrame.identity, fov = 60, look = Vector3.zero, dt = 0 }
local cars, props, people = {}, {}, {}
local stage, black, cover, logo, quiet = nil, nil, nil, nil, nil
local camera = workspace.CurrentCamera
local OURS = { FilmBlack = true, FilmQuiet = true, FilmCrate = true, CrateLight = true }
local function hideWords()
local was = {}
local function off(g)
if (g:IsA("ScreenGui") or g:IsA("BillboardGui")) and not OURS[g.Name] and was[g] == nil then
was[g] = g.Enabled
g.Enabled = false
end
end
for _, g in gui:GetDescendants() do
off(g)
end
local conns = { gui.ChildAdded:Connect(off) }
local function sign(g)
if g:IsA("BillboardGui") and g:FindFirstChildWhichIsA("TextLabel", true) then
off(g)
end
end
for _, d in workspace:GetDescendants() do
if d.ClassName == "BillboardGui" then
sign(d)
end
end
table.insert(conns, workspace.DescendantAdded:Connect(function(d)
if d.ClassName == "BillboardGui" then
task.defer(sign, d)
end
end))
later(function()
for _, c in conns do
c:Disconnect()
end
for g, on in was do
g.Enabled = on
end
end)
S.off = function()
for g in was do
if g.Enabled then
g.Enabled = false
end
end
end
for _, name in { "PlayerList", "Health", "Backpack", "Chat", "EmotesMenu", "Captures" } do
local ok, kind = pcall(function()
return Enum.CoreGuiType[name]
end)
if ok and kind then
local on = try("asking for " .. name, StarterGui.GetCoreGuiEnabled, StarterGui, kind)
later(function()
StarterGui:SetCoreGuiEnabled(kind, on ~= false)
end)
try("hiding " .. name, StarterGui.SetCoreGuiEnabled, StarterGui, kind, false)
end
end
local okTop, top = pcall(StarterGui.GetCore, StarterGui, "TopbarEnabled")
pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", false)
later(function()
StarterGui:SetCore("TopbarEnabled", not okTop or top ~= false)
end)
for _, name in { "BubbleChatConfiguration", "ChatWindowConfiguration", "ChatInputBarConfiguration" } do
local c = TextChatService:FindFirstChildOfClass(name)
if c then
try("hiding " .. name, put, c, "Enabled", false)
end
end
put(ProximityPromptService, "Enabled", false)
put(UserInputService, "MouseIconEnabled", false)
for _, pl in Players:GetPlayers() do
local hum = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
if hum then
put(hum, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None)
end
end
end
local function hideSelf()
local char = player.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if not root then
return false
end
put(root, "Anchored", true)
local was = {}
for _, d in char:GetDescendants() do
if d:IsA("BasePart") or d:IsA("Decal") then
was[d] = d.LocalTransparencyModifier
end
end
S.self = function()
for d in was do
d.LocalTransparencyModifier = 1
end
end
later(function()
for d, v in was do
d.LocalTransparencyModifier = v
end
end)
return true
end
local function lookOf(who)
local id = if who == "player" then player.UserId else FILM[who] or 0
local other = nil
for _, pl in Players:GetPlayers() do
if pl ~= player then
other = pl
end
end
if id == 0 and other then
id = other.UserId
end
local someone = if who == "player" then player else other
local hum = someone and someone.UserId == id and someone.Character and someone.Character:FindFirstChildOfClass("Humanoid")
local desc = hum and try("the look of " .. who, hum.GetAppliedDescription, hum)
if not desc and id > 0 then
desc = try("the look of " .. who, Players.GetHumanoidDescriptionFromUserId, Players, id)
end
if desc then
return desc, false
end
say(who .. ": a plain figure (set _G.FILM." .. who .. " = a UserId, or test with two players)", true)
local d = Instance.new("HumanoidDescription")
local skin, shirt, legs = Color3.fromRGB(214, 160, 120), Color3.fromRGB(56, 108, 176), Color3.fromRGB(42, 46, 58)
d.HeadColor, d.LeftArmColor, d.RightArmColor = skin, skin, skin
d.TorsoColor, d.LeftLegColor, d.RightLegColor = shirt, legs, legs
d.Shirt, d.Pants = 398633584, 398633812
return d, true
end
local function newPerson(who)
local desc, plain = lookOf(who)
local rig = try("the figure " .. who, Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R15)
if not rig then
return nil
end
rig.Name = "Film_" .. who
local p = { rig = rig, root = rig:FindFirstChild("HumanoidRootPart"), m = {}, parts = {}, size = 1 }
for _, d in rig:GetDescendants() do
if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then
local m = Instance.new("Motor6D")
m.Name = d.Name
m.Part0, m.Part1 = d.Attachment0.Parent, d.Attachment1.Parent
m.C0, m.C1 = d.Attachment0.CFrame, d.Attachment1.CFrame
m.Parent = d.Parent
d:Destroy()
elseif d:IsA("LuaSourceContainer") or d:IsA("Animator") then
d:Destroy()
elseif d:IsA("BasePart") then
d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, true
p.parts[d.Name] = d
end
end
for _, j in JOINTS do
local m = rig:FindFirstChild(j, true)
if not (m and m:IsA("Motor6D") and m.Part0 and m.Part1) then
say(who .. ": the joint " .. j .. " is missing, no figure", true)
rig:Destroy()
return nil
end
p.m[j] = m
end
local hum = rig:FindFirstChildOfClass("Humanoid")
if hum then
hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
hum.EvaluateStateMachine = false
end
local rest = {}
for ch, v in DATA.rest do
rest[ch] = v
end
p.stand = -lowest(p, piecesOf(p, jointsOf(rest)))
if plain then
local hair = ReplicatedStorage:FindFirstChild("PedKit")
hair = hair and hair:FindFirstChild("Hair")
hair = hair and hair:FindFirstChildWhichIsA("BasePart")
if hair then
hair = hair:Clone()
hair.Anchored, hair.CanCollide, hair.Color = false, false, Color3.fromRGB(28, 22, 20)
local w = Instance.new("Weld")
w.Part0, w.Part1, w.C0 = p.parts.Head, hair, hair:GetAttribute("Off") or CF(0, 0.5, 0)
w.Parent, hair.Parent = hair, rig
end
end
p.root.Anchored = true
p.root.CFrame = AWAY
rig.Parent = stage
return p
end
local function giveBag(p)
local kit = ReplicatedStorage:FindFirstChild("GunKitClient")
local bag = kit and kit:FindFirstChild("Bag")
if not bag then
say("GunKitClient.Bag is not there: he runs without the bag", true)
return
end
bag = bag:Clone()
bag.Size *= 1.35 / math.max(bag.Size.Y, 0.1)
bag.Anchored, bag.CanCollide, bag.CanQuery, bag.CanTouch, bag.Massless = false, false, false, false, true
local w = Instance.new("Weld")
w.Part0, w.Part1 = p.parts.RightHand, bag
w.Parent, bag.Parent = bag, p.rig
p.bag, p.bagWeld = bag, w
p.bagTurn = if bag.Size.X > bag.Size.Z then math.pi / 2 else 0
end
local function newDriver(who, car)
local DB = module("DriverBody")
if not DB then
say("DriverBody is not in this version: nobody sits in the cars", true)
return nil
end
local rig = nil
if who == "player" then
rig = try("the driver", DB.rig, player.UserId)
else
rig = try("the driver", Players.CreateHumanoidModelFromDescription, Players, (lookOf(who)), Enum.HumanoidRigType.R6)
end
local body = rig and try("seating the driver", DB.seat, rig, car.model)
if not body then
return nil
end
local arms = {}
for side, name in { L = "Left Arm", R = "Right Arm" } do
local a = rig:FindFirstChild(name)
if a and car.model:GetAttribute("Grip" .. side) then
table.insert(body.parts, a)
table.insert(body.offs, CFrame.identity)
table.insert(body.cfs, CFrame.identity)
arms[side] = { part = a, i = #body.parts }
end
end
rig.Parent = stage
return { DB = DB, body = body, arms = arms }
end
local function putDriver(d, car, turn, hidden)
local mount = car.model:GetAttribute("SteerMount")
if mount then
local wheel = mount * ANG(0, 0, turn)
for side, a in d.arms do
local from = if side == "L" then d.body.shoulderL else d.body.shoulderR
local hand = (wheel * CF(car.model:GetAttribute("Grip" .. side))).Position
local tip = hand + (hand - from).Unit * 0.2
local long = (tip - from).Magnitude
if abs(a.part.Size.Y - long) > 0.03 then
a.part.Size = V3(0.44, long, 0.44)
end
d.body.offs[a.i] = CFrame.lookAt((from + tip) / 2, tip) * ANG(math.pi / 2, 0, 0)
end
end
d.DB.place(d.body, car.cf, hidden)
end
local function newCar(who)
local model = find(find(workspace, "PlayerCars"), "Film_" .. who, 12)
if not model then
say("no " .. who .. ": run stage_server.luau on the server first", true)
return nil
end
local stop = os.clock() + 25
while not model:GetAttribute("Skinned") and os.clock() < stop do
task.wait(0.1)
end
if not model:GetAttribute("Skinned") then
say(who .. ": the game did not put its body on in 25 s", true)
end
local root = model.PrimaryPart or find(model, "Chassis")
if not root then
return nil
end
root.Anchored, root.CanCollide = true, false
local c = { model = model, root = root, h = model:GetAttribute("Height") or 4, cf = AWAY, doors = {}, wheel = {} }
for _, side in { "L", "R" } do
c.doors[side] = root:FindFirstChild("SkinDoor" .. side)
end
for _, d in model:GetDescendants() do
local w = d:GetAttribute("SteerOffset") and d:FindFirstChildOfClass("Weld")
if w then
table.insert(c.wheel, { w = w, off = d:GetAttribute("SteerOffset") })
end
end
return c
end
local function newProp(p)
local TB = module("TrafficBodies")
local model = TB and try(p.who, TB.buildNamed, p.who, Random.new(7))
if not model or not model.PrimaryPart then
say(p.who .. " is not among the traffic models: left out", true)
return nil
end
local o = { model = model, root = model.PrimaryPart, h = model:GetAttribute("Height") or 5, r = model:GetAttribute("WheelR") or 1.1, wheels = {} }
o.root.Anchored = true
for _, d in model:GetDescendants() do
if d:IsA("Motor6D") and d.Name == "BodyTilt" then
o.tilt = d
elseif d:IsA("Motor6D") then
table.insert(o.wheels, d)
elseif d:IsA("BasePart") then
d.CanCollide = false
if p.white and d:GetAttribute("TrafficPaint") then
d.Color = Color3.fromRGB(242, 242, 238)
end
end
end
o.root.CFrame = AWAY
model.Parent = stage
return o
end
local jail, held = nil, {}
local function hold(o, key, value)
local h = held[o]
if not h or o[key] ~= value then
h = { key = key, was = o[key] }
held[o] = h
o[key] = value
end
end
local function letGo()
for o, h in held do
o[h.key] = h.was
end
table.clear(held)
end
local function kitPiece(kit, name)
local from = find(kit, name)
if not from then
return nil
end
local c = from:Clone()
c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CFrame = true, false, false, false, AWAY
c.Parent = stage
return { part = c, off = from:GetAttribute("Off") or CFrame.identity }
end
local function jailCast()
if jail ~= nil then
return
end
local kit, data = ReplicatedStorage:FindFirstChild("PrisonKit"), ReplicatedStorage:FindFirstChild("Shared")
data = kit and data and data:FindFirstChild("PrisonData")
local JD = data and try("loading PrisonData", require, data)
if not JD then
jail = false
say("the big prison is not in this version: shots 3 and 12 have no door, no cable, no search lamp", true)
return
end
jail = { JD = JD, F = JD.Frame, game = {}, door = kitPiece(kit, "CellDoor"), handle = kitPiece(kit, "CableHandle"), head = kitPiece(kit, "LampHead"), glass = kitPiece(kit, "LampGlass") }
end
local function hang(piece, where)
if piece then
piece.part.CFrame = jail.F * where * piece.off
end
end
local function jailAway()
letGo()
if jail then
for _, name in { "door", "handle", "head", "glass" } do
if jail[name] then
jail[name].part.CFrame = AWAY
end
end
if jail.ray then
jail.disc.CFrame, jail.ray.Enabled = AWAY, false
end
jail.rig, jail.game = nil, {}
end
end
local function jailRig(shot)
local rig, p = workspace:FindFirstChild("JailRig"), shot.prison
if rig == jail.rig then
return
end
jail.rig, jail.game = rig, {}
local count = {}
local function off(o, key, value)
table.insert(jail.game, { o, key, value })
end
for _, o in rig and rig:GetChildren() or {} do
local name = o.Name
count[name] = (count[name] or 0) + 1
local lamp = p.lamp and count[name] == p.lamp.i
if name == "CableHandle" and p.cable or lamp and (name == "LampHead" or name == "LampGlass") then
off(o, "LocalTransparencyModifier", 1)
elseif name == "CellDoor" and p.door and (jail.F:PointToObjectSpace(o.Position) - jail.JD.Cells[p.door.cell].door).Magnitude < 7 then
off(o, "LocalTransparencyModifier", 1)
elseif name == "LampCircle" and lamp then
if not jail.disc then
jail.disc = o:Clone()
jail.disc.Parent = stage
end
for _, d in o:GetDescendants() do
if d:IsA("Light") or d:IsA("SurfaceGui") then
off(d, "Enabled", false)
end
end
end
end
local base = p.lamp and rig and rig:FindFirstChild("Base")
local head = base and jail.JD.Lamps[p.lamp.i].Head
for _, b in base and base:GetChildren() or {} do
if b:IsA("Beam") and b.Attachment0 and (b.Attachment0.Position - head).Magnitude < 0.5 then
off(b, "Enabled", false)
if not jail.ray and jail.disc then
local own = kitPiece(rig, "Base")
own.part:ClearAllChildren()
own.part.CFrame = jail.F
local top, foot = Instance.new("Attachment"), Instance.new("Attachment")
top.CFrame, top.Parent, foot.Parent = CF(head), own.part, own.part
jail.foot, jail.ray = foot, b:Clone()
jail.ray.Attachment0, jail.ray.Attachment1 = top, foot
jail.ray.Parent = own.part
end
end
end
if rig and p.lamp and not jail.ray then
say("shot " .. shot.n .. ": the search lamp's beam was not found in JailRig", true)
end
end
local function drawJail(shot, t)
local p = shot.prison
if not p or not jail then
return
end
local JD = jail.JD
jailRig(shot)
for _, g in jail.game do
hold(g[1], g[2], g[3])
end
if p.door then
hang(jail.door, CF(JD.Cells[p.door.cell].door + JD.DoorWay * (JD.DoorSlide * at(p.door.keys, t))))
end
if p.lamp then
local L = JD.Lamps[p.lamp.i]
local spot = L.at(p.lamp.from + t - shot.from) + V3(0, L.floor, 0)
local head = CFrame.lookAt(L.Head, spot)
hang(jail.head, head)
hang(jail.glass, head)
if jail.ray then
jail.disc.CFrame, jail.foot.CFrame, jail.ray.Enabled = jail.F * CF(spot + V3(0, 0.13, 0)), CF(spot + V3(0, 0.3, 0)), true
for _, d in jail.disc:GetDescendants() do
if d:IsA("Light") or d:IsA("SurfaceGui") then
d.Enabled = true
end
end
end
end
end
local function jailMissing(shot)
local p = shot.prison
if not p or not jail then
return nil
end
local map = workspace:FindFirstChild("Yangon") or workspace:FindFirstChild("Yangon1to1")
local home = map and map:FindFirstChild(jail.JD.Model)
for _, name in p.rooms do
local room = home and home:FindFirstChild(name)
if not room or #room:GetChildren() < (room:GetAttribute("Pieces") or 1) then
return "the prison's " .. name
end
for _, d in p.lights and room:GetDescendants() or {} do
if d:IsA("Light") and not d.Enabled then
return "the light of " .. d.Parent.Name
end
end
end
return if workspace:FindFirstChild("JailRig") then nil else "the prison's gates and lamps (JailRig)"
end
local BAR, WALL = V3(0, -2.6, 0), -429
local function ride(p, o, t)
local JD, F, s = jail.JD, jail.F, t - p.start
local h, C = JD.cableAt(s), JD.Cable
local along = (C.To - C.From).Unit
local grip = CFrame.lookAt(h, h + along)
hang(jail.handle, grip)
local tuck, P = smooth(1 - abs(h.X - WALL) / 13), {}
for ch, v in DATA.rest do
P[ch] = v
end
local hip = 14 + math.sin(s * 5) * 5 + 76 * tuck
P.shL, P.shR, P.sabL, P.sabR, P.elL, P.elR = 172, 172, -16, -16, 0, 0
P.hipL, P.hipR, P.kneeL, P.kneeR = hip, hip, 18 + 82 * tuck, 18 + 82 * tuck
P.nkPitch = -14
local X = jointsOf(P)
local all = piecesOf(o, X)
local lean = clamp((JD.cableAt(s + 0.1) - h * 2 + JD.cableAt(s - 0.1)):Dot(along) * 40, -16, 16)
local turn = (F * CFrame.lookAt(h, h + V3(along.X, 0, along.Z)) * ANG(-rad(lean), 0, 0)).Rotation
o.root.CFrame = turn + (F * (grip * BAR) - turn * ((all.LeftHand.Position + all.RightHand.Position) / 2))
return X
end
local function cast(shot)
if shot.prison then
jailCast()
end
for _, c in shot.cars do
if cars[c.who] == nil then
cars[c.who] = newCar(c.who) or false
end
local car = cars[c.who]
if car and c.driver and car.driver == nil then
car.driver = newDriver(if c.who == "hero" then "player" elseif c.who == "taxi" then "friend" else "police", car) or false
end
end
for _, p in shot.props do
if props[p.who] == nil then
props[p.who] = newProp(p) or false
end
end
for _, p in shot.people do
if people[p.who] == nil then
people[p.who] = newPerson(p.who) or false
end
if people[p.who] and p.bag and not people[p.who].bag then
giveBag(people[p.who])
end
end
end
local function drawCar(c, t, moving)
local car = cars[c.who]
if not car then
return
end
local cf, v, a, turn = bodyOf(c, t, car.h)
car.cf = cf
car.root.CFrame = cf
car.root.AssemblyLinearVelocity = cf.LookVector * (if moving then v * (if S.mode == "play" then FILM.speed else 1) else 0)
local m = car.model
local steer = 0
if c.steer then
local keys = DATA.anims[c.steer].steer
steer = at(keys, t - S.shot.from, true)
else
steer = -8.6 * turn / math.max(v, 8) * (1 + v / 90) / rad(28)
if c.drift then
steer += at(c.drift, t, true) / 28 * 1.3
end
end
steer = clamp(steer, -1, 1)
attr(m, "Steer", math.round(steer * 100) / 100)
attr(m, "Lights", c.beam == "low" or c.beam == "high")
attr(m, "Beam", c.beam or "off")
attr(m, "Brake", a < -10 or (c.stop ~= nil and v < 1))
attr(m, "Siren", c.siren == true)
attr(m, "Smoke", if c.smoke and moving and at(c.smoke, t) > 0.05 then 1 else 0)
attr(m, "EngOn", c.eng ~= nil and t >= (c.off or 0))
if c.eng then
local gear = c.eng[1][4]
for _, k in c.eng do
gear = if t >= k[1] then k[4] else gear
end
attr(m, "EngRpm", math.round(at(c.eng, t, false, 2) * 50) / 50)
attr(m, "EngThr", math.round(at(c.eng, t, false, 3) * 10) / 10)
attr(m, "EngGear", gear)
end
local rot = -steer * 0.9
for _, w in car.wheel do
w.w.C0 = m:GetAttribute("SteerMount") * ANG(0, 0, rot) * w.off
end
if car.driver then
local d = c.driver
putDriver(car.driver, car, rot, not (d == true or (d and t >= d[1] and t < d[2])))
end
end
local function drawDoors(c, t)
local car = cars[c.who]
if not car then
return
end
for side, motor in car.doors do
local keys = c.doors and c.doors[side]
local k, want = 0, 0
for i, key in keys or {} do
want = key[2]
if i == 1 then
k = want
elseif t >= key[1] then
k = clamp(k + (if want > k then 1 else -1) * (t - key[1]) / 0.7, 0, 1)
else
want = keys[i - 1][2]
break
end
end
attr(car.model, "DoorOpen" .. side, want == 1)
motor.Transform = ANG(rad((motor:GetAttribute("Open") or 70) * smooth(k)), 0, 0)
end
end
local function drawProp(p, t)
local o = props[p.who]
if not o then
return
end
p.half = o.model:GetAttribute("Length") and o.model:GetAttribute("Length") * 0.3 or HALF
local _, a, turn = motionOf(p, t)
local v = (p.way.run(t + 0.05) - p.way.run(t - 0.05)) / 0.1
o.root.CFrame = groundOf(p, t) * CF(0, o.h / 2, 0)
if o.tilt then
o.tilt.Transform = ANG(clamp(a / G * 0.03, -0.03, 0.03), 0, clamp(-v * turn / G * 0.03, -0.04, 0.04))
end
for _, w in o.wheels do
w.Transform = ANG(-p.way.run(t) / o.r, 0, 0)
end
end
local function drawPerson(p, t)
local o = people[p.who]
if not o then
return
end
if p.act == "cable" then
if not jail then
o.root.CFrame = AWAY
return
end
local X = ride(p, o, t)
for j, m in o.m do
m.Transform = X[j]
end
return
end
local ground, P
if p.act == "breakout" then
ground, P = breakout(p, o, t)
elseif p.act == "getaway" then
if t >= p.swap then
o.root.CFrame = AWAY
return
end
if not cars.hero then
return
end
p.car = S.shot.cars[1]
ground, P = getaway(p, o, t, cars.hero)
else
local here = p.way.at(0)
ground, P = CFrame.lookAt(here, here + V3(p.face[1], 0, p.face[2])), poseOf(DATA.anims[p.act], t - p.at)
P.ankleL, P.ankleR = P.kneeL - P.hipL - P.pelPitch, P.kneeR - P.hipR - P.pelPitch
end
local size = 1 - 0.2 * (P.sitK or 0)
if abs(o.size - size) > 0.001 then
o.size = size
o.rig:ScaleTo(size)
end
local X = posed(o, P)
o.root.CFrame = ground * CF(0, o.stand, 0)
for j, m in o.m do
m.Transform = X[j]
end
if o.bag then
o.bag.Transparency = if p.act == "getaway" then 0 else 1
local hand = o.root.CFrame * piecesOf(o, X).RightHand
local f = ground.LookVector
local top = hand * V3(0, -0.15, 0)
local want = CFrame.lookAt(top, top + f) * ANG(rad(P.shR - 14) * 0.4, o.bagTurn, 0) * CF(0, -o.bag.Size.Y / 2, 0)
o.bagWeld.C0 = hand:Inverse() * want
end
end
local crate = nil
local LIGHT = { "Brightness", "Ambient", "OutdoorAmbient", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation" }
local AIR = { "Density", "Haze", "Glare" }
local function crateStop()
if crate then
local c = crate
crate = nil
try("closing the crate", c.win.close)
end
end
local function crateStart(shot)
crateStop()
local K, Open = module("MarketKit"), module("CrateOpening")
if not K or not Open then
return false
end
if K.calm() then
say("shot 4: low-end mode or Reduced Motion is on, then the scene has no doors", true)
end
try("loading the container", Open.preload)
local win = try("the crate's window", K.window, { name = "FilmCrate", title = "", accent = "orange", icon = "crate", foot = {} })
if not win then
return false
end
crate = { win = win }
try("the crate", Open.play, win, shot.crate, { { id = shot.car, r = shot.rarity, new = true, back = 0, waits = false } }, function()
if crate and abs(S.t - shot.reveal) > 0.05 then
say(string.format("shot 4: the flash came at %.2f, not %.2f (the car was still loading): play it once more", S.t, shot.reveal))
end
end, function() end)
return true
end
local function crateTick(shot, dt)
local c = crate
if not c or c.froze then
return
end
local layer, light = c.win.gui:FindFirstChild("Opening"), gui:FindFirstChild("CrateLight")
local page = layer and layer:FindFirstChild("Page")
if page then
page.Visible = false
end
for _, o in c.win.gui:GetDescendants() do
if o.Name == "Backdrop" and o:IsA("GuiObject") then
o.Visible = false
end
end
local foot, dark = light and light:FindFirstChild("Foot"), light and light:FindFirstChild("Cover")
if foot then
foot.Visible = false
end
if not c.t and dark and not dark.Visible then
c.t = 0
end
if c.t then
c.t += math.min(dt, 0.1)
S.t = shot.start + c.t
end
S.cam, S.fov, S.look = camera.CFrame, camera.FieldOfView, camera.CFrame.Position + camera.CFrame.LookVector * 10
end
local function crateFreeze()
local c = crate
if c then
pcall(RunService.UnbindFromRenderStep, RunService, "CrateOpening")
c.froze, c.light, c.air = true, {}, {}
for _, k in LIGHT do
c.light[k] = Lighting[k]
end
c.sky = Lighting:FindFirstChildOfClass("Atmosphere")
for _, k in c.sky and AIR or {} do
c.air[k] = c.sky[k]
end
end
end
local hand = nil
local function handStop()
if hand then
hand = nil
try("closing the hand game", module("HandGames").stop)
ProximityPromptService.Enabled = false
end
end
local function handStart(shot)
handStop()
local kit = ReplicatedStorage:FindFirstChild("HandKit")
local HG = kit and module("HandGames")
local UI = HG and module("UI")
local atm = find(workspace:FindFirstChild("StreetAtms", true), shot.atm)
local box = atm and find(atm, "Box")
if not UI or not box then
say("shot 6: the 3D hand game is not in this version: the spare camera films the ATM without hands", true)
return
end
UI.screen = function()
return quiet
end
local notes, take = {}, {}
local function note(t, vx, vy, red)
table.insert(notes, { t = t, vx = vx, vy = vy, life = 3, red = red })
end
for i, t in shot.catch do
local when = t - shot.from + shot.lead
note(when - 0.42, (if i % 2 == 0 then -1 else 1) * 0.2, 1.2)
take[i] = { i = #notes, t = when }
note(when - 0.2, (if i % 2 == 0 then 1 else -1) * 0.14, 1.12)
note(when + 0.02, (if i % 2 == 0 then -1 else 1) * 0.27, 1.28, i == 2 or nil)
end
HG.start({ kind = "lock", what = "atm", game = "catch", n = 1, k = 1, p = { notes = notes, ends = 99 }, t0 = workspace:GetServerTimeNow(), at = box.Position, part = box, dir = atm:GetPivot().LookVector }, {
InvokeServer = function()
return nil
end,
})
local g = HG.open()
if not g then
say("shot 6: the hand game did not open: the spare camera films", true)
return
end
hand = { HG = HG, g = g, take = take }
end
local function handTick(shot)
if not hand then
return false
end
local g = hand.HG.open()
if g ~= hand.g then
say("shot 6: the hand game closed itself", true)
hand = nil
return false
end
local t = S.t - shot.from + shot.lead
g.t0 = workspace:GetServerTimeNow() - t
for _, c in hand.take do
if not c.done and t >= c.t and (g.game.notes or {})[c.i] then
c.done = true
try("catching a note", g.game.take, g, c.i)
end
end
S.cam, S.fov, S.look = camera.CFrame, camera.FieldOfView, camera.CFrame.Position + camera.CFrame.LookVector * 5
return true
end
local city = { hid = {}, seen = {} }
local function near(points, p)
local best = math.huge
for _, q in points do
best = math.min(best, (q - p).Magnitude)
end
return best
end
local function hideCity(m)
if not city.hid[m] then
city.hid[m] = true
veil(m, 1)
end
end
local function cityBack()
for m in city.hid do
if m.Parent then
veil(m, 0)
end
end
city = { hid = {}, seen = {}, next = 0 }
end
local function cityEnter(shot)
cityBack()
player:SetAttribute("TrafficOff", if shot.traffic == "off" or shot.kind then true else nil)
local way, still, close = {}, {}, {}
for i = 0, 8 do
local t = shot.from + (shot.to - shot.from) * i / 8
if shot.cam then
table.insert(way, shot.camPos(t))
table.insert(close, shot.camPos(t))
end
for _, c in shot.cars do
table.insert(way, c.way.at(c.way.run(t)))
end
for _, p in shot.people do
table.insert(close, p.way.at(p.way.run(t)))
end
end
for _, c in shot.cars do
if c.way.long == 0 or c.stop then
table.insert(still, c.way.at(c.way.long))
end
end
city.way = if shot.traffic == "far" then way else nil
local life = workspace:FindFirstChild("YangonStreetLife")
for name, r in { ParkedCars = 0, People = 6 } do
local list = life and life:FindFirstChild(name)
for _, m in if list then list:GetChildren() else {} do
local at0 = m:IsA("Model") and m:GetPivot().Position
if at0 and ((r > 0 and near(close, at0) < r) or near(still, at0) < 15) then
hideCity(m)
end
end
end
end
local function cityTick()
if not city.way or os.clock() < (city.next or 0) then
return
end
city.next = os.clock() + 0.1
local folder = workspace:FindFirstChild("Traffic")
for _, m in if folder then folder:GetChildren() else {} do
if m:IsA("Model") and not city.hid[m] then
local d = near(city.way, m:GetPivot().Position)
if d < (if city.seen[m] and S.mode == "play" then 45 else 300) then
hideCity(m)
end
city.seen[m] = true
end
end
end
local function enter(shot)
S.shot = shot
local on = {}
for _, list in { shot.cars, shot.props, shot.people } do
for _, c in list do
on[c.who] = true
end
end
for who, c in cars do
if c and not on[who] then
c.cf = AWAY
c.root.CFrame, c.root.AssemblyLinearVelocity = AWAY, Vector3.zero
attr(c.model, "EngOn", false)
attr(c.model, "Siren", false)
attr(c.model, "Beam", "off")
if c.driver then
c.driver.DB.place(c.driver.body, AWAY, true)
end
end
end
for who, o in props do
if o and not on[who] then
o.root.CFrame = AWAY
end
end
for who, o in people do
if o and not on[who] then
o.root.CFrame = AWAY
end
end
jailAway()
if shot.kind ~= "crate" then
crateStop()
elseif S.expoOurs then
Lighting.ExposureCompensation, S.expoOurs = S.expo, nil
end
if shot.kind ~= "atm" then
handStop()
end
if shot.kind ~= "logo" then
cityEnter(shot)
end
logo.Visible = shot.kind == "logo"
end
local function draw(moving)
local shot, t = S.shot, S.t
for _, c in shot.cars do
drawCar(c, t, moving)
end
for _, p in shot.props do
drawProp(p, t)
end
drawJail(shot, t)
if shot.kind == "logo" then
local k = shot.scale
local u = clamp((t - k[1][1]) / (k[2][1] - k[1][1]), 0, 1)
logo.Scale.Scale = if u < 1 then k[1][2] + (k[2][2] - k[1][2]) * (1 - (1 - u) * (1 - u)) else at(k, t)
elseif shot.kind ~= "crate" and not (shot.kind == "atm" and handTick(shot)) then
S.cam, S.fov, S.look = cameraOf(shot, t, cars.hero or { model = workspace, cf = AWAY })
end
end
local function aim()
if S.shot.kind ~= "logo" then
camera.CameraType = Enum.CameraType.Scriptable
camera.FieldOfView = S.fov
camera.CFrame = S.cam
camera.Focus = CF(S.look)
end
end
local lamp, glared = nil, {}
local function lightUp(shot)
lowLight(shot.low and 0.11 or nil)
if not lamp then
local p = Instance.new("Part")
p.Name, p.Size, p.Transparency, p.Anchored = "FilmLamp", V3(0.2, 0.2, 0.2), 1, true
p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
lamp = Instance.new("SpotLight")
lamp.Face, lamp.Shadows, lamp.Enabled = Enum.NormalId.Front, false, false
lamp.Parent, p.Parent = p, stage
end
local l = shot.lamp
lamp.Enabled = l ~= nil
if l then
lamp.Brightness, lamp.Range, lamp.Angle, lamp.Color = l.bright, l.range, l.angle, Color3.fromRGB(table.unpack(l.color))
lamp.Parent.CFrame = CFrame.lookAt((S.cam * CF(l.at[1], l.at[2], l.at[3])).Position, S.look)
end
if shot.kind ~= "crate" then
if not S.expoOurs or abs(Lighting.ExposureCompensation - S.expoOurs) > 0.001 then
S.expo = Lighting.ExposureCompensation
end
S.expoOurs = S.expo + (shot.expo or 0)
Lighting.ExposureCompensation = S.expoOurs
end
if cars.hero and (shot.glare or next(glared)) then
for _, d in cars.hero.model:GetDescendants() do
if d:IsA("Light") then
local g = glared[d]
if not g or abs(d.Brightness - g.ours) > 0.001 then
g = { base = d.Brightness }
glared[d] = g
end
g.ours = g.base * (shot.glare or 1)
d.Brightness = g.ours
end
end
end
end
local function dark(on)
cover.Visible = on or (S.shot ~= nil and S.shot.kind == "logo")
end
local function direct(a, b)
return b.kind == "logo" or (b.kind == nil and a.kind ~= "crate" and a.place == b.place and a.hour == b.hour)
end
local function step(dt)
if S.mode == "off" or not S.shot then
return
end
S.dt = dt
S.self()
S.off()
if S.mode == "play" and not crate then
S.t += dt * FILM.speed
end
if crate and S.shot.kind == "crate" then
crateTick(S.shot, dt)
if crate.froze then
for k, v in crate.light do
Lighting[k] = v
end
for k, v in crate.air do
crate.sky[k] = v
end
end
end
if S.mode == "play" and S.until_ and S.t >= S.until_ then
S.t, S.mode = S.until_, "still"
crateFreeze()
elseif S.mode == "play" and S.t >= S.shot.to then
local nextOne = S.list and S.list[S.i + 1]
if nextOne and direct(S.shot, nextOne) then
S.i += 1
enter(nextOne)
dark(false)
else
S.t, S.mode = S.shot.to, "end"
dark(true)
end
end
cityTick()
draw(S.mode ~= "load")
aim()
lightUp(S.shot)
end
local function guard(f)
return function(...)
local ok, err = pcall(f, ...)
if not ok then
say("a frame failed: " .. tostring(err), true)
end
end
end
local function server(what, list, most)
local remote = ReplicatedStorage:FindFirstChild("FilmStage")
if not remote then
say("no FilmStage on the server: the city may be missing where the player is not", true)
return
end
local back = false
task.spawn(function()
try("the server's '" .. what .. "'", remote.InvokeServer, remote, what, list)
back = true
end)
local stop = os.clock() + most
while not back and os.clock() < stop do
task.wait(0.05)
end
if not back then
say("the server did not answer '" .. what .. "' in " .. most .. " s, going on", true)
end
end
local function interest(shot, t)
local c = shot.cars[1]
return if c then c.way.at(c.way.run(t)) else (if shot.cam then shot.camLook(t) else shot.place and V3(table.unpack(DATA.places[shot.place])) or AWAY.Position)
end
local function subject(shot, t)
local p = shot.prison and shot.people[1]
if not p then
return interest(shot, t)
elseif p.act == "cable" then
return if jail then jail.F * (jail.JD.cableAt(t - p.start) - V3(0, 6, 0)) else p.way.at(0)
end
return p.way.at(clamp(p.way.run(t), 0, p.way.long))
end
local function settle(shot, t, most, least)
S.t = t
local began, same, last, parts, tiles, open, gone = os.clock(), 0, -1, 0, 0, 0, nil
repeat
task.wait(0.2)
parts, tiles, open = #workspace:GetPartBoundsInRadius(interest(shot, t), 250), 0, 0
local kit = workspace:FindFirstChild("YgnKitNear")
for _, f in if kit then kit:GetChildren() else {} do
tiles += 1
open += if f:GetAttribute("Built") then 0 else 1
end
gone = jailMissing(shot)
same = if parts + tiles * 1e5 == last and open == 0 and not gone then same + 1 else 0
last = parts + tiles * 1e5
until (same >= 4 and os.clock() - began >= least) or os.clock() - began > most
say(string.format("shot %d at %.2f: %d parts within 250 studs, %d of %d kit tiles built, %.1f s%s", shot.n, t, parts, tiles - open, tiles, os.clock() - began, if same < 4 then " (STILL LOADING" .. (if gone then ", NOT THERE: " .. gone else "") .. ")" elseif parts < 20 then " (EMPTY? look before you film)" else ""))
end
local function snap(shot)
if shot.snapped or shot.kind then
return
end
shot.snapped = true
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local skip = { stage, player.Character }
for _, name in { "PlayerCars", "Traffic", "YangonStreetLife", "Pedestrians" } do
local o = workspace:FindFirstChild(name)
if o then
table.insert(skip, o)
end
end
rp.FilterDescendantsInstances = skip
local worst, none = 0, 0
for _, list in { shot.cars, shot.props, shot.people } do
for _, c in list do
if c.act == "cable" then
continue
end
local off, sorted = {}, {}
for i, k in c.path do
local hit = workspace:Raycast(V3(k[2], k[3] + 4, k[4]), V3(0, -9, 0), rp)
if hit then
off[i] = hit.Position.Y - k[3]
table.insert(sorted, off[i])
else
none += 1
end
end
if #sorted > 0 then
table.sort(sorted)
local mid = sorted[(#sorted + 1) // 2]
for i, k in c.path do
local d = off[i] or mid
d = if abs(d - mid) > 0.6 then mid else d
worst = if abs(d) > abs(worst) then d else worst
k[3] += d
end
c.way = wayOf(c.path, c.stop)
end
end
end
if worst ~= 0 or none > 0 then
say(string.format("shot %d: moved to the real road, at most %.2f studs%s", shot.n, worst, if none > 0 then ", NO GROUND under " .. none .. " points" else ""))
end
local seen = {}
for i = 0, 8 do
local t = shot.from + (shot.to - shot.from) * i / 8
if shot.cam and (shot.cars[1] or shot.prison) and shot.n ~= 9 then
local from, to = shot.camPos(t), subject(shot, t) + V3(0, 2, 0)
local hit = workspace:Raycast(from, (to - from) * 0.9, rp)
if hit and not seen[hit.Instance] then
seen[hit.Instance] = true
say(string.format("shot %d at %.2f: %s stands between the camera and what it films", shot.n, t, hit.Instance.Name))
end
end
end
end
local job = 0
local function new(class, props0)
local o = Instance.new(class)
for k, v in props0 do
if k ~= "Parent" then
o[k] = v
end
end
o.Parent = props0.Parent
return o
end
local function begin()
if S.mode ~= "off" then
return true
end
if not (player.Character and player.Character:FindFirstChild("HumanoidRootPart")) then
say("get out of the car (or press DRIVE and get out) first: the film needs you on foot")
return false
end
camera = workspace.CurrentCamera
for _, k in { "CameraType", "CFrame", "Focus", "FieldOfView", "CameraSubject" } do
local was = camera[k]
later(function()
camera[k] = was
end)
end
stage = new("Folder", { Name = "FilmStage", Parent = workspace })
black = new("ScreenGui", { Name = "FilmBlack", DisplayOrder = 1000, IgnoreGuiInset = true, ResetOnSpawn = false, Parent = gui })
cover = new("Frame", { Name = "Black", BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = black })
for _, s in DATA.shots do
if s.kind == "logo" then
logo = new("ImageLabel", { Name = "Logo", BackgroundTransparency = 1, Image = s.image, ScaleType = Enum.ScaleType.Fit, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(s.wide, s.wide), Visible = false, Parent = cover })
new("UIScale", { Name = "Scale", Parent = logo })
end
end
quiet = new("ScreenGui", { Name = "FilmQuiet", Enabled = false, ResetOnSpawn = false, Parent = gui })
for _, name in { "PreviewHour", "PreviewRain" } do
putAttr(workspace, name, workspace:GetAttribute(name))
end
putAttr(player, "TrafficOff", player:GetAttribute("TrafficOff"))
hideWords()
hideSelf()
S.mode = "load"
RunService:BindToRenderStep("Film", Enum.RenderPriority.Last.Value + 10, guard(step))
local conns = {
RunService.PreRender:Connect(guard(function()
if S.shot and S.mode ~= "off" then
aim()
for _, c in S.shot.cars do
drawDoors(c, S.t)
end
end
end)),
RunService.PreSimulation:Connect(guard(function()
if S.shot and S.mode ~= "off" then
for _, p in S.shot.people do
drawPerson(p, S.t + (if S.mode == "play" then S.dt * FILM.speed else 0))
end
end
end)),
}
later(function()
RunService:UnbindFromRenderStep("Film")
for _, c in conns do
c:Disconnect()
end
end)
return true
end
local function prepare(shot, t, after)
S.mode = "load"
S.until_ = nil
dark(true)
if shot.kind == "logo" then
enter(shot)
S.t = t
return
end
local chain = { shot }
while S.list and S.list[S.i + #chain] and direct(chain[#chain], S.list[S.i + #chain]) do
table.insert(chain, S.list[S.i + #chain])
end
for _, s in chain do
cast(s)
end
S.t = t
enter(shot)
dark(true)
local changed = false
if shot.hour then
changed = workspace:GetAttribute("PreviewHour") ~= shot.hour
workspace:SetAttribute("PreviewHour", shot.hour)
end
workspace:SetAttribute("PreviewRain", false)
if shot.kind == "crate" then
if not crateStart(shot) then
return
end
local stop = os.clock() + 20
while (not crate or not crate.t or crate.t < t - shot.start) and os.clock() < stop do
RunService.Heartbeat:Wait()
if crate and crate.t and crate.t >= shot.from - shot.start then
break
end
end
return
end
local list = { V3(table.unpack(DATA.places[shot.place])) }
for _, s in after or {} do
local p = s.place and V3(table.unpack(DATA.places[s.place]))
if p and not table.find(list, p) then
table.insert(list, p)
end
end
server("go", list, 15)
for i = #chain, 1, -1 do
local s = chain[i]
if s.kind ~= "logo" then
enter(s)
settle(s, s.to, 15, 0.8)
snap(s)
end
end
settle(shot, t, 15, if shot.traffic == "on" then 8 elseif changed then 2 else 0.8)
if shot.kind == "atm" then
handStart(shot)
task.wait(0.6)
end
end
local function order()
job += 1
return job
end
local function check(n)
local shot = shots[n]
assert(shot, "there are shots 1 to " .. #shots)
return shot
end
function FILM.still(n, t)
local shot = check(n)
local mine = order()
if not begin() then
return "not on foot"
end
S.list = nil
t = clamp(t or shot.from, shot.from, shot.to - 0.001)
prepare(shot, if shot.kind then shot.from else t)
if mine ~= job then
return "another order came"
end
if shot.kind == "crate" or shot.kind == "atm" then
S.until_, S.mode = t, "play"
local stop = os.clock() + 15
while S.mode == "play" and os.clock() < stop do
RunService.Heartbeat:Wait()
end
else
S.t, S.mode = t, "still"
end
dark(false)
task.wait(0.3)
say(string.format("still %d at %.3f is ready", n, S.t))
return FILM.log()
end
function FILM.shot(n, wait)
local shot = check(n)
local mine = order()
task.spawn(function()
if not begin() then
return
end
S.list = nil
prepare(shot, shot.from)
if mine ~= job then
return
end
if not crate then
task.wait(wait or 1)
end
dark(false)
S.mode = "play"
say(string.format("shot %d plays", n))
while mine == job and S.mode == "play" do
RunService.Heartbeat:Wait()
end
if mine == job then
say(string.format("shot %d is over (black)", n))
end
end)
return "shot " .. n .. " gets ready, _G.FILM.log() tells when"
end
function FILM.all(wait)
local mine = order()
task.spawn(function()
if not begin() then
return
end
S.list, S.i = shots, 1
local first = true
while mine == job and S.i <= #shots do
local shot, began = shots[S.i], os.clock()
prepare(shot, shot.from, shots)
if mine ~= job then
return
end
if first then
task.wait(wait or 1)
first = false
else
say(string.format("black for %.1f s before shot %d (cut it out)", os.clock() - began, shot.n))
end
dark(false)
S.mode = "play"
while mine == job and S.mode == "play" do
RunService.Heartbeat:Wait()
end
S.i += 1
end
if mine == job then
say("the film is over (black). _G.FILM.stop() gives everything back")
end
end)
return "the film gets ready, _G.FILM.log() tells how far it is"
end
function FILM.stop()
order()
if S.mode == "off" then
return "nothing to give back"
end
S.mode = "off"
try("the crate", crateStop)
try("the hand game", handStop)
try("the traffic", cityBack)
try("the prison", jailAway)
for _, c in cars do
if c then
c.root.CFrame, c.root.AssemblyLinearVelocity = AWAY, Vector3.zero
for _, k in { "EngOn", "Siren", "Lights" } do
attr(c.model, k, false)
end
attr(c.model, "Beam", "off")
attr(c.model, "Smoke", 0)
c.driver = nil
end
end
if S.expoOurs then
Lighting.ExposureCompensation, S.expoOurs = S.expo, nil
end
lamp = nil
table.clear(glared)
while #undo > 0 do
try("giving back", table.remove(undo))
end
for _, o in { stage, black, quiet } do
o:Destroy()
end
table.clear(cars)
table.clear(props)
table.clear(people)
jail = nil
S.shot, S.list, S.until_ = nil, nil, nil
task.spawn(server, "back", nil, 5)
return "everything is back"
end
function FILM.done()
FILM.stop()
server("clean", nil, 5)
_G.FILM = nil
return "everything is back and the stage is gone"
end
FILM.inside = { S = S, cameraOf = cameraOf, bodyOf = bodyOf, shots = shots, cars = cars, props = props, people = people, groundOf = groundOf, piecesOf = piecesOf, posed = posed, poseOf = poseOf, getaway = getaway, subject = subject, anims = DATA.anims }
_G.FILM = FILM
return "film player ready: " .. #shots .. " shots. First _G.FILM.still(5, 10.5)"
