# Device jobs and recovery

## Start and stop

- Use the server's documented shutdown. When Python `vllm serve` owns the engine and a separate frontend owns the port, stopping only the listener leaves the engine holding the device.
- Release tensors before closing the mesh.

## Timeouts and hangs

- Use a supported operation timeout such as `TT_METAL_OPERATION_TIMEOUT_SECONDS`. Leave time for compilation, profiler reads and cleanup before the outer job deadline. A shell timeout can kill the owner mid-operation.
- To change the timeout on an open mesh, use [`ttnn.device.SetOperationTimeoutSeconds(mesh, seconds)`](https://github.com/tenstorrent/tt-metal/blob/v0.83.0/ttnn/cpp/ttnn-nanobind/device.cpp#L487-L504) when the installed TTNN exposes it.
- Put a time limit on a hung TTNN call from outside Python. Many calls keep Python's lock while they wait, so a watchdog thread in the same process never runs. Use `faulthandler.dump_traceback_later(seconds, exit=True)`, whose timer needs no lock, or kill the process from its parent.
- Expect cleanup to hang after a device timeout. Synchronizing, reading from the stuck cores or closing the mesh may never return.
- Before a reset, check that no job holds any device in the reset scope.

## Capture a stalled device

- Use `tt-triage` only when you can stop the workload. On Wormhole and Blackhole, [debug reads can halt cores][halts] and the tool deliberately leaves them halted. Even a passing check can prevent normal shutdown.
- Set `TT_METAL_DISPATCH_TIMEOUT_COMMAND_TO_EXECUTE` alongside the operation timeout before initializing TT-Metal. The [timeout handler][handler] runs the command once while the owner is still alive. Quote paths for the shell and redirect output to a file so the test runner cannot hide it.
- `tt-triage` refuses other versions of its packages than those in the `requirements.txt` beside it. Run it with `uv run --no-project --with-requirements <triage>/requirements.txt`, or let [tt-pilot](https://github.com/Stanley5249/tt-pilot/blob/main/docs/usage.md#when-the-card-hangs) run it.
- Save the waiting lines, buffer occupancy and semaphore values with `--run=dump_callstacks --run=dump_circular_buffers --run=dump_semaphores`. If you need NoC counters, put `--run=check_noc_status` last. TT-Metal v0.83.0 [runs explicit checks in order][order], and reading firmware counters can halt Ethernet cores that reach a remote chip.
- Compare [hardware and firmware counts][counts] on the same core and NoC. A mismatch can reflect outstanding traffic, incorrect accounting or a stalled transfer. It cannot identify the missing packet on its own.
- If remote discovery blocks the whole capture, retry with `tt_umd.TopologyDiscoveryOptions.discover_remote_devices` set to `False`. Label the result as local only.

[halts]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tools/triage/tt-triage.md#scripts-that-change-device-state
[handler]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tt_metal/impl/context/metal_context.cpp#L817-L842
[order]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tools/triage/triage.py#L1153-L1159
[counts]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tools/triage/check_noc_status.py#L96-L134
