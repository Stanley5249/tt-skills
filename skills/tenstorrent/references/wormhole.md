# Wormhole N300d

## Choose a collective route

- On a 1x2 mesh with the chips on axis 1, check `ttnn.get_num_links(mesh, 1)` in the authorized workload if the installed TTNN exposes it. If it returns 1, use `num_links=1`. Requesting two links in this configuration has hung both all-gather and all-reduce.
- Check which routes carry dispatch traffic before adding a custom sender. A second physical Ethernet connection may already serve the remote chip.

## Investigate a multicast stall

Match the operation and chip to the upstream workaround before changing synchronization. A worker waiting for a semaphore tells you where progress stopped.

- **Reusing a source.** On Wormhole, wait for write acknowledgements before overwriting a multicast payload or resetting the source semaphore. In [TTNN's multicast and chain helpers][reuse], a transaction ID 0 flush could return while the NoC still needed the source.
- **Reserving a path.** If an unlinked multicast can start while an earlier multicast is active, test a write barrier between them. The [v0.83.0 dispatcher][dispatch] uses this workaround. Check both correctness and timing before applying it to a different kernel.
- **Multicast atomic increments.** Keep these non-posted on Wormhole. The [v0.83.0 implementation][atomic] forces `posted = false` because posted multicast atomics can hang.

[reuse]: https://github.com/tenstorrent/tt-metal/commit/f72233b1deb41ba959d91d16c7f63aed303bff36
[dispatch]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tt_metal/impl/dispatch/kernels/cq_dispatch.cpp#L759-L770
[atomic]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tt_metal/hw/inc/internal/tt-1xx/wormhole/noc_nonblocking_api.h#L1013-L1028

## Diagnose stale device state

- Check ownership through host process records. On affected stacks, polling `tt-smi` during a workload has left chip 1 telemetry fields shifted. For a stalled workload, follow [the device capture procedure](device.md#capture-a-stalled-device).
- Once the card is idle, compare both chips in `tt-smi -s`. Implausible power or clock readings together with a bad enumeration marker suggest stale telemetry. Check the expected `ENUM_VERSION` for the installed firmware before interpreting those readings.
- If startup reports "Timeout waiting for Ethernet core service remote IO request", check the preceding job's shutdown and any surviving workers. This has happened after both interrupted jobs and apparently clean server stops.
- If recovery requires a reset, verify authorization and exclusive access to every affected device first. After `tt-smi -r`, allow time for reinitialization. If the tool reports "BAR0 mapping failed", check whether both chips respond before deciding to reset again.
