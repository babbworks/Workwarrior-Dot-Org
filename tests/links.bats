#!/usr/bin/env bats
# "/" is the WebWarrior app; links meant for the info site's home go to /about/.

@test "no site source links to / as home" {
  cd "$BATS_TEST_DIRNAME/.."
  run grep -rln 'href="/"' --include=*.html --include=*.md . --exclude-dir=_site --exclude-dir=_app --exclude-dir=tests
  [ "$status" -eq 1 ]
}
