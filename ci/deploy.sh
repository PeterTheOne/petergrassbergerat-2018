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

# Build into a dedicated dir, NOT _site/ — a running `jekyll serve --watch`
# also writes _site/de (with a localhost url) and would otherwise clobber the
# deploy build mid-run.
BUILD=".deploy"
echo "==> Building de + en into $BUILD/"
bundle exec jekyll build --config _config.yml,_config_de.yml --destination "$BUILD/de"
bundle exec jekyll build --config _config.yml,_config_en.yml --destination "$BUILD/en"

echo "==> Deploying de -> $REMOTE:$BASE/de/ ${DRY}"
rsync "${RSYNC_OPTS[@]}" ${DRY:+$DRY} "$BUILD/de/" "$REMOTE:$BASE/de/"

echo "==> Deploying en -> $REMOTE:$BASE/en/ ${DRY}"
rsync "${RSYNC_OPTS[@]}" ${DRY:+$DRY} "$BUILD/en/" "$REMOTE:$BASE/en/"

echo "==> Done${DRY:+ (dry-run, nothing uploaded)}"
