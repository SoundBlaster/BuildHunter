# Architecture maps

The current scanner includes opt-in Git storage for both clients. See the Git entry in [progress](../specification-progress.md) for the implementation revision and current map hashes.

- [current.hc](current.hc) / [current.hcs](current.hcs): observed composition at
  implementation baseline `96780d7f9a9a9e5a6a19a53e2eea2f4f4ff1a2aa` plus
  independent PluginPolicy, opt-in PluginScanning and pinned Hunter metadata; profiles `client=cli` and `client=gui`.
- [target.hc](target.hc) / [target.hcs](target.hcs): intended module composition,
  profiles `edition=public` and `edition=store`. Rifle implements pure programs,
  generic catalog validation and identity at revision `693a284`; its Swift SDK
  remains pending. Hunter extraction is partial (scoped metadata); full traversal/sizing remains proposed.
- [Module design](../../docs/modular-architecture.md), [progress](../specification-progress.md),
  [claims and assembly review](../claim-matrix.md), [package](../../specpm.yaml).

One root per map. The current map describes shared runtime once and keeps actual
independent CLI/macOS clients distinct. `ClientPolicy` describes profile differences,
not two falsely identical classifiers. The target map describes four approved
module names; StoreDistribution is the composition role owned by the approved private
`BuildHunterMAS` repository. The repository exists; its build/release pipeline
is pending. Contexts describe selected profiles; the application
does not read these files or infer settings from them.

Composition is not execution order, dataflow, imports or a call graph. Dependencies
and parent lifecycle obligations are explicit in the Markdown/BoundarySpecs.
Current and target trees are deliberately separate: a structural diff between
them would not prove that implementation was refactored. The pure policy and scanner integration are separate opt-in Rust packages;
default CLI/GUI classification now uses PluginPolicy through ClientCatalogScan and
versioned catalog FFI. The strict opt-in PluginScanning path uses descriptor-bound
macOS/Linux traversal/markers/measurement; default clients deliberately preserve the
terminal-entry-file-or-symlink/2 pathname profile without that confinement claim.

Source bindings use real repository paths and symbols, not executable imports.
File existence and HC property validation do not prove semantic correspondence.
Exact source/map/tool identities and frozen map copies are in
`../validation/plugin-diagnostics-review-20261014/source-identity.json` and frozen maps in
`../evidence/plugin-diagnostics-review-20261014/maps/`. Review validation commands/results
are in `../validation/plugin-diagnostics-review-20261014/`. Scanner/CI
fixture receipts remain historical; the diagnostic delivery fix has fresh
source and command identities. The initial scanner
execution receipt under `plugin-scanner-20261014` remains historical; its Linux
fixture was corrected after the first hosted run. Initial recovery records under
`modules-20261013` and adapter/review records under `plugin-adapter-20261014` / `plugin-review-20261014`
remain historical, not current proof. Pure policy and CLI tests do not prove
filesystem integration, GUI behavior, ABI compatibility or performance.

With Hypercode CLI in PATH, from the repository root:

```sh
hypercode parse specs/hypercode/current.hc
hypercode parse specs/hypercode/target.hc
hypercode validate specs/hypercode/current.hc --hcs specs/hypercode/current.hcs --ctx client=cli
hypercode validate specs/hypercode/current.hc --hcs specs/hypercode/current.hcs --ctx client=gui
hypercode validate specs/hypercode/target.hc --hcs specs/hypercode/target.hcs --ctx edition=public
hypercode validate specs/hypercode/target.hc --hcs specs/hypercode/target.hcs --ctx edition=store
specpm validate . --json
```

The `.hcs` contracts validate supported property types/presence and ring capacity
range only. They do not enforce imports, absence of filesystem I/O, policy parity,
runtime ownership or the whole-process memory bound. Those are review/test duties.

Latest partial extraction: current/target maps now bind Hunter metadata at
71f71fc; fresh identities and map copies are under hunter-metadata-20261014.
Prior records above remain historical. Full Hunter scanner extraction is pending.

Parent scope review updates the current Hunter pin to 5c8f3c9. Fresh map/source
identities are in hunter-parent-review-20261014; initial extraction records remain historical.

Portable extraction adds HunterPortable roles at 8295d14 via exact vendored
source. Fresh identities and map copies are under hunter-portable-20261014.
Full recursive scanner extraction remains pending.

Generic scoped work extraction at Hunter 836d764 adds HunterWork roles. Fresh
identities/maps are under hunter-work-20261015. Host filesystem recursion/task bodies
remain local; worker launch return is not the join boundary. Prior records are historical.

Directory task/result planning at Hunter e9b77e4 adds HunterDirectoryTasks roles.
Latest source/map identities: hunter-tasks-20261015. Context interpretation,
guarded backend callbacks, recursive selection and aggregation remain host-owned.

Documentation-only upstream review advances the core snapshot to 612b861.
Latest identities/maps: hunter-task-review-20261015; runtime source and roles
are unchanged. The previous task extraction receipts remain historical.

Host-selected recursive child requests at Hunter 491399c849f9d95beae564caab32dd668be75a2c add
HunterChildTraversal/ChildAdmission/RecursiveRequests roles; current/target
map identities are under hunter-children-20261015. Product selection/aggregation
and full recursive coordinator remain host-owned. Previous receipts are historical.

Serial task/result bookkeeping at Hunter a24a94526f14819d50c928a666e847ca22eb1ae1 adds HunterTaskLedger
with TaskIdentity/ResponseAccounting/DeferredState. Current map/source identities:
hunter-ledger-20261015; host protocol, actual worker lifetime and subtree accounting
remain separate. Prior records are historical.

Subtree totals/readiness at Hunter d04c8fbbf4445e8bf3504f63f120d71fb4cc5a51 add HunterSubtreeProgress
with ByteAggregation/CompletionReadiness/PartialCompletion. Current source/map
identities: hunter-subtrees-20261015. Membership, dependent completion ordering and
actual scan lifetime remain host duties; prior receipts are historical.

Serial result execution at Hunter 3af2a4dd549f473e79364b45f248197ee4ec57ee adds HunterScanExecution
with ResultPump/IdleCheckpoint/StopBoundary. Latest map/source identities and frozen
maps are under hunter-execution-20261015. Root admission, backend effects, product
finalization/status and actual scan lifetime remain host assembly responsibilities.

Native backend/root observation at Hunter 2d94443ae3c0614ff35d4afd98e3f9d0d01e02db adds
HunterFilesystemBackend with NativePathAccess/RootInitialization. Current identities
and frozen maps are under hunter-backend-20261015. Guard/admission/marker/bulk effects
and full engine lifecycle remain host responsibilities.

Directory worker protocol at Hunter a1b30a7967ed40f146bf4540af7fcdda4e3809b4 adds
HunterDirectoryWorker with TaskExecution/ListingFirst/PublicationBoundary. Current
identities and frozen maps are under hunter-worker-20261018. Host retains marker/
prefetch and guarded metadata/bulk/timing policy; full startup remains pending.

Owned listing acquisition at Hunter 29bc8b0f60d0d192fe8e2529216f50ce4c9854c6 adds HunterDirectoryListing with
OrderedCollection/ContextObservation/AcquisitionOutcome. Current source/map
identities and frozen maps are under hunter-listing-20261018. The local marker
observer keeps product semantics and I/O; full engine startup remains pending.

Typed preparation at Hunter 1eb300054c24bbf56a936287fbd586c4fb39079c adds HunterMeasurementBackend with
DirectoryPreparation/PreparedFileEffects/SharedSlotExecution. Host Measurement now
shows NativeMeasurementBackend/BatchPreparation/MetadataFallback separately. Fresh
identities/frozen maps are under hunter-measurement-20261018; full startup is pending.

Scoped startup/join at Hunter 31fd0bad749cdac63bc42f36ffe72bcd81b0c1ad adds HunterScopedSession with
HelperStartup/QueueShutdown/JoinBoundary and product ScanSession admission/launch/
terminal roles. Fresh identities/maps are under hunter-session-20261018; root
admission/guard and full generic engine assembly remain pending.

Root admission now delegates sequencing to Hunter `cc1d8054ea0882e8f954e8bb6b0e6de03cff1495`; the host still owns
cloud policy/guards, scheduling/status and the skip-versus-error control flow.
See [root admission](../../docs/hunter-root-admission.md) and the new
`hunter-admission-20261018` evidence; full engine assembly remains pending.

Guard/backend lifetime and native Darwin policy RAII now live in Hunter `3a3db1e270ff54ba757027df3a55b9d378ee0525`.
Host scope placement, cloud paths/error decoration and product status stay local;
see [guarded backend lifetime](../../docs/hunter-backend-lifetime.md) and `hunter-lifetime-20261018` evidence.
This supersedes earlier pending guard-lifetime ownership notes for the integrated
Rust coordinator/workers; full engine/backend algorithm assembly remains pending.

Guarded queue/single-launch assembly now binds Hunter `9f445cf8468e2f341d8e8e20782854fb391d5979`.
HunterScanAssembly owns queue/count and the consumed launch token; root admission
remains inside the product coordinator. Current identities and structural/runtime
receipts are under `hunter-assembly-20261019`; full recursive engine is pending.

Owned root/task-response coordinator now binds Hunter 10268f69c41890bb23ab4cdc33d25f3aac8e46d1.
HunterTraversalCoordinator owns admission/pump/accounting; ArtifactHandler remains
product interpretation without queue/ledger fields. Fresh identities and seven-profile
validation are under hunter-coordinator-20261019; complete engine remains pending.

Child routing/selected metadata resolution now bind Hunter 2031df50f8324eaaf91856c5dc382d35694b2fd4.
HunterEntryProcessing owns mechanics; ArtifactChildren/ArtifactMeasurements retain
policy and aggregation. Latest source/command identities: hunter-processing-20261019.

Current serial composition now uses Hunter ScanEngine with one ArtifactHandler/ScanHandler.
See hunter-engine-20261019 receipts; prior stage descriptions remain historical.

Engine launch now composes owned ScanChannel, ArtifactHandler factory and pre-join
collection under HunterScanAssembly. Fresh receipts: hunter-engine-launch-20261020.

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

R3 backend injection (2026-10-23) aligns the current upstream source identities
and adds ScanScopedAccess under the existing filesystem boundary. The concrete
Hunter API now supports macOS/Linux descriptor acquisition; default clients and
the plugin selection are unchanged in this layer. Current receipts are under
hunter-scoped-access-20261023; earlier stage descriptions remain historical.

R3 plugin selection (2026-10-23) adds HunterScopedFilesystem as the concrete
upstream acquisition boundary used by the pilot. Shared-root markers, descriptor
listings and prepared sizing are implemented on macOS/Linux; current source and
execution identities are in plugin-scoped-scan-20261023. Older claims of pathname
traversal for the pilot are historical. Default clients, C3/C4, R4/R5, Windows and
live provider acceptance remain separate.

### R4 default client cutover — 2026-10-23

ClientPolicy now selects immutable CLI/GUI plugin profiles. CandidateSelection and
MarkerVocabulary describe the dynamic client path; LegacyPolicyCompatibility keeps
existing numeric Rust/Swift policies visible without presenting them as default.
Settings, report/export identity, typed diagnostics and lossy path action safety are
folded into existing client/bridge boundaries. Current source/tool/run hashes and
Release 200-target results are under `../validation/r4-client-cutover-20261023`;
earlier paragraphs and receipts describe their dated stages, not current defaults.

R5 adapter parity adds DiagnosticAdmission under ScanResources and
SharedTargetOwnership under the scoped PluginScanning boundary. Current identities
and structural checks are in `../validation/r5-plugin-budgets-20261024`. Earlier
measurements retain their exact source snapshots; new structural success does not
resolve the native GUI open stall or establish a process-wide memory ceiling.

### Managed device namespace — 2026-10-25

StartupAdmission and Traversal now include BuildHunter's lexical CoreDevice/DeviceFS
exclusion alongside cloud roots. The current composition is unchanged; product
namespace policy stays outside generic Hunter. The current scan draft adds
managed_locations and updates root admission; target maps and plugin rules remain
unchanged. Fresh source/map identities and focused native CLI/structural checks are
under `../validation/devicefs-exclusion-20261025`. Prior Photos/home/RSS evidence
remains historical and is not execution evidence for the new source.

### Warning actions — 2026-10-25

RustSwiftBridge now copies exact optional warning locations independently of
display text. ReportPresentation owns warning cell/row menus; FolderActions reuses
the scoped Finder handoff. No new composition node, package or target architecture
is implied. Current source/map identities and runtime/structural evidence are in
`../validation/warning-actions-20261025`; historical receipts remain unchanged.

### R7 user templates — 2026-10-25

Current MacApplication now contains TemplateManagement with TemplateRegistry,
TemplateDraft and ScopedTemplateFiles; detailed editor Views are folded into that
boundary. ClientCatalog adds UserTemplateAdmission for bounded external-origin
JSON admission. Current source/map identities and validation are in
`../validation/user-templates-20261025`. Target ownership remains unchanged:
BuildHunter manages user files, Rifle evaluates pure data, Hunter acquires scan
facts. Free user authoring does not imply a Store release or paid catalog.

R7 file-exchange clarification (2026-10-26, Moscow) keeps the same topology.
TemplateDraft/ScopedTemplateFiles now describe explicit import/export and a Save As
registration switch. Current identities/checks: `../validation/template-export-20261026`.
This does not add a Git client, SDK, Store purchase flow or another boundary.

## Rule documentation and profiling — 2026-10-26

Owner asked for author documentation and per-rule metrics. New draft boundary
`buildhunter.rules.profile` covers PluginPolicy.RuleProfiling, client
RuleProfileCollection and RuleProfilePresentation. It composes pinned Rifle
`af35dedf46d8c9978af1e30985f9c157a3f266c2` timed outcomes with host phases/identity,
bounded counters, optional event 8 and JSON export. Ordinary classification and
filesystem/marker policy requirements are unchanged; equivalence tests exercise
outcomes/bytes/status/probes. Hunter and target topology have no change.
Current source/map identities and actual checks: validation/rule-profiling-20261026.
Local XCTest follow-up: `validation/test-approval-20261026` pins fresh test/build
and map identities. Native Select All and a window-scoped test query change
automation only; stable UI-runner development signing is an application assembly
detail. Current/target topology and runtime policy contracts remain unchanged.
The PR #121 Stop fix updates RuleProfileCollection's current HCS binding:
one terminal catalog/profile handoff is folded into bridge/application ownership,
with stopped-report freshness guards. Current/target topology remains unchanged;
fresh identities and checks are in `validation/stopped-rule-metrics-20261026`.
Prior receipts remain historical. New recovered specs stay draft; source, native
UI, local test-host limitations and GitHub CI are reported separately. Timing
scope excludes host I/O and is not a speedup or CPU/RAM attribution claim.

Warning actions and stopped profiling are composed after their integration; current
topology is unchanged. Updated source/map identities and validation scope are in
`../validation/warning-rule-profile-merge-20261028`; prior evidence remains historical.

Post-merge GUI verification (2026-10-27) changes only the real-folder UI-test
setup. Runtime roles, current/target topology and contract bindings are unchanged;
test assembly stays folded into MacApplication. Current identities, Release
observations and explicitly unverified Automation-blocked test repair are in
[main-templates-20261027](../validation/main-templates-20261027/README.md).


Catalog authorization (2026-10-31) folds the thread-safe edition-neutral permission
into TemplateManagement/edition_resources and immutable scan_isolation. The
MacApplication assembly optionally imports the private edition UI only with
BUILDHUNTER_COMMERCE; public builds have no private package dependency. StoreKit
verification and purchase UI belong to the private composition and are outside
this recovered boundary. No extra public topology node or new accepted requirement
is implied. Locked bundles are not read; built-in rules and user files remain
available. Fresh source/map identities and focused checks are in
validation/catalog-access-20261031; previous receipts remain historical.

## Website delivery — draft

[website.hc](website.hc) / [website.hcs](website.hcs) describe the separate
static-site publishing boundary in `.github/workflows/deploy-buildhunter.yml`.
They do not alter the `buildhunter.delivery.ci` gate or the application runtime
maps. See `buildhunter.delivery.website` in `../website-delivery.spec.yaml`.
The workflow has not yet been exercised in production.
