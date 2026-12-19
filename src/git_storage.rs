//! Opt-in, read-only physical Git inventory. Never resolve a gitdir, commondir,
//! alternates file or remote. All measurement stays in the regular scan engine.
use crate::{
    ArtifactClassificationCode, BHScanEvent, CandidateAction, CandidateContext, CandidateNodeKind,
    Listing, Probes, ScanControl, ScanEvent, ScanOptions, ScanReport, ScanStatus,
};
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

fn repository(path: &Path, listing: &mut Listing, control: &ScanControl) -> Option<&'static str> {
    let (mut head, mut objects, mut refs, mut common) = (false, false, false, false);
    for (i, (child, kind)) in listing.children.iter().enumerate() {
        if i % 256 == 0 && control.should_stop() {
            return None;
        }
        match child.file_name()?.to_str() {
            Some(".git") if kind.is_dir() || kind.is_file() => match checkout(child, kind.is_dir())
            {
                Ok(Some(found)) => return Some(found),
                Ok(None) => {}
                Err(e) => listing.errors.push((child.clone(), e)),
            },
            Some("HEAD") => head = kind.is_file(),
            Some("commondir") => common = kind.is_file(),
            Some("objects") => objects = kind.is_dir(),
            Some("refs") => refs = kind.is_dir(),
            _ => {}
        }
    }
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

pub(super) fn scan(
    root: &Path,
    options: ScanOptions,
    control: &ScanControl,
    mut emit: impl FnMut(&ScanEvent, u64),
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
        false,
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
        crate::status_code(scan(&root, ScanOptions::default(), control, send).status)
    }))
    .unwrap_or_else(|_| {
        send(&ScanEvent::Finished(ScanStatus::Failed), 0);
        3
    })
}
