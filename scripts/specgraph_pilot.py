"""One-way BuildHunter BoundarySpec projection and read-only product graph checks."""
import argparse
from datetime import datetime, timezone
import hashlib
import os
import subprocess
import sys
from pathlib import Path

import specgraph_scanner as scanner

ROOT = Path(__file__).resolve().parents[1]
NODES = ROOT / "specs/nodes"
if not os.environ.get("SPECGRAPH_ROOT"):
    sys.exit("Set SPECGRAPH_ROOT to the pinned SpecGraph source checkout (see specs/specgraph-pilot.md)")
ENGINE = Path(os.environ["SPECGRAPH_ROOT"]).resolve()
PIN = "a7531de82c0fd30160fd0c08c6c3cb76497c21b1"
if subprocess.check_output(["git", "-C", ENGINE, "rev-parse", "HEAD"], text=True).strip() != PIN:
    sys.exit(f"Expected SpecGraph {PIN}")
if subprocess.check_output(["git", "-C", ENGINE, "status", "--porcelain", "--", "tools"]):
    sys.exit("SpecGraph tools differ from the pinned checkout")
# Only import engine internals after checking the pinned toolset.
sys.path.insert(0, str(ENGINE / "tools"))

from product_workspace_next_moves import build_product_workspace_next_moves  # noqa: E402
from spec_yaml import dump_canonical_yaml, lint_file, load_yaml_text  # noqa: E402
from supervisor import detect_cycles, inspect_canonical_graph_health, load_specs_from_dir  # noqa: E402
from traceability.criterion_inputs import parse_inventory  # noqa: E402

# Stable IDs, independent of manifest order. Never reuse retired numbers.
IDS = {
    "buildhunter.delivery.ci": 1,
    "buildhunter.delivery.website": 2,
    "buildhunter.scan.resources": 3,
    "buildhunter.current.scan": 4,
    "buildhunter.current.classification": 5,
    "buildhunter.current.bridge": 6,
    "buildhunter.current.application": 7,
    "buildhunter.current.templates": 8,
    "buildhunter.rules.profile": 9,
    "hunter.design.scan": 10,
    "rifle.design.rules": 11,
    "buildhunter.design.product": 12,
    "arsenal.design.catalog": 13,
    "buildhunter.catalog.scan": 14,
    "buildhunter.catalog.snapshot": 15,
    "buildhunter.plugin.policy": 16,
    "buildhunter.plugin.scanner": 17,
}


def node_id(key):
    return f"BH-SPEC-{IDS[key]:04d}"


def project(path, spec, providers):
    meta = spec["metadata"]
    key = meta["id"]
    if spec["kind"] != "BoundarySpec" or meta["status"] != "draft":
        sys.exit(f"{path}: review lifecycle mapping")
    required, optional, external = [], [], []
    for cap in spec["requires"]["capabilities"]:
        provider = providers.get(cap["id"])
        if provider is None:
            external.append(cap)
        elif cap["optional"]:
            optional.append(node_id(provider))
        else:
            required.append(node_id(provider))
    criteria = []
    gaps = []
    for rule in spec["constraints"]:
        support = [e["id"] for e in spec["evidence"] if "constraints." + rule["id"] in e["supports"]]
        if not support:
            gaps.append(rule["id"])
        criteria.append(f"[{rule['id']}] {rule['level']} {rule['statement']}")
    for evidence in spec["evidence"]:
        if not (ROOT / evidence["path"]).is_file():
            sys.exit(f"{path}: missing {evidence['path']}")
    return {
        "id": node_id(key),
        "title": meta["title"],
        "kind": "spec",
        "created_at": "2026-12-26T04:14:00Z",
        "updated_at": "2026-12-26T04:14:00Z",
        "status": "outlined",
        "depends_on": required,
        "refines": [],
        "allowed_paths": [f"specs/nodes/{node_id(key)}.yaml"],
        "specification": {
            "origin": "specpm_projection",
            "boundary": key,
            "source": path,
            "source_sha256": hashlib.sha256((ROOT / path).read_bytes()).hexdigest(),
            "draft_version": meta["version"],
            "scope_type": "target" if ".design." in key else "legacy",
            "intent": spec["intent"]["summary"],
            "excludes": spec["scope"]["excludes"],
            "optional_providers": optional,
            "external_capabilities": external,
            "missing_direct_support": gaps,
        },
        "acceptance": criteria,
    }


def sync(write, owners):
    providers = {}
    package = load_yaml_text((ROOT / "specpm.yaml").read_text())
    boundaries = {}
    for entry in package["specs"]:
        path = entry["path"]
        spec = load_yaml_text((ROOT / path).read_text())
        key = spec["metadata"]["id"]
        if key in boundaries or key not in IDS:
            sys.exit(f"Unregistered or duplicate boundary {key}")
        boundaries[key] = (path, spec)
        for cap in spec["provides"]["capabilities"]:
            if cap["id"] in providers:
                sys.exit(f"Ambiguous provider {cap['id']}")
            providers[cap["id"]] = key
    for path, spec in boundaries.values():
        for capability in spec["requires"]["capabilities"]:
            if capability["id"].startswith("buildhunter.") and capability["id"] not in providers:
                sys.exit(f"{path}: unresolved internal capability {capability['id']}")
    if boundaries.keys() != IDS.keys():
        sys.exit(f"Missing boundaries: {IDS.keys() - boundaries.keys()}")
    if set(package["index"]["provides"]["capabilities"]) != providers.keys():
        sys.exit("Package provider index differs from the registered boundaries")
    projections = {}
    for key, (path, spec) in boundaries.items():
        projected = project(path, spec, providers)
        target = NODES / f"{projected['id']}.yaml"
        old = load_yaml_text(target.read_text()) if target.exists() else None
        if old is not None:
            if old["specification"]["origin"] != "specpm_projection":
                sys.exit(f"Hand-authored node collision at {target}")
            projected["updated_at"] = old["updated_at"]
        if key == scanner.BOUNDARY:
            if old is None:
                sys.exit("Restore the annotated scanner parent before projecting")
            # Preserve the exact canonical statements and the reviewed ordering per slice.
            clauses = {item["id"]: text for item, text in zip(
                spec["constraints"], projected["acceptance"], strict=True
            )}
            if clauses.keys() != owners.keys() or len(clauses) != len(spec["constraints"]):
                sys.exit(f"Scanner partition mismatch: {clauses.keys() ^ owners.keys()}")
            projected["specification"]["review"] = old["specification"]["review"]
            projected["specification"]["claim_owners"] = owners
            for owner in set(owners.values()):
                data = load_yaml_text((NODES / f"{owner}.yaml").read_text())
                expected = [clauses[name] for name in data["specification"]["review"]]
                if data["acceptance"] != expected:
                    sys.exit(f"{owner}: scanner criteria changed. Review the affected claims before sync")
                if owner == scanner.PARENT:
                    projected["acceptance"] = expected
        if old != projected:
            if write:
                if target.exists():
                    projected["updated_at"] = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
                projections[target] = dump_canonical_yaml(projected)
                continue
            sys.exit(f"Projection drift at {path} -> {target.name}")
    for target, text in projections.items():
        target.write_text(text)


def check(impact, owners, verify):
    nodes = load_specs_from_dir(NODES)
    index = {node.id: node for node in nodes}
    if len(index) != len(nodes) or detect_cycles(nodes):
        sys.exit("Duplicate ID or dependency cycle")
    claims = {}
    reviews = []
    oversized = []
    count = 0
    direct_tests = 0
    direct_pairs = 0
    for node in nodes:
        issues = lint_file(node.path)
        if (
            issues
            or node.path.stem != node.id
            or node.allowed_paths != [node.path.relative_to(ROOT).as_posix()]
        ):
            sys.exit(f"{node.path}: invalid identity or YAML {issues}")
        inventory = parse_inventory(node.path.read_bytes(), node.id, "WORKTREE", node.path.name)
        count += len(inventory.sources)
        health = inspect_canonical_graph_health(node=node, specs=nodes)["graph_health"]
        if any(item["kind"] == "oversized_spec" for item in health["observations"]):
            oversized.append(node.id)
        info = node.data["specification"]
        if node.id in owners.values():
            for rule, evidence in info["review"].items():
                reviews.append((node.id, rule, evidence))
            if health["observations"]:
                sys.exit(f"{node.id}: scanner graph health {health['observations']}")
        for edge in node.depends_on + node.data["refines"] + info.get("optional_providers", []):
            if edge not in index:
                sys.exit(f"{node.id}: missing {edge}")
        if info["origin"] == "specpm_projection":
            if info["boundary"] not in IDS or node_id(info["boundary"]) != node.id:
                sys.exit(f"Orphan projection {node.id}")
            source = load_yaml_text((ROOT / info["source"]).read_text())
            for rule in source["constraints"]:
                claim = info["boundary"] + "#" + rule["id"]
                if claim in claims:
                    sys.exit(f"Duplicate claim {claim}")
                owner = owners[rule["id"]] if info["boundary"] == scanner.BOUNDARY else node.id
                claims[claim] = owner
                kinds = {
                    e["kind"] for e in source["evidence"]
                    if "constraints." + rule["id"] in e["supports"]
                }
                direct_tests += int("test" in kinds)
                direct_pairs += int({"source", "test"} <= kinds)
            for gap in info["missing_direct_support"]:
                print("No direct SpecPM evidence:", info["boundary"] + "#" + gap)
    for node in nodes:
        info = node.data["specification"]
        if info["origin"] in {"specpm_projection", "scanner_slice"}:
            continue
        if info["origin"] not in {"recovered", "proposal"}:
            sys.exit(f"{node.id}: unsupported origin")
        if node.data["refines"] != [claims.get(info["claim"])]:
            sys.exit(f"{node.id}: broken parent claim")
        for claim in info.get("context", []):
            if claims.get(claim) not in node.depends_on:
                sys.exit(f"{node.id}: unknown context {claim}")
        for path in info["references"]:
            if not (ROOT / path).is_file():
                sys.exit(f"{node.id}: missing {path}")
        for path, names in info.get("anchors", {}).items():
            text = (ROOT / path).read_text()
            for name in names:
                if f"fn {name}(" not in text:
                    sys.exit(f"{node.id}: missing {path}::{name}")
        move = build_product_workspace_next_moves(ROOT, target_spec=node.id)
        recommendation = move["recommended_next_move"]
        if (
            not recommendation
            or recommendation["spec_id"] != node.id
            or not recommendation["review_required"]
        ):
            sys.exit(f"{node.id}: expected targeted review")
        print(node.id, info["origin"], recommendation["kind"], "review required")
    print(f"{len(nodes)} nodes, {len(claims)} imported constraints, {count} criteria")
    print(f"Direct test references: {direct_tests}, paired with source: {direct_pairs}")
    print("Split candidates:", ", ".join(oversized))
    print(f"Scanner: {len(owners)} criteria in {len(set(owners.values()))} nodes")
    if verify:
        scanner.verify_scanner(ROOT, reviews)
    if impact:
        if impact not in claims:
            sys.exit(f"Unknown claim {impact}")
        rule = impact.split("#", 1)[1]
        boundary = impact.split("#", 1)[0]
        source = index[node_id(boundary)].data["specification"]["source"]
        if boundary == scanner.BOUNDARY:
            evidence = index[claims[impact]].data["specification"]["review"][rule]
            for anchor in evidence["source"] + evidence["tests"]:
                print("Scanner", anchor)
            print("Review scope", evidence["review"])
        for item in load_yaml_text((ROOT / source).read_text())["evidence"]:
            if "constraints." + rule in item["supports"]:
                print("SpecPM", item["kind"], item["path"])
        # Propagate from the owning slice through its contract and required consumers.
        affected = {claims[impact]}
        while True:
            new = {n.id for n in nodes if affected.intersection(n.depends_on)}
            for current in affected:
                new.update(index[current].data["refines"])
            if new <= affected:
                break
            affected.update(new)
        for n in nodes:
            s = n.data["specification"]
            if n.id in affected:
                print("Review", n.id, n.title)
            if n.id not in affected and affected.intersection(s.get("optional_providers", [])):
                print("Optional", n.id, n.title)
            if impact in [s.get("claim"), *s.get("context", [])]:
                print("Claim link", n.id, n.title)
                for path, names in s.get("anchors", {}).items():
                    for name in names:
                        print("  ", path, name)


def replay_alias_fix():
    """Compare the claim and its Rust anchors in the two recorded Git trees."""
    info = load_yaml_text((NODES / "BH-SPEC-0180.yaml").read_text())["specification"]
    boundary, rule = info["claim"].split("#")
    path = f"specs/nodes/{node_id(boundary)}.yaml"
    source = load_yaml_text((ROOT / path).read_text())["specification"]["source"]

    def blob(revision, filename):
        return subprocess.check_output(["git", "show", f"{revision}:{filename}"], cwd=ROOT, text=True)

    for phase in ("before", "observed_at"):
        revision = info[phase]
        spec = load_yaml_text(blob(revision, source))
        present = {item["id"] for item in spec["constraints"]}
        markers = [rule in present]
        for file, names in info["anchors"].items():
            text = blob(revision, file)
            markers.extend(f"fn {name}(" in text for name in names)
        print(phase, revision, "claim + anchors", markers)
        if any(value != (phase == "observed_at") for value in markers):
            sys.exit(f"Unexpected historical result at {revision}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sync", action="store_true", help="rewrite only registered projections")
    parser.add_argument("--impact", metavar="BOUNDARY#CONSTRAINT")
    parser.add_argument("--replay", action="store_true", help="compare the two #180 snapshots")
    parser.add_argument("--verify-scanner", action="store_true", help="run the macOS scanner evidence suites")
    args = parser.parse_args()
    specs = load_specs_from_dir(NODES)
    parent = next((node for node in specs if node.id == scanner.PARENT), None)
    if parent is None:
        sys.exit("Missing scanner parent")
    owners = scanner.scanner_owners(ROOT, parent, specs)
    sync(args.sync, owners)
    check(args.impact, owners, args.verify_scanner)
    if args.replay:
        replay_alias_fix()
