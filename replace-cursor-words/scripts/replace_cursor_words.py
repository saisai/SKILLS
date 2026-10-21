#!/usr/bin/env python3
"""Find and replace literal text under a cursor/ directory."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dir", required=True, type=Path, help="cursor folder to edit")
    parser.add_argument("--find", action="append", default=[], help="literal text to find; repeat per pair")
    parser.add_argument("--replace", action="append", default=[], help="replacement text; repeat per pair")
    parser.add_argument("--whole-word", action="store_true", help="match find strings on word boundaries")
    parser.add_argument("--dry-run", action="store_true", help="report matches without writing")
    args = parser.parse_args()
    if not args.find or len(args.find) != len(args.replace):
        parser.error("pass the same number of --find and --replace values, at least one pair")
    if any(item == "" for item in args.find):
        parser.error("a --find value must not be empty")
    return args


def iter_files(root: Path):
    for path in sorted(root.rglob("*")):
        if path.is_file() and not path.is_symlink():
            yield path


def apply_pairs(text: str, pairs: list[tuple[str, str]], whole_word: bool) -> tuple[str, list[int]]:
    counts: list[int] = []
    for find, repl in pairs:
        if whole_word:
            pattern = re.compile(rf"\b{re.escape(find)}\b")
            text, count = pattern.subn(lambda _match, replacement=repl: replacement, text)
        else:
            count = text.count(find)
            if count:
                text = text.replace(find, repl)
        counts.append(count)
    return text, counts


def main() -> int:
    args = parse_args()
    root = args.dir.resolve()
    if root.name != "cursor":
        print(f"refusing to edit {root}: directory name must be cursor", file=sys.stderr)
        return 2
    if not root.is_dir():
        print(f"cursor folder not found: {root}", file=sys.stderr)
        return 2

    pairs = list(zip(args.find, args.replace))
    totals = [0] * len(pairs)
    changed = 0
    skipped: list[str] = []

    for path in iter_files(root):
        raw = path.read_bytes()
        if b"\0" in raw[:4096]:
            skipped.append(str(path))
            continue
        bom = raw.startswith(b"\xef\xbb\xbf")
        try:
            text = raw.decode("utf-8-sig")
        except UnicodeDecodeError:
            skipped.append(str(path))
            continue
        updated, counts = apply_pairs(text, pairs, args.whole_word)
        if updated == text:
            continue
        changed += 1
        totals = [a + b for a, b in zip(totals, counts)]
        detail = ", ".join(f"{counts[i]}x {pairs[i][0]!r}" for i in range(len(pairs)) if counts[i])
        print(f"{path}: {detail}")
        if args.dry_run:
            continue
        payload = updated.encode("utf-8")
        if bom:
            payload = b"\xef\xbb\xbf" + payload
        path.write_bytes(payload)

    mode = "would change" if args.dry_run else "changed"
    print(f"{mode} {changed} file(s)")
    for find, repl, count in ((pairs[i][0], pairs[i][1], totals[i]) for i in range(len(pairs))):
        print(f"{count} occurrence(s) of {find!r} -> {repl!r}")
    for path in skipped:
        print(f"skipped {path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
