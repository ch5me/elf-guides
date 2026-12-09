#!/usr/bin/env python3
"""Fetch a pinned third-party app or CLI from the private CH5 mirror.

    fetch-app.sh <name> [--install]     fetch (and optionally install) one artifact
    fetch-app.sh --for-guide <slug>     pre-fetch every artifact a guide uses into the cache

Source order: (1) the private elf-apps-mirror Worker, authenticated with this
workflow's GitHub OIDC token (no stored secret); (2) the vendor URL recorded in
apps/apps.lock.json. Either way the bytes must match the locked sha256, and
installed Mac apps must pass codesign with the locked Team ID. A mismatch is a
hard failure: a vendor release newer than the lock is never installed silently.
"""
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOCK = os.path.join(ROOT, "apps", "apps.lock.json")
CACHE = os.environ.get("APPS_CACHE_DIR") or os.path.expanduser("~/.cache/elf-apps")


def log(msg, **fields):
    print(f"[fetch-app] {msg}", flush=True)
    path = os.environ.get("APPS_FETCH_LOG")
    if path:
        with open(path, "a") as f:
            f.write(json.dumps({"msg": msg, "t": int(time.time()), **fields}) + "\n")


def sha256_of(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def oidc_token(audience):
    url = os.environ.get("ACTIONS_ID_TOKEN_REQUEST_URL")
    bearer = os.environ.get("ACTIONS_ID_TOKEN_REQUEST_TOKEN")
    if not url or not bearer:
        return None
    req = urllib.request.Request(f"{url}&audience={audience}", headers={"Authorization": f"bearer {bearer}"})
    with urllib.request.urlopen(req, timeout=30) as res:
        return json.load(res)["value"]


def download(url, dest, expected_sha, token=None):
    """Stream url to dest; True only when the sha256 matches."""
    headers = {"User-Agent": "elf-guides-fetch-app"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    h = hashlib.sha256()
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=120) as res, open(dest, "wb") as out:
        for chunk in iter(lambda: res.read(1 << 20), b""):
            h.update(chunk)
            out.write(chunk)
    return h.hexdigest() == expected_sha


def fetch_blob(lock, name, url, sha256, token):
    """Return a verified local path for one pinned blob, preferring the mirror."""
    os.makedirs(CACHE, exist_ok=True)
    dest = os.path.join(CACHE, sha256)
    if os.path.exists(dest) and sha256_of(dest) == sha256:
        log(f"{name}: cache hit {sha256[:12]}", source="cache", sha256=sha256)
        return dest
    mirror = lock["mirror"]
    base = os.environ.get("APPS_MIRROR_URL") or (
        mirror["stagingUrl"] if os.environ.get("APPS_MIRROR_STAGE") == "staging" else mirror["url"]
    )
    tmp = dest + ".part"
    if token:
        try:
            if download(f"{base}/v1/sha256/{sha256}", tmp, sha256, token):
                os.replace(tmp, dest)
                log(f"{name}: downloaded from mirror {base}, sha256 verified {sha256[:12]}", source="mirror", sha256=sha256)
                return dest
            log(f"{name}: mirror bytes did not match the lock; falling back to vendor", source="mirror-mismatch")
        except (urllib.error.URLError, OSError) as e:
            log(f"{name}: mirror unavailable ({e}); falling back to vendor", source="mirror-error")
    else:
        log(f"{name}: no OIDC token (not running in GitHub Actions with id-token: write); using vendor URL")
    if download(url, tmp, sha256):
        os.replace(tmp, dest)
        log(f"{name}: downloaded from vendor {url}, sha256 verified {sha256[:12]}", source="vendor", sha256=sha256)
        return dest
    if os.path.exists(tmp):
        os.remove(tmp)
    sys.exit(f"[fetch-app] FAIL {name}: neither mirror nor vendor produced sha256 {sha256} (vendor release may have moved past the lock)")


def run(cmd, **kw):
    return subprocess.run(cmd, check=True, text=True, capture_output=True, **kw)


def install_app(entry, blob):
    app = entry["app"]
    dest_dir = os.environ.get("APPS_INSTALL_DIR", "/Applications")
    work = tempfile.mkdtemp(prefix="fetch-app-")
    mount = None
    try:
        if entry["fileKind"] == "zip":
            run(["ditto", "-x", "-k", blob, work])
            src = os.path.join(work, app["path"])
        else:
            mount = os.path.join(work, "mnt")
            os.mkdir(mount)
            run(["hdiutil", "attach", blob, "-nobrowse", "-readonly", "-mountpoint", mount])
            src = os.path.join(mount, app["path"])
        target = os.path.join(dest_dir, app["path"])
        shutil.rmtree(target, ignore_errors=True)
        run(["ditto", src, target])
    finally:
        if mount:
            subprocess.run(["hdiutil", "detach", mount, "-force"], capture_output=True)
        shutil.rmtree(work, ignore_errors=True)
    verify = subprocess.run(["codesign", "--verify", "--deep", "--strict", target], text=True, capture_output=True)
    if verify.returncode != 0:
        sys.exit(f"[fetch-app] FAIL {entry['name']}: codesign verify failed: {verify.stderr.strip()}")
    detail = subprocess.run(["codesign", "-dvv", target], text=True, capture_output=True).stderr
    team = next((l.split("=", 1)[1] for l in detail.splitlines() if l.startswith("TeamIdentifier=")), None)
    if team != app["teamId"]:
        sys.exit(f"[fetch-app] FAIL {entry['name']}: Team ID {team} != locked {app['teamId']}")
    log(f"{entry['name']}: installed {target}, codesign ok, Team ID {team}", installed=target, teamId=team)


def bin_dir():
    for d in (os.environ.get("APPS_BIN_DIR"), "/usr/local/bin", os.path.expanduser("~/.local/bin")):
        if d:
            os.makedirs(d, exist_ok=True)
            if os.access(d, os.W_OK):
                return d
    sys.exit("[fetch-app] FAIL: no writable bin dir")


def link_bins(src_dir, names=None):
    out = bin_dir()
    for n in names or sorted(os.listdir(src_dir)):
        link = os.path.join(out, n)
        if os.path.lexists(link):
            os.remove(link)
        os.symlink(os.path.realpath(os.path.join(src_dir, n)), link)
    if os.environ.get("GITHUB_PATH"):
        with open(os.environ["GITHUB_PATH"], "a") as f:
            f.write(out + "\n")
    return out


def install_npm(entry, blob, lock, token):
    prefix = os.path.join(CACHE, "npm", entry["name"])
    shutil.rmtree(prefix, ignore_errors=True)
    os.makedirs(prefix)
    overrides = {}
    for i, c in enumerate(entry.get("closure", [])):
        tgz = os.path.join(prefix, f"dep{i}.tgz")
        shutil.copy(fetch_blob(lock, f"{entry['name']}/{c['installAs']}", c["url"], c["sha256"], token), tgz)
        overrides[c["installAs"]] = "file:" + tgz  # also a direct dependency below: npm skips lone optional overrides
    shutil.copy(blob, os.path.join(prefix, "root.tgz"))
    pkg = entry["resolver"]["package"]
    with open(os.path.join(prefix, "package.json"), "w") as f:
        json.dump({"name": f"mirror-{entry['name']}", "private": True, "dependencies": {pkg: "file:root.tgz", **overrides}, "overrides": {k: f"${k}" for k in overrides}}, f)
    run(["npm", "install", "--prefix", prefix, "--no-audit", "--no-fund", "--offline", "--os=darwin", "--cpu=arm64"])
    out = link_bins(os.path.join(prefix, "node_modules", ".bin"))
    log(f"{entry['name']}: installed from verified tarballs into {prefix}, bins linked in {out}", installed=prefix)


def install_binary(entry, blob):
    work = tempfile.mkdtemp(prefix="fetch-app-")
    try:
        run(["ditto", "-x", "-k", blob, work])
        name = entry.get("binary", entry["name"])
        out = bin_dir()
        dest = os.path.join(out, name)
        shutil.copy(os.path.join(work, name), dest)
        os.chmod(dest, 0o755)
    finally:
        shutil.rmtree(work, ignore_errors=True)
    if os.environ.get("GITHUB_PATH"):
        with open(os.environ["GITHUB_PATH"], "a") as f:
            f.write(out + "\n")
    log(f"{entry['name']}: installed {dest}", installed=dest)


def fetch(lock, entry, install, token):
    if "sha256" not in entry:
        sys.exit(f"[fetch-app] FAIL {entry['name']}: not mirrored yet (no sha256 in lock)")
    blob = fetch_blob(lock, entry["name"], entry["url"], entry["sha256"], token)
    if install:
        if entry["kind"] == "npm-tgz":
            install_npm(entry, blob, lock, token)
        elif entry["kind"] == "binary":
            install_binary(entry, blob)
        else:
            install_app(entry, blob)
    print(f"path={blob}")
    return blob


def main(argv):
    if not argv:
        sys.exit(__doc__)
    with open(LOCK) as f:
        lock = json.load(f)
    entries = {a["name"]: a for a in lock["artifacts"]}
    install = "--install" in argv
    token = None
    try:
        token = oidc_token(lock["mirror"]["audience"])
    except (urllib.error.URLError, OSError, KeyError) as e:
        log(f"could not get OIDC token ({e}); using vendor URLs")
    if argv[0] == "--for-guide":
        slug = argv[1]
        chosen = [e for e in lock["artifacts"] if slug in e.get("guides", [])]
        if not chosen:
            log(f"no pinned artifacts for guide {slug}")
        for e in chosen:
            fetch(lock, e, False, token)
        if chosen and os.environ.get("GITHUB_ENV"):
            with open(os.environ["GITHUB_ENV"], "a") as f:
                f.write(f"ELF_APPS_CACHE={CACHE}\n")
        return
    if argv[0] not in entries:
        sys.exit(f"[fetch-app] unknown artifact {argv[0]}; known: {', '.join(entries)}")
    fetch(lock, entries[argv[0]], install, token)


if __name__ == "__main__":
    main(sys.argv[1:])
