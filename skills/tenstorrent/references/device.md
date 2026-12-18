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
- On a stall, capture the last completed operation, input shape, cache state, server and client logs, and exit signal. Distinguish a slow first compile from a replay that stopped advancing.
- After a device timeout, stop submitting work to that mesh. Follow the project's failure path. Synchronization and normal teardown can also hang on a wedged device.
- Let TT-Metal run `tt-triage` at the moment of a hang. With `TT_METAL_OPERATION_TIMEOUT_SECONDS` set, a wait without dispatch progress runs the command in `TT_METAL_DISPATCH_TIMEOUT_COMMAND_TO_EXECUTE` once per process, then raises. Both variables are read when the runtime first initializes, so set them in the environment that opens the device. `ttnn.device.SetOperationTimeoutSeconds(mesh, seconds)` changes the limit later. The command runs while the cores still wait, so `--run=dump_callstacks`, `--run=dump_circular_buffers` and `--run=dump_semaphores` show the kernel line, the pages of each circular buffer and the semaphore counts. It needs `tt-exalens` and `tt-umd` at the versions of the `requirements.txt` that ships with `triage`. A test runner that captures output, such as pytest, also captures what the command prints, so write its result to a file.
- After the operation timeout raises, every later wait on that device also times out. End the process instead of running more work or a normal close.
- Before resetting your own hung job, save the call stacks of its cores with `tt-triage`. If a chip behind Ethernet does not answer, device discovery fails for all chips. Set `discover_remote_devices` of `tt_umd.TopologyDiscoveryOptions` to `False` to inspect the local chip alone.
- Put a time limit on a hung TTNN call from outside Python. Many calls keep Python's lock while they wait, so a watchdog thread in the same process never runs. Use `faulthandler.dump_traceback_later(seconds, exit=True)`, whose timer needs no lock, or kill the process from its parent.
- Expect a program that waits for another one to hang the cleanup too. After an exception between two such programs, reading from their cores or closing the mesh may never return.
- Check host process records before probing a busy device. A second TTNN job can block on the same device lock.
- Before a reset, confirm authorization and check that no job holds any device in the reset scope. Record the trigger, action and result. An Ethernet timeout on the next initialization does not establish the original cause.
- If a hang repeats, preserve the failing input and collect the first kernel fault before varying more parameters.
