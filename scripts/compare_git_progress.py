"""Measure Git scan visibility on an existing tree or disposable fixture.

Compile scripts/git_progress_probe.c against the previous (-DBASELINE) and
current release static libraries. Pass both executable paths, then optionally
a read-only scan root. Generated fixtures live under TMPDIR.
"""
import argparse
import math
import statistics
import subprocess
import tempfile
from pathlib import Path


def fixture(root, skewed):
    def repository(path, size):
        git = path / ".git"
        (git / "refs").mkdir(parents=True)
        (git / "HEAD").write_bytes(b"ref: refs/heads/main\n")
        pack = git / "objects/pack"
        pack.mkdir(parents=True)
        (pack / "test.pack").write_bytes(b"p" * size)

    if skewed:
        # A large history can be measured immediately, while tens of
        # thousands of empty workspace directories still need traversal.
        large = root / "Large"
        repository(large, 64 * 1024 * 1024)
        for i in range(64):
            repository(root / f"Peer{i:02d}", 65536)
        for group in range(128):
            parent = large / "Sources" / str(group)
            parent.mkdir(parents=True)
            for j in range(256):
                (parent / str(j)).mkdir()
        return

    for i in range(256):
        repo = root / f"Repo{i:03d}"
        repository(repo, 65536)
        repository(repo / "Modules/External/Nested", 16384)
        for j in range(48):
            folder = repo / "Sources" / f"d{j:03d}"
            folder.mkdir(parents=True)
            (folder / "file").write_bytes(b"x")


def measure(command):
    *events, elapsed = subprocess.check_output(command).split(b"\0")
    paths, results, totals = {0: None}, {}, {}
    roots, discovery, history, done = set(), [], [], set()
    visible = progress = 0
    for event in events:
        t, op, key, value, *extra = event.split(b" ", 5)
        t, key, value = int(t), int(key), int(value)
        if op == b"D":
            kind, path = extra
            if key in paths or path in results:
                raise ValueError("duplicate finding")
            paths[key] = path
            results[path] = (paths[value], kind)
            if value == 0:
                roots.add(key)
                discovery.append(t)
            continue
        old = totals.get(key, 0)
        if op not in (b"F", b"P") or not key or key not in paths or key in done or value < old:
            raise ValueError("invalid progress or completion")
        totals[key] = value
        if op == b"F":
            done.add(key)
            results[paths[key]] += (value, extra[0])
        else:
            progress += 1
        if key in roots:
            visible += value - old
            history.append((t, visible))
    if len(done) != len(results) or not roots or not visible:
        raise ValueError("expected completed, nonempty Git inventory")
    t90 = discovery[math.ceil(len(roots) * 0.9) - 1]
    t80 = next(t for t, size in history if 5 * size >= 4 * visible)
    return results, (len(roots), len(done), visible), (t90 / 1000, t80 / 1000, int(elapsed) / 1000, progress)


def compare(args, root):
    modes = {
        "before": (args.before, root, "0", "0"),
        "depth+progress": (args.after, root, "0", "1"),
        "hybrid+final": (args.after, root, "1", "0"),
        "hybrid+progress": (args.after, root, "1", "1"),
    }
    records = {name: [] for name in modes}
    expected, counts, _ = measure(modes["before"])
    print("roots, rows, inclusive root bytes", counts, flush=True)
    names = list(modes)
    for i in range(args.runs):
        for name in names if i % 2 == 0 else reversed(names):
            actual, _, metrics = measure(modes[name])
            if expected != actual:
                raise ValueError(f"final inventory changed in {name}, run {i+1}")
            records[name].append(metrics)
    print("medians in ms, roots 90%, root bytes 80%, scan, progress row count")
    for name, samples in records.items():
        print(name, *(round(statistics.median(values), 2) for values in zip(*samples)))
        if args.verbose:
            print(samples)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("root", nargs="?", type=Path)
    source.add_argument("--skewed", action="store_true")
    parser.add_argument("--runs", type=int, default=5)
    parser.add_argument("--verbose", action="store_true")
    args = parser.parse_args()
    if args.runs < 1:
        parser.error("--runs must be positive")
    if args.root:
        compare(args, args.root)
    else:
        with tempfile.TemporaryDirectory(prefix="git-progress-") as path:
            fixture(Path(path), args.skewed)
            compare(args, Path(path))


if __name__ == "__main__":
    main()
