//! Opt-in, read-only physical Git inventory. Never resolve a gitdir, commondir,
//! alternates file or remote. All measurement stays in the regular scan engine.
#[cfg(test)]
use crate::size_updates::ProgressiveSizes;
use crate::{
    ArtifactClassificationCode, BHScanEvent, CandidateAction, CandidateContext, CandidateNodeKind,
    Listing, Probes, ScanControl, ScanEvent, ScanOptions, ScanReport, ScanStatus,
};
use crate::{
    scan_session::Strategies,
    size_updates::{SizeCallback, ffi_sizes},
};
use hunter_fs_core::{WorkLane, WorkSchedule};
use std::{
    cell::Cell,
    ffi::c_void,
    fs,
    io::{self, Read},
    path::Path,
};

pub(super) const LANGUAGE: u32 = 4;
// Internal classification slots, never accepted as plugin rules.
const FIRST_KIND: u32 = 100;
const KINDS: &[&str] = &[
    "repository",
    "worktree",
    "submodule",
    "linked-checkout",
    "git-directory",
    "bare-repository",
    "gitfile",
    "workspace",
    "objects",
    "loose-objects",
    "pack",
    "pack-file",
    "pack-index",
    "lfs",
    "lfs-objects",
    "reflogs",
    "refs",
    "index",
    "hooks",
    "worktrees",
    "worktree-data",
    "modules",
    "git-data",
];

pub(super) fn kind_name(code: u32) -> Option<&'static str> {
    KINDS.get(code.checked_sub(FIRST_KIND)? as usize).copied()
}

/// Only inspect the gitfile marker. Do not open a FIFO, chase a replaced link,
/// or retain, export or access the path it names.
fn gitfile(path: &Path) -> io::Result<Option<&'static str>> {
    let mut options = fs::OpenOptions::new();
    options.read(true);
    #[cfg(unix)]
    {
        use std::os::unix::fs::OpenOptionsExt;
        options.custom_flags(libc::O_NOFOLLOW | libc::O_NONBLOCK);
    }
    let file = options.open(path)?;
    if !file.metadata()?.is_file() {
        return Ok(None);
    }
    let mut buf = Vec::new();
    file.take(4097).read_to_end(&mut buf)?;
    let Some(pointer) = buf.strip_prefix(b"gitdir: ") else {
        return Ok(None);
    };
    let pointer = pointer.trim_ascii_end();
    if pointer.is_empty()
        || buf.len() > 4096
        || pointer.iter().any(|b| matches!(b, 0 | b'\n' | b'\r'))
    {
        return Ok(None);
    }
    let mut components = pointer.rsplit(|b| *b == b'/');
    let _ = components.next();
    Ok(Some(
        if components.next() == Some(b"worktrees".as_slice()) {
            "worktree"
        } else if pointer.split(|b| *b == b'/').any(|p| p == b"modules") {
            "submodule"
        } else {
            "linked-checkout"
        },
    ))
}

fn checkout(marker: &Path, directory: bool) -> io::Result<Option<&'static str>> {
    if !directory {
        return gitfile(marker);
    }
    // Probe only a .git directory from this listing, never every directory on disk.
    if !fs::symlink_metadata(marker)?.is_dir() {
        return Ok(None);
    }
    for (name, directory) in [("HEAD", false), ("objects", true), ("refs", true)] {
        match fs::symlink_metadata(marker.join(name)) {
            Ok(m) if (directory && m.is_dir()) || (!directory && m.is_file()) => {}
            Ok(_) => return Ok(None),
            Err(e) if e.kind() == io::ErrorKind::NotFound => return Ok(None),
            Err(e) => return Err(e),
        }
    }
    Ok(Some("repository"))
}

// Bits 0 through 4 are reserved for the legacy marker flags. Higher
// bits let wide directories carry these facts without keeping any paths.
const GIT_DIR: u32 = 1 << 8;
const GIT_FILE: u32 = 1 << 9;
const HEAD: u32 = 1 << 10;
const OBJECTS: u32 = 1 << 11;
const REFS: u32 = 1 << 12;
const COMMON: u32 = 1 << 13;
pub(super) const MARKER_MASK: u32 = GIT_DIR | GIT_FILE | HEAD | OBJECTS | REFS | COMMON;

pub(super) fn marker_bits(children: &[(std::path::PathBuf, hunter_fs_core::EntryType)]) -> u32 {
    children.iter().fold(0, |flags, (child, kind)| {
        flags
            | match child.file_name().and_then(|s| s.to_str()) {
                Some(".git") if kind.is_dir() => GIT_DIR,
                Some(".git") if kind.is_file() => GIT_FILE,
                Some("HEAD") if kind.is_file() => HEAD,
                Some("objects") if kind.is_dir() => OBJECTS,
                Some("refs") if kind.is_dir() => REFS,
                Some("commondir") if kind.is_file() => COMMON,
                _ => 0,
            }
    })
}

fn repository(path: &Path, listing: &mut Listing, control: &ScanControl) -> Option<&'static str> {
    let mut flags = listing.context & MARKER_MASK;
    for chunk in listing.children.chunks(256) {
        if control.should_stop() {
            return None;
        }
        flags |= marker_bits(chunk);
    }
    if flags & (GIT_DIR | GIT_FILE) != 0 {
        let marker = path.join(".git");
        match checkout(&marker, flags & GIT_DIR != 0) {
            Ok(Some(found)) => return Some(found),
            Ok(None) => {}
            Err(error) => listing.errors.push((marker, error)),
        }
    }
    let (head, objects, refs, common) = (
        flags & HEAD != 0,
        flags & OBJECTS != 0,
        flags & REFS != 0,
        flags & COMMON != 0,
    );
    if head && objects && refs {
        return Some(if path.ends_with(".git") {
            "git-directory"
        } else {
            "bare-repository"
        });
    }
    (head && common).then_some("worktree-data")
}

fn classify(
    root: &Path,
    path: &Path,
    kind: CandidateNodeKind,
    context: CandidateContext<'_>,
    control: &ScanControl,
) -> Option<&'static str> {
    if !matches!(
        kind,
        CandidateNodeKind::RegularFile | CandidateNodeKind::Directory
    ) {
        return None;
    }
    if let Some(listing) = context.listing
        && let Some(found) = repository(path, listing, control)
    {
        return Some(found);
    }
    let parent = context.parent?;
    // An admitted ancestor can be several levels up. Expand only meaningful
    // boundaries, but still inspect every directory for nested repositories.
    if path.parent()?.strip_prefix(root).ok()? != parent.relative_path
        && !(parent.relative_path == Path::new(".") && path.parent()? == root)
    {
        return None;
    }
    let directory = kind == CandidateNodeKind::Directory;
    let name = path.file_name()?.to_str().unwrap_or_default();
    let category = match parent.kind {
        "repository" | "worktree" | "linked-checkout" | "submodule" => match name {
            ".git" if directory => "git-directory",
            ".git" => "gitfile",
            _ => "workspace",
        },
        "bare-repository" | "git-directory" | "worktree-data" => match name {
            "objects" if directory => "objects",
            "lfs" if directory => "lfs",
            "logs" if directory => "reflogs",
            "refs" if directory => "refs",
            "hooks" if directory => "hooks",
            "worktrees" if directory => "worktrees",
            "modules" if directory => "modules",
            "index" if !directory => "index",
            _ => "git-data",
        },
        "objects" => match name {
            "pack" if directory => "pack",
            _ if directory && name.len() == 2 && name.bytes().all(|b| b.is_ascii_hexdigit()) => {
                "loose-objects"
            }
            _ => "git-data",
        },
        "pack" => match path.extension().and_then(|s| s.to_str()) {
            Some("pack") if !directory => "pack-file",
            Some("idx") if !directory => "pack-index",
            _ => "git-data",
        },
        "worktrees" if directory => "worktree-data",
        "lfs" if directory && name == "objects" => "lfs-objects",
        "lfs" | "lfs-objects" | "reflogs" | "refs" | "modules" => "git-data",
        _ => return None,
    };
    Some(category)
}

// Tasks outside a selected subtree still need discovery. Within one, give
// metadata and packed history early turns without skipping working files.
fn git_lane(task: &crate::ListTask) -> WorkLane {
    if !task.measure {
        WorkLane::Discovery
    } else if task.path.ends_with(".git")
        || task.path.ends_with("objects")
        || task.path.ends_with("objects/pack")
    {
        WorkLane::Priority
    } else {
        WorkLane::Detail
    }
}

pub(super) fn scan(
    root: &Path,
    options: ScanOptions,
    control: &ScanControl,
    emit: impl FnMut(&ScanEvent, u64),
) -> ScanReport {
    scan_with(
        root,
        options,
        control,
        emit,
        Strategies {
            schedule: WorkSchedule::Hybrid(git_lane),
            sizes: None,
            legacy_policy: false,
        },
    )
}

fn scan_with(
    root: &Path,
    options: ScanOptions,
    control: &ScanControl,
    mut emit: impl FnMut(&ScanEvent, u64),
    strategies: Strategies<'_>,
) -> ScanReport {
    let parent = Cell::new(0);
    crate::scan_session::run_detailed(
        root,
        options,
        control,
        |path, _, kind, context| {
            parent.set(context.parent.map_or(0, |a| a.id));
            let Some(name) = classify(root, path, kind, context, control) else {
                return CandidateAction::Traverse;
            };
            let slot = KINDS
                .iter()
                .position(|s| *s == name)
                .expect("registered Git storage kind");
            CandidateAction::Classify(ArtifactClassificationCode {
                language: LANGUAGE,
                kind: FIRST_KIND + slot as u32,
            })
        },
        |event| {
            emit(
                event,
                if matches!(event, ScanEvent::ArtifactDiscovered(_)) {
                    parent.get()
                } else {
                    0
                },
            )
        },
        &Probes::default(),
        strategies,
    )
}

type GitCallback = unsafe extern "C" fn(*mut c_void, *const BHScanEvent, u64);

/// # Safety
/// The caller retains control, root and callback context for the synchronous
/// call. All event data is borrowed and must be copied before returning.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn bh_scan_git_v1(
    control: *mut ScanControl,
    root: *const u8,
    len: usize,
    callback: Option<GitCallback>,
    context: *mut c_void,
) -> i32 {
    unsafe { bh_scan_git_v2(control, root, len, 0, callback, None, context) }
}

/// # Safety
/// Same lifetime as v1. Copy size batches synchronously before returning.
/// A null size observer requests final values only.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn bh_scan_git_v2(
    control: *mut ScanControl,
    root: *const u8,
    len: usize,
    traversal: u32,
    callback: Option<GitCallback>,
    size_callback: Option<SizeCallback>,
    context: *mut c_void,
) -> i32 {
    let schedule = match traversal {
        0 => WorkSchedule::DepthFirst,
        1 => WorkSchedule::Hybrid(git_lane),
        _ => return 3,
    };
    let (Some(control), Some(callback)) = (unsafe { control.as_ref() }, callback) else {
        return 3;
    };
    if root.is_null() || len == 0 {
        return 3;
    }
    let root = crate::path_from_bytes(unsafe { std::slice::from_raw_parts(root, len) });
    let send = |event: &ScanEvent, parent| {
        crate::with_ffi_event(event, |base| {
            if let ScanEvent::ArtifactDiscovered(row) = event {
                let git = BHScanEvent {
                    message: row.kind.as_ptr(),
                    message_len: row.kind.len(),
                    ..*base
                };
                unsafe { callback(context, &git, parent) };
            } else {
                unsafe { callback(context, base, 0) };
            }
        })
    };
    std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
        let sizes = unsafe { ffi_sizes(size_callback, context) };
        crate::status_code(
            scan_with(
                &root,
                ScanOptions::default(),
                control,
                send,
                Strategies {
                    schedule,
                    sizes,
                    legacy_policy: false,
                },
            )
            .status,
        )
    }))
    .unwrap_or_else(|_| {
        send(&ScanEvent::Finished(ScanStatus::Failed), 0);
        3
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{collections::BTreeMap, time::Duration};

    fn repository() -> crate::tests::TempTree {
        let tree = crate::tests::TempTree::new();
        let git = tree.0.join("Repo/.git");
        fs::create_dir_all(git.join("objects/pack")).unwrap();
        fs::create_dir_all(git.join("refs")).unwrap();
        fs::write(git.join("HEAD"), b"ref: refs/heads/main\n").unwrap();
        fs::write(git.join("objects/pack/test.pack"), [1; 8192]).unwrap();
        tree
    }

    #[test]
    fn markers_across_pages_preserve_repositories_and_packed_objects() {
        let tree = repository();
        let mut reference = None;
        for listing_entries in [65536, 1] {
            let control = ScanControl::with_limits(crate::ScanLimits {
                listing_entries,
                ..Default::default()
            });
            let report = scan(&tree.0, ScanOptions::default(), &control, |_, _| {});
            assert_eq!(report.status, ScanStatus::Completed);
            let rows = report
                .artifacts
                .iter()
                .map(|a| (a.relative_path.clone(), a.kind, a.bytes))
                .collect::<std::collections::BTreeSet<_>>();
            assert!(rows.iter().any(|(_, k, _)| *k == "repository"));
            assert!(rows.iter().any(|(_, k, _)| *k == "pack-file"));
            assert_eq!(reference.get_or_insert_with(|| rows.clone()), &rows);
        }
    }

    #[test]
    fn strategies_preserve_final_inventory_and_work_without_profiling() {
        let tree = repository();
        let mut baseline = None;
        for hybrid in [false, true] {
            for progressive in [false, true] {
                let mut snapshots = Vec::new();
                let sizes = progressive.then(|| {
                    ProgressiveSizes::new(Duration::ZERO, |rows| {
                        snapshots.extend_from_slice(rows);
                    })
                });
                let schedule = if hybrid {
                    WorkSchedule::Hybrid(git_lane)
                } else {
                    WorkSchedule::DepthFirst
                };
                let report = scan_with(
                    &tree.0,
                    ScanOptions::default(),
                    &ScanControl::new(),
                    |_, _| {},
                    Strategies {
                        schedule,
                        sizes,
                        legacy_policy: false,
                    },
                );
                assert_eq!(report.status, ScanStatus::Completed);
                let root = report
                    .artifacts
                    .iter()
                    .find(|a| a.kind == "repository")
                    .unwrap();
                let values: Vec<_> = snapshots
                    .iter()
                    .filter(|s| s.artifact_id == root.id)
                    .map(|s| s.bytes)
                    .collect();
                assert_eq!(!values.is_empty(), progressive);
                assert!(values.windows(2).all(|w| w[0] < w[1]));
                assert!(values.iter().all(|&v| v > 0 && v <= root.bytes));
                let inventory: BTreeMap<_, _> = report
                    .artifacts
                    .into_iter()
                    .map(|a| (a.relative_path, (a.kind, a.nested, a.bytes, a.partial)))
                    .collect();
                assert_eq!(
                    baseline.get_or_insert_with(|| inventory.clone()),
                    &inventory
                );
            }
        }
    }

    #[test]
    fn cancelling_from_progress_keeps_a_partial_prefix() {
        let tree = repository();
        let control = ScanControl::new();
        let sizes = Some(ProgressiveSizes::new(Duration::ZERO, |_| control.cancel()));
        let report = scan_with(
            &tree.0,
            ScanOptions::default(),
            &control,
            |_, _| {},
            Strategies {
                schedule: WorkSchedule::Hybrid(git_lane),
                sizes,
                legacy_policy: false,
            },
        );
        assert_eq!(report.status, ScanStatus::Cancelled);
        assert!(
            report
                .artifacts
                .iter()
                .any(|a| a.kind == "repository" && a.partial && a.bytes > 0)
        );
    }
}
