# SoloHQ Repo Notes

This repo builds the SoloHQ downloadable vault zip. The primary member artifact is `dist/solohq.zip`, produced by `./build-vault.sh`.

## Current Product Shape

SoloHQ ships as a pre-built `SoloHQ/` folder:

- `CLAUDE.md` and `AGENTS.md` are generated, byte-identical entry files.
- `Resources/system/vault-sync/operating-manual.md` is the canonical manual.
- `.solohq/skills/` contains the three free local skills: setup, AI Identity Blueprint, and Business & Story Map.

The member opens the unzipped folder in Obsidian, Claude Code, or Codex, then says **set up my SoloHQ**.

## Legacy Artifacts

`plugins/`, `.claude-plugin/marketplace.json`, `sync-skills.sh`, and `build-zips.sh` remain for the old marketplace path. Do not delete them, but do not treat them as the primary product.

Do not ship or re-enable `agentic-os`.

## Build

```bash
./build-vault.sh
```

Expected outputs:

- `dist/solohq-vault/SoloHQ/`
- `dist/solohq.zip`
