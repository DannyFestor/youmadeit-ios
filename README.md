# You Made It for iOS

The iOS client for You Made It.

## Setup on a new machine

1. Install [mise](https://mise.jdx.dev) and run `mise install` in this folder. `mise.toml` lists the tools the quality gates use, each pinned to an exact version.
2. Install the Xcode version in `.xcode-version` from [Apple's downloads](https://developer.apple.com/download/all/) and select it with `xcode-select -s`.
3. Run `make check`. It fails first, with the selected and the pinned version, when the selected Xcode isn't the pinned one.

The project is `YouMadeIt.xcodeproj` in Xcode's JSON project format (`project.xcproj`). Source files under `YouMadeIt/` join the app target on their own, so adding one never changes the project file.

## Quality gates

`make check` runs every gate and stops at the first that fails; `make help` lists the single gates. Gates are described in [docs/agents/code-quality.md](docs/agents/code-quality.md). In an agent session (`AI_AGENT` set) each gate prints a summary line and its findings only.

Xcode can't format on save: run `make format` after editing in Xcode. `make check` fails on any Swift file SwiftFormat would change.

## CI

GitHub Actions runs `make check` on every pull request that isn't a draft, on the standard `xcode-27` runner. A new push cancels the run in progress. A draft pull request starts no run: open every PR as a draft and mark it ready once `make check` passes locally.

## Licence

The code is licensed under the [Apache License 2.0](LICENSE). The licence does not cover the You Made It name, logo or illustrations; they may not be used without permission.
