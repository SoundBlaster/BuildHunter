# Scanning a changing filesystem

## Cloud materialization protection (#49)

On macOS the coordinator and every filesystem worker install the public Darwin
thread policy `IOPOL_TYPE_VFS_MATERIALIZE_DATALESS_FILES` with
`IOPOL_MATERIALIZE_DATALESS_FILES_OFF` before probing paths. A thread-local RAII
guard restores the caller's previous value, including cancellation and unwind.
Nested scans restore the enclosing scan's disabled policy. The profile sampler
does not access the filesystem and needs no policy change.

If the policy cannot be read or installed, that thread performs no filesystem
work; the scan reports `Failed` and a warning. Existing lexical exclusions for
`Library/Mobile Documents` and `Library/CloudStorage` remain in place. For denied
access to an object whose metadata has `SF_DATALESS`, the warning explains that
its cloud contents were not downloaded. Other I/O errors retain their meaning.
Never infer an iCloud object solely from an errno or substitute a guessed zero
size for an unreadable directory.

Linux and Windows retain their existing filesystem behavior.

### Automated verification

`cargo test --locked` on macOS checks the policy at every instrumented filesystem
probe, including worker listings and metadata, and in coordinator callbacks.
It also checks normal completion, cancellation, nesting and callback unwind.
The coordinator regression failed with policy `0` before protection was wired.
The existing Rust CI matrix runs these tests on macOS and portable tests on
Linux/Windows; no cloud account is required by CI.

### Manual acceptance still required

On a Mac with iCloud Desktop & Documents and Optimize Mac Storage enabled:

1. Choose an owned test folder with a visibly evicted subdirectory. Record its
   download status before scanning; do not open its contents in Finder.
2. Scan its local parent with the CLI and the sandboxed GUI. Confirm no download
   starts and the scan remains cancellable.
3. Record the returned errno and resulting warning/partial status. A normal local
   folder beside it must still be measured.
4. Recheck download status after the scan. Repeat with the evicted directory as
   the selected root.

Policy unit tests prove thread setup/restoration, not live File Provider behavior
or sandbox acceptance. The exact denial errno has not been observed yet.

## Connected-device namespace exclusion

On macOS, BuildHunter also skips the standard per-user
`Library/Developer/CoreDevice/DeviceFS` namespace. A home-directory scan otherwise
enters the `devicefs` mount exposed by CoreDevice. The observed mount returned
`EINVAL` and `ENODATA` for listings/marker metadata, producing both filesystem and
indeterminate-classification warnings. Those errno values alone do not identify a
cloud object or a device filesystem.

The exclusion uses the same product-owned lexical admission as the cloud roots:
`/Users/<account>/Library/Developer/CoreDevice/DeviceFS` and its
`/System/Volumes/Data/Users` spelling, including descendants. It applies even when
that namespace is unmounted; it is not general mount detection. It does not use
the app's sandboxed `HOME`, resolve links, add a per-directory mount syscall, or
skip a project directory merely named `DeviceFS`. `Shared`, lookalike suffixes
and paths outside the standard user namespace are not matched. Relative selected
paths are made absolute before admission; dot/parent components are normalized.

A selected excluded root is warned before any root metadata, marker or listing
probe. During recursion, admission skips the branch before classification and
child routing. One warning explains that connected-device contents were not
scanned. The report remains `Incomplete`, and affected artifact ancestors remain
partial; BuildHunter does not present the omitted subtree as empty or measured.
The shared core applies this to both catalog CLI/GUI profiles and the legacy scan
entrypoint. The CLI still canonicalizes and validates its selected directory
before invoking the core; the no-probe preflight guarantee is scoped to core
admission, not every client action. Hunter remains generic; Linux/Windows behavior
is unchanged.

Regression tests cover root/descendant admission without probes, recursive
admission, both catalog profiles without marker observations or diagnostics,
namespace boundaries and an ordinary local lookalike containing a build artifact.
Fresh identities and checks are in
[`devicefs-exclusion-20261025`](../specs/validation/devicefs-exclusion-20261025/README.md).
The existing Photos permission test and completed home traversal describe the
previous Release binary; they do not validate this change.

## Changes during traversal (#50)

An observed child that returns `NotFound` during listing/measurement produces a
"Changed during scan" notice and marks its affected artifact ancestry partial.
If traversal otherwise finishes, the terminal status is `CompletedWithChanges`
(C ABI status 4), rather than `Incomplete`. Missing selected roots, permission
errors and other I/O failures still make the scan incomplete; failure/cancellation
take precedence over changed-tree completion. The GUI retains notices and partial
rows. The CLI returns success for changed-tree completion and includes `partial`
in each JSON artifact, or a partial/changed suffix in its text table.

This is a best-effort observation, not an atomic filesystem snapshot: creations
before a directory listing can be included, creations after it wait for a rescan.
A rename observed between listing and measurement is treated like disappearance
of the old name; the new name is not invented or counted again. Undetected
replacements and changes after measurement are not claimed to be detected.
Partial/changed byte sums are estimates, not guaranteed lower bounds.

Deterministic per-scan probe hooks test deletion, directory removal, rename,
creation before/after listing, selected-root disappearance and real error
precedence without sleeps or a racing test thread. These tests define the
contract that any experimental traversal must preserve.

## Batch measurement experiment (#51)

The optional `macos-bulk-metadata` feature accelerates only measured file sizes;
ordinary CLI/GUI builds continue to use the portable implementation. It retains
the worker's portable discovery listing, then reads batch metadata relative to
an owned directory descriptor opened with `O_NOFOLLOW | O_DIRECTORY | O_CLOEXEC`.
There is no persistent cache or watcher. Batch cancellation is checked between
256 KiB calls. Missing entries are re-probed to distinguish disappeared files
from unsupported metadata, using the same changed-tree semantics as above.
All churn tests run with the feature enabled as well as disabled. See
[performance.md](performance.md#opt-in-macos-batch-metadata-experiment-51) for the
paired report-equality and timing harness. Full replacement of directory discovery
and live iCloud/sandbox acceptance remain outside this initial experiment.

## Startup disk aliases on macOS

When scanning `/`, the public directory `/Users` and its backing directory
`/System/Volumes/Data/Users` can lead to the same files. The standard scanner
prefers the public path at known macOS firmlink boundaries if both directory
entries have matching device and inode numbers. It checks these pairs at
child admission before discovery or measurement. A missing or inconclusive
identity keeps the branch eligible. The check applies to the standard filesystem
backend. Direct scans of the Data volume or its subfolders use the selected
root. Unique Data content remains eligible. A live remount can change identity
after the check.
