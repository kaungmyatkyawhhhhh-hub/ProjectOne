---
tags: [playbook, workflow, sound]
date: 2026-12-27
---
# Best workflow, sound included (every game)

Owner, 27 Dec: "Study on everything on how to make our workflow the best. Then implement those into ours. Also remember that sound is a crucial part of games", and "We need to be quick & fast because time doesnt come back".

## Where our time went (12 sessions, last 36 hours, measured from their logs)
| What | Number | So |
|---|---|---|
| Working time | 39 hours, 2,635 steps | |
| Waiting for Studio | 15 hours, 2,576 calls | the biggest cost: fewer and bigger calls |
| Waiting for commands | 11 hours | short ones, side by side |
| Conversation re-read at every step | about 260,000 tokens | sessions still live too long |

Not in the table, seen in the notes: whole sets were drawn before the owner had said yes to one (flat menus, first light-only auras, icons), and messages to a finished session got lost.

## The workflow
1. **One small finished piece first.** One window, one lift, one enemy: with its look, movement, **sound** and phone size. The owner sees or plays that one. Only after the yes: the rest of the set. (Studios call it a vertical slice.)
2. **A brief of one page:** the goal in the owner's words, which files, what "done" is, the check that must pass, what is out of scope.
3. **One session, one job.** At about 150 steps: write the README, report, finish. The next one starts from the file.
4. **At most three at once,** and never two on the same files: one in Studio, one offline, one checking. More sessions cost more and wait for each other.
5. **Studio last.** Code, texts and tests ready offline. Then one hold, one script that does many things per call, one Play for all of it.
6. **Check in this order:** offline check, the piece's own check, SHORT, and one FULL with a fresh checker right before a publish. Not three full checks on the way.
7. **Corrected twice on the same thing:** stop patching. Write down what was wrong in the idea and start that piece fresh.
8. **Messages:** a finished session doesn't read them. What must not get lost goes in the job's README or `Open now.md`; the message only points to it.

## Done means all of these
- It works, and its check failed before and passes now.
- It looks like the rest of the game, on PC and phone.
- **It sounds right** (below).
- It moves: something answers within a tenth of a second when you press.
- No new lag on a cheap phone.

## Sound
**Before building:** three lines in the brief: what does it sound like, when does it play, who hears it.
1. Every action has an answer you hear: press, hit, reward, refusal, open, close. Big moments (win, level up, rare drop, boss) have their **own** sound, never a reused one.
2. **Real recordings only.** Roblox's licensed libraries (Pro Sound Effects, APM). Never made by code or AI: the owner hears it at once ("some like electronic beat that every ai uses").
3. **Heard hundreds of times** (rep, step, shot, hit): 3 to 5 different clips, never the same twice in a row, pitch a little different each time (about 5%), volume about 1.5 dB. A menu click may stay one short, quiet clip.
4. **Three layers for a big hit:** a sharp start, a body, a tail. Bigger things sound lower and longer.
5. **Order of importance:** what the player just did, then danger and rewards, then other players, then the room, then music. Music and room go quieter in a big moment. A short silence before it makes it bigger.
6. **Phone first.** Small speakers lose the bass: a deep boom needs a click or crack on top. Listen at low volume on the phone's own speaker.
7. Never needed to understand the game: many children play without sound, so there is always something to see too.
8. No screaming, no sound from an empty machine, no piling up of the same sound (a small minimum gap).
9. **Claude measures sound, it can't hear it.** Measured level against sounds of the same kind, then the owner listens for one minute before a new set of sounds is called good.

New sound code: Roblox now prefers its audio objects (AudioPlayer, Wire, AudioEmitter) and calls Sound and SoundGroup "discouraged", not removed. Don't rebuild what works; use them for a new game or when real ducking is needed.

## GYM ARC's sounds today (read from the place, 27 Dec, nothing changed)
Good: about 130 sounds in one list, all levelled by measuring, the plate clank has 4 clips and never repeats, music and room go quieter in big moments, every button clicks.
Weak, for one sound job after the menus (`Roblox Playbook/Tools/SoundCheck.luau` shows it):
- Heard all the time but only one clip: bar rattle, plates sliding, floor thud, rep tick, set complete, big rep, arm wrestling tap. Two clips: plate knock, breath.
- The new windows have only the click: nothing of their own for opening, closing, claiming, putting something on.
- 22 sounds are in the list but no script names them, among them the Store purchase and the skateboard. Some may be put together from parts of a name: check in a Play whether they are heard.
- Every new aura, lift animation and boss gets its sound in the same job, not later.

## Sources
Agents: [code.claude.com, agents](https://code.claude.com/docs/en/agents.md), [best practices](https://code.claude.com/docs/en/best-practices.md). Small finished piece: [Wayline](https://www.wayline.io/blog/vertical-slices-indie-game-pacing). Sound: [Roblox sound design](https://create.roblox.com/docs/resources/beyond-the-dark/sound-design.md), [Roblox audio objects](https://create.roblox.com/docs/audio/objects.md), [SFX Engine](https://sfxengine.com/blog/common-game-audio-mistakes). The order of importance, the phone advice and the numbers of steps are our own judgement from these and from our notes.
