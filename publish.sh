#!/usr/bin/env bash
# Publish the CV to https://cv.pelenitsyn.site (Cloudflare, see wrangler.jsonc).
#
#     ./publish.sh        build with nix, then publish: needs nothing of GitHub
#     ./publish.sh DIR    publish the files already built in DIR, as CI does
#
# The Cloudflare token is $CLOUDFLARE_API_TOKEN or, failing that, the file below.
# A deploy replaces the site whole or not at all, so a failed one leaves the
# CV that was there.
set -euo pipefail
cd "$(dirname "$0")"

url=https://cv.pelenitsyn.site
files=(cv.pdf cv-teaching-first.pdf cv.txt)
token_file=~/.config/cloudflare/family-tree.token

if [ -z "${CLOUDFLARE_API_TOKEN:-}" ]; then
  CLOUDFLARE_API_TOKEN=$(tr -d '\n' < "$token_file")
fi
export CLOUDFLARE_API_TOKEN WRANGLER_SEND_METRICS=false

built=${1:-$(nix-build --no-out-link)}

# Outside the repo: default.nix takes the whole directory as its source.
site=$(mktemp -d)
trap 'rm -rf "$site"' EXIT
for f in "${files[@]}"; do
  [ -s "$built/$f" ] || { echo "publish.sh: $built/$f is missing or empty" >&2; exit 1; }
  install -m 644 "$built/$f" "$site/$f"
done
echo '/ /cv.pdf 302' > "$site/_redirects"
printf '/cv.txt\n  Content-Type: text/plain; charset=utf-8\n' > "$site/_headers"

nix-shell -p wrangler --run "wrangler deploy --assets '$site'"

# Read back what is live now; a new version can take a few seconds to show.
# The address is asked of 1.1.1.1, not of this machine's own cache.
for f in "${files[@]}"; do
  for _ in $(seq 1 12); do
    curl -fsS --doh-url https://1.1.1.1/dns-query "$url/$f" 2>/dev/null | cmp -s - "$site/$f" && { echo "live: $url/$f"; continue 2; }
    sleep 5
  done
  echo "publish.sh: $url/$f is not the file just published" >&2
  exit 1
done
