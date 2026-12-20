#!/usr/bin/env python3
"""GitHub helper: cache writes, rate limiting and network fallback (no network)."""
import http.client
import importlib.util
import os
import sys
import tempfile
from unittest.mock import patch

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("gh", os.path.join(HERE, "..", "qml", "widgets", "github", "github.py"))
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
fails, calls = 0, []


def ok(name, cond, val=None):
    global fails
    fails += 0 if cond else 1
    print("ok  " if cond else "FAIL", name, "" if cond else val)


def good(user):
    calls.append(user)
    return g.finish(user, [{"d": "2026-01-01", "c": 1, "l": 1}], 1, "public")


def limited(user):
    calls.append(user)
    raise g.Problem("ratelimit")


g.shutil.which = lambda _: None
public = g.from_public
sys.argv = ["github.py", "someone"]
tmp = tempfile.mkdtemp()
blocker = os.path.join(tmp, "file"); open(blocker, "w").close()
g.CACHE, g.from_public = os.path.join(blocker, "x"), good
try:
    r = g.main()
except OSError as e:
    r = {"state": str(e)}
ok("unwritable cache: the fetched data is still returned", r["state"] == "ok", r)
g.CACHE, g.from_public = os.path.join(tmp, "c"), limited
del calls[:]
a, b = g.main(), g.main()
ok("after 'rate limited' the next call makes no request", len(calls) == 1 and a["error"] == b["error"] == "ratelimit", (calls, a, b))

g.CACHE, g.from_public = os.path.join(tmp, "network"), public
cached = g.finish("someone", [{"d": "2026-01-01", "c": 1, "l": 1}], 1, "public")
cached["fetched"] = 0
g.write_json(os.path.join(g.CACHE, "github-someone.json"), cached)
for error in (http.client.IncompleteRead(b"partial", 10), http.client.RemoteDisconnected()):
    with patch.object(g.urllib.request, "urlopen", side_effect=error) as request:
        try:
            result = g.main()
        except http.client.HTTPException as e:
            result = repr(e)
    ok(type(error).__name__ + ": returns the cached contributions as stale",
       request.call_count == 1 and result == dict(cached, stale=True), result)

sys.exit(1 if fails else 0)
