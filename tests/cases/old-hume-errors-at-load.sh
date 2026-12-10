#!/usr/bin/env bash
# On an editor older than the supported version the plugin errors at load,
# naming itself and the version it needs.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source ./lib.sh

# A plugin's environment is its own, so no config can stand in for
# `hume-version>=?`: the copy's check asks for a version no editor has.
PLUGIN_SOURCE="$(mktemp -d)"
sed -E 's/\(hume-version>=\? [0-9]+ [0-9]+ [0-9]+\)/(hume-version>=? 999 0 0)/' \
    "$REPO_ROOT/plugin.scm" > "$PLUGIN_SOURCE/plugin.scm"
grep -q '(hume-version>=? 999 0 0)' "$PLUGIN_SOURCE/plugin.scm"
export PLUGIN_SOURCE

start_hume_expect_load_error config/old-hume.scm "$FIXTURES_DIR/tree/scratch.txt"
wait_for "$PLUGIN_NAME"
wait_for "requires HUME $MIN_HUME_VERSION or later"
rm -rf "$PLUGIN_SOURCE"
