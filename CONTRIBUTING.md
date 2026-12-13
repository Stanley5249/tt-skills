# Contributing

Install [Bun](https://bun.sh/), [uv](https://docs.astral.sh/uv/getting-started/installation/) and [just](https://just.systems/man/en/installation.html). The checks need no Tenstorrent hardware.

Run `just fmt` to format changes. Follow the [review steps](AGENTS.md#how-to-review) before committing.

## Commit message

Use unscoped Conventional Commit subjects:

- `feat`: add, change, or remove rules.
- `fix`: correct wrong or misleading rules.
- `refactor`: restructure without changing behavior, such as moving a reference.
- `style`: change only wording, headings, or formatting.
- `docs`: change repository documentation.
- `chore`: change repository tooling, such as formatter or editor settings.
