"""AArpotech1 Toolbox — the house auto-update.

Checks an AARPOTECH update feed (JSON: {"version", "url", "sha256"})
hosted on GitHub. With --apply it downloads the new package,
verifies its SHA-256 BEFORE installing anything (a mismatch is
refused), unpacks it over this folder, and rebuilds on install by
running install.sh — the house build-on-update law: install,
update and rebuild on every package.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import sys
import urllib.request
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
VERSION = "1.0.0"


def load_feed(feed: str) -> dict:
    if feed.startswith(("http://", "https://")):
        with urllib.request.urlopen(feed) as resp:  # noqa: S310 - Rick's feed
            return json.loads(resp.read().decode("utf-8"))
    return json.loads(Path(feed).read_text(encoding="utf-8"))


def check(feed: str) -> dict:
    info = load_feed(feed)
    return {"current": VERSION, "available": info["version"],
            "update_available": info["version"] != VERSION}


def apply_update(feed: str) -> dict:
    info = load_feed(feed)
    if info["version"] == VERSION:
        return {"updated": False, "reason": "already current", "version": VERSION}
    archive = HERE / "toolbox-update.zip"
    urllib.request.urlretrieve(info["url"], archive)  # noqa: S310 - Rick's feed
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    if digest.lower() != str(info["sha256"]).lower():
        archive.unlink(missing_ok=True)
        raise SystemExit(f"SHA-256 mismatch — update refused (got {digest})")
    with zipfile.ZipFile(archive) as zf:
        zf.extractall(HERE)
    archive.unlink(missing_ok=True)
    subprocess.run(["sh", str(HERE / "install.sh")], check=True)
    return {"updated": True, "version": info["version"], "rebuilt": True}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="toolbox update")
    ap.add_argument("--feed", required=True, help="update feed JSON (file path or URL)")
    ap.add_argument("--apply", action="store_true")
    args = ap.parse_args(argv)
    result = apply_update(args.feed) if args.apply else check(args.feed)
    print(json.dumps(result, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
