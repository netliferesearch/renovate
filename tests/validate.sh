#!/usr/bin/env bash
# Validate the preset, the runner config and the workflow. Run from the repo root.
set -euo pipefail
cd "$(dirname "$0")/.."
npx --yes --package renovate@44 -- renovate-config-validator --strict default.json
RENOVATE_CONFIG_FILE=config.js npx --yes --package renovate@44 -- renovate-config-validator --strict
actionlint .github/workflows/renovate.yml
# The CI author that craft-ci uses for project config commits must be ignored by Renovate,
# otherwise the branch counts as modified by a human and is never automerged.
grep -q '"craft-ci@netlife.no"' default.json
# Releases that need a newer PHP than a site runs must be filtered out, otherwise Renovate pushes a
# branch with a stale composer.lock. The preset must not set a PHP version: it would override the one
# each site declares in require.php. PHP itself must stay out of the update groups.
jq -e '.constraintsFiltering == "strict" and (has("constraints") | not)' default.json >/dev/null
jq -e 'any(.packageRules[]; .matchDepNames == ["php"] and .enabled == false)' default.json >/dev/null
echo "validate: ok"
