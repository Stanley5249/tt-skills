# Profiling and optimization

## Choose the experiment

- Choose a target metric, such as time to first token or steady-state decode throughput. Measure an unprofiled baseline with the same model, stack, input IDs, shapes, concurrency and sampling settings.
- Bound the gain before building a prototype. Removing a non-overlapping 2 ms stage from a 40 ms step saves at most 5% of step time. For a transfer, compare payload bytes divided by measured sustainable bandwidth with the time available to save.
- Measure cold compilation separately. When attention specializes on logical sequence length, use an unseen token count and verify a JIT cache miss. Changing the prompt text alone can reuse the program.
- For decode comparisons, hold output length and token sequence fixed where possible. Report changes in accepted drafts, generated length and cache hits that affect end-to-end timing.

## Keep evidence for a decision

- State the question and which result changed the decision. Keep failed attempts when they rule out an approach or explain a limit.
- Record the revision, commands, inputs, device configuration and timer boundaries needed to repeat the comparison.
- Report the baseline and candidate under comparable conditions. Include repeat counts and variation when they affect the conclusion. Label estimates and explain what the measurements cannot establish.
- Check the record from a clean checkout. Never cite an ignored file, a private run directory or a temporary script as evidence. Commands may name outputs they create. Show how to regenerate inputs or identify a published source.
- Add only the smallest supporting files needed to review a claim, compare individual cases or run a regression. Keep full logs, traces and caches out of Git. If an input cannot be shared or reproduced, state the limitation and narrow the claim.
- Before cleanup, check for active jobs, unique inputs and outstanding comparisons. Remove obsolete, inexpensive, reproducible outputs, including those from earlier runs, when authorized by the workspace. Ask before removing anything costly, unique or unclear.
- Check the device and inode of a raw CSV and its report copy before estimating savings. Hard links share storage until the last link and open handle are gone.
- Recompute the reported metrics from the files you plan to keep. An operation summary cannot recover per-core events for a later timing investigation.

## Bound a capture

- Use host-only tracing when host zones answer the question. Capture device events when you need device timing or per-core detail.
- Estimate program count across warm-up and measurement. Start with one representative pass or replay. A signpost can select rows for analysis while the profiler still buffers the whole run.
- Budget device profiler buffers alongside trace and model memory. Track combined host memory for the workload, capture helper and post-processing workers.
- Monitor memory through the final profiler read and shutdown. A short sample of steady-state memory can miss the peak when the mesh closes.
- For a long Tracy capture, estimate collector growth from a sample with the same event mix. Unique messages can consume more memory than repeated text.
- If headroom is small, shorten the capture or split contexts into separate runs. Keep expensive report generation and NoC simulation offline with bounded worker count and memory per worker.
- For offline analysis with unknown memory use, limit the job and its workers together with a memory budget or RSS watchdog. Keep the device owner outside that group so a limit cannot interrupt a device operation.
- Check for missing markers, truncated buffers, missing chip rows and incomplete replays before interpreting timing. Narrow the capture when coverage fails.
- For SIGKILL or exit 137, check the host OOM logs, job memory limit and timeout records before attributing the loss to memory pressure. Record an unknown cause if the evidence is missing.

## Read the timeline

- Group by chip, trace ID and replay session. State whether the interval uses firmware or kernel boundaries. For a kernel span, use the earliest kernel start and latest kernel end on that chip.
- Exclude the first op's `OP TO OP LATENCY` from in-replay gaps. It includes the wait since the previous phase. Check subsequent gaps against device timestamps.
- Separate host enqueue time, blocking waits and profiler reads. A long blocking `execute_trace` call includes device execution. A collective can include time waiting for its peer.
- Check the device frequency used to convert cycles to time. If the chip runs below that frequency, the converted duration understates elapsed time.
- Avoid adding nested host zones or overlapping chip times. Use per-chip raw cycles when coarse cross-chip clock alignment makes a small gap ambiguous.
- Use ttsim to inspect operation order and layout. Host polling affects simulated gaps, so validate latency claims on the target hardware when authorized.
- Rerun the candidate without profiling against the same baseline. Report run variation, quality and peak memory alongside speed. Stop when the remaining possible gain falls below the target.
