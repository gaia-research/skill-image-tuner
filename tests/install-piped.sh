#!/usr/bin/env bash
#
# Regression check: install.sh must work when piped into bash (BASH_SOURCE unset)
# under `set -u`. Offline: curl is stubbed to copy from this checkout; HOME and
# the target live in a mktemp dir.
#
# Usage: tests/install-piped.sh [path/to/install.sh]   (default: ./install.sh)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALLER="${1:-$ROOT/install.sh}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

mkdir -p "$TMP/bin" "$TMP/home" "$TMP/work"
cat > "$TMP/bin/curl" <<STUB
#!/usr/bin/env bash
# Offline stub: args are "-fsSL <url> -o <dest>"; serve the file from the checkout.
url="\$2"; dest="\$4"
cp "$ROOT/\${url##*/}" "\$dest"
STUB
chmod +x "$TMP/bin/curl"

rc=0
(cd "$TMP/work" && HOME="$TMP/home" PATH="$TMP/bin:$PATH" \
  bash -s -- -y -t "$TMP/target" < "$INSTALLER" >"$TMP/out" 2>"$TMP/err") || rc=$?

fail=0
if [ "$rc" -ne 0 ]; then echo "FAIL: installer exited $rc"; fail=1; fi
if grep -q 'unbound variable' "$TMP/err"; then
  echo "FAIL: 'unbound variable' on stderr:"; cat "$TMP/err"; fail=1
fi
for f in SKILL.md image_tuner.py README.md powered-by-gaia.svg; do
  [ -f "$TMP/target/image-tuner/$f" ] || { echo "FAIL: missing installed file $f"; fail=1; }
done
[ "$fail" -eq 0 ] && echo "PASS: piped install clean ($INSTALLER)"
exit "$fail"
