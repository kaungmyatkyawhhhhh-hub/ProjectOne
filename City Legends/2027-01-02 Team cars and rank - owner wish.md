# Team cars and the rank on screen (owner, 2 Jan 2027)

Owner's words: "as a firefighter, i cannot see my rank. also in the cars tab, there will be a team cars tab too. and u can choose ur cars from ur team , for example. police can have police toyota mark 2 car, police toyota crown, police toyota hilux. and they can have a button inside the interior that can open up the emergency lights."

Wanted:
1. The rank of your department is on the screen while you work.
2. Cars menu: a tab "Team Cars", you choose among the cars of your own team.
3. Police: a Mark 2, a Crown and a Hilux (made-up names, no real badges, no real force's emblem).
4. A button inside the car (on the dash) that turns the emergency lights on.

Later the same day, owner: "also as an cafe worker, i cannot always see my rank". So: every job, always, on foot and in a car (client/RankStrip).

## Built and seen in a Play (2 Jan 2027, evening)
- **Rank** (`client/RankStrip`): under the level, all the time, for all 13 jobs, on foot, in the car and at the cafe counter. First try was too small for a phone (11.5), now 16. Seen for fire, police and cafe.
- **Team Cars tab** in the Cars page: your department, your rank, its vehicles as big cards, each with DRIVE or the rank it needs. Seen for fire (rescue pick-up, engine, ladder truck).
- **Emergency lights**: a red switch on the dash of the patrol car and the three fire vehicles. Tap it in the driver's view, key U, or the small siren button right of the three dots on a phone. Lights only: the siren sound still comes with a call or a chase.
- How a thing is laid on a dash exactly: `EditableMesh:RaycastLocal` from the driver's eye, three rays give the point and its slope (numbers in `EmergencySwitch.SPOTS`). Lesson: a part put into a car must go into `Skin`, CarSkin makes every other new part invisible.
- The "one moment" line goes after 4 seconds (the server said it again and again).
- Police cars (our own Hilux-like pick-up, Mark 2-like and Crown-like): being built, `build/swarm37/policecars`.
