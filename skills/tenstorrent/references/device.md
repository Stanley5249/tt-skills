# Device jobs and recovery

## Start and stop

- Prefer a runner that tracks its server and workers. On Unix, a dedicated process session lets you identify the workers even if the launcher exits.
- Start on a free port. Verify that the listener belongs to the new server before accepting a health response. A previous build can answer on the same port.
- Signal only processes you started and verified. Inline `pkill -f` can match its own shell, even with a bracket pattern if another argument spells out the target. A `pgrep -f` wait can match itself too.
- Use the server's documented graceful shutdown. When Python `vllm serve` owns the engine and a separate frontend owns the port, stopping only the listener can leave the engine holding the device.
- On normal shutdown, drain queued operations and release tensors before closing the mesh.
- Verify that the owned workers exited and the port and device are free. Stop the sequence if ownership is unclear or cleanup fails.

## Timeouts and hangs

- Use a supported operation timeout such as `TT_METAL_OPERATION_TIMEOUT_SECONDS`. Leave time for compilation, profiler reads and cleanup before the outer job deadline. A shell timeout can kill the owner mid-operation.
- To change the timeout on an open mesh, use [`ttnn.device.SetOperationTimeoutSeconds(mesh, seconds)`](https://github.com/tenstorrent/tt-metal/blob/v0.83.0/ttnn/cpp/ttnn-nanobind/device.cpp#L487-L504) when the installed TTNN exposes it.
- On a stall, capture the last completed operation, input shape, cache state, server and client logs, and exit signal. Distinguish a slow first compile from a replay that stopped advancing.
- After a device timeout, stop submitting work to that mesh. Follow the project's failure path. Synchronization and normal teardown can also hang on a wedged device.
- Put a time limit on a hung TTNN call from outside Python. Many calls keep Python's lock while they wait, so a watchdog thread in the same process never runs. Use `faulthandler.dump_traceback_later(seconds, exit=True)`, whose timer needs no lock, or kill the process from its parent.
- Expect a program that waits for another one to hang the cleanup too. After an exception between two such programs, reading from their cores or closing the mesh may never return.
- Check host process records before probing a busy device. A second TTNN job can block on the same device lock.
- Before a reset, confirm authorization and check that no job holds any device in the reset scope. Record the trigger, action and result. An Ethernet timeout on the next initialization does not establish the original cause.
- If a hang repeats, preserve the failing input and collect the first kernel fault before varying more parameters.

## Capture a stalled device

- Use `tt-triage` only when you can stop the workload. On Wormhole and Blackhole, [debug reads can halt cores][halts] and the tool deliberately leaves them halted. Even a passing check can prevent normal shutdown.
- Set `TT_METAL_DISPATCH_TIMEOUT_COMMAND_TO_EXECUTE` alongside the operation timeout before initializing TT-Metal. The [timeout handler][handler] runs the command once while the owner is still alive. Quote paths for the shell and redirect output to a file so the test runner cannot hide it.
- Check the dependencies in the installed triage package's `requirements.txt` before reproducing the hang.
- Save the waiting lines, buffer occupancy and semaphore values with `--run=dump_callstacks --run=dump_circular_buffers --run=dump_semaphores`. If you need NoC counters, put `--run=check_noc_status` last. TT-Metal v0.83.0 [runs explicit checks in order][order], and reading firmware counters can halt Ethernet cores that reach a remote chip.
- Compare [hardware and firmware counts][counts] on the same core and NoC. A mismatch can reflect outstanding traffic, incorrect accounting or a stalled transfer. It cannot identify the missing packet on its own.
- If remote discovery blocks the whole capture, retry with `tt_umd.TopologyDiscoveryOptions.discover_remote_devices` set to `False`. Label the result as local only.

[halts]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tools/triage/tt-triage.md#scripts-that-change-device-state
[handler]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tt_metal/impl/context/metal_context.cpp#L817-L842
[order]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tools/triage/triage.py#L1153-L1159
[counts]: https://github.com/tenstorrent/tt-metal/blob/v0.83.0/tools/triage/check_noc_status.py#L96-L134
