---
tags: [gymarc, gui, direction]
date: 2026-12-23
---
# GUI direction: IRON HOUSE (REJECTED, do not build)

**Owner, 23 Dec: "it looks old school and unprofessional and outdated".** Three modern looks to pick from replace it: `2026-12-23 GUI looks A B C.jpg` (source `Art/UIKit/gui_22dec/modern/gen.py`). The rest of this note is kept only as a record.

Owner, 22-23 Dec: "**our ui need to look creative cuz rn it just looks like a corporation's GUI that has no personality**". On 15 Dec: "Our GUI looks so bland with no creativity in every GUI".

Pictures: `2026-12-23 GUI personality - before and new.jpg`, `Art/UIKit/gui_22dec/ironhouse/sheet_pc.jpg` and `sheet_ph.jpg`. Source: `gen.py` beside them. They are drawings, not the game. The owner hasn't said yes to the look yet.

**Why the last try failed:** LOADLINE 2.0 put gym decoration on grey boxes, so they stayed grey boxes. This replaces LOADLINE's look (carbon panels, clipped corners). It keeps the layouts, the button order and "one main thing per screen".

## The one rule
**The gym object IS the control.** Don't draw a panel and decorate it. Ask what this would be in a real gym, and use that. Test: cover all the text. Can you still tell it's a gym game?

## The kit
| Job | Object |
|---|---|
| Menu button | Competition weight plate with a tape label. SHOP red, ITEMS blue, MUSCLES yellow, MORE green |
| Progress | **Plates loaded on a barbell.** The missing ones are chalk outlines: "1 PLATE TO GO" |
| Money, boosts, tabs, small buttons | Torn strips of athletic tape |
| Main action | One wide strip of ember tape. Only one per screen |
| Stamina | Shaker bottle that empties |
| Pump | Flexed arm that swells |
| Reps | Big number plus chalk tally marks |
| Height | Yellow height chart beside your body |
| Windows | A different real object for each one, listed below |
| Close | Red marker X |
| "Do this next" | Red marker circle and a short coach's note |

## Lettering
- **Words the gym "wrote":** `Enum.Font.PermanentMarker`, capitals, short.
- **All numbers and longer text:** Montserrat Black / Bold. Marker digits are hard to read ("11" looked like "))").
- Smallest size on phone: marker 15, Montserrat 13.

## Colours
Plate red #C8323A, blue #2F6FC4, yellow #E0A92C, green #2F9A5C, tape white #ECE6D6, ember #F17852, paper #F4EEDD, ink #17181A.

## Each window is its own object
| Window | Object |
|---|---|
| Physique | Coach's clipboard with taped photos |
| Inventory | Your open gym locker: items on hooks and shelves, tape name tag |
| Store | Supplement shelf; price tags hang on string |
| Daily | Wall calendar; done days crossed out in marker |
| Settings | Machine control panel: real switches and dials |
| Coach Dex | Whiteboard with his handwriting |
| Trainers | Business cards pinned to a cork board |
| Crew | Team photo wall with a pennant |
| Ranks | Championship belts and medals |
| Christmas | Same objects, with fairy lights and a little snow |
| HOME | The gym notice board: flyers, a photo of you, taped codes |
| Boss fights | Fight poster |

## Voice
Short, funny, a bit cheeky, never mean: "CHEST IS SLACKING!", "ONE MORE!", "LOCKER'S EMPTY. GO SHOPPING!", "RACK'S FULL". No "Error", "Confirm", "Insufficient funds".

## Motion and sound
- Progress up: a plate slides on and clanks, the bar dips.
- Button press: the plate drops 3 px with a clink. Main action: the tape slaps down with a chalk puff.
- New rep: a chalk stroke draws itself; every fifth crosses the group.
- Windows drop in and settle with a small swing, 0.25 s. Close: whipped away.
- One idle movement per screen at most. Respect reduced motion.

## Don't
- No shine blobs, domes or pill buttons: the owner rejected bubbly UI. Everything is matte.
- No white corner brackets (Silver's look), no glass.
- Tilt at most 3 degrees, never on long text or scrolling lists.
- Don't put tape on everything: at most about 8 strips on the walking screen.
- Red dots and prices must read faster than the decoration.

## Building it
- Tape, plates, paper and clipboard are PNG art, 9-sliced where they stretch; text stays live text. One shared kit module, so no screen draws its own tape.
- Phone: touch areas 44 px or more, even where the plate looks smaller.
- Test low graphics, the longest number, and long names.
- Known gaps in the drawings: the timing bar needs its perfect and good zones; AUTO REP needs its lock; the Physique plate counts are examples; the phone buttons aren't checked against the real thumbstick.

## How it gets judged
Claude rates real screenshots on two separate scores: **easy to use** and **personality**. Both need 8. The owner's eye beats both.
