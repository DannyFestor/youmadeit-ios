# Code quality standard

The checkable standard for the iOS client. It enforces the cross-repo rubric in [the parent's code-quality.md](https://github.com/DannyFestor/youmadeit/blob/main/docs/agents/code-quality.md). The gates come from the Code quality gates map (#1).

## Enforcement (the gates)

`make check` runs every gate in order and stops at the first that fails. Every ticket lands with it green. CI runs it on pull requests that aren't drafts (README, CI).

| Gate | Command | Fails on |
| --- | --- | --- |
| Xcode | `make xcode` (`scripts/check-xcode.sh`) | the selected Xcode isn't the version `.xcode-version` pins |
| Compiler | `make build` (`scripts/build.sh`) | any Swift or Clang warning or error in a clean build |

### Xcode

`.xcode-version` pins the Xcode that builds the app. The gate runs first, so a build on the wrong compiler never starts.

### Compiler

The build settings live in the project file, `YouMadeIt.xcodeproj/project.xcproj`, never in `.xcconfig` files (ADR-0200):

- Swift 6 language mode.
- Warnings are errors, for Swift (`SWIFT_TREAT_WARNINGS_AS_ERRORS`) and Clang (`GCC_TREAT_WARNINGS_AS_ERRORS`).
- Every upcoming feature that Swift 6 mode leaves off is on: `ExistentialAny`, `InternalImportsByDefault`, `MemberImportVisibility`, `InferIsolatedConformances`, `NonisolatedNonsendingByDefault` as build settings, and `ImmutableWeakCaptures` as a compiler flag in `OTHER_SWIFT_FLAGS`, because it has no build setting.
- Strict memory safety checking is on (`SWIFT_STRICT_MEMORY_SAFETY`).
- Default actor isolation is the main actor (`SWIFT_DEFAULT_ACTOR_ISOLATION`).

The build is a clean build for the iOS Simulator, without code signing. Its full log stays in `build/xcodebuild.log`, where later gates read the compiler's view of the code.

### Gates in agent sessions

Every line a gate prints stays in the agent's context and is sent again with each later tool call. Gates print one summary line each, and their findings, when `AI_AGENT` is set, which Claude Code does. People get the full output. A new gate that prints per-file detail gets the same `AI_AGENT`-only flag where it's defined.
