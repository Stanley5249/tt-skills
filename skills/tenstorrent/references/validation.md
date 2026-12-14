# Model and serving validation

## Before a long run

- Check that each input has enough tokens for the prefill and the scored suffix. Match checkpoint, tokenizer, BOS, position IDs, masks and scoring range before interpreting KL divergence.
- Compare teacher-forced logits on identical tokens before diagnosing free-running text. Inspect top candidates and their margin at the first mismatch.
- When a refactor must preserve outputs, set `math_approx_mode` explicitly to the baseline value. On TTNN `0.83.0+conda.2`, `ttnn.WormholeComputeKernelConfig().math_approx_mode` is `True`, but `ttnn.ComputeConfigDescriptor().math_approx_mode` is `False`. Dropping an explicit `False` [increased KL for Qwen4 and Gemma 4](https://github.com/Stanley5249/tt-models/issues/9).
- For a bit-exact comparison, check the saved logits byte for byte on identical inputs. Matching decoded tokens or passing a KL tolerance can hide changes in the logits.
- Pair random inputs by sample or token. A warm-up that consumes the same random stream can silently change the comparison.
- For image precision changes, pair prompts, seeds, sampler and steps. Check final images or paired preference scores when intermediate error saturates.
- Test every supported dtype combination after fusion. Use representative weights to check that the full model still selects the expected outputs.

## Trace and request state

- Allocate persistent inputs and outputs before capture. Keep their addresses valid across replays and update inputs in command queue order.
- When decoder shapes share programs or buffers, compile and warm all shapes in the trace set before capturing the first one. Check that replay results stay the same when capture order changes.
- Compare eager and replay outputs across changing inputs and repeated steps. For sampled batches, control the random state or compare logits before sampling.
- To isolate batch divergence, hold the graph shape fixed and replace padding with other requests. Then vary step width on one lane. Record which change reproduces the first difference.
- Test cancellation, lane reuse and prefix restoration at block boundaries. Compare the continued request with a fresh replay of the same prefix.
- Propagate failed client exits and timeouts to the suite. When filtering benchmark output, preserve the workload's exit status with `pipefail` or filter the saved log afterward.
- Keep known baseline failures visible and compare new discrepancies with the original failing inputs.

## Device capacity

- Budget per chip for resident weights, KV and recurrent state, snapshots, trace regions, cached binaries and peak temporary allocations. Use the largest supported pass and lane count.
- Check the largest contiguous allocation that must succeed. When total free DRAM looks sufficient but staging fails after mixed traffic, test reusing a buffer allocated at warm-up.
- Vary sequence positions and request lengths on the same server. Check whether compiled program count and memory settle after expected shapes warm up. Move position-dependent offsets to runtime arguments when the program permits.
- Repeat the failing sequence in order. A fresh server can hide fragmentation, stale state and cache growth.
