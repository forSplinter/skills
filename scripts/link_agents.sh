#!/usr/bin/env bash
#
# Link (or copy) every custom agent of this pack into ~/.copilot/agents, so the
# roles are selectable in every workspace, not only in this repository.
#
set -euo pipefail
. "$(dirname "$0")/_pack.sh"

pack_kind=agents
pack_src_dir="$REPO_ROOT/agents"
pack_marker=".agent.md"
pack_default_target="${COPILOT_AGENTS_DIR:-$HOME/.copilot/agents}"

pack_run "$@"
