#!/usr/bin/env bash
# Runs every experiment (E1–E9), compares each result with the expected
# outcome, and writes results/summary.json. Exit code 0 only if all match.
# Usage: bash run_all.sh            (expects `hcot` 0.2.0 on PATH)
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$HERE/work"
RESULTS="$HERE/results"
rm -rf "$WORK"
mkdir -p "$WORK" "$RESULTS"
cd "$WORK"
export HCOT_LOG_FILE="$WORK/hcot_chain.log"

pass=0; fail=0; rows=()

check () {  # id, description, expected_exit, command...
  local id="$1" desc="$2" want="$3"; shift 3
  local out; out="$("$@" 2>&1)"; local got=$?
  local verdict="MATCH"; [ "$got" -eq "$want" ] || verdict="MISMATCH"
  [ "$verdict" = MATCH ] && pass=$((pass+1)) || fail=$((fail+1))
  printf '%-4s %-55s expected exit %s, got %s  [%s]\n' "$id" "$desc" "$want" "$got" "$verdict"
  printf '%s\n' "$out" | sed 's/^/       | /'
  rows+=("{\"id\":\"$id\",\"description\":\"$desc\",\"expected_exit\":$want,\"actual_exit\":$got,\"result\":\"$verdict\"}")
}

echo "== Environment =="
date -u +"%Y-%m-%dT%H:%M:%SZ"
uname -srm
python3 --version
hcot --version || { echo "hcot not installed: pip install hcot-cli==0.2.0"; exit 2; }
python3 "$HERE/scripts/make_keys.py" "$WORK" >/dev/null
printf 'release build v1\n' > app.bin
printf 'never signed\n' > unsigned.bin
echo

echo "== File signing and verification =="
check E1 "Sign a file with the signer's private key"            0 hcot sign app.bin --private-key signer_priv.pem
check E2 "Verify the signed file with the signer's public key"  0 hcot verify app.bin --public-key signer_pub.pem
printf 'injected\n' >> app.bin
check E3 "Reject the file after one line is appended"           1 hcot verify app.bin --public-key signer_pub.pem
printf 'release build v1\n' > app.bin
check E4 "Reject a valid signature checked with the wrong key"  1 hcot verify app.bin --public-key other_pub.pem
check E5 "Reject a file that has no signature"                  1 hcot verify unsigned.bin --public-key signer_pub.pem
echo

echo "== Decision log =="
check E6 "Log of the decisions above verifies as intact"        0 hcot verify-log
for mode in rewrite delete reorder; do
  cp hcot_chain.log "log_$mode.json"
done
HCOT_LOG_FILE="$WORK/log_rewrite.json" python3 "$HERE/scripts/tamper_log.py" log_rewrite.json rewrite >/dev/null
HCOT_LOG_FILE="$WORK/log_delete.json"  python3 "$HERE/scripts/tamper_log.py" log_delete.json delete >/dev/null
HCOT_LOG_FILE="$WORK/log_reorder.json" python3 "$HERE/scripts/tamper_log.py" log_reorder.json reorder >/dev/null
check E7 "Detect a decision rewritten from FAIL to PASS"        1 env HCOT_LOG_FILE="$WORK/log_rewrite.json" hcot verify-log
check E8 "Detect a deleted log entry"                           1 env HCOT_LOG_FILE="$WORK/log_delete.json" hcot verify-log
check E9 "Detect two log entries swapped"                       1 env HCOT_LOG_FILE="$WORK/log_reorder.json" hcot verify-log
echo

total=$((pass+fail))
echo "== Summary: $pass of $total experiments matched the expected outcome =="
{
  echo "{"
  echo "  \"hcot_version\": \"$(hcot --version | awk '{print $2}')\","
  echo "  \"python\": \"$(python3 --version | awk '{print $2}')\","
  echo "  \"platform\": \"$(uname -sm)\","
  echo "  \"run_utc\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\","
  echo "  \"matched\": $pass, \"total\": $total,"
  echo "  \"experiments\": ["
  for i in "${!rows[@]}"; do
    sep=","; [ "$i" -eq $(( ${#rows[@]} - 1 )) ] && sep=""
    echo "    ${rows[$i]}$sep"
  done
  echo "  ]"
  echo "}"
} > "$RESULTS/summary.json"
echo "Wrote results/summary.json"
[ "$fail" -eq 0 ]
