# Contributing to SoloHQ

This repo now builds a downloadable SoloHQ vault zip. The old plugin marketplace remains as a legacy artifact, but the primary product is `dist/solohq.zip`.

## 1. Setup

Fork and clone the repository locally.

```bash
git remote -v
```

## 2. Source of truth

Skills live in `shared-skills/`.

The shipped vault includes these three skills under `.solohq/skills/`:

- `os-setup`, staged as `.solohq/skills/setup/`
- `ai-identity-blueprint`
- `business-and-story-map`

Do not add `agentic-os` to the member zip.

## 3. Adding or editing a skill

Edit the skill in `shared-skills/<skill-name>/`.

If the skill should be part of the downloadable vault, update `build-vault.sh` so it stages the intended folder. Only add skills deliberately; the vault zip should not mirror every directory under `shared-skills/`.

If you also need to maintain the legacy plugin path, update `.claude-plugin/skills-map.json` and run `./sync-skills.sh`. That path is legacy and should not be treated as the source of truth for the member zip.

## 4. Building

Build the member artifact with:

```bash
./build-vault.sh
```

Expected outputs:

- `dist/solohq-vault/SoloHQ/`
- `dist/solohq.zip`

For legacy plugin zips only, run:

```bash
./build-zips.sh
```

## 5. Testing

At minimum, unzip `dist/solohq.zip`, confirm `CLAUDE.md` and `AGENTS.md` are byte-identical, open the folder as an Obsidian vault, and open it in Claude Code or Codex. Say **set up my SoloHQ** and confirm the interview starts one question at a time.
