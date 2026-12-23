# Glossary

The words that Tenstorrent projects share. Each section uses only words from the sections before it, so a newcomer can read down and stop when the question is answered.

1. [Generate text](#generate-text): token, prefill, KV cache, logits, decode, expert
2. [Serve many requests](#serve-many-requests): concurrency, batch, scheduler step, TTFT, TPOT, throughput
3. [Compare two models](#compare-two-models): teacher forcing, top-1 agreement, KL
4. [The card](#the-card): chip, Tensix core, L1, NoC, multicast, semaphore, TT-Fabric
5. [Tensors in memory](#tensors-in-memory): tile, row-major, interleaved, sharded, BFP4, BFP8
6. [Run an operation](#run-an-operation): host, device, program, kernel, circular buffer
7. [Replay and measure](#replay-and-measure): Metal Trace, replay, Tracy capture, Flight Recorder, zone, gap

## Generate text

A **request** asks the server to continue a **prompt**. A tokenizer splits text into **tokens**, which can be words, parts of words or punctuation. The model works with their numeric IDs.

During **prefill**, the model processes the prompt. Attention layers save keys and values for earlier positions in the **KV cache**, so later tokens can use them. The scores for the next token are called **logits**.

During **decode**, the model uses the latest token and the saved state to predict the next one. **Greedy decoding** picks the token with the highest score. **Sampling** draws from a probability distribution. Top-k sampling limits the choice to the k highest scores.

A **decode step** is one advance of the model and usually gives one new token per request. With **speculative decoding**, a small drafter, sometimes part of the model itself, proposes extra tokens and the main model checks several positions together. It can reject some, so a step can process more positions than it accepts tokens.

An **expert** is a small network inside a mixture-of-experts layer. A **router** chooses a few experts for each token and weights their outputs.

## Serve many requests

**Concurrency** counts the requests in progress, including those that wait. **Batch size** counts the requests that the model processes together. With four requests in progress and two running together, concurrency is four and the batch size is two.

In one **scheduler step**, vLLM decides which requests run and how many tokens to process for each. One step can decode some requests and process part of a long prompt, a **prefill chunk**, for another. An **engine step** is one iteration of the engine around it, and it can have no work for the model.

Suppose a client sends one request at 0 ms and receives four tokens at 200, 240, 280 and 320 ms.

- **Time to first token (TTFT)** is 200 ms. It includes queueing and prefill.
- **Time per output token (TPOT)** is 40 ms, because the three intervals after the first token take 120 ms.
- **Output rate per user** is 25 tokens/s, or 1,000 divided by TPOT in milliseconds.
- **Output throughput** counts the output tokens of all requests over the whole test. Here it is 4 / 0.32 = 12.5 tokens/s, because the test includes the wait for the first token.

A larger batch can raise throughput while each user's TPOT gets worse. A streaming response can also deliver several tokens together, so client timestamps do not show when the device produced each token.

## Compare two models

If two models choose different tokens, their next steps start from different text. **Teacher forcing** gives both the same recorded tokens at every step, so their predictions stay comparable.

**Top-1 agreement** counts how often both rank the same token first. A near tie can flip that choice when the probabilities barely change. **KL divergence** measures how far one probability distribution is from the reference over the whole vocabulary. Zero means that they match.

## The card

**Wormhole** is a Tenstorrent processor architecture. The [n300d card](https://tenstorrent.com/support) has two Wormhole chips. A chip ID identifies one chip in a run, so check the topology before you treat it as a card number.

A **Tensix core** combines compute units, local SRAM and processors that control computation and data movement. On Wormhole, **L1** is that local SRAM. The **NoC** (network on chip) connects cores to each other and to the DRAM controllers. See the [Metalium guide][guide].

A **multicast** is one NoC write to a rectangle of cores. A **semaphore** is a word in L1 that tells another core that data is ready. A NoC write acknowledgement only confirms delivery. It does not say that the receiver has used the data.

[TT-Fabric][fabric] routes traffic between chips. Such a transfer can also use the NoC on each chip, so a NoC event alone does not measure all of it.

## Tensors in memory

A **tile** is a two-dimensional block of tensor elements, usually 32 by 32. If only one row of a tile holds a result, reading the tile also copies 31 rows of padding. A row of a batch can be padding too, so rows do not count requests.

**Row-major** and **tiled** describe the order of the elements. **Interleaved** and **sharded** describe where they are stored. Interleaving cycles through memory banks, and sharding assigns regions of the tensor to specific places. A tiled tensor can use either. See [tensor layouts][layouts].

**BFP4** and **BFP8** are block floating-point formats, in which a group of values shares an exponent. BFP4 uses fewer bits per value, so there is less to read, but it rounds more. Include the exponents when you estimate memory. The [data format enum][enum] distinguishes variants such as `Bfp4_b` and `Bfp8_b`. Use the exact variant when you compare [rounding and precision][formats].

## Run an operation

The **host** runs the application and sends work to the **device**. [TT-NN][ttnn] offers neural network operations in C++ and Python (`ttnn`), and [TT-Metalium][guide] is the lower-level programming model under it.

One TTNN operation can launch several **programs**. A program assigns **kernels** and resources to cores. A kernel is code that runs on a processor of a core. Kernels overlap, so the sum of their durations can count the same time twice.

A **circular buffer** (CB) is a bounded queue of pages between kernels. A producer reserves space and publishes pages. A consumer waits for pages and releases them after use. Check the [circular buffer API][cb] before you change either side.

## Replay and measure

"Trace" and "capture" each have two meanings.

| Term | What it is |
| --- | --- |
| [Metal Trace][trace] | A saved sequence of device commands. A **trace ID** selects it within the active sub-device manager. |
| Metal Trace capture | Saving that sequence. One capture can have many executions. |
| **Replay** | One execution of a trace, submitted by `ttnn.execute_trace`. It can run on several chips. |
| [Tracy capture][tracy] | A recording of profiler events for a timeline. It can contain many replays, or none. |
| [Flight Recorder](https://github.com/Stanley5249/tt-metal/blob/stable/fork/flight-recorder.md) | A recorder in Stanley5249's TT-Metal fork that observes programs while a workload runs. It never executes saved commands. |

A **marker** in the [device profiler][device] is one event in device cycles, and a **zone** is the named interval between two markers. A firmware zone such as `BRISC-FW` covers an iteration of the firmware loop. A kernel zone such as `BRISC-KERNEL` covers the kernel's main function. State which one you used when you report a duration.

A timer on the host can stop after it submits work, after the device finishes or after it reads the result. A blocking `ttnn.execute_trace` includes dispatch and waiting. So state where a **decode latency** starts and stops.

A **gap** is the time between two operations on the same chip. The first operation of a replay can report a long wait since the previous replay. Do not count that wait as a gap inside the new one.

[guide]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/METALIUM_GUIDE.md
[fabric]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/tech_reports/TT-Fabric/TT-Fabric-Architecture.md
[ttnn]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/ttnn/README.md
[cb]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/docs/source/tt-metalium/tt_metal/apis/kernel_apis/circular_buffers/circular_buffers.rst
[layouts]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/tech_reports/tensor_layouts/tensor_layouts.md
[enum]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/tt_metal/api/tt-metalium/data_formats/data_format.hpp
[formats]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/tech_reports/data_formats/data_formats.md
[trace]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/tech_reports/AdvancedPerformanceOptimizationsForModels/AdvancedPerformanceOptimizationsForModels.md
[tracy]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/docs/source/tt-metalium/tools/tracy_profiler.rst
[device]: https://github.com/tenstorrent/tt-metal/blob/v0.85.0-dev20261213/docs/source/tt-metalium/tools/device_program_profiler.rst
