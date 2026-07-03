# Changelog

## Unreleased


## v0.3.0 — 2026-07-03

### Fixed
- Claude Code: instruction files with an explicit empty `applyTo:` are now skipped instead of treated as always-active, matching the OpenCode plugin.
- Claude Code: context paths are now normalized to workspace-relative before glob matching, so `./`-prefixed paths activate rules, absolute paths are no longer stored twice, and paths escaping the project are rejected.
- Claude Code: path extraction no longer treats the leading path-like segment of an email address as a context path, matching the OpenCode plugin.
- `/list-copilot-instructions` now reads session state from the same directory the hooks write to when `CLAUDE_PLUGIN_DATA` is set, instead of always reporting "No active session".
- `npm pack` from a local checkout no longer includes `hooks/state/*.json` session files, and the tarball now ships `skills/`.
- OpenCode: dotfiles in `.github/instructions/` and an empty `.github/copilot-instructions.md` are now skipped, matching the Claude Code variant.

### Changed
- Claude Code: resumed sessions now always re-inject active rules directly; the parent-process-id heuristic was removed because hook processes are spawned fresh per event, so it could never detect a same-host resume.
- Claude Code: the four per-event hook wrapper scripts were consolidated into a single `hooks/scripts/hook.sh`.

### Removed
- Factory Droid support: the `.factory-plugin/` manifests are gone; the plugin targets OpenCode and Claude Code only for now. Also factory droid should be compatible with claude plugins.

## v0.2.1 — 2026-06-24

### Added
- Claude Code plugin variant that lazy-loads `.github/instructions/*.md` via Claude hooks (SessionStart, UserPromptSubmit, PreToolUse, PreCompact), reusing the same instruction source as the existing OpenCode plugin.

### Fixed
- Claude Code hooks now inject rules through `additionalContext` instead of `systemMessage`, and read the documented `prompt` field for `UserPromptSubmit` path matching.
- Claude Code session state now uses the persistent plugin data directory instead of the plugin cache copy.
- Claude Code resumed sessions now re-send active instructions after the Claude host process changes, while still avoiding duplicate injections inside the same process.

### Changed
- Claude Code marketplace naming now uses `copilot-instructions@copilot-instructions`, matching Claude plugin conventions instead of the npm-style `copilot-instructions-plugin` suffix.
- Claude Code exposes the status helper as `/list-copilot-instructions` through a skill instead of the namespaced plugin command.

## v0.2.0 — 2026-05-15

### Changed
- Package and repository renamed from `@manuelvanrijn/opencode-copilot-instructions` to `@manuelvanrijn/copilot-instructions-plugin`. The old npm package is deprecated; migrate to the new name.

## v0.1.2 — 2026-04-24

### Added
- `.github/copilot-instructions.md` is now always loaded if present — this is the repository-level instructions file used by GitHub Copilot.
- `tool.execute.after` hook that scans bash output for file paths (e.g. `find` results), enabling rules to match on paths discovered via shell commands.
- `tool.execute.after` now also scans `glob` and `grep` output for file paths, enabling rules to match on files discovered by search tools.
- Bash command path resolution: relative paths in bash commands (e.g. `rails test test/controllers`) are now resolved against the `cd` target or `workdir`, so `apps/joblab/test/controllers` is correctly derived and matched against `apps/joblab/test/**` globs.
- Directory paths without trailing slash (e.g. `apps/joblab`) now match `apps/joblab/**` globs by trying with a trailing slash appended.

### Changed
- `chat.message` hook now also extracts file paths from user message text via regex, enabling same-turn injection when a file path is mentioned without the agent calling a tool.
- `tool.execute.before` now also captures `glob`, `grep`, and `bash` tool paths in addition to `read/edit/write`.
- `experimental.chat.messages.transform` now seeds paths from both tool call args and text parts in message history.
- After compaction, `seededFromHistory` is reset so history re-seeds from the compacted summary.
- TUI toast notifications now appear only when the number of active conditional instruction files increases, avoiding repeated stale notifications.
- Context paths are now normalized through one shared path resolver, rejected when outside the workspace, and stored with POSIX separators for consistent glob matching.
- `.github/instructions/*.md` files are now loaded in sorted filename order for deterministic prompt output.
- Instruction parsing, path handling, and rule rendering are now split into focused modules with direct unit coverage.

### Fixed
- Conditional instruction files with the same content as an always-active file no longer activate unless their `applyTo` glob actually matches.
- Instruction files with an explicit empty `applyTo:` are now skipped instead of being treated as always-active.
- Path extraction no longer treats the leading path-like segment of an email address as a context path.


## v0.1.1 — 2026-04-24

### Changed

- Injected instructions are now wrapped in `<project_instructions>` XML tags with an explicit directive to follow them immediately. This gives the model a clear signal that the content is authoritative project guidance rather than passive context.
- Always-active rules (no `applyTo`) are injected as `type="always"`, conditional rules (with `applyTo`) as `type="conditional"`.
- Injection order preserved: base system prompt first, always rules second, conditional rules last — all via `push`.
