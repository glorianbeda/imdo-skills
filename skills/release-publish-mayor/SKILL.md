---
name: release-publish-mayor
description: Publish a new major/parent release version (`v2.x` -> `v3.0`). Activates when the user types `/release-publish-mayor` (or `/release-publish-major`). Executes the full `/release` workflow (extract completed topics from `docs/` to date-grouped `CHANGELOG.md` for Frontend/Backend/Monorepo, clean ONLY 100% completed topics while preserving unfinished tasks/notes, ensure `CHANGELOG.md` is tracked in git), bumps the parent/major version and resets minor to 0, commits, creates a git tag, and pushes to the repository.
---

# /release-publish-mayor - Publish Major / Parent Release Version (`v2.x` -> `v3.0`)

When the user types `/release-publish-mayor` (or `/release-publish-major`), execute the full **`release`** skill protocol in **Major / Parent Publish** mode:

1. Follow all steps in `skills/release/SKILL.md` (Step 1 through Step 6):
   - Detect repository topology (**Monorepo**, **Frontend**, or **Backend**).
   - Extract all documented changes from `docs/` (including `docs/improvements/YYYY-MM-DD_improvements/`) grouped by date (`YYYY-MM-DD`), or fallback to `git log` since the last tag if `docs/` is empty.
   - Determine the current version from git tags / `CHANGELOG.md` (`v<MAJOR>.<MINOR>`) and **increment the parent/major version while resetting child/minor to `0`**:
     - Example: `v2.4` -> `v3.0`, `v1.9` -> `v2.0` (if 3-part semver like `v2.4.1` is used, bump to `v3.0.0`; if no version exists yet, start at `v1.0` or `v2.0` if `v1.x` exists).
   - Write/update `CHANGELOG.md` with `## [v<MAJOR+1>.0] - YYYY-MM-DD` (promoting any `[Unreleased]` section, and highlighting any breaking changes if present).
   - Clean ONLY topics that are 100% `🟢 ALL TASKS COMPLETED` with zero locks/unreleased claims; preserve ALL `PENDING`/`IN PROGRESS`/`BLOCKED`/`INTERRUPTED` tasks and active notes.
   - Ensure `CHANGELOG.md` is not ignored by `.gitignore`, stage all release changes, commit (`chore(release): release <NEW_VERSION>`), create annotated git tag (`<NEW_VERSION>`), and push branch + tag to `origin` (if remote exists).
