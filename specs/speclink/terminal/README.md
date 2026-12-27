# Terminal delivery trial

[SpecGraph node](../../nodes/BH-SPEC-0182.yaml) · [FeaturePassport](passport.json) · [Mapping](mapping.json) · [Catalog](Catalog.json) · [Swift tests](../../../macos/Tests/BuildHunterTests/TerminalDeliveryTests.swift)

A warning can hide a different terminal argument. Exercise the invalid byte fixture from
`MigrationParityTests` through the actual Swift callback, bridge, channel, stream and model for
Rust codes 0 and 4. Finish the row first so that only the warning can mask a success.
Each run uses one active generation. The two faults replace only the terminal argument.

| Bridge choice | Send and reducer input | Window model | Observation |
| --- | --- | --- | --- |
| failed | failed | incomplete | Failure applied with the original warning |
| failed | completed | incomplete | Hidden substitution detected |
| failed | completedWithChanges | completed | Visible false success detected |

An exact path without a warning preserves both kinds of success.

## Observation boundaries

The Swift anchor selects the status overload on the bridge. The historical
trial at `4bc864e32090135da8c23ede14fe5773244a97f7` used only the basename. Its original evidence belongs
to that snapshot. Use fresh test results when verifying this revision.

The test bundle pins [SpecLink](https://github.com/0al-spec/SpecLink/tree/7ce0e4d24e087d3f2fce7f9616701b56c6643995)
at `7ce0e4d24e087d3f2fce7f9616701b56c6643995`. The Debug probe receives the real result from
`RustScanBridgeContext.finish` and the prepared argument. `DecisionFlow.observe` records
that choice, the actual event passed to send and its Boolean receipt. Check both
links and use the report UUID as operation ID. The recorder projects only outcome
codes and IDs. It retains at most three samples per call and fails the test on a drop.

A private channel with one terminal per report connects that synchronous observation
to an independent consumer check. Observe entry into `apply` before its guard and
the phase at the end of the accepted branch. Compare window, report, generation,
input code, warning counts and resulting phase. The synchronous call ID ends at send.

Closing before send rejects the event. Closing after acceptance discards buffered
events. An old generation is filtered before apply. In all three cases the missing
terminal fallback can produce the same incomplete state. The stale reducer control
separately observes a rejected input and then a successful current report.

The UI test `testWarningsTableCopiesRowsAndReopens` reads the incomplete label on a mock report.
The callback fixture ends at the model. Raw filesystem preservation and Finder
and Copy Path eligibility have separate obligations.

## Replay

Use the [pinned SpecGraph Python and checkout](../../specgraph-pilot.md#run-from-the-product-checkout)
and a full BuildHunter Git history. Set `SPEC_CATALOG` to the
[SpecLink Host CLI](https://github.com/0al-spec/SpecLink/tree/7ce0e4d24e087d3f2fce7f9616701b56c6643995/Host)
built at the package pin. From the repository root on Apple Silicon, run

```sh
"$sgpy" -B scripts/specgraph_pilot.py --impact 'buildhunter.current.bridge#invalid_utf8'
result="$(mktemp -d)/delivery.xcresult"
xcodebuild test -project macos/BuildHunter.xcodeproj -scheme BuildHunter \
  -destination 'platform=macOS,arch=arm64' -disableAutomaticPackageResolution \
  -only-testing:BuildHunterTests/MigrationParityTests \
  -only-testing:BuildHunterTests/TerminalDeliveryTests -resultBundlePath "$result"
"$sgpy" -B scripts/verify_terminal_delivery.py "$SPEC_CATALOG" "$result"
```

Use local cache overrides where configured. Run the UI assertion on a signed
macOS runner with `-only-testing:BuildHunterUITests/BuildHunterUITests/testWarningsTableCopiesRowsAndReopens`.

The verifier runs `verify-trial` with the native BDD reader and checks the parent
commit, exact file digest, `/acceptance/7` and `[invalid_utf8]`. It compares the
referenced Swift files against the passport anchor. It requires the baseline,
eight selectors and both status arguments for each parameterized case in a passing
BuildHunterTests bundle. Use a fresh result. The result bundle by itself cannot
authenticate a Git revision.

When an owner splits, compare the actual text, BDD steps and test selectors before
updating the address. Bind the replacement owner by revision, node and pointer.
Review changes to the node, criteria, mapping and code revision before regenerating.

```sh
pilot=specs/speclink/terminal
"$SPEC_CATALOG" generate-trial . "$pilot/passport.json" "$pilot/mapping.json" \
  "$pilot/Catalog.json" "$sgpy" "$SPECGRAPH_ROOT"
```

The leaf is `specified` with `gate_state: none`. The passport is a draft.
SpecLink reports `not_evaluated` for admission. SpecPM retains draft authority.
Policy generation requires an independent oracle in a separate experiment.
