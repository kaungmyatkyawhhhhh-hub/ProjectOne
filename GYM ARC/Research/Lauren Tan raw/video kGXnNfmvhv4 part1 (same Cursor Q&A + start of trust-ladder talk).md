Source: YouTube kGXnNfmvhv4, minutes 0-55. Minutes 0-52 repeat the Cursor Q&A in part4 (same talk as Cmoh-yR-usA), so only the extra details are listed here. Extracted by a Haiku agent, 19 Dec 2026.

Extra details in 0-52:
- Bugbot runs in CI with about 3-5 rules. These are soft and don't fail CI.
- Layers, in order: directory structure; import-restriction checks; CI checks; lint rules for observed bad patterns; compiler diagnostics; Bugbot; AGENTS.md; skills.
- Feature colocation: entry points, transcript cards and other "nouns" follow fixed conventions, so agents don't grep around.
- She runs an eval after every skill change and evals the models you actually use.
- The 2-3 parallel local agents number is the host's (Colin), not hers.
- Virtualization library: "pretext".

53-55 (start of a second talk in this compilation, her trust-ladder story):
- Colin introduces her: her "2,500 PRs last month" talk got about 3M views on X.
- Origin: she was on the React team at Meta. After a burnt-out month off she started a side project. In early 2026 (Jan/Feb) she spent hours micromanaging one agent.
- Orchestration was the trend (custom TUI orchestrators), and she got "nerd-sniped" into improving her own setup.
- She made skills but couldn't measure their impact ("flying blind"). That project became the basis of pstack.
