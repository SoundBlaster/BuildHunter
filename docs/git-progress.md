# Git inventory timing and strategy selection

The Mac window uses `GitScanStrategies(traversal: .hybrid, sizes: .progressive)`
by default. Inject a different value into `WindowScanModel` or
`RustScanEventSource` before scanning. The two switches are independent.
The CLI uses the same hybrid scheduler and produces a final report.
Ordinary build-artifact scans keep depth-first scheduling and now use the
same progressive size observer in the macOS window.

| Choice | Behavior |
| --- | --- |
| `.depthFirst` | Take the newest queued directory. |
| `.hybrid` | Give four turns to discovery outside selected subtrees, two to Git storage paths and one to remaining work. Skip empty lanes. |
| `.finalOnly` | Publish row bytes when measurement finishes. |
| `.progressive` | Also publish changed inclusive totals for open rows at the first checkpoint with changes after 25 ms, then about every 100 ms. A row marked ≥ can move up the size ranking. Stop keeps the last known value as partial. |

The priority paths are directories named `.git`, `objects` or ending in
`objects/pack` inside selected subtrees. Classification still uses physical
markers. The two front queues normally serve older tasks first. Details use
LIFO. All three use LIFO near either shared admission limit. Worker overlap,
tree shape and queue pressure can change the order. A repository's exact
size is unknown until its descendants have been measured.

## TB5 comparison on December 21, 2026

macOS 27.0, arm64, Rust 1.100.1, release static libraries with profiling on.
Baseline `eb72cc9a5f3c664785309f9c31b1bce628524338`, candidate
`b9cd0f5e3569aec813cc4758d44f0df58dd3c57d`. Each dataset used one baseline
warm-up followed by five runs per combination, reversing the order on
alternating rounds. The table gives median milliseconds at the C callback
and on return. Swift rendering and launching the app are outside the timer.

| Dataset | Mode | 90% of roots found | 80% of root bytes reported | End |
| --- | --- | ---: | ---: | ---: |
| 256 peers + 256 nested | Previous | 132.23 | 119.98 | 148.17 |
| | Depth first + progress | 135.90 | 128.07 | 156.32 |
| | Hybrid + final | 4.45 | 113.50 | 138.22 |
| | Hybrid + progress | 4.54 | 105.20 | 138.66 |
| Large pack + 32,768 empty folders + 64 peers | Previous | 3.10 | 347.64 | 347.78 |
| | Depth first + progress | 342.28 | 25.02 | 349.71 |
| | Hybrid + final | 1.35 | 343.16 | 344.00 |
| | Hybrid + progress | 1.38 | 25.01 | 344.96 |
| Xcode SourcePackages, 48 roots | Previous | 130.13 | 128.27 | 133.73 |
| | Depth first + progress | 116.58 | 123.18 | 143.64 |
| | Hybrid + final | 2.19 | 122.95 | 131.01 |
| | Hybrid + progress | 2.15 | 104.88 | 130.38 |
| SwiftPM cache, 53 bare repositories | Previous | 9.57 | 11.23 | 11.78 |
| | Depth first + progress | 8.85 | 9.98 | 13.09 |
| | Hybrid + final | 1.54 | 11.44 | 11.74 |
| | Hybrid + progress | 1.44 | 11.51 | 11.94 |
| 160 APFS clones with working trees | Previous | 565.10 | 519.42 | 646.23 |
| | Depth first + progress | 595.24 | 535.70 | 691.36 |
| | Hybrid + final | 3.42 | 497.52 | 612.26 |
| | Hybrid + progress | 3.45 | 25.01 | 635.80 |

A root is a finding without a Git parent. The byte metric replaces each
root's previous value with its latest snapshot or completion and compares
the sum to the final root total. Nested findings never add a second copy.
Every run matched the warm-up by raw path, parent path, Git kind, final bytes
and partial flag. The respective datasets had 4,096, 456, 1,831, 1,695 and 1,280 rows.

The main gain is earlier discovery. The large-pack case benefits from
progress while directory processing continues. The cache completed before
the first snapshot and took slightly longer to report 80% of bytes. These
warm runs cannot predict a full home-directory scan or guarantee speedups.
Dispatch order affected the old large-pack case substantially across runs.

### Time to the first gigabytes

The 160-repository tree used 128 MiB APFS clones as mock pack files and
46,080 small working files. Its metadata total was 21,664,235,520 bytes.
Clones share blocks. These numbers measure the time until the engine
can report volume. They do not measure physical bytes read or freed.

| Mode | 2 GB (ms) | 10 GB (ms) |
| --- | ---: | ---: |
| Previous | 64.30 | 301.01 |
| Depth first + progress | 39.92 | 320.58 |
| Hybrid + final | 71.94 | 299.17 |
| Hybrid + progress | 25.01 | 25.01 |

The first batch passed both milestones while working files were still being
measured. In an earlier experiment, deferring that first batch to 100 ms
delayed the 2 GB milestone to 74.93 ms against 69.89 ms on its baseline.
This motivated the shorter initial interval.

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
python3 scripts/compare_git_progress.py "$TMPDIR/before" "$TMPDIR/after" --large
```

To compare a local directory, pass its path as the third positional argument.
Use an unchanged, readable Git tree. The driver rejects incomplete scans
and inventory changes and removes only its own temporary fixtures.
