#!/usr/bin/env bash

set -euo pipefail

# Produce a patch when regeneration changes the client.

# Include newly generated files and stale files removed by regeneration in the patch.
git add -A -- "$GENERATED"

# A newer Swagger snapshot can produce identical client code.
if git diff --cached --quiet -- "$GENERATED"; then
  echo "Generated output is unchanged. Keeping the reviewed pin." >> "$GITHUB_STEP_SUMMARY"
else
  git diff --cached --binary -- "$GENERATED" > "$RUNNER_TEMP/client.patch"
  echo "changed=true" >> "$GITHUB_OUTPUT"
fi
