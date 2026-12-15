#!/usr/bin/env python3
"""MetaNotes Stage 1 compatibility spike.

This intentionally uses the installed Numbers app as the writer. It never
mutates the source template or source CSV files. The generated Numbers and
CSV files are written under spike/results/ for inspection.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import re
import shutil
import subprocess
import sys
from collections import defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
BRIEF = ROOT / "Brief"
DEFAULT_TEMPLATE = BRIEF / "Shot Log Template.numbers"
DEFAULT_METADATA = sorted((BRIEF / "OCF Metadata").glob("*.csv"))
DEFAULT_RESULTS = ROOT / "spike" / "results"

TARGET_HEADERS = [
    "Clip Name or Filename",
    "Timecode For Matching",
    "Clip Name Suffix",
    "Scene",
    "Take",
    "Note 1",
    "Note 2",
    "Keyword",
    "Favorite",
    "Reject",
    "Camera Angle",
    "Camera Name",
    "Parent Role",
    "Subrole",
    "Q",
    "VFX",
    "VisualQC",
    "Manufacturer",
    "Lens Model",
    "Native Resolution",
    "White Balance",
    "Shutter",
    "Shutter Angle",
    "Sensor FPS",
    "Native ISO",
    "ND Filter",
    "Focal Length",
    "T-Stop",
    "Focus Distance",
    "F-Stop",
    "Camera Tilt Angle",
    "Camera Roll Angle",
]

SOURCE_TO_TARGET = {
    "Name": "Clip Name or Filename",
    "Recorder Model": "Manufacturer",
    "Lens Model": "Lens Model",
    "Resolution": "Native Resolution",
    "WB (clip)": "White Balance",
    "Shutter": "Shutter",
    "Shutter Angle": "Shutter Angle",
    "Sensor FPS": "Sensor FPS",
    "EI/ISO (clip)": "Native ISO",
    "ND Filter": "ND Filter",
    "Focal Length": "Focal Length",
    "T-Stop": "T-Stop",
    "Focus Distance": "Focus Distance",
    "Camera Tilt [°]": "Camera Tilt Angle",
    "Camera Roll [°]": "Camera Roll Angle",
}

CLIP_PATTERN = re.compile(
    r"^(?P<camera>[A-Za-z])_?(?P<roll>\d+)_?C_?(?P<clip>\d+)",
    re.IGNORECASE,
)


class SpikeError(RuntimeError):
    pass


def apple_string(value: str) -> str:
    """Encode a string for an AppleScript string literal."""

    escaped = (
        value.replace("\\", "\\\\")
        .replace('"', '\\"')
        .replace("\r", "\\r")
        .replace("\n", "\\n")
    )
    return f'"{escaped}"'


def apple_path(path: Path) -> str:
    return f"POSIX file {apple_string(str(path))}"


def run_osascript(script: str, timeout: int = 240) -> str:
    result = subprocess.run(
        ["osascript", "-"],
        input=script,
        text=True,
        capture_output=True,
        timeout=timeout,
        check=False,
    )
    if result.returncode != 0:
        detail = (result.stdout + result.stderr).strip()
        raise SpikeError(f"osascript failed ({result.returncode}): {detail}")
    return (result.stdout + result.stderr).strip()


def numbers_version() -> str:
    script = 'tell application "Numbers" to get version'
    try:
        return run_osascript(script, timeout=30).splitlines()[-1].strip()
    except SpikeError as exc:
        raise SpikeError(
            "Numbers preflight failed. Numbers may be unavailable, not installed, "
            "or MetaNotes may not have Automation permission to control it. "
            "Open Numbers once and allow the macOS Automation prompt, then retry."
        ) from exc


def load_sources(paths: list[Path]) -> list[dict[str, str]]:
    rows: list[dict[str, str]] = []
    required_headers = set(SOURCE_TO_TARGET)
    for path in paths:
        with path.open(newline="", encoding="utf-8-sig") as handle:
            reader = csv.DictReader(handle)
            headers = set(reader.fieldnames or [])
            missing = sorted(required_headers - headers)
            if missing:
                raise SpikeError(f"{path.name}: missing source headers: {missing}")
            for row_number, row in enumerate(reader, start=2):
                row["__source_file"] = path.name
                row["__source_row"] = str(row_number)
                rows.append(row)
    return rows


def sort_key(row: dict[str, str]) -> tuple[str, int, int, str]:
    clip_name = row.get("Name", "")
    match = CLIP_PATTERN.match(clip_name)
    if not match:
        raise SpikeError(
            f"Cannot parse camera/roll/clip from {clip_name!r} "
            f"({row.get('__source_file')} row {row.get('__source_row')})"
        )
    return (
        match.group("camera").upper(),
        int(match.group("roll")),
        int(match.group("clip")),
        clip_name,
    )


def ensure_unique_clip_names(rows: list[dict[str, str]]) -> None:
    occurrences: defaultdict[str, list[str]] = defaultdict(list)
    for row in rows:
        occurrences[row.get("Name", "")].append(
            f"{row.get('__source_file')}:{row.get('__source_row')}"
        )
    duplicates = {name: locations for name, locations in occurrences.items() if len(locations) > 1}
    if duplicates:
        details = "; ".join(f"{name}: {locations}" for name, locations in sorted(duplicates.items()))
        raise SpikeError(f"Duplicate full clip name detected: {details}")


def build_expected_rows(source_rows: list[dict[str, str]], q_value: str) -> list[dict[str, str]]:
    ensure_unique_clip_names(source_rows)
    ordered = sorted(source_rows, key=sort_key)
    expected: list[dict[str, str]] = []
    for source in ordered:
        match = CLIP_PATTERN.match(source["Name"])
        assert match is not None
        camera = match.group("camera").upper()
        target = {header: "" for header in TARGET_HEADERS}
        for source_header, target_header in SOURCE_TO_TARGET.items():
            target[target_header] = source.get(source_header, "")
        target["Camera Angle"] = camera
        target["Camera Name"] = camera
        target["Q"] = q_value
        expected.append(target)
    return expected


def target_rows_as_applescript(rows: list[dict[str, str]]) -> list[str]:
    assignments: list[str] = []
    column_numbers = {header: index + 1 for index, header in enumerate(TARGET_HEADERS)}
    for row_number, row in enumerate(rows, start=3):
        populated = [
            (column_numbers[header], value)
            for header, value in row.items()
            if value != ""
        ]
        if not populated:
            continue
        references = ", ".join(
            f"value of cell {column} of row {row_number} of targetTable"
            for column, _ in populated
        )
        values = ", ".join(apple_string(value) for _, value in populated)
        assignments.append(f"  set {{{references}}} to {{{values}}}")
    return assignments


def write_numbers_copy(
    template_path: Path,
    numbers_path: Path,
    csv_path: Path,
    expected_rows: list[dict[str, str]],
) -> None:
    numbers_path.parent.mkdir(parents=True, exist_ok=True)
    if numbers_path.exists():
        numbers_path.unlink()
    if csv_path.exists():
        csv_path.unlink()
    shutil.copy2(template_path, numbers_path)

    assignments = "\n".join(target_rows_as_applescript(expected_rows))
    expected_headers = ",".join(apple_string(header) for header in TARGET_HEADERS)
    script = f'''\
set numbersPath to {apple_path(numbers_path)}
set csvPath to {apple_path(csv_path)}
set expectedTitle to {apple_string("Shot Notes X Shot Log v4")}
set expectedHeaders to {{{expected_headers}}}
set expectedDataRows to {len(expected_rows)}

tell application "Numbers"
  open numbersPath
  delay 1
  set docRef to document "{numbers_path.name}"
  set targetTable to missing value
  repeat with sh in sheets of docRef
    repeat with tb in tables of sh
      try
        if (row count of tb) ≥ 2 and (value of cell 1 of row 2 of tb as text) is "Clip Name or Filename" then
          set targetTable to tb
          exit repeat
        end if
      end try
    end repeat
    if targetTable is not missing value then exit repeat
  end repeat
  if targetTable is missing value then error "Could not find a Shot Log table by header"
  if (value of cell 1 of row 1 of targetTable as text) is not expectedTitle then error "Unexpected title row"
  if (column count of targetTable) is not (count of expectedHeaders) then error "Unexpected template column count"
  repeat with headerIndex from 1 to (count of expectedHeaders)
    if (value of cell headerIndex of row 2 of targetTable as text) is not (item headerIndex of expectedHeaders) then
      error "Unexpected template header at column " & headerIndex
    end if
  end repeat
  if (row count of targetTable) > (expectedDataRows + 2) then error "Template has more data rows than expected"
  repeat while (row count of targetTable) < (expectedDataRows + 2)
    set currentRowCount to row count of targetTable
    add row below row currentRowCount of targetTable
  end repeat
  clear range ("A3:AF" & (expectedDataRows + 2)) of targetTable
  set format of range ("A3:AF" & (expectedDataRows + 2)) of targetTable to text
{assignments}
  save docRef
  export docRef to csvPath as CSV
  close docRef saving yes
end tell
'''
    run_osascript(script)


def inspect_numbers(numbers_path: Path) -> dict[str, object]:
    script = f'''\
set numbersPath to {apple_path(numbers_path)}
tell application "Numbers"
  open numbersPath
  delay 1
  set docRef to document "{numbers_path.name}"
  set targetTable to missing value
  repeat with sh in sheets of docRef
    repeat with tb in tables of sh
      try
        if (row count of tb) ≥ 2 and (value of cell 1 of row 2 of tb as text) is "Clip Name or Filename" then
          set targetTable to tb
          exit repeat
        end if
      end try
    end repeat
    if targetTable is not missing value then exit repeat
  end repeat
  if targetTable is missing value then error "Could not find a Shot Log table by header"
  set resultText to "rows=" & (row count of targetTable) & "|cols=" & (column count of targetTable) & "|title=" & (value of cell 1 of row 1 of targetTable as text) & "|first=" & (value of cell 1 of row 3 of targetTable as text) & "|last=" & (value of cell 1 of row (row count of targetTable) of targetTable as text)
  close docRef saving no
  return resultText
end tell
'''
    raw = run_osascript(script, timeout=120)
    line = raw.splitlines()[-1]
    parsed: dict[str, object] = {}
    for part in line.split("|"):
        key, value = part.split("=", 1)
        parsed[key] = int(value) if key in {"rows", "cols"} else value
    return parsed


def read_exported_csv(csv_path: Path) -> tuple[str, list[str], list[dict[str, str]]]:
    with csv_path.open(newline="", encoding="utf-8-sig") as handle:
        reader = csv.reader(handle)
        try:
            title_row = next(reader)
            headers = next(reader)
        except StopIteration as exc:
            raise SpikeError("Exported CSV is missing title or header row") from exc
        rows = []
        for row_number, row in enumerate(reader, start=3):
            if len(row) != len(headers):
                raise SpikeError(f"Exported CSV row {row_number} has {len(row)} cells; expected {len(headers)}")
            rows.append(dict(zip(headers, row)))
    title = title_row[0] if title_row else ""
    return title, headers, rows


def canonical_hash(headers: list[str], rows: list[dict[str, str]]) -> str:
    payload = [[row.get(header, "") for header in headers] for row in rows]
    encoded = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def compare_rows(expected: list[dict[str, str]], actual: list[dict[str, str]]) -> list[str]:
    issues: list[str] = []
    if len(expected) != len(actual):
        issues.append(f"row count mismatch: expected {len(expected)}, got {len(actual)}")
        return issues
    for row_index, (expected_row, actual_row) in enumerate(zip(expected, actual), start=3):
        for header in TARGET_HEADERS:
            expected_value = expected_row.get(header, "")
            actual_value = actual_row.get(header, "")
            if expected_value != actual_value:
                issues.append(
                    f"row {row_index} column {header!r}: expected {expected_value!r}, got {actual_value!r}"
                )
                if len(issues) >= 20:
                    return issues
    return issues


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--template", type=Path, default=DEFAULT_TEMPLATE)
    parser.add_argument("--q", default="Q05")
    parser.add_argument("--result-dir", type=Path, default=DEFAULT_RESULTS)
    args = parser.parse_args()
    args.template = args.template.resolve()
    args.result_dir = args.result_dir.resolve()

    if not args.template.exists():
        raise SpikeError(f"Template not found: {args.template}")
    if not DEFAULT_METADATA:
        raise SpikeError("No metadata CSV files found")

    version = numbers_version()
    source_rows = load_sources(DEFAULT_METADATA)
    expected_rows = build_expected_rows(source_rows, args.q)

    result_dir = args.result_dir
    result_dir.mkdir(parents=True, exist_ok=True)
    safe_version = re.sub(r"[^0-9A-Za-z_.-]+", "_", version)
    numbers_path = result_dir / f"metanotes-spike-numbers-{safe_version}.numbers"
    csv_path = result_dir / f"metanotes-spike-export-{safe_version}.csv"
    report_path = result_dir / f"metanotes-spike-report-{safe_version}.json"

    write_numbers_copy(args.template, numbers_path, csv_path, expected_rows)
    title, headers, actual_rows = read_exported_csv(csv_path)
    issues = []
    if title != "Shot Notes X Shot Log v4":
        issues.append(f"title row mismatch: {title!r}")
    if headers != TARGET_HEADERS:
        issues.append("header row mismatch")
    issues.extend(compare_rows(expected_rows, actual_rows))
    numbers_inspection = inspect_numbers(numbers_path)
    if numbers_inspection.get("rows") != len(expected_rows) + 2:
        issues.append(f"Numbers row count mismatch: {numbers_inspection}")
    if numbers_inspection.get("cols") != len(TARGET_HEADERS):
        issues.append(f"Numbers column count mismatch: {numbers_inspection}")

    expected_hash = canonical_hash(TARGET_HEADERS, expected_rows)
    actual_hash = canonical_hash(headers, actual_rows) if headers == TARGET_HEADERS else None
    report = {
        "numbersVersion": version,
        "template": str(args.template),
        "sourceFiles": [str(path) for path in DEFAULT_METADATA],
        "sourceRowCount": len(source_rows),
        "expectedOutputRowCount": len(expected_rows),
        "expectedColumnCount": len(TARGET_HEADERS),
        "qValue": args.q,
        "sorting": "camera letter A-Z, roll number before C, clip number after C",
        "duplicatePolicy": "blocking issue on exact full clip name duplicate",
        "dataRangeFormat": "text before write to preserve source strings",
        "expectedDataSha256": expected_hash,
        "exportedDataSha256": actual_hash,
        "roundTripMatch": not issues and expected_hash == actual_hash,
        "numbersInspection": numbers_inspection,
        "outputs": {"numbers": str(numbers_path), "csv": str(csv_path)},
        "issues": issues,
    }
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0 if not issues and expected_hash == actual_hash else 1


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except SpikeError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        raise SystemExit(2)
