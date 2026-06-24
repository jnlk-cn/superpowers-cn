#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MANIFEST="$REPO_ROOT/.kimi-plugin/plugin.json"

python3 - "$MANIFEST" "$REPO_ROOT" <<'PY'
import json
import sys
from pathlib import Path

manifest_path = Path(sys.argv[1])
repo_root = Path(sys.argv[2])
manifest = json.loads(manifest_path.read_text(encoding="utf-8"))

def assert_equal(actual, expected, label):
    if actual != expected:
        raise AssertionError(f"{label}: expected {expected!r}, got {actual!r}")

def assert_present(text, needle, label):
    if needle not in text:
        raise AssertionError(f"{label}: missing {needle!r}")

assert_equal(manifest.get("name"), "superpowers-cn", "plugin name")
assert_equal(manifest.get("skills"), "./skills/", "skills path")
assert_equal(
    manifest.get("sessionStart", {}).get("skill"),
    "using-superpowers",
    "sessionStart.skill",
)

instructions = manifest.get("skillInstructions")
if not isinstance(instructions, str) or not instructions.strip():
    raise AssertionError("skillInstructions must be a non-empty string")

for token in [
    "AskUserQuestion",
    "TodoList",
    "Agent",
    "Skill",
    "Read",
    "Write",
    "Edit",
    "Bash",
    "Grep",
    "Glob",
    "FetchURL",
    "WebSearch",
]:
    assert_present(instructions, token, "skillInstructions")

kimi_tools_path = repo_root / "skills" / "using-superpowers" / "references" / "kimi-tools.md"
if not kimi_tools_path.is_file():
    raise AssertionError(f"kimi-tools.md must exist: {kimi_tools_path}")
kimi_tools_text = kimi_tools_path.read_text(encoding="utf-8")

for token in [
    "AskUserQuestion",
    "TodoList",
    "Agent",
    "Skill",
    "Read",
    "Write",
    "Edit",
    "Bash",
    "Grep",
    "Glob",
    "FetchURL",
    "WebSearch",
]:
    assert_present(kimi_tools_text, token, "kimi-tools.md")

using_superpowers_path = repo_root / "skills" / "using-superpowers" / "SKILL.md"
using_superpowers_text = using_superpowers_path.read_text(encoding="utf-8")
assert_present(using_superpowers_text, "kimi-tools.md", "using-superpowers/SKILL.md")

version_config = json.loads(
    (manifest_path.parents[1] / ".version-bump.json").read_text(encoding="utf-8")
)
version_entries = version_config.get("files")
if not isinstance(version_entries, list):
    raise AssertionError(".version-bump.json must contain files list")

if not any(
    entry.get("path") == ".kimi-plugin/plugin.json" and entry.get("field") == "version"
    for entry in version_entries
    if isinstance(entry, dict)
):
    raise AssertionError(
        ".version-bump.json must update .kimi-plugin/plugin.json version"
    )

unsupported_fields = [
    "tools",
    "commands",
    "hooks",
    "apps",
    "inject",
    "configFile",
    "config_file",
    "bootstrap",
]
present_unsupported = sorted(field for field in unsupported_fields if field in manifest)
if present_unsupported:
    raise AssertionError(
        "unsupported Kimi runtime fields present: "
        + ", ".join(present_unsupported)
    )

print("Kimi plugin manifest looks good")
PY
