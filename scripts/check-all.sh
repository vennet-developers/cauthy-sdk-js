#!/bin/sh
# Every check of this repository, on this machine: what is pushed was checked
# here. The same ones are in .github/workflows/ci.yml, which is off unless the
# repository's variable CI_CHECKS is `on`.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"

# Each Node this package supports, with fnm. The installed packages are Node 22's.
on() { v=$1; shift; fnm exec --using="$v" "$@"; }
for v in 20 22 24; do
  on "$v" node -v >/dev/null || { echo "Node $v is missing: fnm install $v" >&2; exit 2; }
done

on 22 npm ci --no-audit --no-fund
echo "known vulnerabilities, from high up"
on 22 npm audit --audit-level=high
for v in 20 22 24; do
  echo "Node $v"
  on "$v" npm run typecheck
  on "$v" npm test
done
on 22 npm run check:fixtures
# Without SPEC_DIR it fetches cauthy-sdk-spec at the commit spec.lock pins.
on 22 env -u SPEC_DIR npm run check:routes
on 22 npm run check:package
