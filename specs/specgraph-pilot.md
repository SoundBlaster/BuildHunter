# BuildHunter · SpecGraph migration pilot

[Progress](specification-progress.md) · [SpecPM manifest](../specpm.yaml) · [Architecture](hypercode/README.md) · [Product graph](nodes/) · [Adapter](../scripts/specgraph_pilot.py)

Start a change at a **claim**. For the startup disk example, open
[the recovered behavior](nodes/BH-SPEC-0180.yaml), check its parent
[scanner contract](current-scan.spec.yaml) and inspect the tests and consumers
below. For a new change, start with [the Git visibility proposal](nodes/BH-SPEC-0181.yaml).

## Scanner decomposition

[Scanner graph and executable review](scanner-review.md) · [Claim owners](nodes/BH-SPEC-0004.yaml)

The scanner now has two cross-cutting criteria and eight named refinements.
Each of its original 24 conditions lives in one place. The projected parent
keeps the registry and hand-edited review for the two shared conditions.
Sync checks exact imported wording against the owned criteria before writing.
Its eight slices preserve the draft contract and carry their own reviews.
Follow the aliases to 0202 and the Git proposal to 0208.
The [terminal delivery trial](speclink/terminal/README.md) adds one recovered
bridge refinement, bringing the graph to 28 nodes and 148 criteria. Its three
criteria narrow the bridge and generation claims without duplicating the SpecPM
projection. The initial counts below describe the pre-split snapshot.

See the [receiver trial](speclink/receiver/README.md) for a separate draft passport and two-window Debug controls under 0182. The graph counts are unchanged.

## What crossed the boundary

The imported baseline is BuildHunter `800d6a139e96449611758bc0bcb8cdf6751a7377`. All 17 draft
BoundarySpecs project to 17 boundary IDs with 138 imported criteria. The two
handwritten refinements add seven criteria. Each node starts at `outlined`.
A MUST in an imported draft preserves the author's wording. Acceptance by
the owner and verification of a particular revision remain separate decisions.

```mermaid
flowchart LR
  subgraph Recovered["Recovered boundaries · scope and opt-ins apply"]
    CI["01 CI"]
    Web["02 Website"]
    Budget["03 Resource limits"]
    Scan["04 Scanner"]
    Filter["05 Classification"]
    Bridge["06 Bridge"]
    App["07 Clients"]
    Templates["08 Templates"]
    Profile["09 Profiling"]
    Catalog["14 Catalog scan"]
    Snapshot["15 Snapshot"]
    Policy["16 Plugin policy"]
    Plugin["17 Plugin scanner"]
    App --> Scan & Filter
    App -.-> Templates & Bridge
    Bridge --> Templates & Catalog & Scan & Filter
    Filter --> Catalog & Snapshot
    Templates --> Snapshot
    Profile --> Catalog
    Catalog --> Snapshot & Scan
    Snapshot --> Policy
    Plugin --> Scan & Policy
  end
  subgraph Design["Target design only"]
    Product["12 Product"] --> Hunter["10 Hunter"] & Rules["11 Rules"]
    Product -.-> Registry["13 Catalog"]
    Registry --> Rules
  end
  Roots["0202 Admission"] ==>|refines| Walk["0206 Coordinator"]
  Walk ==>|refines| Scan
  Inventory["0208 Git"] ==>|refines| Scan
  Alias["180 Recovered aliases"] ==>|refines| Roots
  Git["181 Proposed visibility experiment"] ==>|refines| Inventory
  Git --> Budget & App
```

Solid arrows point to required local providers or explicit prerequisites.
Dotted arrows show optional providers. Thick arrows identify refinements.
The initial 17 nodes contain 18 required local edges, three optional edges
and 33 external capability references (including repeated uses).
Resolve edges by capability ID. For example, the plugin scanner boundary
provides `buildhunter.plugin.scan`. External requirements keep their
original optionality. The four design boundaries stay in a separate lane.
The other 13 include delivery and opt-in behavior, with applicability in
the referenced source. Current and target Hypercode remain independent.

The adapter reads the package manifest, verifies the provider index, and
projects intent, exclusions, dependencies and tagged acceptance strings.
For interfaces, effects, bindings, exact evidence and profile details, follow
`specification.source` back to the full file. Its SHA-256 includes those
unprojected fields. Use `boundary#constraint_id` across edits. An
`/acceptance/N` pointer is meaningful only with its declaration revision.

## Run from the product checkout

Use a trusted SpecGraph source checkout at `a7531de82c0fd30160fd0c08c6c3cb76497c21b1`
and its Python environment with the engine dependencies installed. The adapter
uses that revision's internal tools. Upgrade and review those imports together.
The location of the checkout is configurable. On the development Mac:

```sh
export SPECGRAPH_ROOT="$PWD/../0AL/SpecGraph"
sgpy="$SPECGRAPH_ROOT/.venv/bin/python"
"$sgpy" -B scripts/specgraph_pilot.py
"$sgpy" -B scripts/specgraph_pilot.py --impact 'buildhunter.current.scan#startup_disk_aliases' --replay
"$sgpy" -B scripts/specgraph_pilot.py --impact 'buildhunter.current.scan#git_inventory'
"$sgpy" -B "$SPECGRAPH_ROOT/tools/spec_yaml_lint.py" specs/nodes/*.yaml
"$sgpy" -B "$SPECGRAPH_ROOT/tools/product_workspace_next_moves.py" --workspace-root "$PWD" --target-spec BH-SPEC-0181
```

The replay needs both Git trees from PR #180. The default check reads the
working tree, lints nodes, parses criterion inventories, checks identity,
references, dependency cycles, Rust symbol names and projection drift, and
queries graph health and targeted product advice. The pilot expects review
for each authored leaf. An advisor recommendation is a proposed next step.
Allowed paths are confined to the individual YAML files. Run the advisor
against a handwritten leaf. Broad refinement of generated nodes would be lost
on sync. The scanner [review protocol](scanner-review.md#changing-a-claim)
protects its annotated clauses during sync.

## Retrospective · startup disk aliases

The reported symptom was two table rows with similar paths. The restricted
macOS probe in [the log](specification-progress.md) found two routes to the
same file through Users and Data. A difference solely in leading slashes
remains unconfirmed. Node [0180](nodes/BH-SPEC-0180.yaml) pins the snapshots.

| Snapshot | Named constraint | Function | Rust test symbols |
| --- | --- | --- | --- |
| First parent of #180 | absent | absent | 0/2 |
| Merge of #180 | present | present | 2/2 |

The replay reads committed blobs. Run `cargo test --locked --lib --all-features`
for behavioral checks on macOS. The live observer can skip its assertions
when the volume precondition fails. Keep the probe observation, test result
and owner decision separately attributable.

The impact query identifies the scanner and six downstream boundaries for
review. The exact claim links to 0180. The Git experiment also depends on
the application, so it appears in the wider review set. A dependency is
a reason to inspect a consumer, with no inference of a defect.

## Forward work · one large repository discovered last

[0181](nodes/BH-SPEC-0181.yaml) is an open experiment. It ties the scheduling
claim to the application and memory policy. The existing skewed fixture in
[compare_git_progress.py](../scripts/compare_git_progress.py) has 64 peers
and a 64 MiB pack. The proposed fixture puts one 100 GB repository among
99 small ones. Record actual discovery order, time to first display and
time to first place, visibility by decile, final parity, RSS and duration.
Review thresholds before treating them as a performance commitment.
Both leaves returned `refine_spec` with review required.

1. Search by claim with `--impact`. Check the owning role in Hypercode, optional profiles and direct evidence.
2. Author a new small `BH-SPEC-....yaml` under `specs/nodes/`. Use 0181 as the proposal template. Set its own ID, timestamps, YAML-only path, exact claim, parents, dependencies, references and observable acceptance. Keep the decision open for review.
3. Review that node and the native recommendation. After an owner decision, update affected SpecPM contracts, maps and implementation together. Re-run the applicable behavioral checks and link fresh evidence to the criterion and revision.
4. Run `make specpm-validate`, then `"$sgpy" -B scripts/specgraph_pilot.py --sync` and the read-only check. Inspect the generated diff and commit both sides together. Allocate a permanent ID in the adapter for any new boundary. Restore a previous state by reverting the pilot changes together.

## Decision at initial import

Use the graph to plan individual changes. Keep existing boundary text under
SpecPM ownership during the trial. The project adapter is one-way. A second
editable copy of the same contract would create conflicting ownership.

- Native health initially flagged 12 of 17 imports above five criteria. The [scanner review](scanner-review.md) reduces the count to 11. Both authored refinements and all nine scanner owners pass graph health.
- 56 of 138 constraints have an explicit test reference and 54 have both source and test references. Five lack any direct `constraints.<id>` link in SpecPM evidence. These counts describe declarations. A matching file or symbol alone cannot establish test execution or behavior.
- Review `scoped_acquisition`, `startup_disk_aliases`, bridge `catalog_progress`, application `artifact_progress` and catalog `size_observer` first. The [scanner review](scanner-review.md) supplies source and test anchors for both scanner claims. All five original SpecPM gaps remain visible.
- Trial exit requires a reviewed new leaf, a revision-bound behavioral result, and an explicit decision about which representation owns each migrated claim before retiring a SpecPM boundary. No owner acceptance or production enforcement is implied by this pilot.

## Validation record

At initial import, before the [scanner split](scanner-review.md).

Local macOS, 2026-12-26. All 19 YAML files passed native lint. Native inventory
loaded 145 criteria. Both targeted reviews and the Git history replay passed. The [scanner snapshot](scanner-review.md#local-verification-snapshot) records the expanded inventory.
On a disposable TB5 copy, changing a source constraint, removing a dependency
target, renaming a Rust test, introducing a dependency cycle and breaking a
claim ID each failed the check. The restored fixture passed.

Rust library tests passed with default (120) and all features (123).
SpecPM validation passed with the four baseline registry warnings. Both maps
parsed and validated for CLI, GUI, public and store respectively. No executable
roles changed. SHA-256 at the pilot baseline, relative to the repository root:

```text
f4bf0580c5bd7c04acada5313084e87ded9fb5d443be77afff0174eedc06c59e  specs/hypercode/current.hc
5a18b5978d57ad4e50447c923411ce875d8dad2184057c3b37552aad52244edf  specs/hypercode/current.hcs
bc3acb341000361d0eb2836fd4740e93575b02e15d33235de8f1a4708b8267b9  specs/hypercode/target.hc
5e46fa6a02346a3f7fb821b12c218d81d3d556281bba33bca31c949254b5db21  specs/hypercode/target.hcs
```
