#!/usr/bin/env bash

set -euo pipefail

# Render the comparison link and snapshot details for the PR body.

repository_file=${1:?Expected the Swagger repository file path.}
repository=$(cat "$repository_file")

# The pipe delimiter lets sed substitute owner/name without escaping the slash.
sed -e "s|@REPOSITORY@|$repository|g" \
  -e "s/@REVIEWED@/$REVIEWED/g" \
  -e "s/@CANDIDATE@/$CANDIDATE/g" \
  scripts/lcu/update-pr-body.md > "$RUNNER_TEMP/lcu-pr-body.md"
