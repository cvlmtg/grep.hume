#!/usr/bin/env bash
# Past the command's name, the `:` line's help shows how its pattern is
# written.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
source ./lib.sh

start_hume config/fake.scm "$FIXTURES_DIR/tree/scratch.txt" \
    PROGRAM="$FIXTURES_DIR/bin/fakegrep" FORMAT=vimgrep-null

send ":grep "
wait_for ":grep [<pattern>]"
