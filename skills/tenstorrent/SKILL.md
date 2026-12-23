---
name: tenstorrent
description: Use when bringing up, training, debugging, profiling or optimizing Tenstorrent TTNN or TT-Metal workloads, including Wormhole N300d troubleshooting, custom kernels, model serving and multi-chip collectives.
---

# Tenstorrent

This skill lists what surprises people on Tenstorrent devices. It leaves out general engineering practice. Find the symptom you have and read that guide. Do not work through the guides as checklists.

## Before you open a device

- Check that you may use the device and that no other process holds it. An idle model server still holds it, and a second job waits for the lock.
- Do not edit kernel sources while a job runs. Kernels compile when they are first used, so a running job can pick up the edit.
- Check which checkout the job loads. A server can use a linked checkout while your shell is in another worktree.
- Expect `import ttnn` to open the driver on some builds, and `ttnn.from_torch` to start the cluster even for a tensor on the host. For CPU-only work, use saved traces or a CPU reference.

## Find the symptom

| What you see | What may be happening | Guide |
| --- | --- | --- |
| A new job waits and never starts | Another process holds the device | [Device jobs](references/device.md#start-and-stop) |
| You stopped the server, but the device is busy | The engine is a separate process | [Device jobs](references/device.md#start-and-stop) |
| A call hangs and your Python timeout never fires | The call keeps Python's lock | [Device jobs](references/device.md#timeouts-and-hangs) |
| All-gather or all-reduce hangs on an N300d | It asked for two links | [Wormhole](references/wormhole.md#choose-a-collective-route) |
| Power, clock or temperature is absurd | The telemetry is stale | [Wormhole](references/wormhole.md#diagnose-stale-device-state) |
| An op works once, then hangs or returns wrong values | The cached program uses an old address, or buffers overlap | [Kernels](references/kernels.md#locate-a-hang) |
| Eager output is right, but replay is wrong | A replay overwrote a program that was compiled later | [Validation](references/validation.md#trace-and-request-state) |
| A refactor changed the logits | A default such as `math_approx_mode` changed | [Validation](references/validation.md#compare-outputs) |
| Training loss is normal, but the gradients are off | LoFi shrinks the last layer's output | [Validation](references/validation.md#train-on-the-device) |
| Allocation fails with free DRAM left | The free blocks are too small | [Validation](references/validation.md#device-capacity) |
| The same code is slow again in a new folder | Every kernel compiles again | [Profiling](references/profiling.md#choose-the-experiment) |
| A program you did not change got slower | It waits for the slower chip | [Profiling](references/profiling.md#find-the-limit-of-a-program) |

Use the [glossary](references/glossary.md) for the words of inference, the hardware and profiling.
