# Profiling and optimization

## Choose the experiment

- Choose a target metric, such as time to first token or steady-state decode throughput. Measure an unprofiled baseline with the same model, stack, input IDs, shapes, concurrency and sampling settings.
- Bound the gain before building a prototype. Removing a non-overlapping 2 ms stage from a 40 ms step saves at most 5% of step time. For a transfer, compare payload bytes divided by measured sustainable bandwidth with the time available to save.
- Measure cold compilation separately. When attention specializes on logical sequence length, use an unseen token count and verify a JIT cache miss. Changing the prompt text alone can reuse the program.
- For decode comparisons, hold output length and token sequence fixed where possible. Report changes in accepted drafts, generated length and cache hits that affect end-to-end timing.

## Keep evidence for a decision

Keep raw captures separate from the summary. Record the revision, command, device configuration, inputs and timer boundaries with the result. Save the baseline and candidate summaries together. Check whether the comparison needs original images, prompts or traces before deleting them. A score alone cannot reproduce a comparison.

## Bound a capture

- Estimate program count across warm-up and measurement. Start with one representative pass or replay. A signpost can select rows for analysis while the profiler still buffers the whole run.
- Budget device profiler buffers alongside trace and model memory. Track combined host memory for the workload, capture helper and post-processing workers.
- If headroom is small, shorten the capture or split contexts into separate runs. Keep expensive report generation and NoC simulation offline with bounded worker count and memory per worker.
- For offline analysis with unknown memory use, limit the job and its workers together with a memory budget or RSS watchdog. Keep the device owner outside that group so a limit cannot interrupt a device operation.
- Check for missing markers, truncated buffers, missing chip rows and incomplete replays before interpreting timing. Narrow the capture when coverage fails.
- For SIGKILL or exit 137, check the host OOM logs, job memory limit and timeout records before attributing the loss to memory pressure. Record an unknown cause if the evidence is missing.

## Read the timeline

- Group by chip, trace ID and replay session. Measure replay span from the first kernel start to the last kernel end on that chip.
- Exclude the first op's `OP TO OP LATENCY` from in-replay gaps. It includes the wait since the previous phase. Check subsequent gaps against device timestamps.
- Separate host enqueue time, blocking waits and profiler reads. A long blocking `execute_trace` call includes device execution. A collective can include time waiting for its peer.
- Avoid adding nested host zones or overlapping chip times. Use per-chip raw cycles when coarse cross-chip clock alignment makes a small gap ambiguous.
- Use ttsim to inspect operation order and layout. Host polling affects simulated gaps, so validate latency claims on the target hardware when authorized.
- Rerun the candidate without profiling against the same baseline. Report run variation, quality and peak memory alongside speed. Stop when the remaining possible gain falls below the target.
