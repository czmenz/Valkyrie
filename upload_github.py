#!/usr/bin/env python3
"""
Valkyrie GitHub Sync & Upload Script
Detects all updated, added, and deleted files in Frameworks/ and pushes them
to https://github.com/czmenz/Valkyrie (branch: main).
"""

import argparse
import os
import shutil
import subprocess
import sys
from datetime import datetime
from pathlib import Path

if os.name == "nt":
    os.system("")
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
        sys.stderr.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

REPO_DIR = Path(__file__).resolve().parent
REMOTE_URL = "https://github.com/czmenz/Valkyrie.git"
BRANCH = "main"
WORKSPACE_MIRROR = Path(r"C:\Users\PC\AppData\Local\Potassium\workspace\Frameworks")


def run(cmd, check=True, capture=True):
    return subprocess.run(
        cmd,
        cwd=str(REPO_DIR),
        text=True,
        encoding="utf-8",
        errors="replace",
        capture_output=capture,
        check=check,
    )


def ensure_git_repo():
    if not (REPO_DIR / ".git").exists():
        print(f"[INIT] Inicializuji git repozitář v {REPO_DIR}...")
        run(["git", "init", "-b", BRANCH])
        run(["git", "remote", "add", "origin", REMOTE_URL])
    else:
        res = run(["git", "remote", "get-url", "origin"], check=False)
        if res.returncode != 0:
            run(["git", "remote", "add", "origin", REMOTE_URL])
        elif res.stdout.strip() != REMOTE_URL:
            run(["git", "remote", "set-url", "origin", REMOTE_URL])

    if shutil.which("gh"):
        run(["gh", "auth", "setup-git"], check=False)

    # Ensure user.name / user.email exist for commits
    name = run(["git", "config", "user.name"], check=False).stdout.strip()
    email = run(["git", "config", "user.email"], check=False).stdout.strip()
    if not name:
        run(["git", "config", "user.name", "czmenz"])
    if not email:
        run(["git", "config", "user.email", "czmenz@users.noreply.github.com"])


def sync_workspace_hardlinks():
    """Keep C:\\Users\\PC\\AppData\\Local\\Potassium\\workspace\\Frameworks synced via NTFS hardlinks."""
    if not WORKSPACE_MIRROR.parent.exists():
        return

    WORKSPACE_MIRROR.mkdir(parents=True, exist_ok=True)
    src_files = {}
    for p in REPO_DIR.rglob("*"):
        rel = p.relative_to(REPO_DIR)
        if rel.parts and rel.parts[0] == ".git":
            continue
        if p.is_dir():
            (WORKSPACE_MIRROR / rel).mkdir(parents=True, exist_ok=True)
        elif p.is_file():
            src_files[rel] = p

    # Remove stale mirror files/dirs not present in Frameworks
    for mp in sorted(WORKSPACE_MIRROR.rglob("*"), reverse=True):
        rel = mp.relative_to(WORKSPACE_MIRROR)
        if mp.is_file() and rel not in src_files:
            mp.unlink()
        elif mp.is_dir() and not any(mp.iterdir()):
            if not (REPO_DIR / rel).exists():
                mp.rmdir()

    # Ensure all files are hardlinked to the exact same inode
    for rel, sp in src_files.items():
        dp = WORKSPACE_MIRROR / rel
        dp.parent.mkdir(parents=True, exist_ok=True)
        if dp.exists():
            if os.stat(sp).st_ino != os.stat(dp).st_ino:
                dp.unlink()
                os.link(sp, dp)
        else:
            os.link(sp, dp)


def get_pending_changes():
    res = run(["git", "status", "--porcelain", "-uall"])
    changes = []
    for line in res.stdout.splitlines():
        if not line.strip():
            continue
        status = line[:2].strip() or "M"
        path = line[3:].strip().strip('"')
        changes.append((status, path))
    return changes


def remote_has_branch():
    res = run(["git", "ls-remote", "--heads", "origin", BRANCH], check=False)
    return res.returncode == 0 and bool(res.stdout.strip())


def main():
    parser = argparse.ArgumentParser(description="Upload updated files from Frameworks/ to GitHub")
    parser.add_argument("-m", "--message", help="Custom commit message")
    parser.add_argument("--dry-run", action="store_true", help="Show updated files without committing or pushing")
    parser.add_argument("--no-mirror", action="store_true", help="Skip Potassium workspace hardlink sync")
    args = parser.parse_args()

    print(f"=== Valkyrie GitHub Uploader ({REMOTE_URL}) ===")

    if not args.no_mirror:
        sync_workspace_hardlinks()

    ensure_git_repo()

    # Check changes without leaving staged state on dry-run
    changes = get_pending_changes()
    if not changes:
        print("[OK] Vše je aktuální — žádné nové ani upravené soubory k nahrání.")
        return 0

    print(f"\nNalezené změny ({len(changes)}):")
    for status, path in changes:
        tag = {"??": "ADD", "A": "ADD", "M": "UPD", "D": "DEL", "R": "REN"}.get(status, status)
        print(f"  [{tag}] {path}")

    if args.dry_run:
        print("\n[DRY-RUN] Nic nebylo commitnuto ani pushnuto.")
        return 0

    if remote_has_branch():
        has_head = run(["git", "rev-parse", "--verify", "HEAD"], check=False).returncode == 0
        if has_head:
            print("\n[SYNC] Stahuji případné změny z origin/main...")
            pull_res = run(["git", "pull", "--rebase", "--autostash", "origin", BRANCH], check=False)
            if pull_res.returncode != 0:
                print(pull_res.stderr)
                return 1

    run(["git", "add", "-A"])
    commit_msg = args.message or f"Update Frameworks ({len(changes)} files) - {datetime.now():%Y-%m-%d %H:%M}"
    print(f"\n[COMMIT] {commit_msg}")
    commit_res = run(["git", "commit", "-m", commit_msg], check=False)
    if commit_res.returncode != 0:
        print(commit_res.stdout)
        print(commit_res.stderr)
        return 1

    print(f"[PUSH] Odesílám na origin/{BRANCH}...")
    push_res = run(["git", "push", "-u", "origin", BRANCH], check=False)
    if push_res.returncode != 0:
        print(push_res.stdout)
        print(push_res.stderr)
        return 1

    print(f"\n[DONE] Úspěšně nahráno na {REMOTE_URL}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
