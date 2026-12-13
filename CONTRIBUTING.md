# Contributing

Install [Bun](https://bun.sh/), [uv](https://docs.astral.sh/uv/getting-started/installation/) and [just](https://just.systems/man/en/installation.html). The checks need no Tenstorrent hardware.

Run `just fmt` to format changes. Run `just check` to check formatting and validate the skill's name and frontmatter with [skills-ref](https://pypi.org/project/skills-ref/).

Follow the [Agent Skills specification](https://agentskills.io/specification). Open each changed reference from the skill directory. The validator does not check links or technical claims.

## Commit message

Use unscoped Conventional Commit subjects:

- `feat`: add, change, or remove rules.
- `fix`: correct wrong or misleading rules.
- `refactor`: restructure without changing behavior, such as moving a reference.
- `style`: change only wording, headings, or formatting.
- `docs`: change repository documentation.
- `chore`: change repository tooling, such as formatter or editor settings.
