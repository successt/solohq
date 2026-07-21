# SoloHQ

**The command center for a one-person business.** A local AI operating system that knows your voice, your business, your clients, and your goals.

## What it is

SoloHQ is a folder of plain markdown that you own. Open it in Obsidian as your knowledge base, and open the same folder in Claude Code, Codex, or another file-capable AI agent as your operating system.

It is not tied to a plugin marketplace. The primary delivery artifact is a downloadable vault zip.

## Install

1. Download `solohq.zip`.
2. Unzip it. You now have a `SoloHQ` folder.
3. Install Obsidian if you want the note-taking interface.
4. In Obsidian, choose **Open folder as vault** and select the unzipped `SoloHQ` folder.
5. Open the same folder in Claude Code or Codex.
6. Say **set up my SoloHQ**.

Unzip first, then open the folder as a vault. Do not create an empty Obsidian vault and extract into it.

## What happens when you set it up

1. **Setup personalizes the pre-built vault.** The zip already contains the folder structure, memory system, operating manual, and local skills. Setup writes the one machine-specific memory setting and then interviews you.
2. **Part 1, Find Your Voice.** Say **build my blueprint** to capture how you communicate so the assistant writes like you.
3. **Part 2, Map Your Business & Story.** Say **map my business** when you are ready for the deeper business and story pass.

## Building the zip

Run:

```bash
./build-vault.sh
```

This creates:

- `dist/solohq-vault/SoloHQ/`
- `dist/solohq.zip`

The builder stages from `shared-skills/`, includes only the three free SoloHQ skills, generates byte-identical `CLAUDE.md` and `AGENTS.md`, and validates the staged vault before zipping.

## Legacy plugin path

`plugins/`, `.claude-plugin/marketplace.json`, `sync-skills.sh`, and `build-zips.sh` remain in the repo as legacy artifacts for the old marketplace path. They are not the primary member install path.

Do not ship or re-enable `agentic-os`.

## Your data is yours

Everything SoloHQ knows about you lives in plain markdown files in your own folder. You can read it, back it up, move it to another machine, or leave with it.

## License

MIT licensed. See `LICENSE` for full copyright and attribution.
