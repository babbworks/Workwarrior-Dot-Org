#!/usr/bin/env bats
# scripts/assemble.sh: adds WebWarrior to the built Jekyll site.

setup() {
  ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  ASSEMBLE="$ROOT/scripts/assemble.sh"
  SHA="0123456789abcdef0123456789abcdef01234567"
  APP="$BATS_TEST_TMPDIR/app"; SITE="$BATS_TEST_TMPDIR/site"
  mkdir -p "$APP/docs" "$APP/.git" "$APP/main webwarrior" "$APP/.kiro" "$SITE/about" "$SITE/docs"
  printf '<!DOCTYPE html>\n<html>\n<head>\n<title>Webwarrior</title>\n</head><body></body></html>\n' > "$APP/index.html"
  echo "app" > "$APP/app.js"
  echo "notes" > "$APP/docs/x.md"
  echo "webwarrior.babb.tel" > "$APP/CNAME"
  echo "readme" > "$APP/README.md"
  echo "[core]" > "$APP/.git/config"
  echo "ref" > "$APP/main webwarrior/x"
  echo "spec" > "$APP/.kiro/s"
  echo "about" > "$SITE/about/index.html"
  echo "docs" > "$SITE/docs/index.html"
  echo "workwarrior.org" > "$SITE/CNAME"
}

@test "copies app files" {
  run bash "$ASSEMBLE" "$APP" "$SITE" "$SHA"
  [ "$status" -eq 0 ]
  [ -f "$SITE/app.js" ]
  [ -f "$SITE/index.html" ]
}

@test "never deploys app docs, CNAME, README, .git, .kiro, main webwarrior" {
  run bash "$ASSEMBLE" "$APP" "$SITE" "$SHA"
  [ "$status" -eq 0 ]
  [ ! -e "$SITE/docs/x.md" ]
  [ "$(cat "$SITE/CNAME")" = "workwarrior.org" ]
  [ ! -e "$SITE/README.md" ]
  [ ! -e "$SITE/.git" ]
  [ ! -e "$SITE/.kiro" ]
  [ ! -e "$SITE/main webwarrior" ]
}

@test "injects site and commit meta" {
  run bash "$ASSEMBLE" "$APP" "$SITE" "$SHA"
  [ "$status" -eq 0 ]
  grep -q 'name="ww-site" content="/about/"' "$SITE/index.html"
  grep -q "name=\"ww-app-commit\" content=\"$SHA\"" "$SITE/index.html"
}

@test "fails on collision and names the path" {
  echo "site file" > "$SITE/app.js"
  run bash "$ASSEMBLE" "$APP" "$SITE" "$SHA"
  [ "$status" -eq 1 ]
  [[ "$output" == *"collision: app.js"* ]]
  [ "$(cat "$SITE/app.js")" = "site file" ]
}

@test "rejects a short commit" {
  run bash "$ASSEMBLE" "$APP" "$SITE" "abc123"
  [ "$status" -eq 1 ]
}
