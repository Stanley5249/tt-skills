# Wormhole N300d

## Choose a collective route

- On a 1x2 mesh with the chips on axis 1, check `ttnn.get_num_links(mesh, 1)` in the authorized workload if the installed TTNN exposes it. If it returns 1, use `num_links=1`. Requesting two links in this configuration has hung both all-gather and all-reduce.
- Check which routes carry dispatch traffic before adding a custom sender. A second physical Ethernet connection may already serve the remote chip.

## Diagnose stale device state

- Check ownership through host process records. Avoid polling `tt-smi` or attaching `tt-triage` while a workload holds the card. On affected stacks, telemetry polling has left chip 1 fields shifted and live triage has stalled.
- Once the card is idle, compare both chips in `tt-smi -s`. Implausible power or clock readings together with a bad enumeration marker suggest stale telemetry. Check the expected `ENUM_VERSION` for the installed firmware before interpreting those readings.
- If startup reports "Timeout waiting for Ethernet core service remote IO request", check the preceding job's shutdown and any surviving workers. This has happened after both interrupted jobs and apparently clean server stops.
- If recovery requires a reset, verify authorization and exclusive access to every affected device first. After `tt-smi -r`, allow time for reinitialization. If the tool reports "BAR0 mapping failed", check whether both chips respond before deciding to reset again.
