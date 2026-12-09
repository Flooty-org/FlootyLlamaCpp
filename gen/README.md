# FlootyLlamaCpp Binding Generator

This directory contains the Clang.jl-based binding generator for llama.cpp.

## Overview

The generator downloads the llama.cpp headers from GitHub and uses Clang.jl to automatically generate Julia bindings.

## Usage

### 1. Install dependencies

```bash
cd gen
julia --project -e 'using Pkg; Pkg.instantiate()'
```

### 2. Run the generator

```bash
julia --project generator.jl
```

This will:
1. Download the llama.cpp headers (llama.h, ggml.h) from the GitHub repository
2. Parse them using Clang
3. Generate Julia bindings in `../src/LibLlama_generated.jl`

### 3. Update the main module (if needed)

If the generated bindings significantly change the API, you may need to update `../src/FlootyLlamaCpp.jl` to match.

## Files

- `Project.toml` - Julia environment for the generator
- `generator.jl` - Main generator script
- `README.md` - This file
- `include/` - Downloaded C headers (created on first run)
- `../src/LibLlama_generated.jl` - Generated bindings (output)

## Configuration

Edit the constants at the top of `generator.jl` to:
- Change the llama.cpp version/release tag
- Add additional headers to parse
- Modify the output path

## aarch64-linux artifact (b12970)

The aarch64-linux artifact is built locally from llama.cpp commit `2d4f84836`
(build `12970`, version 1.1.0-dev) so it matches the working `llama serve`
binary on the host and avoids the higher GLIBC requirement of the upstream
release tarball. It includes the ggml backend libraries, headers and
`llama-server`. The host's Vulkan headers (and CUDA 11.4) are too old to build
the GPU backends at this commit, so this artifact uses the CPU backend;
GPU-offloaded `llama serve` remains available as an external binary.

```bash
git -C ~/.julia/dev/llama.cpp fetch --depth 1 origin 2d4f84836c8c1d1722496b9eb3d5d99dd1ed1ba5
git -C ~/.julia/dev/llama.cpp worktree add --detach /tmp/llama-b12970 2d4f84836
cmake -S /tmp/llama-b12970 -B /tmp/llama-b12970/build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=ON -DLLAMA_BUILD_TOOLS=ON \
  -DLLAMA_BUILD_SERVER=ON -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF \
  -DGGML_NATIVE=OFF
cmake --build /tmp/llama-b12970/build --target llama llama-server -j8
```

Stage `lib/*.so*`, `bin/llama-server` and the headers from that build into a
JLL-style tree, create the artifact with `Pkg.Artifacts.create_artifact`, then
tarball it to `gen/llama_cpp.b12970.aarch64-linux.tar.gz`. Update the hashes in
`../Artifacts.toml` (git-tree-sha1 from `GitTools.tree_hash`, sha256 of the
tarball). The prologue in `prologue.jl` falls back to this tarball when no
`FLOOTYLLAMACPP_LIB` override is set.

Bindings are regenerated from the headers in `include/` (already pinned to
b12970) with `generator.jl`; `compat/stdio.h` is a minimal parsing shim.

## Manual Bindings

Currently, the package uses manually written bindings in `../src/LibLlama.jl` rather than automatically generated ones. The generator is provided for future use when updating to newer llama.cpp versions.

To switch to generated bindings:
1. Run the generator
2. Rename `LibLlama.jl` to `LibLlama_manual.jl` (for backup)
3. Rename `LibLlama_generated.jl` to `LibLlama.jl`
4. Update `../src/FlootyLlamaCpp.jl` to use the new bindings