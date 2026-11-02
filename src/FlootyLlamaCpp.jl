module FlootyLlamaCpp

using Libdl
using Artifacts
using Pkg.Artifacts

# Export high-level API
export LLamaModel, LLamaContext, Sampler, ChatMessage, Batch
export load_model, generate, tokenize, detokenize, apply_chat_template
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
mutable struct LLamaModel
    ptr::Ptr{LibLlama.llama_model}
    path::String
    n_ctx_train::Int32
    n_embd::Int32
    n_layer::Int32

    function LLamaModel(ptr::Ptr{LibLlama.llama_model}, path::String)
        model = new(ptr, path, 0, 0, 0)
        if ptr != C_NULL
            model.n_ctx_train = LibLlama.llama_model_n_ctx_train(ptr)
            model.n_embd = LibLlama.llama_model_n_embd(ptr)
            model.n_layer = LibLlama.llama_model_n_layer(ptr)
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
end

ChatMessage(; role="", content="") = ChatMessage(role, content)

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

"""
    load_model(path::String; n_gpu_layers::Int=recommended_gpu_layers(),
               use_mmap::Bool=true, use_mlock::Bool=false,
               vocab_only::Bool=false)

Load a GGUF model from file using the artifact-provided llama library.

# Arguments
- `path`: Path to the GGUF model file
- `n_gpu_layers`: Number of layers to offload to GPU (-1 for all); defaults to
  all layers on Metal/CUDA hardware and none on CPU-only systems
- `use_mmap`: Use memory mapping
- `use_mlock`: Force system to keep model in RAM
- `vocab_only`: Only load the vocabulary, not weights
"""
function load_model(path::String; n_gpu_layers::Int=recommended_gpu_layers(),
                    use_mmap::Bool=true, use_mlock::Bool=false,
                    vocab_only::Bool=false)
    isfile(path) || error("Model file not found: $path")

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

    ptr = LibLlama.llama_model_load_from_file(path, params)

    if ptr == C_NULL
        error("Failed to load model from $path")
    end

    return LLamaModel(ptr, path)
end

"""
    create_context(model::LLamaModel; n_ctx::Int=0, n_batch::Int=512,
                   n_threads::Int=Sys.CPU_THREADS)

Create a context from a loaded model.
"""
function create_context(model::LLamaModel; n_ctx::Int=0, n_batch::Int=512,
                        n_threads::Int=Sys.CPU_THREADS)
    model.ptr != C_NULL || error("Model has been freed")

    params = LibLlama.llama_context_default_params()
    n_ctx > 0 && (params.n_ctx = Cuint(n_ctx))
    n_batch > 0 && (params.n_batch = Cuint(n_batch))
    params.n_threads = Cint(n_threads)
    params.n_threads_batch = Cint(n_threads)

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

    n_tokens_max = length(text) + 2
    tokens = Vector{LibLlama.llama_token}(undef, n_tokens_max)

    result = LibLlama.llama_tokenize(
        vocab, text, Int32(length(text)), tokens, Int32(n_tokens_max), add_special, parse_special
    )

    if result < 0
        error("Tokenization failed")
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
function token_to_piece(model::LLamaModel, token::Int32; special::Bool=false)
    model.ptr != C_NULL || error("Model has been freed")

    vocab = LibLlama.llama_model_get_vocab(model.ptr)
    vocab == C_NULL && error("Failed to get vocabulary")

    buf = Vector{UInt8}(undef, 128)
    result = LibLlama.llama_token_to_piece(vocab, token, buf, Int32(length(buf)), Int32(0), special)

    if result < 0
        return ""
    end

    return String(buf[1:result])
end

# =============================================================================
# Generation
# =============================================================================

"""
    generate(ctx::LLamaContext, prompt::String; n_predict::Int=128,
             sampler::Union{Sampler,Nothing}=nothing, callback::Union{Function,Nothing}=nothing,
             stop_tokens::Vector{Int32}=Int32[]) -> String

Generate text from a prompt.
"""
function generate(ctx::LLamaContext, prompt::String; n_predict::Int=128,
                  sampler::Union{Sampler,Nothing}=nothing,
                  callback::Union{Function,Nothing}=nothing,
                  stop_tokens::Vector{Int32}=Int32[],
                  add_special::Bool=true,
                  parse_special::Bool=false)
    ctx.ptr != C_NULL || error("Context has been freed")

    vocab = LibLlama.llama_model_get_vocab(ctx.model.ptr)

    if sampler === nothing
        sampler = sampler_greedy()
    end

    prompt_tokens = tokenize(ctx.model, prompt;
                             add_special = add_special,
                             parse_special = parse_special)
    n_batch = Int32(min(length(prompt_tokens), ctx.n_batch))

    for i in 1:n_batch:length(prompt_tokens)
        n_tokens = Int32(min(n_batch, length(prompt_tokens) - i + 1))
        batch_tokens = prompt_tokens[i:(i + n_tokens - 1)]
        batch = LibLlama.llama_batch_get_one(batch_tokens, n_tokens)

        result = LibLlama.llama_decode(ctx.ptr, batch)
        if result != 0
            error("llama_decode failed with code $result")
        end
    end

    output_text = IOBuffer()

    for i in 1:n_predict
        new_token_id = LibLlama.llama_sampler_sample(sampler.ptr, ctx.ptr, Int32(-1))

        if new_token_id == LibLlama.LLAMA_TOKEN_NULL ||
           LibLlama.llama_vocab_is_eog(vocab, new_token_id) ||
           new_token_id in stop_tokens
            break
        end

        piece = token_to_piece(ctx.model, new_token_id)
        write(output_text, piece)

        if callback !== nothing
            should_continue = callback(piece)
            should_continue || break
        end

        batch = LibLlama.llama_batch_get_one([new_token_id], Int32(1))
        result = LibLlama.llama_decode(ctx.ptr, batch)
        if result != 0
            break
        end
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
function apply_chat_template(model::LLamaModel, messages::Vector{ChatMessage};
                             add_generation_prompt::Bool=true)
    model.ptr != C_NULL || error("Model has been freed")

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
