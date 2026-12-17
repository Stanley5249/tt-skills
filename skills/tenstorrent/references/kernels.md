# Kernels and collectives

## Locate a hang

- Reproduce with the failing dtype, layout, mesh and shape. Run the same operation twice, then alternate sizes in one process to expose cached-program and buffer reuse faults.
- On builds with Watcher support, set `TT_METAL_WATCHER=1` before starting the reproducer. If the log omits the kernel name, enable warning output with `TT_LOGGER_LEVEL=Warning`. Save the first fault, core and address. Disable instrumentation before timing.
- Check earlier writes when a cached operation fails. An attention buffer that overlaps cached halo data can cause a later convolution to hang on reuse.
- Verify that a cache hit refreshes addresses and offsets for the current tensors. Keep storage alive until queued readers finish.

## Check memory and synchronization

- Calculate per-core L1 use from padded tile counts and actual formats, including masks, intermediate buffers, double buffering and reserved L1_SMALL. A single logical row can occupy a full tile row.
- Multiply the padded allocation by the number of cached timesteps, prompts and shapes. Check the peak after switching sizes without restarting.
- Check the highest buffer address against reserved regions. On stacks that miss L1_SMALL overlap, a guard allocation at the top of ordinary L1 can turn corruption into an allocation error.
- Trace circular buffer indices through wraparound. Balance reservations against pushes and production against consumption. Check that each contiguous request fits before the ring ends.
- Match producer and consumer tile counts for partial blocks, inactive lanes and the final iteration. Check that every wait has a signal on those paths.
- Recheck accumulator precision, unpack format and rounding after fusion. Matching the formula alone does not establish equivalent output.
- Place a circular buffer only on cores that run a kernel of the program. On TTNN `0.83.0+conda.2`, a buffer on a core without kernels, with an index above all buffers on cores with kernels, writes past the end of a host table and can crash the process later.
- Do not send data that a RISC-V core has just stored in L1 until a load of the last stored word returns it. A NoC read from another core can overtake the store.

## Cross-chip transfers

- Check the configured fabric topology before trying a collective. Limit `num_links` to the links available on the target mesh axis. Physical port count alone can overstate that limit.
- Check whether a tiled all-gather needs a tile-aligned extent along the gather dimension. An unaligned extent can select a composite fallback whose cached semaphores occupy L1 needed by later kernels.
- For custom senders, check dispatch traffic on the proposed route. Verify packet completion before reusing buffers or changing flush frequency.
- Verify a small known payload on every participating chip. Test repeated transfers and the final partial block before integrating the kernel into a server.
