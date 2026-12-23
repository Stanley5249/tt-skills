# TT skills

Follow [Contributing](CONTRIBUTING.md) for setup and commits.

## Writing

- Add a rule only when Tenstorrent behaves in a way that an experienced engineer would not expect. Leave out general advice on testing, experiments and process cleanup.
- Start from what the reader sees, such as a hang or wrong output. Add a row to the symptom table in `SKILL.md` when a new rule explains a symptom that is not there.
- Add a term to the [glossary](skills/tenstorrent/references/glossary.md) only when its Tenstorrent meaning matters across projects. Cite the upstream definition or implementation. Keep report labels and local measurement conventions in the project that owns them.
- Keep each skill usable when its directory is copied on its own. Link references directly from `SKILL.md` with relative paths.
- Write one actionable rule per bullet, in one place.
- State which runtime or hardware conditions a rule depends on. Omit local paths, private project names, session history and workstation settings.

## How to review

- Check technical claims against the TT-Metal source, documentation or a reproducible result.
- Follow the [Agent Skills specification](https://agentskills.io/specification) for format and layout.
- When the name or directory changes, run `bunx skills add ./skills --list` to verify discovery without installing anything.
- Run `just check`.
