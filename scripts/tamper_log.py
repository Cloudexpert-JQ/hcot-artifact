"""Tamper with an HCoT decision log in one of three ways, for experiments E6–E8.

usage: tamper_log.py LOGFILE {rewrite|delete|reorder}
  rewrite  change block 2's recorded status (e.g. FAIL -> PASS)
  delete   remove block 1
  reorder  swap blocks 1 and 2
"""
import json
import sys

path, mode = sys.argv[1], sys.argv[2]
with open(path) as f:
    chain = json.load(f)
if len(chain) < 3:
    sys.exit("need at least 3 blocks (genesis + 2 decisions)")

if mode == "rewrite":
    old = chain[2]["data"]["status"]
    chain[2]["data"]["status"] = "PASS" if old == "FAIL" else "FAIL"
    print(f"block 2 status changed {old} -> {chain[2]['data']['status']}")
elif mode == "delete":
    del chain[1]
    print("block 1 deleted")
elif mode == "reorder":
    chain[1], chain[2] = chain[2], chain[1]
    print("blocks 1 and 2 swapped")
else:
    sys.exit(f"unknown mode {mode}")

with open(path, "w") as f:
    json.dump(chain, f, indent=2)
