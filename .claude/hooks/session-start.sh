#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

cd "$CLAUDE_PROJECT_DIR"

export PATH="/opt/rbenv/shims:$PATH"
echo 'export PATH="/opt/rbenv/shims:$PATH"' >> "$CLAUDE_ENV_FILE"

# The container has no locale installed, so Ruby defaults to US-ASCII and
# crashes reading any UTF-8 file (post front matter, HTML content). C.utf8
# is always available without installing a locale package.
export LANG=C.utf8
echo 'export LANG=C.utf8' >> "$CLAUDE_ENV_FILE"

bundle config set --local path 'vendor/bundle'
bundle install
