# sebdroid/tap

Homebrew formulae for sebdroid's tools.

| Formula | What it is |
| --- | --- |
| `sand` | [sand](https://github.com/sebdroid/sand) runs ephemeral GitHub Actions runners in Tart virtual machines on an Apple silicon Mac with macOS 15 or later. |

## Install sand

sand has no release yet, so there is no formula to install yet. `Formula/sand.rb` appears here with sand's first full release, and then this installs it:

```sh
brew install openai/tools/tart sebdroid/tap/sand
```

The formula installs the `sand-macos-arm64` binary of sand's newest release as `sand`, and depends on Tart. Naming both formulae in full has Homebrew trust only those two, not the whole of either tap. `brew upgrade sand` moves to a newer release.

## How the sand formula is kept current

`.github/workflows/update-formula.yml` reads sand's newest full release from GitHub's API every six hours. It writes `Formula/sand.rb` from `templates/sand.rb.in`, with the release's tag and the SHA-256 digest that GitHub keeps for the asset, and commits only when the formula changed. It uses this repository's own token and reads sand's releases as any public reader can.

To pick up a release at once, or to point the formula at a pre-release, run the workflow by hand from the Actions tab and give it the tag. GitHub turns off a public repository's schedule after 60 days with no activity in it, so after a quiet spell turn the workflow back on from the same tab, or run it by hand.
