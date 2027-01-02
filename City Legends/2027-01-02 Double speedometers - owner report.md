# Double speedometers

Owner, 2 Jan 2027: "some of the speedometer gauges are still flickering/overlapping. i think there is one original speedometer gauge and then another one that shows up when the car moves, its like one speedometer gauge shows Neutral and then the other one that shows when the car moves is not neutral and same for the speedometer too"

Our dial test only proved that our own dials show the right values; it never looked for a second dial under or over them.

Fixed: some cars kept the dials of the original model under ours; `Driving.detach()` takes them away. `tools/moves/dials_test` now also looks for a second dial.
