#!/usr/bin/env bash
#
# One entry point: install the skills and the agents into the Copilot personal
# directories, then verify what landed.
#
set -euo pipefail

SCRIPT=${0##*/}
REPO_ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
readonly SCRIPT REPO_ROOT

DIR_ARGS=()
AGENT_LINK_ARGS=()
AGENT_ARGS=()
LINK_ARGS=()
DRY_RUN=0

usage() {
	cat <<EOF
Usage: $SCRIPT [options]

Install the pack: skills into ~/.copilot/skills, agents into ~/.copilot/agents,
then list_skills.sh --check.

Options:
  -d, --dir PATH   skills target (default: \$COPILOT_SKILLS_DIR, else ~/.copilot/skills)
  -a, --agents-dir PATH
                   agents target (default: \$COPILOT_AGENTS_DIR, else ~/.copilot/agents)
  -c, --copy       copy instead of symlink
  -f, --force      replace existing entries
  -p, --prune      drop links whose source no longer exists
  -n, --dry-run    print the actions, change nothing
  -h, --help       this text

On Windows run this from Git Bash. Without Developer Mode symlinks fall back to
copies, so pass --copy to make that explicit.

Exit status: 0 success, 1 verification failed, 2 usage error.
EOF
}

die() {
	printf '%s: %s\n' "$SCRIPT" "$1" >&2
	exit 2
}

while [ $# -gt 0 ]; do
	case $1 in
	-h | --help)
		usage
		exit 0
		;;
	-d | --dir)
		[ $# -ge 2 ] || die "option $1 needs a path"
		DIR_ARGS=("$1" "$2")
		shift 2
		;;
	-a | --agents-dir)
		[ $# -ge 2 ] || die "option $1 needs a path"
		AGENT_LINK_ARGS=(-d "$2")
		AGENT_ARGS=("$1" "$2")
		shift 2
		;;
	-c | --copy | -f | --force | -p | --prune)
		LINK_ARGS+=("$1")
		shift
		;;
	-n | --dry-run)
		DRY_RUN=1
		LINK_ARGS+=("$1")
		shift
		;;
	*) die "unknown option: $1 (try --help)" ;;
	esac
done

bash "$REPO_ROOT/scripts/link_skills.sh" ${DIR_ARGS[@]+"${DIR_ARGS[@]}"} ${LINK_ARGS[@]+"${LINK_ARGS[@]}"}
bash "$REPO_ROOT/scripts/link_agents.sh" ${AGENT_LINK_ARGS[@]+"${AGENT_LINK_ARGS[@]}"} ${LINK_ARGS[@]+"${LINK_ARGS[@]}"}

if [ "$DRY_RUN" = 1 ]; then
	exit 0
fi

bash "$REPO_ROOT/scripts/list_skills.sh" --check ${DIR_ARGS[@]+"${DIR_ARGS[@]}"} ${AGENT_ARGS[@]+"${AGENT_ARGS[@]}"}
