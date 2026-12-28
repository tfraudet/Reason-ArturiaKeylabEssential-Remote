#!/usr/bin/env python3
"""Check the remote maps against the control surface items defined by their codec.

Usage: python3 tools/lint_remotemap.py
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CODECS = ROOT / "Remote/Codecs/Lua Codecs/Arturia"
MAPS = ROOT / "Remote/Maps/Arturia"


def codec_items(path):
    source = path.read_text(encoding="utf-8")
    start = source.index("local items")
    return set(re.findall(r'\{name="([^"]+)"', source[start:source.index("remote.define_items", start)]))


def lint(path, items):
    errors = []
    scope, scopes, groups, seen = None, set(), {}, {}

    def error(number, message):
        errors.append(f"{path.name}:{number}: {message}")

    lines = path.read_text(encoding="utf-8").splitlines()
    if lines[0].strip() != "Propellerhead Remote Mapping File":
        error(1, "missing file header")
    if f"Control Surface Model\t{path.stem}" not in [line.rstrip() for line in lines[:6]]:
        error(4, "the control surface model must be the file name")

    for number, line in enumerate(lines[5:], start=6):
        if not line.strip() or line.startswith("//"):
            continue
        fields = [field.strip() for field in line.split("\t")]
        fields += [""] * (7 - len(fields))
        kind = fields[0]
        if kind == "Scope":
            scope = (fields[1], fields[2])
            if not all(scope):
                error(number, "scope without manufacturer or device")
            if scope in scopes:
                error(number, f"duplicate scope {scope}")
            scopes.add(scope)
            groups, seen = {}, {}
        elif kind == "Define Group":
            groups[fields[1]] = [name for name in fields[2:] if name]
        elif kind == "Map":
            item, target, group = fields[1], fields[3], fields[6]
            if scope is None:
                error(number, "mapping outside of a scope")
            if item not in items:
                error(number, f"unknown control surface item '{item}'")
            if not target:
                error(number, f"no remotable item for '{item}'")
            names = {name for values in groups.values() for name in values}
            if group and group not in names:
                error(number, f"undefined group '{group}'")
            if fields[4] in names or fields[5] in names:
                error(number, "group in the wrong column")
            name, _, value = target.partition("=")
            if value and not target.startswith('"') and value not in groups.get(name, []):
                error(number, f"undefined variation '{target}'")
            if (item, group) in seen:
                error(number, f"'{item}' already mapped line {seen[item, group]}")
            seen[item, group] = number
        else:
            error(number, f"unknown line type '{kind}'")
    return errors


def main():
    errors = []
    maps = sorted(MAPS.glob("*.remotemap"))
    for path in maps:
        errors += lint(path, codec_items(CODECS / f"{path.stem}.lua"))
    print("\n".join(errors) if errors else f"{len(maps)} remote maps checked, no error")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
