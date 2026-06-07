#!/usr/bin/env bash
# Build both languages and rsync them to the shared-hosting webroot.
#
#   ./ci/deploy.sh --dry-run   # show what would change, upload nothing
#   ./ci/deploy.sh             # build + deploy for real
#
# petergrassberger.at  -> public_html/petergrassberger/de/
# petergrassberger.com -> public_html/petergrassberger/en/
#
# `uploads/` lives only on the server (old images + favicon) and is
# excluded from --delete so it is never touched.
set -euo pipefail

REMOTE="graznews"                       # SSH alias (~/.ssh/config: host, port 222, user, key)
BASE="public_html/petergrassberger"
DRY=""
[ "${1:-}" = "--dry-run" ] && DRY="--dry-run"

RSYNC_OPTS=(-avz --delete --exclude='/uploads/' --exclude='/.well-known/')

echo "==> Building de + en"
bundle exec jekyll build --config _config.yml,_config_de.yml
bundle exec jekyll build --config _config.yml,_config_en.yml

echo "==> Deploying de -> $REMOTE:$BASE/de/ $DRY"
rsync "${RSYNC_OPTS[@]}" $DRY _site/de/ "$REMOTE:$BASE/de/"

echo "==> Deploying en -> $REMOTE:$BASE/en/ $DRY"
rsync "${RSYNC_OPTS[@]}" $DRY _site/en/ "$REMOTE:$BASE/en/"

echo "==> Done${DRY:+ (dry-run, nothing uploaded)}"
