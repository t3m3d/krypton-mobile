#!/bin/sh
# Host orchestration only: compilation is exclusively through Krypton kcc.
set -eu
cd "$(dirname "$0")/.."
: "${KCC:=kcc}"
if ! command -v "$KCC" >/dev/null 2>&1; then
 echo 'BLOCKED: supply the actual Krypton compiler with KCC=/absolute/path/to/kcc' >&2
 exit 77
fi
if [ -z "${KRYPTON_ROOT:-}" ]; then
 echo 'BLOCKED: set KRYPTON_ROOT to matching Krypton checkout/install' >&2
 exit 77
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
# One entry file intentionally avoids reliance on relative import resolution.
for f in compiler/*.k runtime/*.k continuum/*.k smackui/*.k game/*.k platform/*.k services/*.k tooling/*.k; do
 sed '/^module /d' "$f" >> "$work/contracts.k"
 printf '\n' >> "$work/contracts.k"
done
case "${1:-test}" in
 test) cat tests/continuum_contracts.k tests/hardening_contracts.k tests/contracts.k > "$work/entries.k";;
 demo) cat examples/continuum_demo.k > "$work/entries.k";;
 *) echo "usage: $0 [test|demo]" >&2; exit 2;;
esac
cat "$work/entries.k" >> "$work/contracts.k"
"$KCC" "$work/contracts.k" -o "$work/contracts"
"$work/contracts"
