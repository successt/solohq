#!/bin/bash
#
# Build the downloadable SoloHQ vault zip.
#
# Output:
#   dist/solohq-vault/SoloHQ/
#   dist/solohq.zip

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DIST="$ROOT/dist"
STAGE="$DIST/solohq-vault"
VAULT="$STAGE/SoloHQ"
REFS="$ROOT/shared-skills/os-setup/references"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: python3 is required" >&2
  exit 1
fi

if ! command -v zip >/dev/null 2>&1; then
  echo "Error: zip is required" >&2
  exit 1
fi

rm -rf "$STAGE" "$DIST/solohq.zip"
mkdir -p "$VAULT"

python3 - "$ROOT" "$VAULT" "$REFS" <<'PY'
from pathlib import Path
import json
import os
import re
import shutil
import stat
import sys

root = Path(sys.argv[1])
vault = Path(sys.argv[2])
refs = Path(sys.argv[3])

def read_ref(name: str) -> str:
    path = refs / name
    if not path.exists():
        raise SystemExit(f"Missing reference: {path}")
    return path.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\r", "\n")

def write_rel(rel: str, content: str) -> None:
    path = vault / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content.replace("\r\n", "\n").replace("\r", "\n"), encoding="utf-8", newline="\n")

def copy_tree(src: Path, dst: Path) -> None:
    if dst.exists():
        shutil.rmtree(dst)
    ignore = shutil.ignore_patterns(".DS_Store", "__pycache__")
    shutil.copytree(src, dst, symlinks=False, ignore=ignore)

def sanitize_bracket_placeholders(text: str) -> str:
    lines = []
    for line in text.splitlines():
        stripped = line.lstrip()
        if stripped.startswith("tags:") or stripped.startswith("> [!"):
            lines.append(line)
            continue
        def repl(match: re.Match[str]) -> str:
            start, end = match.span()
            if start > 0 and line[start - 1] == "[":
                return match.group(0)
            if end < len(line) and line[end] == "]":
                return match.group(0)
            if end < len(line) and line[end] == "(":
                return match.group(0)
            inner = match.group(1)
            if inner.startswith("!") or inner.startswith("["):
                return match.group(0)
            return "to be filled during setup"
        lines.append(re.sub(r"\[([^\[\]]+)\]", repl, line))
    return "\n".join(lines) + "\n"

def starter_from_template(template: str, title: str) -> str:
    text = read_ref(template)
    lines = []
    in_frontmatter = False
    for line in text.splitlines():
        if line == "---":
            in_frontmatter = not in_frontmatter
            lines.append(line)
            continue
        if in_frontmatter:
            line = re.sub(r"\[[A-Za-z0-9_, /.-]+\]", "[]", line)
            line = re.sub(r"\[(YYYY-MM-DD|name|title|city, country|industry)\]", "", line)
            lines.append(line)
            continue
        if re.search(r"\[[^\]]+\]", line):
            continue
        lines.append(line)
    compact = "\n".join(lines).strip() + "\n"
    if title not in compact:
        compact += f"\n{title}\n\nSetup will personalize this file from your interview.\n"
    return compact

for rel in [
    ".claude",
    ".codex",
    "Context",
    "Clients",
    "Projects",
    "Daily",
    "Resources/system/vault-sync",
    "Skills/linkedin-writer/references",
    "Skills/newsletter-writer/references",
    "Memory",
    "Intelligence/meetings/team-standups",
    "Intelligence/meetings/client-calls",
    "Intelligence/meetings/one-on-ones",
    "Intelligence/meetings/general",
    "Intelligence/competitors",
    "Intelligence/market",
    "Intelligence/decisions",
    "Intelligence/archive",
    ".solohq/skills",
]:
    (vault / rel).mkdir(parents=True, exist_ok=True)

write_rel(".claudeignore", read_ref("claudeignore-template.md"))
write_rel(".gitignore", read_ref("gitignore-template.md"))
write_rel("Memory/README.md", read_ref("memory-readme-template.md"))
write_rel("Memory/MEMORY.md", read_ref("memory-index-template.md"))
write_rel("Context/_INDEX.md", read_ref("index-context.md"))
write_rel("Clients/_INDEX.md", read_ref("index-clients.md"))
write_rel("Projects/_INDEX.md", read_ref("index-projects.md"))
write_rel("Intelligence/_INDEX.md", read_ref("index-intelligence.md"))
write_rel("Resources/_INDEX.md", read_ref("index-resources.md"))
write_rel("Skills/_INDEX.md", read_ref("index-skills.md"))

write_rel("Context/me.md", starter_from_template("context-me.md", "# About Me"))
write_rel("Skills/linkedin-writer/notes.md", read_ref("skills-placeholder-linkedin-notes.md"))
write_rel("Skills/linkedin-writer/references/example-post.md", read_ref("skills-placeholder-linkedin-example.md"))
write_rel("Skills/newsletter-writer/strategy.md", read_ref("skills-placeholder-newsletter-strategy.md"))
write_rel("Skills/newsletter-writer/references/example-edition.md", read_ref("skills-placeholder-newsletter-example.md"))

manual = read_ref("claude-md-template.md")
sync_dir = vault / "Resources/system/vault-sync"
write_rel("Resources/system/vault-sync/operating-manual.md", manual)
write_rel("CLAUDE.md", manual)
write_rel("AGENTS.md", manual)

settings = {
    "hooks": {
        "SessionStart": [
            {
                "matcher": "",
                "hooks": [
                    {
                        "type": "command",
                        "command": "if command -v bash >/dev/null 2>&1; then bash Resources/system/vault-sync/check.sh >/dev/null 2>&1 || bash Resources/system/vault-sync/check.sh; elif command -v pwsh >/dev/null 2>&1; then pwsh -NoProfile -ExecutionPolicy Bypass -File Resources/system/vault-sync/check.ps1; elif command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -ExecutionPolicy Bypass -File Resources/system/vault-sync/check.ps1; else exit 0; fi"
                    }
                ]
            }
        ]
    }
}
write_rel(".claude/settings.json", json.dumps(settings, indent=2) + "\n")

# Codex reads its own hook config. Ship it pre-built so Codex has nothing to
# offer to migrate from .claude, which showed a confusing "Select settings to
# import" dialog to the member on first open (found in testing 2026-07-20).
# Same checker, same cross-platform fallback. If the checker is missing the
# hook exits 0 silently: an environment gap must never look like a vault error.
# Field names verified against codex-cli 0.144.6 native binary strings on
# 2026-07-20: `timeoutSec` (not `timeout`) and `commandWindows` both appear
# adjacent to `command` in the hook handler struct. SessionStart is a confirmed
# event name. Schema is evidence-based, not from published docs; if Codex still
# offers to migrate hooks, or reports "Error parsing project hooks config file",
# the shape is wrong and this is the first place to look.
codex_cmd = (
    "D=\"${CODEX_PROJECT_DIR:-$PWD}\"; "
    "if [ -f \"$D/Resources/system/vault-sync/check.sh\" ] && command -v bash >/dev/null 2>&1; then "
    "bash \"$D/Resources/system/vault-sync/check.sh\"; "
    "else exit 0; fi"
)
codex_cmd_win = (
    "if (Test-Path \"$PWD/Resources/system/vault-sync/check.ps1\") { "
    "powershell -NoProfile -ExecutionPolicy Bypass "
    "-File \"$PWD/Resources/system/vault-sync/check.ps1\" } else { exit 0 }"
)
codex_hooks = {
    "description": "SoloHQ vault-sync integrity check at session start. Detect and block only; never auto-fixes.",
    "hooks": {
        "SessionStart": [
            {
                "hooks": [
                    {
                        "type": "command",
                        "command": "bash -c '" + codex_cmd.replace("'", "'\\''") + "'",
                        "commandWindows": codex_cmd_win,
                        "timeoutSec": 20,
                    }
                ]
            }
        ]
    },
}
write_rel(".codex/hooks.json", json.dumps(codex_hooks, indent=2) + "\n")

write_rel("Resources/system/vault-sync/README.md", """# Vault Sync

`operating-manual.md` is the single editable source for the AI operating manual.

Run the generator after editing it:

- macOS/Linux: `bash Resources/system/vault-sync/generate.sh`
- Windows PowerShell: `Resources/system/vault-sync/generate.ps1`

The generator rewrites `CLAUDE.md` and `AGENTS.md` byte-for-byte from the canonical manual. The checker blocks when either entry file drifts or becomes a symlink/reparse point.
""")

write_rel("Resources/system/vault-sync/generate.sh", """#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
SRC="$ROOT/Resources/system/vault-sync/operating-manual.md"
for DEST in "$ROOT/CLAUDE.md" "$ROOT/AGENTS.md"; do
  if [ -L "$DEST" ]; then
    echo "Refusing to overwrite symlink: $DEST" >&2
    exit 2
  fi
  TMP="$DEST.tmp.$$"
  tr -d '\\r' < "$SRC" > "$TMP"
  mv "$TMP" "$DEST"
done
""")

write_rel("Resources/system/vault-sync/check.sh", """#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../../.." && pwd)
CANON="$ROOT/Resources/system/vault-sync/operating-manual.md"
CLAUDE="$ROOT/CLAUDE.md"
AGENTS="$ROOT/AGENTS.md"
for FILE in "$CANON" "$CLAUDE" "$AGENTS"; do
  if [ -L "$FILE" ]; then
    echo "SoloHQ vault-sync blocked: $FILE is a symlink." >&2
    exit 2
  fi
  if [ ! -f "$FILE" ]; then
    echo "SoloHQ vault-sync blocked: missing $FILE" >&2
    exit 2
  fi
done
if ! cmp -s "$CANON" "$CLAUDE" || ! cmp -s "$CANON" "$AGENTS"; then
  echo "SoloHQ vault-sync blocked: CLAUDE.md, AGENTS.md, and operating-manual.md have drifted." >&2
  echo "Edit Resources/system/vault-sync/operating-manual.md, then run the generator." >&2
  exit 2
fi
exit 0
""")

write_rel("Resources/system/vault-sync/generate.ps1", """$ErrorActionPreference = "Stop"
$Root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$Source = Join-Path $Root "Resources/system/vault-sync/operating-manual.md"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$Text = [System.IO.File]::ReadAllText($Source)
$Text = $Text -replace "`r`n", "`n"
$Text = $Text -replace "`r", "`n"
foreach ($Name in @("CLAUDE.md", "AGENTS.md")) {
  $Dest = Join-Path $Root $Name
  $Item = Get-Item -LiteralPath $Dest -ErrorAction SilentlyContinue
  if ($Item -and (($Item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0)) {
    Write-Error "Refusing to overwrite reparse point: $Dest"
    exit 2
  }
  $Tmp = "$Dest.tmp.$PID"
  [System.IO.File]::WriteAllText($Tmp, $Text, $Utf8NoBom)
  Move-Item -LiteralPath $Tmp -Destination $Dest -Force
}
""")

write_rel("Resources/system/vault-sync/check.ps1", """$ErrorActionPreference = "Stop"
$Root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$Files = @(
  (Join-Path $Root "Resources/system/vault-sync/operating-manual.md"),
  (Join-Path $Root "CLAUDE.md"),
  (Join-Path $Root "AGENTS.md")
)
foreach ($File in $Files) {
  $Item = Get-Item -LiteralPath $File -ErrorAction SilentlyContinue
  if (-not $Item) {
    Write-Error "SoloHQ vault-sync blocked: missing $File"
    exit 2
  }
  if (($Item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) {
    Write-Error "SoloHQ vault-sync blocked: $File is a reparse point."
    exit 2
  }
}
$Hashes = $Files | ForEach-Object { (Get-FileHash -Algorithm SHA256 -LiteralPath $_).Hash }
if (($Hashes | Select-Object -Unique).Count -ne 1) {
  Write-Error "SoloHQ vault-sync blocked: CLAUDE.md, AGENTS.md, and operating-manual.md have drifted. Edit the canonical manual, then run the generator."
  exit 2
}
exit 0
""")

copy_tree(root / "shared-skills/os-setup", vault / ".solohq/skills/setup")
copy_tree(root / "shared-skills/ai-identity-blueprint", vault / ".solohq/skills/ai-identity-blueprint")
copy_tree(root / "shared-skills/business-and-story-map", vault / ".solohq/skills/business-and-story-map")

for old in (vault / ".solohq/skills/setup/references").glob("context-icp.md"):
    old.unlink()
settings_ref = vault / ".solohq/skills/setup/references/settings-json-template.md"
if settings_ref.exists():
    settings_ref.unlink()
for ref_file in (vault / ".solohq/skills/setup/references").glob("*.md"):
    ref_file.write_text(sanitize_bracket_placeholders(ref_file.read_text(encoding="utf-8")), encoding="utf-8", newline="\n")

def validate() -> None:
    errors = []
    if (vault / ".claude/settings.local.json").exists():
        errors.append(".claude/settings.local.json must not ship")
    if b"\xe2\x80\x94" in b"".join(p.read_bytes() for p in vault.rglob("*") if p.is_file()):
        errors.append("em dash found")
    if (vault / "CLAUDE.md").read_bytes() != (vault / "AGENTS.md").read_bytes():
        errors.append("CLAUDE.md and AGENTS.md differ")
    for p in vault.rglob("*"):
        try:
            mode = os.lstat(p).st_mode
        except FileNotFoundError:
            continue
        if stat.S_ISLNK(mode):
            errors.append(f"symlink found: {p.relative_to(vault)}")
    forbidden_ci = ["__VAULT_ABS_PATH__", "benai", "agentic-os"]
    forbidden_cs = ["agents.md", "icp.md", "context-icp"]
    placeholder_exact = {
        "yyyy-mm-dd", "name", "title", "city", "country", "industry", "goal",
        "project", "links", "owner", "based on", "company name", "vision",
        "target", "actual", "priority",
    }
    placeholder_prefixes = (
        "attribute ", "what this", "where things", "what needs", "city, ",
    )
    for p in vault.rglob("*"):
        if not p.is_file():
            continue
        rel = p.relative_to(vault).as_posix()
        data = p.read_bytes()
        text = data.decode("utf-8", errors="ignore")
        lower = text.lower()
        for needle in forbidden_ci:
            if needle.lower() in lower:
                errors.append(f"{needle} found in {rel}")
        for needle in forbidden_cs:
            if needle in text:
                errors.append(f"{needle} found in {rel}")
        for match in re.finditer(r"\[[A-Za-z0-9][A-Za-z0-9_, /.'-]{1,80}\]", text):
            value = match.group(0)
            start, end = match.span()
            if start > 0 and text[start - 1] == "[":
                continue
            if end < len(text) and text[end] == "]":
                continue
            if value.startswith("[!") or value.startswith("[["):
                continue
            normalized = value.strip("[]").lower()
            if normalized in placeholder_exact or any(normalized.startswith(prefix) for prefix in placeholder_prefixes):
                errors.append(f"possible placeholder {value} in {rel}")
    if errors:
        for error in errors:
            print(f"Validation error: {error}", file=sys.stderr)
        raise SystemExit(1)

validate()
PY

chmod +x "$VAULT/Resources/system/vault-sync/generate.sh" "$VAULT/Resources/system/vault-sync/check.sh"

(cd "$STAGE" && zip -r "$DIST/solohq.zip" SoloHQ >/dev/null)

echo "Built $DIST/solohq.zip"
