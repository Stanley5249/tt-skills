---
name: tenstorrent
description: Use when bringing up, training, debugging, profiling or optimizing Tenstorrent TTNN or TT-Metal workloads, including Wormhole N300d troubleshooting, custom kernels, model serving and multi-chip collectives.
---

# Tenstorrent

Identify the target device, TT-Metal version and test command. Check that hardware use is authorized before opening a device.

For CPU-only work, use saved traces, a CPU reference or a fake backend. Emulate block floating point formats in the CPU reference. On some builds, importing TTNN opens the driver and a host-side `ttnn.from_torch` conversion can initialize the cluster.

## Before a device run

- Confirm the intended checkout, model weights and kernel sources. A server can load a linked checkout while the shell is in a different worktree.
- Check device ownership before starting a workload. A waiting server or a surviving engine can still hold the device.
- Keep kernel sources fixed during a run. JIT compilation can read an edit after the process starts.
- Give each attempt its own output directory. Save the revision, local changes, command, device configuration and logs before retrying.
- Start with the smallest input that exercises the changed path. Compare with a reference before a sweep or a long serving run.

## Task guides

- [Tenstorrent terminology](references/glossary.md) for hardware, tensor storage and the difference between replaying commands and recording profiler events.
- [Wormhole N300d](references/wormhole.md) for multicast workarounds, fabric links, telemetry and Ethernet timeouts.
- [Device jobs and recovery](references/device.md) for server ownership, shutdown, dispatch timeouts and `tt-triage`.
- [Kernels and collectives](references/kernels.md) for Watcher, circular buffers, L1 corruption and fabric transfers.
- [Model and serving validation](references/validation.md) for accuracy, locating the op that changes numbers, checking a training step, trace capture, request isolation and device OOM.
- [Profiling and optimization](references/profiling.md) for experiment design, memory limits and interpreting Tracy traces or TT-Metal reports.
