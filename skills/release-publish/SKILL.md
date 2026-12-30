---
name: release-publish
description: Publish a new minor release version (`v2.x` -> `v2.(x+1)`). Activates when the user types `/release-publish`. Executes the full `/release` workflow (extract completed topics from `docs/` to date-grouped `CHANGELOG.md` for Frontend/Backend/Monorepo, clean ONLY 100% completed topics while preserving unfinished tasks/notes, ensure `CHANGELOG.md` is tracked in git), bumps the child/minor version, commits, creates a git tag, and pushes to the repository.
---

# /release-publish - Publish Minor Release Version (`v2.x`)

When the user types `/release-publish`, execute the full **`release`** skill protocol in **Minor / Child Publish** mode:

1. Follow all steps in `skills/release/SKILL.md` (Step 1 through Step 6):
   - Detect repository topology (**Monorepo**, **Frontend**, or **Backend**).
   - Extract all documented changes from `docs/` (including `docs/improvements/YYYY-MM-DD_improvements/`) grouped by date (`YYYY-MM-DD`), or fallback to `git log` since the last tag if `docs/` is empty.
   - Determine the current version from git tags / `CHANGELOG.md` (`v<MAJOR>.<MINOR>`) and **increment the child/minor version**:
     - Example: `v2.0` -> `v2.1`, `v2.1` -> `v2.2` (if 3-part semver like `v2.1.0` is used, bump to `v2.2.0`; if no version exists yet, start at `v1.0`).
   - Write/update `CHANGELOG.md` with `## [v<MAJOR>.<MINOR+1>] - YYYY-MM-DD` (promoting any `[Unreleased]` section).
   - Clean ONLY topics that are 100% `🟢 ALL TASKS COMPLETED` with zero locks/unreleased claims; preserve ALL `PENDING`/`IN PROGRESS`/`BLOCKED`/`INTERRUPTED` tasks and active notes.
   - Ensure `CHANGELOG.md` is not ignored by `.gitignore`, stage all release changes, commit (`chore(release): release <NEW_VERSION>`), create annotated git tag (`<NEW_VERSION>`), and push branch + tag to `origin` (if remote exists).
