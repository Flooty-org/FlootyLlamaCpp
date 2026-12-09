# Handover — FlootyLlamaCpp `b12015` update

## Objective
Update the Clang.jl-based binding generator in `/home/arhik/.julia/dev/FlootyLlamaCpp/gen/` to generate/update `src/LibLlama.jl` for the latest llama.cpp version. **Pinned to llama.cpp tag `b12015`** (do not use `/home/arhik/gitrepos/llama.cpp`, which is the `b12020` checkout).

## Current state

### Environment / versions
- **llama.cpp**: tag `b12015`, source at `/tmp/llama-b12015` (commit `a34de8618b25dfc32ee43749db47d767a9f0a25d`); ggml version `0.8.28` (major 0, minor 28, patch 0); llama version `0.8.0`.
- **Do not use**: `/home/arhik/gitrepos/llama.cpp` (that checkout is `b12020`, commit `0ec4027a2a0183de87c007069adddc06e665f7de`) — user said not to use it.
- **Installed binary**: `/home/arhik/.local/bin/llama` (mirror `/home/arhik/.llama-app/llama`); Linux aarch64 ARM, upstream `b12015` build (`version: 0.8.0-dev (build 12015, commit a34de8618c)`), self-contained (statically linked ggml; readelf NEEDED: only libvulkan, libm, libc, libpthread, libdl — no libggml), **GLIBC max 2.29**, runs fine (`llama --version` OK).
- **run script**: `/home/arhik/.local/bin/run-lagura.sh` → runs `llama serve`, model `/home/.cache/huggingface/Laguna-S-2.1-GGUF/Laguna-S-2.1-UD-IQ1_S.gguf`, host `0.0.0.0` port `8080`.
- **`.bashrc`**: stale `export FLOOTYLLAMACPP_LIB=/home/arhik/gitrepos/llama.cpp/build/bin` (directory does not exist).
- **System glibc**: GLIBC `2.31` (Ubuntu `GLIBC 2.31-0ubuntu9.18`); aarch64.

### What was fixed (latest session)
- `gen/artifacts.jl`:
  - Top-dir detection: `tops = filter(isdir, readdir(extdir; join=true)); top = length(tops) == 1 ? only(tops) : extdir` (robust for flat zip layout, e.g. Windows).
  - Copy loop uses `cp -fL` for names containing `.so`/`.dylib`/`.dll`.
  - No explicit symlink creation needed (cp -fL dereferences).
  - Added `using Base.Filesystem`.
- Ran from `/home/arhik/.julia/dev/FlootyLlamaCpp/gen`: generated `llama_cpp.b12015.{aarch64-linux,aarch64-macos,x86_64-linux,x86_64-macos,x86_64-windows}.tar.gz` into `gen/`; wrote `/home/arhik/.julia/dev/FlootyLlamaCpp/Artifacts.toml` pointing at `gen/` files.
  - Current hashes: aarch64/linux `799850a78a8678a0b920c4673c163a6634a29cb2`; x86_64/linux `d41af683dd5250a746ab74fb80dd5a5cbe3253f8`; aarch64/macos `f20fc70f2b74e7ba19e48194bd1dfbcb539385e1`; x86_64/macos `eee44dd4c7432a7415d5babc27bc4c13a77865e8`; x86_64/windows `0a6e003a3c5304535ddb0d8081040a7aed590803`.
- Cleaned leftovers: `gen/build_*`, `gen/extract_*`, `gen/llama-b12015-bin-*`, old `gen/llama_cpp.b7988.*`, `gen/llama_cpp.b11982.*`.

### Current blocker — resolved-artifact, failing-load

- Julia side now **resolves the artifact and finds the file** (after deleting compiled cache and forcing recompile: `using FlootyLlamaCpp` → `LOADED_OK`, `ISL=true ISG=true`).
- **BUT** loading the downloaded release binary fails:
  - `could not load library "/home/arhik/.julia/artifacts/799850a78a8678a0b920c4673c163a6634a29cb2/lib/libllama.so" /lib/aarch64-linux-gnu/libc.so.6: version 'GLIBC_2.33' not found (required by ...)`
  - All backend inits failed (`ggml_backend_load_all_from_path`, `ggml_backend_init_by_name`, `ggml_backend_init_best`, `llama_backend_init`) with the same GLIBC error, triggered from `src/FlootyLlamaCpp.jl` `init_backend()` → `src/LibLlama.jl:3403` (`llama_backend_init`), via `examples/chat.jl`.
- Cause: release binary from GitHub (`b12015` release) requires **GLIBC 2.33**; system has **GLIBC 2.31**.

### Working binary
- `/home/arhik/.local/bin/llama` (upstream `b12015` build) requires at most GLIBC 2.29 and **works** — use this instead of the artifact's downloaded release binary.

## Interface design (agreed / decided)
- The **llama binary is NOT the interface** for the Julia side. The plan: "we are developing a llama-like binary from Julia, interfacing with libllama."
- The interface mechanism: generated bindings in `src/LibLlama.jl` use `@ccall libllama.<symbol>(args)::RetType` against the loaded `libllama` handle (artifact path / `ENV["FLOOTYLLAMACPP_LIB"]` / system lib).
- llama.cpp source/linking scripts hint (checked in `/tmp/llama-b12015/src/CMakeLists.txt`): `add_library(llama ...)`, versioned via `VERSION ${LLAMA_VERSION_BASE}` / `SOVERSION ${LLAMA_VERSION_MAJOR}`, linked `PUBLIC ggml`; release tarballs use versioned sonames (`libllama.so.0.8.0` + symlink chain) while the JLL expects unversioned names — which motivated the `cp -fL` fix.

## Open items / next steps for the receiving agent
1. Make the Julia side load the working binary `/home/arhik/.local/bin/llama` (e.g., set `ENV["FLOOTYLLAMACPP_LIB"]` to a directory containing `libllama.so` (+ `libggml.so` if needed), or copy the self-contained binary into the artifact lib dir, or adjust the prologue resolution) so the GLIBC_2.33 failure goes away.
2. Re-run the load/init test (`using FlootyLlamaCpp` → `init_backend()`) and confirm backend init succeeds.
3. Run the Clang generator to regenerate/update `src/LibLlama.jl` for b12015 (expect new enum values: `LLAMA_FTYPE_MOSTLY_F8_E4M3 = 42`, NVFP4, Q1_0, Q2_0, etc.).
4. Keep version constants at `b12015`.
