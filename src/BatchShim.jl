# BatchShim.jl - Julia bindings for batch_shim C library
#
# Provides safe wrapper functions for llama_batch operations
# that avoid the complex pointer arithmetic issues in pure Julia

module BatchShim

using Libdl
using ..LibLlama

# Path to the shim library
const SHIM_LIB = Ref{Ptr{Nothing}}(C_NULL)
const SHIM_AVAILABLE = Ref{Bool}(false)

# Try to load the shim library
function __init__()
    # Search for the shim library in several locations
    lib_names = if Sys.iswindows()
        ["batch_shim.dll", "libbatch_shim.dll"]
    elseif Sys.isapple()
        ["libbatch_shim.dylib"]
    else
        ["libbatch_shim.so"]
    end

    search_paths = [
        # Package's deps/usr/lib directory
        joinpath(dirname(@__DIR__), "deps", "usr", "lib"),
        # Same directory as the source
        joinpath(@__DIR__, "..", "shim"),
        # Current directory
        pwd(),
        # System library paths
        "/usr/local/lib",
        "/usr/lib",
    ]

    for path in search_paths
        for name in lib_names
            full_path = joinpath(path, name)
            if isfile(full_path)
                try
                    SHIM_LIB[] = dlopen(full_path)
                    SHIM_AVAILABLE[] = true
                    @info "BatchShim: Loaded shim library from $full_path"
                    return
                catch e
                    @debug "Failed to load $full_path: $e"
                end
            end
        end
    end

    @warn "BatchShim: Could not find batch_shim library. Batch operations may be unreliable.\n" *
          "To fix this, build the shim by running: julia shim/build.jl"
end

"""
    is_available() -> Bool

Check if the batch shim library is available.
"""
is_available() = SHIM_AVAILABLE[]

"""
    safe_batch_add!(batch::LibLlama.llama_batch, idx, token, pos,
                    seq_ids::Vector{Int32}, logits::Bool)

Safely add a token to a batch using the C shim.
"""
function safe_batch_add!(batch::LibLlama.llama_batch, idx::Integer,
                         token::Integer, pos::Integer,
                         seq_ids::Vector{Int32}, logits::Bool)
    if !is_available()
        error("Batch shim not available. Cannot perform safe batch operations.")
    end

    n_seq = length(seq_ids)

    ccall(dlsym(SHIM_LIB[], :shim_batch_add), Cvoid,
          (Ptr{LibLlama.llama_batch}, Cint, Cint, Cint, Ptr{Cint}, Cint, Cint),
          Ref(batch), idx, token, pos, seq_ids, n_seq, Int8(logits))

    return batch
end

"""
    safe_batch_clear!(batch::LibLlama.llama_batch)

Clear batch token count using the C shim.
"""
function safe_batch_clear!(batch::LibLlama.llama_batch)
    if !is_available()
        # Fallback: modify directly
        batch.n_tokens = 0
        return batch
    end

    ccall(dlsym(SHIM_LIB[], :shim_batch_clear), Cvoid,
          (Ptr{LibLlama.llama_batch},),
          Ref(batch))

    return batch
end

"""
    safe_batch_get_n_tokens(batch::LibLlama.llama_batch) -> Int32

Get the number of tokens in a batch.
"""
function safe_batch_get_n_tokens(batch::LibLlama.llama_batch)
    if !is_available()
        return batch.n_tokens
    end

    return ccall(dlsym(SHIM_LIB[], :shim_batch_get_n_tokens), Cint,
                 (Ptr{LibLlama.llama_batch},),
                 Ref(batch))
end

"""
    safe_batch_set_n_tokens!(batch::LibLlama.llama_batch, n_tokens::Integer)

Set the number of tokens in a batch.
"""
function safe_batch_set_n_tokens!(batch::LibLlama.llama_batch, n_tokens::Integer)
    if !is_available()
        batch.n_tokens = Int32(n_tokens)
        return batch
    end

    ccall(dlsym(SHIM_LIB[], :shim_batch_set_n_tokens), Cvoid,
          (Ptr{LibLlama.llama_batch}, Cint),
          Ref(batch), n_tokens)

    return batch
end

"""
    get_seq_id_ptr(batch::LibLlama.llama_batch, idx::Integer) -> Ptr{Int32}

Get a pointer to the sequence ID array for a specific batch index.
This allows safe writing of sequence IDs from Julia.
"""
function get_seq_id_ptr(batch::LibLlama.llama_batch, idx::Integer)
    if !is_available()
        error("Batch shim not available. Cannot get sequence ID pointer.")
    end

    ptr = ccall(dlsym(SHIM_LIB[], :shim_batch_get_seq_id_ptr), Ptr{Int32},
                (Ptr{LibLlama.llama_batch}, Cint),
                Ref(batch), idx)

    if ptr == C_NULL
        error("Failed to get seq_id pointer for batch index $idx")
    end

    return ptr
end

"""
    write_seq_ids!(batch::LibLlama.llama_batch, idx::Integer, seq_ids::Vector{Int32})

Write sequence IDs to the batch at the specified index.
"""
function write_seq_ids!(batch::LibLlama.llama_batch, idx::Integer, seq_ids::Vector{Int32})
    if !is_available()
        error("Batch shim not available. Cannot write sequence IDs.")
    end

    ptr = get_seq_id_ptr(batch, idx)
    for (i, sid) in enumerate(seq_ids)
        unsafe_store!(ptr + i - 1, sid)
    end

    # Update n_seq_id
    batch.n_seq_id = Int32(length(seq_ids))

    return batch
end

# Export the safe functions
export safe_batch_add!, safe_batch_clear!,
       safe_batch_get_n_tokens, safe_batch_set_n_tokens!,
       get_seq_id_ptr, write_seq_ids!,
       is_available

end # module BatchShim
