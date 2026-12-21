//! Host-selected per-scan retention budgets. Weights estimate owned payloads,
//! not allocator overhead, an RSS ceiling, filesystem snapshots or consumer memory.
use std::sync::atomic::{AtomicU8, AtomicU64, Ordering};

#[derive(Clone, Copy, Debug)]
pub struct ScanLimits {
    pub queued_tasks: usize,
    pub queued_weight: usize,
    pub response_capacity: usize,
    pub listing_entries: usize,
    pub listing_errors: usize,
    pub listing_weight: usize,
    pub findings: usize,
    pub findings_weight: usize,
    pub warnings: usize,
    pub warning_weight: usize,
    pub diagnostics: usize,
    pub diagnostic_weight: usize,
    pub profile_samples: usize,
}
impl Default for ScanLimits {
    fn default() -> Self {
        Self {
            queued_tasks: 65_536,
            queued_weight: 32 * 1024 * 1024,
            response_capacity: 16,
            listing_entries: 65_536,
            listing_errors: 4096,
            listing_weight: 8 * 1024 * 1024,
            findings: 100_000,
            findings_weight: 32 * 1024 * 1024,
            warnings: 4096,
            warning_weight: 2 * 1024 * 1024,
            diagnostics: 4096,
            diagnostic_weight: 4 * 1024 * 1024,
            profile_samples: 4096,
        }
    }
}
impl ScanLimits {
    pub(crate) fn validate(self) {
        assert!(
            self.queued_tasks > 0 && self.queued_weight > 0 && self.profile_samples > 0,
            "queue and profile budgets must be positive"
        );
    }
    pub(crate) fn listing(self) -> hunter_fs_core::ListingLimits {
        hunter_fs_core::ListingLimits {
            max_entries: self.listing_entries,
            max_errors: self.listing_errors,
            max_weight: self.listing_weight,
        }
    }
    pub fn json(self) -> serde_json::Value {
        serde_json::json!({"queuedTasks":self.queued_tasks,"queuedWeight":self.queued_weight,
            "responseCapacity":self.response_capacity,"listingEntries":self.listing_entries,
            "listingErrors":self.listing_errors,"listingWeight":self.listing_weight,
            "findings":self.findings,"findingsWeight":self.findings_weight,
            "warnings":self.warnings,"warningWeight":self.warning_weight,
            "diagnostics":self.diagnostics,"diagnosticWeight":self.diagnostic_weight,
            "profileSamples":self.profile_samples})
    }
}

#[repr(u8)]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum ScanLimit {
    QueuedTasks = 1,
    QueuedWeight,
    ListingEntries,
    ListingErrors,
    ListingWeight,
    Findings,
    FindingsWeight,
    Warnings,
    WarningWeight,
    Diagnostics,
    DiagnosticWeight,
    MetadataEntries,
    MetadataWeight,
}
impl ScanLimit {
    pub fn name(self) -> &'static str {
        match self {
            Self::QueuedTasks => "queued task count",
            Self::QueuedWeight => "queued task payload",
            Self::ListingEntries => "directory entry count",
            Self::ListingErrors => "directory error count",
            Self::ListingWeight => "directory listing payload",
            Self::Findings => "finding count",
            Self::FindingsWeight => "finding/progress payload",
            Self::Warnings => "warning count",
            Self::WarningWeight => "warning payload",
            Self::Diagnostics => "diagnostic count",
            Self::DiagnosticWeight => "diagnostic payload",
            Self::MetadataEntries => "batch metadata count",
            Self::MetadataWeight => "batch metadata payload",
        }
    }
    fn from_code(value: u8) -> Option<Self> {
        Some(match value {
            1 => Self::QueuedTasks,
            2 => Self::QueuedWeight,
            3 => Self::ListingEntries,
            4 => Self::ListingErrors,
            5 => Self::ListingWeight,
            6 => Self::Findings,
            7 => Self::FindingsWeight,
            8 => Self::Warnings,
            9 => Self::WarningWeight,
            10 => Self::Diagnostics,
            11 => Self::DiagnosticWeight,
            12 => Self::MetadataEntries,
            13 => Self::MetadataWeight,
            _ => return None,
        })
    }
}

#[derive(Default)]
pub(crate) struct Usage {
    exhausted: AtomicU8,
    pub peak_pending_tasks: AtomicU64,
    pub peak_listing_entries: AtomicU64,
    pub peak_listing_weight: AtomicU64,
    pub dropped_profile_samples: AtomicU64,
}
impl Usage {
    pub fn stop(&self, reason: ScanLimit) {
        let _ =
            self.exhausted
                .compare_exchange(0, reason as u8, Ordering::AcqRel, Ordering::Acquire);
    }
    pub fn limit(&self) -> Option<ScanLimit> {
        ScanLimit::from_code(self.exhausted.load(Ordering::Acquire))
    }
    pub fn json(&self, limits: ScanLimits) -> serde_json::Value {
        serde_json::json!({"limits":limits.json(),"limitReached":self.limit().map(ScanLimit::name),
            "peakPendingTasks":self.peak_pending_tasks.load(Ordering::Relaxed),
            "peakListingEntries":self.peak_listing_entries.load(Ordering::Relaxed),
            "peakListingWeight":self.peak_listing_weight.load(Ordering::Relaxed),
            "droppedProfileSamples":self.dropped_profile_samples.load(Ordering::Relaxed)})
    }
}

/// Serial retention gate. An over-budget payload is rejected before cloning/emitting.
#[derive(Default)]
pub(crate) struct Retention {
    pub count: usize,
    pub weight: usize,
}
impl Retention {
    pub fn admit(
        &mut self,
        weight: usize,
        count_limit: usize,
        weight_limit: usize,
        count_reason: ScanLimit,
        weight_reason: ScanLimit,
    ) -> Result<(), ScanLimit> {
        if self.count >= count_limit {
            return Err(count_reason);
        }
        if weight > weight_limit.saturating_sub(self.weight) {
            return Err(weight_reason);
        }
        self.count += 1;
        self.weight += weight;
        Ok(())
    }
}

/// One per-scan gate shared by default catalog and scoped plugin adapters.
/// Admit before cloning/storing/emitting a diagnostic. A rejection sets the
/// control's first resource limit so the engine stops with explicit Incomplete.
/// The estimate includes owned path/string capacities and inline vector slots,
/// not allocator overhead or a whole-process RSS promise.
#[derive(Default)]
pub struct DiagnosticRetention {
    retained: Retention,
}
impl DiagnosticRetention {
    pub fn admit(
        &mut self,
        path: &std::path::PathBuf,
        classification: &buildhunter_plugin_policy::Classification,
        control: &crate::ScanControl,
    ) -> bool {
        let mut weight = path
            .capacity()
            .saturating_add(std::mem::size_of::<std::path::PathBuf>())
            .saturating_add(std::mem::size_of::<buildhunter_plugin_policy::Classification>())
            .saturating_add(
                classification
                    .matched
                    .capacity()
                    .saturating_add(classification.unknown.capacity())
                    .saturating_mul(std::mem::size_of::<String>()),
            )
            .saturating_add(
                classification
                    .unavailable
                    .capacity()
                    .saturating_mul(std::mem::size_of::<buildhunter_plugin_policy::FactNotice>()),
            );
        for id in classification.matched.iter().chain(&classification.unknown) {
            weight = weight.saturating_add(id.capacity());
        }
        for notice in &classification.unavailable {
            weight = weight
                .saturating_add(notice.package_id.capacity())
                .saturating_add(notice.fact_id.capacity())
                .saturating_add(notice.reason.capacity());
        }
        let limits = control.limits();
        if let Err(reason) = self.retained.admit(
            weight,
            limits.diagnostics,
            limits.diagnostic_weight,
            ScanLimit::Diagnostics,
            ScanLimit::DiagnosticWeight,
        ) {
            control.exhaust(reason);
            return false;
        }
        true
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn rejected_retention_never_consumes_or_overflows_budget() {
        let mut budget = Retention::default();
        assert_eq!(
            budget.admit(4, 2, 5, ScanLimit::Findings, ScanLimit::FindingsWeight),
            Ok(())
        );
        assert_eq!(
            budget.admit(
                usize::MAX,
                2,
                5,
                ScanLimit::Findings,
                ScanLimit::FindingsWeight
            ),
            Err(ScanLimit::FindingsWeight)
        );
        assert_eq!((budget.count, budget.weight), (1, 4));
        assert_eq!(
            budget.admit(1, 2, 5, ScanLimit::Findings, ScanLimit::FindingsWeight),
            Ok(())
        );
        assert_eq!(
            budget.admit(0, 2, 5, ScanLimit::Findings, ScanLimit::FindingsWeight),
            Err(ScanLimit::Findings)
        );
    }
    #[test]
    fn first_limit_reason_is_stable_across_workers() {
        let usage = Usage::default();
        usage.stop(ScanLimit::ListingWeight);
        usage.stop(ScanLimit::QueuedTasks);
        assert_eq!(usage.limit(), Some(ScanLimit::ListingWeight));
    }
}

/// Only the serial discovery coordinator grows this budget. Other threads
/// can read the active limits for diagnostics without probing the host.
#[derive(Default)]
pub(crate) struct FindingGrowth {
    pub enabled: bool,
    step: AtomicU8,
}

impl FindingGrowth {
    pub fn effective(&self, mut base: ScanLimits) -> ScanLimits {
        let step = usize::from(self.step.load(Ordering::Relaxed));
        base.findings += step * 50_000;
        base.findings_weight += step * (16 << 20);
        base
    }

    pub fn admit(
        &self,
        retained: &mut Retention,
        base: ScanLimits,
        weight: usize,
        available: impl Fn() -> Option<u64>,
    ) -> Result<(), ScanLimit> {
        loop {
            let limit = self.effective(base);
            let rejected = retained.admit(
                weight,
                limit.findings,
                limit.findings_weight,
                ScanLimit::Findings,
                ScanLimit::FindingsWeight,
            );
            let step = self.step.load(Ordering::Relaxed);
            if rejected.is_ok()
                || !self.enabled
                || step >= 2
                || available().unwrap_or(0) < (1 + u64::from(step)) << 30
            {
                return rejected;
            }
            self.step.store(step + 1, Ordering::Relaxed);
        }
    }
}

#[cfg(not(target_os = "macos"))]
pub(crate) fn available_memory() -> Option<u64> {
    None
}

#[cfg(target_os = "macos")]
#[allow(deprecated)]
pub(crate) fn available_memory() -> Option<u64> {
    unsafe extern "C" {
        fn mach_port_deallocate(
            task: libc::mach_port_t,
            name: libc::mach_port_t,
        ) -> libc::kern_return_t;
    }
    // Fail closed on unsupported or sandbox-denied probes. Free pages
    // alone are conservative, excluding potentially reclaimable caches.
    unsafe {
        let mut pressure = 0i32;
        let mut len = size_of::<i32>();
        if libc::sysctlbyname(
            c"kern.memorystatus_vm_pressure_level".as_ptr(),
            (&raw mut pressure).cast(),
            &mut len,
            std::ptr::null_mut(),
            0,
        ) != 0
            || len != size_of::<i32>()
            || pressure != 1
        {
            return None;
        }
        let mut stats = std::mem::zeroed::<libc::vm_statistics64>();
        let mut count = libc::HOST_VM_INFO64_COUNT;
        let host = libc::mach_host_self();
        let result = libc::host_statistics64(
            host,
            libc::HOST_VM_INFO64,
            (&raw mut stats).cast(),
            &mut count,
        );
        mach_port_deallocate(libc::mach_task_self(), host);
        if result != 0 || count != libc::HOST_VM_INFO64_COUNT {
            return None;
        }
        let page = u64::try_from(libc::sysconf(libc::_SC_PAGESIZE)).ok()?;
        u64::from(stats.free_count).checked_mul(page)
    }
}

#[test]
fn growth_checks_each_threshold_and_retries_once_per_step() {
    let control = crate::ScanControl::new();
    let base = ScanLimits::default();
    let mut rows = Retention {
        count: 99_000,
        weight: base.findings_weight,
    };
    let growth = &control.growth;
    assert!(growth.admit(&mut rows, base, 1, || None).is_err());
    assert!(growth.admit(&mut rows, base, 1, || Some(1 << 30)).is_ok());
    assert_eq!(rows.count, 99001);
    rows.count = 150_000;
    assert!(growth.admit(&mut rows, base, 1, || Some(1 << 30)).is_err());
    assert!(growth.admit(&mut rows, base, 1, || Some(2 << 30)).is_ok());
    assert_eq!(control.limits().findings_weight, 64 << 20);
    rows.count = 200_000;
    assert!(growth.admit(&mut rows, base, 1, || panic!()).is_err());
    rows.count = 100_000;
    assert!(
        crate::ScanControl::with_limits(base)
            .growth
            .admit(&mut rows, base, 1, || panic!())
            .is_err()
    );
}
