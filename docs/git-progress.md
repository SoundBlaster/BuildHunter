# Git inventory timing and strategy selection

The Mac window uses `GitScanStrategies(traversal: .hybrid, sizes: .progressive)`
by default. Inject a different value into `WindowScanModel` or
`RustScanEventSource` before scanning. The two switches are independent.
The CLI uses the same hybrid scheduler and produces a final report.
Ordinary build-artifact scans keep the previous scheduling and event stream.

| Choice | Behavior |
| --- | --- |
| `.depthFirst` | Take the newest queued directory. |
| `.hybrid` | Give four turns to discovery outside selected subtrees, two to Git storage paths and one to remaining work. Skip empty lanes. |
| `.finalOnly` | Publish row bytes when measurement finishes. |
| `.progressive` | Also publish changed inclusive totals for open rows about every 100 ms. A row marked ≥ can move up the size ranking. Stop keeps the last known value as partial. |

The priority paths are directories named `.git`, `objects` or ending in
`objects/pack` inside selected subtrees. Classification still uses physical
markers. The two front queues normally serve older tasks first. Details use
LIFO. All three use LIFO near either shared admission limit. Worker overlap,
tree shape and queue pressure can change the order. A repository's exact
size is unknown until its descendants have been measured.

## TB5 comparison on December 21, 2026

macOS 27.0, arm64, Rust 1.100.1, release static libraries with profiling on.
Baseline `eb72cc9a5f3c664785309f9c31b1bce628524338`, candidate
`62650422190f842ab175c5b8bdd755d548bf2804`. Each dataset used one baseline
warm-up followed by five runs per combination, reversing the order on
alternating rounds. The table gives median milliseconds at the C callback
and on return. Swift rendering and launching the app are outside the timer.

| Dataset | Mode | 90% of roots found | 80% of root bytes reported | End |
| --- | --- | ---: | ---: | ---: |
| 256 peers + 256 nested | Previous | 120.40 | 110.87 | 137.92 |
| | Depth first + progress | 128.06 | 122.39 | 150.86 |
| | Hybrid + final | 4.59 | 112.24 | 137.05 |
| | Hybrid + progress | 4.57 | 105.50 | 137.82 |
| Large pack + 32,768 empty folders + 64 peers | Previous | 3.52 | 349.99 | 350.07 |
| | Depth first + progress | 3.09 | 100.01 | 351.37 |
| | Hybrid + final | 1.37 | 343.16 | 343.23 |
| | Hybrid + progress | 1.31 | 100.01 | 343.98 |
| Xcode SourcePackages, 48 roots | Previous | 130.92 | 132.06 | 133.96 |
| | Depth first + progress | 117.13 | 123.06 | 145.15 |
| | Hybrid + final | 2.13 | 129.43 | 133.79 |
| | Hybrid + progress | 2.24 | 104.82 | 132.91 |
| SwiftPM cache, 53 bare repositories | Previous | 11.19 | 11.52 | 13.07 |
| | Depth first + progress | 9.45 | 10.75 | 13.70 |
| | Hybrid + final | 1.58 | 11.63 | 12.10 |
| | Hybrid + progress | 1.55 | 12.16 | 12.80 |

A root is a finding without a Git parent. The byte metric replaces each
root's previous value with its latest snapshot or completion and compares
the sum to the final root total. Nested findings never add a second copy.
Every run matched the warm-up by raw path, parent path, Git kind, final bytes
and partial flag. The respective datasets had 4,096, 456, 1,831 and 1,695 rows.

The main gain is earlier discovery. The large-pack case benefits from
progress while directory processing continues. The cache completed before
the first snapshot and took slightly longer to report 80% of bytes. These
warm runs cannot predict a full home-directory scan or guarantee speedups.
Dispatch order affected the old large-pack case substantially across runs.

## Reproduction

Preserve the previous release archive before building the candidate.
Use the candidate header and probe for both executables. Set `TMPDIR` and
`CARGO_TARGET_DIR` to the selected test volume first.

```sh
# At the previous revision
cargo build --offline --locked --release --lib --target aarch64-apple-darwin
archive="$CARGO_TARGET_DIR/aarch64-apple-darwin/release/libbuild_hunter.a"
cp "$archive" "$TMPDIR/previous.a"

# At the candidate revision
cargo build --offline --locked --release --lib --target aarch64-apple-darwin
probe=scripts/git_progress_probe.c
header=macos/Sources/BuildHunter/Bridge
clang -O2 -I"$header" -DBASELINE "$probe" "$TMPDIR/previous.a" -o "$TMPDIR/before"
clang -O2 -I"$header" "$probe" "$archive" -o "$TMPDIR/after"
python3 scripts/compare_git_progress.py "$TMPDIR/before" "$TMPDIR/after"
python3 scripts/compare_git_progress.py "$TMPDIR/before" "$TMPDIR/after" --skewed
```

To compare a local directory, pass its path as the third positional argument.
Use an unchanged, readable Git tree. The driver rejects incomplete scans
and inventory changes and removes only its own temporary fixtures.
