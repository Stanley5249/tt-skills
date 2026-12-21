# Tenstorrent terminology

## Hardware and data movement

**Wormhole** is a Tenstorrent processor architecture. The [n300d card](https://tenstorrent.com/support) has two Wormhole processors. A chip ID identifies one processor in a run. Check the topology before treating a chip ID as a card number.

A **Tensix core** combines compute units, local SRAM and processors that control computation and data movement. On Wormhole, **L1** is the core's local SRAM. Other cores can access it over the **NoC** (network on chip). The NoC also connects cores to DRAM controllers. See the [Metalium guide][guide].

[TT-Fabric][fabric] routes traffic between devices. An inter-device transfer can also use the NoC on each chip. A NoC event alone does not measure the whole transfer.

## From an operation to a program

[TT-NN][ttnn] exposes neural network operations through C++ and Python (`ttnn`). [TT-Metalium][guide] provides the lower-level programming model. The host configures a **program** with device **kernels**, their core assignments and resources. One TTNN call can launch several programs.

A **circular buffer** (CB) is a bounded queue of pages that kernels use to exchange data. A producer reserves space and publishes pages. A consumer waits for pages and releases them after use. Check the [circular buffer API][cb] before changing either side of the queue.

## Tensor storage

A **tile** is a two-dimensional block of tensor elements. The usual shape is 32 by 32. **Row-major** and **tiled** describe the order of elements. **Interleaved** and **sharded** describe how storage is distributed. Interleaving cycles through memory banks, while sharding assigns regions of the tensor to specific locations. A tiled tensor can use either arrangement. See [tensor layouts][layouts].

**BFP4** and **BFP8** are block floating-point formats. A group of values shares an exponent. Include the exponent storage when estimating memory. The [data format enum][enum] distinguishes variants such as `Bfp4_b` and `Bfp8_b`. Use the exact variant when comparing [rounding and precision][formats].

## Recording commands and measuring execution

[Metal Trace][trace] records a sequence of device commands for reuse. A **trace ID** selects the saved sequence within the active sub-device manager. Each call to `ttnn.execute_trace` with that ID submits another **replay**. A blocking `ttnn.execute_trace` call waits for completion, so its host duration can include dispatch and waiting.

A [Tracy capture][tracy] records profiling events for inspection. A **zone** is a named interval. A single capture can contain many Metal Trace replays, or none.

The [device profiler][device] records markers in device cycles. A firmware zone such as `BRISC-FW` covers a firmware loop iteration. A kernel zone such as `BRISC-KERNEL` covers the kernel's main function. State which boundaries you used when reporting a duration.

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
