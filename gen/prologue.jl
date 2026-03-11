# Prologue for Clang.jl-generated LibLlama.jl
# This file gets prepended to the generated bindings

using Libdl
using Pkg.Artifacts

# Artifact and library path setup - JLL-style
const _artifact_toml = joinpath(@__DIR__, "..", "Artifacts.toml")

const _art_name = if Sys.iswindows()
    "llama_cpp_windows"
elseif Sys.islinux()
    "llama_cpp_linux"
elseif Sys.isapple()
    Sys.ARCH == :aarch64 ? "llama_cpp_macos_arm64" : "llama_cpp_macos_x64"
else
    error("Unsupported platform: $(Sys.KERNEL) on $(Sys.ARCH)")
end

const _art_hash = artifact_hash(_art_name, _artifact_toml)

if _art_hash === nothing
    error("Artifact '$(_art_name)' not found in Artifacts.toml.")
end

# Ensure the artifact is downloaded and extracted
ensure_artifact_installed(_art_name, _artifact_toml)

const _art_path = artifact_path(_art_hash)

const _libname = if Sys.iswindows()
    "llama.dll"
elseif Sys.isapple()
    "libllama.dylib"
else
    "libllama.so"
end

const _ggml_libname = if Sys.iswindows()
    "ggml.dll"
elseif Sys.isapple()
    "libggml.dylib"
else
    "libggml.so"
end

# Use lib/ subdirectory (JLL layout)
const libllama = normpath(joinpath(_art_path, "lib", _libname))
const libggml = normpath(joinpath(_art_path, "lib", _ggml_libname))

export libllama, libggml

# Check library exists
@assert isfile(libllama) "Library not found at $libllama. Please ensure artifact is downloaded."

# Forward declarations for opaque pointer types
const llama_model = Cvoid
const llama_context = Cvoid
const llama_vocab = Cvoid
const llama_sampler = Cvoid
const llama_kv_cache = Cvoid
const llama_token = Int32

# C standard library types
const FILE = Cvoid

# C99 keyword - not used in Julia but may appear in generated code
const restrict = nothing

# LLAMA file magic constants
const LLAMA_FILE_MAGIC_GGLA = 0x67676c61
const LLAMA_FILE_MAGIC_GGSN = 0x6767736e
const LLAMA_FILE_MAGIC_GGSQ = 0x67677371
const LLAMA_SESSION_MAGIC = LLAMA_FILE_MAGIC_GGSN
const LLAMA_STATE_SEQ_MAGIC = LLAMA_FILE_MAGIC_GGSQ

# Export types
export llama_model, llama_context, llama_vocab, llama_sampler, llama_kv_cache, llama_token, FILE
export LLAMA_FILE_MAGIC_GGLA, LLAMA_FILE_MAGIC_GGSN, LLAMA_FILE_MAGIC_GGSQ
export LLAMA_SESSION_MAGIC, LLAMA_STATE_SEQ_MAGIC

# Clang.jl will append generated bindings below this point
