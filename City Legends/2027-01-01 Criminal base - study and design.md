# Criminal base: study and design (1 Jan 2027)
Owner: "also make like a criminal base", "use the jailbreak and tiktok video studies". Status: **files ready, not in Studio yet.** Steps: `build/swarm31/base/HANDOVER.md`. Off switch: `BaseData.On`.

## In one minute
An old warehouse near Saya San. A robber drives at the roller door, it rolls up by itself and shuts behind him. Now nobody can catch him and his stars run out four times as fast. His bag is paid while he rolls past the money table, with a little on top. The board shows what is open next; he taps it and drives out of the other door. That takes about 20 seconds and works alone.

## Which lesson made which feature
| Lesson | From | Feature |
|---|---|---|
| Feet never stop, the money lies next to you | robberies study | the bag is paid while driving through, no button, no menu |
| Another way out than in | robberies study | two doors; a lamp at each turns red when police wait there |
| Greed is the clock | robberies study | one more robbery first, or bring the bag home for +10 % |
| Nothing moves until a player makes it move | prison study | the door hears you coming; nothing else is animated |
| "NEXT" straight after the pay | guns and robberies design | the board: open now, or how long still; a tap sets the arrow |
| Every place has one light colour and one sound | TikTok videos | warm lamps under green tin shades; the roller door |
| Pools of light, things people use | Pickpocketers clip | lamps over table, tea corner, trophies, bays; dark between |
| One number that only climbs | TikTok videos | a trophy for each kind of robbery: bronze 1, silver 10, gold 50 bags |
| Criminals cash in, meet, start and get cars at a base | web, cops-and-robbers games | drop-off, own start place, bays for the next car, gun store in the yard |
| Police get in only when a criminal opens | web, same games | the door stays open 1.2 s: a police car close behind gets in too |

Web study: only search excerpts were read, the pages were not opened: rolearn.dev/guides/jailbreak, robloxden.com (criminal base guide), the Jailbreak and Mad City fan wikis, pcgamer.com/roblox-jailbreak-guide. Nothing of those games' names, maps or art is used.

## The rules
- **Who gets in:** a player with a bag, or who did a crime (attribute `Criminal`). Never a police player, whatever he did before. From inside the doors open for everybody.
- **Hidden** = both doors shut, no police player inside, at least one star. Seen by police in the last 3 s before going in: the stars stand still for 30 s first.
- **Bonus:** 10 % of the bag, at most $1,000, inside the same hour's limit as every robbery. No new way to make cash.
- **First bag:** the arrow goes to the base if it is within 8,000 studs, and the bag's clock gives time for that way.
- **Start here:** the player chooses it at the tea table. Not with a bag, not with police close by, never as police. A new car only without stars.
- **Police:** can wait outside, follow a car in, and use the gun store like everybody.
- **No** guards, blood, drugs, alcohol, gambling, gang signs or flags. Nearest holy place's circle is 1,554 studs away.

## Place
Middle (38756, 33.6, 29680). To the prison about 4,000 studs, plaza drop-off 3,760, CB Bank 15,500. The bank is far: downtown robberies keep the riverside drop-off.

## Lessons
- One police car first turned both lamps red, so the lamps told nothing. The offline test found it: a warning must help to choose.
- Look at the board from the driver's seat: the lamp and the money table stood in front of it.
