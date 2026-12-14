#!/usr/bin/env bash

set -euo pipefail

# Prepare the generated client and its matching Swagger pin in the checkout.

# Advance the pin only after the client patch applies.
git apply --include="$GENERATED/*" "$RUNNER_TEMP/client.patch"
echo "$CANDIDATE" > packages/lcu/tool/swagger.sha
