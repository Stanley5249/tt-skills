# TT skills

The [Tenstorrent skill](skills/tenstorrent/SKILL.md) helps coding agents debug TTNN and TT-Metal kernels, check model correctness and measure performance on Tenstorrent hardware.

## Install

Copy the entire `skills/tenstorrent` directory into your agent's skills directory. Keep the `references` folder beside `SKILL.md`.

Alternatively, run [Vercel Skills](https://github.com/vercel-labs/skills) with [Bun](https://bun.sh/) from this checkout and choose your agent.

```sh
bunx skills add ./skills
```

## Try it

> Use the tenstorrent skill to review this TTNN trace. Separate host waits from gaps between kernels. Use only the attached files.

[Contributing](CONTRIBUTING.md) · [MIT license](LICENSE)
