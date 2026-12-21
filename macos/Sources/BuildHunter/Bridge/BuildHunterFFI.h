#ifndef BUILD_HUNTER_FFI_H
#define BUILD_HUNTER_FFI_H

#include <stddef.h>
#include <stdint.h>

/* Runs the shared CLI after the host has acquired its security scope. */
void bh_cli_run(void);
/* Validates CLI arguments; errors exit with the ordinary CLI status. */
uint8_t bh_cli_needs_folder_access(void);

typedef struct BHCandidateFacts {
    const uint8_t *node_name;
    size_t node_name_len;
    uint8_t is_directory;
    uint8_t is_symbolic_link;
    uint8_t has_artifact_ancestor;
    uint32_t own_marker_files;
    uint32_t parent_marker_files;
} BHCandidateFacts;

typedef struct BHCandidateDecision {
    uint32_t action;
    uint32_t language;
    uint32_t kind;
} BHCandidateDecision;

enum { BH_POLICY_TABLE_VERSION = 1, BH_POLICY_TABLE_CELL_COUNT = 4609 };

/* Cumulative counters; bytes are artifact metadata sizes, not disk reads. */
typedef struct BHScanProfileSample {
    uint64_t elapsed_us;
    uint64_t entries;
    uint64_t directories;
    uint64_t measured_bytes;
    uint64_t artifacts;
    uint64_t warnings;
    uint64_t pending_tasks;
    /* Process CPU deltas since scan start, in nanoseconds; RSS is current bytes.
     * resource_flags: bit 0 CPU available, bit 1 RSS available. Rebuild with Rust. */
    uint64_t cpu_user_ns;
    uint64_t cpu_system_ns;
    uint64_t resident_bytes;
    uint64_t resource_flags;
} BHScanProfileSample;

typedef struct BHScanEvent {
    uint32_t event_type;
    uint64_t artifact_id;
    const uint8_t *path;
    size_t path_len;
    uint32_t language;
    uint32_t kind;
    uint64_t bytes;
    uint8_t partial;
    uint32_t status;
    const uint8_t *message;
    size_t message_len;
    const BHScanProfileSample *profile;
} BHScanEvent;

typedef int32_t (*BHPolicyCallback)(void *context, const BHCandidateFacts *facts,
                                    BHCandidateDecision *decision);
typedef void (*BHEventCallback)(void *context, const BHScanEvent *event);

/* The policy callback writes action 0 (traverse), 1 (prune), or 2 (classify).
 * Returning 0 or an unknown action fails the scan and stops traversal. Any
 * artifact still being measured gets a partial completion before the terminal event.
 * Event types: 1 discovered, 2 measured, 3 warning, 4 finished, 5 profile (profile pointer set).
 * Terminal status / bh_scan result: 0 complete, 1 cancelled, 2 incomplete, 3 failed,
 * 4 completed with filesystem changes (affected measurements remain partial).
 * Callbacks run serially on the calling thread; all payload pointers are borrowed
 * until the callback returns. Keep the callback context alive until bh_scan returns.
 * bh_scan reads the file system on internal worker threads, joined before it returns;
 * event order between unrelated subtrees and artifact IDs may differ between runs.
 */
/* Canonical extensible filter catalog. Returned UTF-8 JSON is NUL-terminated,
 * immutable and valid for the lifetime of the process; callers must not free it. */
const char *bh_search_filter_catalog_json(void);

/* Catalog ABI 1: profile 1 buildhunter.cli/1, profile 2 buildhunter.gui/1.
 * Optional event 8 carries buildhunter.rule-profile/1 JSON before Finished only
 * when bh_scan_control_set_rule_profiling is enabled before the scan. Metadata is
 * borrowed through callback return; its bounded payload is at most 16 MiB.
 * exclusions is a UTF-8 JSON array of stable target IDs (null/0 means []).
 * Creation copies data, validates all bundled plugins and applies exclusions.
 * The immutable snapshot retains unknown valid IDs. Malformed input returns null.
 * JSON describes format, profile, digest, all target descriptors and exclusions.
 * Metadata pointers are borrowed until destruction. Keep the handle alive across
 * every scan/reader; destroy exactly once after they have finished. */
uint32_t bh_catalog_abi_version(void);
void *bh_catalog_create(uint32_t profile, const uint8_t *exclusions, size_t len);
typedef struct { const uint8_t *bytes; size_t len; } BHPluginDocument;
typedef void (*BHCatalogErrorCallback)(void *context, const uint8_t *json, size_t len);
// Synchronous borrowed buffers; a callback diagnostic is copied before return.
void *bh_catalog_create_with_templates_v1(uint32_t profile, const uint8_t *exclusions, size_t exclusions_len,
    const BHPluginDocument *documents, size_t count, BHCatalogErrorCallback error_callback, void *context);
const char *bh_template_example_json(void);
const char *bh_catalog_json(const void *catalog);
void bh_catalog_destroy(void *catalog);

/* Catalog event ABI 1: all payloads are borrowed only until callback return.
 * Type 6 (before scan events): metadata is the frozen catalog JSON.
 * Type 1: target_id identifies a descriptor in that snapshot.
 * Type 9: an unmeasured possible symlink match; target_id and path identify
 * the link itself, and no completion event follows.
 * Type 7: metadata is a typed classification diagnostic; base path/message are
 * displayable warning data. Other base types/statuses retain their old meaning. */
typedef struct BHCatalogScanEvent {
    uint32_t version;
    BHScanEvent base;
    const uint8_t *target_id;
    size_t target_id_len;
    const uint8_t *metadata;
    size_t metadata_len;
} BHCatalogScanEvent;
typedef void (*BHCatalogEventCallback)(void *context, const BHCatalogScanEvent *event);
int32_t bh_scan_catalog_v1(void *control, const void *catalog, const uint8_t *root,
                           size_t root_len, uint8_t apparent_size,
                           uint8_t include_environments,
                           BHCatalogEventCallback callback, void *context);

/* Git inventory uses the regular event lifetime and status contract. Discovery
 * carries the UTF-8 Git storage kind in message and the enclosing finding's ID
 * (zero at top level) in parent_id. Measured sizes include descendants. */
typedef void (*BHGitEventCallback)(void *context, const BHScanEvent *event, uint64_t parent_id);
int32_t bh_scan_git_v1(void *control, const uint8_t *root, size_t root_len,
                       BHGitEventCallback callback, void *context);

/* v2 uses the same synchronous events as v1. Pass NULL for final sizes only.
 * Each borrowed batch contains up to 256 absolute inclusive totals for rows
 * still being measured. A completion supersedes all progress for that row. */
enum { BH_GIT_DEPTH_FIRST = 0, BH_GIT_HYBRID = 1 };
typedef struct BHSizeUpdate {
    uint64_t artifact_id;
    uint64_t bytes;
} BHSizeUpdate;
typedef void (*BHSizeCallback)(void *context, const BHSizeUpdate *updates, size_t count);
/* Same events as catalog v1. Optional absolute sizes are valid only during
 * the callback and precede the matching completion. */
int32_t bh_scan_catalog_v2(void *control, const void *catalog, const uint8_t *root,
                           size_t root_len, uint8_t apparent_size,
                           uint8_t include_environments, BHCatalogEventCallback callback,
                           BHSizeCallback sizes, void *context);
int32_t bh_scan_git_v2(void *control, const uint8_t *root, size_t root_len,
                       uint32_t traversal, BHGitEventCallback callback,
                       BHSizeCallback sizes, void *context);

void *bh_scan_control_create(void);
/* Cancellation is thread-safe. Destroy the control only after bh_scan returns;
 * serialize destruction with cancellation so no caller uses a destroyed handle.
 */
/* Opt-in before starting a scan. Emits cumulative snapshots every ~100 ms,
 * plus initial and terminal snapshots. Default disabled. */
void bh_scan_control_set_profiling(void *control, uint8_t enabled);
void bh_scan_control_set_rule_profiling(void *control, uint8_t enabled);
void bh_scan_control_cancel(void *control);
void bh_scan_control_destroy(void *control);
int32_t bh_scan(void *control, const uint8_t *root, size_t root_len,
                uint8_t apparent_size, BHPolicyCallback policy_callback,
                BHEventCallback event_callback, void *context);

/* Version 1 has 18 ordered UTF-8 name classes x 256 fact flags, plus the
 * final invalid-UTF-8 cell. Cell facts borrow process-lifetime name bytes.
 * Returns 0 for an out-of-range index or null facts pointer. */
uint32_t bh_policy_table_version(void);
size_t bh_policy_table_cell_count(void);
int32_t bh_policy_table_cell_facts(size_t index, BHCandidateFacts *facts);

/* The decisions array must contain exactly bh_policy_table_cell_count()
 * readable entries. Actions are 0 (traverse), 1 (prune), or 2 (classify).
 * Invalid arguments return status 3 before traversal or callbacks. Entries are
 * copied before scanning; event payloads retain the usual callback lifetime. */
int32_t bh_scan_with_policy_table(void *control, const uint8_t *root,
                                  size_t root_len, uint8_t apparent_size,
                                  uint32_t table_version,
                                  const BHCandidateDecision *decisions,
                                  size_t decision_count,
                                  BHEventCallback event_callback, void *context);

#endif
