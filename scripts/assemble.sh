#!/usr/bin/env bash
# scripts/assemble.sh — add WebWarrior to the built Jekyll site.
#
# Usage: scripts/assemble.sh <app_dir> <site_dir> <app_commit>
#
#   app_dir     checkout of babbworks/webwarrior at the pinned commit
#   site_dir    Jekyll output (_site)
#   app_commit  full 40-char SHA of that checkout (recorded in index.html)
#
# The app is served at "/", the Jekyll home at "/about/". Developer-only app
# files are never deployed. Any app file that would overwrite a site file stops
# the deploy (exit 1, "collision: <path>"), so the two trees can never silently
# replace each other.

set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "usage: $0 <app_dir> <site_dir> <app_commit>" >&2
  exit 1
fi

app_dir="${1%/}"
site_dir="${2%/}"
app_commit="$3"

if [[ ! "$app_commit" =~ ^[0-9a-f]{40}$ ]]; then
  echo "error: app_commit must be a full 40-character SHA, got: $app_commit" >&2
  exit 1
fi
for dir in "$app_dir" "$site_dir"; do
  if [[ ! -d "$dir" ]]; then
    echo "error: not a directory: $dir" >&2
    exit 1
  fi
done

# Never deployed to workwarrior.org (paths relative to app_dir).
excludes=(docs CNAME .git .github .gitignore .kiro "main webwarrior" README.md README tests)

is_excluded() {
  local rel="$1" ex
  for ex in "${excludes[@]}"; do
    [[ "$rel" == "$ex" || "$rel" == "$ex"/* ]] && return 0
  done
  return 1
}

# Collect deployable files first, then check every one before copying any.
deploy=()
while IFS= read -r -d '' file; do
  rel="${file#"$app_dir"/}"
  is_excluded "$rel" && continue
  deploy+=("$rel")
done < <(find "$app_dir" -type f -print0)

collisions=0
for rel in "${deploy[@]}"; do
  if [[ -e "$site_dir/$rel" ]]; then
    echo "collision: $rel" >&2
    collisions=1
  fi
done
if (( collisions )); then
  echo "error: app files would overwrite site files; nothing copied" >&2
  exit 1
fi

for rel in "${deploy[@]}"; do
  mkdir -p "$site_dir/$(dirname "$rel")"
  cp -p "$app_dir/$rel" "$site_dir/$rel"
done

index="$site_dir/index.html"
if ! grep -q '<head>' "$index"; then
  echo "error: no <head> in $index" >&2
  exit 1
fi
meta="<head>\n  <meta name=\"ww-site\" content=\"/about/\">\n  <meta name=\"ww-app-commit\" content=\"${app_commit}\">"
sed -i "0,/<head>/s||${meta}|" "$index"

echo "assembled webwarrior ${app_commit:0:7} into ${site_dir} (${#deploy[@]} files)"
