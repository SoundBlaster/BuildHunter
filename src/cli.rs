#[path = "profile_report.rs"]
mod profile_report;
use crate::{
    ScanControl, ScanOptions,
    catalog::{CatalogSnapshot, ClientProfile, presentation_kind},
    client_scan::{CatalogScanEvent, scan_client},
};
#[cfg(test)]
use crate::{rust_cli_policy, scan_with_policy};
#[cfg(test)]
use std::env;
use std::{collections::BTreeSet, ffi::OsString, fs, path::PathBuf, process, time::Instant};

fn human(bytes: u64) -> String {
    let mut size = bytes as f64;
    let mut unit = "B";
    for next in ["KiB", "MiB", "GiB", "TiB", "PiB"] {
        if size < 1024.0 {
            break;
        }
        size /= 1024.0;
        unit = next;
    }
    format!("{size:.2} {unit}")
}

fn quoted(value: &str) -> String {
    let mut out = String::from("\"");
    for c in value.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            c if c < ' ' => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

fn parse_exclusion(
    value: &str,
    excluded: &mut BTreeSet<String>,
    catalog: &CatalogSnapshot,
) -> Result<(), String> {
    if value.is_empty() {
        return Err("--exclude requires a non-empty filter ID or language alias".into());
    }
    for id in value.split(',') {
        if id.is_empty() {
            return Err("--exclude contains an empty filter ID".into());
        }
        if catalog.target(id).is_some() {
            excluded.insert(id.to_owned());
            continue;
        }
        let aliases = catalog
            .catalog()
            .targets()
            .iter()
            .filter(|target| target.ecosystem == id)
            .map(|target| target.id.clone())
            .collect::<Vec<_>>();
        if aliases.is_empty() {
            return Err(format!("Unknown exclusion filter: {id}"));
        }
        excluded.extend(aliases);
    }
    Ok(())
}

fn print_filter_catalog(json: bool, catalog: &CatalogSnapshot) {
    // Retain legacy descriptor hints for older callers, but catalog identity,
    // membership, titles and selection all come from the validated plugins.
    let hints: Vec<serde_json::Value> =
        serde_json::from_str(crate::search_filter_catalog_json()).unwrap_or_default();
    let mut descriptors = Vec::new();
    let mut targets = catalog.catalog().targets().iter().collect::<Vec<_>>();
    targets.sort_by(|a, b| {
        hints
            .iter()
            .position(|hint| hint["id"] == a.id)
            .unwrap_or(usize::MAX)
            .cmp(
                &hints
                    .iter()
                    .position(|hint| hint["id"] == b.id)
                    .unwrap_or(usize::MAX),
            )
            .then(a.id.cmp(&b.id))
    });
    for target in targets {
        let group = match target.ecosystem.as_str() {
            "swift" => "Swift",
            "rust" => "Rust",
            "python" => "Python",
            other => other,
        };
        if !json {
            println!("{}\t{}\t{}", target.id, group, target.title);
            continue;
        }
        let mut descriptor = hints
            .iter()
            .find(|hint| hint["id"] == target.id)
            .cloned()
            .unwrap_or_else(
                || serde_json::json!({"nodeNames":[],"suffixes":[],"requiresVenvMarker":false}),
            );
        descriptor["id"] = serde_json::json!(target.id);
        descriptor["title"] = serde_json::json!(target.title);
        descriptor["group"] = serde_json::json!(group);
        descriptor["ecosystem"] = serde_json::json!(target.ecosystem);
        descriptor["catalogDigest"] =
            serde_json::json!(catalog.catalog().catalog_digest().to_string());
        descriptors.push(descriptor);
    }
    if json {
        println!("{}", serde_json::Value::Array(descriptors));
    }
}

struct OutputRow<'a> {
    relative_path: &'a std::path::Path,
    language: &'a str,
    kind: &'a str,
    target_id: Option<&'a str>,
    bytes: Option<u64>,
    nested: bool,
    partial: bool,
    is_symlink: bool,
}

/// Run the CLI in a dedicated process. Invalid arguments and scan failures
/// terminate that process with the CLI's usual exit status.
pub fn run(arguments: impl Iterator<Item = OsString>) {
    run_mode(arguments, false, false);
}

/// Run from the sandboxed application executable, whose launcher resets cwd.
pub fn run_sandboxed(arguments: impl Iterator<Item = OsString>) {
    run_mode(arguments, false, true);
}

/// Validate arguments without scanning. Invalid arguments terminate the CLI
/// process exactly as they do in `run`; help and filter listing need no scope.
pub fn needs_folder_access(arguments: impl Iterator<Item = OsString>) -> bool {
    run_mode(arguments, true, true)
}

fn run_mode(arguments: impl Iterator<Item = OsString>, preflight: bool, sandboxed: bool) -> bool {
    let available = CatalogSnapshot::basic(ClientProfile::CliV1, &[]).unwrap_or_else(|error| {
        eprintln!("Invalid bundled catalog: {error}");
        process::exit(1);
    });
    let mut language = "all".to_owned();
    let mut environments = false;
    let mut git = false;
    let mut apparent = false;
    let mut json = false;
    let mut list_filters = false;
    let mut exclusions = BTreeSet::new();
    let mut root = None;
    let mut profile_path = None;
    let mut rule_profile_path = None;
    let mut args = arguments;
    while let Some(arg) = args.next() {
        match arg.to_str() {
            Some("--help" | "-h") => {
                if preflight {
                    return false;
                }
                let paths = if sandboxed {
                    "Use absolute paths for PATH and profile files; use \"$PWD\" for the current directory."
                } else {
                    "Default PATH: current directory."
                };
                println!(
                    "build-hunter [PATH] [--git] [--language all|swift|rust|python] [--exclude ID[,ID...]] [--list-filters] [--json] [--apparent] [--include-envs] [--profile FILE] [--profile-rules FILE]\n\nRead-only recursive scan. {paths}\nSizes: allocated bytes on Unix; apparent bytes on other platforms.\nSymlinks, .git and virtual environments are skipped by default.\n--git inventories repositories, working trees and Git storage instead of build artifacts.\nGit sizes include descendants. Git pointers and symlinks are never followed.\nNested artifacts are listed but counted once in total.\n--profile FILE saves throughput counters and rates as JSON; FILE must not exist.\n--profile-rules FILE saves opt-in per-rule counters and wall timings as JSON; FILE must not exist.\nMeasured bytes/s describes metadata sizing, not disk reads.\nExclusions select recognized roots; nested artifacts remain discoverable.\nHard links are counted per pathname; sizes are not guaranteed reclaimable space.\nRust custom target directories and global caches are not auto-discovered."
                );
                return false;
            }
            Some("--list-filters") => list_filters = true,
            Some("--exclude") => {
                let value = args.next().and_then(|value| value.into_string().ok());
                let Some(value) = value else {
                    eprintln!("--exclude requires a non-empty filter ID or language alias");
                    process::exit(2);
                };
                if value.starts_with('-') {
                    eprintln!("--exclude requires a non-empty filter ID or language alias");
                    process::exit(2);
                }
                if let Err(error) = parse_exclusion(&value, &mut exclusions, &available) {
                    eprintln!("{error}");
                    process::exit(2);
                }
            }
            Some(value) if value.starts_with("--exclude=") => {
                let value = &value["--exclude=".len()..];
                if let Err(error) = parse_exclusion(value, &mut exclusions, &available) {
                    eprintln!("{error}");
                    process::exit(2);
                }
            }
            Some("--language") => {
                language = args
                    .next()
                    .and_then(|v| v.into_string().ok())
                    .unwrap_or_default();
            }
            Some("--profile") => {
                let Some(path) = args
                    .next()
                    .filter(|value| !value.to_string_lossy().starts_with('-') && !value.is_empty())
                else {
                    eprintln!("--profile requires an output file path");
                    process::exit(2);
                };
                profile_path = Some(PathBuf::from(path));
            }
            Some("--profile-rules") => {
                let Some(path) = args
                    .next()
                    .filter(|value| !value.is_empty() && !value.to_string_lossy().starts_with('-'))
                else {
                    eprintln!("--profile-rules requires an output file path");
                    process::exit(2);
                };
                rule_profile_path = Some(PathBuf::from(path));
            }
            Some("--json") => json = true,
            Some("--apparent") => apparent = true,
            Some("--include-envs") => environments = true,
            Some("--git") => git = true,
            _ if arg.to_string_lossy().starts_with('-') || root.is_some() => {
                eprintln!("Unexpected argument: {}", arg.to_string_lossy());
                process::exit(2);
            }
            _ => root = Some(PathBuf::from(arg)),
        }
    }
    if git
        && (language != "all"
            || !exclusions.is_empty()
            || environments
            || list_filters
            || rule_profile_path.is_some())
    {
        eprintln!("--git is a separate scan. Use it with PATH, --json, --apparent or --profile.");
        process::exit(2);
    }
    if language != "all"
        && !available
            .catalog()
            .targets()
            .iter()
            .any(|target| target.ecosystem == language)
    {
        eprintln!(
            "Invalid --language; use all or a catalog ecosystem: {}",
            available
                .catalog()
                .targets()
                .iter()
                .map(|target| target.ecosystem.as_str())
                .collect::<BTreeSet<_>>()
                .into_iter()
                .collect::<Vec<_>>()
                .join(", ")
        );
        process::exit(2);
    }
    if list_filters {
        if !preflight {
            print_filter_catalog(json, &available);
        }
        return false;
    }
    if preflight {
        return true;
    }
    // Root canonicalization and profile preflight can encounter evicted objects
    // before the scanner installs its own per-thread protection.
    let _materialization_guard = match crate::NonMaterializingIoGuard::enter() {
        Ok(guard) => guard,
        Err(error) => {
            eprintln!("Could not disable cloud downloads: {error}");
            process::exit(1);
        }
    };
    let root = match fs::canonicalize(root.unwrap_or_else(|| PathBuf::from("."))) {
        Ok(path) if path.is_dir() => path,
        _ => {
            eprintln!("PATH must be an accessible directory");
            process::exit(2);
        }
    };
    // Fail fast for existing paths, but create only after scanning so the output
    // cannot affect artifact sizes when it is saved inside the selected tree.
    for path in [&profile_path, &rule_profile_path].into_iter().flatten() {
        if fs::symlink_metadata(path).is_ok() {
            eprintln!("Profile output already exists: {}", path.display());
            process::exit(2);
        }
    }
    if profile_path.is_some() && profile_path == rule_profile_path {
        eprintln!("--profile and --profile-rules require different output files");
        process::exit(2);
    }
    let mut profile = profile_report::ProfileReport::default();
    let start = Instant::now();
    let control = ScanControl::new();
    control.set_profiling(profile_path.is_some());
    control.set_rule_profiling(rule_profile_path.is_some());
    if language != "all" {
        exclusions.extend(
            available
                .catalog()
                .targets()
                .iter()
                .filter(|target| target.ecosystem != language)
                .map(|target| target.id.clone()),
        );
    }
    let excluded = exclusions.iter().map(String::as_str).collect::<Vec<_>>();
    let snapshot =
        CatalogSnapshot::basic(ClientProfile::CliV1, &excluded).unwrap_or_else(|error| {
            eprintln!("Invalid scan catalog: {error}");
            process::exit(2);
        });
    let mut recorded_first_finding = false;
    let mut record = |finding: bool, sample: Option<&crate::ScanProfileSample>| {
        if profile_path.is_some() && !recorded_first_finding && finding {
            recorded_first_finding = true;
            profile.record_first_finding(start.elapsed());
        }
        if let Some(sample) = sample {
            profile.record(*sample);
        }
    };
    let options = ScanOptions {
        apparent_size: apparent,
    };
    let git_report;
    let catalog_report;
    let (mut rows, warnings, diagnostics, result, rule_profile, metadata) = if git {
        git_report = crate::git_storage::scan(&root, options, &control, |event, _| match event {
            crate::ScanEvent::ArtifactDiscovered(_) => record(true, None),
            crate::ScanEvent::Profile(sample) => record(false, Some(sample)),
            _ => {}
        });
        let rows: Vec<_> = git_report
            .artifacts
            .iter()
            .map(|row| OutputRow {
                relative_path: &row.relative_path,
                language: "git",
                kind: row.kind,
                target_id: None,
                bytes: Some(row.bytes),
                nested: row.nested,
                partial: row.partial,
                is_symlink: false,
            })
            .collect();
        (
            rows,
            git_report.warnings,
            vec![],
            git_report.status,
            None,
            "null",
        )
    } else {
        catalog_report =
            scan_client(
                &root,
                &snapshot,
                options,
                environments,
                &control,
                |event| match event {
                    CatalogScanEvent::ArtifactDiscovered(_)
                    | CatalogScanEvent::SymlinkDiscovered(_) => record(true, None),
                    CatalogScanEvent::Profile(sample) => record(false, Some(sample)),
                    _ => {}
                },
            );
        let rows = catalog_report
            .artifacts
            .iter()
            .map(|row| OutputRow {
                relative_path: &row.relative_path,
                language: &row.target.ecosystem,
                kind: presentation_kind(ClientProfile::CliV1, &row.target),
                target_id: Some(&row.target.id),
                bytes: row.bytes,
                nested: row.nested,
                partial: row.partial,
                is_symlink: row.is_symlink,
            })
            .collect();
        (
            rows,
            catalog_report.warnings,
            catalog_report.diagnostics,
            catalog_report.status,
            catalog_report.rule_profile,
            snapshot.metadata_json(),
        )
    };
    profile.set_resource_usage(control.resource_usage_json());
    let status = match result {
        crate::ScanStatus::Completed => "completed",
        crate::ScanStatus::CompletedWithChanges => "completed_with_changes",
        crate::ScanStatus::Cancelled => "cancelled",
        crate::ScanStatus::Incomplete => "incomplete",
        crate::ScanStatus::Failed => "failed",
    };
    if let Some(path) = &rule_profile_path {
        use std::io::Write;
        let output = serde_json::json!({"format":"buildhunter.rule-profile-report/1",
            "catalog":serde_json::from_str::<serde_json::Value>(metadata).unwrap(),
            "root":root.to_string_lossy(), "status":status,
            "rule_profile":rule_profile});
        if let Err(error) = fs::OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(path)
            .and_then(|mut file| {
                file.write_all(output.to_string().as_bytes())
                    .and_then(|_| file.flush())
            })
        {
            eprintln!("Could not write rule profile {}: {error}", path.display());
            process::exit(2);
        }
    }
    if let Some(path) = &profile_path {
        use std::io::Write;
        // create_new also protects a report created by another process during the scan.
        let mut file = fs::OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(path)
            .unwrap_or_else(|error| {
                eprintln!("Could not create profile {}: {error}", path.display());
                process::exit(2);
            });
        let size_mode = if apparent || !cfg!(unix) {
            "apparent"
        } else {
            "allocated"
        };
        if let Err(error) = file
            .write_all(
                profile
                    .json(&root.to_string_lossy(), status, size_mode)
                    .as_bytes(),
            )
            .and_then(|_| file.flush())
        {
            eprintln!("Could not write profile: {error}");
            process::exit(2);
        }
    }
    rows.sort_by(|a, b| {
        b.bytes
            .cmp(&a.bytes)
            .then(a.relative_path.cmp(b.relative_path))
    });
    let total: u64 = rows
        .iter()
        .filter(|r| !r.nested)
        .filter_map(|r| r.bytes)
        .fold(0u64, u64::saturating_add);
    let unmeasured = rows.iter().filter(|r| r.is_symlink).count();
    if json {
        let schema = if git {
            r#""schema_version":4,"scan_mode":"git""#
        } else {
            r#""schema_version":3"#
        };
        println!(
            "{{{schema},\"catalog\":{},\"scan_budgets\":{},\"root\":{},\"total_bytes\":{total},\"unmeasured_symlinks\":{unmeasured},\"elapsed_seconds\":{:.3},\"artifacts\":[",
            metadata,
            control.resource_usage_json(),
            quoted(&root.to_string_lossy()),
            start.elapsed().as_secs_f64()
        );
        for (i, row) in rows.iter().enumerate() {
            println!(
                "{}{}",
                if i == 0 { "" } else { "," },
                serde_json::json!({
                    "path":root.join(row.relative_path).to_string_lossy(),"relative_path":row.relative_path.to_string_lossy(),
                    "language":row.language,"kind":row.kind,
                    "target_id":row.target_id,"bytes":row.bytes,
                    "entry_type":if row.is_symlink { "symlink" } else { "artifact" },
                    "nested":row.nested,"partial":row.partial,
                })
            );
        }
        println!(
            "],\"errors\":[{}],\"diagnostics\":[{}]}}",
            warnings
                .iter()
                .map(|warning| {
                    quoted(&format!(
                        "{}: {}",
                        root.join(&warning.relative_path).display(),
                        warning.message
                    ))
                })
                .chain(diagnostics.iter().map(|diagnostic| quoted(&format!("{}: {}",root.join(&diagnostic.relative_path).display(),crate::catalog_bridge::diagnostic_json(diagnostic)))))
                .collect::<Vec<_>>()
                .join(","),
            diagnostics.iter().map(|diagnostic|serde_json::json!({"relative_path":diagnostic.relative_path.to_string_lossy(),"classification":crate::catalog_bridge::diagnostic_json(diagnostic)}).to_string()).collect::<Vec<_>>().join(",")
        );
    } else {
        println!(
            "Root: {}\n{:>14}  {:<7}  {:<11}  Path",
            root.display(),
            "Size",
            "Language",
            "Kind"
        );
        if git {
            println!(
                "Git sizes include working files and history. Nested rows are included in their parents."
            );
        }
        for row in &rows {
            println!(
                "{:>14}  {:<7}  {:<11}  {}{}{}{}",
                row.bytes.map(human).unwrap_or_else(|| "—".into()),
                row.language,
                row.kind,
                row.relative_path.display(),
                if row.nested { " [nested]" } else { "" },
                if row.is_symlink {
                    " [symlink, potential]"
                } else {
                    ""
                },
                if row.partial {
                    " [partial / changed]"
                } else {
                    ""
                }
            );
        }
        println!(
            "\n{} artifacts; measured total: {} ({total} bytes); {unmeasured} unmeasured symlinks; {:.3}s",
            rows.len(),
            human(total),
            start.elapsed().as_secs_f64()
        );
        for warning in &warnings {
            eprintln!(
                "Warning: {}: {}",
                root.join(&warning.relative_path).display(),
                warning.message
            );
        }
    }
    if !json {
        for diagnostic in &diagnostics {
            eprintln!(
                "Warning: {}: {}",
                root.join(&diagnostic.relative_path).display(),
                crate::catalog_bridge::diagnostic_json(diagnostic)
            );
        }
    }
    if matches!(
        result,
        crate::ScanStatus::Incomplete | crate::ScanStatus::Failed
    ) {
        process::exit(1);
    }
    false
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::atomic::{AtomicU64, Ordering};

    static NEXT: AtomicU64 = AtomicU64::new(1);

    #[test]
    fn escapes_json() {
        assert_eq!(quoted("a\n\"\\"), "\"a\\u000a\\\"\\\\\"");
    }

    #[test]
    fn preflight_skips_help_and_filter_listing() {
        for args in [["--help"], ["--list-filters"]] {
            assert!(!needs_folder_access(args.into_iter().map(OsString::from)));
        }
        assert!(needs_folder_access(
            ["--json", "/tmp/example"].into_iter().map(OsString::from)
        ));
    }

    #[test]
    fn preflight_rejects_invalid_filters_before_folder_access() {
        const CHILD: &str = "BUILDHUNTER_PREFLIGHT_TEST";
        if let Ok(case) = env::var(CHILD) {
            let args: Vec<OsString> = if case == "language" {
                vec!["--language".into(), "invalid".into()]
            } else {
                vec!["--exclude=unknown".into()]
            };
            needs_folder_access(args.into_iter());
            panic!("invalid filter was accepted");
        }
        for case in ["language", "exclude"] {
            let output = process::Command::new(env::current_exe().unwrap())
                .args([
                    "--exact",
                    "cli::tests::preflight_rejects_invalid_filters_before_folder_access",
                    "--nocapture",
                ])
                .env(CHILD, case)
                .output()
                .unwrap();
            assert_eq!(output.status.code(), Some(2), "{case}: {output:?}");
            assert!(!output.stderr.is_empty(), "{case}: missing error message");
        }
    }

    #[test]
    fn shared_scanner_preserves_nested_and_language_filter_behavior() {
        let root = env::temp_dir().join(format!(
            "build-hunter-cli-{}",
            NEXT.fetch_add(1, Ordering::Relaxed)
        ));
        fs::create_dir_all(root.join(".build/__pycache__")).unwrap();
        fs::write(root.join(".build/__pycache__/x.pyc"), b"123456").unwrap();
        fs::create_dir_all(root.join("target")).unwrap();
        fs::create_dir_all(root.join("dist")).unwrap();
        fs::write(root.join("Cargo.toml"), "").unwrap();
        fs::write(root.join("pyproject.toml"), "").unwrap();
        let run = |filter: u32| {
            let control = ScanControl::new();
            scan_with_policy(
                &root,
                ScanOptions {
                    apparent_size: true,
                },
                &control,
                |facts| match rust_cli_policy(facts, false) {
                    crate::CandidateAction::Classify(c) if filter != 0 && c.language != filter => {
                        crate::CandidateAction::Traverse
                    }
                    action => action,
                },
                |_| {},
            )
        };
        let swift = run(1);
        assert_eq!(swift.artifacts.len(), 1);
        assert_eq!(swift.artifacts[0].language, "swift");
        let all = run(0);
        assert_eq!(
            all.artifacts
                .iter()
                .filter(|artifact| artifact.nested)
                .count(),
            2
        );
        assert!(all.total_bytes() >= 6);
        assert!(all.warnings.is_empty());
        fs::remove_dir_all(root).unwrap();
    }
}
