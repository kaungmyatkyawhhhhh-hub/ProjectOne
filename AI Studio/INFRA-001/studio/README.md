# Private Studio + ARC COMMAND panel (GPT-ARC-STUDIO-APPROVAL-001, CL-004, 17 Dec 2026)

**Live:** https://kaungmyatkyawhhhhh-hub.github.io/roblox-dashboard/#studio (site commit b7582a5). Studio shows only a password box until sign-in. Sign-in works once the CEO finishes the Worker setup below.

## What was done
1. **Public feed stopped** (scheduled task removed). The last public snapshot was backed up locally to `~/.roblox-dashboard-ai/backup/`.
2. **The public `ai` branch was replaced with an empty snapshot** by a normal commit (0273f4e); there was no history rewrite. Earlier snapshots (e.g. c8dc5f9 and older force-pushed ones) may still be reachable on GitHub by commit hash and may have been copied, so **treat them as disclosed**.
3. **`ai-feed.js` is private only.** It publishes every minute to `roblox-dashboard-private`, branch `data`, and refuses any repo that is publicly visible (tested against the dashboard repo and a public repo). It also never targets the dashboard repo, and **self-update was removed**, so it can't be switched back to public from the internet. It adds `arc.json` from `C:/ARC-COMMAND-tools/arc_summary.py`, a read-only script.
4. **Cloudflare Worker** (`worker/worker.js` in the repo):
   - `/auth/login` checks the password and is rate-limited.
   - It issues a signed session that lasts 4 hours and lives in page memory only.
   - `/auth/logout` ends the session.
   - `/private/ai.json|arc.json|shots/<hash>` read the private repo with a read-only token.
   - Responses go to the exact dashboard origin only, with no-store, nosniff and a sandbox CSP.
5. **Page:**
   - Studio is locked until sign-in.
   - Images load with the session.
   - New **ARC COMMAND panel**: six employees, each marked working, idle, queued, blocked, unreachable or unknown. It shows CLI worker vs Desktop, session activity, current task, latest reply, worker and dispatcher heartbeats, message events, and CEO decisions.
   - Every value shows its age. Stale data shows "unknown", never "working".

## Tests
- **Worker security: 14/14** (`tests/test_worker_auth.mjs`):
  - unauthenticated data and image requests get 401, and GitHub is never contacted;
  - wrong password gets 401; 5 wrong attempts get 429, even with the right password;
  - a request without an Origin header, or from a wrong origin, gets 403;
  - forged or tampered tokens get 401;
  - path traversal gets 404;
  - expiry and logout both give 401 afterwards;
  - a password change signs everyone out;
  - no secret appears in any response.
- **Local browser** (real Worker code on localhost, test password):
  - wrong password is refused; sign-in works;
  - XSS payloads in titles, projects, events and image paths render as text;
  - the session never touches storage, cookies or the URL;
  - stale data shows "unknown"; a dropped connection keeps the last copy and says so;
  - logout invalidates the session server-side; expiry locks the page; a reload signs out.
- **Live URL:** Studio is locked, the other tabs are unchanged, and the public ai.json is empty.

## Limits (honest)
- **Freshness:** data is about 1–2 minutes old (the PC publishes every minute and the page polls every 30 s), not 5–10 s. Every panel shows the real age.
- **Rate limit and logout revocation are per Worker instance** (no paid storage). Revoking everyone at once: change `DASHBOARD_PASSWORD`.
- **Reloading the page signs you out**, because the session is kept in memory only.
