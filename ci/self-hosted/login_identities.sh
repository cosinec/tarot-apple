#!/usr/bin/env bash
# Lists valid code-signing identities currently available in the self-hosted runner's login keychain.
set -euo pipefail

if [ "$(uname -s)" != "Darwin" ]; then
  echo "login_identities.sh only runs on macOS." >&2
  exit 0
fi

security find-identity -v -p codesigning "${HOME}/Library/Keychains/login.keychain-db" 2>/dev/null || \
  security find-identity -v -p codesigning
