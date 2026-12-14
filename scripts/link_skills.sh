#!/usr/bin/env bash
#
# Link (or copy) every skill of this pack into ~/.copilot/skills, so the pack
# is available in every workspace.
#
set -euo pipefail
. "$(dirname "$0")/_pack.sh"

pack_kind=skills
pack_src_dir="$REPO_ROOT/skills"
pack_marker="SKILL.md"
pack_default_target="${COPILOT_SKILLS_DIR:-$HOME/.copilot/skills}"

pack_run "$@"
