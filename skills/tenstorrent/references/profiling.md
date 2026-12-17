# Profiling and optimization

## Choose the experiment

- Choose a target metric, such as time to first token or steady-state decode throughput. Measure an unprofiled baseline with the same model, stack, input IDs, shapes, concurrency and sampling settings.
- Bound the gain before building a prototype. Removing a non-overlapping 2 ms stage from a 40 ms step saves at most 5% of step time. For a transfer, compare payload bytes divided by measured sustainable bandwidth with the time available to save.
- Measure cold compilation separately. When attention specializes on logical sequence length, use an unseen token count and verify a JIT cache miss. Changing the prompt text alone can reuse the program.
- Expect a copied source tree to compile its kernels again, because TT-Metal names a built kernel after the path of its source. For one model, [a run from a new folder took 34 s instead of 10 s](https://github.com/Stanley5249/tt-models/blob/e4053fc2c24aafe422e69b78fa139ed35404b284/docs/experiments/2026-12-18-agent-loop.md#what-a-run-costs). Reuse one folder for variants, or pass kernels from a path that names their contents.
- For decode comparisons, hold output length and token sequence fixed where possible. Report changes in accepted drafts, generated length and cache hits that affect end-to-end timing.

- Collect all ideas for a program or a step before the first run, and test them with one command that blocks until every verdict is known. Each turn of an agent costs time and tokens, and polling adds turns. With [one command for twelve changes](https://github.com/Stanley5249/tt-models/blob/e4053fc2c24aafe422e69b78fa139ed35404b284/docs/experiments/2026-12-18-agent-loop.md#blinded-test-judge-a-list-of-changes), agents needed 10 to 12 turns instead of 26 to 38.
- Keep the mesh and the weights on the card between runs if the project has a tool for it, such as [tt-warm](https://github.com/Stanley5249/tt-models/blob/e4053fc2c24aafe422e69b78fa139ed35404b284/docs/tt-warm.md). Use a new process for start-up time, for a profiler and for the final numbers.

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

## Find the limit of a program

- Compare the bytes of a program with the bandwidth of its DRAM banks before tuning it. On Wormhole B0, GDDR6 has a peak of 288 GB/s per chip, and [a dataflow kernel that streams weights reached about 243 GB/s](https://github.com/Stanley5249/tt-models/blob/9f850489865815043e3e56ffa03a47c228874b0b/docs/experiments/2026-12-17-inkling2-decode.md#what-limits-a-step-now).
- Keep about one bandwidth-delay product of reads in flight per bank. More reads add waiting time for every other reader of the bank without adding bandwidth. [Queuing 4 units ahead instead of 2](https://github.com/Stanley5249/tt-models/blob/9f850489865815043e3e56ffa03a47c228874b0b/docs/experiments/2026-12-17-inkling2-decode.md#the-time-of-a-step) slowed a step from 32.8 to 33.7 ms.
- Before starting a read earlier, check that the bank is idle at that time and that no other program waits for it. Test the whole step, because the early read can delay [its neighbors](https://github.com/Stanley5249/tt-models/blob/9f850489865815043e3e56ffa03a47c228874b0b/docs/experiments/2026-12-17-inkling2-decode.md#what-did-not-help) more than it saves.
- When the gap between two programs depends on their kernels, compare the size of their binaries with the kernel config ring in L1. If both do not fit, dispatch waits for the first program to end before it sends the second.
- Before you blame the device for times that differ between runs, pin the host threads. TTNN has a thread that polls for finished work. On one N300d host, the same step took [9.25 or 9.43 ms](https://github.com/Stanley5249/tt-models/blob/e4053fc2c24aafe422e69b78fa139ed35404b284/docs/experiments/2026-12-18-agent-loop.md#how-well-runs-repeat) depending on the cores where that thread and the main thread ran. With both on one fast core, runs differed by 0.001 ms.
- Run unchanged code several times first and note the spread. It tells how many runs a change of a given size needs.
- Estimate the cost of a change below 1% from many replays of the trace in a row, and alternate baseline and candidate. One wait on the host varies more than that.
- To compare variants of one program, use its mean device time over many replays. It can repeat to 0.1 us while the step varies by 2%, so it [finds a cause that the step time hides](https://github.com/Stanley5249/tt-models/blob/c93087dabbad33638d232c203f38d9f3c5a52e6d/docs/experiments/2026-12-17-gemma4-read-depth.md#finding-the-cause). Then confirm the winner on the step.
- Before you build a change that moves reads or work, rehearse both halves in a copy of the kernels. For the cost, do the new reads where they would happen and throw the data away. For the saving, leave out the old reads. Add the two changes of the step. The first half keeps the outputs correct. The second does not, so use it only for programs whose work does not depend on the data.
- Try the neighbors of a queue depth or packet size on the device instead of arguing about them. The number of reads that wait at a bank decides the cost of extra reads more than their bytes do.
- When a change adds kernel code, also time a build that contains the code but never runs it. If that build is slower, the cost is the size of the binaries and not what the code does. Check a small difference again with the least profiling code, because profiling makes kernels larger too.
- Compare every chip. When one chip gets slower, the others wait for it at the next exchange, and the loss shows up in a program that did not change.
- Decide between variants without register sampling or other extra NoC traffic. It can slow the step and change which variant wins.
- Load tables that the host reads at random into memory. In a mapped file, each new page [can cost more than the math](https://github.com/Stanley5249/tt-models/blob/c93087dabbad33638d232c203f38d9f3c5a52e6d/docs/experiments/2026-12-17-inkling2-decode.md#the-drafts-that-survive), and a benchmark that repeats its input does not show it.
- Give each sequence of a batch its own text when you time a mixture of experts. Equal texts select the same experts, and [a step of 16 sequences took 40 ms instead of 67 ms](https://github.com/Stanley5249/tt-models/blob/3b5abb16d89fe9519f318c60edbbd61f5bfe7a23/docs/experiments/2026-12-17-inkling2-serving.md#more-requests) that way.
- For math on a few small tensors between steps, compare one host thread with the default thread pool. Waking the pool [can take longer than the math](https://github.com/Stanley5249/tt-models/blob/9f850489865815043e3e56ffa03a47c228874b0b/docs/experiments/2026-12-17-inkling2-decode.md#the-time-of-a-step).
