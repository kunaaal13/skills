#!/usr/bin/env bash
# List vendored files that changed upstream since the pinned commit. Read-only.
set -euo pipefail
cd "$(dirname "$0")/.."
check() { # repo pin prefix-regex
  local repo=$1 pin=$2 re=$3
  local head; head=$(gh api "repos/$repo/commits/main" --jq .sha)
  if [ "$head" = "$pin" ]; then echo "$repo: up to date ($pin)"; return; fi
  echo "$repo: pinned ${pin:0:7}, upstream ${head:0:7}"
  gh api "repos/$repo/compare/$pin...$head" --paginate --jq '.files[].filename' | grep -E "$re" | sed 's/^/  changed: /' || echo "  no vendored files changed"
}
SKILLS="blast-radius|interrogate|arena|create-verification-skill|maintain-verification-skill|correct|technical-writing|unslop|how|why|in-your-own-words|principle-prove-it-works|principle-fix-root-causes|principle-test-behavior-not-implementation|principle-type-system-discipline|principle-encode-lessons-in-structure|typescript-best-practices|no-prose|reflect"
check mattpocock/skills 9169c92c5e536f285f006f878095963b4afc675e '^skills/(engineering/(pr|diagnosing-bugs)|productivity/writing-for-agents)/'
check backnotprop/pstack 16c0dd4f8ba0b3a56e73216298948df6950f2d55 "^skills/($SKILLS|poteto-mode/playbooks/eval\.md)(/|$)"
