module FlootyLlamaCpp

using Libdl
using Artifacts
using Pkg.Artifacts

# Export high-level API
export LLamaModel, LLamaContext, Sampler, ChatMessage
export load_model, generate, tokenize, detokenize, apply_chat_template
export sampler_greedy, sampler_top_k, sampler_top_p, sampler_temperature, sampler_chain
export init_backend, free_backend, system_info, supports_gpu_offload
export llama_cpp_artifact_name, llama_cpp_artifact_dir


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

# =============================================================================
# Model Loading
# =============================================================================

"""
    load_model(path::String; n_gpu_layers::Int=0, use_mmap::Bool=true,
               use_mlock::Bool=false, vocab_only::Bool=false)

Load a GGUF model from file using the artifact-provided llama library.

# Arguments
- `path`: Path to the GGUF model file
- `n_gpu_layers`: Number of layers to offload to GPU (-1 for all)
- `use_mmap`: Use memory mapping
- `use_mlock`: Force system to keep model in RAM
- `vocab_only`: Only load the vocabulary, not weights
"""
function load_model(path::String; n_gpu_layers::Int=0, use_mmap::Bool=true,
                    use_mlock::Bool=false, vocab_only::Bool=false)
    isfile(path) || error("Model file not found: $path")

    # Get default params and create a new struct with modified values
    # (structs are immutable in the generated bindings)
    default_params = LibLlama.llama_model_default_params()
    params = LibLlama.llama_model_params(
        default_params.devices,
        default_params.tensor_buft_overrides,
        Int32(n_gpu_layers),
        default_params.split_mode,
        default_params.main_gpu,
        default_params.tensor_split,
        default_params.progress_callback,
        default_params.progress_callback_user_data,
        default_params.kv_overrides,
        vocab_only,
        use_mmap,
        default_params.use_direct_io,
        use_mlock,
        default_params.check_tensors,
        default_params.use_extra_bufts,
        default_params.no_host,
        default_params.no_alloc
    )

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

    # Use default params without modification to avoid struct issues
    # The C library provides safe defaults for all fields
    params = LibLlama.llama_context_default_params()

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
                  stop_tokens::Vector{Int32}=Int32[])
    ctx.ptr != C_NULL || error("Context has been freed")

    vocab = LibLlama.llama_model_get_vocab(ctx.model.ptr)

    if sampler === nothing
        sampler = sampler_greedy()
    end

    prompt_tokens = tokenize(ctx.model, prompt)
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
           new_token_id == LibLlama.llama_vocab_eos(vocab) ||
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
    ptr = LibLlama.llama_sampler_init_greedy()
    ptr == C_NULL && error("Failed to create greedy sampler")
    return Sampler(ptr)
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

    result = LibLlama.llama_chat_apply_template(
        nothing, chat_ptrs, length(chat_ptrs), add_generation_prompt, buf, Int32(buf_size)
    )

    if result < 0
        buf_size = 16384
        buf = Vector{UInt8}(undef, buf_size)
        result = LibLlama.llama_chat_apply_template(
            nothing, chat_ptrs, length(chat_ptrs), add_generation_prompt, buf, Int32(buf_size)
        )
        if result < 0
            error("Chat template application failed")
        end
    end

    return String(buf[1:result])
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
