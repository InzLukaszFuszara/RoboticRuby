#!/usr/bin/env bash
# Runs the packaged launcher and records the verification for one platform.
#   packaging/run-diagnostics.sh <asset> <report-dir>
# NEURALRUBY_EXECUTABLE and RLEARNINGRUBY_EXECUTABLE name the peer packages when available.
# verification.json is "verified" when both peers pass, "blocked" when a peer is missing,
# has an unsupported version or cannot start, and "failed" otherwise.
set -uo pipefail

asset=$1
dir=$2
mkdir -p "$dir"
now() { date +%s%N; }
die() { echo "run-diagnostics: $*" >&2; exit 1; }

# The package itself must work without peers.
start=$(now)
"$asset" version > "$dir/version.json" || die "version failed"
package_startup_ns=$(( $(now) - start ))
"$asset" simulate > "$dir/simulate.json" || die "simulate failed"
jq -e '.status == "ok" and ([.scenarios[].passed] == [true, true])' "$dir/simulate.json" > /dev/null ||
  die "simulate reported unexpected results"
env -u NEURALRUBY_EXECUTABLE "$asset" compatibility > "$dir/missing-variable.stdout" 2> "$dir/missing-variable.stderr"
status=$?
[ "$status" -eq 3 ] && grep -q 'MissingExecutable' "$dir/missing-variable.stderr" && [ ! -s "$dir/missing-variable.stdout" ] ||
  die "missing NEURALRUBY_EXECUTABLE returned $status instead of the named error with status 3"

results='{}'
for command in compatibility benchmark; do
  start=$(now)
  "$asset" "$command" --report "$dir/$command.json" > /dev/null 2> "$dir/$command.stderr"
  status=$?
  elapsed=$(( $(now) - start ))
  results=$(jq --arg c "$command" --argjson s "$status" --argjson e "$elapsed" --slurpfile r "$dir/$command.json" \
    '.[$c] = {exit_status: $s, wall_ns: $e, status: $r[0].status, error: $r[0].error, message: $r[0].message}' \
    <<< "$results")
done

jq -n --arg asset "$(basename "$asset")" --arg sha256 "$(sha256sum "$asset" | cut -d' ' -f1)" \
  --arg neuralruby "${NEURALRUBY_EXECUTABLE:-}" --arg rlearningruby "${RLEARNINGRUBY_EXECUTABLE:-}" \
  --argjson startup "$package_startup_ns" --argjson results "$results" \
  --slurpfile version "$dir/version.json" --slurpfile compatibility "$dir/compatibility.json" '
  def outcome: if all($results[]; .exit_status == 0) then "verified"
    elif any($results[]; .exit_status == 3 or .exit_status == 4) then "blocked" else "failed" end;
  {asset: $asset, sha256: $sha256, platform: $version[0].platform, ruby: $version[0].ruby,
   package_startup_ns: $startup, peers: {neuralruby: $neuralruby, rlearningruby: $rlearningruby},
   versions: ($compatibility[0].versions // {roboticruby: $version[0].version}),
   results: $results, verification: outcome}' > "$dir/verification.json"
cat "$dir/verification.json"
