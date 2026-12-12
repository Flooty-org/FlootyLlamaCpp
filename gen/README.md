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

## Manual Bindings

Currently, the package uses manually written bindings in `../src/LibLlama.jl` rather than automatically generated ones. The generator is provided for future use when updating to newer llama.cpp versions.

To switch to generated bindings:
1. Run the generator
2. Rename `LibLlama.jl` to `LibLlama_manual.jl` (for backup)
3. Rename `LibLlama_generated.jl` to `LibLlama.jl`
4. Update `../src/FlootyLlamaCpp.jl` to use the new bindings