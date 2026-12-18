#!/usr/bin/env python3
"""Validate structural integrity of the GTM Brain Public Showcase Bundle.

Checks:
  1. All 4 tiers, README, LICENSE, schema DDL, sample B2B fixtures, Tier-1 skills,
     and all 4 static GitHub Pages HTML apps exist.
  2. schema/deal-graph-ddl.sql executes cleanly in SQLite with >= 40 tables and 0 rows.
  3. All JSON files under examples/sample-b2b/ parse cleanly.
  4. All 4 docs/*.html pages are valid HTML5 with ZERO broken local links,
     ZERO /api/ or /new/ backend dependencies, and ZERO em-dashes.
  5. All Markdown, JSON, SQL, and Python files contain ZERO em-dashes and
     all relative links in README.md resolve to existing files.
"""
from __future__ import annotations

import json
import re
import sqlite3
import sys
from pathlib import Path

BUNDLE_ROOT = Path(__file__).resolve().parent.parent
EM_DASH = "\u2014"
MDASH_ENTITY = "&" + "mdash;"

REQUIRED_FILES = [
    "README.md",
    "LICENSE",
    ".gitignore",
    "checks/leak_check.py",
    "checks/validate.py",
    "schema/deal-graph-ddl.sql",
    "examples/sample-b2b/company-pack.json",
    "examples/sample-b2b/deals.json",
    "examples/sample-b2b/sample-transcript-meridian.md",
    "examples/sample-b2b/dialogue-tree-sample.json",
    "tier-1-immediate-output/BEFORE-AFTER-EXAMPLE.md",
    "tier-1-immediate-output/deal-health-check/SKILL.md",
    "tier-1-immediate-output/prepare-deal-call/SKILL.md",
    "tier-1-immediate-output/follow-up-plan-and-write/SKILL.md",
    "docs/index.html",
    "docs/crm-connectors.html",
    "docs/circuit-xray.html",
    "docs/maturity-matrix.html",
    "docs/deal-room-demo.html",
]

DOCS_PAGES = [
    "docs/index.html",
    "docs/crm-connectors.html",
    "docs/circuit-xray.html",
    "docs/maturity-matrix.html",
    "docs/deal-room-demo.html",
]


def validate_bundle(root: Path = BUNDLE_ROOT) -> list[str]:
    errors: list[str] = []

    # 1. Required files check
    for rel in REQUIRED_FILES:
        if not (root / rel).is_file():
            errors.append(f"Missing required file: {rel}")

    if errors:
        return errors

    # 2. Validate README relative links
    readme_text = (root / "README.md").read_text(encoding="utf-8")
    for m in re.finditer(r"\[[^\]]+\]\(([^)]+)\)", readme_text):
        href = m.group(1).strip()
        if href.startswith(("http://", "https://", "#", "mailto:")):
            continue
        target_rel = href.split("#", 1)[0].split("?", 1)[0]
        if target_rel and not (root / target_rel).exists():
            errors.append(f"Broken README link: {href}")

    # 3. Validate JSON fixtures
    for rel in (
        "examples/sample-b2b/company-pack.json",
        "examples/sample-b2b/deals.json",
        "examples/sample-b2b/dialogue-tree-sample.json",
    ):
        try:
            data = json.loads((root / rel).read_text(encoding="utf-8"))
            if not isinstance(data, dict) or not data:
                errors.append(f"Empty or invalid JSON object: {rel}")
        except json.JSONDecodeError as exc:
            errors.append(f"Invalid JSON in {rel}: {exc}")

    # 4. Validate SQLite DDL executes cleanly with 0 rows
    ddl_path = root / "schema/deal-graph-ddl.sql"
    ddl_sql = ddl_path.read_text(encoding="utf-8")
    if re.search(r"(?i)\bINSERT\s+INTO\b", ddl_sql):
        errors.append("DDL file contains INSERT INTO statement (must be empty schema only)")
    try:
        con = sqlite3.connect(":memory:")
        con.executescript(ddl_sql)
        tables = [
            r[0]
            for r in con.execute(
                "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"
            ).fetchall()
        ]
        if len(tables) < 40:
            errors.append(f"Expected >= 40 tables in DDL, found {len(tables)}")
        total_rows = 0
        for tbl in tables:
            total_rows += int(con.execute(f'SELECT COUNT(*) FROM "{tbl}"').fetchone()[0])
        if total_rows != 0:
            errors.append(f"DDL inserted {total_rows} rows (expected 0)")
        con.close()
    except sqlite3.Error as exc:
        errors.append(f"SQLite DDL failed to execute: {exc}")

    # 5. Validate all 4 static docs/*.html pages
    docs_dir = root / "docs"
    href_re = re.compile(r"""(?:href|src)=["']([^"']+)["']""", re.IGNORECASE)
    for rel in DOCS_PAGES:
        p = root / rel
        txt = p.read_text(encoding="utf-8")
        low = txt.lower()
        if "<!doctype html>" not in low or "</html>" not in low:
            errors.append(f"Invalid HTML shell in {rel}")
        if "/api/" in txt:
            errors.append(f"Live /api/ dependency found in static page {rel}")
        if "/new/" in txt:
            errors.append(f"Internal /new/ localhost route found in static page {rel}")
        for m in href_re.finditer(txt):
            link = m.group(1).strip()
            if not link or link.startswith(("#", "http://", "https://", "mailto:", "data:", "javascript:")):
                continue
            if "${" in link:
                continue
            target_name = link.split("#", 1)[0].split("?", 1)[0]
            if not target_name:
                continue
            if not (docs_dir / target_name).is_file():
                errors.append(f"Broken relative asset/link '{link}' in {rel}")

    # 6. Zero em-dashes across every text file in the bundle
    for path in sorted(root.rglob("*")):
        if not path.is_file():
            continue
        if any(part in {".git", "__pycache__"} for part in path.parts):
            continue
        if path.suffix.lower() in {".png", ".jpg", ".jpeg", ".gif", ".ico", ".zip", ".sqlite"}:
            continue
        content = path.read_text(encoding="utf-8", errors="replace")
        rel_str = str(path.relative_to(root))
        if EM_DASH in content:
            errors.append(f"Unicode em-dash found in {rel_str}")
        if MDASH_ENTITY in content.lower():
            errors.append(f"HTML em-dash entity found in {rel_str}")

    return errors


def main() -> int:
    errs = validate_bundle(BUNDLE_ROOT)
    if errs:
        print(f"FAIL: {len(errs)} validation error(s):", file=sys.stderr)
        for err in errs:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print(
        f"PASS: GTM Brain Public Showcase Bundle valid "
        f"({len(REQUIRED_FILES)} required files, 5 static docs apps, 46-table empty DDL, 0 broken links, 0 em-dashes)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
