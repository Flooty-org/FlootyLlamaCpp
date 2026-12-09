# FlootyLlamaCpp.jl

Julia bindings for [llama.cpp](https://github.com/ggml-org/llama.cpp) using the JLL (Julia Library Library) pattern with artifacts.

## Overview

This package provides Julia bindings for llama.cpp using:
- **Artifacts.toml** for binary management (JLL pattern)
- **tar.gz packaged binaries** repackaged from GitHub releases
- **Clang.jl** for auto-generating bindings from C headers
- **Libdl** for dynamic library loading

## Package Structure

```
FlootyLlamaCpp/
├── Artifacts.toml          # Binary artifact definitions
├── Project.toml            # Package dependencies
├── README.md               # This file
├── src/
│   ├── FlootyLlamaCpp.jl   # Main module with high-level API
│   └── LibLlama.jl         # Low-level C bindings
├── gen/                    # Clang binding generator
│   ├── Project.toml
│   ├── generator.jl
│   └── README.md
└── examples/               # Usage examples
    ├── basic_generation.jl
    ├── chat.jl
    └── simple_server.jl
```

## Installation & Setup

### 1. Clone the repository
```bash
git clone https://github.com/yourusername/FlootyLlamaCpp.jl
cd FlootyLlamaCpp.jl
```

### 2. Prepare artifacts (download and package binaries)
```bash
cd deps
julia prepare_artifacts.jl
```

This downloads llama.cpp binaries from GitHub releases and repackages them as tar.gz files in the `artifacts/` directory.

### 3. Install the package
```julia
using Pkg
Pkg.add(path=".")
```

## Artifact Structure

After running `prepare_artifacts.jl`, you'll have:

```
FlootyLlamaCpp/
├── gen/
│   ├── llama_cpp.b12970.aarch64-linux.tar.gz   # locally built from commit 2d4f84836
│   └── llama_cpp.bXXXXX.<arch>-<os>.tar.gz      # release binaries for other platforms
└── Artifacts.toml  # Updated with local file:// URLs
```

The aarch64-linux artifact is built from llama.cpp `b12970`
(commit `2d4f84836`, version 1.1.0-dev) and contains `lib/libllama.so`,
the ggml backend libraries, `include/llama.h` and `bin/llama-server`.

Each tar.gz contains:
- `bin/` - Executables (llama-cli, llama-server, etc.)
- `lib/` - Library files (llama.dll, libllama.so, libllama.dylib)

## Quick Start

```julia
using FlootyLlamaCpp

# Initialize the backend (loads library from artifact)
FlootyLlamaCpp.init_backend()

# Load a model (you need to download a .gguf file separately)
model = load_model("path/to/model.gguf"; n_gpu_layers=0)
ctx = create_context(model; n_ctx=4096)

# Generate text
output = generate(ctx, "Hello, my name is"; n_predict=100)
println(output)

# Cleanup
free_backend()
```

## JLL Pattern with Local Artifacts

This package follows the JLL pattern but with locally-prepared artifacts:

1. **Local tar.gz artifacts**: Binaries are repackaged as tar.gz and stored locally
2. **Lazy loading**: Artifacts are loaded on-demand via `artifact"llama_cpp_<platform>"`
3. **Runtime library loading**: `Libdl.dlopen()` loads the library in `init_backend()`
4. **Dynamic ccall**: Functions use the loaded library handle

Benefits:
- ✅ No external dependencies at build time
- ✅ Works offline after artifact preparation
- ✅ Easy to switch between CPU and CUDA variants
- ✅ Standard JLL layout (bin/, lib/ directories)

## Clang Binding Generator

To regenerate bindings from llama.cpp headers:

```bash
cd gen
julia --project -e 'using Pkg; Pkg.instantiate()'
julia --project generator.jl
```

This will:
1. Download llama.h and ggml.h from the llama.cpp repo
2. Parse them with Clang.jl
3. Generate `src/LibLlama_generated.jl`

You can then compare/update `LibLlama.jl` with the generated bindings.

## API Reference

### High-Level API

- `init_backend()` - Initialize and load the llama library
- `free_backend()` - Free resources
- `load_model(path; n_gpu_layers=0, ple=..., tensor_overrides=...)` - Load a GGUF model. `ple`/`shards` are the in-process equivalents of llama-server's `--ple`/`--shard` and use `llama_model_load_from_splits`; `tensor_overrides` accepts `pattern => "CPU"` pairs (`-ot`).
- `create_context(model; n_ctx=4096, n_parallel=1, type_k=nothing, type_v=nothing, flash_attn=nothing)` - Create inference context (`-np`, `-ctk`, `-ctv`, `-fa`)
- `tokenize(model, text)` - Convert text to tokens
- `detokenize(model, tokens)` - Convert tokens to text
- `generate(ctx, prompt; n_predict=128)` - Generate text
- `apply_chat_template(model, messages)` - Apply chat template

### Samplers

- `sampler_greedy()` - Greedy sampling
- `sampler_top_k(k)` - Top-k sampling
- `sampler_top_p(p)` - Top-p (nucleus) sampling
- `sampler_temperature(t)` - Temperature scaling
- `sampler_chain(samplers)` - Chain multiple samplers

## Platform Support

| Platform | Artifact Name | Notes |
|----------|---------------|-------|
| Windows x64 | llama_cpp (windows) | CUDA variant available |
| Linux x64 | llama_cpp (linux) | glibc required |
| macOS ARM64 | llama_cpp (macos, aarch64) | Apple Silicon |
| macOS x64 | llama_cpp (macos, x86_64) | Intel |

## Troubleshooting

### "Library not found"

Make sure Artifacts.toml has correct SHA256 hashes and URLs. The artifact system needs precise hashes to download.

### "artifact not found"

Run `Pkg.instantiate()` to download artifacts:
```julia
using Pkg
Pkg.instantiate()
```

### Precompilation errors

Make sure you're using Julia 1.9 or later, as the package uses artifact string macros.

## Regenerating for New llama.cpp Releases

1. Update the release tag in:
   - `Artifacts.toml` URLs
   - `gen/generator.jl` (`LLAMA_VERSION`)

2. Recompute SHA256 hashes for new binaries

3. Regenerate bindings:
   ```bash
   cd gen && julia --project generator.jl
   ```

4. Test and commit changes

## License

MIT License - See LICENSE file.

This package uses llama.cpp which is also MIT licensed by Georgi Gerganov.