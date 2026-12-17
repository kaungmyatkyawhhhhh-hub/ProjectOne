"""Technical administration for CL-004 on the PC worker, with safeguards (written by CL-004, INFRA-001, 18 Dec 2026).

usage: python C:/ARC-COMMAND-tools/admin.py <command> [args]

  status                      worker health, processes, feed task, memory, recent worker log
  test [worker|arc|auth|all]  run the infra test suites from the vault sources (auth: low-integrity sandbox; worker
                              and arc need git, which cannot run at low integrity, so they run with normal rights)
  deploy <file>               REQUEST a deploy of a vault source (worker.py, arc_summary.py or ai-feed.js): freezes a
                              copy and its diff. worker.py: refused if its SECURITY BLOCK (who runs, with which
                              tools) differs from the live one -- that needs the CEO.
  requests                    list deploy requests
  approve <id> / reject <id> <why>   CL-006 only (two-person rule): re-test the frozen copy, then deploy with a
                              backup (worker.py also asks the worker to restart)
  restart-worker              ask the worker to restart; it exits once no employee turn is running and the
                              keep-alive task starts it again within a minute
  feed [status|run|enable|disable]   the "Roblox dashboard AI feed" scheduled task only
  review-test <delivery folder> [runner] [args]
                              copy a delivery (a folder under AI Studio/CFX-001) to CL-004's sandbox and run its Lune
                              test runner there through lune_guard.py (default runner tests/run.luau)
  vault-commit <message>      commit changes under "AI Studio/" in the vault (nothing else; no push)

Never here: arc.py, lune_guard.py, admin.py, keys, owners.json, Studio, publishing, spending. Those need the CEO.
Every command is logged to worker_logs/admin.log.
"""
import datetime, hashlib, json, os, re, shutil, subprocess, sys, tempfile

TOOLS = "C:/ARC-COMMAND-tools"
VAULT = "C:/ObsidianOne/Claude+Obsidian"
INFRA = f"{VAULT}/AI Studio/INFRA-001"
SANDBOX = f"{TOOLS}/staff/CL-004/work"
DEPLOYABLE = {"worker.py": (f"{INFRA}/worker/worker.py", f"{TOOLS}/worker.py", "worker"),
              "arc_summary.py": (f"{INFRA}/studio/arc_summary.py", f"{TOOLS}/arc_summary.py", "arc"),
              "ai-feed.js": (f"{INFRA}/studio/ai-feed.js", os.path.expanduser("~/.roblox-dashboard-ai/ai-feed.js"), None)}
FEED_TASK = "Roblox dashboard AI feed"
MARK_A, MARK_B = "# ===== SECURITY BLOCK START =====", "# ===== SECURITY BLOCK END ====="


def log(msg):
    os.makedirs(f"{TOOLS}/worker_logs", exist_ok=True)
    with open(f"{TOOLS}/worker_logs/admin.log", "a", encoding="utf-8") as f:
        f.write(f"{datetime.datetime.now(datetime.timezone.utc).isoformat()} {msg}\n")


def run(cmd, timeout=120, **kw):
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=timeout, **kw)
    return r.returncode, (r.stdout + r.stderr).strip()


def ps(script):
    return run(["powershell", "-NoProfile", "-NonInteractive", "-Command", script], timeout=60)[1]


# ---------- status ----------
def status():
    print("== worker health ==")
    try: print(open(f"{TOOLS}/worker_health.json").read().strip())
    except OSError as e: print(e)
    print("== processes ==")
    print(ps("Get-CimInstance Win32_Process | ? { $_.CommandLine -match 'worker.py|ai-feed|lune' -and $_.Name -ne 'powershell.exe' } "
             "| % { '{0} {1} {2}' -f $_.ProcessId, $_.Name, ($_.CommandLine -replace '.*\\\\','' ).Substring(0,[Math]::Min(80,($_.CommandLine -replace '.*\\\\','').Length)) }"))
    print("== scheduled tasks ==")
    print(ps("Get-ScheduledTask | ? { $_.TaskName -match 'Roblox dashboard AI feed|ARC worker' } | % { '{0}: {1}' -f $_.TaskName, $_.State }"))
    print("== memory ==")
    print(ps("$o=Get-CimInstance Win32_OperatingSystem; '{0}% used of {1} GB' -f [int](100-$o.FreePhysicalMemory*100/$o.TotalVisibleMemorySize), [math]::Round($o.TotalVisibleMemorySize/1MB,1)"))
    print("== owners (who answers each inbox) ==")
    print(open(f"{TOOLS}/owners.json").read().strip())
    print("== last worker log lines ==")
    try: print("".join(open(f"{TOOLS}/worker_logs/worker.log", encoding="utf-8", errors="replace").readlines()[-15:]).rstrip())
    except OSError as e: print(e)


# ---------- sandboxed tests ----------
def rmtree_rw(path):
    """Delete a folder even when git made files read-only (Windows); rmtree(ignore_errors) silently leaves them."""
    import stat
    def fix(func, p, _exc):
        try: os.chmod(p, stat.S_IWRITE); func(p)
        except OSError: pass
    if os.path.exists(path):
        shutil.rmtree(path, onerror=fix)


def sandbox_dir(name):
    d = os.path.join(SANDBOX, name)
    rmtree_rw(d)
    os.makedirs(d, exist_ok=True)
    return d


def low_run(argv, cwd, limit_s, env_extra):
    """Run at Windows low integrity (writes only inside the low-labelled sandbox) via lune_guard's launcher."""
    sys.path.insert(0, TOOLS)
    import lune_guard
    old = dict(os.environ)
    os.environ.update(env_extra)
    try:
        out = os.path.join(SANDBOX, ".guard", f"admin-{os.getpid()}.txt")
        os.makedirs(os.path.dirname(out), exist_ok=True)
        code, killed = lune_guard.low_integrity_run(argv, cwd, out, limit_s)
        text = open(out, encoding="utf-8", errors="replace").read(); os.remove(out)
    finally:
        os.environ.clear(); os.environ.update(old)
    return code, text + ("\nKILLED: over the time limit" if killed else "")


def test(which="all"):
    suites = {"worker": ([sys.executable, "-W", "ignore", "-m", "unittest", "test_worker"], f"{INFRA}/worker", 1200),
              "arc": ([sys.executable, "-W", "ignore", "-m", "unittest", "tests.test_arc"], f"{INFRA}/arc", 900),
              "auth": (["node", "test_worker_auth.mjs"], None, 300)}     # runs on a sandbox copy (it imports ./worker.mjs)
    pick = list(suites) if which == "all" else [which]
    if any(p not in suites for p in pick):
        sys.exit(f"unknown suite: {which} (worker, arc, auth or all)")
    ok_all = True
    for name in pick:
        argv, cwd, limit = suites[name]
        tmp = sandbox_dir(f"tmp-{name}")
        env = {"TEMP": tmp, "TMP": tmp, "PYTHONDONTWRITEBYTECODE": "1"}
        if cwd is None:                                 # auth: the Cloudflare worker source + its tests, copied
            shutil.copy2(f"{INFRA}/studio/worker.js.deployed-source.next", os.path.join(tmp, "worker.mjs"))
            for f in ("test_worker_auth.mjs", "serve.mjs"):
                shutil.copy2(f"{INFRA}/studio/tests/{f}", tmp)
            code, out = low_run(argv, tmp, limit, env)   # sandboxed
        else:                                            # git cannot run at low integrity
            code, out = run(argv, timeout=limit, cwd=cwd, env={**os.environ, **env})
        tail = "\n".join(out.strip().splitlines()[-4:])
        print(f"== {name}: {'PASS' if code == 0 else 'FAIL'} (exit {code}) ==\n{tail}")
        if code != 0:
            print(out[-6000:])
        ok_all &= code == 0
        rmtree_rw(tmp)
    log(f"test {which}: {'PASS' if ok_all else 'FAIL'}")
    return ok_all


# ---------- guarded deploy ----------
def security_block(path):
    s = open(path, encoding="utf-8").read()
    if MARK_A not in s or MARK_B not in s:
        return None
    return s[s.index(MARK_A):s.index(MARK_B)]


REQS = f"{TOOLS}/deploy_requests"


def deploy(name):
    """CL-004 requests a deploy: freezes a copy of the vault source and its diff. Nothing goes live until CL-006
    approves (two-person rule); CL-004 has no permission to approve."""
    if name not in DEPLOYABLE:
        sys.exit(f"REFUSED: only {', '.join(DEPLOYABLE)} can be deployed here; anything else needs the CEO")
    src, dst, _ = DEPLOYABLE[name]
    if open(src, "rb").read() == open(dst, "rb").read():
        print("unchanged: nothing to deploy"); return
    check_security(name, src, dst)
    if name.endswith(".js"):
        code, out = run(["node", "--check", src])
        if code: sys.exit(f"REFUSED: syntax check failed\n{out}")
    rid = datetime.datetime.now().strftime("D%Y%m%d-%H%M%S") + "-" + name.replace(".", "_")
    d = os.path.join(REQS, rid); os.makedirs(d)
    shutil.copy2(src, os.path.join(d, name))
    import difflib
    diff = "".join(difflib.unified_diff(open(dst, encoding="utf-8").readlines(), open(src, encoding="utf-8").readlines(),
                                        f"live/{name}", f"requested/{name}"))
    open(os.path.join(d, "diff.txt"), "w", encoding="utf-8").write(diff)
    json.dump({"file": name, "sha256": hashlib.sha256(open(src, "rb").read()).hexdigest(), "state": "pending",
               "requested_at": datetime.datetime.now(datetime.timezone.utc).isoformat()},
              open(os.path.join(d, "request.json"), "w"))
    log(f"deploy request {rid}: {name}, {diff.count(chr(10))} diff lines")
    print(f"deploy request {rid} saved ({diff.count(chr(10))} diff lines): {d}\n"
          f"Nothing is live yet. Ask CL-006 to review {d}/diff.txt and run: python {TOOLS}/admin.py approve {rid}")


def check_security(name, src, dst):
    if name == "worker.py":
        a, b = security_block(src), security_block(dst)
        if a is None or b is None or a != b:
            log(f"deploy {name}: REFUSED (security block changed or missing)")
            sys.exit("REFUSED: the SECURITY BLOCK of worker.py differs from the live one (or is missing). "
                     "Changing who runs or with which tools needs the CEO in a supervised session.")


def requests():
    for rid in sorted(os.listdir(REQS)) if os.path.isdir(REQS) else []:
        m = json.load(open(os.path.join(REQS, rid, "request.json")))
        print(f"{rid}: {m['file']} {m['state']} (requested {m['requested_at'][:19]})")


def approve(rid):
    """CL-006 approves: re-checks the frozen copy, tests it, then deploys it with a backup."""
    d = os.path.join(REQS, os.path.basename(rid))
    m = json.load(open(os.path.join(d, "request.json")))
    if m["state"] != "pending":
        sys.exit(f"REFUSED: request is {m['state']}")
    name = m["file"]; src, dst, suite = DEPLOYABLE[name]
    staged = os.path.join(d, name)
    if hashlib.sha256(open(staged, "rb").read()).hexdigest() != m["sha256"]:
        sys.exit("REFUSED: the frozen copy changed after the request")
    check_security(name, staged, dst)
    if name == "worker.py":                            # the worker suite, run against the frozen copy
        tmp = sandbox_dir("approve-worker")
        for f in os.listdir(f"{INFRA}/worker"):
            p = os.path.join(f"{INFRA}/worker", f)
            if os.path.isfile(p): shutil.copy2(p, tmp)
        shutil.copy2(staged, os.path.join(tmp, "worker.py"))
        code, out = run([sys.executable, "-W", "ignore", "-m", "unittest", "test_worker"], timeout=1500, cwd=tmp,
                        env={**os.environ, "TEMP": tmp, "TMP": tmp, "PYTHONDONTWRITEBYTECODE": "1"})
    elif name == "arc_summary.py":                     # smoke: builds the real summary (read only)
        code, out = run([sys.executable, staged, "--split"], timeout=120)
        if code == 0:
            try: json.loads(out); out = "summary JSON OK"
            except ValueError: code, out = 1, "output is not JSON"
    else:                                              # ai-feed.js: syntax + a full build without publishing
        code, out = run(["node", "--check", staged])
        if code == 0:
            code, out2 = run(["node", "--max-old-space-size=512", staged, "preview"], timeout=300)
            out = "preview build OK" if code == 0 else out2[-3000:]
    print("\n".join(out.strip().splitlines()[-6:]))
    if code != 0:
        m["state"] = "failed-tests"; json.dump(m, open(os.path.join(d, "request.json"), "w"))
        log(f"approve {rid}: tests FAILED, not deployed"); sys.exit("NOT DEPLOYED: tests failed")
    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    bak = f"{dst}.bak-{stamp}"
    shutil.copy2(dst, bak); shutil.copy2(staged, dst + ".new"); os.replace(dst + ".new", dst)
    m.update(state="deployed", deployed_at=datetime.datetime.now(datetime.timezone.utc).isoformat(), backup=bak)
    json.dump(m, open(os.path.join(d, "request.json"), "w"))
    log(f"approve {rid}: deployed {name} sha256 {m['sha256'][:12]}, backup {os.path.basename(bak)}")
    print(f"deployed {name}; backup {bak}")
    if name == "worker.py":
        restart_worker()


def reject(rid, *why):
    d = os.path.join(REQS, os.path.basename(rid))
    m = json.load(open(os.path.join(d, "request.json")))
    m.update(state="rejected", reason=" ".join(why)[:500]); json.dump(m, open(os.path.join(d, "request.json"), "w"))
    log(f"reject {rid}: {' '.join(why)[:200]}"); print(f"rejected {rid}")


def restart_worker():
    open(f"{TOOLS}/restart.request", "w").write(datetime.datetime.now(datetime.timezone.utc).isoformat())
    log("restart-worker requested")
    print("restart requested: the worker exits once no employee turn is running (including this one), "
          "and the keep-alive task starts it again within a minute")


# ---------- feed ----------
def feed(action="status"):
    if action == "status":
        print(ps(f"$t=Get-ScheduledTask -TaskName '{FEED_TASK}'; $i=$t|Get-ScheduledTaskInfo; "
                 "'{0}, last run {1}, result {2}' -f $t.State, $i.LastRunTime, $i.LastTaskResult"))
        return
    cmd = {"run": "Start-ScheduledTask", "enable": "Enable-ScheduledTask", "disable": "Disable-ScheduledTask"}.get(action)
    if not cmd:
        sys.exit("feed: status, run, enable or disable")
    print(ps(f"{cmd} -TaskName '{FEED_TASK}' | Out-Null; (Get-ScheduledTask -TaskName '{FEED_TASK}').State"))
    log(f"feed {action}")


# ---------- review test runs ----------
def review_test(folder, runner="tests/run.luau", *args):
    base = os.path.realpath(f"{VAULT}/AI Studio/CFX-001")
    src = os.path.realpath(folder if os.path.isabs(folder) else os.path.join(base, folder))
    if not (src.startswith(base + os.sep) and os.path.isdir(src)):
        sys.exit("REFUSED: give a folder inside AI Studio/CFX-001 (e.g. 'CL-005 M2 delivery/CFX')")
    name = re.sub(r"[^A-Za-z0-9._-]", "_", os.path.relpath(src, base))[:60]
    dst = sandbox_dir(f"review-{name}")
    shutil.copytree(src, dst, dirs_exist_ok=True)       # a copy: the preserved delivery is never touched
    script = os.path.join(dst, runner)
    code, out = run([sys.executable, f"{TOOLS}/lune_guard.py", script, *args], timeout=900, cwd=dst)
    print(out[-20000:])
    print(f"(review copy kept at {dst}; exit {code})")
    log(f"review-test {name}: exit {code}")


# ---------- vault ----------
def vault_commit(message):
    if not message.strip():
        sys.exit("give a commit message")
    run(["git", "-C", VAULT, "add", "--", "AI Studio"])
    code, out = run(["git", "-C", VAULT, "commit", "-q", "-m", f"{message.strip()} (CL-004 worker)", "--", "AI Studio"])
    print(out or ("committed" if code == 0 else f"exit {code}"))
    log(f"vault-commit: exit {code}")


def main():
    if len(sys.argv) < 2 or sys.argv[1] in ("-h", "--help", "help"):
        print(__doc__); return
    cmd, args = sys.argv[1], sys.argv[2:]
    log(f"command: {' '.join(sys.argv[1:])[:200]}")
    if cmd == "status": status()
    elif cmd == "test": sys.exit(0 if test(*(args[:1] or ["all"])) else 1)
    elif cmd == "deploy" and len(args) == 1: deploy(args[0])
    elif cmd == "requests": requests()
    elif cmd == "approve" and len(args) == 1: approve(args[0])
    elif cmd == "reject" and args: reject(*args)
    elif cmd == "restart-worker": restart_worker()
    elif cmd == "feed": feed(*(args[:1] or ["status"]))
    elif cmd == "review-test" and args: review_test(*args)
    elif cmd == "vault-commit": vault_commit(" ".join(args))
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
