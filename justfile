set default-list

oxfmt := "oxfmt@0.82.0"

# Format repository files
fmt:
    bunx {{ oxfmt }}
    just --fmt

# Check formatting, skill name and frontmatter
[parallel]
check: _check-format _validate

_check-format:
    bunx {{ oxfmt }} --check
    just --fmt --check

_validate:
    uvx --from skills-ref==0.1.1 agentskills validate skills/tenstorrent
