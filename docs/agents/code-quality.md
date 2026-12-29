# Code quality standard

The checkable standard for the iOS client. It enforces the cross-repo rubric in [the parent's code-quality.md](https://github.com/DannyFestor/youmadeit/blob/main/docs/agents/code-quality.md). The gates come from the Code quality gates map (#1).

## Enforcement (the gates)

`make check` runs every gate in order and stops at the first that fails. Every ticket lands with it green. CI runs it on pull requests that aren't drafts (README, CI).

| Gate | Command | Fails on |
| --- | --- | --- |
| Xcode | `make xcode` (`scripts/check-xcode.sh`) | the selected Xcode isn't the version `.xcode-version` pins |
| Format | `make format-check` (`scripts/format-check.sh`) | a Swift file SwiftFormat would change |
| Syntax checker tests | `make syntax-tests` (`scripts/syntax-tests.sh`) | a failing test of the checker |
| Syntax checker | `make syntax-check` (`scripts/syntax-check.sh`) | a doc comment, a block comment, or control flow nested deeper than 5 |
| Compiler | `make build` (`scripts/build.sh`) | any Swift or Clang warning or error in a clean build |

### Xcode

`.xcode-version` pins the Xcode that builds the app. The gate runs first, so a build on the wrong compiler never starts.

### Format

SwiftFormat is the only formatter. `mise.toml` pins it to an exact version, and `.swiftformat` holds the config. `make format` applies it; `make format-check` runs `swiftformat . --lint` right after the Xcode gate. It covers every Swift file in the repo: the app sources, any local Swift package and the package manifests. The `build` and `.build` folders are excluded, and so will be the generated contract client once its folder exists.

Every rule is on, with max width 100 and a 4-space indent. `--enable all` would override `--disable`, so `.swiftformat` instead lists every rule that is off by default in `--enable` (from `swiftformat --rules`), leaving out the rules below. Upgrading SwiftFormat means re-reading `swiftformat --rules` and listing any new rule that is off by default. Xcode's file header is stripped, and `organizeDeclarations` orders members without inserting `// MARK:` comments (`--mark-categories false`, `--mark-types never`, `--mark-extensions never`). Rules switched off, each with its reason in `.swiftformat`:

| Rule | Reason |
| --- | --- |
| `docComments` | it turns a `//` comment above a declaration into a `///` doc comment |
| `blockComments` | it turns a block comment into line comments, which would let a banned block comment through |
| `markTypes` | it adds `// MARK:` comments above types |

Any rule switched off later carries a one-line reason in `.swiftformat` and a row here.

Xcode can't format on save, so run `make format` after editing in Xcode.

### Syntax checker

`SyntaxChecker/` is a local Swift package, in Swift 6 mode with warnings as errors, holding an executable (`syntax-checker`) built on swift-syntax, pinned to the exact version that matches the pinned Swift (604.0.0 for Swift 6.4), and its Swift Testing tests. It reads comments from swift-syntax's trivia, so a comment marker inside a string is never reported. It rejects:

- Doc comments: `///` lines and `/** */` blocks.
- Block comments: `/* */`.
- Control flow (`if`, `guard`, `for`, `while`, `repeat`, `switch`, `do`) nested more than 5 deep within one function body. An `else if` chain counts as one level; a closure or a nested function starts its own count.

Each finding prints `file:line: message`, and the message points to a rename or an extraction. The checker covers the app sources (`YouMadeIt`) and the package itself, and skips every directory named `build` or `.build`. A `--exclude <directory name>` argument skips a directory at any depth; the generated contract client's folder goes into `scripts/syntax-check.sh` once it exists. A path that doesn't exist, or no path at all, is an error (exit 2), so a mistyped path in the script can't make the gate pass on nothing. `make syntax-tests` runs the checker's tests first, then `make syntax-check` runs the checker.

### Compiler

The build settings live in the project file, `YouMadeIt.xcodeproj/project.xcproj`, never in `.xcconfig` files (ADR-0200):

- Swift 6 language mode.
- Warnings are errors, for Swift (`SWIFT_TREAT_WARNINGS_AS_ERRORS`) and Clang (`GCC_TREAT_WARNINGS_AS_ERRORS`).
- Every upcoming feature that Swift 6 mode leaves off is on: `ExistentialAny`, `InternalImportsByDefault`, `MemberImportVisibility`, `InferIsolatedConformances`, `NonisolatedNonsendingByDefault` as build settings, and `ImmutableWeakCaptures` as a compiler flag in `OTHER_SWIFT_FLAGS`, because it has no build setting.
- Strict memory safety checking is on (`SWIFT_STRICT_MEMORY_SAFETY`).
- Default actor isolation is the main actor (`SWIFT_DEFAULT_ACTOR_ISOLATION`).

The build is a clean build for the iOS Simulator, without code signing. Its full log stays in `build/xcodebuild.log`, where later gates read the compiler's view of the code.

### Format on edit

A Claude Code `PostToolUse` hook (`.claude/settings.json`, running `scripts/format-on-edit.sh`) formats a file right after an agent edits or writes it, so an agent doesn't spend a gate run on formatting. It formats only the edited file, with the mise-pinned SwiftFormat and the repo's `.swiftformat`, the same tool, version and config as `make format-check`.

- SwiftFormat's own `--exclude` decides which files are skipped, so the hook leaves `build`, `.build` and, once its folder is excluded there, the generated contract client alone.
- A file outside the repo, a file that isn't `.swift` and a missing file are ignored.
- The hook builds nothing and runs no other gate, so it adds almost no delay.
- When SwiftFormat can't parse the file, the hook exits 2 and the agent sees SwiftFormat's error. Without mise it exits 1 and says so.

### Gates in agent sessions

Every line a gate prints stays in the agent's context and is sent again with each later tool call. Gates print one summary line each, and their findings, when `AI_AGENT` is set, which Claude Code does. People get the full output. A new gate that prints per-file detail gets the same `AI_AGENT`-only flag where it's defined.
