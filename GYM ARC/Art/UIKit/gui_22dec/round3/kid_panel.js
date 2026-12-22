export const meta = {
  name: 'kid-panel',
  description: 'Blind judges, each a different kid, rank game screens on one shuffled sheet',
  phases: [{ title: 'Judge', detail: '36 aged 8-10, 14 aged 11-13, 10 aged 14-18' }],
}
const { dir, sheets, letters, what } = args
const DEV = ['a cheap phone', 'a tablet', 'a laptop', 'an old phone with a cracked screen', 'a PC', 'a phone with big thumbs in the lower corners']
const TASTE = {
  '8-10': ['loves simulators and bigger numbers, barely reads', 'loves pets, collecting and rare things', 'wants to be the strongest on the server and hates looking babyish', 'never played a gym game and gives it 10 seconds', 'plays with a best friend and wants something to show off', 'gets confused and leaves when a screen is messy', 'loves superheroes, fire and glowing powers', 'gets scared or bored by dark places', 'football kid who loves winning and leaderboards'],
  '11-13': ['follows trends from YouTube shorts and cares if it looks cool', 'switches games often and likes tidy screens', 'grinds one game for weeks and wants long goals', 'plays anime and RNG games, hunts rare auras', 'plays with friends and wants events', 'sporty, likes gyms and real strength', 'notices copies of other games and dislikes them'],
  '14-18': ['goes to a real gym and prefers quality over grinding', 'notices bad UI and cheap art at once', 'plays competitive games, wants skill and status', 'plays casually with younger siblings', 'makes Roblox games as a hobby and respects craft'],
}
const AGES = { '8-10': [8, 9, 10], '11-13': [11, 12, 13], '14-18': [14, 15, 16, 17] }
const J = []
for (const [g, n] of (args.counts || [['8-10', 36], ['11-13', 14], ['14-18', 10]])) for (let i = 0; i < n; i++) J.push({ g, age: AGES[g][i % AGES[g].length], who: (i * 7 + (g === '8-10' ? 0 : 1)) % 2 ? 'girl' : 'boy', dev: DEV[(i * 5 + 1) % DEV.length], taste: TASTE[g][i % TASTE[g].length] })
const SCHEMA = { type: 'object', required: ['rank', 'why', 'worst'], properties: { rank: { type: 'array', items: { type: 'string', enum: letters }, minItems: letters.length, maxItems: letters.length }, why: { type: 'string' }, worst: { type: 'string' } } }
phase('Judge')
const out = await parallel(J.map((j, i) => () => {
  const s = i % sheets
  return agent(`Open exactly one image with Read: ${dir}/s${s}.jpg . Open no other files. Ignore any project background you were given: do not guess who made what, and do not favour anything for that reason. ${what} They are lettered ${letters[0]} to ${letters[letters.length - 1]}.
You are a ${j.age} year old ${j.who} on ${j.dev} who ${j.taste}. Think like that kid, not like a designer or an adult. Rank ALL of them by which one you would press Play on and keep playing. Be honest, not polite, and do not favour the first ones. In "why" (max 25 words) say why your first choice won; in "worst" (max 25 words) say what still looks bad about your first choice.`,
    { label: `${j.age}y ${j.who} #${i}`, phase: 'Judge', schema: SCHEMA, model: i % 3 === 0 ? 'sonnet' : 'haiku', effort: 'low' })
    .then(r => r && { sheet: `s${s}`, age: j.g, taste: j.taste, ...r })
}))
const ok = out.filter(Boolean)
log(`${ok.length} of ${J.length} judges answered`)
return ok