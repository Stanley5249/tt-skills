# Model and serving validation

## Compare outputs

- When a refactor must preserve outputs, set `math_approx_mode` explicitly to the baseline value. On TTNN `0.83.0+conda.2`, `ttnn.WormholeComputeKernelConfig().math_approx_mode` is `True`, but `ttnn.ComputeConfigDescriptor().math_approx_mode` is `False`. Dropping an explicit `False` [increased KL for Qwen4 and Gemma 4](https://github.com/Stanley5249/tt-models/issues/9).
- When the same prompt gives other logits after a change of its prefill split, compare several splits with a reference before searching for a state bug. Some models amplify rounding. If all splits are equally far from the reference, the state is probably right.
- Test every supported dtype combination after fusion. Use representative weights to check that the full model still selects the expected outputs.

## Train on the device

- Give the last linear HiFi3, for inference too. LoFi matmuls shrink their results by about 3% on Wormhole. Norms cancel that inside the blocks, but nothing follows the last linear.
- Do not choose between settings by the whole model's gradients on one input. In a 30-block image model with BFP8 weights, input noise of 1e-4 moved the gradients by 16 to 41%. Average several inputs, or compare only the first two blocks.

## Trace and request state

- Allocate persistent inputs and outputs before capture. Keep their addresses valid across replays and update inputs in command queue order.
- After the last capture, check that `mesh.num_program_cache_entries()` stays the same for [every kind of request](https://github.com/Stanley5249/tt-models/blob/9f850489865815043e3e56ffa03a47c228874b0b/tests/test_inkling2_engine.py). A replay reuses memory that was free at its capture, so it can overwrite a program compiled later. `TT_METAL_TRACE_ALLOC_TRACKING=1` [names such buffers](https://github.com/tenstorrent/tt-metal/blob/main/ttnn/ttnn/tools/trace_allocation_tracker.py).
- When decoder shapes share programs or buffers, compile and warm all shapes in the trace set before capturing the first one. Check that replay results stay the same when capture order changes.

## Locate a numerical difference

- To see every op of a TTNN run, wrap `ttnn.decorators.FastOperation.__call__`. On TTNN `0.83.0+conda.2`, every op is a `FastOperation`, including `ttnn.generic_op`. Ops replayed from a trace never pass through it, so compare an eager step.
- Give each op the reference's input values before it runs, then compare its outputs. If the state was already different before the compared window, for example the KV cache after a prefill, the first op whose output differs is usually not the cause. In [one test](https://github.com/Stanley5249/tt-models/blob/dd353dc/docs/experiments/2026-12-18-kernel-tape.md#finding-the-op-that-differs), this naive first-difference rule named the wrong op for three of four planted faults. Feeding each op the reference inputs named the right op for all four.
- Leave buffers from `ttnn.allocate_tensor_on_device` out of comparisons. They contain old memory until an op writes them.
- To write values to each chip of a mesh tensor in place, convert each chip's values with `ttnn.from_torch`. Combine them with `ttnn.from_host_shards`, then call `ttnn.copy_host_to_device_tensor`. On TTNN `0.83.0+conda.2`, copying into the tensors from `ttnn.get_device_tensors` wrote the last chip's values to both chips.
- Block-float values read back as float32 fit exactly in bfloat16. Writing them back to the device can change a few tiny values in a block, so use a small relative tolerance, such as 1e-6, instead of 0.
- Do not round-trip a sharded `MemoryConfig` through `to_json` and `from_json`. On TTNN `0.83.0+conda.2`, `to_json` omits the shard shape of an ND-sharded config, and `from_json` on that output aborted the process. Save the buffer type, layout and shard spec fields yourself.
- Time a single function by replaying a trace that contains only that call. In a [test with seven variants](https://github.com/Stanley5249/tt-models/blob/dd353dc/docs/experiments/2026-12-18-kernel-tape.md#does-replay-timing-predict-the-step), the change in isolated time correlated 0.78 with the change in full-step time. The two still disagreed by a factor of two for one variant. Confirm a gain in the full step.

## Speculative decoding

- Report acceptance by draft position, as the share of drafts accepted when all earlier ones were. One average hides a drafter that fails from the second draft on.
- Compare the drafter's probability of its drafts with the share that the target accepts. If the drafter claims much more, compare its distributions with a reference drafter at the same positions. Test the target separately by scoring the same tokens in a prefill pass.
- If a later stage corrects the drafter's scores, check that its candidates contain the tokens that the correction favors. [Candidates from the uncorrected scores](https://github.com/Stanley5249/tt-models/blob/9f850489865815043e3e56ffa03a47c228874b0b/docs/experiments/2026-12-17-inkling2-decode.md#the-drafts-that-survive) covered only 64 to 84% of the corrected probability, and adding likely successors of the previous token raised output from 98 to 120 tokens per second.
- Exercise every sampling path of the server, including log probabilities, penalties and structured output. They can read logits that greedy or on-device sampling never returns. Compare the width of those logits with the vocabulary size that the server expects.

## Device capacity

- Check the largest contiguous allocation that must succeed. When total free DRAM looks sufficient but staging fails after mixed traffic, test reusing a buffer allocated at warm-up.
