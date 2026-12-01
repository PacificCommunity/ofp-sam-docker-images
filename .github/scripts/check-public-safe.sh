#!/usr/bin/env bash
# Check an image folder before it is built and published.
#   .github/scripts/check-public-safe.sh <image-folder>
# Exit 1 when the build context holds secrets or bakes credentials into the
# image. Data files only produce a warning, unless listed in PUBLIC_DATA.
# A folder with a .private-image file is meant to stay private: data files
# are allowed there, secrets are still refused.
set -euo pipefail
dir="${1:?usage: check-public-safe.sh <image-folder>}"
[ -f "$dir/Dockerfile" ] || { echo "$dir: no Dockerfile"; exit 1; }
fail=0
private=0; [ -f "$dir/.private-image" ] && private=1

# Files that should never be in a build context.
secret_files=$(find "$dir" -type f \( -name '.env' -o -name '*.pem' -o -name '*.key' -o -name 'id_rsa*' \
  -o -name 'id_ed25519*' -o -name '*.p12' -o -name '*.pfx' -o -name '.Renviron' -o -name '.netrc' \
  -o -name '.git-credentials' -o -name 'credentials*' -o -name '*.kdbx' \) 2>/dev/null || true)
if [ -n "$secret_files" ]; then
  echo "::error::$dir contains files that look like secrets:"; echo "$secret_files"; fail=1
fi

# Tokens and private keys inside text files (skip large binaries).
hits=$(find "$dir" -type f -size -5M -print0 | xargs -0 grep -IlE \
  'ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|xox[bpa]-[A-Za-z0-9-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----' \
  2>/dev/null || true)
if [ -n "$hits" ]; then
  echo "::error::$dir has files containing tokens or private keys:"; echo "$hits"; fail=1
fi

# Credentials passed as ARG/ENV end up in the image history.
if grep -nE '^\s*(ARG|ENV)\s+[A-Za-z_]*(TOKEN|PAT|PASSWORD|SECRET|API_KEY)[A-Za-z_]*(\s|=|$)' "$dir/Dockerfile"; then
  echo "::error::$dir/Dockerfile passes a credential with ARG/ENV. Use a BuildKit secret instead: RUN --mount=type=secret,id=github_pat ..."
  fail=1
fi

# Data files: warn (public images must not carry confidential data).
if [ "$private" = 0 ]; then
  data=$(find "$dir" -type f \( -iname '*.csv' -o -iname '*.rds' -o -iname '*.rdata' -o -iname '*.rda' \
    -o -iname '*.xlsx' -o -iname '*.xls' -o -iname '*.sqlite' -o -iname '*.db' -o -iname '*.parquet' \
    -o -iname '*.frq' -o -iname '*.tag' -o -iname '*.par' -o -iname '*.ini' \) 2>/dev/null || true)
  if [ -n "$data" ] && [ -f "$dir/PUBLIC_DATA" ]; then
    data=$(echo "$data" | while read -r f; do grep -qxF "${f#"$dir"/}" "$dir/PUBLIC_DATA" || echo "$f"; done)
  fi
  if [ -n "$data" ]; then
    echo "::warning::$dir contains data files that will be public. Remove them, or list them in $dir/PUBLIC_DATA if they are meant to be public:"
    echo "$data"
  fi
fi

[ "$fail" = 0 ] && echo "$dir: public-safety check passed"
exit "$fail"
