#!/usr/bin/env sh
set -eu

target="codex"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      target="$2"
      shift 2
      ;;
    --target=*)
      target="${1#*=}"
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir/.." && pwd)
source_dir="$repo_root/skills/codex-thread-coordinator"

if [ ! -f "$source_dir/SKILL.md" ]; then
  echo "Missing skill source: $source_dir" >&2
  exit 1
fi

case "$target" in
  codex|Codex)
    dest_root="$HOME/.codex/skills"
    ;;
  cc-switch|CcSwitch)
    dest_root="$HOME/.cc-switch/skills"
    ;;
  *)
    echo "Invalid target: $target. Use codex or cc-switch." >&2
    exit 2
    ;;
esac

dest="$dest_root/codex-thread-coordinator"
mkdir -p "$dest_root"

if [ -d "$dest" ]; then
  backup_root="$HOME/codex-thread-coordinator-skill-backups"
  stamp=$(date +%Y%m%d-%H%M%S)
  mkdir -p "$backup_root"
  cp -R "$dest" "$backup_root/codex-thread-coordinator-$stamp"
  rm -rf "$dest"
fi

cp -R "$source_dir" "$dest"
echo "Installed codex-thread-coordinator to: $dest"

if [ "$target" = "cc-switch" ] || [ "$target" = "CcSwitch" ]; then
  echo "Note: CC Switch environments may need their own refresh or metadata registration step."
fi
