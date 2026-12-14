# shellcheck shell=bash
#
# Shared engine for link_skills.sh and link_agents.sh.
# Each entry point sets the four pack_* variables, then calls pack_run.
#
SCRIPT=${0##*/}
REPO_ROOT=$(cd -P "$(dirname "$0")/.." && pwd)
readonly SCRIPT REPO_ROOT

pack_kind=skills
pack_src_dir="$REPO_ROOT/skills"
pack_marker="SKILL.md"
pack_default_target="${COPILOT_SKILLS_DIR:-$HOME/.copilot/skills}"

TARGET=
MODE=link
DRY_RUN=0
FORCE=0
PRUNE=0
planned=0
skipped=0
pruned=0

pack_usage() {
	upper=$(printf '%s' "$pack_kind" | tr '[:lower:]' '[:upper:]')
	cat <<EOF
Usage: $SCRIPT [options]

Link every $pack_kind entry of this pack into the Copilot personal directory.
A symlink keeps one source of truth: edit in the repo, use it everywhere.

Options:
  -d, --dir PATH   target directory (default: \$COPILOT_${upper}_DIR, else
                   $pack_default_target)
  -c, --copy       copy instead of symlink (Windows without Developer Mode)
  -f, --force      replace an existing entry, even one this script did not create
  -p, --prune      remove links into this repo whose source no longer exists
  -n, --dry-run    print the actions, change nothing
  -h, --help       this text
EOF
}

pack_die() {
	printf '%s: %s\n' "$SCRIPT" "$1" >&2
	exit 2
}

pack_parse_args() {
	TARGET=$pack_default_target
	while [ $# -gt 0 ]; do
		case $1 in
		-d | --dir)
			[ $# -ge 2 ] || pack_die "option $1 needs a path"
			TARGET=$2
			shift 2
			;;
		-c | --copy) MODE=copy; shift ;;
		-f | --force) FORCE=1; shift ;;
		-p | --prune) PRUNE=1; shift ;;
		-n | --dry-run) DRY_RUN=1; shift ;;
		-h | --help)
			pack_usage
			exit 0
			;;
		*) pack_die "unknown option: $1 (try --help)" ;;
		esac
	done
}

pack_say() {
	if [ "$DRY_RUN" = 1 ]; then printf 'would %s\n' "$*"; else printf '%s\n' "$*"; fi
}

# rm -rf on a symlink removes the link, never what it points at.
pack_drop() { rm -rf -- "$1"; }

# Skills are directories marked by SKILL.md; agents are .agent.md files.
pack_entries() {
	if [ "$pack_kind" = skills ]; then
		for dir in "$pack_src_dir"/*; do
			[ -f "$dir/SKILL.md" ] || continue
			printf '%s\n' "$dir"
		done
	else
		for file in "$pack_src_dir"/*.agent.md; do
			[ -e "$file" ] || continue
			printf '%s\n' "$file"
		done
	fi
}

pack_resolve_target() {
	if [ -d "$TARGET" ]; then
		TARGET=$(cd -P "$TARGET" && pwd)
	elif [ "$DRY_RUN" = 1 ]; then
		TARGET=$(cd -P "$(dirname "$TARGET")" 2>/dev/null && pwd || printf '%s' "$PWD")/${TARGET##*/}
	else
		mkdir -p "$TARGET"
		TARGET=$(cd -P "$TARGET" && pwd)
	fi
}

pack_prune() {
	[ "$PRUNE" = 1 ] || return 0
	for link in "$TARGET"/*; do
		[ -L "$link" ] || continue
		point=$(readlink "$link" || true)
		case $point in
		"$pack_src_dir"/*)
			if [ ! -e "$point" ]; then
				pack_say "prune $link (source is gone)"
				[ "$DRY_RUN" = 1 ] || pack_drop "$link"
				pruned=$((pruned + 1))
			fi
			;;
		esac
	done
}

# One entry: link it, copy it, or explain why it was left alone.
pack_entry() {
	src=$1
	name=${src##*/}
	dest="$TARGET/$name"
	replace=0

	if [ -L "$dest" ]; then
		point=$(readlink "$dest" || true)
		if [ "$point" = "$src" ] && [ "$MODE" = link ]; then
			skipped=$((skipped + 1))
			return 0
		fi
		if [ "$FORCE" = 1 ] || [ "$MODE" = copy ]; then
			replace=1
		else
			printf 'skip %s (links elsewhere: %s, use --force)\n' "$name" "$point" >&2
			skipped=$((skipped + 1))
			return 0
		fi
	elif [ -e "$dest" ]; then
		if [ "$FORCE" = 1 ]; then
			replace=1
		else
			printf 'skip %s (exists and is not a link, use --force)\n' "$name" >&2
			skipped=$((skipped + 1))
			return 0
		fi
	fi

	if [ "$replace" = 1 ]; then
		pack_say "replace $dest"
		[ "$DRY_RUN" = 1 ] || pack_drop "$dest"
	fi

	if [ "$MODE" = copy ]; then
		pack_say "copy $name -> $dest"
		[ "$DRY_RUN" = 1 ] || cp -R -- "$src" "$dest"
	else
		pack_say "link $name -> $dest"
		if [ "$DRY_RUN" = 0 ]; then
			ln -s -- "$src" "$dest"
			if [ ! -L "$dest" ]; then
				# Git Bash on Windows without Developer Mode silently copies.
				printf 'warn %s: symlinks unavailable here, a copy was made. Pass --copy to be explicit.\n' "$name" >&2
			fi
		fi
	fi
	planned=$((planned + 1))
}

pack_run() {
	pack_parse_args "$@"
	[ -d "$pack_src_dir" ] || pack_die "no $pack_kind directory at $pack_src_dir"
	pack_resolve_target
	pack_prune

	while IFS= read -r src; do
		[ -n "$src" ] || continue
		pack_entry "$src"
	done < <(pack_entries)

	summary="installed=$planned skipped=$skipped pruned=$pruned"
	if [ "$DRY_RUN" = 1 ]; then
		printf 'dry run, nothing written (%s), target %s\n' "$summary" "$TARGET"
	else
		printf 'ok (%s), target %s\n' "$summary" "$TARGET"
	fi
}
