# BuildHunter — architecture and specification progress

## [Terminal receiver trial](speclink/receiver/README.md) — 2026-12-27

BH-SPEC-0182 /acceptance/2, `buildhunter.current.bridge#invalid_utf8`,
`buildhunter.current.bridge#backpressure` and `buildhunter.current.application#generation`
retain their original scope. The real queue, filtering, deferred terminal and
reducer hooks stay inside RustSwiftBridge, EventChannel and WindowSession for
the GUI. The test-only client and local receiver identity table are outside
the shipped architecture. Both HC maps parsed and their four contexts
validated. The pinned SpecGraph adapter replayed 28 nodes / 148 criteria.
The local SpecPM index lacked required capabilities, so the warning baseline
gate remains open. No recovered contract or owner status changed.

The [draft passport](speclink/receiver/passport.json) resolves all five Swift
anchors at `549ae268122b477996a28aec2c94d4efc0780113`. The test client now pins SpecLink #49 at `30e5ee8065783e6fe09bc61050af2997061e7f9e`.
At `5e21dde7589ab2741093b90c3a19221c63aad843` on `4aec64d168d2e346c9cdc97ac3ed0ec3d14e7997`,
202 Debug unit tests passed. A second invocation used test-without-building
on the same binary and passed 13 focused tests. The executable, app launcher
and Debug library matched byte for byte. Each invocation ran 16 two-window
controls. The merged Host CLI reported 8 consistent, 16 inconsistent and 8
missing-evidence outcomes per 32 operation plans, with admission unevaluated.
Both receipts are private. The parent trial was replayed independently at
`5dcee2c7a5783c594e9302920dbb8d58a58b3555` before the receiver hooks were applied.

The earlier client at `a578bbf681cdd756b0184434e1bcbe5d8dbf6397` ran 202
unit tests and repeated 13 focused tests without rebuilding. Both passed
16 pairs with 8 consistent, 16 inconsistent and 8 incomplete plans per run.
Its archived results belong to the original snapshot.
The two windows share
a journal and have separate operations. One operation's unlinked count can
include its peer. Admission stays unevaluated. The prior receipt was checked
with its original result and an isolated #181 snapshot. It is historical for
the changed bridge, model and fixtures.

## [Terminal delivery trial](speclink/terminal/README.md) — 2026-12-27

[0182](nodes/BH-SPEC-0182.yaml) narrows the terminal consequence of
`buildhunter.current.bridge#invalid_utf8`. The borrowed-event fixture, linked
send observations and independent reducer checks cover three criteria and eight
scenarios. The parent is pinned by Git revision, node SHA-256 and JSON Pointer.
The active report rule belongs to `buildhunter.current.application#generation`.
Queue acceptance and stream termination also involve `buildhunter.current.bridge#backpressure`.

**Refreshed source** The updated parent is `1ba0472ac60ec2144d289a97dfe899593125d75e`.
Its criterion bytes and migration selector match the earlier tree. All three
leaf pointers, eight BDD scenarios and mappings retain their text. The more
precise Swift selector includes the status argument label. A fresh run of
the two terminal suites passed 11 tests, including migration controls.

**Source snapshot** `7a90f57e375afd097ca96a59cb299f02065a3840` binds the Swift bridge, reducer and
baseline, terminal and UI tests in the leaf references. The changed Debug
observers fold into the current GUI RustSwiftBridge, EventChannel and
WindowSession roles. The recorder and fault injection belong to the test bundle.
The GUI reduction rules, CLI, draft claim text and public/store composition
retain their prior roles. Earlier receipts predate this instrumentation.
The scanner inventory stays at 24 criteria in nine nodes. The whole graph now
contains 28 nodes and 148 criteria.

**Original trial** at `4bc864e32090135da8c23ede14fe5773244a97f7` with its earlier Swift snapshot
`0e57f983fafabfb3d20a68c37b80699ea3bf2d29` used the same five referenced Swift files byte for byte.
Xcode 27.1 passed 200 unit tests with zero skips,
one independent UI test and an unsigned Release build. Status 0 and 4 both
exposed the hidden and visible substitutions. SpecLink Host at the SwiftPM
pin ran `generate-trial` and `verify-trial` with the native BDD reader from
SpecGraph `a7531de82c0fd30160fd0c08c6c3cb76497c21b1`. The [replay](../scripts/verify_terminal_delivery.py)
matched all eight selectors and the migration control in the unit xcresult.
An edited scenario, renamed mapping, shifted parent index, UI-only bundle,
skipped case, missing status 4 and duplicate argument each failed replay on test copies.
The signed UI assertion uses the incomplete mock. The trial remains specified
and requires human review.

SpecGraph YAML lint, both claim impacts, historical replay and 97 distinct
linked scanner checks passed. SpecPM 0.2.0 validation with `make specpm-validate`
reported 0 errors and 4 baseline platform warnings. Hypercode parsed both maps
and validated current CLI/GUI and target public/store profiles with the
[standard commands](hypercode/README.md). Snapshot identities (SHA-256)

```text
f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e  specs/hypercode/current.hc
5a18b5978d57ad4e50447c923411ce875d8dad2184057c3b37552aad52244edf  specs/hypercode/current.hcs
bc3acb341000361d0eb2836fd4740e93575b02e15d33235de8f1a4708b8267b9  specs/hypercode/target.hc
5e46fa6a02346a3f7fb821b12c218d81d3d556281bba33bca31c949254b5db21  specs/hypercode/target.hcs
63f7df72b0a8751ffa96eafe48330079254ad2aa50f8985a0fa7e96a89e8c07b  specs/current-bridge.spec.yaml
b75af82282e5f7ae21803cc44f4d23a9e06e94c7640f8ce2f4a3ea045c0a37d1  specs/current-application.spec.yaml
```

## [Scanner decomposition and evidence](scanner-review.md) — 2026-12-26

The current scan draft now projects its 24 constraints to BH-SPEC-0004 and
eight refinements. SpecGraph review links close the project-side trace gaps for
scoped acquisition and startup disk aliases. The SpecPM draft text and its
evidence declarations retain their original identity. Tests exercise scoped
type replacement and the Git marker limit. Current scanner ownership,
admission policy and target composition are stable across both client roles.
See the [scanner review](scanner-review.md) for the replay, limitations and
input digests and the [map hashes](specgraph-pilot.md#validation-record).

## [SpecGraph product workspace pilot](specgraph-pilot.md) — 2026-12-26

Recovered at `800d6a139e96449611758bc0bcb8cdf6751a7377`.
The 17 draft boundaries keep their SpecPM IDs and source authority. Read-only
impact analysis follows capability providers. The startup disk refinement
adds test anchors to the current traversal claim. Git visibility is a proposed
measurement under the existing inventory, client and resource boundaries.
Runtime ownership, profiles, effects and both Hypercode maps still describe
the same system. Current and target map identities are recorded in the
[pilot review](specgraph-pilot.md#validation-record).

## MCP Swift SDK 1.0.0 through Screener — 2026-12-27

Base `800d6a139e96449611758bc0bcb8cdf6751a7377`. [Screener #25](https://github.com/SoundBlaster/Screener/pull/25)
supplies revision `c09fb293b5168f1d1926a60d28c8990b45e48a2b`. Xcode resolves
`swift-sdk` at `b91d1f08f156dafb5028e59f652b02a2ead029fa` (1.0.0).
The transport and tool migration belongs to the host tool in Screener.
BuildHunter consumes only ScreenerKit and ScreenerCore for tracing.
The app graph has no MCP server target. The existing macOS 26 deployment
target covers Screener's macOS 15 floor.

The packaging input changed. The current GUI, CLI and Store/public assembly
roles, runtime capabilities and SpecPM claims retain their prior semantics.
SwiftPM resolution belongs to build tooling and introduces no new process,
filesystem permission or runtime data flow in BuildHunter.

Local Xcode checks for this snapshot passed Release compilation and 42
macOS model and migration tests. The workspace lock, manifest and Xcode
project agree on the Screener revision. Hypercode parsed both maps and
validated the CLI, GUI, public and Store profiles. SpecPM validation
reported zero errors and the four baseline registry warnings.

Input SHA-256 at validation time

```text
ad94d07ab01176ef4819b01694bd0499644cc0b2a3fdc3707597dad5ae4bb537  macos/project.yml
bc8b7fbe0e132b18d872052511445d9e5bed5943996124f6f6f8bfdd6e8adef4  macos/BuildHunter.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved
a1fbf6a7091a020ddd00e9283d1de7a0c1efb7988041e23647f9ad851c55c386  macos/BuildHunter.xcodeproj/project.pbxproj
f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e  specs/hypercode/current.hc
5a18b5978d57ad4e50447c923411ce875d8dad2184057c3b37552aad52244edf  specs/hypercode/current.hcs
bc3acb341000361d0eb2836fd4740e93575b02e15d33235de8f1a4708b8267b9  specs/hypercode/target.hc
5e46fa6a02346a3f7fb821b12c218d81d3d556281bba33bca31c949254b5db21  specs/hypercode/target.hcs
```

## Startup disk directory aliases — 2026-12-26

Base `2b48c8f142cddec3a2bae04d3916dc0e6b0f5224`. The user reported possible duplicate paths.
A local macOS candidate observer rooted at / admitted only the ancestors
of a single Cargo.toml through Users and System/Volumes/Data/Users. Both
discoveries shared a device and inode and had distinct relative paths.
The same probe after child admission filtering returned one public finding.
Explicit Data and project scans each returned one finding. The report of
a difference consisting only of a leading slash is still unconfirmed.

SharedRuntime/Scanner/Traversal owns this host policy for CLI and GUI.
The draft buildhunter.current.scan/startup_disk_aliases claim and current
HCS binding describe the change. Managed location admission takes precedence.
Root admission, scoped access and Git nesting keep their existing contracts.
The HC structure still has the same owners and consumers. The check assumes a
live filesystem and preserves both routes on missing metadata. A later mount
change or a custom policy that prunes the public path may affect coverage.

Local macOS verification passed 123 all-feature library tests including
the split-volume observer and explicit-root checks, Clippy with warnings
denied, current HC parsing and both client contexts, and SpecPM validation
with four existing warnings and zero errors. The probe used a restricted
traversal and the local Rust library. The user's working Mac was unavailable.

A follow-up addresses the CI Clippy diagnostic in ResourceHistory.
Filtering zero elapsed time before computing the mean preserves the CPU
profile semantics for CLI and GUI. No profile format or HC role changed.
The local all-target all-feature Clippy invocation and 123 Rust tests passed.
On a live home scan the GUI catalog emitted 1,923 results and the Git
bridge emitted 65,068. Neither contained a leading slash or a repeated
path after stripping leading slashes. Both runs returned incomplete status.

SHA-256 for this revision

- `src/resources.rs` `1336467ce962e74ae22eb57a426e64cf5cf4252a583e6d6c96191817257a9884`

- `src/lib.rs` `49f0bcfb7adfbe6b2f21172ced0069713264d53f0c53aef6bc7f26c17d04e8f5`
- `specs/current-scan.spec.yaml` `abed08f2b2e2936c0a926f736783581785b41cddcd979df305c3787915994707`
- `specs/hypercode/current.hc` `f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e`
- `specs/hypercode/current.hcs` `5a18b5978d57ad4e50447c923411ce875d8dad2184057c3b37552aad52244edf`
- `docs/live-tree-scanning.md` `72ff9e2ca7e9d5d378a5173a13699a70a5466413c3bae83893e18dc888786577`

## Compact report presentation — 2026-12-21

Base `673cf769338c3fec9081c41e1ab351ee3c6867c1`. The user asked to reduce
the memory used by large interactive reports. The implementation affects
MacApplication/ReportPresentation and the
`buildhunter.current.application/view_projection` claim. ReportRetention
and the CLI profile retain the existing scanner admission and export
contract. The diagram stores compact path nodes, language bit masks, and
immutable display details. The table shares the report row buffer with
sorted indices and stable AppKit items. The current HC topology remains
appropriate; its HCS ReportPresentation binding includes the three
implementation files. Inclusive Git totals, progressive measurement,
folder navigation and report identity retain their existing semantics.

Release XCTest `testLargeReportMemory` compared the base and revised
implementation with the same deterministic 100,000 long-path rows, native
AppKit outline table and diagram model. Five sequential 1,000-row batches
then grew the report using intermediate sizes. Process footprint in bytes
was 591,938,952 versus 304,465,072 at the first complete diagram, and the
lifetime peak was 818,939,440 versus 457,245,968. Live malloc bytes after
the fifth update were 429,107,600 versus 261,945,520. Both runs passed and
had matching aggregate row counts and volume. This fixture excludes real
filesystem traversal and full Charts rendering; the peak is not a global
application memory bound. The separate rendered-table retention and two
incremental refresh performance tests passed, as did all 192 local Debug
unit tests. Local Xcode was unsigned with the invocation-scoped macro
validation bypass for pinned dependencies. SpecPM validation returned zero
errors and four existing warnings. Hypercode parse and validation passed
for client=cli and client=gui.

Source and map SHA-256 identities for this change:

- `macos/Sources/BuildHunter/Domain/ArtifactSunburst.swift` `6b007297da1bc314c1cd69e1728c2014e0a13948c533fefbab6a29409c734194`
- `macos/Sources/BuildHunter/Scanning/WindowScanModel.swift` `eba08421d99eb974909854c651445f0e63637a9a4ddfe63e6da6637e996b1290`
- `macos/Sources/BuildHunter/UI/BuildHunterWindow.swift` `21fec00d144cab3369a27889ff879e7ccf7cee7a1c6714cbb307814ec657212f`
- `macos/Tests/BuildHunterPerformanceTests/ScanPerformanceTests.swift` `7d6184aa25b4b9ff1c2994f81a0c33095c01a84af2768d0d3ab1d90ec93f87c6`
- `macos/Tests/BuildHunterTests/ArtifactSunburstTests.swift` `e7b4ab7443560e8283952e9a9681f922db0baeae002784ceeb2cb716a2b932a9`
- `macos/Tests/BuildHunterTests/WindowScanModelTests.swift` `c4ec1c1d9ac5394e2a8348758604871679011f6f3fbb072336ca147a272a21b9`
- `specs/current-application.spec.yaml` `b75af82282e5f7ae21803cc44f4d23a9e06e94c7640f8ce2f4a3ea045c0a37d1`
- `specs/hypercode/current.hc` `f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e`
- `specs/hypercode/current.hcs` `56ca52bedff7642372e3053c2127939c10c306a2fa979934fb9bec6b5b626ee4`

## Memory-aware finding admission — 2026-12-21

Base `05b29a943a129c9f02d5a218bec5df82cc031cab`, implementation
`0c504cc8a8c1d64a69065172cfc442c92c991535`. The request covers adaptive
finding limits without a preference. The two expansion steps, pressure
check and free-page thresholds are implementation choices in the draft
`buildhunter.scan.resources` boundary.

Both client=cli and client=gui retain the current HC and HCS bindings.
ScanResources still owns per-scan policy in src/scan_budget.rs.
ReportRetention still gates each payload before cloning or publication
and reserves a final warning on exhaustion. Only the threshold decision
inside that gate changes. The same ScanControl reports effective limits
through existing metadata. No new client edge, UI control, work scheduling
or response protocol is required. WorkAdmission remains fixed and may
still truncate Git scans independently. Explicit caller budgets stay fixed.

Local validation included 121 Rust library tests, Clippy, Release artifact
scanning on TB5 with 179,864 rows and five access warnings, and SpecPM
with zero errors and four existing warnings. The Release MAS composition
built with sandbox entitlement. Runtime memory probing in that sandbox
remains unverified. Map review covered the unchanged roles above.

SHA-256 at the implementation revision

- `src/lib.rs` `3b3a52a9c231b6fec4ec6fd5e2a728bf22cfb6bb55d7b9c291e7592fd8b10a89`
- `src/scan_budget.rs` `f951f8fb3c62abce170c6ffd9408d0c3be603dcaf7bebbdf58178c936bdae1e7`
- `specs/resource-budget.spec.yaml` `773923331c0c6dfd3695203de851dfe5dd2dd386a3a9050af37c5eb5af1d23be`
- `specs/hypercode/current.hc` `f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e`
- `specs/hypercode/current.hcs` `6a0d4175240c2b29cb378eac076d1dffe31e00a2f1b5206447a320eb5c851806`

## Paged listings and artifact sizes — 2026-12-21

Source base `a2b0a16d7becabf7c52363f01cafba60eeec1d84`, implementation
`0d5d126e2c2a81f07d55ffbb359461b06f82d822`, Hunter
`ff3c5918adf66747ba510934900389d209e25112` (Hunter #32).
The request covered bounded processing of wide directories and early size
updates for ordinary scans. The second visit, 512-entry replay batches and
shared size observer are implementation choices. The updated contracts are drafts.

The existing OrderedCollection, HunterDirectoryListing, Scanner,
CatalogEventTransport and RustSwiftBridge roles own this change. See
`paged_directories`, `directory_listing`, `listing`, `size_observer`,
`catalog_progress` and `artifact_progress`. Selection, worker responses,
generation filtering, marker scope, Git scheduling, cancellation and single
completion retain their prior obligations. Earlier R5 truncation and catalog
v1-only evidence describes the previous implementation. The worker's first
visit now retains classification facts even when it releases child pages.
A live tree can change before replay. No snapshot guarantee is implied.

Local arm64 checks with Rust 1.100.1 included `cargo fmt --all`, all-feature
Clippy with warnings denied and all-feature tests for build-hunter and
hunter-fs-core (276 each in debug and release). Both vendor checks, 22 scoped
scanner integration tests, 18 CLI checks and 191 Debug BuildHunterTests
passed during development. Xcode used the local scheme and per-command
macro validation bypass. No local UI runner result is claimed.

Release C callback comparison against the base with built-in GUI rules,
profiling and default limits, alternating five runs per mode after warm-up
on an external SSD. All six completed datasets matched on paths, target IDs,
bytes and partial flags. On a single 64 MiB artifact with 18,432 empty leaf
directories, median time to nonzero bytes fell from 194.46 ms to 25.03 ms
and total time changed from 194.52 ms to 204.26 ms. Across 120 projects,
total time changed from 245.25 ms to 241.15 ms. The four existing build
trees showed mixed timings. These results measure publication before UI
rendering. A separate live-tree test crossed the old 8 MiB listing stop
without raising the budget. The global finding limit still applies.

Hypercode parse and validate with current HCS for client=cli and client=gui
passed. SHA-256 of HC, HCS and the local Hypercode executable respectively
`f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e`,
`6a0d4175240c2b29cb378eac076d1dffe31e00a2f1b5206447a320eb5c851806`,
`f9631fa8c2dcfe6c1afd57c4919617e13e84838bfc289fb94440740231684e76`.
SpecPM 0.2.0 `make specpm-validate` passed with zero errors and four
existing warnings. Structural checks alone cannot establish runtime behavior.

## Hybrid Git inventory — 2026-12-21

Source base `eb72cc9a5f3c664785309f9c31b1bce628524338`, implementation
`b9cd0f5e3569aec813cc4758d44f0df58dd3c57d`, Hunter
`041d81a4c1607624ba55bed4499f454532f12b1e` (merged via Hunter #31).
The user asked for independently selectable traversal and progressive totals.
Weighted dispatch, the 25 ms first tick, 100 ms cadence and 256-row batches are implementation
choices. All changed contracts remain descriptive drafts.

The existing GitStorage, ScanSession, GuardedQueue and ByteAggregation roles
cover these strategies. The coordinator owns progress, so no independent
event producer or additional session is introduced. Updated current HCS
bindings, `git_inventory`, session assembly, `git_transport`, `git_storage_mode`
and finding retention. Existing `generation`, `backpressure`, cancellation,
single completion, physical scope, ordinary catalog policy and final accounting
still apply. Earlier Git timing and v1-only source receipts describe the old
path. See [the TB5 comparison](../docs/git-progress.md) for timing definitions
and the limits of the new evidence.

Local macOS arm64 verification on the implementation above excluded user edits
to the Xcode scheme and strings from the commit. Rust 1.100.1 passed formatting,
all-feature Clippy with warnings denied, and 270 tests in each of debug and
release across the host and Hunter core with all features. The plugin scanner
passed 22 integration tests. Both vendor checks and 18 release CLI tests passed.
The Xcode Debug BuildHunterTests suite passed 190 tests including live Swift
bridge delivery and Stop. This run used the local scheme and per-command
macro validation bypass. No local UI runner evidence is claimed.

Hypercode parse and validate with current HCS for client=cli and client=gui
passed. SHA-256 of HC, HCS and the local Hypercode executable respectively
`f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e`,
`fb867b5ee09127538256cf8df5fc5e11a9143db7e05cac58910abce812f84035`,
`f9631fa8c2dcfe6c1afd57c4919617e13e84838bfc289fb94440740231684e76`.
SpecPM 0.2.0 `make specpm-validate` passed with zero errors and four existing
platform warnings. Structural checks do not exercise the scheduling policy.

## Rolling profile panel — 2026-12-21

The macOS report panel used a zero-based automatic axis after the first
samples had been evicted. The remaining interval occupied a shrinking part of
the plot. `buildhunter.current.application/live_metric_rendering` now describes
the retained, absolute time domain and simultaneous replacement of the plotted
series. WindowSession supplies the samples to ReportPresentation in both scan
modes. This presentation detail stays inside the existing role. The producer,
`resource_disclosure` gaps and totals, `generation`, `git_storage_mode`, CLI,
scanner policy, catalog, and target architecture are unchanged. Draft only.

Base `e10271a1e6e023365ba7a46463dcd02ff42878ba`, implementation
`378dc63b119da7a3b9eb58fd5619311be40c67e0`. Local scheme and string catalog
edits are outside the change. Current HC and HCS SHA-256 respectively
`f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e`
and `ed5240bf1c86768cd66a22abb8dd686362d31d685bc1910cfa707dd7b960bbb7`.
Hypercode CLI SHA-256
`f9631fa8c2dcfe6c1afd57c4919617e13e84838bfc289fb94440740231684e76`
parsed current.hc and validated current.hcs for cli and gui with the commands
in hypercode/README.md. SpecPM 0.2.0 `make specpm-validate` returned zero errors
and the four baseline platform warnings. These checks cover structure only.

All 188 BuildHunterTests passed on macOS arm64 Debug, including
`ScanProfileTests.rollingTimeAxis`, series gaps and lifetime statistics. A local
NSHostingView replay at 552.6 seconds showed the plot across the panel with
the same lines and fill present in 36 consecutive captures. A separate local
Debug comparison with a full history, the size-sorted table, 80 synthetic
bare repositories and 20,800 rows took 10.1 s before and 4.8 s after. These
temporary probes describe one machine and do not establish the cause of all
slow scans. The initial local unsigned UI runner exited before connecting.
The UI test covers switching units, separate from the replay. The archived
2026-10-24 receipt applies only to the earlier label workaround.

## Git storage — 2026-12-19

The user requested Git discovery, worktree and storage details and free access
in the Store edition. CLI and GUI Git inventory is a separate opt-in policy.
The shared GitStorage role folds into `buildhunter.current.scan/git_inventory`.
`buildhunter.current.bridge/git_transport` transports inclusive parent IDs.
`buildhunter.current.application/git_storage_mode` covers the CLI, windows,
outline, diagram and exports. No change to `buildhunter.catalog.scan`, templates
or plugin admission. Git uses the existing scanner outside catalog selection.
This is a descriptive draft. No owner acceptance or general conformance is inferred.

Base `e44e4c6fc7d6b044ce7253edd5ed100b139180e7`, implementation
`195a3eb5755b141596c1f95b595be29010fa02ac`. Local scheme and string-catalog edits
were outside the commit. Current HC / HCS SHA-256
`f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e` /
`f3fbce4f0bba86533684c5c4271583971beeeaa10b1c1408427fdf7271e666c2`.
Hypercode CLI SHA-256
`f9631fa8c2dcfe6c1afd57c4919617e13e84838bfc289fb94440740231684e76`
parsed current.hc and validated the current cli and gui profiles with current.hcs
using the commands in hypercode/README.md. SpecPM 0.2.0
`make specpm-validate` reported zero errors and the four baseline platform warnings.

Local evidence for this change supersedes older receipts only for the affected
paths. Rust all-features tests passed (112 with the advisory timing test filtered,
also run separately in default features). Locked Release CLI integration and
migration suites passed (18 and 3). A disposable Git repo, real worktree,
nested checkout and bare store exercised repacked objects and direct root scans.
Xcode Debug BuildHunterTests passed (187) including native outline expansion,
parent IDs, diagram accounting, CSV/JSON and read-only CLI access planning.
Macro validation was skipped for this invocation. This does not establish live
StoreKit behavior, hosted CI status or safe reclamation. Shared checkouts beyond
the selected tree and incomplete Git layouts remain outside coverage.


## Sandboxed command-line entry — 2026-12-12

The `CommandLine` role now shares `src/cli.rs` between the standalone Rust
binary and the app executable's `--cli` entry. `CommandLineAccess` is folded
into `buildhunter.current.application`: the host obtains and retains
security-scoped directory bookmarks, requests read-only access for scans and
writable access for profile outputs, and passes control to the same CLI. The
same Rust parser validates arguments before any access prompt. Because the
sandboxed launcher replaces the process working directory, that entry requires
absolute scan and profile paths; the standalone CLI keeps its existing cwd behavior.
The new `sandboxed_cli_access` claim describes this draft assembly; it does
not claim App Store acceptance or change scanner/catalog ownership.

Baseline: public main `0f36eb7` (the pre-existing Xcode scheme and
`Localizable.xcstrings` edits are excluded from the commit). Rust tests: 109 passed with the
existing advisory timing case filtered; CLI integration and migration suites:
16 and 3 passed. Six Swift access-planning tests passed in an isolated
SwiftPM harness. A signed Debug app completed `--cli --help` and
`--list-filters --json`; an external fixture scan and repeat after process
exit succeeded with a saved bookmark. Invalid language and exclusion arguments
exited with status 2 without requesting access. The external profile-folder
picker and repeated profile write succeeded; a signed sandbox probe also
restored an own-container bookmark across launches. A sandboxed working-directory
probe showed that macOS replaces the caller's cwd; the updated app rejects
missing or relative paths before prompting and successfully scans an absolute
path with the saved bookmark. Xcode built the app with
pre-existing local localization edits, while its test
runner failed to connect before executing tests. SpecPM reported zero errors
and four baseline platform warnings. Hypercode CLI was unavailable; changed
maps were not structurally validated. All older runtime receipts remain
historical and do not establish the new CLI flow.

Source SHA-256: `src/cli.rs`
`10d067f136acfca4a01d4e5ac24ba5b3980fd125c81637659fe8c5fd05d941de`;
`CLIFolderAccess.swift`
`377e032b220cc23433bedcd93794e91d440b45bd9efc79edd427f252d6476ce7`;
`BuildHunterEntryPoint.swift`
`11bb26c26a73ce7f66fa30e7639c900c529dfe6867c7a762186a62ed438c91ab`;
access tests `c372febb036657bb745dee0cc5302b3ba397bf0d46439c1b1f242515dcb4989a`.
Current HC/HCS SHA-256:
`280c9741dceb58fc769c4a48a498450ab2d15baf446b7b393698c8eb7edef686` /
`72527224774dd9e1827d5dfe688c9b321d634686ab75fb8fbed083c98ec191ff`.

## Application icon refresh — 2026-11-22

The user-edited layered icon is copied from the local prepared Store composition
into `macos/Resources/BuildHunter.icon`. The existing XcodeGen resource and
`ASSETCATALOG_COMPILER_APPICON_NAME` wiring is unchanged. This is presentation
within `buildhunter.current.application`; scanning, delivery boundaries, maps,
and parent obligations are unchanged. No new runtime requirement is accepted.
The icon document and source image SHA-256 are respectively
`e74a7ad6ed5ef45f865ea21ded5d25e0ab0103a6487ee0d2034f6e619af6db9b` and
`211fdcdf8e36680ab3d682e87e69f0080bcc2a4da42f2aeb7fe59beee3f8d64f`.
The copied document matches the user's saved composition byte-for-byte. SpecPM
validation reported zero errors and four existing abstract-platform warnings;
Hypercode CLI was unavailable and no map changed. Building and visually checking
the compiled icon are separate evidence from these source checks.

## Literal suffix marker — 2026-11-16

Consumer goal: recognize a generated directory by a project-named sibling without
reading file contents. Source baseline before this change: `f38fdb0f709c8221ae09f2761026ba808ef23643`.
`MarkerVocabulary` and `ClientMarkerAcquisition` remain folded into
`buildhunter.catalog.scan`; `MarkerAcquisition` remains folded into
`buildhunter.plugin.scanner`; pure validation remains `buildhunter.plugin.policy`.
The new suffix acquisition constraints are draft descriptions, not acceptance
of a new root-confinement guarantee for pathname clients. The strict profile
continues to exclude the selected root's parent; the clients continue to allow it.

Local execution on the modified tree: root `cargo test --locked --offline` passed
103 library and 5 CLI tests; independent policy and scoped-scanner suites passed
23 and 22 tests respectively. `scripts/test_plugin_contract.py` passed 14 tests;
`make specpm-validate` (SpecPM 0.2.0, registry at 127.0.0.1:8081) reported zero
errors and four baseline platform warnings. The Hypercode CLI was unavailable;
the edited map properties have not been parsed or validated by Hypercode here.
These results do not prove GUI rendering or deployed application behavior.

Modified source identities, SHA-256: policy `lib.rs`
`e970d33b89eca1bdb2ee20ca1841e061f0a305dbbe5dabfcc8bc595051e845b7`, validator
`01a9a39d6d2b8b96dbb16e5e21883389854cf49bae0aa5dbd444d004e9a01938`, client
`fd94da1db42682c387beae627f35bdac3ccac69fa3d545e8f4cc090da6208687`, scoped
acquisition `45e329c9d03b16875261d6a48b7e3b81057d18543f7a4036d54125cca502f1dc`,
and current map properties `8f921972779667f21174471c348d7e0b4143c35c454036aa3028b8ef60ca2d8f`.

## Navigable Other groups — 2026-11-14

`MacApplication` / `buildhunter.current.application` keeps diagram grouping
inside its existing UI projection boundary. Other opens a virtual group of the
captured hidden children, supports nested groups and Up, and exposes no group
filesystem URL. New measurements can promote larger children into visible
slots while retaining survivor order and colors; the existing minimum-angle
limit can still aggregate an entire narrow branch. Group membership is captured
on entry. No scan, deletion, or filesystem authority changes. Existing historical
diagram evidence does not establish this behavior. A local Debug run on a
30-folder fixture exercised two nested groups and Up with Screener markers and
frames; this is not evidence of behavior under a concurrent live scan. The
focused diagram suites passed 52 tests; SpecPM reported zero errors and four
existing abstract-platform warnings. Hypercode CLI was unavailable. Source SHA-256:
`5d0fca85f94219ab8a50a69a986833a7ec3c95ef3040b6898b1fd7dccf242480`
(`ArtifactSunburst.swift`),
`66eb31be1a12502a93f2ac644862e5e9585dbbbd752c4d29e7b421b65dbe6c70`
(`ArtifactDiagramModel.swift`),
`cdb87526540af0ecec155a28607cbe204ca8753707c0da8712051a22264718f2`
(`ArtifactDiagramWindow.swift`). The existing composition map and parent
obligations remain unchanged; this interaction is folded into the application
role rather than introduced as a separate process or filesystem boundary.

## Diagram colors at the first visible split — 2026-11-14

The `MacApplication` diagram palette assigns distinct colors at the first visible
split below a single-child chain. Existing colors remain stable when a later scan
revision reveals more branches, including above an already visible split; explicit
navigation starts the destination's palette as before. This affects the diagram
presentation within `buildhunter.current.application`; scan, report ownership,
access and parent assembly obligations are unchanged. Current HC composition and
bindings remain unchanged. This is presentation behavior, not an accepted new
boundary requirement. Earlier visual observations are historical and do not prove
the changed rendering. SHA-256 of `ArtifactSunburst.swift`:
`67a583f6e2013296271837b679d07b133371a3e4a6f221aa0b409fcbfc0eaf68`.
Focused `ArtifactSunburstTests` and `ArtifactDiagramModelTests` passed locally
(51 test cases); SpecPM 0.2.0 with the local registry reported zero errors and
four baseline platform warnings. Hypercode CLI was unavailable. On the real
seven-artifact reproduction, a local Debug app showed distinct colors at the first
split; Screener session `0289F60C-6897-4639-BDF5-8EC5636585F8` recorded descent
and return. This observation does not establish behavior for all reports or the
signed Store build.

## Website app icon — 2026-12-27

The landing, support and privacy pages use the macOS 1.0.2 (21) icon for
the brand image and favicon. Both references use the PNG SHA-256 prefix
`8eb6e4d2e968` to refresh cached images. For draft `buildhunter.delivery.website`,
`constraints.destination`, `constraints.publication`, `effects.remote_write` and
`effects.public_read` retain their meaning. Only the static content changed.
The Trigger, FTPSUpload and PublicVerification roles, hosting path, TLS checks
and digest comparison stay the same. The existing website HC/HCS bindings
still cover the workflow.

At `33b835c32a`, all six HTML references matched the icon digest.
Hypercode (SHA-256 `44ce61494b3a88af849db10ebd7914638a8aa36427a98b2a9e336353dffe3cef`)
passed `parse specs/hypercode/website.hc` and `validate specs/hypercode/website.hc
--hcs specs/hypercode/website.hcs`. SpecPM 0.2.0 via `make specpm-validate`
reported zero errors and four baseline warnings. These local checks cover
the source. Publication requires a fresh comparison with the hosted files.

## Website stylesheet caching — 2026-11-09

The landing, privacy and support pages reference a content-versioned stylesheet
URL so browsers fetch updated styling despite the hosting cache. This presentation
change leaves `buildhunter.delivery.website` claims, the website HC composition,
FTPS publication and public verification unchanged. The stylesheet's SHA-256
prefix in the URL identifies the current CSS; prior validation remains historical.

## Website redeployment — 2026-11-09

The FTPS upload now enters the existing fixed destination instead of attempting
to create it. The hosting operator must provision the directory and grant access
before deployment. This changes the draft `buildhunter.delivery.website`
destination and remote-write claims; trigger, TLS, non-deletion, public verification,
HC composition and `buildhunter.delivery.ci` obligations remain unchanged.
Workflow SHA-256: `243140a4e8d6ba157f19dd1b0592286f3047b19d2b8646bfa7afce15ec5f5b87`.
The map identities and prior validation below are historical; they do not establish
successful deployment of this revised workflow.
SpecPM 0.2.0 `specpm validate . --json` returned zero errors and 34 unresolved
external-capability warnings without a registry. `make specpm-validate` could not
verify the configured registry baseline: `/v0/packages` returned HTTP 404 on
127.0.0.1:8081. Hypercode CLI was unavailable; the HC/HCS files are unchanged.

## Cancellation test synchronization — 2026-11-08

The Rust cancellation witness now synchronizes a worker's metadata probe with an
external cancellation request instead of assuming a 1 ms sleep overlaps measurement.
The controlled worker scenario disables speculative prefetch, which can measure a
candidate before discovery; a separate witness covers cancellation after discovery
through the default legacy policy path. Both scenarios passed locally on macOS with
default features and `--all-features`. This changes test orchestration only:
`buildhunter.current.scan/terminal` and `scan_lifetime`, current/target maps and
runtime behavior are unchanged. The tests are bounded observations, not a proof of
all possible cancellation races. Existing historical receipts remain historical.

## Website delivery boundary — 2026-11-08

The new `.github/workflows/deploy-buildhunter.yml` introduces an independently
triggered production website publication boundary. Draft
`buildhunter.delivery.website` and `hypercode/website.hc` / `.hcs` map the
trigger, credential-backed FTPS remote writes and HTTPS verification. The
consumer is the site operator; app runtime and MAS profiles are not affected.
The existing draft `buildhunter.delivery.ci` covers stack evidence and is
unchanged; publication approval, DNS, hosting availability and App Store
submission remain outside both its claims and this recovered boundary.
Source baseline: PR #156 head `82911221e789560974c097af22e365d46b100ef9`;
the subsequent specification edits describe this boundary. Historical receipts remain
historical. No owner acceptance or successful FTPS/HTTPS deployment is inferred.

The standalone workflow needs GitHub Actions, FTP environment credentials and
hosting access; these are external operator prerequisites, not provided by the
CI gate. `requires.capabilities` stays empty for this boundary rather than
claiming the CI gate provides deployment. Its prerequisites are explicit here.
SHA-256 of workflow: `bbf9389b4c24d12c99fd41dd905ef927f7c709cc1ea2bc63eb9639fbfc74ae22`;
map HC: `0dbe6f4d4f311bcef2dd28fb96fbe8775a2e4a7d926ca0a6b0331fc05f0a3522`;
HCS: `c18cd649234a44728248850474d648aed1c951ba19d6bb99ff448b926382792c`.
Local SpecPM 0.2.0 structural validation returned zero errors and 34 unresolved
external capability warnings without the registry. The default registry on
127.0.0.1:8081 returned HTML instead of the registry JSON endpoint. With a
temporary read-only server for the existing registry index on port 18081,
`make specpm-validate SPECPM_REGISTRY=http://127.0.0.1:18081` passed with zero
errors and the four baseline platform warnings. This validates metadata only;
the default registry and its package downloads are not restored. The local
Hypercode Release binary parsed and validated the new HC/HCS map with no issues.
Its structural validation does not verify the deployed workflow.
Neither structural validation nor source inspection establishes deployment.



## SpecPM diagnostic baseline — 2026-11-07

`buildhunter.delivery.ci` retains its existing contract and HC map: the change
adds a guard unit test to the existing classifier step, without changing stack
planning, gating, or scheduling. Implementation revision: `e9e5c9a`.
Locally `python3 scripts/test_check_specpm.py` passed; `make specpm-validate`
passed against the existing local registry index with zero errors and four
allowed platform warnings, and failed when the registry was unavailable.
Hosted CI exercises the guard but does not validate the local registry or prove
runtime scanner behavior. Existing validation receipts remain historical.

## Symlink entries and potential findings — 2026-11-07

Goal: show a matching symlink itself as a potential cache location without
following or measuring its destination, while accepting a symlink marker as a
present entry. Baseline: BuildHunter `84ce408234e3f605933b3cd62bb1ec58c1d80013`.
The changed boundaries are `buildhunter.plugin.policy/fact_boundary`,
`buildhunter.plugin.scanner/marker_scope,routing`,
`buildhunter.catalog.scan/compatible_profiles,potential_symlinks,event_lifetime`,
`buildhunter.current.scan/symlink_scope`, `buildhunter.current.bridge/payload_ownership`
and `buildhunter.current.application/finder_handoff,cli_profile`. The HC roles
are MarkerVocabulary, ClientMarkerAcquisition, CatalogEventTransport,
CandidateClassification, MarkerAcquisition, ArtifactInterpretation and the
existing application presentation/Finder roles.

Observed implementation: regular and dangling marker symlinks count without
target access. A named, unambiguous possible match has an unknown size and a
terminal event. The stronger scoped scanner remains distinct from the pathname
client; retained legacy numeric policy keeps its earlier marker behavior. The
symlink projection cannot prove the target kind or inspect markers inside the
target, and marker-only targets without a necessary name or an explicit
symlink-kind comparison do not become findings.
Historical fixture and receipt files remain historical. Source hashes, tool
identities and current verification are recorded in
`validation/symlink-entries-20261107`; tests and structural validation do not
prove a Finder handoff completed or MAS sandbox acceptance.

## Code quality reporting — 2026-11-06

The CI map includes an advisory Linux quality report alongside existing checks.
It does not alter product behavior, accepted BoundarySpec claims or required
stack gates. Its duplication and complexity figures are heuristics, not evidence
of runtime correctness. See [code-quality policy](../docs/code-quality.md).
Local validation against source revision `f3f6994d5d1bd6d5207d105805444bc8826c0d88`:
the original report included inline tests and is superseded by production-only
source selection; Hypercode parsed the CI map and
validated both stack contexts with no issues. `specpm validate . --json` returned
zero errors and 54 dependency warnings. Hosted workflow execution remains to be
verified separately. The production-only selection and report were rerun locally;
the source-selection unit tests cover conditional production branches, line
preservation and external test modules.
Two deliberately independent event-mapping and UI polling fragments carry
narrow reporting suppressions; this changes no runtime contract or topology.

The client and plugin scan adapters share the `CandidateNodeKind` to policy
`NodeKind` conversion in `client_scan.rs`. Their separate traversal, symlink and
marker policies remain unchanged; current scan and plugin boundary claims and
the HC topology are unaffected. Local validation: eight client-scan tests and
18 plugin-scanner tests passed; Hypercode validated the CLI and GUI current-map
contexts. SpecPM returned zero errors and 54 warnings. Hosted CI is separate.

Latest feature slice: [R7 file-backed user templates](../docs/user-templates.md),
2026-10-25 feature branch. Its contracts/evidence are recorded below and in
`validation/user-templates-20261025`; it does not close CLI/SDK/Store delivery.

Latest state: [merged-main audit, 2026-10-22](../docs/modular-refactor-audit-20261022.md).
Public baselines: BuildHunter `6dcf9ba91e67c7d5f3270369d05e03d01da1db5e`,
Hunter `f1c9f921fed2ea04aa8e67b84075d9fd3a504e2d`, Rifle
`693a284123faaa1ad3192cd88b259ba97a7b5910`. The planned common-code extraction
is implemented; R1–R8 distinguish dependency alignment, default plugin migration,
new safety/resource work and delivery. Draft acceptance is not promoted.
The current audit supersedes historical next-step descriptions below; dated
implementation receipts retain their original scope.

## Goal and current scope

Consumer goal: refine module boundaries for **Hunter / Rifle / BuildHunter /
Arsenal** using current implementation evidence before extraction. Completion
level: reviewable descriptive drafts, source bindings, target ownership and
parent obligations. The historical recovery pass authorized no runtime changes or application
acceptance. Later implementation passes are separately authorized and evidenced below.

Historical recovery baseline: `48badf9e097783505151dd47fbafe290f0af25e2`.
Historical pilot follow-up baseline: `6bab3c34684e81f14fbacd03445d297038edd9b3`, with
changed inputs pinned in `validation/plugin-scanner-20261014/source-identity.json`. User's dirty
Xcode scheme is excluded from claims and preserved; its digest is recorded.
Design documents are working-tree inputs pinned separately from source revision.
Current/target map identities are independent of source identity:
[identity record](evidence/modules-20261013/source-identity.json).

## Coverage

Initial recovery coverage below is retained for provenance. Current implementation
ownership, remaining requirements and evidence limits are in the linked audit.

| HC role/path | Consumers / profiles | Contract or folding/exclusion | Source/map baseline | Evidence / review | Unknown / next action |
|---|---|---|---|---|---|
| Current SharedRuntime.Scanner | CLI, GUI; portable / optional macOS bulk metadata | `buildhunter.current.scan`; traversal/measurement/cloud/QoS/profile folded | pinned source + current map | source review; draft | C3/C5; deeper backend/resource math not recovered separately |
| Current SharedRuntime.ArtifactClassification | CLI policy; GUI SpecificationCore | `buildhunter.current.classification`; selection/prefetch/markers/filter catalog folded | same | source + test source; draft | C1/C2; catalog not plugin runtime |
| Current SharedRuntime.RustSwiftBridge | GUI finite-table / callback fallback | `buildhunter.current.bridge`; queue/access/table folded | same | source + test source; draft | C4; new ABI not frozen |
| Current Clients.CommandLine / MacApplication | CLI; macOS window, diagram, warnings, Settings, export | `buildhunter.current.application`; client effects and projections folded | same | source review; draft | C6; full Charts/layout/OS actions runtime outside recovery |
| Target Hunter and its parts | Any future in-process client | `hunter.design.scan`; internal roles folded | target map + design hashes | desired/inferred obligations; draft | Generic fact acquisition and cancellation/memory contract |
| Target Rifle and its parts | Public/private catalog authors; BuildHunter adapter | `rifle.design.rules`; schema/validation/plan/evaluation/SDK folded | pinned Rifle 693a284 | pure programs/catalog/identity implemented; architecture spec draft | Swift SDK and product integration |
| Target BuildHunter and its parts | Public CLI/macOS product, paid composition | `buildhunter.design.product`; basic rules/policy/assembly/UI folded | same | design + migration review; draft | C1–C6 decisions and parity acceptance |
| Target Arsenal and its parts | Private Store composition | `arsenal.design.catalog`; packages/fixtures folded | same | design only; draft | Private license, catalog content and integration CI |
| Target StoreDistribution | Store publisher | Folded into `buildhunter.design.product/edition,store_delivery`; not a separate spec/repo promise | current target map | BuildHunterMAS repository created; design draft | Release pipeline pending |
| Future universal search / index / LLM | Future separately named product | Deliberately excluded, not an unexplored BuildHunter requirement | ADR/module design | owner explicitly deferred | Separate product planning later |
| Detailed chart geometry, SwiftUI layout, full native accessibility, profiler numerical conformance, Screener fidelity | Current product users/developers | Outside this extraction-contract scope; coarse presentation/profile roles only | current source identity | not fully recovered/verified | Separate deeper recovery if those boundaries change |

## Passes completed

1. Oriented source entrypoints (`main`, App scenes, scan/FFI, generation reducer),
   previous ADRs and commercial plan; no existing BuildHunter maps/spec package.
2. Pilot: current scan + bridge lifecycle, a representative capability spanning
   Rust effects and Swift consumer ownership; surfaced marker and queue limits.
3. Expanded to artifact classification/client assembly; described significant
   boundaries without creating a package per private type or view.
4. Reconciled four target modules and Store composition; created claim/assembly
   matrix with C1–C6 instead of rewriting legacy behavior to match desired design.
5. Simplified maps: shared runtime once, independent clients retained, profile
   differences in HCS; current and intended architecture kept separate.
6. Authored eight draft BoundarySpecs in one descriptive SpecPackage. This package
   is a planning/review artifact, not four released library SpecPackages. Future
   repository release boundaries and versions will be established on extraction.
7. Reviewed bindings/capability declarations and validated structures; actual
   commands, tool/schema identities, warnings and limits are in the
   [validation record](validation/modules-20261013/README.md).

## Review correction — 2026-10-13, PR #63

- C6 / `buildhunter.current.application/constraints.effects_scope`: narrowed the
  observed read-only guarantee to scanning/Finder/copy. Explicit report/profile
  outputs may be inside the target; preferences/clipboard have separate effects.
  This corrects a draft observation, not owner acceptance or a change to PRD BH012.
  The broad PRD target-mutation wording and its explicit export exception still
  require owner interpretation before promotion to an accepted precise contract.
- Corrected the historical whitespace-check coverage claim and added an explicit
  baseline-to-result check. Original command outputs remain untouched.
- No source or map changes: all current/target roles, profiles and other claim IDs
  retain their prior scope. New contract/document digests and structural checks:
  [review validation](validation/review-fixes-20261013/README.md).
- Detailed contracts remain drafts pending the owner's architecture review.

## Reader review — 2026-10-13

Reworked `docs/modular-architecture.md` after owner feedback that unexplained
terms and abrupt jumps made the architecture hard to review. The document now
introduces public/self-build and paid Mac App Store delivery first, defines
plugin/target/fact/marker/IR/plan/FFI, walks one finding through the proposed
adapter, and separates repository ownership from runtime modules and delivery.
The private release repository remains a proposal with an unapproved name.

Affected target claims: `hunter.design.scan`, `rifle.design.rules`,
`buildhunter.design.product` and `arsenal.design.catalog`; their ownership and
interfaces are unchanged. C1–C6 and current contracts retain their scope.
No new API/schema, code extraction or owner acceptance is implied. Maps and
BoundarySpecs remain unchanged because the revision explains the same boundaries.
Historical hashes refer to earlier prose; current document identities and fresh
structural validation are in the [reader-review record](validation/reader-review-20261013/README.md).

## Acceptance and verification

- Accepted by owner: names, product direction, public/private split, future
  universal app separate and deferred.
- Not accepted as detailed requirements: newly recovered normative constraints,
  exact future APIs/schema and behavior changes needed for C1–C6.
- Source-reviewed: the entrypoints and contracts above with pinned file digests.
- Structurally checked: HC parse/cascade/contracts for four profiles and SpecPM
  package validation, with dependency warnings retained and explained.
- Not run here: app tests/builds, live home scans, Store archive/review or plugin
  benchmarks. Historical CI/runtime reports do not validate new target modules.

Draft coverage is complete for this **module-refinement scope**, not the whole
application behavior. Next useful boundary: `Rifle.RuleModel + Evaluation` and
`BuildHunter.ScanAssembly` facts/selection seam after C2/C3/C4 owner decisions.

## Maintenance and continuation

Follow root AGENTS.md for every code change. Re-read actual source, identify
affected claims and refresh bindings/evidence. Record unchanged-contract reasons
and preserve historical map/source/validation snapshots. If changing a folded
boundary needs more consumer detail, recover it then; an old coarse map does not
prove unchanged semantics. Add a dated pass/evidence directory rather than
overwriting the baseline above. Do not mark a target contract implemented merely
because a new repository exists or its structural validator succeeds.

## Plugin contract pass — 2026-10-13

Scope: concrete reviewable v1 package/program contract, typed facts/predicates,
unknown/conflict semantics, limits, compatibility and examples. See
[contract](../docs/plugin-contract-v1.md) and
[validation](validation/plugin-contract-20261013/README.md).

Updated target claims: Rifle `predicate_semantics,wire_validation`; BuildHunter
`plugin_adapter,match_conflicts`; Hunter `plugin_fact_acquisition`; Arsenal
`shared_plugin_contract`. Existing current contracts are unchanged. The map's
RuleModel/CatalogValidation/Evaluation, ScanAssembly, MetadataMeasurement and
PluginFixtures roles already cover these responsibilities; map composition is
unchanged. No new boundary or runtime module is introduced by the schema tests.

Acceptance remains draft. Executed evidence covers JSON wire shape and document
structure; semantic evaluation, SDK export, JCS and filesystem integration remain
unimplemented. Next implementation boundary is the pure Rifle evaluator after
review of the proposed unknown/conflict, probe scope and limit decisions.

## Plugin vocabulary review correction — 2026-10-13

PR #65 review found that the architecture and ADR advertised artifact-ancestor
facts beyond the concrete v1 binding schema. Reconciled the overview, ADR and
contract: v1 exposes name/kind/own-parent markers only; ancestor classification,
nested presentation and totals belong exclusively to BuildHunter host policy.
Updated `buildhunter.design.product/plugin_adapter`; current implementation
contracts and map composition are unchanged. Added a schema rejection regression
for ancestor bindings. No new binding, runtime behavior or owner acceptance.
Fresh evidence: [vocabulary review](validation/plugin-vocabulary-review-20261013/README.md).

## CI scheduling — 2026-10-14

Added conservative job-level change classification and tests. Documentation/spec
changes retain lightweight schema validation while heavy Rust/macOS/performance
jobs depend on the complete event diff. Manual/unknown comparisons run full CI.
See [policy](../docs/ci-change-policy.md). All current/target BoundarySpec claims
and HC maps remain unchanged: scheduling affects validation execution, not product
behavior, module composition or accepted contracts. Historical evidence is retained;
fresh checks are in [CI validation](validation/ci-gating-20261014/README.md).

## Pure plugin adapter and BuildHunterMAS — 2026-10-14

Baseline implementation: 998b1319fc2761a30f4f1db4df8d9bf35548f6fa.
Added observed opt-in PluginPolicy/CatalogValidation/EffectivePlan/CandidateClassification
roles and `buildhunter.plugin.policy` contract. Current maps now bind this pilot
separately from legacy ArtifactClassification. Rifle is pinned to merged 693a284;
public Cargo dependency reads use HTTPS for credential-free hosted CI, Git remotes SSH.

Existing current scan/classification/bridge/application claims remain unchanged:
no scanner/FFI/client wiring is performed. src/lib.rs adds only a feature-gated
module and an explicit u64 type in an existing test (serde_json adds another
PartialEq impl). Original evidence stays historical; full Rust regression checks
plus fresh map/spec checks are recorded in
[adapter validation](validation/plugin-adapter-20261014/README.md).

Host-origin validation, refs/types, reserved IDs, exclusions/probe elimination,
three-valued target aggregation and sorted diagnostics are implemented in a pure
API. Filesystem acquisition, current default parity C2–C4, UI notices and performance
acceptance remain pending. No new recovered requirement is accepted by test success.

Owner supplied BuildHunterMAS as the approved private release repository. Access
and privacy confirmed; local SSH clone contains a README, not a working release
pipeline. Target StoreDistribution map retains its role but now names BuildHunterMAS.
Arsenal content and Store signing/publishing remain separate work.


## PR #67 review corrections — 2026-10-14

Three findings addressed: refresh the map entrypoint, rebind both map baselines
and isolate optional plugin dependencies from default CLI Cargo resolution.
PluginPolicy now resides in independent `crates/buildhunter-plugin-policy`, with
its own lockfile, explicit CI checks and no root workspace dependency. Root
Cargo.toml/Cargo.lock/src/lib.rs are restored to the pre-pilot source state.
`scripts/test_offline_cli.py` checks and installs the CLI using an empty Cargo
home with `--locked --offline`, then runs the installed executable.
Affected claims: `buildhunter.plugin.policy/opt_in` and its source/test bindings;
current PluginPolicy composition; target Rifle and StoreDistribution identity.
Classification semantics and accepted plugin requirements are unchanged.
Earlier snapshots and command receipts stay historical. Fresh review evidence:
[validation/plugin-review-20261014](validation/plugin-review-20261014/README.md).
No scanner integration, Swift UI or performance result is implied.


## Opt-in scanner integration — 2026-10-14

Added PluginScanning/CandidateObservation/MarkerAcquisition/TargetRouting roles
and `buildhunter.plugin.scanner` draft boundary. Observer bypasses legacy name and
marker gates; independent integration derives scoped facts from active catalog
bindings and emits real target metadata. Immutable catalog, nested totals,
cancellation and existing worker/event lifetime are preserved. Root CLI remains
dependency-free; default client/FFI policy is unchanged.

Changed contracts: current.scan inbound observer and source evidence;
plugin.policy exclusions clarify its separate I/O consumer; new plugin.scanner
owns Unix marker effects/routing. Detailed requirements remain drafts. C1 is
implemented for the independent API only; C2–C4 default migration, Windows marker
backend, descriptor-bound traversal and private composition remain outstanding.
Validation/identities: [plugin-scanner-20261014](validation/plugin-scanner-20261014/README.md).


## PR #68 Linux fixture correction — 2026-10-14

Only Ubuntu Rust CI failed: invalid_utf8_name_is_unknown_with_lossless_path
expected Indeterminate while the required forge.project marker was absent.
The implementation correctly evaluated Unknown AND false as false/NoMatch.
Added the positive marker to isolate invalid-name handling and extended the
platform-independent policy test to cover invalid name + false marker => NoMatch
with no irrelevant unavailable diagnostics. Production code and contracts are
unchanged. Affected claims: plugin.policy/classification,fact_boundary and
plugin.scanner/candidate_gate,routing. Fresh source/map identity and receipts:
[plugin-scanner-ci-20261014](validation/plugin-scanner-ci-20261014/README.md).
Initial local/macOS results do not prove Linux fixture execution; hosted CI is
separate evidence. All earlier records remain unchanged.


## PR #68 live diagnostics review — 2026-10-14

Resolved delayed diagnostic delivery: Ambiguous/Indeterminate events formerly
queued until another core event, often terminal Finished. Now the single serial
observer receives each diagnostic during candidate processing, after the internal
state borrow is released. Removed the redundant event queue; reports still retain
diagnostics and no constant whole-scan memory bound is claimed. Cancellation is
observed before descendants, with exactly one terminal event. The new regression
failed before the fix (Completed instead of Cancelled), then passed for both
Ambiguous and Indeterminate diagnostic-only scans.
Affected claims: plugin.scanner/routing,lifecycle; public API/ownership unchanged.
Fresh receipts and identities: [plugin-diagnostics-review-20261014](validation/plugin-diagnostics-review-20261014/README.md).
Historical source/test records remain unchanged; default clients and pure matcher
semantics are unaffected. Hosted CI is separate evidence.

## Partial Hunter extraction — 2026-10-14

Consumer goal: remove product/plugin vocabulary from reusable scoped filesystem
acquisition. Hunter PR #1 owns `hunter.fs.scoped_metadata` at
`71f71fc9166da3ce948fce372101c5a46dfd0f36`; BuildHunter pins it in the independent
plugin-scanner package. Local `scope.rs` only owns product mapping and optional
acquisition. `.git` pruning, catalog rules, materialization-policy lifetime and
legacy traversal remain host-owned. No default CLI/GUI/FFI changes.

Affected current roles: SharedRuntime.HunterMetadata and PluginScanning.MarkerAcquisition.
Affected contracts: plugin scanner marker_scope/effective_acquisition/lifecycle/compatibility;
Hunter design generic_facts/no_product_dependency/io_contract/plugin_fact_acquisition.
Runtime requirements are preserved; Hunter design remains partial/draft. C2/C3/C4
default migration is not accepted by this extraction. Previous whole-scan/memory
evidence is historical and supplies no speedup or memory-budget proof for this pin.

Upstream source/contract/map snapshots preserve original paths/revision under
specs/evidence/hunter-metadata-20261014/upstream. Fresh source/map identities and
local command receipts live under specs/validation/hunter-metadata-20261014.
Full descriptor-bound traversal/measurement is the next boundary; Windows and
live dataless-provider behavior remain unverified.

## Hunter Parent scope review — 2026-10-14

Pin updated to 5c8f3c9a1a018039b5aea9b731f2fb744f625b5a. Upstream rejects parent
components before selecting Parent; root/.. cannot become an unrelated root lookup.
Affected marker_scope/io_contract bindings refreshed; map roles are unchanged.
Prior snapshots/receipts remain historical. Fresh upstream snapshots and local
integration/source/map receipts live under hunter-parent-review-20261014.
Default clients remain unchanged; no new runtime performance/cloud claim.

## Portable Hunter adoption — 2026-10-14

Hunter #2 at 8295d1418c03d1295cea86f4781352469fa27c78 now owns std-only directory
entry iteration/errors/type lookup/cancellation prefix and metadata byte conversion.
Root BuildHunter adopts the exact vendored source, preserving fresh-cache offline
build/install and default client/FFI behavior. Current Scanner.Traversal/Measurement
and new SharedRuntime.HunterPortable are affected; marker vocabulary, recursion,
workers, profiles/status/nesting and cloud guards remain host-owned.

Affected constraints: current scan sizes/symlink_scope/terminal/scan_lifetime and
Hunter design generic_facts/no_product_dependency/io_contract/lifecycle. Scope is
partial observed extraction with draft upstream contract, not complete acceptance
of hunter.design.scan. C2/C3/C4 default policy/path differences are unchanged; C5
whole-process memory remains unbounded/unmeasured by this move.

UPSTREAM.json and fresh receipts identify canonical source and runtime vendored
copy. Previous source/map/test receipts remain historical. Map/spec validation
is separate from regression tests and performance comparison; no speedup inferred.
Next: disentangle recursive scheduling/measurement from product prefetch/status
before extracting worker orchestration.

## Vendored input inventory review — 2026-10-14

BuildHunter #71 verifier now checks the full recursive inventory, allowing only
the pinned four files plus UPSTREAM.json and their src directory. Extra build.rs,
nested Rust/example files, symlinks and non-regular entries are rejected before
source hash checks. New tests first reproduced acceptance of the extra inputs.
No runtime scanner or upstream Hunter code changes; current scan sizes/lifetime
contracts and map roles remain unchanged. Fresh verifier/documentation identities
and Python/structural receipts: specs/validation/hunter-vendor-review-20261014.

## Scoped work coordination — 2026-10-15

Hunter #3 now owns WorkQueue<T>, exit/panic shutdown and scoped worker launch
at 836d764328212fcccb944e0f0a69ba79421b3dcd. Current HunterWork/TaskScheduling/
WorkerLifecycle and Scanner.Traversal change ownership bindings. Root retains
ListTask/product recursion, worker task bodies, cloud/QoS, results/profiles/terminal.

Affected current scan scan_lifetime/memory_scope and Hunter design lifecycle/
memory_budget/no_product_dependency/io_contract retain scope: outer thread Scope
returns only after joins, generic queue is unbounded, callbacks/metadata setup remain
host-owned. close now rejects future jobs and releases pending payloads; in-flight
work still needs host cancellation. Root treats rejected enqueue as failure.
No C2/C3/C4 default-policy/path migration or C5 whole-memory acceptance.

New tests exercise worker panic before coordinator cleanup, callback unwind and
follow-up scans. Exact canonical vendoring/offline and paired Release checks are
recorded under specs/validation/hunter-work-20261015. Previous records remain
historical; no full generic filesystem recursion or speed/memory gain inferred.
Next boundary: generic directory-task/result planning detached from ancestor
artifact accounting and prefetch. Draft upstream work contract remains reviewable.

## Directory task/result planning — 2026-10-15

Hunter #4 at e9b77e44f50ac72e543b727a11afa2c28666226e owns opaque task/listing/
result types and positional measurement plans. SharedRuntime.HunterDirectoryTasks
and Scanner task/result bindings change. Local u32 context interpretation is
unchanged parent/own marker policy; all classifier/ancestor accounting stays local.

Affected current scan sizes/scan_lifetime/terminal, classification marker vocabulary
and Hunter design generic_facts/no_product_dependency/lifecycle/io_contract retain
behavioral scope. Host publishes Listed first, keeps platform guard through plan
callbacks, and sends Measured for a partial/cancelled pass. Enum does not enforce
protocol. Backend preparation still follows directory metadata even if cancelled
or directory failed. Slots retain original child positions and a truncated prefix.

New core tests and worker integration witness cover these obligations. Six-file
exact vendoring, offline and Release comparison remain validated independently.
C2/C3/C4 product migration and C5 whole-memory budget are unchanged; no new scan
speedup/full-recursion/UI/live-cloud acceptance. Fresh source/maps/receipts are
in specs/validation/hunter-tasks-20261015; prior results remain historical.
Next boundary: generic recursive selection/aggregation requests detached from
artifact ancestry and speculative prefetch. Contracts remain descriptive drafts.

## Directory task contract review — 2026-10-15

Hunter #4 removes consumer classification terms from its public scope/README.
Core snapshot now pins 612b861; all Rust sources are byte-identical to e9b77e4.
Affected roles HunterPortable, HunterWork and HunterDirectoryTasks retain their
contracts/assembly duties; no capability or runtime behavior changed. Source/map
identities, updated upstream draft and fresh structural/vendor validation live in
validation/hunter-task-review-20261015 and evidence/hunter-task-review-20261015.
Prior runtime/performance receipts remain historical; no acceptance is inferred
from a wording correction.

## Recursive child planning — 2026-10-15

ChildTraversal/DirectoryRequest now route host-admitted children through the
pinned std-only Hunter core. Product marker/classification/ancestry, cloud/stop
and profiling effects, coordinator state and terminal status remain local.
The opt-in plugin scanner and default CLI/GUI share this mechanical traversal
without switching classification policies or ABI. The remaining generic
coordinator/result bookkeeping is the next boundary; whole-scan memory budgets
remain open. See docs/hunter-child-traversal.md and the fresh source/runtime/map
receipts in specs/validation/hunter-children-20261015. Historical receipts are
retained and do not validate this revision; contracts remain draft.

## Task/result ledger — 2026-10-15

HunterTaskLedger now owns non-reused IDs, opaque listing/deferred state and
expected-response counting. BuildHunter supplies DirNode/PendingMeasure, retires
each received message before stop/dispatch, preserves ignored speculative results
and mirrors counts into existing profiling. Queue rejection/setup failure, guard
lifetime, scope join, subtree completion, C1–C4 product decisions and terminal
status remain host-owned. C5 is open: arena/map capacity and unbounded channels/
reports remain. New draft capability and current scan bindings are covered by
specs/validation/hunter-ledger-20261015 and specs/evidence/hunter-ledger-20261015;
prior receipts remain historical. See docs/hunter-task-ledger.md for protocol and
ownership duties; no full target lifecycle/resource acceptance is claimed.

## Subtree numeric progress — 2026-10-15

HunterSubtreeProgress now owns saturating byte totals, explicit leaf totals,
sticky partial flags, pending-directory/root readiness and one-shot completions.
BuildHunter retains the progress vector/ID mapping, C1–C4 membership/policy/units,
error/status classification and dependent event order. C5 remains open: no new
heap buffers are introduced by the primitive, but retained reports/arena/channel
budgets are unchanged. Draft current scan/target claims and maps are refreshed;
source/runtime/performance receipts are in specs/validation/hunter-subtrees-20261015,
upstream draft/frozen maps in specs/evidence/hunter-subtrees-20261015. Previous
receipts remain historical. See docs/hunter-subtree-progress.md for assembly duties.

## PR #76 implementation binding review — 2026-10-15

Corrected current scan implementation binding to immutable BuildHunter revision
5235f70656aca71b3e6ba7c4d75b69fd9e32836b, which contains all declared owned/border
files, including the new vendored subtree primitive. Every bound file is checked
against its Git object and the current bytes; the original recovery baseline
48badf9 remains historical. No runtime code, contract requirement, capability,
map role/profile or parent assembly obligation changes. Current/target map bytes
remain identical to the frozen hunter-subtrees-20261015 snapshots, so composition
and their runtime identity remain unchanged. Fresh binding/source/map identities
and structural receipts: validation/hunter-subtree-review-20261015. Earlier tests
and performance receipts retain their original source scope; they were not rerun
for this documentation correction. Structural success is not runtime acceptance.

## Serial scan result execution — 2026-10-15

HunterScanExecution at 3af2a4dd549f473e79364b45f248197ee4ec57ee now owns result waiting, optional
idle timeouts, checkpoints and receipt-before-stop dispatch ordering. BuildHunter
supplies ScanCoordinator for policy-specific messages and retains root admission,
guarded filesystem backends, partial result finalization, status precedence and
terminal publication after actual worker/sampler scope join. The new deterministic
profile-cancellation witness covers queued and idle cases; existing cancellation,
observer/worker panic, nested partial sizes and plugin integration remain gates.

Affected current scan result_execution/scan_lifetime/memory_scope and target Hunter
generic_facts/lifecycle/memory_budget are source-bound; constraints remain drafts.
C1–C4 product migration and C5 storage/channel/report budgets remain outstanding.
No new owned buffers are introduced by the pump, but no process RAM improvement
is inferred. Fresh identities/runtime/structural receipts are under
specs/validation/hunter-execution-20261015 and frozen maps/upstream contract under
specs/evidence/hunter-execution-20261015. Earlier snapshots/results remain historical.
Full root/backend execution assembly is still a separate extraction boundary.

## Native backend/root observation — 2026-10-15

HunterFilesystemBackend at 2d94443ae3c0614ff35d4afd98e3f9d0d01e02db now owns the native metadata/
listing seam and one-call selected-root Directory/Entry observation. BuildHunter
Probes implements the interface while retaining hooks, error decoration, counters,
cloud/access admission and platform guards. Marker-following and bulk acquisition
remain local. Root metadata reuse, missing-root Incomplete, symlink skipping and
pre-cancelled startup semantics are covered by new application witnesses. Existing
worker/callback/terminal/profile and plugin integration remain regression gates.

Affected current scan root_backend/symlink_scope/cloud_guard and target Hunter
generic_facts/io_contract/lifecycle retain draft status. Maps/bindings now identify
the seam and native race limits; full root/backend execution assembly, descriptor-
bound traversal, C1–C4 migration and C5 budgets are still pending. No speedup, RAM
improvement or live-cloud acceptance is inferred. Fresh identities/runtime/structural
receipts are in specs/validation/hunter-backend-20261015, frozen maps/upstream
contract in specs/evidence/hunter-backend-20261015. Historical receipts are retained.

## Directory worker protocol — 2026-10-18

HunterDirectoryWorker at a1b30a7967ed40f146bf4540af7fcdda4e3809b4 owns queue-pop, host listing/prefetch callbacks,
plan construction, Listed-before-measurement publication and Measured delivery.
A rejected result stops this worker before its next effect/task; it does not close
the shared queue. BuildHunter WorkerAdapter retains marker/prefetch interpretation,
portable/bulk acquisition, fallback/error decoration and timers. Its materialization
guard lives outside the complete loop; SetupFailed, scope shutdown/join, receiver
drop and Finished boundaries retain the previous assembly. Seven upstream tests
cover the protocol, including borrowed non-Send state. The new application test
checks receiver loss, no metadata/bulk work, preserved next task and restored I/O
policy; existing publication/cancellation, worker panic, bulk and profile tests remain gates.

Affected current scan directory_worker/scan_lifetime/cloud_guard and target Hunter
generic_facts/io_contract/lifecycle remain draft. Current Scanner/Traversal and
HunterDirectoryWorker roles are updated for CLI and GUI; target map remains a
partial extraction. C1–C4 default plugin migration, C5 budgets, root/backend setup
and descriptor-bound recursion remain pending. Source/maps/runtime/structural
receipts: specs/validation/hunter-worker-20261018; frozen maps/upstream draft:
specs/evidence/hunter-worker-20261018. Earlier receipts remain historical. No
new speedup, RAM budget or native UI/home/live-provider acceptance is inferred.

Next boundary: separate policy-free directory acquisition from listing marker
collection, then assess startup/backend assembly using the same guarded adapter.

## Directory acquisition and marker observer — 2026-10-18

HunterDirectoryListing at 29bc8b0f60d0d192fe8e2529216f50ce4c9854c6 now owns collection of host-opened entries/errors
and the visit outcome. Its synchronous entry observer receives opaque mutable
context before each child is retained. BuildHunter observe_legacy_marker keeps
regular-marker bits and intentional symlink-marker I/O/errors local and in the
same encounter order; it performs no marker probes when legacy policy is disabled.
Do not move these callbacks to a second pass: cancellation and live-tree races
would change. Post-list hooks, guarded opening, worker timing and status stay local.

Seven upstream macOS tests cover order/context/errors, cancellation, failed/empty
input, symlink observations, callback panic and supplied paths; Linux adds raw names.
The new application witness covers regular/symlink/directory/dangling marker types,
retained children/errors and disabled-policy probe suppression. Existing marker,
bulk, worker/result, profile/cancel/panic, scope and plugin tests remain gates.

Affected current scan directory_listing/symlink_scope/cloud_guard and classification
selection/catalog bindings are refreshed. Classification decisions/filters and
C1–C4 remain unchanged; marker effects stay in scan, not pure decision policy.
Current CLI/GUI maps add HunterDirectoryListing; target generic_facts/io_contract/
lifecycle are still partial and draft. Full startup, descriptor recursion, default
plugin migration and C5 budgets remain pending. No new Swift UI/home/live-provider
acceptance or speedup/RAM improvement is inferred. Fresh source/maps/commands:
specs/validation/hunter-listing-20261018; frozen maps/upstream draft:
specs/evidence/hunter-listing-20261018. Historical receipts remain historical.

Next boundary: separate guarded metadata measurement/backend preparation from the
product worker adapter before assembling a full reusable scan startup/lifecycle.

## Typed measurement backend — 2026-10-18

HunterMeasurementBackend at 1eb300054c24bbf56a936287fbd586c4fb39079c provides typed directory observation/preparation
and owned prepared file state. The existing closure and new typed plan APIs share
one original-position slot loop. BuildHunter src/measurement.rs owns MetadataBackend
and PreparedFiles: native/bulk acquisition, injected probe errors, entry consumption,
Unsupported/missing fallback, counters and error decoration. WorkerAdapter now only
times/delegates measurement. The thread materialization guard remains outside the
complete worker loop and prepared state drops before result publication or on unwind.

Five upstream tests cover ordering/slots/ID/errors, borrowed non-Send state,
pre-cancelled directory error/preparation, cancellation, empty/omitted slots and
prepared-state drop including panic. Two host witnesses cover directory error plus
pre-cancellation and synthetic batch consumption/fallback/error provenance under
the active guard. Existing cloud, bulk, marker, profile/cancel/panic, scope and plugin
tests remain gates. No new local UI/home/live-provider acceptance is claimed.

Current scan measurement_backend/sizes/cloud_guard/lifetime and target Hunter
io_contract/lifecycle claims remain draft. Classification, bridge, application and
plugin contracts are unchanged: no marker, filter, FFI or client semantics moved.
Their prior implementation-specific evidence remains scoped to unchanged claims;
current scan binding adds both measurement modules at the immutable runtime commit.
CLI/GUI maps show host native effects and generic Hunter mechanics separately; target
ownership is still partial. Full startup/guard assembly, descriptor recursion,
default plugin migration and C5 budgets remain pending. Fresh sources/maps/commands:
specs/validation/hunter-measurement-20261018; frozen maps/upstream draft:
specs/evidence/hunter-measurement-20261018. Prior receipts stay historical; no speedup
or memory-budget improvement is inferred.

Next boundary: consolidate root admission and scoped worker startup behind an
explicit host-effects interface, preserving SetupFailed/Finished and join ordering.

## Scoped startup and terminal boundary — 2026-10-18

HunterScopedSession at 31fd0bad749cdac63bc42f36ffe72bcd81b0c1ad assembles helper startup, worker launch, synchronous
caller-thread coordination, helper-stop guard drop, queue closure and actual scope
join. BuildHunter src/scan_session.rs now owns admission/profile/QoS/channel setup,
coordinator construction, status precedence and event/report publication. The root
materialization guard remains active through join/final publication; worker setup
failure stays an opaque SetupFailed response interpreted by the existing pump.
Receiver is moved into the coordinator and unread replies release before join,
including unwind; exact relative capture-destructor ordering is not promised.

Five upstream witnesses cover helper stop before queue close, worker/helper join,
caller-thread non-Send results, opaque setup failure, receiver release on coordinator/
startup unwind and worker-panic peer closure. Two product tests cover the failed-
admission handler (Warning then Finished(Failed), no work) and final profile drain
before one caller-thread Finished. These do not inject an actual OS guard failure.
Existing callback/worker panic, SetupFailed routing, profile/cancel, native/bulk,
marker and plugin tests remain gates. Panic unwinds rather than emitting product
Finished; arbitrary user callbacks must still terminate for scope join to finish.

Affected current scan scoped_session/scan_lifetime/result_execution/terminal/cloud_guard
and target lifecycle claims remain draft. Current CLI/GUI maps distinguish product
ScanSession from generic HunterScopedSession. Classification, filters, bridge ABI,
application and plugin contracts stay unchanged; root source entrypoint rename is
private. Full generic root admission/guard assembly, descriptor recursion, default
plugin migration and C5 budgets are still pending. Fresh source/map/command receipts:
specs/validation/hunter-session-20261018; frozen upstream/maps:
specs/evidence/hunter-session-20261018. Historical receipts remain historical;
no speedup, RAM bound or native UI/home/live-provider acceptance is inferred.

Next boundary: introduce a generic root-admission outcome so callers can decide
whether to schedule a directory, measure an entry or return an owned setup error
without encoding BuildHunter status vocabulary into Hunter.

## Root admission outcome — 2026-10-18

HunterRootAdmission at cc1d8054ea0882e8f954e8bb6b0e6de03cff1495 adds `admit_root` and `RootAdmission`:
opaque host preflight once on the original path, then one backend observation only
if allowed. `Skipped(reason)` has no backend observation; `Observed` owns original
Directory/Entry metadata; `Unavailable` owns the unchanged error. Callback effects
remain independent. No new stop check, path normalization, enumeration or retry.
BuildHunter still owns cloud policy/guards, reasons/warnings, classification,
scheduling and terminal status. Skip warns and returns before the pump; metadata
error warns and follows the existing pump/finalization path. Startup guard failure
continues to use the separate product session Warning/Finished(Failed) path.

Four upstream seam tests cover borrowed non-Send reasons/backend, ordering and
single metadata use, original error identity and callback panic with no backend I/O.
Existing host root tests cover pre-cancelled files, missing roots, final symlinks
and synthetic macOS cloud paths. They are not live-provider validation. Current
root_admission/root_backend/cloud_guard and target lifecycle remain draft; marker,
filter, bridge, GUI and plugin contracts are unchanged. Frozen maps/upstream draft:
specs/evidence/hunter-admission-20261018; fresh commands/source identities:
specs/validation/hunter-admission-20261018. Historical evidence stays historical.

Full guard/backend assembly, descriptor recursion, default plugin migration and C5
budgets remain pending. This slice makes no speedup, RAM-bound or UI/home acceptance
claim. Next boundary: define generic backend/guard setup lifetime without moving
product cloud policy or status vocabulary into Hunter.

## Stack-aware CI budget — 2026-10-18

Separate BuildValidation/CI map and draft buildhunter.delivery.ci recover planning,
per-layer cheap checks, ready-tip macOS checks, plan receipts, trusted publication,
review-aware preflight and additive ruleset proposal. Application current/target
runtime maps and scan/classification/bridge/plugin contracts are unchanged: CI is
an out-of-runtime delivery boundary, not an additional scanner component.

The source default remains opt-in. Repository activation was applied on 2026-10-18:
main requires the Actions-produced Stack CI gate with strict up-to-date checks,
and STACK_MACOS_CI=true. Bootstrap publisher 39162179998 ran from main and left the
old #84 evidence pending. Current activation/provenance is recorded separately in
specs/validation/stack-ci-rollout-20261018. Native canary #90 was subsequently verified and merged at 1a09c34; its timed
receipts are in specs/validation/stack-ci-accepted-20261019. Measured runner-minute
savings remain unclaimed; local fixtures are not hosted acceptance.
Status checks cannot prohibit intentional prefix selection; use fresh tip-only
preflight and native stack merge. Hard server-side merge-target restriction needs
separate bot authorization. Runtime source evidence remains historical/current for
its unchanged claim scope; new CI identities/commands are recorded separately in
specs/validation/stack-ci-20261018. No user Xcode scheme changes are included.

### Stack CI review fixes — 2026-10-18

The delivery evidence verifier accepts both exact and ref-qualified workflow paths
while still requiring the exact workflow filename, event, head and linked PR.
Regression fixtures cover branch refs, pull-request refs and a wrong ref-qualified
workflow. AGENTS now explicitly requires every layer to be ready, including on
synchronize events. Draft buildhunter.delivery.ci scheduling/evidence requirements
are unchanged; source binding is refreshed. CI maps and all runtime contracts/maps
are unchanged because no roles, edges or runtime behavior changed. Earlier receipts
remain historical; fresh review validation is in stack-ci-review-20261018.

### Draft readiness canary — 2026-10-18

Add an offline three-layer regression: a draft at any depth holds macOS work for
the entire batch while cheap checks remain applicable; clearing that draft enables
only the final tip. The draft buildhunter.delivery.ci scheduling requirement is
unchanged, and its source binding is refreshed. CI/current/target runtime maps and
all scanner/plugin/bridge contracts remain unchanged: no component or role changed.
Fresh local validation is in specs/validation/stack-ci-canary-20261018; hosted rollout
observations are recorded separately rather than inferred from these fixtures.

### Hosted activation and review provenance — 2026-10-18

Current CI map properties and the claim matrix now describe the active required
Actions-bound gate, strict base checks and true repository variable. Runtime maps
and scanner/plugin/bridge contracts remain unchanged. The draft delivery contract
retains its requirements; provenance distinguishes deployed settings, the first
canary head's green CI, review-blocked preflight and pending revised-tip acceptance.
Frozen active maps, timestamped acquisitions, tool identities, server mutation order
and bootstrap pending diagnostics are in stack-ci-rollout-20261018. Historical
pre-activation evidence is retained separately, not promoted to current proof.

## Guarded backend lifetime — 2026-10-18

HunterBackendLifetime at 3a3db1e270ff54ba757027df3a55b9d378ee0525 now owns with_guarded_backend and native
NonMaterializingIoGuard. Enter guard, prepare backend, run synchronous body, drop
owned backend, then restore/drop guard on the same thread. Original Guard/Backend
setup errors remain distinct. Guard restoration is best effort; abort/double panic
and unused callback-capture destructor ordering are outside the cleanup contract.
Borrowed external backend state remains externally owned. Host must not extract
guard-dependent resources and must finish scoped work inside the body.

BuildHunter coordinator includes worker/sampler join and final Profile/Finished in
the lifetime body. Workers prepare an owned WorkerAdapter and keep prepared metadata
state use/drop inside it. Public NonMaterializingIoGuard remains a compatibility
alias; cloud path policy, dataless error decoration, QoS/status/terminal choices stay
local. Actual backend factories are infallible; generic backend failure is tested
upstream, not asserted as an existing product failure path. Independent plugin
scanner gets the same alias; its separately pinned descriptor helper is unchanged.

Five generic witnesses cover ordering, setup failures, same-thread non-Send use,
factory/body/destructor panic and join-before-release. One native Darwin witness
covers nested policy restoration/unwind. Two host witnesses cover injected worker
guard failure -> SetupFailed without I/O and backend panic -> same-thread guard
release. Existing actual-macOS probe/cancel/callback-panic tests remain gates.
These are not live provider or UI/home acceptance, speedup or RAM-bound evidence.
Current backend_lifetime/cloud_guard/scoped_session/scan_lifetime and target lifecycle
claims remain draft; classification, filter, bridge ABI, GUI and plugin rules stay
unchanged. New current map also repairs the stale HunterChildTraversal selector
(previously split into an unmatched HunterChildScanSession and duplicate Traversal).
This source-binding correction does not change runtime behavior or historical maps.

Fresh source/maps/commands: specs/validation/hunter-lifetime-20261018; frozen upstream
and maps: specs/evidence/hunter-lifetime-20261018. Prior evidence remains historical.
Full backend algorithm assembly, descriptor recursion, default plugin migration and
C5 resource budgets remain pending. Next boundary: define reusable scan assembly
that composes root admission, guarded backend scope and scoped workers without
moving product classification/status or expanding the existing no-follow scope.

### Lifetime PR rebase onto activated CI — 2026-10-19

Rebased #84 onto main 1a09c34071c2a9e0a6dc5615bc99ee2d664f2531 after native stack
#90 merged. Combined the lifetime and CI progress/claim records, and advanced the
package draft version without dropping either contract. Runtime, Cargo and vendor
inputs are byte-identical to the pre-rebase #84 head 45b6f8b; Hunter remains pinned
to 3a3db1e270ff54ba757027df3a55b9d378ee0525 (upstream #15 is still open). The scan
implementation binding identifies the rebased immutable runtime/pin commit.

Current/target runtime maps and delivery CI maps retain their roles and properties;
no runtime behavior or accepted requirements changed. Historical lifetime benchmark
receipts remain historical. Fresh rebase input comparisons, structural/vendor checks
and local tests are in specs/validation/hunter-lifetime-rebase-20261019; fresh hosted
validation must bind the new head/base/budget mode. No fresh local UI/home or provider
acceptance and no new speedup, RAM-bound or billed-cost claim follows from the rebase.

### Guarded scan assembly — 2026-10-19

Hunter `9f445cf8468e2f341d8e8e20782854fb391d5979` adds the draft
hunter.fs.scan_assembly boundary. `with_scan_session` composes guarded backend
lifetime with the empty owned queue and capped parallelism. Its non-cloneable
ScanSession token is consumed once for helper/worker startup, caller coordinator,
stop/close and join. Product finalization remains inside the outer guarded body.
Root `admit_root` remains inside Scanner::run rather than being moved before worker
startup: this preserves existing event/cancellation and SetupFailed timing.

Affected claims: current scan session_assembly/scoped_session/scan_lifetime/terminal,
target Hunter ScanLifecycle and BuildHunter ScanAssembly. Classification, filter,
bridge ABI, GUI behavior, root no-follow scope and admission policy are unchanged;
their prior receipts remain historical, not fresh end-to-end acceptance. Four
upstream witnesses plus a compile-fail single-use check cover integrated ordering,
setup rejection, unwind/channel release and unused token/invalid cap cleanup.
Fresh identities/commands are in specs/validation/hunter-assembly-20261019.

This remains bounded session assembly. Backend algorithms, descriptor recursion,
default plugin migration, complete generic scanner, C5 resource budgets and live
home/cloud/UI acceptance remain outstanding. Next boundary: define the generic
coordinator adapter for root scheduling and task/result accounting, keeping product
classification and status/event translation in BuildHunter.

### Owned traversal coordinator — 2026-10-19

Hunter 10268f69c41890bb23ab4cdc33d25f3aac8e46d1 now owns TraversalCoordinator and
TraversalTasks: original root admission, private ledger, reserve/telemetry/publish,
receipt accounting and serial result pump. A consuming run/drive returns loop outcome
and unanswered count, separately from worker join or product status. initialize=false
skips pump/finish; ordinary pump return calls product finish before releasing ledger.
The ledger now releases at coordinator return, before the caller drops unread receiver;
receiver still drops before scoped worker join. Queue lifetime remains ScanSession-owned.

The former private Scanner is ArtifactHandler implementing TraversalHandler. It no
longer owns queue/ledger. Marker vocabulary, classification, ancestry, child admission,
selected-subtree membership, artifact progress/report and error/status translation
remain local. This is an observed intermediate boundary, not the complete proposed
ScanEngine/measurement-tracker API. Current traversal_coordinator/result_execution/
root_admission/scoped_session/scan_lifetime claims and target lifecycle binding change;
classification/filter, bytes/no-follow policy, bridge ABI, GUI and plugin rules do not.

Seven generic witnesses cover dynamic scheduling/measurement retirement, borrowed
skip reason without observation, original root error, receipt/timeout cancellation,
disconnection counts, rejected publication and panic payload release. Existing host
scripted ignored-measurement/profile-cancel and real guard/callback/worker tests stay
regression gates. Fresh validation: specs/validation/hunter-coordinator-20261019.
Historical receipts remain historical. C5 budgets, descriptor recursion, default
plugin migration, live home/cloud/UI acceptance and complete generic engine remain
outstanding. Next extraction: generic child-routing/measurement mechanics under the
same host selection contract; keep domain interpretation and accumulated result local.

### Child routing and selected metadata reconciliation — 2026-10-19

Hunter 2031df50f8324eaaf91856c5dc382d35694b2fd4 now owns ChildTraversal::route and
SelectedMeasurementPlan::resolve. ArtifactChildren retains access/checkpoint/stop,
classification and directory scheduling; ArtifactMeasurements retains byte aggregation,
affected ancestry, profile cadence and finish_directory. FileSlot is an alias of
SelectedEntry<Option<u64>>; the opaque context is the product selection ID. Pending
state carries the common selected plan and product chain/parent length separately.

The consuming child pass keeps original indices/type observations/context clones,
collects only selected payloads and releases listing/suffix before measurement.
Selected resolution preserves root > worker > fallback precedence, original cache
slot consumption and cached errors without retry. Missing/out-of-range/already-taken
slots fall back once, with selected-entry ordinal checkpoints before lookup/I/O.
No extra cancellation check is added. Host finish precedes owned selected/cached
buffer release; panic skips finish and unwinds. Metadata paths/guard scope and byte
units/deduplication remain unchanged.

Affected current entry_processing/sizes/scan_lifetime and target traversal/measurement
bindings remain draft. Marker/filter/catalog, no-follow scope, result/FFI/GUI/status
contracts are unchanged; historical receipts are not relabeled. Seven new upstream
witnesses cover routing stop/empty/panic, metadata precedence/errors/fallback, empty
selection and measurement panic/payload release. Fresh source/maps/command identities:
specs/validation/hunter-processing-20261019. Full engine facade/host-opaque branch
state composition, descriptor recursion, default plugin migration, C5 budgets and
live home/cloud/UI acceptance remain pending. Next boundary: compose the extracted
coordinator, routing and measurement contracts behind a reusable scan entrypoint.

### Composed serial ScanEngine — 2026-10-19

Hunter 920a51afb85efdb21951d61d1ef3894148017cbc composes the coordinator, child routing
and selected metadata resolver behind consuming ScanEngine run/drive. ScanHandler
is the single product host contract. Hunter owns typed result dispatch, listing-state
acquisition/speculative reservation, child callbacks and empty/immediate/deferred/
ignored measurement branches. PendingSelection retains the selected plan and opaque
ArtifactBranch (ancestry/parent length); product adapters and PendingMeasure are removed.

ArtifactHandler retains cloud/access/cancel decisions, marker/classification policy,
directory scheduling meaning, byte units/aggregation/profiles, warning/status mapping
and partial completion. prepare_directory returns Abandon, Complete or Traverse.
Response receipt/stop ordering and listing telemetry are preserved. Empty/pruned work
still consumes ignored speculative responses; cached errors are never retried. No extra
stop check, enumeration, metadata I/O or thread is added. Finish callbacks precede
buffer/branch release; partial finish precedes ledger release. Drained is a loop result,
not product success: zero outstanding work can win after a host control failure.

Affected current scan_engine/entry_processing/traversal_coordinator/result_execution/
root_admission/scan_lifetime and target composition claims remain draft. Runtime
witnesses include eight engine integration cases, borrowed non-Send branch state,
consuming facade compile-fail, existing host guard/profile/cancel/panic cases and paired
Release budgets. Fresh receipts: specs/validation/hunter-engine-20261019; upstream
specs/scan-engine.spec.yaml. Historical extraction records and receipts stay historical.
Default classification/filter/no-follow, C ABI/FFI, GUI/status and plugin semantics are
unchanged. This completes the serial composition facade, not descriptor recursion,
backend algorithms/factories, default plugin migration, C5 budgets or live home/cloud/UI
acceptance. Next boundary: reduce product startup wiring using the existing guarded
session and engine without moving product report/status interpretation upstream.

### Engine launch and pre-join collection — 2026-10-20

Local mains were fast-forwarded to Hunter 4e018c1ad0490342b7e69579916c093a101c50c3
and BuildHunter 65c5b2ffd38d419aaf3541bfd594882e13a0832d before this slice. Exact
upstream core snapshot 40c0f5384c70879f529c6069d835dafff316567a extends the existing
hunter.fs.scan_assembly boundary with ScanChannel, EngineLaunch and consuming
ScanSession::run_engine; no new package/capability is introduced for this composition.

The host allocates the same unbounded channel before QoS/profile setup and clones the
worker producer. The launcher starts existing helpers/workers, releases the original
producer before host construction/profile start, calls ScanEngine, releases unread
receiver and invokes collect before helper stop/queue closure/join. The product collect
returns the original report inputs and drops host-only progress before join rather
than retaining a whole ArtifactHandler across it. Factory/engine panic skips collect;
collection panic still joins before backend/guard drop. A worker panic may surface at
join after collection, so collection is not success and cannot publish terminal events.

BuildHunter retains guard placement, backend/worker/helper effects, cloud preflight,
QoS/profile capture, classification/aggregation and post-join profile/status/report/events.
The former ArtifactHandler engine-run wrapper is test-only for scripted protocol tests;
production uses the common launch path. Current session_assembly/scoped_session/scan_lifetime
and target startup bindings are refreshed. Root/child/measurement/selection policies,
C ABI/FFI, GUI, status precedence and plugin contracts are unchanged.

Four new launch witnesses cover exact ownership/order, non-Send host/result, factory/
collection panic and declined admission. Existing helper/worker/engine/profile/guard
regressions remain. Fresh source/command/performance/map receipts are in
specs/validation/hunter-engine-launch-20261020; old receipts stay historical. Contracts
remain draft. Common engine startup composition is implemented; autonomous native/batch
backend choice, descriptor recursion, default plugin migration, C5 budgets and fresh
home/cloud/UI acceptance remain outside this slice. Before another extraction, audit
remaining target obligations to distinguish reusable engine work from product policy.

### Target reconciliation and extraction closure — 2026-10-20

Compared current public main sources in BuildHunter/Hunter/Rifle with target HC roles,
the design BoundarySpecs and plugin delivery plan. The source-grounded matrix and
acceptance backlog are in docs/modular-refactor-audit-20261020.md. Common traversal,
result coordination and guarded engine launch are integrated. Concrete reusable code
still hosted in BuildHunter is Darwin batch metadata acquisition/preparation, requested
QoS and process resource snapshots. Product classification/selection semantics,
aggregation, warnings/status, profile ABI and GUI intentionally remain local.

Next proposed code boundary is the actual batch metadata backend, followed by OS
primitives. An autonomous factory is not a separate completion goal. Full descriptor
recursion, C5 budgets, default plugin migration (C1/C2/C3/C4), Swift SDK, user import
and commercial delivery are separate unfinished capabilities, not further relocation
of the serial loop. Extraction closure criteria distinguish these tracks explicitly.

Current composition map and implementation bindings are unchanged: runtime inputs
remain identical to main 7ab00f16ae437fe88427c2acbe1b651b30b044f1. Target HCS now
identifies partial backend/telemetry and missing authoring/default-plugin roles, without
changing the role tree. Hunter/Rifle design provenance is reconciled without changing
constraints or accepting draft requirements. Overview/pilot summaries are corrected;
historical records and receipts stay intact. Source identities and fresh structural
checks are in specs/validation/modular-audit-20261020: HC parse/7 profiles pass, SpecPM
has zero errors and 35 unresolved-capability warnings, vendor integrity passes.
No application builds/tests, new performance claim or home/cloud/UI acceptance.

### Darwin batch metadata and prepared size lookup — 2026-10-21

Candidate integration runtime 713196e92d02f8e0d44b7a46ce08285e62f2c618 pins Hunter
7e8243c738613f985e1568278f1a69df6c5036b7 (#22 → #23). Hunter owns actual opt-in
getattrlistbulk acquisition/checked decoder and pure PreparedDirectorySizes lookup.
The 25-file vendored snapshot is exact. BuildHunter removes its local decoder and
keeps file-slot eligibility, test hook precedence, counters, portable fallback effects
and dataless error decoration. Directory preparation/stop/guard and join/status
boundaries, default feature state, classification, C ABI and plugin semantics remain.

Current scan measurement_backend/directory_worker/root_backend bindings and
current/target metadata ownership are updated. Target constraints remain unchanged
and draft; historical audit/launch/extraction receipts keep their original scope.
Fresh command/source/map identities and paired portable/bulk Release budgets are in
specs/validation/hunter-batch-20261021. Checks do not establish a general speedup,
whole-scan RAM bound, live home/cloud/UI or descriptor-bound tree safety.
Next concrete extraction: requested QoS and OS process CPU/RSS primitives. C1–C5
default-client migration/security/resource work and SDK/commercial delivery remain
separate capabilities; the serial engine is not reopened for another wrapper.

### Process platform extraction — 2026-10-22

Requested QoS and current-process CPU/RSS acquisition now live in Hunter's core
(`thread_qos` and `process_resources`). BuildHunter re-exports these modules
privately to keep existing session/profile call sites and their ordering intact.
The local implementations are removed, not wrapped in a second OS layer.

The host still captures QoS during coordinator setup, applies it on each worker
and optional sampler, establishes the CPU baseline and owns sampling cadence,
resource deltas, whole-process attribution, summaries and profile/FFI/UI semantics.
Requested QoS is not effective priority; apply is best-effort and has no restore
behavior. CPU/RSS availability remains independent; no new budget or performance
claim follows. Historical extraction evidence and outstanding C1–C5 requirements
are unchanged. Fresh source hashes and checks: `specs/validation/hunter-process-20261022`.

### Process-platform Xcode build-input review — 2026-10-22

PR #99 review found a stale `src/process_resources.rs` build-phase input.
Updated both checked-in project and XcodeGen configuration to the vendored path,
and declared vendored `thread_qos.rs` alongside it. All eight input files exist
and generator/project declarations match; plist syntax passes. Runtime/map/spec
contracts (`buildhunter.current.scan/process_platform_assembly`) are unchanged;
existing Rust execution receipts remain scoped to unchanged runtime sources.
New input identities/checks: `validation/hunter-process-20261022/review-build-inputs`.
Hosted macOS checks must rerun on the fix; earlier green CI is not its proof.

### Extraction closure audit — 2026-10-22

Rechecked source owners and exact public main/pin identities after #99. The
current HC trees, source bindings and `hunter.design.scan` / `buildhunter.current.scan`
constraints already reflect batch/prepared/process primitives; no requirement,
acceptance state or runtime behavior changes. Remaining tasks are R1–R8 in
`docs/modular-refactor-audit-20261022.md`; legacy dated notes are historical.
Fresh structural/source evidence: `validation/modular-audit-20261022`.

### Pilot dependency alignment (R1) — 2026-10-22

Align the independent scanner facade pin with the application's exact Hunter
snapshot. Workspace-root patch shares its transitive core with the vendored
application package; policy/default workspaces retain their separate dependency
sets and Rifle pin. CI verifies locked active host graphs and rejects duplicate
or unexpected core sources. Scoped marker implementation bytes are unchanged.
`buildhunter.plugin.scanner/dependency_identity` now describes this repository's
assembly boundary, including external-root patch limitations. Other C1–C6 and
design claims are unchanged; requirements stay draft. Current map pin/property
and fresh source/test/graph evidence: `validation/plugin-alignment-20261022`.

### Migration baseline fixtures (R2) — 2026-10-22

Freeze current profiles in `tests/fixtures/migration-parity-v1.json`, consumed by
real CLI and GUI bridge tests; deterministic lifecycle TSV covers core fault
status/partial/Finished sequencing. `docs/migration-parity-baseline.md` records
C2 differences and C3/C4 migration gates without accepting a behavior change.
Affected claims: current classification selection/client_profiles/taxonomy,
current scan sizes/terminal/lifetime and bridge invalid_utf8/cancellation.
Runtime policy/ABI and requirement acceptance stay unchanged; the new current-map
property binds test evidence only. Fresh source/run identities are recorded under
`validation/migration-parity-20261022`. Baseline coverage does not close R3/R4 or
owner decisions on marker links and lossless action paths.

### R3 scan-scoped acquisition seam — 2026-10-23

Hunter facade/core are aligned to `bfcd75f8996b5a958c81238bb6d44d9fa1f88047`.
`scan_with_candidate_access` routes admission, listings, worker preparation and
coordinator fallback through one borrowed backend until join. Failed acquisition
is authoritative; prepared handles release before terminal publication. Ordinary
CLI/GUI acquisition/selection and the numeric FFI remain unchanged. EntryType
replaces opaque native file types in generic routing, preserving its four decisions.

Affected roles: Scanner/Measurement and HunterFilesystemBackend/ScanScopedAccess,
HunterDirectoryListing, HunterEntryProcessing and existing route/task envelopes.
The optional interface is folded into `buildhunter.current.scan`; the concrete
macOS/Linux ownership boundary belongs to Hunter's new scoped-filesystem spec.
The plugin package pin is aligned but does not select that backend in this layer.
Current maps/bindings are refreshed; target requirements stay draft and unchanged.
Receipts: `validation/hunter-scoped-access-20261023`. Std-backed spy tests prove
routing/lifetime and fail-closed fallback, not descriptor safety. R3 integration,
Windows support, C3/C4 owner decisions, R4 and R5 remain separate.

### R3 scoped diagnostic boundary review — 2026-10-23

Review of #106 found that legacy error decoration performed a new pathname stat
after a scoped failure. Probes now passes an explicit ErrorScope through every
root/listing/prepared/fallback error decoration path. Scoped errors preserve their
original payload without metadata reads; only standard scans retain native
dataless decoration. The regression simulates unrelated dataless metadata and
checks no lookup and unchanged OS errors. Source/contract/map/run identities:
`validation/scoped-error-review-20261023`. CloudGuard/Measurement are existing
roles; no new ownership node or accepted requirement is introduced.

### R3 descriptor plugin integration — 2026-10-23

The plugin pilot now selects Hunter ScopedFilesystem for listings and every
measurement path; markers share its root handle. Supported platforms are macOS/
Linux; other platforms fail closed before events. Root replacement retains the
original directory, intermediate links are refused, and changed leaf links are
not counted. Prepared-pass and independent-pass semantics stay distinct: later
regular entries can change, so no filesystem snapshot or inode ledger is claimed.

HunterScopedFilesystem is a significant external boundary, now represented with
three acquisition roles and pinned upstream excerpts/full-file identities. The
consumer contract adds traversal_scope; code and tests are in the independent
plugin package. No default CLI/GUI/catalog/FFI behavior or target requirements
changed. Existing R2 profile differences and C3/C4 owner gates remain open.

Fresh local results/identities: `validation/plugin-scoped-scan-20261023`.
Four integration regressions cover root/intermediate/leaf replacement and a
file with unreadable contents. These supplement upstream and routing tests; they
do not establish live cloud behavior, C5 budgets, GUI acceptance or speedup.
R3 macOS/Linux integration is implemented; unsupported platform acquisition remains
explicitly pending. R4 default-client cutover and R5 budgets are separate tracks.

The existing macOS Rust CI job also runs the plugin Release suite with the bulk
feature enabled. Its nested worker fixture asserts zero pathname bulk passes and
fallbacks. This is folded into MacOSChecks; job names, topology and ready-tip
scheduling/merge gates are unchanged. CI maps/contracts are refreshed accordingly.

The plugin layer was rebased onto the scoped-error review correction. Runtime
selection/fixtures are unchanged, but error-path evidence must use the corrected
engine. Current top-level hashes and repeated plugin Debug/Release/bulk checks:
`validation/plugin-scoped-review-20261023`. Prior pre-review receipts remain
historical and do not prove the fixed diagnostic boundary.

## 2026-10-23 — R4 layer 1: client catalog preparation

Baseline main ebcdcef. ClientCatalog is a new significant boundary with a draft
`buildhunter.catalog.snapshot`; BasicProfiles/Identity/Handle are folded into it.
PluginPolicy gains conservative CandidateDispatch, folded into the policy spec.
Default CLI/GUI scan bindings and C2/C3/C4 behavior are still the R2 baseline; this
layer adds metadata/ownership APIs and public basic documents. The former opt-in
pure policy is now a host dependency, with exact Cargo source replacement retaining
fresh-cache offline delivery. Previous receipts are historical; current source and
validation identities: `validation/r4-basic-catalog-20261023`. No new acceptance,
resource bound or end-to-end speedup is inferred from pure dispatch tests.

## 2026-10-23 — R4 layer 2: catalog client scan and ABI

ClientCatalogScan is a significant boundary (`buildhunter.catalog.scan`); client
admission, dynamic marker acquisition and event transport are folded into it.
C1 is exercised through every-node catalog decisions and per-candidate requests;
C2 remains the two R2 profiles. C3 uses the explicit legacy-file-markers/1 migration
profile, preserving existing marker links/selected-root context without claiming
R3 descriptor safety. C4 transports raw paths; final GUI action safety belongs to
the next layer. Source/run identities: `validation/r4-catalog-bridge-20261023`.
This preparation does not accept new requirements or switch default clients.

## 2026-10-24 — R4 layer 3: default client catalog cutover

CLI and GUI now select ClientCatalogScan; Settings enumerate ClientCatalog targets.
CandidateSelection/MarkerVocabulary bindings describe the dynamic path and
LegacyPolicyCompatibility explicitly folds the retained numeric/SpecificationCore
APIs. Catalog decoding, typed diagnostics, target IDs, frozen schema-2 export and
lossy action guards belong to existing bridge/application boundaries. No new
accepted requirements, Hunter/Rifle dependency bump or user plugin import is implied.

C1 has end-to-end dynamic-name/probe witnesses; C2 keeps the R2 client profiles.
C3 remains explicit legacy-file-markers/1 compatibility, not R3 confinement. C4
rejects lossy path actions while retaining safe ancestors. C5 budgets remain R5.
The 200-target Release benchmark is part of existing Rust/CLI jobs; ready-tip
macOS scheduling and merge policy stay unchanged. Fresh source/tool/command hashes
and raw benchmark rounds: `validation/r4-client-cutover-20261023`. Historical
preparation receipts retain their earlier scope. Local Xcode compilation is not
GUI execution: the local test host stalled in dyld/open and was terminated after
five minutes; CI execution is still required.

### R5 bounded engine/report retention — 2026-10-24

Hunter #27/#28/#30 provide optional nonblocking count/weight admission, bounded
responses, sparse completed-slot release and bounded listing/native batch prefixes.
BuildHunter pins exact `286cebffdac7f1396a8d3dffed8a7d54b2ea34eb` and gates its
findings/progress, warnings, client target map and diagnostics. The new draft
`buildhunter.scan.resources` owns host policy; `current.scan/memory_scope` and
`catalog.scan/diagnostics` reflect explicit truncation. No classification or
no-follow policy change is intended. Fresh source/tests are recorded under
`validation/r5-engine-budgets-20261024`; R4 receipts remain historical.

Profile backlog, GUI/export disclosure and end-to-end CPU/RSS/latency measurements
are the next layer. Per-scan estimated payloads do not establish a whole-process
RSS ceiling or owner acceptance of C5.

### R5 pending profiles and consumer disclosure — 2026-10-24

Pending profile samples now retain a bounded suffix with exact omission accounting.
The 88-byte numeric ABI is unchanged; optional catalog-profile metadata carries
limits, high water and omission count. CLI JSON/profile and GUI JSON export retain
that metadata. GUI CPU/RAM series break at disclosed gaps; missing RAM intervals
are not integrated. Static Swift profile smoke and Debug/Release Xcode test builds
are distinct from full native XCTest execution.

Fresh CLI CPU/RSS/latency receipts (three runs per input and variant) are in
`validation/r5-profile-budgets-20261024` and
`docs/r5-resource-measurements-20261024.md`. Consumer/report/ring/projection and
multiple-window accounting scope is documented; no absolute RSS ceiling follows.
A GUI scan revealed popover-associated font-cache retention and two blocked native
opens. The next stack layer investigates numeric transitions; no completed home
GUI scan or whole-app C5 acceptance is claimed by these measurements.

### R5 live metric rendering workaround — 2026-10-24

A source-grounded font-cache hypothesis was tested by removing only per-tick
`numericText` from live metric/timer labels. Line/sunburst motion stays independent.
The new `current.application/live_metric_rendering` claim and HC
`ReportPresentation/LiveMetricRendering` role capture this consumer obligation.
Four-minute sampled RSS stayed below 291 MiB with decreasing per-minute maxima,
versus 650 MiB in the earlier shorter animated-label run. Heap raw retention and
local reference trees support the workaround; xctrace attach failed and is not
claimed as evidence. Fresh receipt: `validation/r5-profile-rendering-20261024`.

The bounded queue/listing/report/profile implementation and controlled stop/join
regressions are separate from this UI fix. Full home GUI completion remains
unverified because native opens did not return; do not claim whole-system
interruption, a universal RSS ceiling or owner acceptance from these measurements.
Final ready-tip CI must run the complete native test suite.

## 2026-10-24 — R5 layer 4: scoped adapter parity

The final admission audit found the independent scoped plugin adapter retained
typed diagnostics without applying the new host quota and cloned full target
metadata for each finding. Both adapters now call one `DiagnosticRetention` gate
before retained clone/publication. The experimental pilot exposes Arc target
ownership, preserving descriptor lifetime after input catalog release. These roles
are folded into ScanResources and PluginScanning; their draft contracts and source
bindings are refreshed. Default-client diagnostics/status/ABI and no-follow scope
are unchanged. Within-quota pilot diagnostic-only status remains Completed.

Count/weight-stop and shared-ownership regressions supplement existing platform
acquisition tests. The earlier three-run CLI and controlled GUI measurements remain
versioned source snapshots; a fresh final-layer CLI home receipt is separate.
Catalog/temporary allocations, global RSS and uninterruptible syscalls remain
outside this acceptance claim. Current source/structural/execution receipts:
`validation/r5-plugin-budgets-20261024`. Full hosted native XCTest remains a tip-CI
gate rather than a claim inferred from local build-for-testing. C5 owner acceptance
and the two stalled GUI native opens are not resolved by this adapter correction.

## CoreDevice/DeviceFS admission — 2026-10-25

Scope: fix entry into the standard connected-device namespace while scanning
local artifacts. The previous Release home report completed traversal but retained
12 DeviceFS I/O/indeterminate-classification warnings; the mount was independently
observed as `devicefs`. These errors are not relabelled as iCloud or disappearance.

BuildHunter's existing cloud preflight is generalized to managed-location admission,
adding only the per-user Library/Developer/CoreDevice/DeviceFS namespace and its
Data-volume spelling. Exact components and lexical dot/parent normalization avoid
skipping project lookalikes. The namespace is excluded even if unmounted. Root core
admission and recursive child admission share one policy; warning/Incomplete and
ancestor-partial semantics remain explicit. Hunter and the strict plugin pilot's
separate descriptor setup/marker contract are unchanged. CLI canonicalization and
GUI folder-picker effects remain outside the core's no-probe preflight guarantee.

Affected draft claims: current.scan managed_locations/root_admission/root_backend;
StartupAdmission and Traversal fold the policy without a new component or package.
Catalog CLI/GUI inherit it through current.scan. Existing classification decisions,
bridge/event ABI, cloud thread guards, non-macOS runtime and target architecture
retain their contracts. No draft requirement is promoted to owner acceptance.

Fresh source/map hashes, structural diagnostics and actual checks are recorded in
[devicefs-exclusion-20261025](validation/devicefs-exclusion-20261025/README.md).
Historical home/RSS/Photos receipts identify the previous binary; this change has
focused native Release CLI evidence, not a fresh home/GUI/RSS or Store acceptance.

## Warning row actions — 2026-10-25

The warning window now owns cell and row context menus for complete-message Copy
and a single exact-location Finder handoff. The bridge copies an optional exact
relative path separately from display strings; the model clears locations with
the report and disables ambiguous deduplicated origins. No text parsing, new C ABI
or export schema is introduced. Existing scoped Finder fallback is reused.

Affected draft claims: current.bridge warning_locations/payload_ownership and
current.application warning_actions/generation/finder_handoff/effects_scope. These
details remain folded into RustSwiftBridge, ReportPresentation and FolderActions;
composition, generic Hunter/Rifle responsibilities and target maps are unchanged.
The bridge interface description is also corrected from AsyncStream to the actual
ScanEventStream. No draft is promoted to owner acceptance. Source identities,
tests, native observations and structural checks are recorded separately in
[warning-actions-20261025](validation/warning-actions-20261025/README.md).

## R7 minimal file-backed templates — 2026-10-25

Owner scope is fixed in `docs/user-templates.md`: free authoring/use in both
editions, ordinary JSON source files suitable for the user's own Git repository,
minimal native editor/validation, explicit save/reload and no watcher/IDE/Git client.
`buildhunter.current.templates` is a new significant boundary for registry, draft
and file effects. UI details are folded into it; no separate spec per View.
Current CatalogSnapshot/bridge/application drafts now describe external-origin
admission, package versions, no partial fallback and selected template writes.
Existing C1–C5 scan semantics, Hunter/Rifle modules and queue/target scope lifetimes
are unchanged. C6 explicitly includes template Save/Save As as user-requested
writes, distinct from read-only traversal.

Requirements acceptance does not promote recovered BoundarySpecs or Store approval.
Current source/map identities, native checks, test outcomes and XCTest limits:
`validation/user-templates-20261025`. CLI file import, SDK and commercial delivery
remain separate work. Historical receipts above retain their original scope.

## First-release file exchange clarification — 2026-10-26 (Moscow)

The owner explicitly requires the simple GUI editor plus file import/export for
the first free release. Import retains external source references; Export JSON
writes a validated copy without activating it or clearing the dirty draft. Save As
now switches one registration (preserving enabled state and old source data),
rather than enabling a duplicate package. Same-source Save As keeps the external
edit check; another registered destination is rejected before writing.

The new behavior is folded into existing TemplateManagement/ScopedTemplateFiles;
no new significant boundary or target module is introduced. Affected contracts:
`buildhunter.current.templates/file_exchange,scoped_writes` and application
`effects_scope`. Snapshot, bridge, classification and C1–C5 contracts are unchanged.
Fresh source/map identities and checks: `validation/template-export-20261026`.
Previous PR #120 checks passed for 89065ce; that CI result is historical for this
follow-up. Swift SDK remains separate and does not gate the first editor release.

## Rule documentation and profiling — 2026-10-26

Owner asked for author documentation and per-rule metrics. New draft boundary
`buildhunter.rules.profile` covers PluginPolicy.RuleProfiling, client
RuleProfileCollection and RuleProfilePresentation. It composes pinned Rifle
`af35dedf46d8c9978af1e30985f9c157a3f266c2` timed outcomes with host phases/identity,
bounded counters, optional event 8 and JSON export. Ordinary classification and
filesystem/marker policy requirements are unchanged; equivalence tests exercise
outcomes/bytes/status/probes. Hunter and target topology have no change.
Current source/map identities and actual checks: validation/rule-profiling-20261026.
Prior receipts remain historical. New recovered specs stay draft; source, native
UI, local test-host limitations and GitHub CI are reported separately. Timing
scope excludes host I/O and is not a speedup or CPU/RAM attribution claim.

## Local XCTest identity and smoke verification — 2026-10-26

The local retry exposed a test-input error: Select All followed by typing into
the text-view element had inserted `{` into valid JSON rather than replacing it.
The test now invokes native Select All, types into the current responder and
asserts the replacement before checking validation. A separate real-folder test
scopes its Open Folder query to one empty window to avoid ambiguous multiwindow
matches. No application validation, window lifecycle or scan policy is changed.

macOS TCC logs identify repeated removable-volume prompts for the generated
ad hoc UI runner after a code-hash requirement mismatch. The UI test target now
uses the app's existing development team/signing style; CI's explicit unsigned
override remains supported. Local test execution uses the normal runtime TMPDIR,
while build outputs, caches and result bundles remain on verified TB5. Permission
approvals, TCC resets and Full Disk Access are not automated.

Affected roles/claims: MacApplication presentation, TemplateManagement and
`buildhunter.current.templates/draft_validation`; test-host setup is folded into
application assembly, not a new runtime component or capability. Current/target
HC topology, template contracts and runtime bindings remain unchanged. Fresh
source/map identities, signatures and actual checks are recorded in
[test-approval-20261026](validation/test-approval-20261026/README.md). Historical
timeouts retain their original status; these results do not prove all UI flows
or permission persistence for every future signing identity/macOS version.

## PR #121 — stopped rule metrics, 2026-10-26

Review found an implementation conflict with the existing partial-metrics
requirement: GUI Stop discarded event 8 with the ordinary event queue. Stop now
returns one owned catalog/profile snapshot through a separate bounded stream
after Rust returns. Rows/warnings remain frozen immediately. The stopped
consumer checks generation, report ID, catalog and exclusions; replacement or
Rescan cancels it. Early Stop can restore only captured catalog metadata needed
by the snapshot, preserving the root-path safety flag. Source registrations last
through event-stream ownership so a completed worker/buffered-event race retains
the final snapshot; native control and target-scope lifetimes remain tied to Rust
return. The engine's terminal status is preserved, including a completion race.

Affected roles: RustSwiftBridge event ownership/cancellation, MacApplication
generation reduction and RuleProfileCollection/Presentation. The handoff is folded
into these existing roles; no new module or independent capability is introduced.
Current HCS and current.bridge/cancellation, current.application/generation and
rules.profile/stopped_delivery describe that assembly. The owner-requested
partial-metrics behavior is unchanged; recovered specs remain draft. Target
topology, Rust/Rifle APIs, ordinary queue bounds and classification are unchanged.

Fresh source/map identities and actual checks:
[stopped-rule-metrics-20261026](validation/stopped-rule-metrics-20261026/README.md).
Earlier profiling/test-host receipts remain historical; build, native test and
GitHub CI results are separate evidence.

## Warning actions and rule-profile merge — 2026-10-28

Reconciled PR #119 with merged templates and rule profiling. Warning events retain
their separately copied exact path while rule-profile events and the stopped-scan
terminal handoff remain present. A combined regression checks that a retained
warning's Finder location survives the stopped profile and late warnings are
ignored. Existing UI, scanner and cancellation requirements are unchanged.

Affected draft claims: current.application warning_actions/generation,
current.bridge warning_locations/payload_ownership/cancellation and
rules.profile stopped_delivery. Current HCS composition remains unchanged; the
bridge interface names the actual AsyncStream return type. Bindings pin the merge
implementation and source/map identities are recorded separately in
[warning-rule-profile-merge-20261028](validation/warning-rule-profile-merge-20261028/README.md).
Prior receipts describe their original revisions; no owner acceptance is implied.

## Post-merge template verification and chooser test — 2026-10-27

Verified signed Release `c9040bb` through native Computer Use: file import, draft
validation/reload, byte-identical export, positive/negative custom classification,
rule-profile display, Stop delivery and JSON export, plus rejection of a damaged
enabled file. Unit execution passed 158 tests; native UI smoke and later Automation
initialization failures retain their separate outcomes. The chooser test removes
restored diagrams, waits for PathTextField and asserts the fixture path before
confirmation. Its rebuild passes; execution remains pending Automation recovery.

Affected roles/claims: MacApplication presentation and test assembly,
TemplateManagement/current.templates draft_validation and file_exchange,
RuleProfileCollection/Presentation and rules.profile stopped_delivery. Runtime
source, current/target maps, contracts, capability declarations, bindings and
owner acceptance are unchanged; chooser setup stays folded into app assembly.
No new recovered requirement is accepted. Historical receipts remain historical;
current hashes, commands and limitations are in
[main-templates-20261027](validation/main-templates-20261027/README.md).

## Warning actions and folder chooser stack — 2026-10-28

PR #123 is stacked on the warning-action integration. Its prior GUI receipt
remains bound to `c9040bb` and UI test source `3d7ae11`; neither it nor the
separate lower-branch build proves that this combined revision ran. Application
runtime, current and target maps, claims and accepted requirements are unchanged
by the upper UI-test-only layer. Combined source/map identities and fresh
structural validation: `validation/stack-119-123-20261028`. Hosted macOS UI and
unit tests are required for the combined tip.

## Bundled edition catalog — 2026-10-31

TemplateManagement now folds optional resource-manifest loading into its existing
preparation role. C6 / current.templates/edition_resources records the new app
resource reads; bounded_admission and scan_isolation keep their whole-catalog
obligations. Current bridge/application and catalog snapshot interfaces/ABI are
unchanged: no new executable plugin interface or private definitions. No new HC
node is needed for this helper. Target Store delivery/purchase acceptance remains
draft and unproven. Source/map identities and current checks are in
[the receipt](validation/bundled-catalog-20261031/README.md); older receipts remain
historical and do not validate changed preparation code.


Catalog authorization (2026-10-31) folds the thread-safe edition-neutral permission
into TemplateManagement/edition_resources and immutable scan_isolation. The
MacApplication assembly optionally imports the private edition UI only with
BUILDHUNTER_COMMERCE; public builds have no private package dependency. StoreKit
verification and purchase UI belong to the private composition and are outside
this recovered boundary. No extra public topology node or new accepted requirement
is implied. Locked bundles are not read; built-in rules and user files remain
available. Fresh source/map identities and focused checks are in
validation/catalog-access-20261031; previous receipts remain historical.

## Catalog display name — 2026-11-01

The optional commerce tab in MacApplication is labelled Catalog. This is a
presentation-only change: current.application and current.templates claims,
assembly obligations, profiles, bindings and HC topology remain unchanged.
The private edition supplies the tab content. Prior screenshots and runtime
receipts retain their original source identities and do not verify this label.
Fresh source/map hashes and structural check results are in
`validation/catalog-display-name-20261101/identity.json`; structural checks do
not establish visual behavior or purchase acceptance.

## String catalog pilot — 2026-11-01

MacApplication's optional Catalog tab gains an app-owned English/Russian string
catalog. The edition's other strings are owned by its private Swift packages.
No scan, purchase, permission or lifecycle claim changes; current.application and
current.templates, their HC roles and assembly obligations remain unchanged.
This source-localization pilot is not evidence of complete application
localization or visual acceptance. Previous receipts remain historical. Current
project/catalog and map hashes plus structural checks are recorded in
`validation/string-catalog-pilot-20261101/identity.json`.

## Settings presentation — 2026-11-02

MacApplication settings tabs use SF Symbols and a shared minimum frame; Search
no longer fixes its width. Current application and template claims, HC roles,
bindings and assembly obligations remain unchanged. Source identities and
structural checks are in `validation/settings-layout-20261102/identity.json`;
the open-source Search and Templates tabs were visually inspected locally.
The optional private Catalog tab remains to be verified in the MAS composition.

## Scan Rules presentation — 2026-11-02

MacApplication presents existing search filter exclusions in a searchable,
expandable hierarchy. Group actions update the same individual IDs; unknown
persisted exclusions and next-scan snapshot behavior remain unchanged. Python
sections group known IDs and retain unknown rules under Other. Current application
preferences and template/catalog claims, HC topology and assembly obligations
remain unchanged. Source/map identities and structural checks are in
`validation/scan-rules-20261102/identity.json`. The pytest-name search and mixed
selection were manually checked; local XCTest failed to initialize automation
before executing a test (issue #125), and is not a passing runtime receipt.

## Catalog navigation — 2026-11-02

MacApplication owns the selected Settings tab and passes an action to the
private commerce presentation to open Scan Rules. The action reloads enabled
template documents and authorized catalog metadata before showing the filters;
failures and changed access are reported instead of showing a stale list. A
preference-change note is shown when a rule selection changes. The existing
template reading and admission roles cover this additional consumer; HC topology
and scan snapshot obligations remain unchanged. The private preview does not
itself authorize rules. Source/map
hashes and structural checks are in `validation/catalog-navigation-20261102`.
These checks do not prove the private composition or StoreKit behavior.

## Managed catalog source — 2026-11-02

The edition assembly may supply a process-local resource root after verifying access and delivery. Package hashes, size limits and denied-access isolation remain enforced by the template boundary. The affected roles are MacApplication/TemplateManagement, current.templates/edition_resources and current.application/generation; the existing assembly boundary owns source selection. Current source and map identities, tool identities, structural validation and limitations are recorded in `validation/managed-catalog-20261102`. Earlier receipts remain historical. Apple-hosted download, signing and end-to-end evidence belong to the private MAS assembly and are not claimed here.

Accessibility context audit (2026-11-03): existing ReportPresentation,
TemplateManagement and RuleProfilePresentation retain their responsibilities;
SwiftUI composes local IDs and passes the context into embedded native controls.
No functional scan or template claim changes. Source/map identities, observed
native-editor test results, retained standalone AppKit boundaries, and the
Automation-mode UI-test limitation are in
`validation/accessibility-context-20261103.md`.

## Scan rule source badges — 2026-11-02

The Settings presentation labels rules from admitted edition packages and user
documents. The source mapping is accepted only when a separately validated
catalog matches the current scan catalog digest; an unavailable or changed
document leaves the source unlabelled. Built-in rules remain unlabelled. Existing
template admission and current.application preference claims, HC composition,
and scan snapshot obligations remain unchanged. Structural validation and
source identities are recorded in `validation/rule-source-badges-20261102`;
the focused macOS template tests passed locally, but visual acceptance and
Apple-hosted delivery are not established by that result.

## CI status reconciliation — 2026-11-03

The `TrustedStatusPublication` role (`buildhunter.delivery.ci`, standalone and
native-stack profiles) also runs an hourly, read-mostly thread reconciliation when no supported
workflow event fires. Unchanged review states do not produce new statuses; a
transition to ready is verified against current batch evidence. GitHub
may delay scheduled runs; the existing live evidence checks and authority do
not change. This changes CI operation only: product roles, boundary claims and
parent assembly obligations are unchanged. No application runtime acceptance
is implied. The CI Hypercode map records the changed publisher behavior; source
hashes and validation are in [the CI refresh record](validation/ci-thread-refresh-20261103/README.md).

## Shared scan rule row — 2026-11-06

Scan Rules and the optional Store Catalog now use the app-owned `ScanRuleRow`
layout. Selection, icon and disclosure are supplied by their owning view;
the optional edition maps its target identities to shared framework assets and provides preview content. User
origin selects `person.crop.circle`; catalog identity and paid definitions
remain in the edition. Existing classification, persisted selection, catalog
admission, effects, and scan snapshot contracts are unchanged. The layout is
folded into Settings and the existing application/classification boundaries;
no draft requirement is promoted to owner acceptance. Historical evidence retains
its original source scope. Visual and integration validation are recorded in PR.

Source SHA-256: SearchSettingsWindow.swift
`df483cf58c2499f3731409a8268bbfeab0d6514d8196c673d025fe6cee497882`;
BuildHunterApp.swift
`be2f567ff4da4149e3824f915f84ca5d80eb4b6c27b2e3aa38fc4cd0ef64cc45`;
current.hcs
`8df5450485291251d1c30e69d3d795cbb548075d5f1b3e295ee4056fba8977f6`.

### Flexible Settings and rule controls — 2026-11-07

Settings configures a shared content minimum and resizable window across tabs. The
Scan Rules search uses a capsule with a Search placeholder. Enable All is
disabled and explained when all rules are already enabled. The Templates editor
allows narrower columns and keeps its actions reachable by horizontal scrolling.
The `buildhunter.current.application` and `buildhunter.current.templates`
boundaries retain their existing access, persistence and scan obligations; this
is presentation behavior, not a new accepted specification requirement. Earlier
visual evidence remains historical. SHA-256 of BuildHunterApp.swift:
`1ce2c1cfbdc5f95b6223e8e56f3123f751176df5a612871c1e23381b587a567f`;
SearchSettingsWindow.swift:
`5ff12ba377678db55cfbe90270356ad47151938268440bdecb7a404930da393b`;
UserTemplatesWindow.swift:
`b5ff665094a6b5290a225ae1a454f10bafd9af2deb4ebb21c03b866694d63bc4`.
Swift frontend parsing and SpecPM 0.2.0 validation against the local registry
passed, with the four existing abstract-capability warnings. Hypercode CLI was
unavailable.
The Release MAS composition with changed source files overlaid built and passed
signature and sandbox checks. Interactive verification confirmed the search
control, filename filtering, all-enabled state and re-enabling a disabled rule. Settings tabs opened;
dragging the window border could not be verified in the available desktop session.
That build preceded the rebase integrating managed-catalog refresh.

### Catalog discovery in Settings — 2026-11-07

The Store edition's Scan Rules tab presents the availability of additional
Catalog rules, the purchase-access state and a link to the Catalog tab. The
public edition does not receive this Store-specific entry. The
`buildhunter.current.application` boundary and parent obligations remain
unchanged; entitlement and catalog admission continue to be owned by their
existing components. This is a presentation change; older visual evidence is
historical. Source SHA-256: BuildHunterApp.swift
`62559662e98b8b8689621d7585179b67085c7d232b50ab9a6f70510872a5b318`;
SearchSettingsWindow.swift
`d60787d1ef4f181991c567eb2408167993abd8306553c06577d68c9a45b7dd2f`.
Swift frontend parsing and `make specpm-validate` passed with four baseline
warnings. A Release MAS composition based on the TestFlight 9 pins compiled
with both changed source files overlaid; signature, sandbox and resource hash
checks passed. This does not establish visual runtime behavior. Hypercode CLI
was unavailable.

### Benchmark dependency discovery — 2026-11-14

The CI comparison harness discovers Cargo's actual release library directories
instead of assuming `release/deps`. This preserves the same benchmark and
thresholds across Cargo artifact layouts. Full baseline/candidate comparisons
passed locally with Rust 1.97 and 1.100; hosted CI remains the authority for
its own required check. Source SHA-256:
`3bb3f794cd694c32fe12ab182b3acc904fb70cf87cff526aa3cf62e42d7fa111`
(`scripts/compare_performance.py`).

### Checkbox and icon spacing — 2026-11-07

The GUI Settings presentation adds leading space to the labels of individual
and group checkboxes. The MacApplication role and `buildhunter.current.application`
boundary remain unchanged: selection, accessibility identifiers, scan policy and
parent assembly obligations are unaffected. Catalog preview rows have no checkbox.
This is a presentation adjustment, not a new accepted requirement; earlier visual
evidence remains historical and does not prove the new layout. Source SHA-256:
`3a1192369b79d7966443958e7363383ebea72ca645f3240b353d5ddeaab4686c`
(`macos/Sources/BuildHunter/UI/SearchSettingsWindow.swift`).
Swift frontend parsing and `make specpm-validate` with SpecPM 0.2.0 and the
local registry passed; the four existing abstract capability warnings remain.
Hypercode CLI was unavailable. No new visual runtime evidence was collected.

### Refresh managed catalog settings — 2026-11-07

The GUI Settings role refreshes its admitted scan-rule list when managed asset
delivery becomes ready, including when Settings opens after delivery. Explicit
navigation retains its existing behavior and the same access and template
snapshot guards. This changes presentation freshness, not catalog admission,
scan snapshots or the `buildhunter.current.application` parent obligations.
Historical visual and runtime evidence does not cover this change. Source
SHA-256: `44566a702c3e4851950066dac2cad86b8a788955082b186005ce312a1767a223`
(`macos/Sources/BuildHunter/UI/BuildHunterApp.swift`).
Swift frontend parsing and `make specpm-validate` (SpecPM 0.2.0, local registry,
four baseline warnings) passed. A local Release MAS composition based on the
TestFlight 9 pins compiled with the changed app source overlaid; its signature,
sandbox and resource hashes passed verification. This is not a TestFlight
runtime or asset-download test. Hypercode CLI was unavailable.

## Selected-root-relative facts and terminal marker links — 2026-11-06

Historical implementation below is superseded by the 2026-11-07 symlink entry
behavior described at the top of this record; its original evidence is preserved.

The owner requested harmonizing terminal marker-symlink handling and supporting
context-sensitive catalog paths. The default CLI/GUI catalog scanner now rejects
terminal symlink markers, while retaining its selected-root parent lookup and
pathname acquisition limitations. The strict scanner keeps descriptor-scoped
marker acquisition. Both provide the same optional `node.relative_path` fact,
rooted lexically at the selected scan root; unavailable paths remain unknown.
The pure Rifle policy adapter does not acquire filesystem facts. Historical R2/R4
receipts and the frozen migration corpus remain intact; tests identify the one
intentional expectation change. See `validation/relative-path-markers-20261106`.

## Command-line Help — 2026-12-13

The native Help book now documents the App Store and GitHub CLI entry points,
folder access, JSON output and the built-in-rule limitation. This is a
documentation change within `buildhunter.current.application`; scan, profile,
bookmark and assembly contracts are unchanged. The HTML navigation and both
command examples were checked, and the Debug app build generated both Help index
formats and bundled the updated HTML. Search in Help Viewer was not exercised.
`make specpm-validate` passed with zero
errors and four existing platform warnings. Source SHA-256:
`186c57ecf709e8ad08cfa3867f831063b04dac38a02ecd8eba2354410baf6c6d`
(`macos/Resources/BuildHunter.help/Contents/Resources/en.lproj/index.html`).

## Template writing help — 2026-11-15

The shared macOS asset catalog gains framework and tool icons. These are
presentation resources; scan, rule and template behavior and assembly
obligations are unchanged. `actool` compiled the asset catalog locally and
`make specpm-validate` passed with four existing platform warnings. The
application's default marketing version was also aligned with release
`v0.1.3`; release overrides remain authoritative. No visual app validation was
performed for these assets.

The Unity, Godot and Unreal Engine icon additions are likewise presentation-only
resources. They do not change scan, rule, template or assembly contracts.
The asset catalog compiled with `actool`; `make specpm-validate` passed with
zero errors and the four existing platform warnings. Visual app presentation was
not verified in this check.

The subsequent native Help Book replaces the sheet with an offline Help Viewer
article, accessible from the Help menu and the Templates settings button. This
remains a presentation change; template validation, scanning, and the existing
assembly obligations are unchanged. On an isolated local Debug app identity,
the Help menu opened the book and the Templates button opened its article.
Search and the signed App Store build have not been verified in this check.
Source baseline `74dddc17e6058f354920d8efa2951bbd67fb90da`;
UI SHA-256 `815270876d7cfeb69da94651a987a47f377afb419322012a3b4a4abd1092501d`;
template article SHA-256 `529c2c4066d618dedadea19b72a54696609515e270160c66d03431b47a7c0c67`.
`make specpm-validate` passed with zero errors and four baseline warnings.

The Templates settings view now includes a local step-by-step help sheet, using the existing generated example and linking to the public language reference. This presentation is folded into TemplateManagement; current.templates file_exchange, draft_validation, scan_isolation and existing assembly obligations are unchanged. The help itself does not alter files or scan state. Prior receipts remain historical; a local Debug build confirms compilation only, not visual or accessibility acceptance.

Source baseline `efb81febd8e51d54213742335e90a4f9fef6afb9`; changed UI SHA-256 `5d8fbd11f381a252bdfc3c86c5462a37b0304cc43a1560195e25ad53923c92e6`. Unchanged current HC/HCS SHA-256: `69cbc997c36ff5c48a6f9501cda7e5ea758cc2051f53a5f415e15194e252db0f` / `c30b8ee6b9ec8f26ec5ccf6cf8150d529f711178902a5e6ea61281633d03d4ad`. `make specpm-validate` (SpecPM 0.2.0, local registry) passed with zero errors and four existing abstract platform warnings. Hypercode CLI was unavailable, so HC parse/validation was not run; unchanged topology is a source review, not structural verification.
