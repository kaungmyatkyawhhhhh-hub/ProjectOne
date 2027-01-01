export const meta = {
  name: 'pretend-wallet-day4',
  description: 'Nine fresh agents (coming back on day 4) play through the real game screens with pretend Robux',
  phases: [{ title: 'Play' }],
}
const P = [
  [9, 40, 'got a small leftover on your account, likes silly games with friends'],
  [8, 80, 'plays on a phone after school, cannot read long texts, likes anything shiny'],
  [10, 100, 'saves Robux for a hat you want that costs 150'],
  [11, 200, 'likes grinding and being at the top of leaderboards'],
  [12, 400, 'got a gift card for a birthday, plays many games a week'],
  [10, 400, 'cares about how your character looks and what friends say'],
  [14, 800, 'plays a few games for months, compares value before buying'],
  [13, 800, 'impatient, quits games that feel slow'],
  [16, 1700, 'has spent in games before and regretted some of it'],
]
const SCHEMA = { type: 'object', required: ['bought', 'skipped', 'best_thing_to_buy', 'confusing', 'would_return', 'leave_reason'], properties: {
  bought: { type: 'array', items: { type: 'object', required: ['item', 'why'], properties: { item: { type: 'string' }, why: { type: 'string' } } } },
  skipped: { type: 'array', description: 'every thing for sale you saw and did not buy', items: { type: 'object', required: ['item', 'why'], properties: { item: { type: 'string' }, why: { type: 'string' } } } },
  best_thing_to_buy: { type: 'string' }, confusing: { type: 'array', items: { type: 'string' } },
  would_return: { type: 'boolean' }, leave_reason: { type: 'string' } } }
const v = args.version
return await parallel(P.map(([age, r, who], i) => () => agent(
`Pretend to be a Roblox player, ${age} years old: ${who}. You have ${r} Robux (pretend money, nothing real is bought). You found this game four days ago and came back to it every day, about 40 minutes a day. You like it, and you have not bought anything in it yet. Today you opened it again. You have not studied the shop before.
Play it like that person really would, for up to about 20 minutes of game time. The Robux are yours and work in every Roblox game: what you do not spend here you keep for other games. Nobody cares whether you spend or not. Many players buy nothing. There is no right answer.

How to play, with the Bash tool:
  python ${args.root}/play.py ${v}_p${i + 1} start ${r}
It prints the path of a picture of your screen. Look at every new picture with the Read tool before you choose. Then do one thing at a time, for example:
  python ${args.root}/play.py ${v}_p${i + 1} go shop
  python ${args.root}/play.py ${v}_p${i + 1} buy <word>     then   ... yes   or   ... no
It always tells you what you can do. Use only what you see on the screen; do not read play.py, other files or folders, and do not search for information about the game. End with "go leave".

Then report honestly in short plain words, in the voice of that person: what you bought and why, each thing for sale you SAW and skipped and the real reason (too expensive, do not know what it does, looks bad, do not need it yet, can get it free, keeping Robux for other games...), the thing you wanted most, what confused you, whether you would come back, and why you left.`,
  { label: `age ${age}, ${r} R$`, phase: 'Play', schema: SCHEMA, model: 'sonnet', agentType: 'Explore' }).then(x => x && ({ id: `${v}_p${i + 1}`, age, robux: r, ...x }))))