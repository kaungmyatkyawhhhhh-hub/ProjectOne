# Visual hierarchy (owner, 2 Jan 2027)
Owner: "try to have the perfect and best visual hiearchy"
Reading: on every screen the eye must find the most important thing first, then the second; everything else stays quiet.

## Method: the squint test
`python build/hier/squint.py out.jpg pictures…` puts each screen beside a blurred copy and numbers the four strongest spots. Number 1 must be what the player should do next. Pictures of every screen without Studio: `python -X utf8 tools/ui_pack/preview.py <folder> <name> phone en` (repaired today: it reaches shop, settings, market again; the map is a window of its own).

## Found and changed (2 Jan)
| Screen | Loudest before | Loudest now |
|---|---|---|
| Every window | the red X | the green button; the X is a dark tile (`ui_x_quiet.png` = 119633729242052) |
| Driving, on foot | LAUNCH and the tiles | the task line (bigger, white, on a dark strip), the speed (bigger), the road |
| At speed | everything equal | the four tiles and the small row step back to half, they come back when you stop (`PackKit.quiet`) |
| Jobs, in a job | GET and QUIT the same | GET is green and wide, QUIT is small, always |
| Houses | red FOR SALE board | SEE THE HOUSES |
| Shop, CARS tab | nothing | the car's green price |
| Chase | small words | words on the catch bar half as big again |

Seen in a Play on the phone view (Burmese): parked, 47 mph, jobs, shop. Not yet: PC view, chase, a real phone.

## Rule from now on
One green button per screen. Closing, leaving and odds are dark. Red only for small tags and badges. New screen = squint test first.
