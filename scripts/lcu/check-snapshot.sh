#!/usr/bin/env bash

set -euo pipefail

# Report the reviewed and upstream Swagger commits and whether regeneration is needed.

repository_file=${1:?Expected the Swagger repository file path.}
repository=$(cat "$repository_file")
if [[ ! "$repository" =~ ^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$ ]]; then
  echo "::error::Expected a GitHub repository in owner/name form."
  exit 1
fi

reviewed=$(cat packages/lcu/tool/swagger.sha)

# Scope the lookup to Swagger changes so the update flag tracks the generation input.
candidate=$(gh api "repos/$repository/commits?path=lcu/swagger.json&per_page=1" --jq '.[0].sha')
if [[ ! "$candidate" =~ ^[0-9a-f]{40}$ || ! "$reviewed" =~ ^[0-9a-f]{40}$ ]]; then
  echo "::error::Expected full commit SHAs for the reviewed and upstream Swagger snapshots."
  exit 1
fi

# Record the exact checkout SHA to identify the base for any generated patch.
echo "base=$(git rev-parse HEAD)" >> "$GITHUB_OUTPUT"
echo "reviewed=$reviewed" >> "$GITHUB_OUTPUT"
echo "candidate=$candidate" >> "$GITHUB_OUTPUT"
echo "Reviewed $reviewed, upstream $candidate" >> "$GITHUB_STEP_SUMMARY"

if [[ "$candidate" == "$reviewed" ]]; then
  echo "Already at the reviewed commit." >> "$GITHUB_STEP_SUMMARY"
else
  echo "update=true" >> "$GITHUB_OUTPUT"
fi
