#!/usr/bin/env bash
#
# Report every skill and agent of this pack and how it sits in the Copilot
# personal directories: linked, copied, stale, missing, broken or invalid.
#
set -euo pipefail

SCRIPT=${0##*/}
REPO_ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
readonly SCRIPT REPO_ROOT
readonly SKILLS_DIR="$REPO_ROOT/skills"
readonly AGENTS_DIR="$REPO_ROOT/agents"
SKILLS_TARGET=${COPILOT_SKILLS_DIR:-$HOME/.copilot/skills}
AGENTS_TARGET=${COPILOT_AGENTS_DIR:-$HOME/.copilot/agents}
CHECK=0

usage() {
	cat <<EOF
Usage: $SCRIPT [options]

List this pack's skills and agents with their install status.

Options:
  -d, --dir PATH         skills target (default: \$COPILOT_SKILLS_DIR, else ~/.copilot/skills)
  -a, --agents-dir PATH  agents target (default: \$COPILOT_AGENTS_DIR, else ~/.copilot/agents)
  -C, --check            exit 1 if anything is missing, stale or invalid
  -h, --help             this text

Status:
  linked            symlink into this repository
  linked-elsewhere  symlink pointing at another copy
  copied            copy identical to the source
  stale             copy the source has moved on from
  missing           never installed
  broken            symlink whose target is gone
  occupied          something else sits at that name
  invalid           no SKILL.md, so Copilot ignores it silently

Exit status: 0 ok, 1 drift under --check, 2 usage error.
EOF
}

die() {
	printf '%s: %s\n' "$SCRIPT" "$1" >&2
	exit 2
}

while [ $# -gt 0 ]; do
	case $1 in
	-d | --dir)
		[ $# -ge 2 ] || die "option $1 needs a path"
		SKILLS_TARGET=$2
		shift 2
		;;
	-a | --agents-dir)
		[ $# -ge 2 ] || die "option $1 needs a path"
		AGENTS_TARGET=$2
		shift 2
		;;
	-C | --check) CHECK=1; shift ;;
	-h | --help)
		usage
		exit 0
		;;
	*) die "unknown option: $1 (try --help)" ;;
	esac
done

[ -d "$SKILLS_DIR" ] || die "no skills directory at $SKILLS_DIR"
[ -d "$AGENTS_DIR" ] || die "no agents directory at $AGENTS_DIR"

# Skills are directories, agents are files: one listing function per kind.
entries() {
	case $1 in
	skills)
		for dir in "$2"/*; do
			[ -d "$dir" ] || continue
			printf '%s\n' "$dir"
		done
		;;
	agents)
		for file in "$2"/*.agent.md; do
			[ -e "$file" ] || continue
			printf '%s\n' "$file"
		done
		;;
	esac
}

status_of() {
	kind=$1
	src=$2
	dest=$3

	if [ "$kind" = skills ] && [ ! -f "$src/SKILL.md" ]; then
		printf 'invalid'
	elif [ -L "$dest" ]; then
		point=$(readlink "$dest" || true)
		if [ ! -e "$dest" ]; then
			printf 'broken'
		elif [ "$point" = "$src" ]; then
			printf 'linked'
		else
			printf 'linked-elsewhere'
		fi
	elif [ -e "$dest" ]; then
		if diff -rq "$src" "$dest" >/dev/null 2>&1; then
			printf 'copied'
		else
			printf 'stale'
		fi
	else
		printf 'missing'
	fi
}

drift=0

report() {
	kind=$1
	label=$2
	src_dir=$3
	target=$4

	if [ -d "$target" ]; then
		target=$(cd -P "$target" && pwd)
	fi

	width=4
	while IFS= read -r src; do
		[ -n "$src" ] || continue
		name=${src##*/}
		if [ "${#name}" -gt "$width" ]; then
			width=${#name}
		fi
	done < <(entries "$kind" "$src_dir")

	printf '\n%s -> %s\n' "$label" "$target"
	printf '%-16s %-*s %s\n' "STATUS" "$((width + 2))" "NAME" "DETAIL"

	while IFS= read -r src; do
		[ -n "$src" ] || continue
		name=${src##*/}
		status=$(status_of "$kind" "$src" "$target/$name")
		case $status in
		linked) detail="-> $(readlink "$target/$name" || true)" ;;
		copied) detail="copy in sync" ;;
		stale) detail="re-run install.sh --copy --force" ;;
		missing) detail="re-run scripts/install.sh" ;;
		broken) detail="target is gone, re-run install.sh --prune --force" ;;
		linked-elsewhere) detail="points at $(readlink "$target/$name" || true)" ;;
		invalid) detail="no SKILL.md, Copilot ignores it silently" ;;
		occupied) detail="something else sits at $target/$name" ;;
		*) detail="unknown state" ;;
		esac
		printf '%-16s %-*s %s\n' "$status" "$((width + 2))" "$name" "$detail"
		case $status in
		linked | copied) ;;
		*) drift=1 ;;
		esac
	done < <(entries "$kind" "$src_dir")
}

report skills "SKILLS" "$SKILLS_DIR" "$SKILLS_TARGET"
report agents "AGENTS" "$AGENTS_DIR" "$AGENTS_TARGET"

if [ "$CHECK" = 1 ] && [ "$drift" = 1 ]; then
	printf '\ndrift detected, run scripts/install.sh (--force replaces entries this pack did not create)\n' >&2
	exit 1
fi
exit 0
