# Scanner review · 2026-12-26

[Workflow](specgraph-pilot.md) · [Draft boundary](current-scan.spec.yaml) · [Claim index](nodes/BH-SPEC-0004.yaml) · [Current roles](hypercode/current.hc) · [Bindings](hypercode/current.hcs)

The product graph assigns each of the 24 original constraints to exactly one
review address. Start at the owning YAML. The key under `specification.review`
pairs the original ID with function names, exact tests and the scope of the
review. The parent retains the CLI/GUI contract, status precedence, manifest
identity and an index of every owner. All nodes remain drafts.

```mermaid
flowchart TD
  S["0004 · Scan lifetime and terminal status"]
  A["0201 · Session"]
  B["0202 · Root admission"]
  C["0203 · Access and links"]
  D["0204 · Directory workers"]
  E["0205 · Measurement"]
  F["0206 · Traversal coordinator"]
  G["0207 · Resources"]
  H["0208 · Git inventory"]
  A --> S
  F --> S
  H --> S
  G --> A
  B --> F
  D --> F
  E --> F
  C --> B
  AL["0180 · Recovered aliases"] --> B
  Q["0181 · Proposed visibility experiment"] --> H
```

Arrows mean `refines`. A worker finding can affect the parent contract
through the coordinator. A required consumer of 0004 still sees one public
package capability. `--impact` follows the owner, its ancestors and required
consumers. Named claim links and optional consumers are reported separately.
The broad review set is conservative.

The first flat split produced a native fan-out observation at 0004.
The current split groups admission, workers and measurement under 0206.
Resources refine session setup. Scoped access refines admission. Both
authored refinements keep their stable IDs, with narrower parents.

## Code and test review

| Node | Constraints | Distinct linked tests | Main observable checked |
| --- | ---: | ---: | --- |
| [BH-SPEC-0004](nodes/BH-SPEC-0004.yaml) | 2 | 8 | Policy and event callbacks run serially on the caller. Churn and I/O have separate terminal outcomes. |
| [BH-SPEC-0201](nodes/BH-SPEC-0201.yaml) | 4 | 16 | Workers join before final events and backend release. Guards survive unwind. |
| [BH-SPEC-0202](nodes/BH-SPEC-0202.yaml) | 4 | 15 | Preflight precedes root I/O. Only confirmed Data aliases are skipped on standard root scans. |
| [BH-SPEC-0203](nodes/BH-SPEC-0203.yaml) | 2 | 10 | Backend errors survive. Replaced entries add notices and zero file bytes. |
| [BH-SPEC-0204](nodes/BH-SPEC-0204.yaml) | 3 | 14 | Listing precedes measurement. Pages preserve markers and ownership of completion. |
| [BH-SPEC-0205](nodes/BH-SPEC-0205.yaml) | 3 | 12 | Sparse, nested and hard-linked entries, slots, cached errors and fallbacks. |
| [BH-SPEC-0206](nodes/BH-SPEC-0206.yaml) | 3 | 12 | Stop after receipt retires work and prevents dispatch. Ignored measurements have no size effects. |
| [BH-SPEC-0207](nodes/BH-SPEC-0207.yaml) | 2 | 12 | Budget growth checks thresholds. CPU and RSS gaps remain independent. |
| [BH-SPEC-0208](nodes/BH-SPEC-0208.yaml) | 1 | 8 | Marker bounds, special files, scheduling parity, cancellation and progress. |

All 24 criteria have a review with Rust function references and
executed tests. The 112 test links resolve to 97 distinct successful tests across the
nine contracts. The 68 distinct file/function references span 27 Rust files. Some tests exercise multiple obligations. The two gaps
`scoped_acquisition` and `startup_disk_aliases` now have explicit graph
evidence. SpecPM's own direct-support count describes the original manifest.

### Results and limits

- **0203 · Backend routing.** The product rejects a scoped file slot that becomes a directory or link before using its byte count. A new Unix fixture replaces both after listing, retains one stable peer and expects exactly two path-specific notices, one partial result, a changed status and zero live prepared handles at return. The spy supplies a fixed size, making accidental native size fallback visible. Its underlying std calls cannot certify an OS sandbox.
- **0208 · Git discovery.** A new CLI fixture writes regular markers of 4096 and 4097 bytes including prefix and newline. Only the first creates a checkout and marker finding. The hybrid default is the product path. The legacy ABI retains depth-first selection through the zero selector. The [visibility experiment](nodes/BH-SPEC-0181.yaml) is open. No deadline for surfacing a late large repository was tested.
- **0202 · Startup volume.** The replay requires directory identity for both spellings of Users before running the live observer. A test returning early on a different volume layout cannot count as positive evidence here. The restricted test stops at Users. Other mount layouts, concurrent remounts and full-disk coverage remain open.
- **0201 / 0206 · Failure and lifetime.** Setup rejection, worker and callback unwind, response ordering and helper shutdown have behavioral exercises. Inspection covers the ordering of the guarded calls and final publication. Coverage of every possible worker interleaving, forced abort and injected coordinator guard setup failure remains open.
- **0204 / 0205 · Live trees.** Page replay, substitution before reopening, batch errors and partial totals were tested. A path check followed by an open still has a race window. Non-Unix fallback was inspected only.
- **0207 · Resource accounting.** Ledger release, channel pressure, growth thresholds and missing telemetry have tests. Payload limits describe the scan. Whole-app RSS additionally includes UI and consumer state.

## Reproduce

Use the [pinned SpecGraph environment](specgraph-pilot.md#run-from-the-product-checkout)
on macOS with a populated Cargo cache, fresh checkout-specific build paths
and a split startup disk. The verification action builds and runs local test
code. Set `CARGO_TARGET_DIR` and `TMPDIR` before running it. On the development
Mac use the verified TB5 checkout paths from the project instructions.

```sh
"$sgpy" -B scripts/specgraph_pilot.py --impact 'buildhunter.current.scan#scoped_acquisition'
"$sgpy" -B scripts/specgraph_pilot.py --verify-scanner
"$sgpy" -B scripts/specgraph_pilot.py --replay
```

The read-only graph check validates ownership, exact acceptance strings and
review anchors. The opt-in replay builds both Rust libraries together with
all features and runs the test executables reported by Cargo. It then builds
the default CLI and checks verbose unittest results. Any failed command or
missing, ignored or skipped linked test blocks a successful replay. The aliases
history replay only checks symbols in the two committed snapshots.

### Changing a claim

1. Find `buildhunter.current.scan#<id>` with `--impact`. Keep the ID stable. Start the proposal in the owning node's context. Keep the proposal distinct from recovered behavior.
2. After review, edit the SpecPM source statement and the exact tagged statement in its owner together. Update its function references, tests, review limits and timestamp. The parent review for its two criteria is hand-maintained. Sync derives the ownership index. A move needs matching changes on both sides plus reparenting any linked refinements.
3. Run `--sync`, inspect the updated source digest and owner map, run the read-only check, then `--verify-scanner`. Sync refuses a changed scanner statement until its reviewed copy agrees. Preserve earlier Git revisions when referring to historic criterion pointers.

## Local verification snapshot

The code baseline is the merge of #180. This pass changes two test fixtures and
the graph tooling. The executable scanner policy and vendored Hunter sources
match that baseline. Evidence applies to the source and test inputs below on
this macOS host. Replay on any changed source, test or contract.

- rustc 1.100.1 and Cargo 1.100.1 on macOS. `cargo clippy --locked --offline --all-targets --all-features -- -D warnings` passed. SpecPM 0.2.0 reported zero errors and four existing registry warnings. Both Hypercode maps parsed and validated in both of their profiles.
- Default locked offline Rust library runs passed 121 BuildHunter and 145 Hunter tests.
- The locked offline all-feature replay passed 124 BuildHunter and 150 Hunter tests. The default CLI suite passed 19 tests. The adapter matched all 97 distinct named tests to successful results.
- The native advisor selected 11 nodes under 0004 (nine owners plus the two refinements). Graph health reported zero observations on all nine owners. Native lint and criterion inventory passed for 27 project nodes and 145 criteria. The count of imported clauses stays at 138.
- On a disposable copy, drift in acceptance text, duplicate ownership, an invalid refinement cycle, a renamed function, a missing architecture role and a mismatched filename/ID all stopped sync. The restored copy passed.
- The current map and binding hashes are recorded in the [pilot log](specgraph-pilot.md#validation-record). The role split follows existing ownership. Code review evidence and execution results have draft status and remain subject to owner review.

```text
abed08f2b2e2936c0a926f736783581785b41cddcd979df305c3787915994707  specs/current-scan.spec.yaml
0390e85ee4bb109ebb45ac75652b9e2d62344353195a9e707a6cca340030d5cc  src/scoped_access_tests.rs
c6127952c638a22fd357ed24beb6f1a67ffbb63467ecac29cc9b0c4e0f93ec9b  scripts/test_cli.py
a35dc72b2d8084bab23979659ec1af3d5a42280d5901a1678c68b0933f5c5fe1  Cargo.lock
```
