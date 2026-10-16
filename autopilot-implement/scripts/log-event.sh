#!/usr/bin/env bash
# Append one timestamped event to an Autopilot run's run.md.
#
# The message comes from stdin, so any text, Cyrillic and quotes included, passes
# through unchanged when it is written as a quoted heredoc:
#
#   log-event.sh <run-folder> <phase> <<'EOF'
#   implementer spawned; plan due in plan-v1.md
#   EOF
#
# Usage: log-event.sh <run-folder> <phase>
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: $0 <run-folder> <phase>  (message on stdin)" >&2
  exit 2
fi

run_md="$1/run.md"
if [ ! -f "$1/task.md" ]; then
  echo "error: $1/task.md is missing; is this a run folder?" >&2
  exit 1
fi

message=$(cat)
if [ -z "$message" ]; then
  echo "error: empty message" >&2
  exit 2
fi

# Multi-line messages stay one event: continuation lines are indented under it.
printf '%s %s: %s\n' "$(date -Iseconds)" "$2" "${message//$'\n'/$'\n  '}" >> "$run_md"
