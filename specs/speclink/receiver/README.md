# Terminal receiver trial

[BuildHunter passport](passport.json) · [BH-SPEC-0182](../../nodes/BH-SPEC-0182.yaml) · [Executable matrix](../../../macos/Tests/BuildHunterTests/TerminalReceiverTests.swift)

The draft `fp.buildhunter.terminal.receiver` selects `terminal-write` /
`active-report-write` for a single write to an active report.
This local observed-use trial narrows the active generation obligation
(`/acceptance/2`) and exercises the bridge warning in the first two criteria.
Its five Swift anchors resolve at `549ae268122b477996a28aec2c94d4efc0780113`.
The test bundle pins the public SpecLink runtime at `30e5ee8065783e6fe09bc61050af2997061e7f9e`.
The application has Debug hooks only. The recorder, IDs and fault injection live in tests.

## What crosses the queue

Before finishing either bridge, the test assigns one address per actual
(window ID, report ID, generation), generates a dispatch per job and records
two plans and their SHA-256 digests. The report ID scopes the producer's
operation. The artifact digest covers the test bundle executable. Retain
the app executable and Debug library separately for local build inspection.

The real terminal carries the runtime message on send. A consumer reads its
stamp before the generation filter and retains that read through terminal
reconstruction. The reducer obtains a receiver from its own model before
the guard. A refusal comes from the rejected branch. A write follows the
phase and row updates. The stream fallback can set an incomplete phase
without a reduction. No phase can recover a missing link.

## Expected controls

Each case uses two windows with equal generation numbers and distinct reports.
A and B finish with Rust statuses 0 and 4. The projections for failed,
completed, completed with changes and stopped are 1, 2, 3 and 4.

| Cases | Observation to check |
| --- | --- |
| `normal`, `lossy` | Both receive 1. A buffered then B waiting yields B→A writes. Two gated queues yield A→B writes. |
| `clean` | A preserves 2 and B preserves 3. |
| `before`, `visible` | The sent input changes to 2 or 3 after decision 1. The warning can hide the first change. |
| `mask` | Read 1 and enter with 2. The report still ends incomplete. |
| `keys`, `cross` | Swap the dispatches or route to the other channel. The expected addresses stay fixed. |
| `decline`, `discard`, `stale` | Rejection at send, removal from storage, or filter following a real read. Each violates the positive one-write expectation. |
| `direct` | A stale direct stop reaches the guard with no send. The side observation precedes the new report's linked write. Only the latter has a delivery plan. |
| `lost`, `unbound` | Remove the deferred read at reconstruction or omit the envelope at binding. |
| `drop`, `off` | Drop output observations or disable recording. Both models still reduce once. |

## Private replay

Run the Debug unit suite on macOS with the repository's normal build paths.
Keep result bundles, reports and attachments private. For a second execution
use `test-without-building` with a fresh result path and the same binaries.
Export attachments from each bundle with `xcrun xcresulttool export attachments`.
Use its manifest to locate the original bytes. Xcode can move the extension
after a generated suffix. The plan digest is the prefixed string recorded
before producing any terminals. Use the passport from this checkout and verify
its bytes against the test bundle resource and its digest in both plans.

```sh
feature-passport validate specs/speclink/receiver/passport.json
feature-passport resolve-sources specs/speclink/receiver/passport.json --repository "buildhunter=$PWD"
spec-index --report-delivery specs/speclink/receiver/passport.json "$plan" "$(cat "$pin")" "$journal"
```

Use the public Host at the pinned SpecLink #49 merge commit for the last command. Run it twice per
pair with the same unmodified JSONEncoder DeliveryJournal bytes and each
operation's own pinned plan. Events for the peer can remain unlinked in a
single-operation review. A missing observation gives no proof of non-delivery.
The local plans, hooks and executable hashes are provider-supplied. They do
not authenticate the issuer, attest the build, establish admission, cover
rendering or check Finder actions. A source edit requires a new anchor review
and fresh runs.

The [earlier synchronous trial](../terminal/README.md) belongs to
`5dcee2c7a5783c594e9302920dbb8d58a58b3555`. Replay it on that snapshot. Its byte-level Swift
checks intentionally reject the changed bridge, model and test bindings here.
