#!/bin/sh
# install.sh: install the gcse-worksheet-skill folder into an agent's skills directory.
# POSIX sh / dash compatible. Run from anywhere: sh scripts/install.sh [options]

set -eu

SKILL_NAME=gcse-worksheet-skill

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd -P)

usage() {
  cat <<'EOF'
Usage: sh scripts/install.sh [options]

Install the gcse-worksheet-skill into a coding agent's skills directory.

Options:
  --target TARGET        cursor, claude, codex, or a directory path (default: cursor).
                           cursor -> ${HOME}/.cursor/skills
                           claude -> ${HOME}/.claude/skills
                           codex  -> ${HOME}/.codex/skills
  --dry-run              Show what would be installed without writing anything.
  -h, --help             Show this help and exit.

The skill is installed as <target>/gcse-worksheet-skill/, containing SKILL.md,
references/, examples/, scripts/render_html.py, and scripts/plot_svg.py. If that folder already exists, it is replaced with
the version from this repository.

Examples:
  sh scripts/install.sh
  sh scripts/install.sh --target claude
  sh scripts/install.sh --target ./my-skills --dry-run
EOF
}

die() {
  printf 'install.sh: error: %s\n' "$1" >&2
  exit 1
}

TARGET_SPEC=cursor
DRY_RUN=0

while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) usage; exit 0 ;;
    --target)
      [ $# -ge 2 ] || die "--target requires a value (cursor, claude, codex, or a directory path)"
      TARGET_SPEC=$2
      shift
      ;;
    --target=*) TARGET_SPEC=${1#--target=} ;;
    --) shift; break ;;
    -*) die "unknown option: $1 (see --help)" ;;
    *) die "unexpected argument: $1 (this repository has one skill; see --help)" ;;
  esac
  shift
done

for extra in "$@"; do
  die "unexpected argument: $extra (this repository has one skill; see --help)"
done

case $TARGET_SPEC in
  "") die "--target must not be empty" ;;
  cursor) TARGET_DIR="${HOME:?HOME is not set}/.cursor/skills" ;;
  claude) TARGET_DIR="${HOME:?HOME is not set}/.claude/skills" ;;
  codex) TARGET_DIR="${HOME:?HOME is not set}/.codex/skills" ;;
  *)
    case $TARGET_SPEC in
      *..*) die "target path must not contain '..': $TARGET_SPEC" ;;
    esac
    TARGET_DIR=$TARGET_SPEC
    ;;
esac

[ -f "$REPO_ROOT/SKILL.md" ] || die "missing source file: SKILL.md"
[ -d "$REPO_ROOT/references" ] || die "missing source directory: references/"

if [ -e "$TARGET_DIR" ] && [ ! -d "$TARGET_DIR" ]; then
  die "target exists and is not a directory: $TARGET_DIR"
fi

DEST="$TARGET_DIR/$SKILL_NAME"

# Refuse to install into this repository, or to replace this repository.
if [ -d "$TARGET_DIR" ]; then
  target_full=$(CDPATH= cd -- "$TARGET_DIR" && pwd -P)
  if [ "$target_full" = "$REPO_ROOT" ]; then
    die "target is this repository; choose another directory"
  fi
  case "$target_full/" in
    "$REPO_ROOT"/*) die "target is inside this repository; choose another directory" ;;
  esac
fi
if [ -d "$DEST" ]; then
  dest_full=$(CDPATH= cd -- "$DEST" && pwd -P)
  if [ "$dest_full" = "$REPO_ROOT" ]; then
    die "destination is this repository; choose another directory"
  fi
fi

if [ "$DRY_RUN" -eq 1 ]; then
  if [ -e "$DEST" ] || [ -L "$DEST" ]; then
    printf 'would replace %s -> %s/\n' "$SKILL_NAME" "$DEST"
  else
    printf 'would install %s -> %s/\n' "$SKILL_NAME" "$DEST"
  fi
  printf 'dry run: 1 skill, target %s (nothing written)\n' "$TARGET_DIR"
  exit 0
fi

mkdir -p -- "$TARGET_DIR" || die "cannot create target directory: $TARGET_DIR"

if [ -L "$DEST" ]; then
  die "refusing to replace symlink: $DEST"
fi
if [ -e "$DEST" ]; then
  [ -d "$DEST" ] || die "destination exists and is not a directory: $DEST"
  rm -rf -- "$DEST"
fi

mkdir -p -- "$DEST" || die "cannot create $DEST"
cp -- "$REPO_ROOT/SKILL.md" "$DEST/" || die "failed to copy SKILL.md"
cp -R -- "$REPO_ROOT/references" "$DEST/" || die "failed to copy references/"
if [ -d "$REPO_ROOT/examples" ]; then
  cp -R -- "$REPO_ROOT/examples" "$DEST/" || die "failed to copy examples/"
fi
if [ -f "$REPO_ROOT/scripts/render_html.py" ]; then
  mkdir -p -- "$DEST/scripts" || die "cannot create $DEST/scripts"
  cp -- "$REPO_ROOT/scripts/render_html.py" "$DEST/scripts/" || die "failed to copy scripts/render_html.py"
  chmod +x "$DEST/scripts/render_html.py" || true
fi
if [ -f "$REPO_ROOT/scripts/plot_svg.py" ]; then
  mkdir -p -- "$DEST/scripts" || die "cannot create $DEST/scripts"
  cp -- "$REPO_ROOT/scripts/plot_svg.py" "$DEST/scripts/" || die "failed to copy scripts/plot_svg.py"
  chmod +x "$DEST/scripts/plot_svg.py" || true
fi
[ -f "$DEST/SKILL.md" ] || die "installed copy is missing SKILL.md: $DEST"

printf 'installed %s -> %s/\n' "$SKILL_NAME" "$DEST"
printf 'done: 1 skill installed into %s\n' "$TARGET_DIR"
