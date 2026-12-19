Source: YouTube doLKqG8TefU, a ~87 min Grok Bot Q&A with Matt Palmer (Nov 2026). Speakers were inferred because the captions have no labels. Extracted by a Haiku agent on 19 Dec 2026.

- 4-7: Routines "can use up quite a lot of usage". Check usage per bot. Consolidate routines, remove them, or run them less often. Ask the bot to move routines to webhooks (Linear has native ones), because routines wake the bot even when nothing changed. A coming MCP event spec will wake bots "only when an actual thing happens".
- 8: She loves bot templates; she has published Dr. Egg Bot and Tinka Bot.
- 11: She has ~12 bots. "I don't think you need that many bots". "you can get a lot done with just a single main bot". She first planned ~50 bots, then consolidated to named teammates: an X mentions bot, an engineering bot, and a personal assistant.
- 13-14: To cut cost, find the heavy bots and ask a bot (or Dr. Egg Bot) to reduce their cost; delete unused routines. Host reads from Sam Socolin's post: the harness update gives ~7% more plan usage and up to 15% more on routines. Host: 6 bots with 15-20 routines is a typical runaway; a routine every 5 minutes is an anti-pattern.
- 18-20: In Slack threads, colleagues steer a bot together: "your bot is actually a teammate". For long-context drift, have the bot write a skill and keep it in git with version control, so behavior stays consistent outside the context window.
- 23-31: Coding goes to Cursor projects / cloud agents, which are ephemeral (projects end after 1-2 weeks) and run on their own machine so the main bot isn't blocked. Grok Bot = "the outer loop" (connectors gather context). Examples: the bot attends a meeting, takes notes, starts a project per action item, and returns videos of the work. Launch-date sync: it updates docs, blog and feature copy, Notion, Slack and code, and checks the channel hourly.
- 36-37: She doesn't outsource writing: "for me writing is a form of thinking". Bots fetch information; she writes. Voice makes her ramble; typing makes her think.
- 51: Career advice: "go build cool stuff and tell people about it".
- 57-61: Her bot scanned her Wi-Fi, found a light's public API and wired it to her camera state with no manual.
- 65-67: Keep important files in GitHub/Drive (VM files may not survive). Give media-heavy bots object storage (R2, Vercel Blob). Secrets go in the vault, never in chat.
- 73-75: Use a Socratic-tutor skill to learn. She learns best by building the same project several times. Engineering = thinking and solving problems, not typing code; AI makes you lazy unless you're intentional.
- Personal: born in Singapore; Tesla driver; lives in Orange County; doesn't drink coffee.
