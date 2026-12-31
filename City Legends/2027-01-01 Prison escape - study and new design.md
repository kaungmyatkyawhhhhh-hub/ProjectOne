# Prison escape: study and new design (1 Jan 2027)

Owner: "in prison, the truck keeps going outside and going back inside and its annoying, its nothing like jailbreak. the jail escape is nothing like jailbreak." Earlier: "simple is better than complex", robberies "not just holding the proximityprompt and instead its super fun".

**Status:** scripts written and paper-tested. Not yet seen in Studio, not live.

## What the other games do
Only the methods were studied. No map, name, art or item set was taken over.

- **Jailbreak.** Punch the power box until a door opens (the way most new players use), crawl under a gate or through a hole, then climb to the car park, where cars can be stolen. Also sewers, a key card taken from behind a police officer, a blown wall, a friend with a vehicle. Crawling gives the police a moment to catch you. [rolearn.dev](https://rolearn.dev/guides/jailbreak/), [bloxredeemcom](https://bloxredeemcom.pages.dev/guides/jailbreak-beginner-guide)
- **Prison Life.** Guards are players. Small doors, holes in the fence, a guard's key card. The cars outside finish the escape. [bluestacks](https://www.bluestacks.com/blog/game-guides/roblox/roblox-prison-life-beginners-guide-en.html)
- **Ragdoll Prison.** Vent, fence, boat; being caught costs time. [games.gg](https://games.gg/roblox/guides/how-to-escape-ragdoll-prison-on-roblox-routes-money-and-weapons/)
- **Mad City.** Vent, rope, broken toilet to the sewer, key card. Known only from search results: [wiki](https://mad-city.fandom.com/wiki/Prison), [namu.wiki](https://en.namu.wiki/w/Mad%20City:%20Chapter%201)

The Jailbreak wiki and several others refused automated reading, so only their search excerpts were seen. No source gave escape times in seconds: our 20 to 60 s is our own target.

## Why ours did not feel like that
1. Everything ran on a clock: yard gate 7 s, kitchen gates 8 s, water gates 6 s, truck 22 s. You waited, you did not do anything.
2. 0.35 s in a light put you back in the cell. Nine cameras, even in the hall and the canteen.
3. The hands were two small games with their own camera ("PULL ON GREEN").
4. No punching, no crawling.
5. After the escape the screen went black and you sat in your car. You never stood outside.

## The rules now
- **Nothing moves until a player makes it move.** Only the three search lamps and three cameras still move by themselves.
- **Hall, canteen and kitchen are free to walk about in.**
- **Seen = alarm, not the cell.** After 0.9 s in a light (red edges, faster and faster beeps): siren, red lamps, police players are told, and your hands open nothing until you have been out of the light for 6 s. A first visit has no alarm.
- No computer guards. Nobody falls or bleeds. No cash for escaping. Time, bail and saves are as before.

## The four ways
Times: a careful player in the paper test, from the cell door. A sprinter needs 14 to 25 s.

| Way | What you do | Time | Alone? |
|---|---|---|---|
| **Cable** (first visit) | cell, stairs, roof past the lamp, grab the cable, slide over the wall | 20 s | easiest |
| **Drain** | yard, laundry, heave the lid up with 4 quick presses, drop, crawl under two rusted water gates, ramp out | 36 s | yes |
| **Truck** | canteen, kitchen, 5 punches break the lock, hide in the parked truck; 3 s later it drives out once | 33 s | yes, and friends can ride along |
| **Main gate** | canteen, power room, 8 punches break the box: 15 s of dark, every gate open, sprint through the main gate | 36 s | yes, but better together |

At the main gate everybody's punches count together and the dark opens the gates for all.

**The truck** stands still and silent with open doors. It goes once when somebody hides in it, opens at the road, disappears a few seconds later, and 30 s after the start one stands in the yard again. It is never seen backing in. You can jump out in the first 3 s. The small station jail's truck works the same way.

**You are out:** no black screen. You stand outside on your feet, "YOU ARE FREE" with the bell, and your own car stands empty close by with a sign over it. A brand-new player picks his first car after 2.5 s.

## Police players
- Four gates (fence, both main gates, kitchen) open when a police player comes within 13 studs, on foot or in his car. A quick prisoner can slip through behind him.
- A prisoner right behind a police player on foot can take his key card. It opens the same gates until he is out. The officer is told, and is safe from this for 20 s.
- They hear the alarm (at most every 20 s) and the breakout.

## Decided against
- Stealing and driving the truck yourself: it needs a drivable truck, a bigger job.
- New map parts: the building already has all it needs.
- New sounds. **Recordings still missing:** a steel lock breaking, cloth and knees on wet concrete for the crawl. Until then the metal punch and the cable landing (quiet) stand in.
