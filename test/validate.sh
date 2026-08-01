#!/usr/bin/env bash
# Validates the Mason package constraints that actually cause silent breakage.
set -uo pipefail
cd "$(dirname "$0")/.."

VALID_CATEGORIES="Compiler DAP Formatter LSP Linter Runtime"
fail=0
err() { echo "FAIL: $*" >&2; fail=1; }

shopt -s nullglob
pkgs=(packages/*/package.yaml)
[ ${#pkgs[@]} -gt 0 ] || { err "no package definitions under packages/"; exit 1; }

for f in "${pkgs[@]}"; do
  dir_name="$(basename "$(dirname "$f")")"
  json="$(yq -o=json '.' "$f")" || { err "$f: YAML parse error"; continue; }

  name="$(jq -r '.name // ""' <<<"$json")"
  [ "$name" = "$dir_name" ] || err "$f: name '$name' != directory '$dir_name'"

  for key in name description homepage licenses categories source bin; do
    jq -e "has(\"$key\")" <<<"$json" >/dev/null || err "$f: missing required key '$key'"
  done

  purl="$(jq -r '.source.id // ""' <<<"$json")"
  [[ "$purl" == pkg:npm/* ]] || err "$f: source.id '$purl' is not a pkg:npm purl"
  [[ "$purl" != *"@informalsystems"* ]] || err "$f: source.id must encode '@' as %40 (got '$purl')"
  [[ "${purl#pkg:npm/}" == *@* ]] || err "$f: source.id '$purl' has no @version component"

  while read -r cat; do
    [ -n "$cat" ] || continue
    grep -qw -- "$cat" <<<"$VALID_CATEGORIES" || err "$f: category '$cat' not in: $VALID_CATEGORIES"
  done < <(jq -r '.categories[]?' <<<"$json")
done

[ "$fail" -eq 0 ] && echo "PASS: ${#pkgs[@]} package(s) valid"
exit "$fail"
