# sebdroid/tap

Homebrew formulae for sebdroid's tools.

| Formula | What it is |
| --- | --- |
| `sand` | [sand](https://github.com/sebdroid/sand) runs ephemeral GitHub Actions runners in Tart virtual machines on an Apple silicon Mac. |

## Install sand

On macOS 26 or later:

```sh
brew tap openai/tools
brew trust openai/tools
brew tap sebdroid/tap
brew trust sebdroid/tap
brew install sebdroid/tap/sand
```

The formula installs the `sand-macos-arm64` binary of sand's newest release as `sand`, and depends on Tart. Homebrew loads a formula only from a tap you have trusted, so both taps are trusted as wholes: Tart's, whose formula needs Softnet from it too, and this one. `brew upgrade sand` moves to a newer release.

Tart's formula is what needs macOS 26. On macOS 15, install Tart and sand by hand as sand's README says.

## One exact release

Every release also gets a formula of its own, named after its version, which stays here when newer releases come, for as long as that release exists. Install it in place of the last line above:

```sh
brew install sebdroid/tap/sand@1.2.3
```

Trusting this tap as a whole matters here: a formula named after a version makes Homebrew load `sand` too, and it refuses that from a tap where only the one formula is trusted.

Homebrew puts a version's formula on your `PATH` only when no other sand is installed, so that it can sit beside `sand` or another version. Its own path always works, and you can link it yourself:

```sh
"$(brew --prefix sebdroid/tap/sand@1.2.3)/bin/sand" --help
brew link --force sebdroid/tap/sand@1.2.3
```

Its version never changes, so a Mac that installed it stays on that release.

## How the formulae are kept current

`.github/workflows/update-formula.yml` reads sand's newest full release from GitHub's API once a day. `scripts/write-formula.sh` writes `Formula/sand.rb` and the version's own formula from `templates/sand.rb.in`, with the release's tag and the SHA-256 digest that GitHub keeps for the asset, and the workflow commits only when a formula changed. It uses this repository's own token and reads sand's releases as any public reader can.

It takes a new version only from an immutable release, whose tag and asset GitHub locks once it is published. A version that already has a formula keeps its checksum: if the release's digest no longer matches it, the run fails and changes nothing.

To pick up a release at once, run the workflow by hand from the Actions tab. Given the tag of an immutable release, it writes that release's own formula, which is how an older release gets one. GitHub turns off a public repository's schedule after 60 days with no activity in it, so after a quiet spell turn the workflow back on from the same tab, or run it by hand.

## How the formulae are checked

`.github/workflows/check.yml` runs on GitHub's macOS 26 runner for every change here. It checks the style, audits, installs and tests each formula this tap publishes, and rehearses the template with a build of sand's `main` branch, so a change to the template is tried before the next release needs it.

`.github/workflows/clean-install.yml` runs the install lines above once a day and for every change, on a runner whose Homebrew has never seen this tap, for the newest release and for one exact release. The check workflow cannot show that, because its Homebrew is set up with the tap already in place.
