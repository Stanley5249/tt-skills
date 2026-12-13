set default-list

# Format repository files
fmt: _oxfmt _just-fmt

# Check formatting, skill name and frontmatter
[parallel]
check: (_oxfmt "--check") (_just-fmt "--check") _validate

_oxfmt *args:
    bunx oxfmt@latest {{ args }}

_just-fmt *args:
    just --fmt {{ args }}

_validate:
    uvx --from skills-ref==0.1.1 agentskills validate skills/tenstorrent
