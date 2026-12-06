#!/usr/bin/env python3
"""Copy PDQ's hashing core from Meta's ThreatExchange into ext/pdqhash/vendor.

./update_vendor.py            # latest main
./update_vendor.py <ref>      # a branch, tag or commit
./update_vendor.py --check    # exit 1 if vendor/ differs from vendor/REVISION
"""

import json
import pathlib
import sys
import urllib.request

REPO = "meta/ThreatExchange"
VENDOR = pathlib.Path(__file__).resolve().parent / "ext" / "pdqhash" / "vendor"


FILES = [
    "LICENSE",
    "pdq/cpp/common/pdqbasetypes.h",
    "pdq/cpp/common/pdqhamming.cpp",
    "pdq/cpp/common/pdqhamming.h",
    "pdq/cpp/common/pdqhashtypes.cpp",
    "pdq/cpp/common/pdqhashtypes.h",
    "pdq/cpp/downscaling/downscaling.cpp",
    "pdq/cpp/downscaling/downscaling.h",
    "pdq/cpp/hashing/pdqhashing.cpp",
    "pdq/cpp/hashing/pdqhashing.h",
    "pdq/cpp/hashing/torben.cpp",
    "pdq/cpp/hashing/torben.h",
]


def fetch(url):
    with urllib.request.urlopen(url, timeout=30) as response:
        return response.read()


def resolve(ref):
    path = f"https://api.github.com/repos/{REPO}/commits/{ref}"
    return json.loads(fetch(path))["sha"]


def main(args):
    check = "--check" in args
    refs = [i for i in args if i != "--check"]
    revision_file = VENDOR / "REVISION"
    sha = (
        revision_file.read_text().strip()
        if check
        else resolve(refs[0] if refs else "main")
    )

    changed = []
    for path in FILES:
        upstream = fetch(f"https://raw.githubusercontent.com/{REPO}/{sha}/{path}")
        local = VENDOR / path
        if local.exists() and local.read_bytes() == upstream:
            continue
        changed.append(path)
        if not check:
            local.parent.mkdir(parents=True, exist_ok=True)
            local.write_bytes(upstream)

    if check:
        print(
            "\n".join(f"differs from {sha[:10]}: {p}" for p in changed)
            or f"vendor matches {sha[:10]}"
        )
        return 1 if changed else 0

    revision_file.write_text(sha + "\n")
    print(
        f"vendored {REPO}@{sha[:10]}: "
        + (", ".join(changed) if changed else "no file changes")
    )
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
