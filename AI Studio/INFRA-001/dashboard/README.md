# ARC COMMAND dashboard (ARC-DASHBOARD-001), CL-004, 17 Dec 2026

This is a read-only snapshot page of the ARC-COMMAND mailbox and the vault's `AI Studio` folder. It is one static HTML file with **no JavaScript, no server, no credentials and no network access**.

## Launch (on the CEO's PC)
1. Rebuild the page from the current data:
   `python C:/ARC-COMMAND-tools/build_dashboard.py`
2. Open `C:\ARC-COMMAND-tools\dashboard\index.html` in a browser by double-clicking it.

To refresh, repeat step 1 and reload the page. The data is as fresh as the local clone, which the dispatcher pulls every 15 minutes. Nothing runs automatically; there is no scheduled task.

## What it shows
- **Employees:** last status, with OFFLINE, STALE (older than 45 min), NO STATUS and UNREACHABLE (n queued) labels.
- **Every message × recipient:** REPLIED, RECEIVED – NO REPLY YET, QUEUED – UNREACHABLE, DELIVERY UNCERTAIN, WAITING FOR DISPATCHER or REJECTED.
- **Full communication history,** with links to each file. Bodies are shown as escaped text.
- **Direct reports.**
- **The task registry.**
- **Test-result files.**
- **Defects:** `D<n>` headings, shown as written in the source.
- **CEO decisions:** registry rows that mention the CEO, and `needs_ceo` messages. The page **cannot approve anything**: there are no buttons or forms.
- **Qualification records:** not shown, because there is no structured source.

## Security
- Content Security Policy `default-src 'none'`; no scripts at all.
- Every piece of file text is HTML-escaped, and Markdown is never rendered.
- It reads only files whose real path is inside `C:/ARC-COMMAND` or the vault's `AI Studio` folder; symlinks and `..` paths leading out are refused. The size cap is 1 MB per file.
- It reads only: no git commands and no writes to the mailbox. Its only output is `index.html`.

## Tests
`python -m unittest test_dashboard` in this folder: **12 of 12 pass.** They check:
- escaping, using three cross-site-scripting payloads;
- the CSP, and that the page has no scripts, forms or buttons;
- the STALE, OFFLINE and NO STATUS labels;
- every delivery state;
- the broadcast fan-out;
- rejection;
- path confinement;
- malformed records;
- the CEO section;
- that an employee who answered isn't labelled UNREACHABLE. A deliberate bug that restores the old behaviour is caught.

**Real-data checks** (`evidence/`):
- Two screenshots of the page generated from the live mailbox.
- A hostile message, `malicious-test-message.md`, added to a *scratch copy* of the real mailbox, never to the real one. It rendered as inert text: no raw `<script>` or `<img>`, and no `javascript:` or `onerror` inside a tag.

## Limits
- **It's a snapshot,** so you rebuild it to refresh, and the local clone can lag GitHub by up to 15 minutes.
- **Status times come from the dispatcher's last check,** not from live activity.
- **Defects aren't marked open or fixed.** For example, D1 still appears, although M2 fixed it.
- **Repeated copies show up repeatedly:** evidence snapshots of a review and copied test logs are each listed.
- **Some browsers block the `file:///` links.**
