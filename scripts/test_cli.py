#!/usr/bin/env python3
"""Exercise the compiled CLI against disposable filesystem fixtures."""
import json
import errno
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

BINARY = Path(sys.argv.pop(1)).resolve()


class CLIIntegrationTests(unittest.TestCase):
    @unittest.skipUnless(os.name == "posix", "requires symbolic links")
    def test_symlink_candidate_has_unknown_size_and_keeps_the_link_path(self):
        (self.root / "Cargo.toml").symlink_to("missing-manifest")
        (self.root / "target").symlink_to("missing-cache")
        report = self.scan()
        self.assertEqual(report["total_bytes"], 0)
        self.assertEqual(report["unmeasured_symlinks"], 1)
        self.assertEqual(len(report["artifacts"]), 1)
        artifact = report["artifacts"][0]
        self.assertEqual(artifact["relative_path"], "target")
        self.assertEqual(artifact["entry_type"], "symlink")
        self.assertEqual(artifact["target_id"], "rust.target")
        self.assertIsNone(artifact["bytes"])
        output = subprocess.check_output([str(BINARY), str(self.root)], text=True)
        self.assertIn("[symlink, potential]", output)

    def test_rule_profile_is_opt_in_preserves_results_and_protects_existing_file(self):
        self.write("Cargo.toml")
        self.write("target/object.o")
        normal = self.scan("--apparent")
        destination = self.root / "rule-profile.json"
        profiled = self.scan("--apparent", "--profile-rules", str(destination))
        self.assertEqual(normal["artifacts"], profiled["artifacts"])
        report = json.loads(destination.read_text())
        self.assertEqual(report["format"], "buildhunter.rule-profile-report/1")
        profile = report["rule_profile"]
        self.assertEqual(profile["catalog_digest"], normal["catalog"]["digest"])
        self.assertEqual(report["catalog"]["packages"], normal["catalog"]["packages"])
        self.assertEqual({p["id"] for p in report["catalog"]["packages"]},
                         {"org.buildhunter.swift", "org.buildhunter.rust", "org.buildhunter.python"})
        self.assertTrue(all(p["version"] for p in report["catalog"]["packages"]))
        self.assertEqual(profile["classification_errors"], 0)
        self.assertTrue(any(row["rule_id"] and row["evaluations"] > 0 for row in profile["rules"]))
        for row in profile["rules"]:
            self.assertEqual(row["true"] + row["false"] + row["unknown"], row["evaluations"])
            self.assertLessEqual(row["max_ns"], row["total_ns"])
        before = destination.read_bytes()
        result = subprocess.run([str(BINARY), str(self.root), "--profile-rules", str(destination)], capture_output=True)
        self.assertEqual(result.returncode, 2)
        self.assertEqual(destination.read_bytes(), before)
        for args in [["--profile-rules"], ["--profile-rules", "--json"]]:
            self.assertEqual(subprocess.run([str(BINARY), *args], capture_output=True).returncode, 2)

    def test_report_and_filters_share_catalog_identity_and_target_ids(self):
        self.write(".build/object.o")
        report = self.scan("--exclude", "python.pytest-cache")
        self.assertEqual(report["schema_version"], 3)
        metadata = report["catalog"]
        self.assertEqual(metadata["format"], "buildhunter.catalog/1")
        self.assertEqual(metadata["profile"], "buildhunter.cli/1")
        self.assertEqual(metadata["markerPolicy"], "terminal-entry-file-or-symlink/2")
        self.assertRegex(metadata["digest"], r"^[0-9a-f]{64}$")
        self.assertEqual(metadata["excludedTargetIDs"], ["python.pytest-cache"])
        self.assertEqual(report["diagnostics"], [])
        self.assertEqual(report["artifacts"][0]["target_id"], "swift.build")
        self.assertEqual(report["artifacts"][0]["relative_path"], ".build")
        descriptors = json.loads(subprocess.check_output(
            [str(BINARY), "--list-filters", "--json"], encoding="utf-8"))
        self.assertEqual({item["id"] for item in descriptors}, {item["id"] for item in metadata["targets"]})
        self.assertEqual({item["catalogDigest"] for item in descriptors}, {metadata["digest"]})
        # Exclusions describe a scan, not different catalog contents.
        self.assertEqual(self.scan()["catalog"]["digest"], metadata["digest"])

    def test_profile_is_opt_in_and_counts_nested_bytes_once(self):
        self.write(".build/__pycache__/module.pyc", b"bytecode")
        normal = self.scan("--apparent")
        destination = self.root / "profile.json"
        profiled = self.scan("--apparent", "--profile", str(destination))
        self.assertEqual(normal["artifacts"], profiled["artifacts"])
        profile = json.loads(destination.read_text())
        self.assertEqual(profile["schema_version"], 1)
        self.assertEqual(profile["sample_interval_ms"], 100)
        self.assertEqual(profile["status"], "completed")
        self.assertEqual(profile["size_mode"], "apparent")
        self.assertEqual(profile["samples"][-1]["measured_bytes"], normal["total_bytes"])
        self.assertGreater(profile["samples"][-1]["entries"], 0)
        self.assertGreaterEqual(profile["peak_entries_per_second"], 0)
        resources = profile["resources"]
        self.assertEqual(resources["scope"], "process")
        self.assertGreaterEqual(resources["cpu_user_ns"], 0)
        self.assertGreaterEqual(resources["cpu_system_ns"], 0)
        self.assertGreaterEqual(resources["average_cpu_cores"], 0)
        self.assertGreater(resources["current_rss_bytes"], 0)
        self.assertGreaterEqual(resources["sampled_peak_rss_bytes"], resources["current_rss_bytes"])
        self.assertGreater(resources["average_rss_bytes"], 0)
        for previous, current in zip(profile["samples"], profile["samples"][1:]):
            self.assertGreater(current["elapsed_us"], previous["elapsed_us"])
            self.assertGreaterEqual(current["cpu_user_ns"], previous["cpu_user_ns"])
            self.assertGreaterEqual(current["cpu_system_ns"], previous["cpu_system_ns"])
            self.assertGreater(current["resident_bytes"], 0)

    def test_profile_output_inside_artifact_does_not_affect_measurement(self):
        self.write(".build/object.o", b"fixture")
        normal = self.scan("--apparent")
        destination = self.root / ".build" / "profile.json"
        profiled = self.scan("--apparent", "--profile", str(destination))
        self.assertEqual(profiled["total_bytes"], normal["total_bytes"])
        self.assertEqual(json.loads(destination.read_text())["samples"][-1]["measured_bytes"], normal["total_bytes"])

    def test_profile_respects_search_filters(self):
        self.write(".build/object.o")
        self.write("__pycache__/module.pyc")
        destination = self.root / "profile.json"
        report = self.scan("--apparent", "--exclude", "swift.build", "--profile", str(destination))
        profile = json.loads(destination.read_text())
        self.assertEqual(profile["samples"][-1]["measured_bytes"], report["total_bytes"])
        self.assertEqual(profile["samples"][-1]["artifacts"], len(report["artifacts"]))

    def test_profile_requires_path_and_preserves_existing_output(self):
        destination = self.root / "profile.json"
        destination.write_text("keep me")
        result = subprocess.run([str(BINARY), str(self.root), "--profile", str(destination)], capture_output=True)
        self.assertEqual(result.returncode, 2)
        self.assertEqual(destination.read_text(), "keep me")
        result = subprocess.run([str(BINARY), str(self.root), "--profile"], capture_output=True)
        self.assertEqual(result.returncode, 2)

    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="build-hunter-")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name).resolve()

    def write(self, relative, content=b"fixture"):
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(content)
        return path

    def scan(self, *flags):
        result = subprocess.run([str(BINARY), str(self.root), "--json", *flags], capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(result.returncode, 0, result.stderr)
        report = json.loads(result.stdout)
        self.assertFalse(report["errors"])
        self.assertEqual(report["total_bytes"], sum(r["bytes"] for r in report["artifacts"]
                                                    if not r["nested"] and r["bytes"] is not None))
        return report

    def test_gitfile_limit_counts_the_prefix_and_trailing_newline(self):
        prefix = b"gitdir: "
        for length in (4096, 4097):
            marker = prefix + b"x" * (length - len(prefix) - 1) + b"\n"
            self.write(f"repo{length}/.git", marker)
        report = self.scan("--git", "--apparent")
        self.assertEqual({r["relative_path"] for r in report["artifacts"]},
                         {"repo4096", "repo4096/.git"})
        marker = next(row for row in report["artifacts"] if row["kind"] == "gitfile")
        self.assertEqual(marker["bytes"], 4096)

    def test_git_inventory_tracks_storage_once_and_preserves_the_default(self):
        for directory in ("app/.git", "app/vendor/nested/.git", "archive"):
            self.write(directory + "/HEAD", b"ref: refs/heads/main\n")
            self.write(directory + "/refs/heads/main")
            self.write(directory + "/objects/ab/" + "1" * 38)
        self.write("app/.git/objects/pack/old.pack", b"x" * 8000)
        self.write("app/.git/objects/pack/old.idx")
        self.write("app/.git/lfs/objects/99/cache")
        self.write("app/.git/logs/HEAD")
        self.write("app/.git/worktrees/feature/HEAD")
        self.write("app/.git/worktrees/feature/commondir", b"../..")
        self.write("app/.build/output")
        self.write("linked/.git", b"gitdir: ../app/.git/worktrees/feature\n")
        self.write("linked/cache", b"x" * 2345)
        self.write("sub/.git", b"gitdir: ../app/.git/modules/sub\n")
        self.write("broken/.git", b"gitdir: \n")
        self.write("bogus/.git/objects/foo")
        self.write("ordinary/objects/pack/data.pack")
        self.assertEqual([a["relative_path"].replace(os.sep, "/") for a in self.scan()["artifacts"]], ["app/.build"])
        report = self.scan("--git", "--apparent")
        self.assertEqual((report["schema_version"], report["scan_mode"]), (4, "git"))
        rows = {a["relative_path"].replace(os.sep, "/"): a for a in report["artifacts"]}
        self.assertEqual({path for path, row in rows.items() if not row["nested"]},
                         {"app", "archive", "linked", "sub"})
        for path, kind in {
            "app": "repository", "archive": "bare-repository", "linked": "worktree", "sub": "submodule",
            "app/vendor/nested": "repository", "app/.git": "git-directory",
            "app/.git/objects": "objects", "app/.git/objects/ab": "loose-objects",
            "app/.git/objects/pack/old.pack": "pack-file", "app/.git/objects/pack/old.idx": "pack-index",
            "app/.git/lfs/objects": "lfs-objects", "app/.git/logs": "reflogs",
            "app/.git/worktrees/feature": "worktree-data", "linked/.git": "gitfile",
        }.items():
            self.assertEqual(rows[path]["kind"], kind, path)
        self.assertEqual(rows["app/.git/objects/pack/old.pack"]["bytes"], 8000)
        self.assertEqual(rows["linked/cache"]["bytes"], 2345)
        self.assertFalse(any(path.startswith("linked/.git/") for path in rows))
        self.assertTrue(rows["app/vendor/nested"]["nested"])
        for root in ("app", "app/.git", "linked"):
            result = subprocess.run([str(BINARY), str(self.root / root), "--git", "--json", "--apparent"],
                                    check=True, capture_output=True)
            selected = json.loads(result.stdout)
            self.assertEqual(selected["total_bytes"], rows[root]["bytes"])
            self.assertEqual([a["relative_path"] for a in selected["artifacts"] if not a["nested"]], ["."])
        for args in (["--include-envs"], ["--language", "rust"], ["--exclude", "python"],
                     ["--list-filters"], ["--profile-rules", str(self.root / "rule-report")]):
            self.assertEqual(subprocess.run([str(BINARY), "--git", *args], capture_output=True).returncode, 2)

    @unittest.skipUnless(os.name == "posix", "requires symbolic links and FIFOs")
    def test_git_inventory_does_not_follow_references_or_open_special_files(self):
        with tempfile.TemporaryDirectory() as other:
            external = Path(other)
            (external / "objects").mkdir()
            (external / "refs").mkdir()
            (external / "HEAD").write_text("ref: refs/heads/main")
            (external / "payload").write_bytes(b"x" * 1000000)
            for folder in ("alias", "fifo", "fake/.git/refs", "fake/.git/objects"):
                (self.root / folder).mkdir(parents=True)
            (self.root / "alias/.git").symlink_to(external)
            (self.root / "fake/.git/HEAD").symlink_to(external / "HEAD")
            os.mkfifo(self.root / "fifo/.git")
            self.write("project/.git", f"gitdir: {external}\n".encode())
            (self.root / "project/link").symlink_to(external)
            report = self.scan("--git", "--apparent")
            self.assertEqual({a["relative_path"] for a in report["artifacts"]}, {"project", "project/.git"})
            self.assertLess(report["total_bytes"], 1000000)

    def test_language_detection_and_negative_project_markers(self):
        self.write("swift/.build/object")
        self.write("rust/Cargo.toml")
        self.write("rust/target/object")
        self.write("python/pyproject.toml")
        self.write("python/dist/wheel")
        self.write("unrelated/target/source")
        self.write("unrelated/dist/source")
        report = self.scan()
        self.assertEqual({r["language"] for r in report["artifacts"]}, {"swift", "rust", "python"})
        self.assertEqual(len(report["artifacts"]), 3)
        self.assertEqual([r["language"] for r in self.scan("--language", "rust")["artifacts"]], ["rust"])

    def test_nested_artifacts_count_once_and_scan_does_not_modify_files(self):
        path = self.write("app/.build/__pycache__/module.pyc", b"bytecode")
        before = path.read_bytes()
        report = self.scan("--apparent")
        self.assertEqual(len(report["artifacts"]), 3)
        outer = next(r for r in report["artifacts"] if not r["nested"])
        self.assertTrue(outer["path"].endswith(".build"))
        self.assertEqual(report["total_bytes"], outer["bytes"])
        self.assertGreaterEqual(outer["bytes"], len(before))
        self.assertEqual(path.read_bytes(), before)

    def test_environment_opt_in_and_ignored_git_data(self):
        self.write(".venv/pyvenv.cfg")
        self.write(".venv/__pycache__/module.pyc")
        self.write(".git/.build/object")
        self.assertEqual(self.scan()["artifacts"], [])
        report = self.scan("--include-envs")
        self.assertEqual(sum(not r["nested"] for r in report["artifacts"]), 1)
        self.assertEqual(next(r for r in report["artifacts"] if not r["nested"])["kind"], "environment")

    def test_individual_and_language_exclusions_preserve_nested_discovery(self):
        self.write("rust/Cargo.toml")
        self.write("rust/target/object")
        self.write("python/pyproject.toml")
        self.write("python/.pytest_cache/store")
        self.write("python/.pytest_cache/nested/.build/object")
        self.write("swift/.build/__pycache__/module.pyc", b"bytecode")

        individual = self.scan("--exclude", "python.pytest-cache,python.bytecode")
        # The CLI reports paths under its canonical root, which has a \\?\ prefix on Windows.
        root = Path(individual["root"])
        paths = {Path(row["path"]).relative_to(root).as_posix() for row in individual["artifacts"]}
        self.assertIn("python/.pytest_cache/nested/.build", paths)
        self.assertNotIn("python/.pytest_cache", paths)
        self.assertNotIn("swift/.build/__pycache__", paths)
        self.assertTrue(any(path.endswith("swift/.build") for path in paths))

        python_only = self.scan("--exclude", "python")
        self.assertEqual({row["language"] for row in python_only["artifacts"]}, {"swift", "rust"})

        mixed_aliases = self.scan("--exclude", "swift,rust")
        self.assertEqual({row["language"] for row in mixed_aliases["artifacts"]}, {"python"})

    def test_list_filters_uses_canonical_json_catalog(self):
        result = subprocess.run([str(BINARY), "--list-filters", "--json"], capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(result.returncode, 0, result.stderr)
        catalog = json.loads(result.stdout)
        self.assertEqual(catalog[0]["id"], "swift.build")
        self.assertEqual(catalog[1]["id"], "rust.target")
        bytecode = next(item for item in catalog if item["id"] == "python.bytecode")
        self.assertEqual(bytecode["nodeNames"], ["__pycache__"])
        self.assertEqual(bytecode["suffixes"], [".pyc", ".pyo"])
        environment = next(item for item in catalog if item["id"] == "python.environment")
        self.assertIs(environment["requiresVenvMarker"], True)
        plain = subprocess.run([str(BINARY), "--list-filters"], capture_output=True, text=True, encoding="utf-8")
        self.assertEqual(plain.returncode, 0, plain.stderr)
        self.assertIn("python.mypy-cache", plain.stdout)

    def test_accepted_artifact_includes_nested_environment_contents(self):
        self.write("app/.build/.venv/pyvenv.cfg")
        self.write("app/.build/.venv/lib/module.pyc", b"bytecode" * 1024)
        default_report = self.scan("--apparent")
        opted_in_report = self.scan("--apparent", "--include-envs")

        self.assertEqual(default_report["total_bytes"], opted_in_report["total_bytes"])
        self.assertGreaterEqual(default_report["total_bytes"], len(b"bytecode" * 1024))
        self.assertEqual(sum(not r["nested"] for r in default_report["artifacts"]), 1)

    def test_json_escaping_and_symlink_is_not_followed(self):
        # Quotes are illegal in Windows filenames; exercise Unicode everywhere.
        name = "project-é" if sys.platform == "win32" else 'project-"é\t'
        self.write(f"{name}/.build/object")
        rows = self.scan()["artifacts"]
        self.assertEqual(len(rows), 1)
        self.assertTrue(os.path.samefile(rows[0]["path"], self.root / name / ".build"))
        if sys.platform != "win32":
            (self.root / "linked").symlink_to(self.root / name, target_is_directory=True)
            self.assertEqual(len(self.scan()["artifacts"]), 1)

    def test_invalid_arguments_and_empty_directory(self):
        self.assertEqual(self.scan()["total_bytes"], 0)
        for args in (["--language", "unknown"], ["--unknown"], [str(self.root / "missing")]):
            result = subprocess.run([str(BINARY), *args], capture_output=True, text=True, encoding="utf-8")
            self.assertEqual(result.returncode, 2, result.stdout + result.stderr)
        for args in (["--exclude"], ["--exclude", ""], ["--exclude", ","], ["--exclude", "swift,"], ["--exclude", "unknown.id"], ["--exclude", "--json"]):
            result = subprocess.run([str(BINARY), *args], capture_output=True, text=True, encoding="utf-8")
            self.assertEqual(result.returncode, 2, result.stdout + result.stderr)

    @unittest.skipIf(sys.platform == "win32", "Raw byte paths are Unix-specific")
    def test_non_utf8_path_argument_does_not_panic(self):
        root = os.fsencode(self.root) + b"/project-\xff"
        try:
            os.makedirs(root + b"/.build")
            with open(root + b"/.build/object", "wb") as output:
                output.write(b"fixture")
            expected_exit = 0
        except OSError as error:
            if error.errno != errno.EILSEQ:
                raise
            # Some macOS filesystems reject these names; argument parsing must
            # still return validation failure instead of panicking.
            expected_exit = 2
        result = subprocess.run([os.fsencode(BINARY), root, b"--json"], capture_output=True)
        self.assertEqual(result.returncode, expected_exit, result.stderr)
        if expected_exit == 0:
            report = json.loads(result.stdout)
            self.assertEqual(len(report["artifacts"]), 1)
            self.assertEqual(report["artifacts"][0]["language"], "swift")
        invalid = subprocess.run([os.fsencode(BINARY), b"--language", b"\xff"], capture_output=True)
        self.assertEqual(invalid.returncode, 2, invalid.stderr)


if __name__ == "__main__":
    unittest.main()
