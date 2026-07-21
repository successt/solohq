---
name: setup
description: Set up and personalize a pre-built SoloHQ vault. Use when the member says "set up my SoloHQ", "setup my SoloHQ", "set up SoloHQ", "start my SoloHQ", or "initialize SoloHQ". This is the SoloHQ setup, not Anthropic's generic setup-cowork.
allowed-tools: Bash, Read, Write, Edit, WebFetch, Glob
---

# SoloHQ Setup + Onboarding

USE WHEN the user says `set up my SoloHQ`, `setup my SoloHQ`, `set up SoloHQ`, `start my SoloHQ`, or `initialize SoloHQ`.

This is SoloHQ setup. It is not Anthropic's generic `setup-cowork`.

SoloHQ ships as a pre-built vault zip. Do not create the vault tree at runtime. Do not run mkdir bootstrap blocks. Do not search for reference paths with `find`. The only surviving setup file write before the interview is `.claude/settings.local.json`, because it needs the member's real local vault path.

## Pre-flight

Check only the current working directory. This should be the unzipped `SoloHQ/` vault root.

- If `CLAUDE.md`, `AGENTS.md`, `Resources/system/vault-sync/operating-manual.md`, or `.solohq/skills/setup/SKILL.md` is missing, stop and tell the user this does not look like the unzipped SoloHQ vault folder.
- If `Context/me.md` already appears personalized, ask whether to re-run the interview, rebuild from defaults, or cancel.
- Otherwise continue.

## Phase A: Local Memory Setting

Write only this file:

- `./.claude/settings.local.json`

Content is JSON with one key, `autoMemoryDirectory`, set to the absolute path of the current vault root plus `/Memory`. On Windows, use forward slashes, for example `C:/Users/name/SoloHQ/Memory`. Do not write backslashes into JSON. Verify the resulting file can be read as JSON before continuing.

Do not write `.claude/settings.json`; it ships in the zip with the SessionStart hook.

After writing the local setting, tell the user:

"Your SoloHQ folder is ready. Now let's personalize it for you."

## Expected Shipped Indexes

The zip build creates these folder indexes from setup references:

| Reference File | Ships at Local Path |
|---|---|
| `references/index-context.md` | `Context/_INDEX.md` |
| `references/index-clients.md` | `Clients/_INDEX.md` |
| `references/index-projects.md` | `Projects/_INDEX.md` |
| `references/index-intelligence.md` | `Intelligence/_INDEX.md` |
| `references/index-resources.md` | `Resources/_INDEX.md` |
| `references/index-skills.md` | `Skills/_INDEX.md` |

## Hand Off To Part 1, Automatically

Setup asks the member no questions. All personalization happens in the two interviews, which are the real onboarding experience.

Removed deliberately on 2026-07-20: setup used to run its own 12-category brain dump. It duplicated Part 1 (voice) and Part 2 (business, offer, customer, positioning), so a member answered the same ground three times and the interviews felt like the system had not listened. Do not reintroduce a question round here.

The four categories that lived nowhere else were dropped by decision, not by accident:

- Active projects and the people they work with surface organically, and get routed to `Projects/` and the relevant notes as they come up.
- Their tool stack is asked for when it is actually relevant, and it goes stale if captured up front.
- Repetitive workflow drains belong in the paid consulting intake, not free onboarding.

### What to do after writing the local memory setting

Do not stop and wait for a second command. Continue straight into Part 1 in the same session.

1. Say, in your own words, close to this:

> Your SoloHQ folder is ready.
>
> Next is the part that makes this feel like magic: the AI Identity Blueprint. It is a short interview, about ten minutes, that teaches me your actual voice so I write like you instead of like generic AI.
>
> Starting now. If this is a bad moment, just say "later" and run it any time by saying "build my blueprint".

2. If the member says "later", "not now", "stop", or anything clearly declining, stop cleanly. Tell them the vault is ready and they can start any time with "build my blueprint". Do not push.

3. Otherwise read `.solohq/skills/ai-identity-blueprint/SKILL.md` and run it now, in this session, following it exactly.

Part 1 hands off to Part 2 itself when it finishes. Do not run Part 2 here.
