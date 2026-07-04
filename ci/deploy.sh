#!/usr/bin/env bash
# Build both languages and rsync them to the shared-hosting webroot.
#
#   ./ci/deploy.sh             # build + deploy (overlay: never deletes remote files)
#   ./ci/deploy.sh --dry-run   # show what would change, upload nothing
#   ./ci/deploy.sh --clean     # also delete remote files missing locally
#                              #   (keeps uploads/); use to remove old projects/blog
#
# petergrassberger.at  -> public_html/petergrassberger/de/
# petergrassberger.com -> public_html/petergrassberger/en/
#
# Default is overlay (no --delete): old pages stay reachable, just unlinked.
# `uploads/` lives only on the server and is always preserved.
set -euo pipefail

REMOTE="graznews"                       # SSH alias (~/.ssh/config: host, port 222, user, key)
BASE="public_html/petergrassberger"

RSYNC_OPTS=(-avz)
DRY=""
for a in "$@"; do
  case "$a" in
    --dry-run) DRY="--dry-run" ;;
    --clean)   RSYNC_OPTS+=(--delete --exclude='/uploads/' --exclude='/.well-known/') ;;
    *) echo "unknown option: $a" >&2; exit 1 ;;
  esac
done

echo "==> Building de + en"
bundle exec jekyll build --config _config.yml,_config_de.yml
bundle exec jekyll build --config _config.yml,_config_en.yml

echo "==> Deploying de -> $REMOTE:$BASE/de/ ${DRY}"
rsync "${RSYNC_OPTS[@]}" ${DRY:+$DRY} _site/de/ "$REMOTE:$BASE/de/"

echo "==> Deploying en -> $REMOTE:$BASE/en/ ${DRY}"
rsync "${RSYNC_OPTS[@]}" ${DRY:+$DRY} _site/en/ "$REMOTE:$BASE/en/"

echo "==> Done${DRY:+ (dry-run, nothing uploaded)}"
