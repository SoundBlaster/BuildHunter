"""Replay the BuildHunter terminal-delivery trial against a fresh macOS test bundle."""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

from specgraph_pilot import ENGINE, ROOT, load_yaml_text

PILOT = ROOT / "specs/speclink/terminal"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def walk(nodes):
    for node in nodes:
        yield node
        yield from walk(node.get("children", []))


def verify_tests(result, parent, bindings):
    raw = subprocess.check_output(
        ["xcrun", "xcresulttool", "get", "test-results", "tests", "--path", result, "--format", "json"]
    )
    report = json.loads(raw)
    require(report["testNodes"] and all(n.get("result") == "Passed" for n in report["testNodes"]),
            "Expected a green test action")
    cases = {}
    bundles = [n for n in walk(report["testNodes"])
               if n["nodeType"] == "Unit test bundle" and n["name"] == "BuildHunterTests"]
    require(len(bundles) == 1, "Expected a single BuildHunterTests unit test bundle")
    for node in walk(bundles):
        if node["nodeType"] == "Test Case":
            cases.setdefault(node["nodeIdentifier"], []).append(node)

    def passed(selector, arguments):
        matches = cases.get(selector, [])
        require(len(matches) == 1, f"{selector}: expected one result, found {len(matches)}")
        case = matches[0]
        require(case["result"] == "Passed", f"{selector}: {case['result']}")
        runs = [child for child in case.get("children", []) if child["nodeType"] == "Arguments"]
        require(sorted((run["name"], run["result"]) for run in runs)
                == sorted((str(value), "Passed") for value in arguments), f"{selector}: argument coverage drift")

    passed(parent["selector"], [])
    for item in bindings:
        passed(item["selector"], item.get("arguments", []))
        print(item["scenario"], item["selector"], "passed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("catalog_tool", type=Path)
    parser.add_argument("xcresult", type=Path)
    args = parser.parse_args()
    subprocess.run(
        [args.catalog_tool.resolve(), "verify-trial", ROOT, PILOT / "passport.json",
         PILOT / "mapping.json", PILOT / "Catalog.json", sys.executable, ENGINE],
        check=True,
    )
    catalog = json.loads((PILOT / "Catalog.json").read_bytes())
    node = load_yaml_text((ROOT / "specs/nodes" / (catalog["trial"]["node"] + ".yaml")).read_text())
    spec = node["specification"]
    parent = spec["parent_criterion"]
    path = Path("specs/nodes") / (parent["node"] + ".yaml")
    original = subprocess.check_output(["git", "show", f"{parent['revision']}:{path}"], cwd=ROOT)
    require(hashlib.sha256(original).hexdigest() == parent["sha256"], "Wrong historical parent revision")
    require(original == (ROOT / path).read_bytes(), "Parent changed. Review the criterion, scenarios and tests.")
    address = parent["pointer"].split("/")
    require(len(address) == 3 and address[:2] == ["", "acceptance"] and address[2].isdecimal(),
            "Expected a parent acceptance index")
    criterion = load_yaml_text(original.decode())["acceptance"][int(address[2])]
    require(criterion.startswith("[invalid_utf8] ") and spec["claim"] == "buildhunter.current.bridge#invalid_utf8",
            "The parent pointer no longer designates invalid_utf8")

    # A catalog pins declarations. Also compare the tested files with the declared source snapshot.
    anchor = catalog["sites"][0]["anchor"]
    require(anchor["path"] in spec["references"], "Missing implementation anchor in the source snapshot")
    for source in spec["references"]:
        if source.endswith(".swift"):
            pinned = subprocess.check_output(["git", "show", f"{anchor['revision']}:{source}"], cwd=ROOT)
            require(pinned == (ROOT / source).read_bytes(), f"Review the changed Swift binding: {source}")

    bindings = spec["test_bindings"]
    pointers = catalog["trial"]["pointers"]
    require([item["scenario"] for item in bindings] == [s for p in pointers for s in p["scenarios"]],
            "Scenario/test order differs from the contract")
    selectors = [item["selector"] for item in bindings]
    require(len(set(selectors)) == len(selectors), "A selector is used twice")
    require(len(set(s for p in pointers for s in p["scenarios"])) == len(selectors), "Repeated BDD scenario")
    require(all(selector.count("/") == 1 for selector in selectors), "Expected a suite/test selector")
    require([selector.split("/")[1].split("(")[0] for selector in selectors]
            == [item["name"] for item in catalog["obligations"]], "Test names differ from the catalog")
    verify_tests(args.xcresult, parent, bindings)


if __name__ == "__main__":
    main()
