#!/usr/bin/env python3
"""Validate a sealed ARCHITECTURE.md handoff produced by astro-architecture-extract."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple


REQUIRED_SECTIONS: List[Tuple[str, str]] = [
    ("site-overview", r"^site\s+overview(?:\s*&\s*rendering\s+strategy)?$"),
    ("pages-routes-layouts", r"^pages,\s*routes(?:\s*&\s*layouts)?$"),
    (
        "components",
        r"^(?:astro\s*&\s*)?react\s+components(?:\s*&\s*islands)?$|^astro\s*&\s*react\s+components$",
    ),
    ("content-collections", r"^content\s+collections(?:\s*&\s*data\s+model)?$"),
    ("multilanguage", r"^(?:multilanguage|i18n)(?:\s*&\s*i18n)?(?:\s+support)?$"),
    ("navigation-integrations", r"^navigation,\s*forms(?:\s*&\s*integrations)?$"),
    (
        "directory-build-order",
        r"^(?:recommended\s+)?directory\s+structure(?:\s*&\s*build\s+order)?$",
    ),
    ("source-inventory", r"^source\s+inventory(?:\s*&\s*provenance)?$"),
    ("conflicts", r"^conflicts(?:,\s*inferred\s+decisions\s*&\s*open\s+gaps)?$"),
    ("architecture-health", r"^architecture\s+health(?:\s*&\s*impeccable\s+notes)?$"),
    ("verification-ledger", r"^verification(?:\s*&\s*check)?\s+ledger$"),
    ("handoff-seal", r"^handoff\s+seal$"),
]

CORE_LEDGER_CHECKS = (
    "code-structure",
    "browser-inspection",
    "stitch-mcp",
    "impeccable",
)

VALID_LEDGER_STATUSES = {"pass", "warn", "not-run", "fail"}
PLACEHOLDER_PATTERN = re.compile(r"\{\{[^}]+\}\}")
TODO_PATTERN = re.compile(r"\b(?:TODO|TBD)\b")
HEADING_PATTERN = re.compile(r"^##\s+(?:\d+\.\s+)?(.+?)\s*$", re.MULTILINE)
COMPONENT_FENCE_PATTERN = re.compile(
    r"```(?:tsx|jsx|astro)\b[\s\S]*?(?:export\s+(?:default\s+)?function|Astro\.props)[\s\S]*?```",
    re.IGNORECASE,
)


def parse_sections(text: str) -> Dict[str, str]:
    """Split markdown text into level-2 (##) sections keyed by normalized title."""
    matches = list(HEADING_PATTERN.finditer(text))
    sections: Dict[str, str] = {}
    for idx, match in enumerate(matches):
        title = match.group(1).strip()
        start = match.end()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(text)
        sections[title] = text[start:end].strip()
    return sections


def normalize_heading(title: str) -> str:
    return re.sub(r"\s+", " ", title.strip().lower())


def match_required_sections(
    sections: Dict[str, str],
) -> Tuple[Dict[str, str], List[str], List[str]]:
    """Return matched section->body map, missing section ids, and empty section ids."""
    normalized = {normalize_heading(k): v for k, v in sections.items()}
    matched: Dict[str, str] = {}
    missing: List[str] = []
    empty: List[str] = []

    for section_id, pattern in REQUIRED_SECTIONS:
        regex = re.compile(pattern, re.IGNORECASE)
        found_body = None
        for norm_title, body in normalized.items():
            if regex.fullmatch(norm_title):
                found_body = body
                break
        if found_body is None:
            missing.append(section_id)
        else:
            matched[section_id] = found_body
            if not found_body.strip():
                empty.append(section_id)
    return matched, missing, empty


def parse_ledger(body: str) -> Dict[str, str]:
    """Parse Markdown table rows in Verification & Check Ledger into check->status."""
    statuses: Dict[str, str] = {}
    for line in body.splitlines():
        stripped = line.strip()
        if not stripped.startswith("|"):
            continue
        cells = [cell.strip().strip("`").lower() for cell in stripped.strip("|").split("|")]
        if len(cells) < 2:
            continue
        check_name, status = cells[0], cells[1]
        if check_name in {"check", "---", ""} or set(check_name) <= {"-", ":"}:
            continue
        if set(status) <= {"-", ":"}:
            continue
        statuses[check_name] = status
    return statuses


def validate_architecture_handoff(path: Path, strict: bool = False) -> Dict[str, object]:
    """Validate a sealed ARCHITECTURE.md file and return a structured result dictionary."""
    errors: List[str] = []
    warnings: List[str] = []
    ledger_statuses: Dict[str, str] = {}
    seal_status = "MISSING"

    if not path.is_file():
        errors.append(f"ARCHITECTURE.md file not found: {path}")
        return {
            "path": str(path),
            "status": "fail",
            "errors": errors,
            "warnings": warnings,
            "ledger_statuses": ledger_statuses,
            "seal": seal_status,
        }

    try:
        text = path.read_text(encoding="utf-8")
    except OSError as exc:
        errors.append(f"Cannot read ARCHITECTURE.md: {exc}")
        return {
            "path": str(path),
            "status": "fail",
            "errors": errors,
            "warnings": warnings,
            "ledger_statuses": ledger_statuses,
            "seal": seal_status,
        }

    if not text.strip():
        errors.append("ARCHITECTURE.md is empty")

    placeholders = PLACEHOLDER_PATTERN.findall(text)
    if placeholders:
        errors.append(
            f"Unresolved template placeholders found ({len(placeholders)}): {', '.join(placeholders[:5])}"
        )

    todos = TODO_PATTERN.findall(text)
    if todos:
        errors.append(f"Unresolved TODO/TBD markers found ({len(todos)})")

    sections = parse_sections(text)
    matched, missing, empty = match_required_sections(sections)

    for section_id in missing:
        errors.append(f"Missing required section: {section_id}")
    for section_id in empty:
        errors.append(f"Required section has no content: {section_id}")

    ledger_body = matched.get("verification-ledger", "")
    if ledger_body:
        ledger_statuses = parse_ledger(ledger_body)
        if not ledger_statuses:
            errors.append("Verification & Check Ledger must contain a Markdown status table")
        for check_name, status in ledger_statuses.items():
            if status not in VALID_LEDGER_STATUSES:
                errors.append(
                    f"Ledger check '{check_name}' has invalid status '{status}' "
                    f"(expected one of: {', '.join(sorted(VALID_LEDGER_STATUSES))})"
                )
        for core_check in CORE_LEDGER_CHECKS:
            if core_check not in ledger_statuses:
                warnings.append(
                    f"Ledger omits '{core_check}' (report unavailable checks explicitly as not-run)"
                )

    seal_body = matched.get("handoff-seal", "")
    if seal_body:
        if re.search(r"\*\*Status:\*\*\s*SEALED\b|Status:\s*SEALED\b", seal_body, re.IGNORECASE):
            seal_status = "SEALED"
        elif re.search(
            r"\*\*Status:\*\*\s*(DRAFT|UNSEALED)\b|Status:\s*(DRAFT|UNSEALED)\b",
            seal_body,
            re.IGNORECASE,
        ):
            seal_status = "UNSEALED"
            errors.append("Handoff Seal status is not SEALED")
        else:
            seal_status = "UNSPECIFIED"
            errors.append("Handoff Seal must explicitly declare 'Status: SEALED'")

        if not re.search(r"Astro\s*\+\s*React\s+Website\s+Architecture\s+Only", seal_body, re.IGNORECASE):
            warnings.append(
                "Handoff Seal should state 'Scope: Astro + React Website Architecture Only'"
            )

    if COMPONENT_FENCE_PATTERN.search(text):
        warnings.append(
            "Detected full React/Astro component implementation code fence inside ARCHITECTURE.md; "
            "keep ARCHITECTURE.md structural rather than full component source"
        )

    if strict and warnings:
        errors.extend(f"[strict] {w}" for w in warnings)
        warnings = []

    status = "pass" if not errors else "fail"
    return {
        "path": str(path),
        "status": status,
        "errors": errors,
        "warnings": warnings,
        "ledger_statuses": ledger_statuses,
        "seal": seal_status,
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Validate a sealed ARCHITECTURE.md handoff produced by astro-architecture-extract."
    )
    parser.add_argument(
        "architecture_md",
        nargs="?",
        default="ARCHITECTURE.md",
        help="Path to ARCHITECTURE.md (default: ./ARCHITECTURE.md)",
    )
    parser.add_argument(
        "--strict",
        action="store_true",
        help="Promote warnings (such as omitted core ledger checks or scope advisories) to errors",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        help="Emit validation result as JSON",
    )
    return parser


def main() -> int:
    args = build_parser().parse_args()
    result = validate_architecture_handoff(Path(args.architecture_md), strict=args.strict)

    if args.json:
        print(json.dumps(result, indent=2))
    else:
        print(f"Checking ARCHITECTURE.md handoff: {result['path']}")
        print(f"Seal: {result['seal']}")
        for warning in result["warnings"]:
            print(f"WARN: {warning}")
        for error in result["errors"]:
            print(f"ERROR: {error}")
        print(
            f"RESULT: {result['status'].upper()} "
            f"({len(result['errors'])} error(s), {len(result['warnings'])} warning(s))"
        )

    return 0 if result["status"] == "pass" else 1


if __name__ == "__main__":
    sys.exit(main())
