# TT skills

Use the [Tenstorrent skill](skills/tenstorrent/SKILL.md) to debug TTNN kernels, check model outputs and interpret traces.

## Install

With [Bun](https://bun.sh/), run [Vercel Skills](https://github.com/vercel-labs/skills) from this checkout and select your agent.

```sh
bunx skills add ./skills
```

For a manual install, copy [skills/tenstorrent](skills/tenstorrent) into your agent's skills directory. Keep `references/` beside `SKILL.md`.

## Try it

Attach a CSV export with host and device events from the same run. Include the time units and the operation you want to inspect.

> Use the tenstorrent skill to review this TTNN trace. Separate host waits from gaps between kernels. Use only the attached files.

To investigate a result yourself, start with the [profiling guide](skills/tenstorrent/references/profiling.md) or the [glossary](skills/tenstorrent/references/glossary.md), which starts from tokens and ends at device traces.

[Contributing](CONTRIBUTING.md) · [MIT license](LICENSE)
