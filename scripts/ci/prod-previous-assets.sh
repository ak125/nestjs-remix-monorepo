#!/usr/bin/env bash
#
# PROD — keep the scripts of the version being replaced, for 48 h.
#
# WHY: Cloudflare keeps a /pieces/ page up to 26 h (s-maxage 24 h, then
# stale-while-revalidate 2 h). That page names the /assets/ files of the version
# that rendered it; they only exist in that version's image. Without them the
# page shows but does not react.
#
# WHAT: copies /assets/ out of the running container into ./previous-assets,
# mounted read-only in the app (docker-compose.prod.yml), which serves it after
# its own files (backend/src/config/static-assets.ts).
#   * The 48 h run from the replacement: a kept file still served is renewed.
#   * The version in line is never at risk: it is served from its image.
#   * A name already kept is never replaced by a different content.
#   * Bounded: files replaced more than 48 h ago are deleted here, at each deploy,
#     and nothing is added past PREVIOUS_ASSETS_MAX_MB (one version: about 4 MB).
#   * No container (first deploy of a host): nothing to keep, success.
# On failure nothing is added; the caller warns and goes on: a deploy must not
# depend on it.
#
# Run from the PROD compose directory (~/production), before the app is stopped.
# Optional env:
#   PROD_CONTAINER          (default nestjs-remix-monorepo-prod)
#   PREVIOUS_ASSETS_MAX_MB  (default 500)
set -euo pipefail

CONTAINER="${PROD_CONTAINER:-nestjs-remix-monorepo-prod}"
MAX_MB="${PREVIOUS_ASSETS_MAX_MB:-500}"
KEPT="previous-assets"
KEEP_MINUTES=2880

# First: compose would otherwise create the mount point, owned by root.
mkdir -p "$KEPT"
chmod 755 "$KEPT"

if ! docker inspect --format='{{.Id}}' "$CONTAINER" >/dev/null 2>&1; then
  echo "ℹ️ No container $CONTAINER: no previous scripts to keep."
  exit 0
fi

INCOMING=$(mktemp -d "$KEPT.XXXXXX")
trap 'rm -rf "$INCOMING"' EXIT
docker cp "$CONTAINER:/app/frontend/build/client/assets" "$INCOMING" >/dev/null

find "$KEPT" -maxdepth 1 -type f -mmin "+$KEEP_MINUTES" -delete

SIZE_MB=$(du -smc "$KEPT" "$INCOMING" | awk 'END { print $1 }')
if [ "$SIZE_MB" -gt "$MAX_MB" ]; then
  echo "❌ Previous scripts would take $SIZE_MB MB (limit $MAX_MB MB): nothing added."
  exit 1
fi

for FILE in "$INCOMING"/assets/*; do
  [ -f "$FILE" ] || continue
  NAME=$(basename "$FILE")
  if [ ! -e "$KEPT/$NAME" ]; then
    chmod 644 "$FILE"
    touch "$FILE"
    mv "$FILE" "$KEPT/$NAME"
  elif cmp -s "$FILE" "$KEPT/$NAME"; then
    touch "$KEPT/$NAME"
  else
    echo "::warning::$NAME is already kept with a different content: first one left in place."
  fi
done

echo "✅ Previous scripts kept: $(find "$KEPT" -maxdepth 1 -type f | wc -l) files, $(du -sm "$KEPT" | cut -f1) MB."
