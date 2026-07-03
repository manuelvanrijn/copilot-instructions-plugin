#!/bin/bash
# Shared wrapper for all Claude Code hook events. Usage: hook.sh <subcommand> [flags...]
set -euo pipefail
cmd="$1"
shift
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
cat > "$tmp"
STATE_DIR="${CLAUDE_PLUGIN_DATA:-${CLAUDE_PLUGIN_ROOT}/hooks/state}"
node "${CLAUDE_PLUGIN_ROOT}/hooks/scripts/instructions.cjs" "$cmd" \
  --project-dir "$CLAUDE_PROJECT_DIR" \
  --state-dir "$STATE_DIR" \
  --input-file "$tmp" \
  "$@"
