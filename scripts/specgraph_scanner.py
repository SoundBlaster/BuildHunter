"""Bind recovered scanner clauses to product nodes and replay their named tests."""

import json
import os
import re
import stat
import subprocess
import sys
from pathlib import Path

BOUNDARY = "buildhunter.current.scan"
PARENT = "BH-SPEC-0004"


def scanner_owners(root, parent, nodes):
    """Keep each source ID and exact contract text at one stable review address."""
    slices = [n for n in nodes if n.data["specification"]["origin"] == "scanner_slice"]
    graph = {n.id: n for n in [parent, *slices]}
    owners = {}
    files = {}
    roles = set()
    stack = []
    for name in (root / "specs/hypercode/current.hc").read_text().splitlines():
        if name.strip():
            depth = (len(name) - len(name.lstrip())) // 2
            stack[depth:] = [name.strip()]
            roles.add("/".join(stack[1:]))
    if len(graph) != len(slices) + 1 or parent.data["refines"]:
        sys.exit("Scanner requires unique IDs and a top-level parent")
    for node in graph.values():
        if node.path.stem != node.id:
            sys.exit(f"{node.id}: scanner identity mismatch at {node.path.name}")
        details = node.data["specification"]
        if details["boundary"] != BOUNDARY:
            sys.exit(f"{node.id}: wrong scanner boundary")
        if node.id != PARENT and details["owner"] not in roles:
            sys.exit(f"{node.id}: unknown current Hypercode owner {details['owner']}")
        cursor = node
        visited = set()
        while cursor.id != PARENT:
            parents = cursor.data["refines"]
            if cursor.id in visited or len(parents) != 1 or parents[0] not in graph:
                sys.exit(f"{node.id}: invalid refinement path to {PARENT}")
            visited.add(cursor.id)
            cursor = graph[parents[0]]
        review = details.get("review", {})
        if not review:
            sys.exit(f"{node.id}: expected a reviewed constraint")
        for rule, evidence in review.items():
            if rule in owners:
                sys.exit(f"{rule}: duplicate scanner owner {node.id}")
            owners[rule] = node.id
            if (
                not evidence.get("review", "").strip()
                or not evidence.get("source")
                or not evidence.get("tests")
            ):
                sys.exit(f"{rule}: missing scanner review")
            for anchor in evidence["source"]:
                path, symbol = anchor.split("::")
                file = (root / path).resolve()
                if (
                    not file.is_relative_to(root)
                    or file.suffix != ".rs"
                    or not file.is_file()
                ):
                    sys.exit(f"{rule}: missing scanner source {path}")
                if file not in files:
                    files[file] = file.read_text()
                text = files[file]
                signature = r'(?m)^\s*(?:pub(?:\([^)]*\))?\s+)?(?:unsafe\s+)?(?:extern "C"\s+)?fn '
                if not re.search(signature + re.escape(symbol) + r"\b", text):
                    sys.exit(f"{rule}: missing function {anchor}")
            if len(set(evidence["tests"])) != len(evidence["tests"]):
                sys.exit(f"{rule}: repeated test reference")
            for test in evidence["tests"]:
                if not re.fullmatch(r"(app|core|cli)(::\w+)+", test):
                    sys.exit(f"{rule}: invalid test reference {test}")
    return owners


def verify_scanner(root, reviews):
    """Require the exact Rust test names and successful Python unittest results."""
    if sys.platform != "darwin":
        sys.exit("The scanner review includes macOS-only tests")
    if not os.environ.get("CARGO_TARGET_DIR"):
        sys.exit("Set CARGO_TARGET_DIR to the per-checkout Cargo build directory")
    target = (root / os.environ["CARGO_TARGET_DIR"]).resolve()
    # The observer test has a no-op branch for hosts lacking the split volume.
    public = Path("/Users").lstat()
    backing = Path("/System/Volumes/Data/Users").lstat()
    if not (
        stat.S_ISDIR(public.st_mode)
        and stat.S_ISDIR(backing.st_mode)
        and os.path.samestat(public, backing)
    ):
        sys.exit(
            "Scanner replay requires /Users and its Data alias to share directory identity"
        )
    results = set()

    def run(*args, stderr=False):
        result = subprocess.run(args, cwd=root, text=True, capture_output=True)
        if result.returncode:
            sys.exit(
                f"{args[0]} returned {result.returncode}\n"
                + result.stdout
                + result.stderr
            )
        return result.stderr if stderr else result.stdout

    # Cargo enables the host's feature on the patched dependency in the same invocation.
    artifacts = run(
        "cargo",
        "test",
        "--locked",
        "--offline",
        "--lib",
        "--all-features",
        "-p",
        "build-hunter",
        "-p",
        "hunter-fs-core",
        "--no-run",
        "--message-format=json",
    )
    suites = {"build_hunter": "app", "hunter_fs_core": "core"}
    for record in map(json.loads, artifacts.splitlines()):
        if record.get("executable") and record["profile"]["test"]:
            name = record["target"]["name"]
            if name not in suites:
                sys.exit(f"Unexpected scanner suite {name}")
            output = run(record["executable"], "--format", "pretty", "--color", "never")
            passed = re.findall(r"^test (\S+) \.\.\. ok$", output, re.MULTILINE)
            print(name, len(passed), "passed")
            results.update(f"{suites[name]}::{test}" for test in passed)

    run("cargo", "build", "--locked", "--offline", "--bin", "build-hunter")
    cli = run(
        sys.executable,
        "-B",
        "scripts/test_cli.py",
        str(target / "debug/build-hunter"),
        "-v",
        stderr=True,
    )
    cli_passed = re.findall(r"^(test_\w+) \(.*?\) \.\.\. ok$", cli, re.MULTILINE)
    print("CLI", len(cli_passed), "passed")
    results.update(f"cli::{name}" for name in cli_passed)
    missing = set()
    tested = set()
    for node_id, rule, review in reviews:
        required = set(review["tests"])
        absent = required - results
        missing.update(absent)
        tested.update(required)
        print(
            node_id,
            rule,
            len(required - absent),
            "/",
            len(required),
            "linked tests passed",
        )
    if missing:
        sys.exit("Missing or skipped tests: " + ", ".join(sorted(missing)))
    print(len(tested), "distinct linked tests passed")
