"""The big prison (27 Dec 2026): the ONE plan. 3D builders import it, shared/PrisonData.lua repeats it, plan_picture draws it.
Frame = the police station's own frame (JailData.Frame): X along the road (+X = LEFT seen from the road), Y 0 = forecourt (world 35.9),
Z into the plot (the road is at -Z). Studs. 3 studs = 1 m, a player is 5 high, walks 16 a second. Box = (x0, x1, z0, z1)."""
PLOT = (-430., -100., 100., 322.)              # outside faces of the outer wall
WALL_H, WALL_T, WIRE_H = 24., 1.6, 27.         # nobody climbs it: clear wall above it up to 60
FLOOR = .4                                     # floors inside; yards are Y 0
GATE = dict(x=(-133., -111.), y=13., house=(-147., -100., 92., 112.), h=31., outer_z=93., inner_z=111.)   # gatehouse with the drive through it
TOWERS = [(-419., 111.), (-419., 311.), (-111., 311.)]   # middles, 11 x 11, floor of the cabin 34, roof 46
LOADING = (-182., -101.6, 112., 230.)          # asphalt yard behind the gatehouse (police and supply)
TRUCK = dict(x=-122., yard=168., road=-17.)    # looks at the road, its doors are at the back (+Z)

CELLS = dict(box=(-414., -288., 126., 186.), wall=1.2, floor2=14., slab=1., roof=28.4, top=30.8,
             x=(-405., -301.), pitch=13., depth=13.8,           # 8 cells a side and floor; front row Z 127.2..141, back row Z 171..184.8
             hall=(141., 171.), gallery=5.,                      # galleries Y 14: Z 141..146 and 166..171, bridge X -314..-301 between them
             stair=(-330., -314., 153.5, 158.5),                 # rises towards +X from Y .4 to 14, ends on the bridge
             stair2=(-300.5, -290., 134., 150.),                 # from the bridge level (Y 14, z 150) up to Y 28.4 (z 134), into the roof hut
             hut=(-301., -289.2, 127.2, 140.), hut_door=dict(x=-301., z=(130., 137.)),
             yard_passage=(-405., -392., 171., 186.),            # instead of cell 1 of the back row, ground floor: gate at z 171.6
             canteen_door=dict(x=-288., z=(151., 161.), h=10.))
CABLE = dict(frm=(-409., 40.5, 156.), to=(-488., 15., 156.), hang=5.)   # over the west wall to a pole outside; you hang 5 below it
CANTEEN = dict(box=(-288., -214., 126., 186.), h=15., yard_door=dict(z=186., x=(-256., -246.), h=10.), kitchen_door=dict(x=-214., z=(171., 179.), h=9.5),
               hatch=dict(x=-214., z=(138., 162.), y=(3.6, 8.6)))
KITCHEN = dict(box=(-214., -182., 126., 186.), h=15., out_door=dict(x=-182., z=(150., 158.), h=10.))
POWER = dict(box=(-214., -190., 186., 204.), h=12., door=dict(z=204., x=(-206., -199.), h=9.5), fuse=(-191.4, 4.6, 195.))
YARD = (-428.4, -188., 186., 320.4)            # packed sand and grass, the outer wall is its edge west and north
FENCE = dict(x=-188., z=(186., 320.4), h=14., gate=(209., 217.))        # chain link; its gate opens only in a blackout (police always)
COURT = dict(at=(-300., 238.), r=13.)          # chinlone court (a ring of low bricks, sand)
PITCH = (-410., -330., 212., 262.)             # small football pitch, two goals
TREE = (-262., 280.)                           # one big old rain tree with a round brick bench: shade from the lamp
LINES = (-242., -206., 250., 300.)             # washing lines with longyis: rows you can hide behind
LAUNDRY = dict(box=(-186., -118., 232., 296.), h=15., door=dict(x=-186., z=(258., 266.), h=10.))
GRATE = (-126., .4, 286.)                      # the drain's iron lid in the laundry's far corner, 6 x 6
TUNNEL = dict(z=(281.5, 290.5), x=(-131., -40.), floor=-11., top=-3., gates=(-104., -72.))   # brick storm drain, two water gates on a clock
OUTLET = dict(x=(-40., -6.), z=(279., 293.))   # open concrete channel, ramp from Y -11 up to Y -1.5
LANE = dict(z=(288., 312.), x=(-6., 140.))     # dirt track behind the station to the side road
# your own car waits outside the way you took: (x, y, z, look x, look z)
CARS = dict(cable=(-476., 0., 176., 0., -1.), drain=(24., -1., 300., 1., 0.), gate=(-129.6, 0., 66., 0., -1.), truck=(-129.6, 0., 26., 0., -1.))
