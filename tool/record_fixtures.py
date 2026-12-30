#!/usr/bin/env python3
"""Records real IPWho.org replies as test fixtures.

Needs a key in IPWHO_API_KEY or in the file named by IPWHO_API_KEY_FILE. The key is
only sent in the X-API-Key header; fixtures hold the request path and the reply only.
"""
import json, os, sys, urllib.request, urllib.error, urllib.parse

here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "..", "test", "fixtures")
key = os.environ.get("IPWHO_API_KEY") or open(os.environ["IPWHO_API_KEY_FILE"]).read().strip()
os.makedirs(out, exist_ok=True)

def q(ips):  # path segment for a bulk list: commas stay literal
    return ",".join(urllib.parse.quote(i, safe="") for i in ips)

cases = [
    ("lookup-8.8.8.8", "/ip/8.8.8.8", key),
    ("lookup-1.1.1.1", "/ip/1.1.1.1", key),
    ("lookup-ipv6", "/ip/" + urllib.parse.quote("2606:4700:4700::1111", safe=""), key),
    ("lookup-fields", "/ip/8.8.8.8?" + urllib.parse.urlencode({"get": "geoLocation,connection"}), key),
    ("lookup-reserved", "/ip/10.0.0.1", key),
    ("lookup-bad-key", "/ip/8.8.8.8", "invalid-key"),
    ("bulk-ok", "/bulk/" + q(["8.8.8.8", "1.1.1.1"]), key),
    ("bulk-mixed", "/bulk/" + q(["8.8.8.8", "10.0.0.1"]), key),
]
for name, path, k in cases:
    req = urllib.request.Request("https://api.ipwho.org" + path, headers={"X-API-Key": k, "Accept": "application/json", "User-Agent": "ipwho-dart-fixture-recorder"})
    try:
        r = urllib.request.urlopen(req, timeout=20); status, text = r.status, r.read().decode()
    except urllib.error.HTTPError as e:
        status, text = e.code, e.read().decode()
    if key in text:
        sys.exit("key found in a reply; not saving")
    body = json.loads(text)
    with open(os.path.join(out, name + ".json"), "w") as f:
        json.dump({"path": path, "status": status, "body": body}, f, indent=2, ensure_ascii=False); f.write("\n")
    print(name, status)
