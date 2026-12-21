//! Coordinator-only snapshots. A row has at most one pending notification,
//! independent of the number of files added to its subtree.
use hunter_fs_core::SubtreeProgress;
use std::time::{Duration, Instant};

#[repr(C)]
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct BHSizeUpdate {
    pub artifact_id: u64,
    pub bytes: u64,
}

pub type SizeCallback = unsafe extern "C" fn(*mut std::ffi::c_void, *const BHSizeUpdate, usize);

/// # Safety
/// The callback and context must remain valid through the synchronous scan.
/// Observers must copy borrowed storage before returning and must not unwind.
pub(super) unsafe fn ffi_sizes<'a>(
    callback: Option<SizeCallback>,
    context: *mut std::ffi::c_void,
) -> Option<ProgressiveSizes<'a>> {
    callback.map(|observer| {
        ProgressiveSizes::new(crate::PROFILE_INTERVAL, move |updates| unsafe {
            observer(context, updates.as_ptr(), updates.len());
        })
    })
}

type Observer<'a> = dyn FnMut(&[BHSizeUpdate]) + 'a;
pub(super) struct ProgressiveSizes<'a> {
    observe: Box<Observer<'a>>,
    interval: Duration,
    next: Instant,
    queued: Vec<bool>,
    dirty: Vec<usize>,
    batch: Vec<BHSizeUpdate>,
}

impl<'a> ProgressiveSizes<'a> {
    const BATCH_LIMIT: usize = 256;
    pub const ROW_WEIGHT: usize = size_of::<usize>() + size_of::<bool>();

    pub fn new(interval: Duration, observe: impl FnMut(&[BHSizeUpdate]) + 'a) -> Self {
        Self {
            observe: Box::new(observe),
            interval,
            // Let the first visible sizes reach the window ahead of the
            // normal refresh tick. Subsequent batches use the full interval.
            next: Instant::now() + interval / 4,
            queued: Vec::new(),
            dirty: Vec::new(),
            batch: Vec::with_capacity(Self::BATCH_LIMIT),
        }
    }

    pub fn changed(&mut self, index: usize) {
        if index >= self.queued.len() {
            self.queued.resize(index + 1, false);
        }
        if !std::mem::replace(&mut self.queued[index], true) {
            self.dirty.push(index);
        }
    }

    pub fn checkpoint(&mut self, progress: &[SubtreeProgress]) {
        if self.dirty.is_empty() || Instant::now() < self.next {
            return;
        }
        for index in self.dirty.drain(..) {
            self.queued[index] = false;
            let row = &progress[index];
            if row.is_completed() {
                continue;
            }
            self.batch.push(BHSizeUpdate {
                artifact_id: index as u64 + 1,
                bytes: row.bytes(),
            });
            if self.batch.len() == Self::BATCH_LIMIT {
                (self.observe)(&self.batch);
                self.batch.clear();
            }
        }
        if !self.batch.is_empty() {
            (self.observe)(&self.batch);
            self.batch.clear();
        }
        self.next = Instant::now() + self.interval;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn batches_are_bounded_absolute_deduplicated_and_never_follow_completion() {
        let mut rows = Vec::new();
        let mut batches = Vec::new();
        {
            let mut sizes =
                ProgressiveSizes::new(Duration::ZERO, |batch| batches.push(batch.to_vec()));
            for index in 0..258 {
                let mut row = SubtreeProgress::default();
                row.add_bytes(7);
                sizes.changed(index);
                row.add_bytes(3);
                sizes.changed(index);
                rows.push(row);
            }
            rows[0].complete(false);
            sizes.checkpoint(&rows);
            rows[1].add_bytes(1);
            sizes.changed(1);
            sizes.checkpoint(&rows);
            sizes.checkpoint(&rows);
        }
        assert_eq!(
            batches.iter().map(Vec::len).collect::<Vec<_>>(),
            [256, 1, 1]
        );
        assert_eq!(
            batches[0][0],
            BHSizeUpdate {
                artifact_id: 2,
                bytes: 10
            }
        );
        assert_eq!(
            batches[2][0],
            BHSizeUpdate {
                artifact_id: 2,
                bytes: 11
            }
        );
        assert!(!rows[1].is_completed());
    }
}
