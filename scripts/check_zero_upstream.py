#!/usr/bin/env python3
"""Zero-upstream check for OnDeviceMinis. Standard library only.

Fails if the tree contains a submodule, an upstream path, a marker copied from
another project, a banned name, a vendored binary or package manifest, or a
secret. Prints one PASS line per rule and a final PASS line.
"""

from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent


def join(*parts: str) -> str:
    return "".join(parts)


# Words are assembled from pieces so this file never contains them itself.
BANNED_WORDS = [
    join("free", "buff"),
    join("sad", "ness"),
    join("jac", "ob"),
    join("buf", "fy"),
    join("chat", "gpt"),
]
BANNED_REGEX = re.compile(
    join("free", ".", "?", "buff") + "|" + "|".join(re.escape(w) for w in BANNED_WORDS),
    re.IGNORECASE,
)

# Markers that belong to other projects.
FOREIGN_MARKERS = [
    join("open", "minis"),
    join("wsvn53", "@gmail.com"),
    join("Local", "Provider"),
    join("Local", "AgentProvider"),
    join("Providers", "/Local"),
    join("deps", "/ish"),
    join("deps", "/rclone-mobile"),
]

REJECTED_TOP = {".agents", "_bmad", "skills-lock.json", ".gitmodules", "deps"}
REJECTED_PREFIXES = {("src", "ios"), ("src", "android"), ("src", "shared")}

VENDORED_SUFFIXES = {
    ".a", ".dylib", ".framework", ".xcframework",
    ".mobileprovision", ".p12", ".ipa", ".zip", ".xcarchive",
}
VENDORED_NAMES = {"Podfile", "Podfile.lock", "Cartfile", "Package.swift", "Package.resolved"}
MACHO_MAGICS = (
    b"\xcf\xfa\xed\xfe", b"\xce\xfa\xed\xfe", b"\xca\xfe\xba\xbe",
    b"\xfe\xed\xfa\xcf", b"\xfe\xed\xfa\xce",
)
SECRET_MARKERS = [
    join("gh", "p_"),
    join("github", "_pat_"),
    join("AK", "IA"),
    join("-----BEGIN ", "PRIVATE KEY"),
    join("sk", "-ant-"),
]


def iter_files():
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = sorted(d for d in dirnames if d != ".git")
        for name in sorted(filenames):
            yield Path(dirpath) / name


def find_submodules() -> list[str]:
    hits: list[str] = []
    if (ROOT / ".gitmodules").exists():
        hits.append(".gitmodules exists")
    if (ROOT / ".git").exists():
        try:
            out = subprocess.run(
                ["git", "-C", str(ROOT), "ls-files", "--stage"],
                capture_output=True, text=True, check=False,
            ).stdout
        except OSError:
            out = ""
        for line in out.splitlines():
            if line.startswith("160000 "):
                hits.append("gitlink " + line.split("\t", 1)[-1])
    return hits


def main() -> int:
    files = list(iter_files())
    submodules = find_submodules()
    path_hits: list[str] = []
    marker_hits: list[str] = []
    banned_hits: list[str] = []
    vendor_hits: list[str] = []
    secret_hits: list[str] = []

    for path in files:
        rel = path.relative_to(ROOT).as_posix()
        parts = rel.split("/")
        top = parts[0]
        if top in REJECTED_TOP or tuple(parts[:2]) in REJECTED_PREFIXES:
            path_hits.append(rel)
        if BANNED_REGEX.search(rel):
            banned_hits.append(rel + " (path)")
        low_rel = rel.lower()
        for marker in FOREIGN_MARKERS:
            if marker.lower() in low_rel:
                marker_hits.append(rel + " (path)")

        data = path.read_bytes()
        if data[:4] in MACHO_MAGICS:
            vendor_hits.append(rel + " (Mach-O)")
        if path.suffix in VENDORED_SUFFIXES or path.name in VENDORED_NAMES:
            vendor_hits.append(rel)

        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError:
            continue
        if BANNED_REGEX.search(text):
            banned_hits.append(rel + " (text)")
        low = text.lower()
        for marker in FOREIGN_MARKERS:
            if marker.lower() in low:
                marker_hits.append(rel + " (text)")
        for marker in SECRET_MARKERS:
            if marker in text:
                secret_hits.append(rel)

    rules = [
        ("RULE 1 no submodules (.gitmodules absent, no gitlink)", submodules),
        ("RULE 2 no upstream paths (deps, src/ios, src/android, src/shared, .agents, _bmad)", path_hits),
        ("RULE 3 no borrowed project markers", marker_hits),
        ("RULE 4 no banned names", banned_hits),
        ("RULE 5 no vendored binaries or package manifests", vendor_hits),
        ("RULE 6 no secrets", secret_hits),
    ]

    failed = False
    print(f"check_zero_upstream: {ROOT}")
    for title, hits in rules:
        if hits:
            failed = True
            print(f"FAIL {title}: {len(hits)} found")
            for item in sorted(set(hits))[:10]:
                print("  -", item)
        else:
            print(f"PASS {title}: 0 found")

    if failed:
        print("FAIL: zero-upstream check failed")
        return 1
    print(
        "PASS: zero-upstream check passed "
        f"({len(files)} files scanned; 0 submodules, 0 upstream paths, "
        "0 borrowed markers, 0 banned names, 0 vendored binaries, 0 secrets)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
