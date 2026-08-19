#!/usr/bin/env python3
# SPDX-FileCopyrightText: © 2026 Outis Labs
# SPDX-License-Identifier: MIT
"""Validate every schema against the 2020-12 metaschema, every worked example
against its schema, and every invalid example for the expected rejection.

Example files map to schemas by longest filename-prefix match:
  evidence-record-finding.example.json -> evidence-record.schema.json
Exit code 0 only if every check passes."""

import json
import sys
from pathlib import Path

try:
    from jsonschema import Draft202012Validator, FormatChecker
except ImportError:
    sys.exit("jsonschema is required: pip install jsonschema")

ROOT = Path(__file__).resolve().parent.parent / "schemas" / "v1"

def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)

def schema_for(name, schemas):
    matches = [s for s in schemas if name.startswith(s)]
    if not matches:
        return None
    return max(matches, key=len)

def main():
    failures = 0
    schemas = {}
    for path in sorted(ROOT.glob("*.schema.json")):
        stem = path.name.removesuffix(".schema.json")
        schema = load(path)
        try:
            Draft202012Validator.check_schema(schema)
        except Exception as e:
            print(f"FAIL  {path.name}: not a valid 2020-12 schema: {e}")
            failures += 1
            continue
        schemas[stem] = Draft202012Validator(schema, format_checker=FormatChecker())
        print(f"ok    {path.name}: valid schema")

    for path in sorted((ROOT / "examples").glob("*.example.json")):
        stem = path.name.removesuffix(".example.json")
        target = schema_for(stem, schemas)
        if target is None:
            print(f"FAIL  {path.name}: no schema matches filename prefix")
            failures += 1
            continue
        errors = sorted(schemas[target].iter_errors(load(path)), key=str)
        if errors:
            print(f"FAIL  {path.name} (vs {target}): {errors[0].message}")
            failures += 1
        else:
            print(f"ok    {path.name}: validates against {target}")

    for path in sorted((ROOT / "examples" / "invalid").glob("*.invalid.json")):
        stem = path.name.removesuffix(".invalid.json")
        target = schema_for(stem, schemas)
        if target is None:
            print(f"FAIL  {path.name}: no schema matches filename prefix")
            failures += 1
            continue
        errors = list(schemas[target].iter_errors(load(path)))
        if errors:
            print(f"ok    {path.name}: rejected by {target} as expected")
        else:
            print(f"FAIL  {path.name}: unexpectedly VALID against {target}")
            failures += 1

    if failures:
        print(f"\n{failures} check(s) failed")
        return 1
    print("\nall schema checks passed")
    return 0

if __name__ == "__main__":
    sys.exit(main())
