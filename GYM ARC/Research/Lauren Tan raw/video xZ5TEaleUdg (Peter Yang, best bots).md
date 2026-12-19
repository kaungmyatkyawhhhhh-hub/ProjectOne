Source: YouTube xZ5TEaleUdg, Peter Yang with Peng Zheng and Lauren Tan, "14 best bots", ~45 min. Speakers were inferred, so lines from 40-44 min are uncertain. Extracted by a Haiku agent, 19 Dec 2026.

Lauren's bots:
- Dr. Eggbot: designs other bots with engineering rigour. It makes a new bot when one agent carries too much mixed context. Its routine reads all bots and their transcripts and proposes skill, bot or routine fixes, including routine frequency. "every 10 minutes that's like a lot of wakeups".
- Chief of Staff: her daily entry point; routes engineering to the lead.
- Suki (personal assistant): lunch, flights, hotels, Amazon reorders. Has her own phone number and texts lunch reminders; learned DoorDash. She booked a multi-city trip through Navan from a Slack link, and Lauren had her "check in with me before you hit approve" (no red-eyes). This was her biggest Grok Bot purchase. Another bot price-watches a Japan trip.
- Matcha (engineering lead): "break down tasks into smaller pieces and delegate and supervise ... rather than do work on its own". Its description names the bots it must delegate to and says never to do the work itself.
- 3-4 engineer bots: spawn Cursor cloud agents and pick the model and reasoning level per task (fast for simple tasks, more reasoning for planned ones). "massive agent swarms": chief of staff -> Notion plan with phases -> lead -> engineers.
- Potato: reads all X mentions about every ~30 min, aggregates them ("five users reported the same bug") and passes them to the team. Social is an outer loop feeding engineers. Bots hand context to each other ("go talk to Potato ... come back with a design proposal").
- Crumb: full access on her Mac; finds where disk space went and deletes files.
- An Omarchy-VM bot scripts a Linux VM to build and verify Linux support itself.
- pstack evals: cloud agents run sub-agents on different models to test a skill change; the PR lands only if the intent is met.

Rules and quotes:
- "the importance of actually having the agent be able to verify its own work" (on its own computer, which you can watch).
- Bots review PRs first; the codebase is agent-friendly; "sometimes I actually don't even look at the PR until after it's landed".
- Everyone has a personal mode skill (potato mode, Peng mode) so "everyone ... could contribute at a high level, not just engineers". The same plugin installs in Cursor and Grok Bot; plugins can bundle skills with an MCP server.
- Progression (speaker uncertain): simple task, then recurring task, then routine; tone it down if it burns tokens. Observe, correct, then turn the loop into a skill. Trust grows like onboarding an employee.
- Peng: chief-of-staff router; designer bot in Figma via MCP with a design-system skill; writer bot; Marketplace seller cuts the price $5/week; "I will do the first 5%". Memory is per bot; tools and skills are shared.
