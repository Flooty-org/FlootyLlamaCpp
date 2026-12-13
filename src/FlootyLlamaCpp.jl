module FlootyLlamaCpp

using Libdl
using Artifacts
using Pkg.Artifacts

# Export high-level API
export LLamaModel, LLamaContext, Sampler, ChatMessage, Batch
export load_model, generate, tokenize, detokenize, apply_chat_template
export REASONING_OPEN, REASONING_CLOSE, TOOL_CALL_OPEN, TOOL_CALL_CLOSE
export sampler_greedy, sampler_dist, sampler_top_k, sampler_top_p
export sampler_min_p, sampler_temperature, sampler_penalties, sampler_chain
export init_backend, free_backend, system_info, supports_gpu_offload
export hardware_backend, recommended_gpu_layers
export llama_cpp_artifact_name, llama_cpp_artifact_dir

# Export KV cache and memory management
export get_memory, memory_clear!, memory_seq_copy!, memory_seq_remove!, memory_seq_keep!
export memory_seq_add!, memory_seq_div!, max_parallel_sequences, n_ctx, n_ctx_seq

# Export embeddings API
export PoolingType, pooling_type, get_embeddings, get_embeddings_ith, get_embeddings_seq
export normalize_embedding!, cosine_similarity

# Export state serialization
export state_size, save_state, load_state!, save_state_to_file, load_state_from_file!
export state_seq_size, save_seq_state, load_seq_state!

# Export batch operations
export batch_add!, batch_clear!, batch_get_one, decode, free_batch


# Reasoning delimiters used by Qwen-style chat templates.
const REASONING_OPEN = "<" * "think" * ">"
const REASONING_CLOSE = "<" * "/" * "think" * ">"
const TOOL_CALL_OPEN = "<" * "tool_call" * ">"
const TOOL_CALL_CLOSE = "<" * "/" * "tool_call" * ">"

# ── llama.cpp output-parser shim ──────────────────────────────────────────────
# When `libflootychat.so` is present and FLOOTYLLAMACPP_SHIM=1, generation routes
# the decoded text through llama.cpp's own `common_chat_session` parser (the same
# one llama-server uses) instead of the hand-rolled  thinking/<tool_call> splitter.
# That delegates reasoning/content/tool-call parsing to llama.cpp and stops
# control tokens (e.g. <|im_end|>) leaking into the display.
const SHIM_STATE = Ref{Union{Nothing,Bool}}(nothing)
const SHIM_LIB   = Ref{Union{Nothing,Ptr{Cvoid}}}(nothing)

function _shim_lib()
    SHIM_STATE[] === false && return nothing
    SHIM_LIB[] !== nothing && return SHIM_LIB[]
    if SHIM_STATE[] === nothing
        # DEFAULT ON when libflootychat.so is present; set FLOOTYLLAMACPP_SHIM=0 to disable.
        if !(get(ENV, "FLOOTYLLAMACPP_SHIM", "1") in ("0", "false", "no"))
            path = get(ENV, "FLOOTY_CHAT_SHIM", "")
            if isempty(path)
                osname = Sys.iswindows() ? "windows" : (Sys.isapple() ? "macos" : "linux")
                path = normpath(joinpath(@__DIR__, "..", "gen", "extracted",
                                         "$(Sys.ARCH)/$(osname)/lib",
                                         Sys.iswindows() ? "flootychat.dll" : "libflootychat.so"))
            end
            if isfile(path)
                try
                    SHIM_LIB[] = Libdl.dlopen(path)
                    SHIM_STATE[] = true
                    return SHIM_LIB[]
                catch e
                    println(stderr, "[shim] load failed path=", path, " err=", sprint(showerror, e))
                end
            else
                println(stderr, "[shim] missing path=", path)
            end
        end
        println(stderr, "[shim] disabled env=", get(ENV, "FLOOTYLLAMACPP_SHIM", "1"))
        SHIM_STATE[] = false
        return nothing
    end
    return SHIM_LIB[]
end

_shim_available() = _shim_lib() !== nothing

function _shim_open(model_ptr::Ptr{Cvoid}, msgs::AbstractString = "")::Ptr{Cvoid}
    lib = _shim_lib()
    lib === nothing && return Ptr{Cvoid}(0)
    return ccall(Libdl.dlsym(lib, :flooty_chat_open), Ptr{Cvoid},
                 (Ptr{Cvoid}, Cint, Cint, Cstring), model_ptr, Cint(1), Cint(1), msgs)
end

function _shim_take(p::Ptr{UInt8})
    p == C_NULL && return ""
    s = unsafe_string(p)
    ccall(Libdl.dlsym(SHIM_LIB[]::Ptr{Cvoid}, :flooty_chat_free), Cvoid, (Ptr{UInt8},), p)
    return s
end

function _shim_step(h::Ptr{Cvoid}, token::Integer; partial::Bool)
    h == C_NULL && return (reason = "", content = "", tools = "")
    lib = SHIM_LIB[]::Ptr{Cvoid}
    r = Ref{Ptr{UInt8}}(C_NULL); c = Ref{Ptr{UInt8}}(C_NULL); t = Ref{Ptr{UInt8}}(C_NULL)
    ccall(Libdl.dlsym(lib, :flooty_chat_step), Cvoid,
          (Ptr{Cvoid}, Cint, Cint, Ptr{Ptr{UInt8}}, Ptr{Ptr{UInt8}}, Ptr{Ptr{UInt8}}),
          h, Cint(token), Cint(partial ? 1 : 0), r, c, t)
    return (reason = _shim_take(r[]), content = _shim_take(c[]), tools = _shim_take(t[]))
end

function _shim_parse_all(h::Ptr{Cvoid}, text::AbstractString)
    h == C_NULL && return (reason = "", content = "", tools = "")
    lib = SHIM_LIB[]::Ptr{Cvoid}
    r = Ref{Ptr{UInt8}}(C_NULL); c = Ref{Ptr{UInt8}}(C_NULL); t = Ref{Ptr{UInt8}}(C_NULL)
    ccall(Libdl.dlsym(lib, :flooty_chat_parse_all), Cvoid,
          (Ptr{Cvoid}, Cstring, Ptr{Ptr{UInt8}}, Ptr{Ptr{UInt8}}, Ptr{Ptr{UInt8}}),
          h, text, r, c, t)
    return (reason = _shim_take(r[]), content = _shim_take(c[]), tools = _shim_take(t[]))
end

_shim_close(h::Ptr{Cvoid}) = (h == C_NULL || SHIM_LIB[] === nothing) ? nothing :
    (ccall(Libdl.dlsym(SHIM_LIB[]::Ptr{Cvoid}, :flooty_chat_close), Cvoid, (Ptr{Cvoid},), h); nothing)

function _has_cuda()
    Sys.islinux() || return false
    (isfile("/etc/nv_tegra_release") || isfile("/proc/driver/nvidia/version")) && return true
    return !isempty(Libdl.find_library(["libcuda.so.1", "libcuda.so"]))
end

"""
    hardware_backend() -> Symbol

Get the preferred GPU backend for the current hardware: `:metal` on macOS,
`:cuda` on Linux systems with an NVIDIA driver, or `:cpu`.
"""
function hardware_backend()
    if Sys.isapple()
        return :metal
    elseif _has_cuda()
        return :cuda
    end
    return :cpu
end

"""
    recommended_gpu_layers() -> Int

Get the default number of layers to offload: all layers on Metal or CUDA,
none on CPU-only systems.
"""
recommended_gpu_layers() = hardware_backend() === :cpu ? 0 : -1

"""
    llama_cpp_artifact_name()

Get the appropriate artifact name for the current platform.
"""
function llama_cpp_artifact_name()
    if Sys.iswindows()
        return "llama_cpp_windows"
    elseif Sys.islinux()
        return "llama_cpp_linux"
    elseif Sys.isapple()
        if Sys.ARCH == :aarch64
            return "llama_cpp_macos_arm64"
        else
            return "llama_cpp_macos_x64"
        end
    else
        error("Unsupported platform: $(Sys.KERNEL) on $(Sys.ARCH)")
    end
end

"""
    llama_cpp_artifact_dir()

Get the directory containing the llama.cpp binaries for the current platform.
"""
function llama_cpp_artifact_dir()
    # libllama is defined in LibLlama and contains the full path to the library
    # The artifact directory is two levels up from the library file
    dirname(dirname(LibLlama.libllama))
end

"""
    libllama_path()

Get the path to the llama shared library.
"""
function libllama_path()
    return LibLlama.libllama
end

"""
    init_backend()

Initialize the llama.cpp backend. In the JLL pattern, this just initializes
the backend state since the library is automatically loaded via ccall.
Must be called before any other operations.
"""
function init_backend()
    # The artifact should already be handled by LibLlama's const libllama
    # This function now just initializes the backend
    @info "Initializing llama.cpp backend..."
    @info "Hardware backend: $(hardware_backend()) (default GPU layers: $(recommended_gpu_layers()))"

    # Verify the library exists
    if !isfile(LibLlama.libllama)
        error("Library not found at $(LibLlama.libllama). Please ensure artifact is downloaded and extracted.")
    end

    @info "Using library: $(LibLlama.libllama)"

    # Load GGML backends from the library directory
    # This is required before loading models
    @info "Loading GGML backends..."
    lib_dir = dirname(LibLlama.libllama)

    # Method 1: Try loading all backends from the specific directory
    try
        LibLlama.ggml_backend_load_all_from_path(lib_dir)
        @info "Backends loaded from: $lib_dir"
    catch e
        @warn "ggml_backend_load_all_from_path() failed: $e"
    end

    # Method 2: Also try loading by name as fallback
    try
        backend_ptr = LibLlama.ggml_backend_init_by_name("CPU", "")
        if backend_ptr != C_NULL
            @info "CPU backend initialized successfully"
        else
            @warn "CPU backend init returned NULL"
        end
    catch e
        @warn "ggml_backend_init_by_name() failed: $e"
    end

    # Method 3: Try init_best as another fallback
    try
        backend_ptr = LibLlama.ggml_backend_init_best()
        if backend_ptr != C_NULL
            @info "Best backend initialized successfully"
        end
    catch e
        @warn "ggml_backend_init_best() failed: $e"
    end

    # Initialize llama backend
    LibLlama.llama_backend_init()

    if hardware_backend() !== :cpu && !supports_gpu_offload()
        @warn "Hardware backend is $(hardware_backend()), but this llama.cpp build lacks GPU offload support"
    end

    @info "Backend initialized successfully"

    return nothing
end

"""
    free_backend()

Free the llama.cpp backend.
"""
function free_backend()
    LibLlama.llama_backend_free()
    # Note: In JLL style, we don't manually close the library
    # Julia's GC will handle cleanup when the module is unloaded
    return nothing
end

# Include low-level bindings
include("LibLlama.jl")
using .LibLlama
using .LibLlama: libllama

export libllama

# =============================================================================
# High-level Types
# =============================================================================

"""
    LLamaModel

High-level wrapper around a llama.cpp model.
"""
function _model_meta_string(model_ptr::Ptr{LibLlama.llama_model}, key::AbstractString)
    model_ptr == C_NULL && return ""
    buf = Vector{Cchar}(undef, 256)
    n = LibLlama.llama_model_meta_val_str(model_ptr, key, buf, length(buf))
    n <= 0 && return ""
    return String(buf[1:n])
end

mutable struct LLamaModel
    ptr::Ptr{LibLlama.llama_model}
    path::String
    n_ctx_train::Int32
    n_embd::Int32
    n_layer::Int32
    architecture::String

    function LLamaModel(ptr::Ptr{LibLlama.llama_model}, path::String)
        model = new(ptr, path, 0, 0, 0, "")
        if ptr != C_NULL
            model.n_ctx_train = LibLlama.llama_model_n_ctx_train(ptr)
            model.n_embd = LibLlama.llama_model_n_embd(ptr)
            model.n_layer = LibLlama.llama_model_n_layer(ptr)
            model.architecture = _model_meta_string(ptr, "general.architecture")
        end
        finalizer(safe_free_model, model)
        return model
    end
end

function safe_free_model(model::LLamaModel)
    if model.ptr != C_NULL
        LibLlama.llama_model_free(model.ptr)
        model.ptr = C_NULL
    end
end

function Base.show(io::IO, model::LLamaModel)
    if model.ptr == C_NULL
        print(io, "LLamaModel(freed)")
    else
        print(io, "LLamaModel(\"$(basename(model.path))\", n_ctx_train=$(model.n_ctx_train), n_embd=$(model.n_embd), n_layer=$(model.n_layer))")
    end
end

"""
    LLamaContext

High-level wrapper around a llama.cpp context.
"""
mutable struct LLamaContext
    ptr::Ptr{LibLlama.llama_context}
    model::LLamaModel
    n_ctx::UInt32
    n_batch::UInt32

    function LLamaContext(ptr::Ptr{LibLlama.llama_context}, model::LLamaModel)
        ctx = new(ptr, model, 0, 0)
        if ptr != C_NULL
            ctx.n_ctx = LibLlama.llama_n_ctx(ptr)
            ctx.n_batch = LibLlama.llama_n_batch(ptr)
        end
        finalizer(safe_free_context, ctx)
        return ctx
    end
end

function safe_free_context(ctx::LLamaContext)
    if ctx.ptr != C_NULL
        LibLlama.llama_free(ctx.ptr)
        ctx.ptr = C_NULL
    end
end

function Base.show(io::IO, ctx::LLamaContext)
    if ctx.ptr == C_NULL
        print(io, "LLamaContext(freed)")
    else
        print(io, "LLamaContext(n_ctx=$(ctx.n_ctx), n_batch=$(ctx.n_batch))")
    end
end

"""
    Sampler

High-level wrapper around a llama.cpp sampler chain.
"""
mutable struct Sampler
    ptr::Ptr{LibLlama.llama_sampler}

    function Sampler(ptr::Ptr{LibLlama.llama_sampler})
        sampler = new(ptr)
        finalizer(safe_free_sampler, sampler)
        return sampler
    end
end

function safe_free_sampler(sampler::Sampler)
    if sampler.ptr != C_NULL
        LibLlama.llama_sampler_free(sampler.ptr)
        sampler.ptr = C_NULL
    end
end

function Base.show(io::IO, sampler::Sampler)
    if sampler.ptr == C_NULL
        print(io, "Sampler(freed)")
    else
        name = LibLlama.llama_sampler_name(sampler.ptr)
        print(io, "Sampler($(name))")
    end
end

"""
    ChatMessage

A message in a chat conversation.
"""
struct ChatMessage
    role::String
    content::String
    thinking::String
    tool_calls::Vector{Any}
    tool_call_id::String
end

ChatMessage(role::AbstractString, content::AbstractString) =
    ChatMessage(String(role), String(content), "", Any[], "")

ChatMessage(; role="", content="", thinking="", tool_calls=Any[], tool_call_id="") =
    ChatMessage(String(role), String(content), String(thinking),
                Any[tool_calls...], String(tool_call_id))

"""
    Batch

Wrapper for llama_batch with multi-sequence support.
Uses the C-allocated memory directly - does not redirect pointers.
"""
mutable struct Batch
    data::LibLlama.llama_batch
    capacity::Int
    n_seq_max::Int

    function Batch(n_tokens::Int, embd::Int=0, n_seq_max::Int=1)
        data = LibLlama.llama_batch_init(Int32(n_tokens), Int32(embd), Int32(n_seq_max))
        batch = new(data, n_tokens, n_seq_max)
        finalizer(free_batch, batch)
        return batch
    end
end

function free_batch(batch::Batch)
    # llama_batch_free takes the struct by value
    # It will free all the internally allocated memory including seq_id arrays
    LibLlama.llama_batch_free(batch.data)
    return nothing
end

function Base.show(io::IO, batch::Batch)
    print(io, "Batch(capacity=$(batch.capacity), n_tokens=$(batch.data.n_tokens), n_seq_max=$(batch.n_seq_max))")
end

"""
    batch_clear!(batch::Batch)

Clear all tokens from the batch.
"""
function batch_clear!(batch::Batch)
    batch.data.n_tokens = Int32(0)
    return batch
end

"""
    batch_add!(batch::Batch, token::Int32, pos::Int, seq_ids::Vector{Int}, logits::Bool)

Add a token to the batch with specific position and sequence IDs.
"""
function batch_add!(batch::Batch, token::Int32, pos::Int, seq_ids::Vector{Int}, logits::Bool)
    n_tokens = batch.data.n_tokens
    n_tokens >= batch.capacity && error("Batch is full ($n_tokens/$(batch.capacity))")
    length(seq_ids) > batch.n_seq_max && error("Too many sequence IDs ($(length(seq_ids)) > $(batch.n_seq_max))")

    i = Int(n_tokens)

    # Set token - token is Ptr{llama_token} = Ptr{Int32}
    unsafe_store!(batch.data.token + i, token)

    # Set position - pos is Ptr{llama_pos} = Ptr{Int32}
    unsafe_store!(batch.data.pos + i, Int32(pos))

    # Set n_seq_id - n_seq_id is Ptr{Int32}
    n_seq = length(seq_ids)
    unsafe_store!(batch.data.n_seq_id + i, Int32(n_seq))

    # Set sequence IDs - seq_id is Ptr{Ptr{llama_seq_id}}
    # First, load the pointer to the i-th sequence ID array
    if batch.data.seq_id != C_NULL
        # Get the pointer to the array of seq_id pointers
        seq_id_ptr_array = batch.data.seq_id
        # Load the pointer to the i-th token's seq_id array
        seq_id_ptr = unsafe_load(seq_id_ptr_array, i + 1)  # 1-based indexing for unsafe_load
        if seq_id_ptr != C_NULL && n_seq > 0
            for (j, seq_id) in enumerate(seq_ids)
                unsafe_store!(seq_id_ptr, Int32(seq_id), j)  # 1-based indexing
            end
        end
    end

    # Set logits flag - logits is Ptr{Int8}
    unsafe_store!(batch.data.logits + i, Int8(logits ? 1 : 0))

    # Update token count in the struct
    batch.data.n_tokens = Int32(i + 1)

    return batch
end

"""
    batch_get_one(tokens::Vector{Int32}, logits_on_last::Bool=true) -> Batch

Create a batch from a single sequence of tokens.
"""
function batch_get_one(tokens::Vector{Int32}, logits_on_last::Bool=true)
    n_tokens = length(tokens)
    batch = Batch(n_tokens, 0, 1)
    for i in 1:n_tokens
        compute_logits = !logits_on_last || (i == n_tokens)
        FlootyLlamaCpp.batch_add!(batch, tokens[i], i-1, [0], compute_logits)
    end
    return batch
end

"""
    batch_get_one_seq(tokens, seq_id)

llama_batch_get_one uses sequence 0. Copy its C batch but retag every token to
`seq_id` so isolated clients sharing a context do not write into each other's KV.
"""
function batch_get_one_seq(tokens::Vector{Int32}, seq_id::Integer)
    batch = LibLlama.llama_batch_get_one(tokens, Int32(length(tokens)))
    seq_id == 0 && return batch
    batch.seq_id == C_NULL && return batch
    for i in 0:(length(tokens) - 1)
        slot_ptr = batch.seq_id + i
        seq_ptr = unsafe_load(slot_ptr)
        seq_ptr == C_NULL && continue
        unsafe_store!(seq_ptr, Int32(seq_id), 1)
    end
    return batch
end

"""
    decode(ctx::LLamaContext, batch::Batch)

Decode a batch of tokens. Returns nothing on success, throws on error.
"""
function decode(ctx::LLamaContext, batch::Batch)
    ctx.ptr != C_NULL || error("Context has been freed")

    result = LibLlama.llama_decode(ctx.ptr, batch.data)
    result != 0 && error("llama_decode failed with code $result")
    return nothing
end

# =============================================================================
# Model Loading
# =============================================================================

function _cstring_ptr(s::AbstractString)
    return Ptr{Cchar}(Base.unsafe_convert(Cstring, String(s)))
end

function _extra_shard_paths(shards, ple)
    paths = String[]
    shards === nothing || append!(paths, String.(shards))
    if ple isa AbstractString
        append!(paths, String.(split(String(ple), ','; keepempty = false)))
    elseif ple !== nothing
        append!(paths, String.(ple))
    end
    return paths
end

function _tensor_override_array(overrides)
    isempty(overrides) && return nothing
    # llama.cpp walks this array until it finds a NULL pattern, so it must be
    # NULL-terminated (see llama-model-loader.cpp: create_tensor).
    result = Vector{LibLlama.llama_model_tensor_buft_override}(undef, length(overrides) + 1)
    result[end] = LibLlama.llama_model_tensor_buft_override(C_NULL, C_NULL)
    keepalive = String[]
    for (i, entry) in enumerate(overrides)
        pattern, device = String(entry[1]), String(entry[2])
        push!(keepalive, pattern, device)
        dev = LibLlama.ggml_backend_dev_by_name(_cstring_ptr(device))
        dev == C_NULL && error("Unknown GGML backend device '$device' for tensor pattern '$pattern'")
        result[i] = LibLlama.llama_model_tensor_buft_override(
            _cstring_ptr(pattern), LibLlama.ggml_backend_dev_buffer_type(dev))
    end
    return result, keepalive
end

function _load_model_paths(paths::Vector{String}, params)
    cpaths = [_cstring_ptr(p) for p in paths]
    GC.@preserve paths cpaths begin
        if length(paths) == 1
            return LibLlama.llama_model_load_from_file(paths[1], params)
        end
        return LibLlama.llama_model_load_from_splits(cpaths, length(cpaths), params)
    end
end

"""
    load_model(path::String; n_gpu_layers::Int=recommended_gpu_layers(),
               use_mmap::Bool=true, use_mlock::Bool=false,
               vocab_only::Bool=false, shards=String[], ple=nothing,
               tensor_overrides=Pair{String,String}[])

Load a GGUF model from file using the artifact-provided llama library.

# Arguments
- `path`: Path to the GGUF model file
- `n_gpu_layers`: Number of layers to offload to GPU (-1 for all); defaults to
  all layers on Metal/CUDA hardware and none on CPU-only systems
- `use_mmap`: Use memory mapping
- `use_mlock`: Force system to keep model in RAM
- `vocab_only`: Only load the vocabulary, not weights
- `shards` / `ple`: extra GGUF shards to load with the main file. This is the
  in-process equivalent of llama-server's `--shard` / `--ple` flag and uses
  `llama_model_load_from_splits` (paths must be in the correct order).
- `tensor_overrides`: vector of `pattern => device` pairs, equivalent to
  llama-server's `-ot`/`--tensor-buft-override` (e.g. `"per_layer_token_embd" => "CPU"`)
- `lazy_mode`: `"on"`, `"off"` or `"auto"`, equivalent to llama-server's
  `-lzm`/`--lazy-mode` (on-demand reading of per-layer embeddings from disk)
"""
function load_model(path::String; n_gpu_layers::Int=recommended_gpu_layers(),
                    use_mmap::Bool=true, use_mlock::Bool=false,
                    vocab_only::Bool=false,
                    shards=nothing, ple=nothing,
                    tensor_overrides=Pair{String,String}[],
                    lazy_mode=nothing)
    paths = String[abspath(String(path))]
    append!(paths, [abspath(String(p)) for p in _extra_shard_paths(shards, ple)])
    unique!(paths)
    for p in paths
        isfile(p) || error("Model file not found: $p")
    end

    params = LibLlama.llama_model_default_params()
    params.n_gpu_layers = Int32(n_gpu_layers)
    params.vocab_only = vocab_only
    params.load_mode = if use_mmap && use_mlock
        LibLlama.LLAMA_LOAD_MODE_MMAP_MLOCK
    elseif use_mmap
        LibLlama.LLAMA_LOAD_MODE_MMAP
    elseif use_mlock
        LibLlama.LLAMA_LOAD_MODE_MLOCK
    else
        LibLlama.LLAMA_LOAD_MODE_NONE
    end

    if lazy_mode !== nothing
        mode = lowercase(String(lazy_mode))
        params.lazy_mode = if mode in ("on", "true", "1", "yes")
            LibLlama.LLAMA_LAZY_MODE_ON
        elseif mode in ("off", "false", "0", "no")
            LibLlama.LLAMA_LAZY_MODE_OFF
        else
            LibLlama.LLAMA_LAZY_MODE_AUTO
        end
    end

    overrides = _tensor_override_array(tensor_overrides)
    ptr = if overrides === nothing
        _load_model_paths(paths, params)
    else
        override_array, keepalive = overrides
        GC.@preserve override_array keepalive begin
            params.tensor_buft_overrides = pointer(override_array)
            _load_model_paths(paths, params)
        end
    end

    if ptr == C_NULL
        error("Failed to load model from $(join(paths, ", "))")
    end

    return LLamaModel(ptr, paths[1])
end

"""
    create_context(model::LLamaModel; n_ctx::Int=0, n_batch::Int=512,
                   n_ubatch::Int=0, n_threads::Int=Sys.CPU_THREADS,
                   n_parallel::Int=1, type_k=nothing, type_v=nothing,
                   flash_attn=nothing)

Create a context from a loaded model. `type_k`/`type_v` accept `ggml_type`
values (e.g. `LibLlama.GGML_TYPE_Q8_0`) and `flash_attn` a Bool, matching the
llama-server `-ctk`/`-ctv`/`-fa` flags. `n_ubatch` matches `-ub` and is left at
llama.cpp's default when 0.
"""
function create_context(model::LLamaModel; n_ctx::Int=0, n_batch::Int=512,
                        n_ubatch::Int=0, n_threads::Int=Sys.CPU_THREADS,
                        n_parallel::Int=1, type_k=nothing, type_v=nothing,
                        flash_attn=nothing)
    model.ptr != C_NULL || error("Model has been freed")

    params = LibLlama.llama_context_default_params()
    n_ctx > 0 && (params.n_ctx = Cuint(n_ctx))
    n_batch > 0 && (params.n_batch = Cuint(n_batch))
    n_ubatch > 0 && (params.n_ubatch = Cuint(n_ubatch))
    n_parallel > 0 && (params.n_seq_max = Cuint(n_parallel))
    params.n_threads = Cint(n_threads)
    params.n_threads_batch = Cint(n_threads)
    type_k === nothing || (params.type_k = LibLlama.ggml_type(Int(type_k)))
    type_v === nothing || (params.type_v = LibLlama.ggml_type(Int(type_v)))
    if flash_attn !== nothing
        params.flash_attn_type = flash_attn ?
            LibLlama.LLAMA_FLASH_ATTN_TYPE_ENABLED : LibLlama.LLAMA_FLASH_ATTN_TYPE_DISABLED
    end

    if model.architecture == "dflash"
        error("model '$(basename(model.path))' uses dflash; llama.cpp requires ctx_other and cannot create a standalone context")
    end

    ptr = LibLlama.llama_init_from_model(model.ptr, params)

    if ptr == C_NULL
        error("Failed to create context from model")
    end

    return LLamaContext(ptr, model)
end

# =============================================================================
# Tokenization
# =============================================================================

"""
    tokenize(model::LLamaModel, text::String; add_special::Bool=true,
             parse_special::Bool=false) -> Vector{Int32}

Tokenize text using the model's vocabulary.
"""
function tokenize(model::LLamaModel, text::String; add_special::Bool=true,
                  parse_special::Bool=false)
    model.ptr != C_NULL || error("Model has been freed")

    vocab = LibLlama.llama_model_get_vocab(model.ptr)
    vocab == C_NULL && error("Failed to get vocabulary")

    # Use BYTE length (ncodeunits), not character length: llama_tokenize takes a
    # byte length. Passing `length(text)` truncates any prompt containing
    # multibyte chars (—, …, →, CJK, emoji) at the tail — which cuts the
    # generation-prompt prefill and makes the model emit control-token garbage.
    n_bytes = ncodeunits(text)
    n_tokens_max = n_bytes + 4
    tokens = Vector{LibLlama.llama_token}(undef, n_tokens_max)

    result = LibLlama.llama_tokenize(
        vocab, text, Int32(n_bytes), tokens, Int32(n_tokens_max), add_special, parse_special
    )

    if result < 0
        # llama.cpp returns the (negative) required capacity; grow and retry.
        need = -result
        resize!(tokens, need)
        result = LibLlama.llama_tokenize(
            vocab, text, Int32(n_bytes), tokens, Int32(need), add_special, parse_special
        )
        result < 0 && error("Tokenization failed")
    end

    return tokens[1:result]
end

"""
    detokenize(model::LLamaModel, tokens::Vector{Int32}; remove_special::Bool=true) -> String

Convert tokens back to text.
"""
function detokenize(model::LLamaModel, tokens::Vector{Int32};
                    remove_special::Bool=true)
    model.ptr != C_NULL || error("Model has been freed")

    vocab = LibLlama.llama_model_get_vocab(model.ptr)
    vocab == C_NULL && error("Failed to get vocabulary")

    text_len_max = length(tokens) * 16 + 1
    text = Vector{UInt8}(undef, text_len_max)

    result = LibLlama.llama_detokenize(
        vocab, tokens, Int32(length(tokens)), text, Int32(text_len_max),
        remove_special, false
    )

    if result < 0
        error("Detokenization failed")
    end

    return String(text[1:result])
end

"""
    token_to_piece(model::LLamaModel, token::Int32; special::Bool=false) -> String

Convert a single token to its string representation.
"""
function token_to_piece_bytes(model::LLamaModel, token::Int32; special::Bool=false)
    model.ptr != C_NULL || error("Model has been freed")

    vocab = LibLlama.llama_model_get_vocab(model.ptr)
    vocab == C_NULL && error("Failed to get vocabulary")

    buf = Vector{UInt8}(undef, 512)
    result = LibLlama.llama_token_to_piece(vocab, token, buf, Int32(length(buf)), Int32(0), special)
    result < 0 && return UInt8[]
    return buf[1:result]
end

function token_to_piece(model::LLamaModel, token::Int32; special::Bool=false)
    return String(token_to_piece_bytes(model, token; special = special))
end

"""
Return the byte index of the last complete UTF-8 sequence in `buf`. A token may
end in the middle of a multi-byte character; callers hold the trailing bytes
until the next token completes them instead of decoding each token separately
(which would produce U+FFFD replacement characters).
"""
function _utf8_complete_prefix(buf::Vector{UInt8})
    n = length(buf)
    n == 0 && return 0
    start = n
    while start > 1 && start > n - 3 && (buf[start] & 0xC0) == 0x80
        start -= 1
    end
    lead = buf[start]
    need = if lead < 0x80
        1
    elseif (lead & 0xE0) == 0xC0
        2
    elseif (lead & 0xF0) == 0xE0
        3
    elseif (lead & 0xF8) == 0xF0
        4
    else
        1
    end
    return (n - start + 1) >= need ? n : start - 1
end

# =============================================================================
# Generation
# =============================================================================

"""
    generate(ctx::LLamaContext, prompt::String; n_predict::Int=128,
             sampler::Union{Sampler,Nothing}=nothing, callback::Union{Function,Nothing}=nothing,
             on_thinking::Union{Function,Nothing}=nothing, thinking_prefill::Bool=false,
             stop_tokens::Vector{Int32}=Int32[]) -> String

Generate text from a prompt. Model reasoning inside ` thinking...</think>` is
routed to `on_thinking` when provided; `callback` then receives only the
answer. `thinking_prefill` should be true when the rendered prompt ends with
an opening ` thinking` (as Qwen templates do for the assistant turn).
"""
function generate(ctx::LLamaContext, prompt::String; n_predict::Int=128,
                  sampler::Union{Sampler,Nothing}=nothing,
                  callback::Union{Function,Nothing}=nothing,
                  on_thinking::Union{Function,Nothing}=nothing,
                  on_tool_call::Union{Function,Nothing}=nothing,
                  thinking_prefill::Bool=false,
                  chat_records::AbstractString="",
                  seq_id::Int=0, n_past::Int=0,
                  restore_state::Union{Nothing,Vector{UInt8}}=nothing,
                  on_prefilled::Union{Nothing,Function}=nothing,
                  token_sink::Union{Nothing,Vector{Int32}}=nothing,
                  finish_ref::Union{Nothing,Ref{String}}=nothing,
                  cancel_check::Union{Nothing,Function}=nothing,
                  stop_tokens::Vector{Int32}=Int32[],
                  add_special::Bool=true,
                  parse_special::Bool=false)
    ctx.ptr != C_NULL || error("Context has been freed")

    # Delegate output parsing to llama.cpp when the shim is available.
    # Prompt rendering uses the shim; output parsing stays here on raw channel markers.
    use_shim = false
    shim_h = use_shim ? _shim_open(Ptr{Cvoid}(ctx.model.ptr), chat_records) : Ptr{Cvoid}(0)
    use_shim = use_shim && shim_h != C_NULL

    vocab = LibLlama.llama_model_get_vocab(ctx.model.ptr)

    if sampler === nothing
        sampler = sampler_greedy()
    end

    prompt_tokens = tokenize(ctx.model, prompt;
                             add_special = add_special,
                             parse_special = parse_special)

    function prefill_from!(first_index::Int)
        n_batch = Int32(min(length(prompt_tokens) - first_index + 1, ctx.n_batch))
        for i in first_index:n_batch:length(prompt_tokens)
            n_tokens = Int32(min(n_batch, length(prompt_tokens) - i + 1))
            if seq_id == 0 && first_index == 1
                # Proven fast path for the shared logical slot.
                batch_tokens = prompt_tokens[i:(i + n_tokens - 1)]
                batch = LibLlama.llama_batch_get_one(batch_tokens, n_tokens)
                result = LibLlama.llama_decode(ctx.ptr, batch)
            else
                # Isolated slots must tag every token with their own sequence.
                # Positions stay absolute (M-RoPE safe).
                batch = batch_get_one_seq(prompt_tokens[i:(i + n_tokens - 1)], seq_id)
                result = LibLlama.llama_decode(ctx.ptr, batch)
            end
            result != 0 && error("llama_decode failed with code $result")
            # Long prefills must stay cancellable: check between batches.
            if cancel_check !== nothing && cancel_check() == false
                return false
            end
        end
        return true
    end

    prefill_ok = true
    if n_past == length(prompt_tokens)
        # Exact prompt already in KV and logits are live in this session
        # (Hub only passes n_past==len when the engine has decoded before;
        # after a fresh restore it clears and full-prefills instead).
    elseif n_past > 0 && n_past < length(prompt_tokens)
        try
            prefill_ok = prefill_from!(n_past + 1)
        catch err
            # A stale/incompatible prefix must never break generation: drop KV
            # and re-prefill the whole prompt from position 0.
            @debug "prefix prefill failed; falling back to full prefill" exception = err
            memory_clear!(ctx)
            prefill_ok = prefill_from!(1)
        end
    else
        prefill_ok = prefill_from!(1)
    end
    if !prefill_ok
        finish_ref === nothing || (finish_ref[] = "cancelled")
        return ""
    end
    on_prefilled === nothing || on_prefilled(seq_id)

    output_text = IOBuffer()

    # Qwen-style templates put chain-of-thought inside  thinking...</think>.
    # Split it from the answer so the HTTP layer can expose it as
    # `reasoning_content` / `thinking` rather than ordinary content.
    think_open = REASONING_OPEN
    think_close = REASONING_CLOSE
    think_state = thinking_prefill ? :thinking : :undecided
    think_buf = ""

    # Qwen4 can also mark channel transitions with dedicated control tokens,
    # which decode to an empty piece. Map them to splitter states by token id.
    channel_ids = Dict{Int32,Symbol}()
    for (text, sym) in ((REASONING_OPEN, :thinking),
                        (REASONING_CLOSE, :content))
        ids = try
            tokenize(ctx.model, text; add_special=false, parse_special=true)
        catch
            Int32[]
        end
        length(ids) == 1 && (channel_ids[ids[1]] = sym)
    end

    function token_id(text)
        ids = try
            tokenize(ctx.model, text; add_special=false, parse_special=true)
        catch
            Int32[]
        end
        return length(ids) == 1 ? ids[1] : Int32(-1)
    end
    tool_open_id = token_id(TOOL_CALL_OPEN)
    tool_close_id = token_id(TOOL_CALL_CLOSE)

    # Some models (MiniCPM) wrap tool payloads in `<function .../>` markup
    # whose tag tokens decode to empty pieces. Make those structural tokens
    # visible so protocol layers receive the complete raw block.
    special_visible = Dict{Int32,String}()
    for text in ("<function", "</function>", "<parameter", "</parameter>",
                 "<tool_call", "</tool_call>")
        ids = tokenize(ctx.model, text; add_special=false, parse_special=true)
        length(ids) == 1 && (special_visible[ids[1]] = text)
    end
    tool_markup_open = Set(("<function", "<tool_call"))
    tool_markup_close = Set(("</function>", "</tool_call>"))

    in_tool = false
    tool_buf = IOBuffer()

    function emit_thinking(text)
        isempty(text) && return true
        if on_thinking !== nothing
            cont = on_thinking(text)
            return cont === false ? false : true
        end
        callback === nothing && return true
        return callback(text)
    end

    function emit_content(text)
        isempty(text) && return true
        callback === nothing && return true
        return callback(text)
    end

    # Emit one shim step's deltas (reasoning -> on_thinking, content/tools ->
    # callback). Content is also appended to output_text so the return value is
    # the answer text.
    function emit_shim(st)
        if !isempty(st.reason)
            emit_thinking(st.reason) || return false
        end
        if !isempty(st.content)
            write(output_text, st.content)
            emit_content(st.content) || return false
        end
        for arg in split(st.tools, '\n')
            isempty(arg) && continue
            if on_tool_call !== nothing
                on_tool_call(String(arg))
            else
                write(output_text, TOOL_CALL_OPEN * String(arg) * TOOL_CALL_CLOSE)
                emit_content(TOOL_CALL_OPEN * String(arg) * TOOL_CALL_CLOSE) || return false
            end
        end
        return true
    end

    function route_piece(piece)
        if use_shim
            return true   # accumulate; llama.cpp parses the full text at the end
        end
        if in_tool
            print(tool_buf, piece)
            return true
        end
        think_buf *= piece
        while !isempty(think_buf)
            if think_state === :undecided
                if startswith(think_buf, think_open)
                    think_state = :thinking
                    think_buf = think_buf[length(think_open) + 1:end]
                elseif startswith(think_open, think_buf)
                    return true
                else
                    think_state = :content
                end
            elseif think_state === :thinking
                idx = findfirst(think_close, think_buf)
                if idx === nothing
                    keep = length(think_close) - 1
                    n = length(think_buf)
                    if n > keep
                        cut = prevind(think_buf, n - keep + 1)
                        emit_thinking(think_buf[1:prevind(think_buf, cut)]) || return false
                        think_buf = think_buf[cut:end]
                    end
                    return true
                else
                    before = think_buf[1:prevind(think_buf, first(idx))]
                    emit_thinking(before) || return false
                    think_buf = think_buf[nextind(think_buf, last(idx)):end]
                    think_state = :content
                end
            else
                text = think_buf
                think_buf = ""
                return emit_content(text)
            end
        end
        return true
    end

    utf8_pending = UInt8[]
    function push_token_bytes(bytes)
        isempty(bytes) && return true
        append!(utf8_pending, bytes)
        cut = _utf8_complete_prefix(utf8_pending)
        cut == 0 && return true
        text = String(utf8_pending[1:cut])
        utf8_pending = utf8_pending[cut + 1:end]
        write(output_text, text)
        return route_piece(text)
    end

    # Some reasoning models emit EOG while still inside their thinking channel.
    # Force one or two explicit `</think>` transitions so the final answer is
    # not silently dropped.
    forced_closes = 0
    extra_pos = 0

    function force_thinking_close!(base_pos::Int)
        isempty(think_buf) || emit_thinking(think_buf)
        think_buf = ""
        think_state = :content
        close_tokens = tokenize(ctx.model, REASONING_CLOSE;
                                add_special = false, parse_special = true)
        isempty(close_tokens) && return nothing
        batch = Batch(length(close_tokens), 0, 1)
        for (j, t) in enumerate(close_tokens)
            batch_add!(batch, t, base_pos + j - 1, [seq_id], j == length(close_tokens))
            token_sink === nothing || push!(token_sink, t)
        end
        result = GC.@preserve batch LibLlama.llama_decode(ctx.ptr, batch.data)
        result == 0 || error("llama_decode failed while closing thinking")
        return length(close_tokens)
    end

    limit = n_predict
    i = 0
    extended = false
    while i < limit
        i += 1
        # Per-token cancellation/deadline check: with the shim parser, output
        # callbacks only fire on parser emits, so without this a silent
        # generation wedges until the token budget runs out.
        if cancel_check !== nothing && cancel_check() == false
            break
        end
        new_token_id = LibLlama.llama_sampler_sample(sampler.ptr, ctx.ptr, Int32(-1))

        if new_token_id == LibLlama.LLAMA_TOKEN_NULL || new_token_id in stop_tokens
            break
        elseif LibLlama.llama_vocab_is_eog(vocab, new_token_id)
            if think_state === :thinking && forced_closes < 2
                n = something(force_thinking_close!(length(prompt_tokens) + i - 1 + extra_pos), 0)
                extra_pos += n
                forced_closes += 1
                continue
            end
            if think_state === :thinking
                println(stderr, "[flooty] EOG while still thinking after force-close retries at step=",
                        i, " limit=", limit); flush(stderr)
            end
            break
        end
        token_sink === nothing || push!(token_sink, new_token_id)

        if use_shim
            st = _shim_step(shim_h, Int(new_token_id); partial = true)
            emit_shim(st) || break
        elseif new_token_id == tool_open_id
            in_tool = true
            tool_buf = IOBuffer()
        elseif new_token_id == tool_close_id
            in_tool = false
            block = String(take!(tool_buf))
            if on_tool_call !== nothing
                on_tool_call(block)
            else
                emit_content(TOOL_CALL_OPEN * block * TOOL_CALL_CLOSE)
            end
        else
            transition = get(channel_ids, new_token_id, nothing)
            if transition !== nothing
                if !isempty(think_buf)
                    think_state === :thinking ? emit_thinking(think_buf) : emit_content(think_buf)
                    think_buf = ""
                end
                think_state = transition
            else
                visible = get(special_visible, new_token_id, nothing)
                if visible === nothing && isempty(token_to_piece_bytes(ctx.model, new_token_id))
                    # Some markup is split across special tokens whose text is
                    # invisible in the plain decoding (e.g. `<param`, `eter`).
                    piece = token_to_piece(ctx.model, new_token_id; special = true)
                    if !isempty(piece) &&
                       (occursin("param", piece) || occursin("function", piece) ||
                        occursin("tool_call", piece))
                        visible = piece
                    end
                end
                if visible !== nothing
                    if visible in tool_markup_open && !in_tool
                        in_tool = true
                        tool_buf = IOBuffer()
                    end
                    if in_tool
                        print(tool_buf, visible)
                        if visible in tool_markup_close
                            in_tool = false
                            block = String(take!(tool_buf))
                            if on_tool_call !== nothing
                                on_tool_call(block)
                            else
                                emit_content(TOOL_CALL_OPEN * block * TOOL_CALL_CLOSE)
                            end
                        end
                    else
                        route_piece(visible) || break
                    end
                else
                    should_continue = push_token_bytes(token_to_piece_bytes(ctx.model, new_token_id))
                    should_continue || break
                end
            end
        end

        batch = Batch(1, 0, 1)
        batch_add!(batch, new_token_id, length(prompt_tokens) + i - 1 + extra_pos,
                   [seq_id], true)
        result = GC.@preserve batch LibLlama.llama_decode(ctx.ptr, batch.data)
        if result != 0
            break
        end

        # Graceful exhaustion: if the budget runs out mid-thinking, close the
        # think block explicitly and grant a bounded bonus so an answer can
        # still be produced instead of an abrupt reasoning-only truncation.
        if i >= limit && think_state === :thinking && !extended
            extended = true
            n = something(force_thinking_close!(length(prompt_tokens) + i + extra_pos), 0)
            extra_pos += n
            limit += min(n_predict, 16384)
        end
    end
    finish_ref === nothing || (finish_ref[] = i >= limit ? "length" : "stop")

    if !isempty(utf8_pending)
        text = String(copy(utf8_pending))
        write(output_text, text)
        route_piece(text)
        utf8_pending = UInt8[]
    end

    if use_shim
        st = _shim_step(shim_h, -1; partial = false)   # finish
        emit_shim(st)
        _shim_close(shim_h)
        return String(take!(output_text))
    end

    if in_tool && position(tool_buf) > 0
        block = String(take!(tool_buf))
        if on_tool_call !== nothing
            on_tool_call(block)
        else
            emit_content(TOOL_CALL_OPEN * block * TOOL_CALL_CLOSE)
        end
    end

    if !isempty(think_buf)
        think_state === :thinking ? emit_thinking(think_buf) : emit_content(think_buf)
        think_buf = ""
    end

    return String(take!(output_text))
end

# =============================================================================
# Samplers
# =============================================================================

"""
    sampler_greedy() -> Sampler

Create a greedy sampler (always picks the most likely token).
"""
function sampler_greedy()
    # Create the greedy sampler
    greedy_ptr = LibLlama.llama_sampler_init_greedy()
    greedy_ptr == C_NULL && error("Failed to create greedy sampler")
    
    # Create a sampler chain and add the greedy sampler to it
    params = LibLlama.llama_sampler_chain_default_params()
    chain_ptr = LibLlama.llama_sampler_chain_init(params)
    chain_ptr == C_NULL && error("Failed to create sampler chain")
    
    LibLlama.llama_sampler_chain_add(chain_ptr, greedy_ptr)
    
    return Sampler(chain_ptr)
end

"""
    sampler_dist(seed::UInt32=0) -> Sampler

Create a distribution sampler with random seed.
"""
function sampler_dist(seed::UInt32=0)
    ptr = LibLlama.llama_sampler_init_dist(seed)
    ptr == C_NULL && error("Failed to create dist sampler")
    return Sampler(ptr)
end

"""
    sampler_top_k(k::Int) -> Sampler

Create a top-k sampler.
"""
function sampler_top_k(k::Int)
    ptr = LibLlama.llama_sampler_init_top_k(Int32(k))
    ptr == C_NULL && error("Failed to create top-k sampler")
    return Sampler(ptr)
end

"""
    sampler_top_p(p::Float32, min_keep::Int=1) -> Sampler

Create a top-p (nucleus) sampler.
"""
function sampler_top_p(p::Float32, min_keep::Int=1)
    ptr = LibLlama.llama_sampler_init_top_p(p, UInt(min_keep))
    ptr == C_NULL && error("Failed to create top-p sampler")
    return Sampler(ptr)
end

"""
    sampler_min_p(p::Float32, min_keep::Int=1) -> Sampler

Create a min-p sampler.
"""
function sampler_min_p(p::Float32, min_keep::Int=1)
    ptr = LibLlama.llama_sampler_init_min_p(p, UInt(min_keep))
    ptr == C_NULL && error("Failed to create min-p sampler")
    return Sampler(ptr)
end

"""
    sampler_penalties(n_vocab::Int; last_n::Int=64, repeat_penalty=1.0f0,
                      frequency_penalty=0.0f0, presence_penalty=0.0f0) -> Sampler

Create a penalty sampler.
"""
function sampler_penalties(n_vocab::Int; last_n::Int=64,
                           repeat_penalty::Float32=1.0f0,
                           frequency_penalty::Float32=0.0f0,
                           presence_penalty::Float32=0.0f0)
    ptr = LibLlama.llama_sampler_init_penalties(
        Int32(n_vocab), Int32(last_n), repeat_penalty,
        frequency_penalty, presence_penalty)
    ptr == C_NULL && error("Failed to create penalties sampler")
    return Sampler(ptr)
end

"""
    sampler_temperature(t::Float32) -> Sampler

Create a temperature sampler.
"""
function sampler_temperature(t::Float32)
    ptr = LibLlama.llama_sampler_init_temp(t)
    ptr == C_NULL && error("Failed to create temperature sampler")
    return Sampler(ptr)
end

"""
    sampler_chain(samplers::Vector{Sampler}) -> Sampler

Chain multiple samplers together.
"""
function sampler_chain(samplers::Vector{Sampler})
    params = LibLlama.llama_sampler_chain_default_params()
    chain_ptr = LibLlama.llama_sampler_chain_init(params)
    chain_ptr == C_NULL && error("Failed to create sampler chain")

    for sampler in samplers
        sampler.ptr != C_NULL || error("Sampler has been freed")
        LibLlama.llama_sampler_chain_add(chain_ptr, sampler.ptr)
        sampler.ptr = C_NULL
    end

    return Sampler(chain_ptr)
end

# =============================================================================
# Chat Templates
# =============================================================================

"""
    apply_chat_template(model::LLamaModel, messages::Vector{ChatMessage};
                        add_generation_prompt::Bool=true) -> String

Apply the model's chat template to a conversation.
"""
function _shim_render(model_ptr::Ptr{Cvoid}, messages; add_generation_prompt::Bool = true,
                      enable_thinking::Bool = true)
    lib = _shim_lib()
    lib === nothing && return nothing
    buf = IOBuffer()
    for m in messages
        print(buf, m.role, '\x1f', m.content, '\x1f', m.thinking, '\x1f')
        for (i, c) in enumerate(m.tool_calls)
            i > 1 && print(buf, '\x1c')
            args = get(c, :arguments, "")
            args_s = args isa AbstractString ? String(args) : JSON.json(args)
            print(buf, get(c, :name, ""), '\x1d', args_s, '\x1d', get(c, :id, ""))
        end
        print(buf, '\x1f', m.tool_call_id, '\x1e')
    end
    payload = String(take!(buf))
    sym = Libdl.dlsym(lib, :flooty_chat_render2; throw_error = false)
    ptr = if sym !== nothing
        ccall(sym, Ptr{UInt8}, (Ptr{Cvoid}, Cstring, Cint, Cint), model_ptr, payload,
              Cint(add_generation_prompt ? 1 : 0), Cint(enable_thinking ? 1 : 0))
    elseif enable_thinking
        ccall(Libdl.dlsym(lib, :flooty_chat_render), Ptr{UInt8},
              (Ptr{Cvoid}, Cstring, Cint), model_ptr, payload,
              Cint(add_generation_prompt ? 1 : 0))
    else
        C_NULL
    end
    ptr == C_NULL && return nothing
    return _shim_take(ptr)
end

function apply_chat_template(model::LLamaModel, messages::Vector{ChatMessage};
                             add_generation_prompt::Bool=true,
                             enable_thinking::Bool=true)
    model.ptr != C_NULL || error("Model has been freed")

    # Prefer llama.cpp's real template engine (jinja + autoparser) via the shim;
    # fall back to the built-in template list when the shim is unavailable.
    rendered = _shim_render(Ptr{Cvoid}(model.ptr), messages;
                            add_generation_prompt = add_generation_prompt,
                            enable_thinking = enable_thinking)
    rendered === nothing || return rendered

    chat_ptrs = LibLlama.llama_chat_message[]
    for msg in messages
        role_ptr = Base.unsafe_convert(Cstring, msg.role)
        content_ptr = Base.unsafe_convert(Cstring, msg.content)
        push!(chat_ptrs, LibLlama.llama_chat_message(role_ptr, content_ptr))
    end

    buf_size = 4096
    buf = Vector{UInt8}(undef, buf_size)

    tmpl = LibLlama.llama_model_chat_template(model.ptr, C_NULL)
    result = LibLlama.llama_chat_apply_template(
        tmpl, chat_ptrs, length(chat_ptrs), add_generation_prompt, buf, Int32(buf_size)
    )

    if result < 0
        error("Chat template application failed")
    elseif result >= buf_size
        # llama.cpp returns the required buffer size when the supplied one is
        # too small; it does not always report a negative error.
        buf_size = result + 1
        buf = Vector{UInt8}(undef, buf_size)
        result = LibLlama.llama_chat_apply_template(
            tmpl, chat_ptrs, length(chat_ptrs), add_generation_prompt, buf, Int32(buf_size)
        )
        result < 0 && error("Chat template application failed")
    end

    return String(buf[1:result])
end

# =============================================================================
# KV Cache / Memory Management
# =============================================================================

"""
    get_memory(ctx::LLamaContext)

Get the memory (KV cache) from a context.
"""
function get_memory(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    return LibLlama.llama_get_memory(ctx.ptr)
end

"""
    memory_clear!(mem; preserve_data::Bool=false)

Clear the KV cache. Set preserve_data=true to keep the data (just reset positions).
"""
function memory_clear!(mem; preserve_data::Bool=false)
    LibLlama.llama_memory_clear(mem, preserve_data)
    return nothing
end

"""
    memory_clear!(ctx::LLamaContext)

Clear the KV cache for a context (convenience method).
"""
function memory_clear!(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    LibLlama.llama_memory_clear(LibLlama.llama_get_memory(ctx.ptr), false)
    return nothing
end

"""
    memory_seq_copy!(mem, src_seq_id::Int, dst_seq_id::Int, p0::Int=-1, p1::Int=-1)

Copy a sequence in the KV cache from src to dst.
p0 and p1 define the range to copy (-1 means all).
"""
function memory_seq_copy!(mem, src_seq_id::Int, dst_seq_id::Int, p0::Int=-1, p1::Int=-1)
    LibLlama.llama_memory_seq_cp(mem, Int32(src_seq_id), Int32(dst_seq_id), Int32(p0), Int32(p1))
    return nothing
end

"""
    memory_seq_remove!(mem, seq_id::Int, p0::Int=-1, p1::Int=-1) -> Bool

Remove a sequence range from the KV cache. Returns true on success.
"""
function memory_seq_remove!(mem, seq_id::Int, p0::Int=-1, p1::Int=-1)
    return LibLlama.llama_memory_seq_rm(mem, Int32(seq_id), Int32(p0), Int32(p1))
end

"""
    memory_seq_keep!(mem, seq_id::Int)

Keep only the specified sequence, remove all others.
"""
function memory_seq_keep!(mem, seq_id::Int)
    LibLlama.llama_memory_seq_keep(mem, Int32(seq_id))
    return nothing
end

"""
    memory_seq_add!(mem, seq_id::Int, p0::Int, p1::Int, delta::Int)

Add delta to positions [p0, p1) in sequence.
"""
function memory_seq_add!(mem, seq_id::Int, p0::Int, p1::Int, delta::Int)
    LibLlama.llama_memory_seq_add(mem, Int32(seq_id), Int32(p0), Int32(p1), Int32(delta))
    return nothing
end

"""
    memory_seq_div!(mem, seq_id::Int, p0::Int, p1::Int, divisor::Int)

Divide positions [p0, p1) in sequence by divisor.
"""
function memory_seq_div!(mem, seq_id::Int, p0::Int, p1::Int, divisor::Int)
    LibLlama.llama_memory_seq_div(mem, Int32(seq_id), Int32(p0), Int32(p1), Int32(divisor))
    return nothing
end

# =============================================================================
# Embeddings
# =============================================================================

"""
    pooling_type(ctx::LLamaContext) -> Symbol

Get the pooling type for embeddings.
Returns :none, :mean, :cls, or :rank.
"""
function pooling_type(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    pt = LibLlama.llama_pooling_type(ctx.ptr)
    if pt == 0
        return :none
    elseif pt == 1
        return :mean
    elseif pt == 2
        return :cls
    elseif pt == 3
        return :rank
    else
        return :unknown
    end
end

"""
    get_embeddings(ctx::LLamaContext) -> Vector{Float32}

Get embeddings for the current context state.
Only valid when pooling_type is not :none.
"""
function get_embeddings(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    n_embd = ctx.model.n_embd
    ptr = LibLlama.llama_get_embeddings(ctx.ptr)
    ptr == C_NULL && error("No embeddings available")
    return unsafe_wrap(Vector{Float32}, ptr, n_embd; own=false)
end

"""
    get_embeddings_ith(ctx::LLamaContext, i::Int) -> Vector{Float32}

Get embeddings for the i-th token in the batch.
"""
function get_embeddings_ith(ctx::LLamaContext, i::Int)
    ctx.ptr != C_NULL || error("Context has been freed")
    n_embd = ctx.model.n_embd
    ptr = LibLlama.llama_get_embeddings_ith(ctx.ptr, Int32(i))
    ptr == C_NULL && error("No embeddings available for token $i")
    return unsafe_wrap(Vector{Float32}, ptr, n_embd; own=false)
end

"""
    get_embeddings_seq(ctx::LLamaContext, seq_id::Int) -> Vector{Float32}

Get embeddings for a specific sequence.
"""
function get_embeddings_seq(ctx::LLamaContext, seq_id::Int)
    ctx.ptr != C_NULL || error("Context has been freed")
    n_embd = ctx.model.n_embd
    ptr = LibLlama.llama_get_embeddings_seq(ctx.ptr, Int32(seq_id))
    ptr == C_NULL && error("No embeddings available for sequence $seq_id")
    return unsafe_wrap(Vector{Float32}, ptr, n_embd; own=false)
end

"""
    max_parallel_sequences() -> Int

Get the maximum number of parallel sequences supported.
"""
function max_parallel_sequences()
    return Int(LibLlama.llama_max_parallel_sequences())
end

# ── KV slot manager (foundation for flexible slots + cache) ──────────────────
export SlotManager, prefix_kv_key, slot_acquire!, slot_stash!, slot_restore!, slot_release!

"""
    SlotManager(ctx; n_slots)

Bookkeeping for llama.cpp KV-cache slots (one per sequence id). Lets Flooty reuse
a prompt prefix's KV, stash/restore a slot's state, and evict LRU — the flexible
slots+KV layer on top of llama.cpp (Ollama-like, but ours). `slot_acquire!`
returns the sequence id a request should decode on; `slot_stash!`/`slot_restore!`
move KV state in/out; `slot_release!` frees or caches it.
"""
mutable struct SlotManager
    ctx::LLamaContext
    lock::ReentrantLock
    free::Vector{Int}
    state::Dict{Int,Vector{UInt8}}
    key_of::Dict{Int,UInt64}
    by_key::Dict{UInt64,Int}
    lru::Vector{Int}
    capacity::Int
end

function SlotManager(ctx::LLamaContext; n_slots::Integer = 1)
    n = max(1, Int(n_slots))
    SlotManager(ctx, ReentrantLock(), collect(1:n), Dict{Int,Vector{UInt8}}(),
                Dict{Int,UInt64}(), Dict{UInt64,Int}(), Int[], n)
end

"Stable hash of a prompt prefix, used as the KV reuse key."
prefix_kv_key(s::AbstractString)::UInt64 = hash(String(s), UInt64(0xcbf29ce484222325))

function _slot_touch!(mgr::SlotManager, seq::Integer)
    idx = findfirst(==(Int(seq)), mgr.lru)
    idx === nothing || deleteat!(mgr.lru, idx)
    push!(mgr.lru, Int(seq))
    return nothing
end

"Acquire a sequence id for a request whose prompt prefix hashes to `key`."
function slot_acquire!(mgr::SlotManager, key::UInt64)::Int
    return lock(mgr.lock) do
        if haskey(mgr.by_key, key)
            seq = mgr.by_key[key]
            haskey(mgr.state, seq) && slot_restore!(mgr, seq)
            _slot_touch!(mgr, seq)
            return seq
        end
        if !isempty(mgr.free)
            seq = pop!(mgr.free)
            mgr.key_of[seq] = key; mgr.by_key[key] = seq
            _slot_touch!(mgr, seq)
            return seq
        end
        seq = popfirst!(mgr.lru)                      # evict least-recently-used
        try; memory_seq_remove!(get_memory(mgr.ctx), seq); catch; end
        haskey(mgr.key_of, seq) && delete!(mgr.by_key, mgr.key_of[seq])
        delete!(mgr.state, seq)
        mgr.key_of[seq] = key; mgr.by_key[key] = seq
        _slot_touch!(mgr, seq)
        return seq
    end
end

"Capture a slot's KV state in memory for later reuse."
function slot_stash!(mgr::SlotManager, seq::Integer)
    return lock(mgr.lock) do
        try
            mgr.state[Int(seq)] = save_seq_state(mgr.ctx, Int(seq))
            return true
        catch
            return false
        end
    end
end

"Restore a slot's stashed KV state into its sequence."
function slot_restore!(mgr::SlotManager, seq::Integer)
    return lock(mgr.lock) do
        haskey(mgr.state, Int(seq)) || return false
        try
            load_seq_state!(mgr.ctx, mgr.state[Int(seq)], Int(seq))
            return true
        catch
            return false
        end
    end
end

"Release a slot, optionally caching its KV state by its key."
function slot_release!(mgr::SlotManager, seq::Integer; cache::Bool = true)
    lock(mgr.lock) do
        cache && slot_stash!(mgr, seq)
        Int(seq) in mgr.free || push!(mgr.free, Int(seq))
        idx = findfirst(==(Int(seq)), mgr.lru); idx === nothing || deleteat!(mgr.lru, idx)
        return nothing
    end
end

"""
    normalize_embedding!(embedding::Vector{Float32})

Normalize an embedding vector to unit length (in-place).
"""
function normalize_embedding!(embedding::Vector{Float32})
    norm = sqrt(sum(x -> x^2, embedding))
    if norm > 0
        embedding ./= norm
    end
    return embedding
end

"""
    cosine_similarity(a::Vector{Float32}, b::Vector{Float32}) -> Float32

Compute the cosine similarity between two embedding vectors.
Returns a value between -1 and 1, where 1 means identical direction.
"""
function cosine_similarity(a::Vector{Float32}, b::Vector{Float32})
    length(a) == length(b) || error("Embedding dimensions must match")

    dot_product = sum(a[i] * b[i] for i in 1:length(a))
    norm_a = sqrt(sum(x -> x^2, a))
    norm_b = sqrt(sum(x -> x^2, b))

    if norm_a > 0 && norm_b > 0
        return dot_product / (norm_a * norm_b)
    else
        return 0.0f0
    end
end

# =============================================================================
# State Save/Load
# =============================================================================

"""
    state_size(ctx::LLamaContext) -> Int

Get the size in bytes needed to save the state.
"""
function state_size(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    return Int(LibLlama.llama_state_get_size(ctx.ptr))
end

"""
    save_state(ctx::LLamaContext) -> Vector{UInt8}

Save the context state (RNG, logits, embedding, KV cache) to memory.
"""
function save_state(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    size = state_size(ctx)
    data = Vector{UInt8}(undef, size)
    written = LibLlama.llama_state_get_data(ctx.ptr, data, size)
    written == 0 && error("Failed to save state")
    return data[1:written]
end

"""
    load_state!(ctx::LLamaContext, data::Vector{UInt8})

Load context state from memory.
"""
function load_state!(ctx::LLamaContext, data::Vector{UInt8})
    ctx.ptr != C_NULL || error("Context has been freed")
    read_bytes = LibLlama.llama_state_set_data(ctx.ptr, data, length(data))
    read_bytes == 0 && error("Failed to load state")
    return nothing
end

"""
    save_state_to_file(ctx::LLamaContext, path::String, tokens::Vector{Int32}=Int32[])

Save state to a file, optionally including tokens.
"""
function save_state_to_file(ctx::LLamaContext, path::String, tokens::Vector{Int32}=Int32[])
    ctx.ptr != C_NULL || error("Context has been freed")
    result = LibLlama.llama_state_save_file(ctx.ptr, path, tokens, length(tokens))
    result || error("Failed to save state to file: $path")
    return nothing
end

"""
    load_state_from_file!(ctx::LLamaContext, path::String) -> Tuple{Vector{Int32}, Int}

Load state from file. Returns (tokens, n_tokens).
"""
function load_state_from_file!(ctx::LLamaContext, path::String)
    ctx.ptr != C_NULL || error("Context has been freed")
    # Pre-allocate buffer for tokens
    max_tokens = 32768
    tokens_out = Vector{Int32}(undef, max_tokens)
    n_tokens = Ref{Csize_t}(0)
    result = LibLlama.llama_state_load_file(ctx.ptr, path, tokens_out, max_tokens, n_tokens)
    result || error("Failed to load state from file: $path")
    return (tokens_out[1:n_tokens[]], Int(n_tokens[]))
end

"""
    state_seq_size(ctx::LLamaContext, seq_id::Int) -> Int

Get size needed to save a specific sequence state.
"""
function state_seq_size(ctx::LLamaContext, seq_id::Int)
    ctx.ptr != C_NULL || error("Context has been freed")
    return Int(LibLlama.llama_state_seq_get_size(ctx.ptr, Int32(seq_id)))
end

"""
    save_seq_state(ctx::LLamaContext, seq_id::Int) -> Vector{UInt8}

Save a specific sequence state.
"""
function save_seq_state(ctx::LLamaContext, seq_id::Int)
    ctx.ptr != C_NULL || error("Context has been freed")
    size = state_seq_size(ctx, seq_id)
    data = Vector{UInt8}(undef, size)
    written = LibLlama.llama_state_seq_get_data(ctx.ptr, data, size, Int32(seq_id))
    written == 0 && error("Failed to save sequence state")
    return data[1:written]
end

"""
    load_seq_state!(ctx::LLamaContext, data::Vector{UInt8}, dest_seq_id::Int)

Load sequence state.
"""
function load_seq_state!(ctx::LLamaContext, data::Vector{UInt8}, dest_seq_id::Int)
    ctx.ptr != C_NULL || error("Context has been freed")
    read_bytes = LibLlama.llama_state_seq_set_data(ctx.ptr, data, length(data), Int32(dest_seq_id))
    read_bytes == 0 && error("Failed to load sequence state")
    return nothing
end

# =============================================================================
# Utility Functions
# =============================================================================

"""
    system_info() -> String

Get system information from llama.cpp.
"""
function system_info()
    return LibLlama.llama_print_system_info()
end

"""
    supports_gpu_offload() -> Bool

Check if GPU offloading is supported.
"""
function supports_gpu_offload()
    return LibLlama.llama_supports_gpu_offload()
end

"""
    time_us() -> Int64

Get current time in microseconds.
"""
function time_us()
    return LibLlama.llama_time_us()
end

"""
    perf_print(ctx::LLamaContext)

Print performance statistics for a context.
"""
function perf_print(ctx::LLamaContext)
    ctx.ptr != C_NULL || error("Context has been freed")
    LibLlama.llama_perf_context_print(ctx.ptr)
end

# =============================================================================
# Module initialization
# =============================================================================

function __init__()
    # __init__ is now minimal since library path is defined at compile time
    # The artifact and library loading is handled by LibLlama's const libllama

    # On Windows, ensure the DLLs are executable
    if Sys.iswindows()
        artifact_dir = llama_cpp_artifact_dir()
        lib_dir = joinpath(artifact_dir, "lib")
        if isdir(lib_dir)
            for dll in readdir(lib_dir)
                if endswith(lowercase(dll), ".dll")
                    dll_path = joinpath(lib_dir, dll)
                    try
                        chmod(dll_path, filemode(dll_path) | 0o755)
                    catch
                        # Ignore permission errors
                    end
                end
            end
        end
    end
end

end # module FlootyLlamaCpp
