# Handoff: update FlootyLlamaCpp to current llama.cpp and enable Qwen4 `--ple`

## Goal

Update the remote Julia llama.cpp engine to the same llama.cpp generation already working on the remote host (`~/.local/bin/llama serve`), then make Qwen4 load through FlootyHub/FlootyCore.

The working remote binary reports:

```text
version: 1.1.0-dev (build 12970, commit 2d4f84836)
built with Clang 22.1.8 for Linux aarch64
```

Do **not** treat Unsloth's llama.cpp build as current. It is only a temporary b12608 workaround.

## Current state

- Remote host: `arhik@169.254.244.207`
- Remote repo: `/home/arhik/.julia/dev/FlootyLlamaCpp`
- Current Julia artifact for aarch64-linux is b12015 in `Artifacts.toml`.
- Temporary remote workaround currently set on `flootyd`:
  - `FLOOTYLLAMACPP_LIB=/home/arhik/.unsloth/llama.cpp/build/bin/libllama.so`
  - This is b12608 and only verified with a simple GGUF.
- Remote `FlootyHub` model is installed as `qwen4-35b-a3b-smart`.
- Remote core sees it as `hub:qwen4-35b-a3b-smart`.
- Remote `flootyd` is healthy at `127.0.0.1:8081`.
- Remote Hub is healthy at `127.0.0.1:4434/v1`.

## Working llama.cpp command

This command works on the remote and must be treated as the source of truth:

```bash
llama serve \
  -m Qwen4-35B-A3B-UD-IQ2_XXS-00001-of-00002.gguf \
  --ple Qwen4-35B-A3B-engram-IQ4_NL.gguf \
  -ngl 999 -fit off -ot per_layer_token_embd=CPU \
  -c 131072 -ctk q8_0 -ctv q8_0 -np 1 --jinja -fa on \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0
```

Files are in:

```text
/home/arhik/.models/qwen4-smart/
```

## Problems to fix

1. `FlootyLlamaCpp` artifact/bindings are older than llama.cpp b12970.
2. Julia bindings do not expose `--ple` / prompt lookup embedding support.
3. FlootyHub renamed the split GGUF to `model.gguf`. llama.cpp rejects that with:

```text
invalid split file name
```

4. Split GGUF names must be preserved exactly. If `00002-of-00002` is truly required, fetch it or make split loading match the working `llama serve` behavior. Do not silently rename split files.
5. Additional Qwen4 settings need to be applied:
   - `ngl`
   - `fit off`
   - `-ot per_layer_token_embd=CPU`
   - `ctx 131072`
   - `ctk q8_0`
   - `ctv q8_0`
   - `np 1`
   - `jinja`
   - `fa on`
   - `temp 1.0`
   - `top_p 0.95`
   - `top_k 20`
   - `min_p 0`

## Recommended implementation

### 1. Build/package b12970

Use llama.cpp at commit `2d4f84836` (build `12970`) for aarch64-linux.

Create a JLL-style artifact containing at minimum:

```text
lib/libllama.so
lib/libggml.so
include/llama.h
include/ggml.h
bin/llama-server
```

Update `Artifacts.toml` for the aarch64-linux entry with the new git-tree hash and local/remote tarball URL. Keep `FLOOTYLLAMACPP_LIB` as an explicit override.

### 2. Regenerate bindings

Run the existing generator in `gen/` against the b12970 headers:

```bash
cd /home/arhik/.julia/dev/FlootyLlamaCpp/gen
julia --project generator.jl
```

Review `src/LibLlama.jl` diffs carefully for enum/struct ABI changes.

### 3. Add `--ple` support

Find the current llama.cpp C API used by `llama-server --ple` and expose it through `src/FlootyLlamaCpp.jl`.

High-level API should support an option such as:

```julia
load_model(path; n_gpu_layers=999, ple=other_path, tensor_overrides=...)
```

or a separate helper that mirrors the `llama-server` setup path.

If there is no stable C API for `--ple`, implement a documented external `llama-server` backend path in `FlootyHub` rather than pretending the in-process Julia engine supports it.

### 4. Preserve split GGUF filenames

In `FlootyHub/src/store.jl`, `create_model_artifact!` currently copies every main model to `model.gguf`. For split models, preserve `basename(model)` in:

- `ModelArtifact.main`
- `ModelFileRef.name`
- `ModelEntry.artifact_file`
- actual copied artifact filename

Suggested rule: if `basename(model)` matches `*-00001-of-00002.gguf` or generally `*-NNNNN-of-NNNNN.gguf`, keep the original name.

### 5. Apply model defaults

`FlootyHub` already stores the Qwen4 settings in `model_defaults`. Ensure supported values are applied by `FlootyLlamaCpp`/`FlootyHub`:

- engine load: `ngl`, `ctx`, tensor overrides, cache quant types
- generation: `temp`, `top_p`, `top_k`, `min_p`
- sampler/template: `jinja`, `fa`

Unsupported server-only flags must either be implemented or clearly reported instead of silently ignored.

## Validation

Before touching FlootyHub:

```bash
ssh arhik@169.254.244.207
FLOOTYLLAMACPP_LIB=/home/arhik/.julia/dev/FlootyLlamaCpp/gen/extracted/aarch64/linux/lib/libllama.so \
julia --project=/home/arhik/.julia/dev/FlootyLlamaCpp --startup-file=no \
  -e 'using FlootyLlamaCpp; println(FlootyLlamaCpp.libllama_path())'
```

Then load a simple model:

```bash
FLOOTYLLAMACPP_LIB=... julia --project=/home/arhik/.julia/dev/FlootyLlamaCpp \
  -e 'using FlootyLlamaCpp; m=FlootyLlamaCpp.load_model("/home/arhik/.models/LFM3-1.7B-Q8_0.gguf"; n_gpu_layers=0); println(m.n_ctx_train)'
```

Then load Qwen4 with `--ple` and the exact flags from the working command.

Finally:

```bash
curl http://127.0.0.1:8081/control/status
curl http://127.0.0.1:8081/control/models
curl -X POST http://127.0.0.1:8081/api/chat \
  -H 'Content-Type: application/json' \
  -d '{"model":"qwen4-35b-a3b-smart","messages":[{"role":"user","content":"say OK"}]}'
```

## Notes

- Keep local commits only. Do not push.
- The remote repo already has the package source synced from local many times; check `git status` before editing.
- Restart `flootyd` after changing `FlootyLlamaCpp` or `FlootyHub`.
- The previous `FLOOTYLLAMACPP_LIB` b12608 workaround can be removed after b12970 validation.
