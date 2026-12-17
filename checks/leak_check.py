#!/usr/bin/env python3
"""Standalone pre-commit and public-export privacy leak firewall.

Scans a target directory/file (--target) or git staged files (--staged) against:
  1. An external private denylist kept outside any Git repository
     (default: ~/.config/gtm-public-guard/denylist.txt or $GTM_PUBLIC_GUARD_DENYLIST).
  2. Built-in generic secret, OAuth/API token, CRM record URL, and non-example email checks.
  3. Built-in zero em-dash policy check.

Fails CLOSED (exit code 1) if:
  - The external denylist file is missing, unreadable, or contains zero active rules.
  - Any blocked term, regex, secret, real email address, or em-dash is detected.

Zero private company, customer, or colleague terms live inside this script.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Iterable

DEFAULT_DENYLIST_PATH = Path.home() / ".config" / "gtm-public-guard" / "denylist.txt"
ENV_DENYLIST_VAR = "GTM_PUBLIC_GUARD_DENYLIST"

EM_DASH_CHAR = "\u2014"
EM_DASH_ENTITY = "&" + "mdash;"

SKIP_DIRS = {
    ".git",
    "__pycache__",
    ".pytest_cache",
    ".mypy_cache",
    "node_modules",
    ".venv",
    "venv",
}

BINARY_EXTENSIONS = {
    ".png",
    ".jpg",
    ".jpeg",
    ".gif",
    ".webp",
    ".ico",
    ".pdf",
    ".zip",
    ".gz",
    ".tar",
    ".sqlite",
    ".sqlite3",
    ".db",
    ".woff",
    ".woff2",
    ".ttf",
    ".otf",
    ".eot",
    ".mp4",
    ".mov",
    ".mp3",
    ".wav",
    ".pyc",
    ".so",
    ".dylib",
}

# Built-in generic security patterns (zero employer-specific terms)
BUILTIN_SECRET_PATTERNS: tuple[tuple[str, re.Pattern[str]], ...] = (
    ("github_token", re.compile(r"\b(?:ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b")),
    ("anthropic_key", re.compile(r"\bsk-ant-[A-Za-z0-9_-]{20,}\b")),
    ("openai_key", re.compile(r"\bsk-proj-[A-Za-z0-9_-]{20,}\b")),
    ("slack_token", re.compile(r"\bxox[baprs]-[A-Za-z0-9-]{10,}\b")),
    ("google_api_key", re.compile(r"\bAIza[0-9A-Za-z_-]{35}\b")),
    ("aws_access_key", re.compile(r"\bAKIA[0-9A-Z]{16}\b")),
    ("crm_pat_token", re.compile(r"\bpat-(?:na1|eu1)-[0-9a-f-]{20,}\b", re.IGNORECASE)),
    ("private_key_block", re.compile(r"-----BEGIN (?:RSA |EC |DSA |OPENSSH |PGP )?PRIVATE KEY-----")),
    (
        "oauth_or_api_secret_assignment",
        re.compile(
            r"(?:oauth_token|access_token|refresh_token|api_key|api_secret|client_secret|bearer_token)"
            r"\s*[:=]\s*[\"'][A-Za-z0-9._/+=-]{24,}[\"']",
            re.IGNORECASE,
        ),
    ),
    (
        "crm_record_url",
        re.compile(r"https?://app(?:-eu1)?\.hubspot\.com/contacts/\d+", re.IGNORECASE),
    ),
)

EMAIL_REGEX = re.compile(
    r"(?<![A-Za-z0-9._%+-])([A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,})(?![A-Za-z0-9._%+-])"
)

NON_EMAIL_TLDS = {
    "png",
    "svg",
    "jpg",
    "jpeg",
    "gif",
    "webp",
    "css",
    "js",
    "mjs",
    "json",
    "html",
    "htm",
    "md",
    "py",
    "sql",
    "txt",
    "yaml",
    "yml",
    "toml",
    "xml",
    "map",
    "lock",
}

DEFAULT_SAFE_EMAIL_DOMAINS = {
    "example.com",
    "example.org",
    "example.net",
    "users.noreply.github.com",
}


@dataclass(frozen=True)
class LeakFinding:
    file: str
    line: int
    kind: str
    rule: str
    snippet: str


@dataclass(frozen=True)
class DenylistConfig:
    path: Path
    terms: tuple[str, ...]
    words: tuple[tuple[str, re.Pattern[str]], ...]
    regexes: tuple[tuple[str, re.Pattern[str]], ...]
    allowed_email_domains: frozenset[str]

    @property
    def rule_count(self) -> int:
        return len(self.terms) + len(self.words) + len(self.regexes)


def resolve_denylist_path(explicit: str | Path | None = None) -> Path:
    if explicit:
        return Path(explicit).expanduser()
    env_val = os.environ.get(ENV_DENYLIST_VAR, "").strip()
    if env_val:
        return Path(env_val).expanduser()
    return DEFAULT_DENYLIST_PATH


def load_denylist(path: Path) -> DenylistConfig:
    if not path.is_file():
        raise FileNotFoundError(
            f"External denylist missing (fail-closed): {path}. "
            "Create this file outside any Git repository with one blocked term per line."
        )
    terms: list[str] = []
    words: list[tuple[str, re.Pattern[str]]] = []
    regexes: list[tuple[str, re.Pattern[str]]] = []
    allowed_domains: set[str] = set(DEFAULT_SAFE_EMAIL_DOMAINS)

    raw_lines = path.read_text(encoding="utf-8").splitlines()
    for idx, raw in enumerate(raw_lines, start=1):
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        lower = line.lower()
        if lower.startswith("allow_email_domain:"):
            dom = line.split(":", 1)[1].strip().lower()
            if dom:
                allowed_domains.add(dom)
        elif lower.startswith("word:"):
            val = line.split(":", 1)[1].strip()
            if val:
                words.append((val, re.compile(r"\b" + re.escape(val) + r"\b", re.IGNORECASE)))
        elif lower.startswith("regex:"):
            val = line.split(":", 1)[1].strip()
            if val:
                try:
                    regexes.append((val, re.compile(val, re.IGNORECASE)))
                except re.error as exc:
                    raise ValueError(f"Invalid regex at {path}:{idx}: {exc}") from exc
        elif lower.startswith("term:"):
            val = line.split(":", 1)[1].strip().lower()
            if val:
                terms.append(val)
        else:
            terms.append(line.lower())

    cfg = DenylistConfig(
        path=path,
        terms=tuple(terms),
        words=tuple(words),
        regexes=tuple(regexes),
        allowed_email_domains=frozenset(allowed_domains),
    )
    if cfg.rule_count == 0:
        raise ValueError(
            f"External denylist at {path} contains zero active rules (fail-closed)."
        )
    return cfg


def _is_binary_file(path: Path) -> bool:
    if path.suffix.lower() in BINARY_EXTENSIONS:
        return True
    try:
        chunk = path.read_bytes()[:4096]
    except OSError:
        return True
    return b"\x00" in chunk


def _is_allowed_email(email: str, allowed_domains: frozenset[str]) -> bool:
    if "@" not in email:
        return True
    domain = email.rsplit("@", 1)[1].strip().lower()
    tld = domain.rsplit(".", 1)[-1] if "." in domain else ""
    if tld in NON_EMAIL_TLDS:
        return True
    if domain in allowed_domains:
        return True
    if domain.endswith(".example") or domain.endswith(".invalid") or domain.endswith(".test"):
        return True
    return False


def _clean_snippet(line: str, max_len: int = 120) -> str:
    compact = " ".join(line.strip().split())
    if len(compact) <= max_len:
        return compact
    return compact[: max_len - 3] + "..."


def scan_text(
    text: str,
    rel_path: str,
    denylist: DenylistConfig,
    check_em_dash: bool = True,
) -> list[LeakFinding]:
    findings: list[LeakFinding] = []
    lines = text.splitlines()
    for line_no, line in enumerate(lines, start=1):
        low = line.lower()

        # 1. Zero em-dash policy
        if check_em_dash:
            if EM_DASH_CHAR in line:
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="em_dash",
                        rule="unicode_em_dash",
                        snippet=_clean_snippet(line),
                    )
                )
            if EM_DASH_ENTITY in low:
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="em_dash",
                        rule="html_em_dash_entity",
                        snippet=_clean_snippet(line),
                    )
                )

        # 2. Denylist plain substring terms
        for term in denylist.terms:
            if term in low:
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="denylist_term",
                        rule=term,
                        snippet=_clean_snippet(line),
                    )
                )

        # 3. Denylist whole-word rules
        for word_label, pattern in denylist.words:
            if pattern.search(line):
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="denylist_word",
                        rule=word_label,
                        snippet=_clean_snippet(line),
                    )
                )

        # 4. Denylist regex rules
        for regex_label, pattern in denylist.regexes:
            if pattern.search(line):
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="denylist_regex",
                        rule=regex_label,
                        snippet=_clean_snippet(line),
                    )
                )

        # 5. Built-in generic secrets and CRM URLs
        for sec_name, pattern in BUILTIN_SECRET_PATTERNS:
            if pattern.search(line):
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="secret_pattern",
                        rule=sec_name,
                        snippet=_clean_snippet(line),
                    )
                )

        # 6. Non-example real email addresses
        for match in EMAIL_REGEX.finditer(line):
            email = match.group(1)
            if not _is_allowed_email(email, denylist.allowed_email_domains):
                findings.append(
                    LeakFinding(
                        file=rel_path,
                        line=line_no,
                        kind="real_email",
                        rule=email,
                        snippet=_clean_snippet(line),
                    )
                )

    return findings


def iter_target_files(target: Path) -> Iterable[Path]:
    if target.is_file():
        yield target
        return
    if not target.is_dir():
        raise FileNotFoundError(f"Scan target does not exist: {target}")
    for root, dirs, files in os.walk(target):
        dirs[:] = sorted(d for d in dirs if d not in SKIP_DIRS)
        for name in sorted(files):
            if name == ".DS_Store":
                continue
            yield Path(root) / name


def get_staged_files(repo: Path) -> list[Path]:
    proc = subprocess.run(
        ["git", "-C", str(repo), "diff", "--cached", "--name-only", "--diff-filter=ACMR"],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"git diff --cached failed: {proc.stderr.strip()}")
    paths: list[Path] = []
    for line in proc.stdout.splitlines():
        rel = line.strip()
        if not rel:
            continue
        full = repo / rel
        if full.is_file():
            paths.append(full)
    return paths


def scan_paths(
    files: Iterable[Path],
    base_dir: Path,
    denylist: DenylistConfig,
    check_em_dash: bool = True,
) -> tuple[int, list[LeakFinding]]:
    scanned = 0
    all_findings: list[LeakFinding] = []
    for path in files:
        if not path.is_file() or _is_binary_file(path):
            continue
        try:
            text = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        scanned += 1
        try:
            rel = str(path.resolve().relative_to(base_dir.resolve()))
        except ValueError:
            rel = str(path)
        all_findings.extend(scan_text(text, rel, denylist, check_em_dash=check_em_dash))
    return scanned, all_findings


def scan_target(
    target: Path,
    denylist_path: Path | None = None,
    check_em_dash: bool = True,
) -> dict[str, object]:
    resolved_deny = resolve_denylist_path(denylist_path)
    cfg = load_denylist(resolved_deny)
    base_dir = target if target.is_dir() else target.parent
    scanned, findings = scan_paths(
        iter_target_files(target),
        base_dir=base_dir,
        denylist=cfg,
        check_em_dash=check_em_dash,
    )
    em_dash_hits = sum(1 for f in findings if f.kind == "em_dash")
    leak_hits = len(findings) - em_dash_hits
    return {
        "ok": len(findings) == 0,
        "target": str(target),
        "denylist_path": str(cfg.path),
        "denylist_rules": cfg.rule_count,
        "files_scanned": scanned,
        "total_findings": len(findings),
        "leak_findings": leak_hits,
        "em_dash_findings": em_dash_hits,
        "findings": [asdict(f) for f in findings],
    }


def scan_staged(
    repo: Path,
    denylist_path: Path | None = None,
    check_em_dash: bool = True,
) -> dict[str, object]:
    resolved_deny = resolve_denylist_path(denylist_path)
    cfg = load_denylist(resolved_deny)
    staged = get_staged_files(repo)
    scanned, findings = scan_paths(
        staged,
        base_dir=repo,
        denylist=cfg,
        check_em_dash=check_em_dash,
    )
    em_dash_hits = sum(1 for f in findings if f.kind == "em_dash")
    leak_hits = len(findings) - em_dash_hits
    return {
        "ok": len(findings) == 0,
        "mode": "staged",
        "repo": str(repo),
        "denylist_path": str(cfg.path),
        "denylist_rules": cfg.rule_count,
        "files_scanned": scanned,
        "total_findings": len(findings),
        "leak_findings": leak_hits,
        "em_dash_findings": em_dash_hits,
        "findings": [asdict(f) for f in findings],
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Fail-closed privacy leak & em-dash firewall for public exports and pre-commit hooks."
    )
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--target", type=Path, help="Directory or file to scan recursively.")
    group.add_argument("--staged", action="store_true", help="Scan git staged files (pre-commit mode).")
    parser.add_argument("--repo", type=Path, default=Path.cwd(), help="Git repository path for --staged.")
    parser.add_argument(
        "--denylist",
        type=Path,
        default=None,
        help="Override external denylist path (default: ~/.config/gtm-public-guard/denylist.txt).",
    )
    parser.add_argument("--json", action="store_true", help="Emit JSON summary to stdout.")
    args = parser.parse_args(argv)

    try:
        if args.staged:
            report = scan_staged(args.repo, denylist_path=args.denylist)
        else:
            report = scan_target(args.target, denylist_path=args.denylist)
    except Exception as exc:
        if args.json:
            print(json.dumps({"ok": False, "error": str(exc)}, indent=2))
        else:
            print(f"FAIL (fail-closed): {exc}", file=sys.stderr)
        return 1

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        status = "PASS" if report["ok"] else "FAIL"
        print(
            f"{status}: scanned {report['files_scanned']} files "
            f"({report['denylist_rules']} denylist rules) | "
            f"leaks={report['leak_findings']} em_dashes={report['em_dash_findings']}"
        )
        for item in report["findings"][:50]:
            print(
                f"  [{item['kind']}] {item['file']}:{item['line']} "
                f"(rule={item['rule']}): {item['snippet']}"
            )
        if len(report["findings"]) > 50:
            print(f"  ... and {len(report['findings']) - 50} more findings")

    return 0 if report["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
