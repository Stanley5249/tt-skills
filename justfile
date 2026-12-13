set default-list

oxfmt := "oxfmt@0.82.0"

# Format repository files
fmt:
    bunx {{ oxfmt }}
    just --fmt

# Check formatting, skill name and frontmatter
check:
    bunx {{ oxfmt }} --check
    just --fmt --check
    uvx --from skills-ref==0.1.1 agentskills validate skills/tenstorrent
