#!/usr/bin/env bash
#
# Package the repository into an archive.
#
# Includes tracked files plus untracked files that are NOT ignored by
# .gitignore (so build output, node_modules, target/, .idea/ etc. are skipped).
# The .git and .github folders are always excluded.
#
# Usage: scripts/archive.sh [-f tar.gz|zip] [-o output_dir] [-n name]
#   -f  archive format (default: tar.gz)
#   -o  output directory (default: <repo>/archives, which is gitignored)
#   -n  base name (default: <repo-name>-<YYYYMMDD-HHMMSS>-<short-sha>)

set -euo pipefail

usage() { sed -n '3,14p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

repo_root="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
repo_name="$(basename "$repo_root")"
format="tar.gz"
out_dir="$repo_root/archives"
name=""

while getopts ":f:o:n:h" opt; do
  case "$opt" in
    f) format="$OPTARG" ;;
    o) out_dir="$OPTARG" ;;
    n) name="$OPTARG" ;;
    h) usage 0 ;;
    *) usage 1 ;;
  esac
done

case "$format" in
  tar.gz|tgz) format="tar.gz" ;;
  zip) command -v zip >/dev/null || { echo "error: 'zip' not installed" >&2; exit 1; } ;;
  *) echo "error: unsupported format '$format' (use tar.gz or zip)" >&2; exit 1 ;;
esac

if [[ -z "$name" ]]; then
  sha="$(git -C "$repo_root" rev-parse --short HEAD 2>/dev/null || echo nogit)"
  name="${repo_name}-$(date +%Y%m%d-%H%M%S)-${sha}"
fi

mkdir -p "$out_dir"
out_dir="$(cd "$out_dir" && pwd)"
archive="$out_dir/$name.$format"

staging="$(mktemp -d)"
trap 'rm -rf "$staging"' EXIT
file_list="$staging/files.txt"

# Tracked + untracked-but-not-ignored files, minus .git/.github, minus files
# deleted from the working tree.
cd "$repo_root"
git ls-files -z --cached --others --exclude-standard \
  | while IFS= read -r -d '' f; do
      case "$f" in
        .git/*|.github/*|*/.git/*|*/.github/*) continue ;;
      esac
      [[ -f "$f" || -L "$f" ]] && printf '%s\n' "$f"
    done | sort -u > "$file_list"

count="$(wc -l < "$file_list" | tr -d ' ')"
if [[ "$count" -eq 0 ]]; then
  echo "error: no files to archive" >&2
  exit 1
fi

# Copy into staging under a top-level folder so the archive extracts cleanly.
mkdir -p "$staging/$name"
tar -cf - -T "$file_list" | tar -xf - -C "$staging/$name"

case "$format" in
  tar.gz) tar -czf "$archive" -C "$staging" "$name" ;;
  zip)    (cd "$staging" && rm -f "$archive" && zip -qry "$archive" "$name") ;;
esac

echo "Archived $count files -> $archive ($(du -h "$archive" | cut -f1 | tr -d ' '))"
