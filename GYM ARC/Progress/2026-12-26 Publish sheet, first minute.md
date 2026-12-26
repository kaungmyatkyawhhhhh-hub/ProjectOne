---
tags: [gymarc, publish, owner]
created: 2026-12-26
---
# Publish sheet: the new first minute

**v5059 is published (26 Dec, the owner). Go on with step 4.** The place is v5061 now, with the test switch ON: never publish that one.

Do the steps from top to bottom. Only you do these.

**What is in it:** a new child lies on the bench at once, does 10 reps, grows to 5'4", beats Ned with 8 reps, gets his coins and buys the POWER BAR. At first **nobody** gets it: you turn it on with one number, after your phone test.
**What everybody gets at once:** the first growth is a big one now (5'0" to 5'4" and a clearly bigger body), and the old extra width on arms and legs from Growth Spurt 14 on is gone.

## 1. Publish
1. [ ] In a normal game, look at your own player. Write down Growth Spurt and coins: ______
2. [ ] Studio, GYM ARC > **File > Version History**. The newest one must be **v5059**. Another number on top? Stop and ask a session.
3. [ ] Studio: **File > Publish to Roblox**. Write down the number: ______
4. [ ] Creator Hub > GYM ARC > Configurations > Server management > **Restart Servers**, with "Restart only servers with outdated versions" **on**. Do it when it suits you, best within the hour. *(There is no 20-minute limit any more.)*

## 2. Make the number, still off
5. [ ] Creator Hub > GYM ARC > **Configs > Create config**: key `FirstMinute_Share`, type **number**, value **0**. Then **Publish now**.
   0 = nobody · 50 = half of the new players · 100 = all new players

## 3. Phone test, 5 minutes
6. [ ] Join with your own account. Growth Spurt and coins as you wrote them down? Do one set, open the Shop.
7. [ ] Set `FirstMinute_Share` to **100**, **Publish now**, wait 2 minutes.
8. [ ] Join on a phone with an account that has **never** played GYM ARC. You should see, in this order:
   - you lie on the bench, one big **LIFT**
   - 10 reps, then **GROW!**, and you stand up bigger
   - Ned points and laughs, you do 8 reps, he loses, coins fly to the top
   - one card: the POWER BAR, for coins
   - you stand up, and a line says **Tap here to train ...**: tap it, press GO, and you walk to the next machine
9. [ ] Leave in the middle and join again: you go on where you were.
10. [ ] No Robux window at any time, and never stuck. If you are: set the number to **0**, take a picture, tell a session.

## 4. Turn it on
11. [ ] All good? Set `FirstMinute_Share` to **50**, **Publish now**. Half of the new players get the new start, the other half the Christmas one. Players who have played before never get it.
12. [ ] Tell a session "published". It turns the test switch back on and looks at the numbers with you after a day.

## If something breaks
| What | Do |
|---|---|
| The first minute | `FirstMinute_Share` = **0**, Publish now. New players get the old start. Who is in the middle of it finishes it |
| Still broken after that, or anything else that came with this version | Tell a session first. Last way out: Studio > Version History > **v5026** > open it, publish it, then Restart Servers. Growth and coins stay, bodies go back to the old sizes. One catch: a child who stopped between Ned and the shop has a step v5026 doesn't know, and the calm beginner's screen stays on for them. That is why the number comes first |

**Don't publish any later version without asking:** the test switch is on in it.
