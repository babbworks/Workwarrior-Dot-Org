# Workwarrior-Dot-Org
Homebase for WW

## How workwarrior.org is deployed

- `/` is **WebWarrior**, the browser app from [babbworks/webwarrior](https://github.com/babbworks/webwarrior).
  This Jekyll site sits behind it: its home page is `/about/`, every other URL is unchanged.
- `.github/workflows/pages.yml` builds Jekyll, then `scripts/assemble.sh` adds WebWarrior at the
  commit named in `webwarrior.ref` and deploys both to GitHub Pages (Pages source: GitHub Actions).
- **Releasing a new WebWarrior version:** put the new full commit SHA in `webwarrior.ref` and push.
  That WebWarrior commit **must bump `CACHE_VERSION` in `sw.js`**, or returning visitors keep the
  previous app from their offline cache with no sign of the update.
  Order for a first or risky release: the SHA must already be on GitHub before this repo's `main` moves.
  webwarrior.babb.tel shows the latest WebWarrior `master` first, as a preview.
- Every page carries the WebWarrior command line (`/embed/site-bar.{css,js}`, served from the app)
  as the way back to the app. Test the assembly with `bats tests/assemble.bats`.
