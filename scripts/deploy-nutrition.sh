#!/usr/bin/env bash
#
# Publish the nutrition day plans to https://nutrition.stebel.kim.
#
# Only copies files. Caddy serves the folder straight from disk, through a
# directory bind mount, which sees new files as they land: nothing needs
# rebuilding, reloading or restarting, and nothing else on the server is
# touched. So this is safe to run after every change to a page, and it is
# what the nutrition repo's plan-day skill runs. The full ./scripts/deploy.sh
# runs it too.
#
# Only the generated HTML and its favicon go up: the .txt day files beside
# them are not for publishing. --delete, so a page removed locally also stops
# being served.
#
# Usage: ./scripts/deploy-nutrition.sh [pages-dir]   (default ../nutrition/days)
#
# Works from any directory. Credentials come from ./prod-env, as for deploy.sh.

set -euo pipefail

cd "$(dirname "$0")/.."

ENV_FILE=prod-env
NUTRITION_DIR=${1:-../nutrition/days}
REMOTE_DIR=/home/outliner
SSH_OPTS=(-o StrictHostKeyChecking=accept-new -o ConnectTimeout=15)

if [[ ! -f $ENV_FILE ]]; then
  echo "Missing $PWD/$ENV_FILE." >&2
  exit 1
fi
if [[ ! -f $NUTRITION_DIR/index.html ]]; then
  echo "No pages to publish: $NUTRITION_DIR/index.html not found." >&2
  exit 1
fi

field() { sed -n "s/^$1:[[:space:]]*//p" "$ENV_FILE" | head -1; }
HOST=$(field ip)
USER=$(field user)
# Exported, not passed on a command line, so it never shows up in `ps`.
SSHPASS=$(field password)
export SSHPASS

echo "==> Publishing nutrition pages from $NUTRITION_DIR"
sshpass -e ssh "${SSH_OPTS[@]}" "$USER@$HOST" "mkdir -p $REMOTE_DIR/nutrition"
# Capture the output before filtering it: piped straight into the filter, a
# failed rsync printed nothing it recognised and so reported "nothing changed".
if ! out=$(sshpass -e rsync -az --delete --chmod=D755,F644 --itemize-changes \
  --include '*.html' --include 'favicon.svg' --exclude '*' \
  -e "ssh ${SSH_OPTS[*]}" \
  "$NUTRITION_DIR/" "$USER@$HOST:$REMOTE_DIR/nutrition/" 2>&1); then
  sed 's/^/    /' <<<"$out" >&2
  echo "Upload failed, so the site was not updated." >&2
  if grep -q -- '--chmod' <<<"$out"; then
    echo "This rsync does not support --chmod (macOS's built-in one doesn't): brew install rsync" >&2
  fi
  exit 1
fi
{ grep -E '^(<f|\*deleting)' <<<"$out" || echo "nothing changed"; } | sed 's/^/    /'
echo "    https://nutrition.stebel.kim"
