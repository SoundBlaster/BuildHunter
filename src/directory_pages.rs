//! Extra-wide directories keep only classification facts on the first visit.
//! After classification, route a fresh enumeration exactly once, page by page.
use super::{
    ArtifactBranch, ArtifactHandler, CandidateAction, CandidateContext, CandidateFacts,
    CandidateNodeKind, DirectoryVisit, FilesystemBackend, Listing, Probes, ScanControl, ScanEvent,
    ScanLimit, git_storage, observe_legacy_marker,
};
use hunter_fs_core::{BoundedDirectoryListing, DirectoryEvent, EntryType, ListingLimit};
use std::{
    path::{Path, PathBuf},
    sync::atomic::Ordering,
};

type Page = Vec<(PathBuf, EntryType)>;
// Only a worker-to-coordinator flag. Remove before passing context to children.
pub(super) const PAGED: u32 = 1 << 31;

enum Visit {
    Classify { legacy: bool },
    Replay,
}

fn collect(
    path: &Path,
    control: &ScanControl,
    probes: &Probes,
    visit: Visit,
    mut flush: impl FnMut(Page),
) -> BoundedDirectoryListing<u32> {
    let record = |count: usize, weight: usize| {
        control
            .usage
            .peak_listing_entries
            .fetch_max(count as u64, Ordering::Relaxed);
        control
            .usage
            .peak_listing_weight
            .fetch_max(weight as u64, Ordering::Relaxed);
    };
    let mut limits = control.limits.listing();
    let legacy = match visit {
        Visit::Classify { legacy } => legacy,
        Visit::Replay => {
            // Metadata fallback runs on the coordinator. Bound the selected
            // batch between stop checks even when entries have short names.
            limits.max_entries = limits.max_entries.min(512);
            false
        }
    };
    let bounded = hunter_fs_core::collect_directory_event_pages(
        0,
        limits,
        |emit, budget_stop| {
            let mut stop = || control.should_stop() || budget_stop();
            let Some(access) = probes.access else {
                return hunter_fs_core::visit_directory(path, probes.read_dir(path), stop, emit);
            };
            if let Err(error) = probes.record_directory(path) {
                emit(DirectoryEvent::Error {
                    path: path.to_owned(),
                    error,
                });
                return DirectoryVisit::OpenFailed;
            }
            access.visit_directory(path, &mut stop, &mut |event| {
                emit(match event {
                    DirectoryEvent::Error { path, error } => {
                        let error = probes.describe_error(&path, error);
                        DirectoryEvent::Error { path, error }
                    }
                    event => event,
                });
            })
        },
        |child, kind, markers| observe_legacy_marker(child, kind, markers, probes, legacy),
        |page, weight| {
            record(page.len(), weight);
            flush(page);
        },
    );
    record(bounded.listing.children.len(), bounded.retained_weight);
    if let Some(limit) = bounded.limit {
        control.exhaust(match limit {
            ListingLimit::Entries => ScanLimit::ListingEntries,
            ListingLimit::Errors => ScanLimit::ListingErrors,
            ListingLimit::Weight => ScanLimit::ListingWeight,
        });
    }
    bounded
}

pub(super) fn list_directory(
    path: &Path,
    control: &ScanControl,
    probes: &Probes,
    legacy: bool,
) -> Listing {
    let mut summary = 0;
    let bounded = collect(path, control, probes, Visit::Classify { legacy }, |page| {
        summary |= PAGED | git_storage::marker_bits(&page);
    });
    let mut listing = bounded.listing;
    if summary != 0 {
        listing.context |= summary | git_storage::marker_bits(&listing.children);
        listing.children = vec![];
    }
    #[cfg(test)]
    if bounded.visit != DirectoryVisit::OpenFailed
        && let Err(error) = probes.hook(super::ProbePoint::Listed, path)
    {
        listing.errors.push((path.to_owned(), error));
    }
    listing
}

impl<P, E> ArtifactHandler<'_, P, E>
where
    P: FnMut(&Path, &CandidateFacts, CandidateNodeKind, CandidateContext<'_>) -> CandidateAction,
    E: FnMut(&ScanEvent),
{
    pub(super) fn replay_pages(
        &mut self,
        path: &Path,
        branch: &ArtifactBranch,
        mut route: impl FnMut(&mut Self, Page) -> bool,
    ) -> bool {
        let control = self.control;
        let probes = self.probes;
        // Reject a visible replacement link. The portable check is not atomic
        // with read_dir. Scoped callers validate through their
        // own visit_directory handle and must never use the pathname fallback.
        if probes.access.is_none() {
            match probes.symlink_metadata(path) {
                Ok(meta) if meta.is_dir() => {}
                Ok(_) => {
                    self.warn(path, "Directory replaced during scan", &branch.chain);
                    return true;
                }
                Err(error) => {
                    self.io_error(path, error, &branch.chain);
                    return true;
                }
            }
        }
        let mut accepted = true;
        let mut listing = collect(path, control, probes, Visit::Replay, |page| {
            if accepted && !control.should_stop() {
                accepted = route(self, page);
            }
        })
        .listing;
        for (child, error) in listing.errors.drain(..) {
            if control.should_stop() {
                return false;
            }
            self.io_error(&child, error, &branch.chain);
        }
        accepted
            && !control.should_stop()
            && (listing.children.is_empty() || route(self, listing.children))
    }
}
