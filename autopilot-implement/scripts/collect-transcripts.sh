#!/usr/bin/env bash
# Copy the harness transcripts of one Autopilot run into its run folder.
#
# Claude Code and Codex prune old transcripts, so the run record keeps its own
# copies. Every subagent brief names the run folder, so a transcript belongs to
# the run when it mentions that folder. Rerunning refreshes the copies.
#
# Usage: collect-transcripts.sh <run-folder>
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 <run-folder>" >&2
  exit 2
fi

run_dir=$(cd "$1" && pwd)
marker="$run_dir/task.md"
if [ ! -f "$marker" ]; then
  echo "error: $marker is missing; is this a run folder?" >&2
  exit 1
fi

# Match the folder however a brief spelled it: absolute, or starting with `~`.
needle=".autopilot/runs/$(basename "$(dirname "$run_dir")")/$(basename "$run_dir")"
dest="$run_dir/transcripts"
copied=0

collect() {
  local harness=$1 root=$2 file rel
  [ -d "$root" ] || return 0
  # Transcripts written since the run began; a run touches no older file.
  while IFS= read -r file; do
    rel=${file#"$root"/}
    mkdir -p "$(dirname "$dest/$harness/$rel")"
    cp -p "$file" "$dest/$harness/$rel"
    echo "$harness/$rel"
    copied=$((copied + 1))
  done < <(find "$root" -name '*.jsonl' -newer "$marker" -exec grep -lF -- "$needle" {} + 2>/dev/null || true)
}

collect claude "$HOME/.claude/projects"
collect codex "$HOME/.codex/sessions"

echo "copied $copied transcript(s) into $dest"
