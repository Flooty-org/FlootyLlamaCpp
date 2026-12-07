module LibLlama

using FlootyLlamaCpp
export FlootyLlamaCpp

using CEnum: CEnum, @cenum

# Prologue for Clang.jl-generated LibLlama.jl
# This file gets prepended to the generated bindings

using Libdl
using Pkg.Artifacts

# Artifact and library path setup - JLL-style
const _artifact_toml = joinpath(@__DIR__, "..", "Artifacts.toml")

const _art_name = "llama_cpp"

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

const _os_name = Sys.islinux() ? "linux" : (Sys.isapple() ? "macos" : (Sys.iswindows() ? "windows" : "unknown"))
const _gen_tarball = normpath(joinpath(@__DIR__, "..", "gen", "llama_cpp.b12970.$(string(Sys.ARCH))-$_os_name.tar.gz"))

function _extract_gen_lib()
    isfile(_gen_tarball) || return ""
    extracted_dir = normpath(joinpath(@__DIR__, "..", "gen", "extracted", string(Sys.ARCH), _os_name))
    cand = joinpath(extracted_dir, "lib", _libname)
    if !isfile(cand)
        try
            mkpath(extracted_dir)
            run(`tar -xzf $_gen_tarball -C $extracted_dir`)
        catch
            return ""
        end
    end
    isfile(cand) ? cand : ""
end

const _gen_lib = try _extract_gen_lib() catch; "" end

const _env_lib = strip(get(ENV, "FLOOTYLLAMACPP_LIB", ""))

# Prefer an explicit installation/library path, then any system-wide library,
# then fall back to the bundled artifact.
const _resolved_env_lib = if !isempty(_env_lib)
    isfile(_env_lib) ? normpath(_env_lib) :
        isdir(_env_lib) ? normpath(joinpath(_env_lib, _libname)) : ""
    elseif !isempty(_gen_lib)
        _gen_lib
    else
        ""
    end

const _sys_lib = if isempty(_resolved_env_lib)
    find_library(_libname, String[])
    else
        ""
    end

const _need_artifact = isempty(_resolved_env_lib) && isempty(_sys_lib)

const _art_hash2 = _need_artifact ? artifact_hash(_art_name, _artifact_toml) : nothing

if _need_artifact
    if _art_hash2 === nothing
        error("Artifact '$(_art_name)' not found in Artifacts.toml.")
    end
    ensure_artifact_installed(_art_name, _artifact_toml)
end

const _art_path = _need_artifact ? artifact_path(_art_hash2) : ""

if _need_artifact && !Sys.iswindows()
    push!(Libdl.DL_LOAD_PATH, joinpath(_art_path, "lib"))
elseif !isempty(_resolved_env_lib) && !Sys.iswindows()
    push!(Libdl.DL_LOAD_PATH, dirname(_resolved_env_lib))
end

const libllama = if !isempty(_resolved_env_lib)
    _resolved_env_lib
elseif !isempty(_sys_lib)
    _sys_lib
else
    normpath(joinpath(_art_path, "lib", _libname))
end

const libggml = if !isempty(_resolved_env_lib) && dirname(_resolved_env_lib) != ""
    normpath(joinpath(dirname(_resolved_env_lib), _ggml_libname))
elseif !isempty(_sys_lib)
    find_library(_ggml_libname, String[])
else
    normpath(joinpath(_art_path, "lib", _ggml_libname))
end

export libllama, libggml

isfile(libllama) || @warn "Library not found at $libllama. Set FLOOTYLLAMACPP_LIB or install libllama."
if !isempty(libggml) && !isfile(libggml)
    @warn "GGML library not found at $libggml."
end


# Forward declarations for opaque pointer types
const llama_model = Cvoid
const llama_context = Cvoid
const llama_vocab = Cvoid
const llama_sampler = Cvoid
const llama_kv_cache = Cvoid

# C standard library types
const FILE = Cvoid

# C99 keyword - not used in Julia but may appear in generated code
const restrict = nothing

# Export types
export llama_model, llama_context, llama_vocab, llama_sampler, llama_kv_cache, FILE

# Clang.jl will append generated bindings below this point


const int64_t = Clong

const uint64_t = Culong

const int32_t = Cint

const uint32_t = Cuint

const int16_t = Cshort

const uint16_t = Cushort

const int8_t = Int8

const uint8_t = Cuchar

const ptrdiff_t = Clong

const size_t = Culong

const wchar_t = Cuint

struct max_align_t
    data::NTuple{32, UInt8}
end

function Base.getproperty(x::Ptr{max_align_t}, f::Symbol)
    f === :__clang_max_align_nonce1 && return Ptr{Clonglong}(x + 0)
    f === :__clang_max_align_nonce2 && return Ptr{Float64}(x + 16)
    return getfield(x, f)
end

function Base.getproperty(x::max_align_t, f::Symbol)
    r = Ref{max_align_t}(x)
    ptr = Base.unsafe_convert(Ptr{max_align_t}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{max_align_t}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::max_align_t, private::Bool = false)
    (:__clang_max_align_nonce1, :__clang_max_align_nonce2, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

const int_least64_t = int64_t

const uint_least64_t = uint64_t

const int_fast64_t = int64_t

const uint_fast64_t = uint64_t

const int_least32_t = int32_t

const uint_least32_t = uint32_t

const int_fast32_t = int32_t

const uint_fast32_t = uint32_t

const int_least16_t = int16_t

const uint_least16_t = uint16_t

const int_fast16_t = int16_t

const uint_fast16_t = uint16_t

const int_least8_t = int8_t

const uint_least8_t = uint8_t

const int_fast8_t = int8_t

const uint_fast8_t = uint8_t

const intptr_t = Clong

const uintptr_t = Culong

const intmax_t = Clong

const uintmax_t = Culong

mutable struct ggml_backend_buffer_type end

const ggml_backend_buffer_type_t = Ptr{ggml_backend_buffer_type}

mutable struct ggml_backend_buffer end

const ggml_backend_buffer_t = Ptr{ggml_backend_buffer}

mutable struct ggml_backend end

const ggml_backend_t = Ptr{ggml_backend}

mutable struct ggml_tallocr
    buffer::ggml_backend_buffer_t
    base::Ptr{Cvoid}
    alignment::size_t
    offset::size_t
    ggml_tallocr() = new()
end

function ggml_tallocr_new(buffer)
    @ccall libllama.ggml_tallocr_new(buffer::ggml_backend_buffer_t)::ggml_tallocr
end

@cenum ggml_type::UInt32 begin
    GGML_TYPE_F32 = 0
    GGML_TYPE_F16 = 1
    GGML_TYPE_Q4_0 = 2
    GGML_TYPE_Q4_1 = 3
    GGML_TYPE_Q5_0 = 6
    GGML_TYPE_Q5_1 = 7
    GGML_TYPE_Q8_0 = 8
    GGML_TYPE_Q8_1 = 9
    GGML_TYPE_Q2_K = 10
    GGML_TYPE_Q3_K = 11
    GGML_TYPE_Q4_K = 12
    GGML_TYPE_Q5_K = 13
    GGML_TYPE_Q6_K = 14
    GGML_TYPE_Q8_K = 15
    GGML_TYPE_IQ2_XXS = 16
    GGML_TYPE_IQ2_XS = 17
    GGML_TYPE_IQ3_XXS = 18
    GGML_TYPE_IQ1_S = 19
    GGML_TYPE_IQ4_NL = 20
    GGML_TYPE_IQ3_S = 21
    GGML_TYPE_IQ2_S = 22
    GGML_TYPE_IQ4_XS = 23
    GGML_TYPE_I8 = 24
    GGML_TYPE_I16 = 25
    GGML_TYPE_I32 = 26
    GGML_TYPE_I64 = 27
    GGML_TYPE_F64 = 28
    GGML_TYPE_IQ1_M = 29
    GGML_TYPE_BF16 = 30
    GGML_TYPE_TQ1_0 = 34
    GGML_TYPE_TQ2_0 = 35
    GGML_TYPE_MXFP4 = 39
    GGML_TYPE_NVFP4 = 40
    GGML_TYPE_Q1_0 = 41
    GGML_TYPE_Q2_0 = 42
    GGML_TYPE_F8_E4M3 = 43
    GGML_TYPE_COUNT = 44
end

@cenum ggml_op::UInt32 begin
    GGML_OP_NONE = 0
    GGML_OP_DUP = 1
    GGML_OP_ADD = 2
    GGML_OP_ADD_ID = 3
    GGML_OP_ACC = 4
    GGML_OP_SUB = 5
    GGML_OP_MUL = 6
    GGML_OP_DIV = 7
    GGML_OP_SQR = 8
    GGML_OP_SQRT = 9
    GGML_OP_LOG = 10
    GGML_OP_SIN = 11
    GGML_OP_COS = 12
    GGML_OP_SUM = 13
    GGML_OP_SUM_ROWS = 14
    GGML_OP_CUMSUM = 15
    GGML_OP_MEAN = 16
    GGML_OP_ARGMAX = 17
    GGML_OP_COUNT_EQUAL = 18
    GGML_OP_REPEAT = 19
    GGML_OP_REPEAT_BACK = 20
    GGML_OP_CONCAT = 21
    GGML_OP_SILU_BACK = 22
    GGML_OP_NORM = 23
    GGML_OP_RMS_NORM = 24
    GGML_OP_RMS_NORM_BACK = 25
    GGML_OP_GROUP_NORM = 26
    GGML_OP_L2_NORM = 27
    GGML_OP_MUL_MAT = 28
    GGML_OP_MUL_MAT_ID = 29
    GGML_OP_OUT_PROD = 30
    GGML_OP_SCALE = 31
    GGML_OP_SET = 32
    GGML_OP_CPY = 33
    GGML_OP_CONT = 34
    GGML_OP_RESHAPE = 35
    GGML_OP_VIEW = 36
    GGML_OP_PERMUTE = 37
    GGML_OP_TRANSPOSE = 38
    GGML_OP_GET_ROWS = 39
    GGML_OP_GET_ROWS_BACK = 40
    GGML_OP_SET_ROWS = 41
    GGML_OP_DIAG = 42
    GGML_OP_SOFT_MAX = 43
    GGML_OP_SOFT_MAX_BACK = 44
    GGML_OP_ROPE = 45
    GGML_OP_ROPE_BACK = 46
    GGML_OP_CLAMP = 47
    GGML_OP_CONV_TRANSPOSE_1D = 48
    GGML_OP_IM2COL = 49
    GGML_OP_IM2COL_BACK = 50
    GGML_OP_IM2COL_3D = 51
    GGML_OP_COL2IM_1D = 52
    GGML_OP_CONV_2D = 53
    GGML_OP_CONV_3D = 54
    GGML_OP_CONV_2D_DW = 55
    GGML_OP_CONV_TRANSPOSE_2D = 56
    GGML_OP_POOL_1D = 57
    GGML_OP_POOL_2D = 58
    GGML_OP_POOL_2D_BACK = 59
    GGML_OP_UPSCALE = 60
    GGML_OP_PAD = 61
    GGML_OP_PAD_REFLECT_1D = 62
    GGML_OP_ROLL = 63
    GGML_OP_ARANGE = 64
    GGML_OP_TIMESTEP_EMBEDDING = 65
    GGML_OP_ARGSORT = 66
    GGML_OP_TOP_K = 67
    GGML_OP_LEAKY_RELU = 68
    GGML_OP_TRI = 69
    GGML_OP_FILL = 70
    GGML_OP_FLASH_ATTN_EXT = 71
    GGML_OP_FLASH_ATTN_BACK = 72
    GGML_OP_SSM_CONV = 73
    GGML_OP_SSM_SCAN = 74
    GGML_OP_WIN_PART = 75
    GGML_OP_WIN_UNPART = 76
    GGML_OP_GET_REL_POS = 77
    GGML_OP_ADD_REL_POS = 78
    GGML_OP_RWKV_WKV6 = 79
    GGML_OP_GATED_LINEAR_ATTN = 80
    GGML_OP_RWKV_WKV7 = 81
    GGML_OP_SOLVE_TRI = 82
    GGML_OP_GATED_DELTA_NET = 83
    GGML_OP_LIGHTNING_INDEXER = 84
    GGML_OP_DSV4_HC_COMB = 85
    GGML_OP_DSV4_HC_PRE = 86
    GGML_OP_DSV4_HC_POST = 87
    GGML_OP_TOP_K_MASK = 88
    GGML_OP_UNARY = 89
    GGML_OP_MAP_CUSTOM1 = 90
    GGML_OP_MAP_CUSTOM2 = 91
    GGML_OP_MAP_CUSTOM3 = 92
    GGML_OP_CUSTOM = 93
    GGML_OP_CROSS_ENTROPY_LOSS = 94
    GGML_OP_CROSS_ENTROPY_LOSS_BACK = 95
    GGML_OP_OPT_STEP_ADAMW = 96
    GGML_OP_OPT_STEP_SGD = 97
    GGML_OP_GLU = 98
    GGML_OP_SLEEP = 99
    GGML_OP_SIGMOID_BACK = 100
    GGML_OP_COUNT = 101
end

struct ggml_tensor
    type::ggml_type
    buffer::Ptr{ggml_backend_buffer}
    ne::NTuple{4, int64_t}
    nb::NTuple{4, size_t}
    op::ggml_op
    op_params::NTuple{16, int32_t}
    flags::int32_t
    src::NTuple{10, Ptr{ggml_tensor}}
    view_src::Ptr{ggml_tensor}
    view_offs::size_t
    data::Ptr{Cvoid}
    name::NTuple{64, Cchar}
    extra::Ptr{Cvoid}
    padding::NTuple{8, Cchar}
end

@cenum ggml_status::Int32 begin
    GGML_STATUS_ALLOC_FAILED = -2
    GGML_STATUS_FAILED = -1
    GGML_STATUS_SUCCESS = 0
    GGML_STATUS_ABORTED = 1
end

function ggml_tallocr_alloc(talloc, tensor)
    @ccall libllama.ggml_tallocr_alloc(talloc::Ptr{ggml_tallocr}, tensor::Ptr{ggml_tensor})::ggml_status
end

mutable struct ggml_gallocr end

const ggml_gallocr_t = Ptr{ggml_gallocr}

function ggml_gallocr_new(buft)
    @ccall libllama.ggml_gallocr_new(buft::ggml_backend_buffer_type_t)::ggml_gallocr_t
end

function ggml_gallocr_new_n(bufts, n_bufs)
    @ccall libllama.ggml_gallocr_new_n(bufts::Ptr{ggml_backend_buffer_type_t}, n_bufs::Cint)::ggml_gallocr_t
end

function ggml_gallocr_free(galloc)
    @ccall libllama.ggml_gallocr_free(galloc::ggml_gallocr_t)::Cvoid
end

mutable struct ggml_cgraph end

function ggml_gallocr_reserve(galloc, graph)
    @ccall libllama.ggml_gallocr_reserve(galloc::ggml_gallocr_t, graph::Ptr{ggml_cgraph})::Bool
end

function ggml_gallocr_reserve_n_size(galloc, graph, node_buffer_ids, leaf_buffer_ids, sizes)
    @ccall libllama.ggml_gallocr_reserve_n_size(galloc::ggml_gallocr_t, graph::Ptr{ggml_cgraph}, node_buffer_ids::Ptr{Cint}, leaf_buffer_ids::Ptr{Cint}, sizes::Ptr{size_t})::Cvoid
end

function ggml_gallocr_reserve_n(galloc, graph, node_buffer_ids, leaf_buffer_ids)
    @ccall libllama.ggml_gallocr_reserve_n(galloc::ggml_gallocr_t, graph::Ptr{ggml_cgraph}, node_buffer_ids::Ptr{Cint}, leaf_buffer_ids::Ptr{Cint})::Bool
end

function ggml_gallocr_alloc_graph(galloc, graph)
    @ccall libllama.ggml_gallocr_alloc_graph(galloc::ggml_gallocr_t, graph::Ptr{ggml_cgraph})::Bool
end

function ggml_gallocr_get_buffer_size(galloc, buffer_id)
    @ccall libllama.ggml_gallocr_get_buffer_size(galloc::ggml_gallocr_t, buffer_id::Cint)::size_t
end

mutable struct ggml_context end

function ggml_backend_alloc_ctx_tensors_from_buft_size(ctx, buft)
    @ccall libllama.ggml_backend_alloc_ctx_tensors_from_buft_size(ctx::Ptr{ggml_context}, buft::ggml_backend_buffer_type_t)::size_t
end

function ggml_backend_alloc_ctx_tensors_from_buft(ctx, buft)
    @ccall libllama.ggml_backend_alloc_ctx_tensors_from_buft(ctx::Ptr{ggml_context}, buft::ggml_backend_buffer_type_t)::Ptr{ggml_backend_buffer}
end

function ggml_backend_alloc_ctx_tensors(ctx, backend)
    @ccall libllama.ggml_backend_alloc_ctx_tensors(ctx::Ptr{ggml_context}, backend::ggml_backend_t)::Ptr{ggml_backend_buffer}
end

mutable struct ggml_backend_event end

const ggml_backend_event_t = Ptr{ggml_backend_event}

const ggml_backend_graph_plan_t = Ptr{Cvoid}

mutable struct ggml_backend_reg end

const ggml_backend_reg_t = Ptr{ggml_backend_reg}

mutable struct ggml_backend_device end

const ggml_backend_dev_t = Ptr{ggml_backend_device}

function ggml_backend_buft_name(buft)
    @ccall libllama.ggml_backend_buft_name(buft::ggml_backend_buffer_type_t)::Ptr{Cchar}
end

function ggml_backend_buft_alloc_buffer(buft, size)
    @ccall libllama.ggml_backend_buft_alloc_buffer(buft::ggml_backend_buffer_type_t, size::size_t)::ggml_backend_buffer_t
end

function ggml_backend_buft_alloc_buffer_n(buft, tensors, n_tensors)
    @ccall libllama.ggml_backend_buft_alloc_buffer_n(buft::ggml_backend_buffer_type_t, tensors::Ptr{Ptr{ggml_tensor}}, n_tensors::Cint)::ggml_backend_buffer_t
end

function ggml_backend_buft_get_alignment(buft)
    @ccall libllama.ggml_backend_buft_get_alignment(buft::ggml_backend_buffer_type_t)::size_t
end

function ggml_backend_buft_get_max_size(buft)
    @ccall libllama.ggml_backend_buft_get_max_size(buft::ggml_backend_buffer_type_t)::size_t
end

function ggml_backend_buft_get_alloc_size(buft, tensor)
    @ccall libllama.ggml_backend_buft_get_alloc_size(buft::ggml_backend_buffer_type_t, tensor::Ptr{ggml_tensor})::size_t
end

function ggml_backend_buft_get_alloc_size_n(buft, tensors, n_tensors)
    @ccall libllama.ggml_backend_buft_get_alloc_size_n(buft::ggml_backend_buffer_type_t, tensors::Ptr{Ptr{ggml_tensor}}, n_tensors::Cint)::size_t
end

function ggml_backend_buft_is_host(buft)
    @ccall libllama.ggml_backend_buft_is_host(buft::ggml_backend_buffer_type_t)::Bool
end

function ggml_backend_buft_get_device(buft)
    @ccall libllama.ggml_backend_buft_get_device(buft::ggml_backend_buffer_type_t)::ggml_backend_dev_t
end

@cenum ggml_backend_buffer_usage::UInt32 begin
    GGML_BACKEND_BUFFER_USAGE_ANY = 0
    GGML_BACKEND_BUFFER_USAGE_WEIGHTS = 1
    GGML_BACKEND_BUFFER_USAGE_COMPUTE = 2
end

function ggml_backend_buffer_name(buffer)
    @ccall libllama.ggml_backend_buffer_name(buffer::ggml_backend_buffer_t)::Ptr{Cchar}
end

function ggml_backend_buffer_free(buffer)
    @ccall libllama.ggml_backend_buffer_free(buffer::ggml_backend_buffer_t)::Cvoid
end

function ggml_backend_buffer_get_base(buffer)
    @ccall libllama.ggml_backend_buffer_get_base(buffer::ggml_backend_buffer_t)::Ptr{Cvoid}
end

function ggml_backend_buffer_get_size(buffer)
    @ccall libllama.ggml_backend_buffer_get_size(buffer::ggml_backend_buffer_t)::size_t
end

function ggml_backend_buffer_init_tensor(buffer, tensor)
    @ccall libllama.ggml_backend_buffer_init_tensor(buffer::ggml_backend_buffer_t, tensor::Ptr{ggml_tensor})::ggml_status
end

function ggml_backend_buffer_get_alignment(buffer)
    @ccall libllama.ggml_backend_buffer_get_alignment(buffer::ggml_backend_buffer_t)::size_t
end

function ggml_backend_buffer_get_max_size(buffer)
    @ccall libllama.ggml_backend_buffer_get_max_size(buffer::ggml_backend_buffer_t)::size_t
end

function ggml_backend_buffer_get_alloc_size(buffer, tensor)
    @ccall libllama.ggml_backend_buffer_get_alloc_size(buffer::ggml_backend_buffer_t, tensor::Ptr{ggml_tensor})::size_t
end

function ggml_backend_buffer_clear(buffer, value)
    @ccall libllama.ggml_backend_buffer_clear(buffer::ggml_backend_buffer_t, value::uint8_t)::Cvoid
end

function ggml_backend_buffer_is_host(buffer)
    @ccall libllama.ggml_backend_buffer_is_host(buffer::ggml_backend_buffer_t)::Bool
end

function ggml_backend_buffer_set_usage(buffer, usage)
    @ccall libllama.ggml_backend_buffer_set_usage(buffer::ggml_backend_buffer_t, usage::ggml_backend_buffer_usage)::Cvoid
end

function ggml_backend_buffer_get_usage(buffer)
    @ccall libllama.ggml_backend_buffer_get_usage(buffer::ggml_backend_buffer_t)::ggml_backend_buffer_usage
end

function ggml_backend_buffer_get_type(buffer)
    @ccall libllama.ggml_backend_buffer_get_type(buffer::ggml_backend_buffer_t)::ggml_backend_buffer_type_t
end

function ggml_backend_buffer_reset(buffer)
    @ccall libllama.ggml_backend_buffer_reset(buffer::ggml_backend_buffer_t)::Cvoid
end

function ggml_backend_tensor_copy(src, dst)
    @ccall libllama.ggml_backend_tensor_copy(src::Ptr{ggml_tensor}, dst::Ptr{ggml_tensor})::Cvoid
end

function ggml_backend_tensor_copy_n(srcs, dsts, n_tensors)
    @ccall libllama.ggml_backend_tensor_copy_n(srcs::Ptr{Ptr{ggml_tensor}}, dsts::Ptr{Ptr{ggml_tensor}}, n_tensors::size_t)::Cvoid
end

const ggml_guid = NTuple{16, uint8_t}

const ggml_guid_t = Ptr{ggml_guid}

function ggml_backend_guid(backend)
    @ccall libllama.ggml_backend_guid(backend::ggml_backend_t)::ggml_guid_t
end

function ggml_backend_name(backend)
    @ccall libllama.ggml_backend_name(backend::ggml_backend_t)::Ptr{Cchar}
end

function ggml_backend_free(backend)
    @ccall libllama.ggml_backend_free(backend::ggml_backend_t)::Cvoid
end

function ggml_backend_get_default_buffer_type(backend)
    @ccall libllama.ggml_backend_get_default_buffer_type(backend::ggml_backend_t)::ggml_backend_buffer_type_t
end

function ggml_backend_alloc_buffer(backend, size)
    @ccall libllama.ggml_backend_alloc_buffer(backend::ggml_backend_t, size::size_t)::ggml_backend_buffer_t
end

function ggml_backend_get_alignment(backend)
    @ccall libllama.ggml_backend_get_alignment(backend::ggml_backend_t)::size_t
end

function ggml_backend_get_max_size(backend)
    @ccall libllama.ggml_backend_get_max_size(backend::ggml_backend_t)::size_t
end

function ggml_backend_tensor_set_async(backend, tensor, data, offset, size)
    @ccall libllama.ggml_backend_tensor_set_async(backend::ggml_backend_t, tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t)::Cvoid
end

function ggml_backend_tensor_get_async(backend, tensor, data, offset, size)
    @ccall libllama.ggml_backend_tensor_get_async(backend::ggml_backend_t, tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t)::Cvoid
end

function ggml_backend_tensor_set_2d_async(backend, tensor, data, offset, size, n_copies, stride_tensor, stride_data)
    @ccall libllama.ggml_backend_tensor_set_2d_async(backend::ggml_backend_t, tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t, n_copies::size_t, stride_tensor::size_t, stride_data::size_t)::Cvoid
end

function ggml_backend_tensor_get_2d_async(backend, tensor, data, offset, size, n_copies, stride_tensor, stride_data)
    @ccall libllama.ggml_backend_tensor_get_2d_async(backend::ggml_backend_t, tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t, n_copies::size_t, stride_tensor::size_t, stride_data::size_t)::Cvoid
end

function ggml_backend_tensor_set(tensor, data, offset, size)
    @ccall libllama.ggml_backend_tensor_set(tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t)::Cvoid
end

function ggml_backend_tensor_get(tensor, data, offset, size)
    @ccall libllama.ggml_backend_tensor_get(tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t)::Cvoid
end

function ggml_backend_tensor_set_2d(tensor, data, offset, size, n_copies, stride_tensor, stride_data)
    @ccall libllama.ggml_backend_tensor_set_2d(tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t, n_copies::size_t, stride_tensor::size_t, stride_data::size_t)::Cvoid
end

function ggml_backend_tensor_get_2d(tensor, data, offset, size, n_copies, stride_tensor, stride_data)
    @ccall libllama.ggml_backend_tensor_get_2d(tensor::Ptr{ggml_tensor}, data::Ptr{Cvoid}, offset::size_t, size::size_t, n_copies::size_t, stride_tensor::size_t, stride_data::size_t)::Cvoid
end

function ggml_backend_tensor_set_n(tensors, data, offsets, sizes, data_offsets, n_tensors)
    @ccall libllama.ggml_backend_tensor_set_n(tensors::Ptr{Ptr{ggml_tensor}}, data::Ptr{Cvoid}, offsets::Ptr{size_t}, sizes::Ptr{size_t}, data_offsets::Ptr{size_t}, n_tensors::size_t)::Cvoid
end

function ggml_backend_tensor_get_n(tensors, data, offsets, sizes, data_offsets, n_tensors)
    @ccall libllama.ggml_backend_tensor_get_n(tensors::Ptr{Ptr{ggml_tensor}}, data::Ptr{Cvoid}, offsets::Ptr{size_t}, sizes::Ptr{size_t}, data_offsets::Ptr{size_t}, n_tensors::size_t)::Cvoid
end

function ggml_backend_tensor_memset(tensor, value, offset, size)
    @ccall libllama.ggml_backend_tensor_memset(tensor::Ptr{ggml_tensor}, value::uint8_t, offset::size_t, size::size_t)::Cvoid
end

function ggml_backend_synchronize(backend)
    @ccall libllama.ggml_backend_synchronize(backend::ggml_backend_t)::Cvoid
end

function ggml_backend_graph_plan_create(backend, cgraph)
    @ccall libllama.ggml_backend_graph_plan_create(backend::ggml_backend_t, cgraph::Ptr{ggml_cgraph})::ggml_backend_graph_plan_t
end

function ggml_backend_graph_plan_free(backend, plan)
    @ccall libllama.ggml_backend_graph_plan_free(backend::ggml_backend_t, plan::ggml_backend_graph_plan_t)::Cvoid
end

function ggml_backend_graph_plan_compute(backend, plan)
    @ccall libllama.ggml_backend_graph_plan_compute(backend::ggml_backend_t, plan::ggml_backend_graph_plan_t)::ggml_status
end

function ggml_backend_graph_compute(backend, cgraph)
    @ccall libllama.ggml_backend_graph_compute(backend::ggml_backend_t, cgraph::Ptr{ggml_cgraph})::ggml_status
end

function ggml_backend_graph_compute_async(backend, cgraph)
    @ccall libllama.ggml_backend_graph_compute_async(backend::ggml_backend_t, cgraph::Ptr{ggml_cgraph})::ggml_status
end

function ggml_backend_supports_op(backend, op)
    @ccall libllama.ggml_backend_supports_op(backend::ggml_backend_t, op::Ptr{ggml_tensor})::Bool
end

function ggml_backend_supports_buft(backend, buft)
    @ccall libllama.ggml_backend_supports_buft(backend::ggml_backend_t, buft::ggml_backend_buffer_type_t)::Bool
end

function ggml_backend_offload_op(backend, op)
    @ccall libllama.ggml_backend_offload_op(backend::ggml_backend_t, op::Ptr{ggml_tensor})::Bool
end

function ggml_backend_tensor_copy_async(backend_src, backend_dst, src, dst)
    @ccall libllama.ggml_backend_tensor_copy_async(backend_src::ggml_backend_t, backend_dst::ggml_backend_t, src::Ptr{ggml_tensor}, dst::Ptr{ggml_tensor})::Cvoid
end

function ggml_backend_get_device(backend)
    @ccall libllama.ggml_backend_get_device(backend::ggml_backend_t)::ggml_backend_dev_t
end

function ggml_backend_event_new(device)
    @ccall libllama.ggml_backend_event_new(device::ggml_backend_dev_t)::ggml_backend_event_t
end

function ggml_backend_event_free(event)
    @ccall libllama.ggml_backend_event_free(event::ggml_backend_event_t)::Cvoid
end

function ggml_backend_event_record(event, backend)
    @ccall libllama.ggml_backend_event_record(event::ggml_backend_event_t, backend::ggml_backend_t)::Cvoid
end

function ggml_backend_event_synchronize(event)
    @ccall libllama.ggml_backend_event_synchronize(event::ggml_backend_event_t)::Cvoid
end

function ggml_backend_event_wait(backend, event)
    @ccall libllama.ggml_backend_event_wait(backend::ggml_backend_t, event::ggml_backend_event_t)::Cvoid
end

@cenum ggml_backend_dev_type::UInt32 begin
    GGML_BACKEND_DEVICE_TYPE_CPU = 0
    GGML_BACKEND_DEVICE_TYPE_GPU = 1
    GGML_BACKEND_DEVICE_TYPE_IGPU = 2
    GGML_BACKEND_DEVICE_TYPE_ACCEL = 3
    GGML_BACKEND_DEVICE_TYPE_META = 4
end

struct ggml_backend_dev_caps
    async::Bool
    host_buffer::Bool
    buffer_from_host_ptr::Bool
    events::Bool
    mmap_support::Bool
    fast_async_host_input::Bool
end

mutable struct ggml_backend_dev_props
    name::Ptr{Cchar}
    description::Ptr{Cchar}
    memory_free::size_t
    memory_total::size_t
    type::ggml_backend_dev_type
    device_id::Ptr{Cchar}
    caps::ggml_backend_dev_caps
    ggml_backend_dev_props() = new()
end

function ggml_backend_dev_name(device)
    @ccall libllama.ggml_backend_dev_name(device::ggml_backend_dev_t)::Ptr{Cchar}
end

function ggml_backend_dev_description(device)
    @ccall libllama.ggml_backend_dev_description(device::ggml_backend_dev_t)::Ptr{Cchar}
end

function ggml_backend_dev_memory(device, free, total)
    @ccall libllama.ggml_backend_dev_memory(device::ggml_backend_dev_t, free::Ptr{size_t}, total::Ptr{size_t})::Cvoid
end

function ggml_backend_dev_type(device)
    @ccall libllama.ggml_backend_dev_type(device::ggml_backend_dev_t)::ggml_backend_dev_type
end

function ggml_backend_dev_get_props(device, props)
    @ccall libllama.ggml_backend_dev_get_props(device::ggml_backend_dev_t, props::Ptr{ggml_backend_dev_props})::Cvoid
end

function ggml_backend_dev_backend_reg(device)
    @ccall libllama.ggml_backend_dev_backend_reg(device::ggml_backend_dev_t)::ggml_backend_reg_t
end

function ggml_backend_dev_init(device, params)
    @ccall libllama.ggml_backend_dev_init(device::ggml_backend_dev_t, params::Ptr{Cchar})::ggml_backend_t
end

function ggml_backend_dev_buffer_type(device)
    @ccall libllama.ggml_backend_dev_buffer_type(device::ggml_backend_dev_t)::ggml_backend_buffer_type_t
end

function ggml_backend_dev_host_buffer_type(device)
    @ccall libllama.ggml_backend_dev_host_buffer_type(device::ggml_backend_dev_t)::ggml_backend_buffer_type_t
end

function ggml_backend_dev_buffer_from_host_ptr(device, ptr, size, max_tensor_size)
    @ccall libllama.ggml_backend_dev_buffer_from_host_ptr(device::ggml_backend_dev_t, ptr::Ptr{Cvoid}, size::size_t, max_tensor_size::size_t)::ggml_backend_buffer_t
end

function ggml_backend_dev_supports_op(device, op)
    @ccall libllama.ggml_backend_dev_supports_op(device::ggml_backend_dev_t, op::Ptr{ggml_tensor})::Bool
end

function ggml_backend_dev_supports_buft(device, buft)
    @ccall libllama.ggml_backend_dev_supports_buft(device::ggml_backend_dev_t, buft::ggml_backend_buffer_type_t)::Bool
end

function ggml_backend_dev_offload_op(device, op)
    @ccall libllama.ggml_backend_dev_offload_op(device::ggml_backend_dev_t, op::Ptr{ggml_tensor})::Bool
end

function ggml_backend_reg_name(reg)
    @ccall libllama.ggml_backend_reg_name(reg::ggml_backend_reg_t)::Ptr{Cchar}
end

function ggml_backend_reg_dev_count(reg)
    @ccall libllama.ggml_backend_reg_dev_count(reg::ggml_backend_reg_t)::size_t
end

function ggml_backend_reg_dev_get(reg, index)
    @ccall libllama.ggml_backend_reg_dev_get(reg::ggml_backend_reg_t, index::size_t)::ggml_backend_dev_t
end

function ggml_backend_reg_get_proc_address(reg, name)
    @ccall libllama.ggml_backend_reg_get_proc_address(reg::ggml_backend_reg_t, name::Ptr{Cchar})::Ptr{Cvoid}
end

# typedef void * ( * ggml_backend_comm_init_t ) ( ggml_backend_t * backends , size_t n_backends )
const ggml_backend_comm_init_t = Ptr{Cvoid}

# typedef bool ( * ggml_backend_comm_bootstrap_callback ) ( void * user_data , const void * send_buf , void * recv_buf , size_t size )
const ggml_backend_comm_bootstrap_callback = Ptr{Cvoid}

# typedef void * ( * ggml_backend_comm_init_rank_t ) ( ggml_backend_t backend , int rank , int world_size , ggml_backend_comm_bootstrap_callback bootstrap_callback , void * bootstrap_callback_data )
const ggml_backend_comm_init_rank_t = Ptr{Cvoid}

# typedef void ( * ggml_backend_comm_free_t ) ( void * comm_ctx )
const ggml_backend_comm_free_t = Ptr{Cvoid}

# typedef bool ( * ggml_backend_comm_allreduce_tensor_t ) ( void * comm_ctx , struct ggml_tensor * * tensors )
const ggml_backend_comm_allreduce_tensor_t = Ptr{Cvoid}

# typedef ggml_backend_buffer_type_t ( * ggml_backend_split_buffer_type_t ) ( int main_device , const float * tensor_split )
const ggml_backend_split_buffer_type_t = Ptr{Cvoid}

# typedef void ( * ggml_backend_set_n_threads_t ) ( ggml_backend_t backend , int n_threads )
const ggml_backend_set_n_threads_t = Ptr{Cvoid}

# typedef ggml_backend_buffer_type_t * ( * ggml_backend_dev_get_extra_bufts_t ) ( ggml_backend_dev_t device )
const ggml_backend_dev_get_extra_bufts_t = Ptr{Cvoid}

# typedef void ( * ggml_backend_dev_graph_preprocess_t ) ( ggml_backend_dev_t device , const struct ggml_cgraph * graph )
const ggml_backend_dev_graph_preprocess_t = Ptr{Cvoid}

# typedef void ( * ggml_backend_set_abort_callback_t ) ( ggml_backend_t backend , ggml_abort_callback abort_callback , void * abort_callback_data )
const ggml_backend_set_abort_callback_t = Ptr{Cvoid}

mutable struct ggml_backend_feature
    name::Ptr{Cchar}
    value::Ptr{Cchar}
    ggml_backend_feature() = new()
end

# typedef struct ggml_backend_feature * ( * ggml_backend_get_features_t ) ( ggml_backend_reg_t reg )
const ggml_backend_get_features_t = Ptr{Cvoid}

function ggml_backend_register(reg)
    @ccall libllama.ggml_backend_register(reg::ggml_backend_reg_t)::Cvoid
end

function ggml_backend_device_register(device)
    @ccall libllama.ggml_backend_device_register(device::ggml_backend_dev_t)::Cvoid
end

function ggml_backend_reg_count()
    @ccall libllama.ggml_backend_reg_count()::size_t
end

function ggml_backend_reg_get(index)
    @ccall libllama.ggml_backend_reg_get(index::size_t)::ggml_backend_reg_t
end

function ggml_backend_reg_by_name(name)
    @ccall libllama.ggml_backend_reg_by_name(name::Ptr{Cchar})::ggml_backend_reg_t
end

function ggml_backend_dev_count()
    @ccall libllama.ggml_backend_dev_count()::size_t
end

function ggml_backend_dev_get(index)
    @ccall libllama.ggml_backend_dev_get(index::size_t)::ggml_backend_dev_t
end

function ggml_backend_dev_by_name(name)
    @ccall libllama.ggml_backend_dev_by_name(name::Ptr{Cchar})::ggml_backend_dev_t
end

function ggml_backend_dev_by_type(type)
    @ccall libllama.ggml_backend_dev_by_type(type::ggml_backend_dev_type)::ggml_backend_dev_t
end

function ggml_backend_init_by_name(name, params)
    @ccall libllama.ggml_backend_init_by_name(name::Ptr{Cchar}, params::Ptr{Cchar})::ggml_backend_t
end

function ggml_backend_init_by_type(type, params)
    @ccall libllama.ggml_backend_init_by_type(type::ggml_backend_dev_type, params::Ptr{Cchar})::ggml_backend_t
end

function ggml_backend_init_best()
    @ccall libllama.ggml_backend_init_best()::ggml_backend_t
end

function ggml_backend_load(path)
    @ccall libllama.ggml_backend_load(path::Ptr{Cchar})::ggml_backend_reg_t
end

function ggml_backend_unload(reg)
    @ccall libllama.ggml_backend_unload(reg::ggml_backend_reg_t)::Cvoid
end

function ggml_backend_load_all()
    @ccall libllama.ggml_backend_load_all()::Cvoid
end

function ggml_backend_load_all_from_path(dir_path)
    @ccall libllama.ggml_backend_load_all_from_path(dir_path::Ptr{Cchar})::Cvoid
end

mutable struct ggml_backend_sched end

const ggml_backend_sched_t = Ptr{ggml_backend_sched}

# typedef bool ( * ggml_backend_sched_eval_callback ) ( struct ggml_tensor * t , bool ask , void * user_data )
const ggml_backend_sched_eval_callback = Ptr{Cvoid}

# typedef bool ( * ggml_backend_sched_copy_callback ) ( ggml_backend_t backend , const struct ggml_tensor * src , struct ggml_tensor * dst , struct ggml_cgraph * graph , void * user_data )
const ggml_backend_sched_copy_callback = Ptr{Cvoid}

# typedef void ( * ggml_backend_sched_realloc_callback ) ( ggml_backend_sched_t sched , struct ggml_cgraph * graph , bool backend_ids_changed , bool graph_size_changed , void * user_data )
const ggml_backend_sched_realloc_callback = Ptr{Cvoid}

function ggml_backend_sched_new(backends, bufts, n_backends, graph_size, parallel, op_offload)
    @ccall libllama.ggml_backend_sched_new(backends::Ptr{ggml_backend_t}, bufts::Ptr{ggml_backend_buffer_type_t}, n_backends::Cint, graph_size::size_t, parallel::Bool, op_offload::Bool)::ggml_backend_sched_t
end

function ggml_backend_sched_free(sched)
    @ccall libllama.ggml_backend_sched_free(sched::ggml_backend_sched_t)::Cvoid
end

function ggml_backend_sched_reserve_size(sched, measure_graph, sizes)
    @ccall libllama.ggml_backend_sched_reserve_size(sched::ggml_backend_sched_t, measure_graph::Ptr{ggml_cgraph}, sizes::Ptr{size_t})::Cvoid
end

function ggml_backend_sched_reserve(sched, measure_graph)
    @ccall libllama.ggml_backend_sched_reserve(sched::ggml_backend_sched_t, measure_graph::Ptr{ggml_cgraph})::Bool
end

function ggml_backend_sched_get_n_backends(sched)
    @ccall libllama.ggml_backend_sched_get_n_backends(sched::ggml_backend_sched_t)::Cint
end

function ggml_backend_sched_get_backend(sched, i)
    @ccall libllama.ggml_backend_sched_get_backend(sched::ggml_backend_sched_t, i::Cint)::ggml_backend_t
end

function ggml_backend_sched_get_n_splits(sched)
    @ccall libllama.ggml_backend_sched_get_n_splits(sched::ggml_backend_sched_t)::Cint
end

function ggml_backend_sched_get_n_copies(sched)
    @ccall libllama.ggml_backend_sched_get_n_copies(sched::ggml_backend_sched_t)::Cint
end

function ggml_backend_sched_get_buffer_type(sched, backend)
    @ccall libllama.ggml_backend_sched_get_buffer_type(sched::ggml_backend_sched_t, backend::ggml_backend_t)::ggml_backend_buffer_type_t
end

function ggml_backend_sched_get_buffer_size(sched, backend)
    @ccall libllama.ggml_backend_sched_get_buffer_size(sched::ggml_backend_sched_t, backend::ggml_backend_t)::size_t
end

function ggml_backend_sched_set_tensor_backend(sched, node, backend)
    @ccall libllama.ggml_backend_sched_set_tensor_backend(sched::ggml_backend_sched_t, node::Ptr{ggml_tensor}, backend::ggml_backend_t)::Cvoid
end

function ggml_backend_sched_get_tensor_backend(sched, node)
    @ccall libllama.ggml_backend_sched_get_tensor_backend(sched::ggml_backend_sched_t, node::Ptr{ggml_tensor})::ggml_backend_t
end

function ggml_backend_sched_split_graph(sched, graph)
    @ccall libllama.ggml_backend_sched_split_graph(sched::ggml_backend_sched_t, graph::Ptr{ggml_cgraph})::Cvoid
end

function ggml_backend_sched_alloc_graph(sched, graph)
    @ccall libllama.ggml_backend_sched_alloc_graph(sched::ggml_backend_sched_t, graph::Ptr{ggml_cgraph})::Bool
end

function ggml_backend_sched_graph_compute(sched, graph)
    @ccall libllama.ggml_backend_sched_graph_compute(sched::ggml_backend_sched_t, graph::Ptr{ggml_cgraph})::ggml_status
end

function ggml_backend_sched_graph_compute_async(sched, graph)
    @ccall libllama.ggml_backend_sched_graph_compute_async(sched::ggml_backend_sched_t, graph::Ptr{ggml_cgraph})::ggml_status
end

function ggml_backend_sched_synchronize(sched)
    @ccall libllama.ggml_backend_sched_synchronize(sched::ggml_backend_sched_t)::Cvoid
end

function ggml_backend_sched_reset(sched)
    @ccall libllama.ggml_backend_sched_reset(sched::ggml_backend_sched_t)::Cvoid
end

function ggml_backend_sched_set_eval_callback(sched, callback, user_data)
    @ccall libllama.ggml_backend_sched_set_eval_callback(sched::ggml_backend_sched_t, callback::ggml_backend_sched_eval_callback, user_data::Ptr{Cvoid})::Cvoid
end

function ggml_backend_sched_set_copy_callback(sched, callback, user_data)
    @ccall libllama.ggml_backend_sched_set_copy_callback(sched::ggml_backend_sched_t, callback::ggml_backend_sched_copy_callback, user_data::Ptr{Cvoid})::Cvoid
end

function ggml_backend_sched_set_realloc_callback(sched, callback, user_data)
    @ccall libllama.ggml_backend_sched_set_realloc_callback(sched::ggml_backend_sched_t, callback::ggml_backend_sched_realloc_callback, user_data::Ptr{Cvoid})::Cvoid
end

@cenum ggml_backend_meta_split_axis::UInt32 begin
    GGML_BACKEND_SPLIT_AXIS_0 = 0
    GGML_BACKEND_SPLIT_AXIS_1 = 1
    GGML_BACKEND_SPLIT_AXIS_2 = 2
    GGML_BACKEND_SPLIT_AXIS_3 = 3
    GGML_BACKEND_SPLIT_AXIS_MIRRORED = 10
    GGML_BACKEND_SPLIT_AXIS_PARTIAL = 11
    GGML_BACKEND_SPLIT_AXIS_NONE = 98
    GGML_BACKEND_SPLIT_AXIS_UNKNOWN = 99
end

function ggml_backend_meta_split_axis_name(split_axis)
    @ccall libllama.ggml_backend_meta_split_axis_name(split_axis::ggml_backend_meta_split_axis)::Ptr{Cchar}
end

mutable struct ggml_backend_meta_split_state
    axis::ggml_backend_meta_split_axis
    ne::NTuple{256, int64_t}
    nr::NTuple{16, uint32_t}
    n_segments::uint32_t
    ggml_backend_meta_split_state() = new()
end

# typedef struct ggml_backend_meta_split_state ( * ggml_backend_meta_get_split_state_t ) ( const struct ggml_tensor * tensor , void * userdata )
const ggml_backend_meta_get_split_state_t = Ptr{Cvoid}

function ggml_backend_meta_device(devs, n_devs, get_split_state, get_split_state_ud)
    @ccall libllama.ggml_backend_meta_device(devs::Ptr{ggml_backend_dev_t}, n_devs::size_t, get_split_state::ggml_backend_meta_get_split_state_t, get_split_state_ud::Ptr{Cvoid})::ggml_backend_dev_t
end

mutable struct ggml_backend_graph_copy
    buffer::ggml_backend_buffer_t
    ctx_allocated::Ptr{ggml_context}
    ctx_unallocated::Ptr{ggml_context}
    graph::Ptr{ggml_cgraph}
    ggml_backend_graph_copy() = new()
end

function ggml_backend_graph_copy(backend, graph)
    @ccall libllama.ggml_backend_graph_copy(backend::ggml_backend_t, graph::Ptr{ggml_cgraph})::ggml_backend_graph_copy
end

function ggml_backend_graph_copy_free(copy)
    @ccall libllama.ggml_backend_graph_copy_free(copy::ggml_backend_graph_copy)::Cvoid
end

# typedef bool ( * ggml_backend_eval_callback ) ( int node_index , struct ggml_tensor * t1 , struct ggml_tensor * t2 , void * user_data )
const ggml_backend_eval_callback = Ptr{Cvoid}

function ggml_backend_compare_graph_backend(backend1, backend2, graph, callback, user_data, test_nodes, num_test_nodes)
    @ccall libllama.ggml_backend_compare_graph_backend(backend1::ggml_backend_t, backend2::ggml_backend_t, graph::Ptr{ggml_cgraph}, callback::ggml_backend_eval_callback, user_data::Ptr{Cvoid}, test_nodes::Ptr{Ptr{ggml_tensor}}, num_test_nodes::size_t)::Bool
end

function ggml_backend_tensor_alloc(buffer, tensor, addr)
    @ccall libllama.ggml_backend_tensor_alloc(buffer::ggml_backend_buffer_t, tensor::Ptr{ggml_tensor}, addr::Ptr{Cvoid})::ggml_status
end

function ggml_backend_view_init(tensor)
    @ccall libllama.ggml_backend_view_init(tensor::Ptr{ggml_tensor})::ggml_status
end

function ggml_backend_cpu_buffer_from_ptr(ptr, size)
    @ccall libllama.ggml_backend_cpu_buffer_from_ptr(ptr::Ptr{Cvoid}, size::size_t)::ggml_backend_buffer_t
end

function ggml_backend_cpu_buffer_type()
    @ccall libllama.ggml_backend_cpu_buffer_type()::ggml_backend_buffer_type_t
end

mutable struct ggml_threadpool end

# typedef bool ( * ggml_abort_callback ) ( void * data )
const ggml_abort_callback = Ptr{Cvoid}

mutable struct ggml_cplan
    work_size::size_t
    work_data::Ptr{uint8_t}
    n_threads::Cint
    threadpool::Ptr{ggml_threadpool}
    abort_callback::ggml_abort_callback
    abort_callback_data::Ptr{Cvoid}
    use_ref::Bool
    ggml_cplan() = new()
end

@cenum ggml_numa_strategy::UInt32 begin
    GGML_NUMA_STRATEGY_DISABLED = 0
    GGML_NUMA_STRATEGY_DISTRIBUTE = 1
    GGML_NUMA_STRATEGY_ISOLATE = 2
    GGML_NUMA_STRATEGY_NUMACTL = 3
    GGML_NUMA_STRATEGY_MIRROR = 4
    GGML_NUMA_STRATEGY_COUNT = 5
end

function ggml_numa_init(numa)
    @ccall libllama.ggml_numa_init(numa::ggml_numa_strategy)::Cvoid
end

function ggml_is_numa()
    @ccall libllama.ggml_is_numa()::Bool
end

function ggml_new_i32(ctx, value)
    @ccall libllama.ggml_new_i32(ctx::Ptr{ggml_context}, value::int32_t)::Ptr{ggml_tensor}
end

function ggml_new_f32(ctx, value)
    @ccall libllama.ggml_new_f32(ctx::Ptr{ggml_context}, value::Cfloat)::Ptr{ggml_tensor}
end

function ggml_set_i32(tensor, value)
    @ccall libllama.ggml_set_i32(tensor::Ptr{ggml_tensor}, value::int32_t)::Ptr{ggml_tensor}
end

function ggml_set_f32(tensor, value)
    @ccall libllama.ggml_set_f32(tensor::Ptr{ggml_tensor}, value::Cfloat)::Ptr{ggml_tensor}
end

function ggml_get_i32_1d(tensor, i)
    @ccall libllama.ggml_get_i32_1d(tensor::Ptr{ggml_tensor}, i::Cint)::int32_t
end

function ggml_set_i32_1d(tensor, i, value)
    @ccall libllama.ggml_set_i32_1d(tensor::Ptr{ggml_tensor}, i::Cint, value::int32_t)::Cvoid
end

function ggml_get_i32_nd(tensor, i0, i1, i2, i3)
    @ccall libllama.ggml_get_i32_nd(tensor::Ptr{ggml_tensor}, i0::Cint, i1::Cint, i2::Cint, i3::Cint)::int32_t
end

function ggml_set_i32_nd(tensor, i0, i1, i2, i3, value)
    @ccall libllama.ggml_set_i32_nd(tensor::Ptr{ggml_tensor}, i0::Cint, i1::Cint, i2::Cint, i3::Cint, value::int32_t)::Cvoid
end

function ggml_get_f32_1d(tensor, i)
    @ccall libllama.ggml_get_f32_1d(tensor::Ptr{ggml_tensor}, i::Cint)::Cfloat
end

function ggml_set_f32_1d(tensor, i, value)
    @ccall libllama.ggml_set_f32_1d(tensor::Ptr{ggml_tensor}, i::Cint, value::Cfloat)::Cvoid
end

function ggml_get_f32_nd(tensor, i0, i1, i2, i3)
    @ccall libllama.ggml_get_f32_nd(tensor::Ptr{ggml_tensor}, i0::Cint, i1::Cint, i2::Cint, i3::Cint)::Cfloat
end

function ggml_set_f32_nd(tensor, i0, i1, i2, i3, value)
    @ccall libllama.ggml_set_f32_nd(tensor::Ptr{ggml_tensor}, i0::Cint, i1::Cint, i2::Cint, i3::Cint, value::Cfloat)::Cvoid
end

@cenum ggml_sched_priority::Int32 begin
    GGML_SCHED_PRIO_LOW = -1
    GGML_SCHED_PRIO_NORMAL = 0
    GGML_SCHED_PRIO_MEDIUM = 1
    GGML_SCHED_PRIO_HIGH = 2
    GGML_SCHED_PRIO_REALTIME = 3
end

struct ggml_threadpool_params
    cpumask::NTuple{512, Bool}
    n_threads::Cint
    prio::ggml_sched_priority
    poll::uint32_t
    strict_cpu::Bool
    paused::Bool
end

function ggml_threadpool_new(params)
    @ccall libllama.ggml_threadpool_new(params::Ptr{ggml_threadpool_params})::Ptr{ggml_threadpool}
end

function ggml_threadpool_free(threadpool)
    @ccall libllama.ggml_threadpool_free(threadpool::Ptr{ggml_threadpool})::Cvoid
end

function ggml_threadpool_get_n_threads(threadpool)
    @ccall libllama.ggml_threadpool_get_n_threads(threadpool::Ptr{ggml_threadpool})::Cint
end

function ggml_threadpool_pause(threadpool)
    @ccall libllama.ggml_threadpool_pause(threadpool::Ptr{ggml_threadpool})::Cvoid
end

function ggml_threadpool_resume(threadpool)
    @ccall libllama.ggml_threadpool_resume(threadpool::Ptr{ggml_threadpool})::Cvoid
end

function ggml_graph_plan(cgraph, n_threads, threadpool)
    @ccall libllama.ggml_graph_plan(cgraph::Ptr{ggml_cgraph}, n_threads::Cint, threadpool::Ptr{ggml_threadpool})::ggml_cplan
end

function ggml_graph_compute(cgraph, cplan)
    @ccall libllama.ggml_graph_compute(cgraph::Ptr{ggml_cgraph}, cplan::Ptr{ggml_cplan})::ggml_status
end

function ggml_graph_compute_with_ctx(ctx, cgraph, n_threads)
    @ccall libllama.ggml_graph_compute_with_ctx(ctx::Ptr{ggml_context}, cgraph::Ptr{ggml_cgraph}, n_threads::Cint)::ggml_status
end

function ggml_cpu_has_sse3()
    @ccall libllama.ggml_cpu_has_sse3()::Cint
end

function ggml_cpu_has_ssse3()
    @ccall libllama.ggml_cpu_has_ssse3()::Cint
end

function ggml_cpu_has_avx()
    @ccall libllama.ggml_cpu_has_avx()::Cint
end

function ggml_cpu_has_avx_vnni()
    @ccall libllama.ggml_cpu_has_avx_vnni()::Cint
end

function ggml_cpu_has_avx2()
    @ccall libllama.ggml_cpu_has_avx2()::Cint
end

function ggml_cpu_has_bmi2()
    @ccall libllama.ggml_cpu_has_bmi2()::Cint
end

function ggml_cpu_has_f16c()
    @ccall libllama.ggml_cpu_has_f16c()::Cint
end

function ggml_cpu_has_fma()
    @ccall libllama.ggml_cpu_has_fma()::Cint
end

function ggml_cpu_has_avx512()
    @ccall libllama.ggml_cpu_has_avx512()::Cint
end

function ggml_cpu_has_avx512_vbmi()
    @ccall libllama.ggml_cpu_has_avx512_vbmi()::Cint
end

function ggml_cpu_has_avx512_vnni()
    @ccall libllama.ggml_cpu_has_avx512_vnni()::Cint
end

function ggml_cpu_has_avx512_bf16()
    @ccall libllama.ggml_cpu_has_avx512_bf16()::Cint
end

function ggml_cpu_has_amx_int8()
    @ccall libllama.ggml_cpu_has_amx_int8()::Cint
end

function ggml_cpu_has_neon()
    @ccall libllama.ggml_cpu_has_neon()::Cint
end

function ggml_cpu_has_arm_fma()
    @ccall libllama.ggml_cpu_has_arm_fma()::Cint
end

function ggml_cpu_has_fp16_va()
    @ccall libllama.ggml_cpu_has_fp16_va()::Cint
end

function ggml_cpu_has_dotprod()
    @ccall libllama.ggml_cpu_has_dotprod()::Cint
end

function ggml_cpu_has_matmul_int8()
    @ccall libllama.ggml_cpu_has_matmul_int8()::Cint
end

function ggml_cpu_has_sve()
    @ccall libllama.ggml_cpu_has_sve()::Cint
end

function ggml_cpu_get_sve_cnt()
    @ccall libllama.ggml_cpu_get_sve_cnt()::Cint
end

function ggml_cpu_has_sme()
    @ccall libllama.ggml_cpu_has_sme()::Cint
end

function ggml_cpu_has_sme2()
    @ccall libllama.ggml_cpu_has_sme2()::Cint
end

function ggml_cpu_has_riscv_v()
    @ccall libllama.ggml_cpu_has_riscv_v()::Cint
end

function ggml_cpu_get_rvv_vlen()
    @ccall libllama.ggml_cpu_get_rvv_vlen()::Cint
end

function ggml_cpu_has_vsx()
    @ccall libllama.ggml_cpu_has_vsx()::Cint
end

function ggml_cpu_has_vxe()
    @ccall libllama.ggml_cpu_has_vxe()::Cint
end

function ggml_cpu_has_wasm_simd()
    @ccall libllama.ggml_cpu_has_wasm_simd()::Cint
end

function ggml_cpu_has_llamafile()
    @ccall libllama.ggml_cpu_has_llamafile()::Cint
end

# typedef void ( * ggml_vec_dot_t ) ( int n , float * GGML_RESTRICT s , size_t bs , const void * GGML_RESTRICT x , size_t bx , const void * GGML_RESTRICT y , size_t by , int nrc )
const ggml_vec_dot_t = Ptr{Cvoid}

# typedef void ( * ggml_from_float_t ) ( const float * GGML_RESTRICT x , void * GGML_RESTRICT y , int64_t k )
const ggml_from_float_t = Ptr{Cvoid}

mutable struct ggml_type_traits_cpu
    from_float::ggml_from_float_t
    vec_dot::ggml_vec_dot_t
    vec_dot_type::ggml_type
    nrows::int64_t
    ggml_type_traits_cpu() = new()
end

function ggml_get_type_traits_cpu(type)
    @ccall libllama.ggml_get_type_traits_cpu(type::ggml_type)::Ptr{ggml_type_traits_cpu}
end

function ggml_cpu_init()
    @ccall libllama.ggml_cpu_init()::Cvoid
end

function ggml_backend_cpu_init()
    @ccall libllama.ggml_backend_cpu_init()::ggml_backend_t
end

function ggml_backend_is_cpu(backend)
    @ccall libllama.ggml_backend_is_cpu(backend::ggml_backend_t)::Bool
end

function ggml_backend_cpu_set_n_threads(backend_cpu, n_threads)
    @ccall libllama.ggml_backend_cpu_set_n_threads(backend_cpu::ggml_backend_t, n_threads::Cint)::Cvoid
end

const ggml_threadpool_t = Ptr{ggml_threadpool}

function ggml_backend_cpu_set_threadpool(backend_cpu, threadpool)
    @ccall libllama.ggml_backend_cpu_set_threadpool(backend_cpu::ggml_backend_t, threadpool::ggml_threadpool_t)::Cvoid
end

function ggml_backend_cpu_set_abort_callback(backend_cpu, abort_callback, abort_callback_data)
    @ccall libllama.ggml_backend_cpu_set_abort_callback(backend_cpu::ggml_backend_t, abort_callback::ggml_abort_callback, abort_callback_data::Ptr{Cvoid})::Cvoid
end

function ggml_backend_cpu_set_use_ref(backend_cpu, use_ref)
    @ccall libllama.ggml_backend_cpu_set_use_ref(backend_cpu::ggml_backend_t, use_ref::Bool)::Cvoid
end

function ggml_backend_cpu_reg()
    @ccall libllama.ggml_backend_cpu_reg()::ggml_backend_reg_t
end

function ggml_cpu_fp32_to_fp32(arg1, arg2, arg3)
    @ccall libllama.ggml_cpu_fp32_to_fp32(arg1::Ptr{Cfloat}, arg2::Ptr{Cfloat}, arg3::int64_t)::Cvoid
end

function ggml_cpu_fp32_to_i32(arg1, arg2, arg3)
    @ccall libllama.ggml_cpu_fp32_to_i32(arg1::Ptr{Cfloat}, arg2::Ptr{int32_t}, arg3::int64_t)::Cvoid
end

const ggml_fp16_t = uint16_t

function ggml_cpu_fp32_to_fp16(arg1, arg2, arg3)
    @ccall libllama.ggml_cpu_fp32_to_fp16(arg1::Ptr{Cfloat}, arg2::Ptr{ggml_fp16_t}, arg3::int64_t)::Cvoid
end

function ggml_cpu_fp16_to_fp32(arg1, arg2, arg3)
    @ccall libllama.ggml_cpu_fp16_to_fp32(arg1::Ptr{ggml_fp16_t}, arg2::Ptr{Cfloat}, arg3::int64_t)::Cvoid
end

struct ggml_bf16_t
    bits::uint16_t
end

function ggml_cpu_fp32_to_bf16(arg1, arg2, arg3)
    @ccall libllama.ggml_cpu_fp32_to_bf16(arg1::Ptr{Cfloat}, arg2::Ptr{ggml_bf16_t}, arg3::int64_t)::Cvoid
end

function ggml_cpu_bf16_to_fp32(arg1, arg2, arg3)
    @ccall libllama.ggml_cpu_bf16_to_fp32(arg1::Ptr{ggml_bf16_t}, arg2::Ptr{Cfloat}, arg3::int64_t)::Cvoid
end

mutable struct ggml_opt_dataset end

mutable struct ggml_opt_context end

mutable struct ggml_opt_result end

const ggml_opt_dataset_t = Ptr{ggml_opt_dataset}

const ggml_opt_context_t = Ptr{ggml_opt_context}

const ggml_opt_result_t = Ptr{ggml_opt_result}

@cenum ggml_opt_loss_type::UInt32 begin
    GGML_OPT_LOSS_TYPE_MEAN = 0
    GGML_OPT_LOSS_TYPE_SUM = 1
    GGML_OPT_LOSS_TYPE_CROSS_ENTROPY = 2
    GGML_OPT_LOSS_TYPE_MEAN_SQUARED_ERROR = 3
end

function ggml_opt_dataset_init(type_data, type_label, ne_datapoint, ne_label, ndata, ndata_shard)
    @ccall libllama.ggml_opt_dataset_init(type_data::ggml_type, type_label::ggml_type, ne_datapoint::int64_t, ne_label::int64_t, ndata::int64_t, ndata_shard::int64_t)::ggml_opt_dataset_t
end

function ggml_opt_dataset_free(dataset)
    @ccall libllama.ggml_opt_dataset_free(dataset::ggml_opt_dataset_t)::Cvoid
end

function ggml_opt_dataset_ndata(dataset)
    @ccall libllama.ggml_opt_dataset_ndata(dataset::ggml_opt_dataset_t)::int64_t
end

function ggml_opt_dataset_data(dataset)
    @ccall libllama.ggml_opt_dataset_data(dataset::ggml_opt_dataset_t)::Ptr{ggml_tensor}
end

function ggml_opt_dataset_labels(dataset)
    @ccall libllama.ggml_opt_dataset_labels(dataset::ggml_opt_dataset_t)::Ptr{ggml_tensor}
end

function ggml_opt_dataset_shuffle(opt_ctx, dataset, idata)
    @ccall libllama.ggml_opt_dataset_shuffle(opt_ctx::ggml_opt_context_t, dataset::ggml_opt_dataset_t, idata::int64_t)::Cvoid
end

function ggml_opt_dataset_get_batch(dataset, data_batch, labels_batch, ibatch)
    @ccall libllama.ggml_opt_dataset_get_batch(dataset::ggml_opt_dataset_t, data_batch::Ptr{ggml_tensor}, labels_batch::Ptr{ggml_tensor}, ibatch::int64_t)::Cvoid
end

function ggml_opt_dataset_get_batch_host(dataset, data_batch, nb_data_batch, labels_batch, ibatch)
    @ccall libllama.ggml_opt_dataset_get_batch_host(dataset::ggml_opt_dataset_t, data_batch::Ptr{Cvoid}, nb_data_batch::size_t, labels_batch::Ptr{Cvoid}, ibatch::int64_t)::Cvoid
end

@cenum ggml_opt_build_type::UInt32 begin
    GGML_OPT_BUILD_TYPE_FORWARD = 10
    GGML_OPT_BUILD_TYPE_GRAD = 20
    GGML_OPT_BUILD_TYPE_OPT = 30
end

@cenum ggml_opt_optimizer_type::UInt32 begin
    GGML_OPT_OPTIMIZER_TYPE_ADAMW = 0
    GGML_OPT_OPTIMIZER_TYPE_SGD = 1
    GGML_OPT_OPTIMIZER_TYPE_COUNT = 2
end

struct ggml_opt_optimizer_params
    data::NTuple{28, UInt8}
end

function Base.getproperty(x::Ptr{ggml_opt_optimizer_params}, f::Symbol)
    f === :adamw && return Ptr{__JL_Ctag_1}(x + 0)
    f === :sgd && return Ptr{__JL_Ctag_2}(x + 20)
    return getfield(x, f)
end

function Base.getproperty(x::ggml_opt_optimizer_params, f::Symbol)
    r = Ref{ggml_opt_optimizer_params}(x)
    ptr = Base.unsafe_convert(Ptr{ggml_opt_optimizer_params}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{ggml_opt_optimizer_params}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::ggml_opt_optimizer_params, private::Bool = false)
    (:adamw, :sgd, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

# typedef struct ggml_opt_optimizer_params ( * ggml_opt_get_optimizer_params ) ( void * userdata )
const ggml_opt_get_optimizer_params = Ptr{Cvoid}

function ggml_opt_get_default_optimizer_params(userdata)
    @ccall libllama.ggml_opt_get_default_optimizer_params(userdata::Ptr{Cvoid})::ggml_opt_optimizer_params
end

function ggml_opt_get_constant_optimizer_params(userdata)
    @ccall libllama.ggml_opt_get_constant_optimizer_params(userdata::Ptr{Cvoid})::ggml_opt_optimizer_params
end

mutable struct ggml_opt_params
    backend_sched::ggml_backend_sched_t
    ctx_compute::Ptr{ggml_context}
    inputs::Ptr{ggml_tensor}
    outputs::Ptr{ggml_tensor}
    loss_type::ggml_opt_loss_type
    build_type::ggml_opt_build_type
    opt_period::int32_t
    get_opt_pars::ggml_opt_get_optimizer_params
    get_opt_pars_ud::Ptr{Cvoid}
    optimizer::ggml_opt_optimizer_type
    ggml_opt_params() = new()
end

function ggml_opt_default_params(backend_sched, loss_type)
    @ccall libllama.ggml_opt_default_params(backend_sched::ggml_backend_sched_t, loss_type::ggml_opt_loss_type)::ggml_opt_params
end

function ggml_opt_init(params)
    @ccall libllama.ggml_opt_init(params::ggml_opt_params)::ggml_opt_context_t
end

function ggml_opt_free(opt_ctx)
    @ccall libllama.ggml_opt_free(opt_ctx::ggml_opt_context_t)::Cvoid
end

function ggml_opt_reset(opt_ctx, optimizer)
    @ccall libllama.ggml_opt_reset(opt_ctx::ggml_opt_context_t, optimizer::Bool)::Cvoid
end

function ggml_opt_static_graphs(opt_ctx)
    @ccall libllama.ggml_opt_static_graphs(opt_ctx::ggml_opt_context_t)::Bool
end

function ggml_opt_inputs(opt_ctx)
    @ccall libllama.ggml_opt_inputs(opt_ctx::ggml_opt_context_t)::Ptr{ggml_tensor}
end

function ggml_opt_outputs(opt_ctx)
    @ccall libllama.ggml_opt_outputs(opt_ctx::ggml_opt_context_t)::Ptr{ggml_tensor}
end

function ggml_opt_labels(opt_ctx)
    @ccall libllama.ggml_opt_labels(opt_ctx::ggml_opt_context_t)::Ptr{ggml_tensor}
end

function ggml_opt_loss(opt_ctx)
    @ccall libllama.ggml_opt_loss(opt_ctx::ggml_opt_context_t)::Ptr{ggml_tensor}
end

function ggml_opt_pred(opt_ctx)
    @ccall libllama.ggml_opt_pred(opt_ctx::ggml_opt_context_t)::Ptr{ggml_tensor}
end

function ggml_opt_ncorrect(opt_ctx)
    @ccall libllama.ggml_opt_ncorrect(opt_ctx::ggml_opt_context_t)::Ptr{ggml_tensor}
end

function ggml_opt_grad_acc(opt_ctx, node)
    @ccall libllama.ggml_opt_grad_acc(opt_ctx::ggml_opt_context_t, node::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_opt_context_optimizer_type(arg1)
    @ccall libllama.ggml_opt_context_optimizer_type(arg1::ggml_opt_context_t)::ggml_opt_optimizer_type
end

function ggml_opt_optimizer_name(arg1)
    @ccall libllama.ggml_opt_optimizer_name(arg1::ggml_opt_optimizer_type)::Ptr{Cchar}
end

function ggml_opt_result_init()
    @ccall libllama.ggml_opt_result_init()::ggml_opt_result_t
end

function ggml_opt_result_free(result)
    @ccall libllama.ggml_opt_result_free(result::ggml_opt_result_t)::Cvoid
end

function ggml_opt_result_reset(result)
    @ccall libllama.ggml_opt_result_reset(result::ggml_opt_result_t)::Cvoid
end

function ggml_opt_result_ndata(result, ndata)
    @ccall libllama.ggml_opt_result_ndata(result::ggml_opt_result_t, ndata::Ptr{int64_t})::Cvoid
end

function ggml_opt_result_loss(result, loss, unc)
    @ccall libllama.ggml_opt_result_loss(result::ggml_opt_result_t, loss::Ptr{Cdouble}, unc::Ptr{Cdouble})::Cvoid
end

function ggml_opt_result_pred(result, pred)
    @ccall libllama.ggml_opt_result_pred(result::ggml_opt_result_t, pred::Ptr{int32_t})::Cvoid
end

function ggml_opt_result_accuracy(result, accuracy, unc)
    @ccall libllama.ggml_opt_result_accuracy(result::ggml_opt_result_t, accuracy::Ptr{Cdouble}, unc::Ptr{Cdouble})::Cvoid
end

function ggml_opt_prepare_alloc(opt_ctx, ctx_compute, gf, inputs, outputs)
    @ccall libllama.ggml_opt_prepare_alloc(opt_ctx::ggml_opt_context_t, ctx_compute::Ptr{ggml_context}, gf::Ptr{ggml_cgraph}, inputs::Ptr{ggml_tensor}, outputs::Ptr{ggml_tensor})::Cvoid
end

function ggml_opt_alloc(opt_ctx, backward)
    @ccall libllama.ggml_opt_alloc(opt_ctx::ggml_opt_context_t, backward::Bool)::Cvoid
end

function ggml_opt_eval(opt_ctx, result)
    @ccall libllama.ggml_opt_eval(opt_ctx::ggml_opt_context_t, result::ggml_opt_result_t)::Cvoid
end

# typedef void ( * ggml_opt_epoch_callback ) ( bool train , // true after training evaluation, false after validation evaluation ggml_opt_context_t opt_ctx , ggml_opt_dataset_t dataset , ggml_opt_result_t result , // result associated with the dataset subsection int64_t ibatch , // number of batches that have been evaluated so far int64_t ibatch_max , // total number of batches in this dataset subsection int64_t t_start_us )
const ggml_opt_epoch_callback = Ptr{Cvoid}

function ggml_opt_epoch(opt_ctx, dataset, result_train, result_eval, idata_split, callback_train, callback_eval)
    @ccall libllama.ggml_opt_epoch(opt_ctx::ggml_opt_context_t, dataset::ggml_opt_dataset_t, result_train::ggml_opt_result_t, result_eval::ggml_opt_result_t, idata_split::int64_t, callback_train::ggml_opt_epoch_callback, callback_eval::ggml_opt_epoch_callback)::Cvoid
end

function ggml_opt_epoch_callback_progress_bar(train, opt_ctx, dataset, result, ibatch, ibatch_max, t_start_us)
    @ccall libllama.ggml_opt_epoch_callback_progress_bar(train::Bool, opt_ctx::ggml_opt_context_t, dataset::ggml_opt_dataset_t, result::ggml_opt_result_t, ibatch::int64_t, ibatch_max::int64_t, t_start_us::int64_t)::Cvoid
end

function ggml_opt_fit(backend_sched, ctx_compute, inputs, outputs, dataset, loss_type, optimizer, get_opt_pars, nepoch, nbatch_logical, val_split, silent)
    @ccall libllama.ggml_opt_fit(backend_sched::ggml_backend_sched_t, ctx_compute::Ptr{ggml_context}, inputs::Ptr{ggml_tensor}, outputs::Ptr{ggml_tensor}, dataset::ggml_opt_dataset_t, loss_type::ggml_opt_loss_type, optimizer::ggml_opt_optimizer_type, get_opt_pars::ggml_opt_get_optimizer_params, nepoch::int64_t, nbatch_logical::int64_t, val_split::Cfloat, silent::Bool)::Cvoid
end

# typedef void ( * ggml_abort_callback_t ) ( const char * error_message )
const ggml_abort_callback_t = Ptr{Cvoid}

function ggml_set_abort_callback(callback)
    @ccall libllama.ggml_set_abort_callback(callback::ggml_abort_callback_t)::ggml_abort_callback_t
end

function ggml_status_to_string(status)
    @ccall libllama.ggml_status_to_string(status::ggml_status)::Ptr{Cchar}
end

function ggml_fp16_to_fp32(arg1)
    @ccall libllama.ggml_fp16_to_fp32(arg1::ggml_fp16_t)::Cfloat
end

function ggml_fp32_to_fp16(arg1)
    @ccall libllama.ggml_fp32_to_fp16(arg1::Cfloat)::ggml_fp16_t
end

function ggml_fp16_to_fp32_row(arg1, arg2, arg3)
    @ccall libllama.ggml_fp16_to_fp32_row(arg1::Ptr{ggml_fp16_t}, arg2::Ptr{Cfloat}, arg3::int64_t)::Cvoid
end

function ggml_fp32_to_fp16_row(arg1, arg2, arg3)
    @ccall libllama.ggml_fp32_to_fp16_row(arg1::Ptr{Cfloat}, arg2::Ptr{ggml_fp16_t}, arg3::int64_t)::Cvoid
end

function ggml_fp32_to_bf16(arg1)
    @ccall libllama.ggml_fp32_to_bf16(arg1::Cfloat)::ggml_bf16_t
end

function ggml_bf16_to_fp32(arg1)
    @ccall libllama.ggml_bf16_to_fp32(arg1::ggml_bf16_t)::Cfloat
end

function ggml_bf16_to_fp32_row(arg1, arg2, arg3)
    @ccall libllama.ggml_bf16_to_fp32_row(arg1::Ptr{ggml_bf16_t}, arg2::Ptr{Cfloat}, arg3::int64_t)::Cvoid
end

function ggml_fp32_to_bf16_row_ref(arg1, arg2, arg3)
    @ccall libllama.ggml_fp32_to_bf16_row_ref(arg1::Ptr{Cfloat}, arg2::Ptr{ggml_bf16_t}, arg3::int64_t)::Cvoid
end

function ggml_fp32_to_bf16_row(arg1, arg2, arg3)
    @ccall libllama.ggml_fp32_to_bf16_row(arg1::Ptr{Cfloat}, arg2::Ptr{ggml_bf16_t}, arg3::int64_t)::Cvoid
end

mutable struct ggml_fp8_e4m3_t
    bits::uint8_t
    ggml_fp8_e4m3_t() = new()
end

mutable struct ggml_object end

@cenum ggml_prec::UInt32 begin
    GGML_PREC_UNDEFINED = 0
    GGML_PREC_F32 = 10
    GGML_PREC_BF16 = 15
    GGML_PREC_F16 = 20
    GGML_PREC_Q8 = 30
    GGML_PREC_Q4 = 40
end

@cenum ggml_op_hint::UInt32 begin
    GGML_HINT_NONE = 0
    GGML_HINT_SRC0_IS_HADAMARD = 1
end

@cenum ggml_ftype::Int32 begin
    GGML_FTYPE_UNKNOWN = -1
    GGML_FTYPE_ALL_F32 = 0
    GGML_FTYPE_MOSTLY_F16 = 1
    GGML_FTYPE_MOSTLY_Q4_0 = 2
    GGML_FTYPE_MOSTLY_Q4_1 = 3
    GGML_FTYPE_MOSTLY_Q4_1_SOME_F16 = 4
    GGML_FTYPE_MOSTLY_Q8_0 = 7
    GGML_FTYPE_MOSTLY_Q5_0 = 8
    GGML_FTYPE_MOSTLY_Q5_1 = 9
    GGML_FTYPE_MOSTLY_Q2_K = 10
    GGML_FTYPE_MOSTLY_Q3_K = 11
    GGML_FTYPE_MOSTLY_Q4_K = 12
    GGML_FTYPE_MOSTLY_Q5_K = 13
    GGML_FTYPE_MOSTLY_Q6_K = 14
    GGML_FTYPE_MOSTLY_IQ2_XXS = 15
    GGML_FTYPE_MOSTLY_IQ2_XS = 16
    GGML_FTYPE_MOSTLY_IQ3_XXS = 17
    GGML_FTYPE_MOSTLY_IQ1_S = 18
    GGML_FTYPE_MOSTLY_IQ4_NL = 19
    GGML_FTYPE_MOSTLY_IQ3_S = 20
    GGML_FTYPE_MOSTLY_IQ2_S = 21
    GGML_FTYPE_MOSTLY_IQ4_XS = 22
    GGML_FTYPE_MOSTLY_IQ1_M = 23
    GGML_FTYPE_MOSTLY_BF16 = 24
    GGML_FTYPE_MOSTLY_MXFP4 = 25
    GGML_FTYPE_MOSTLY_NVFP4 = 26
    GGML_FTYPE_MOSTLY_Q1_0 = 27
    GGML_FTYPE_MOSTLY_Q2_0 = 28
    GGML_FTYPE_MOSTLY_F8_E4M3 = 29
end

@cenum ggml_unary_op::UInt32 begin
    GGML_UNARY_OP_ABS = 0
    GGML_UNARY_OP_SGN = 1
    GGML_UNARY_OP_NEG = 2
    GGML_UNARY_OP_STEP = 3
    GGML_UNARY_OP_TANH = 4
    GGML_UNARY_OP_ELU = 5
    GGML_UNARY_OP_RELU = 6
    GGML_UNARY_OP_SIGMOID = 7
    GGML_UNARY_OP_GELU = 8
    GGML_UNARY_OP_GELU_QUICK = 9
    GGML_UNARY_OP_SILU = 10
    GGML_UNARY_OP_HARDSWISH = 11
    GGML_UNARY_OP_HARDSIGMOID = 12
    GGML_UNARY_OP_EXP = 13
    GGML_UNARY_OP_EXPM1 = 14
    GGML_UNARY_OP_SOFTPLUS = 15
    GGML_UNARY_OP_GELU_ERF = 16
    GGML_UNARY_OP_XIELU = 17
    GGML_UNARY_OP_FLOOR = 18
    GGML_UNARY_OP_CEIL = 19
    GGML_UNARY_OP_ROUND = 20
    GGML_UNARY_OP_TRUNC = 21
    GGML_UNARY_OP_COUNT = 22
end

@cenum ggml_glu_op::UInt32 begin
    GGML_GLU_OP_REGLU = 0
    GGML_GLU_OP_GEGLU = 1
    GGML_GLU_OP_SWIGLU = 2
    GGML_GLU_OP_SWIGLU_OAI = 3
    GGML_GLU_OP_GEGLU_ERF = 4
    GGML_GLU_OP_GEGLU_QUICK = 5
    GGML_GLU_OP_SWIGLU_CLAMP = 6
    GGML_GLU_OP_COUNT = 7
end

@cenum ggml_object_type::UInt32 begin
    GGML_OBJECT_TYPE_TENSOR = 0
    GGML_OBJECT_TYPE_GRAPH = 1
    GGML_OBJECT_TYPE_WORK_BUFFER = 2
end

@cenum ggml_log_level::UInt32 begin
    GGML_LOG_LEVEL_NONE = 0
    GGML_LOG_LEVEL_DEBUG = 1
    GGML_LOG_LEVEL_INFO = 2
    GGML_LOG_LEVEL_WARN = 3
    GGML_LOG_LEVEL_ERROR = 4
    GGML_LOG_LEVEL_CONT = 5
end

@cenum ggml_tensor_flag::UInt32 begin
    GGML_TENSOR_FLAG_INPUT = 1
    GGML_TENSOR_FLAG_OUTPUT = 2
    GGML_TENSOR_FLAG_PARAM = 4
    GGML_TENSOR_FLAG_LOSS = 8
    GGML_TENSOR_FLAG_COMPUTE = 16
end

@cenum ggml_tri_type::UInt32 begin
    GGML_TRI_TYPE_UPPER_DIAG = 0
    GGML_TRI_TYPE_UPPER = 1
    GGML_TRI_TYPE_LOWER_DIAG = 2
    GGML_TRI_TYPE_LOWER = 3
end

mutable struct ggml_init_params
    mem_size::size_t
    mem_buffer::Ptr{Cvoid}
    no_alloc::Bool
    ggml_init_params() = new()
end

const ggml_tensor_t = Ptr{ggml_tensor}

function ggml_guid_matches(guid_a, guid_b)
    @ccall libllama.ggml_guid_matches(guid_a::ggml_guid_t, guid_b::ggml_guid_t)::Bool
end

function ggml_version()
    @ccall libllama.ggml_version()::Ptr{Cchar}
end

function ggml_commit()
    @ccall libllama.ggml_commit()::Ptr{Cchar}
end

function ggml_time_init()
    @ccall libllama.ggml_time_init()::Cvoid
end

function ggml_time_ms()
    @ccall libllama.ggml_time_ms()::int64_t
end

function ggml_time_us()
    @ccall libllama.ggml_time_us()::int64_t
end

function ggml_cycles()
    @ccall libllama.ggml_cycles()::int64_t
end

function ggml_cycles_per_ms()
    @ccall libllama.ggml_cycles_per_ms()::int64_t
end

function ggml_fopen(fname, mode)
    @ccall libllama.ggml_fopen(fname::Ptr{Cchar}, mode::Ptr{Cchar})::Ptr{FILE}
end

function ggml_print_object(obj)
    @ccall libllama.ggml_print_object(obj::Ptr{ggml_object})::Cvoid
end

function ggml_print_objects(ctx)
    @ccall libllama.ggml_print_objects(ctx::Ptr{ggml_context})::Cvoid
end

function ggml_nelements(tensor)
    @ccall libllama.ggml_nelements(tensor::Ptr{ggml_tensor})::int64_t
end

function ggml_nrows(tensor)
    @ccall libllama.ggml_nrows(tensor::Ptr{ggml_tensor})::int64_t
end

function ggml_nbytes(tensor)
    @ccall libllama.ggml_nbytes(tensor::Ptr{ggml_tensor})::size_t
end

function ggml_nbytes_pad(tensor)
    @ccall libllama.ggml_nbytes_pad(tensor::Ptr{ggml_tensor})::size_t
end

function ggml_blck_size(type)
    @ccall libllama.ggml_blck_size(type::ggml_type)::int64_t
end

function ggml_type_size(type)
    @ccall libllama.ggml_type_size(type::ggml_type)::size_t
end

function ggml_row_size(type, ne)
    @ccall libllama.ggml_row_size(type::ggml_type, ne::int64_t)::size_t
end

function ggml_type_name(type)
    @ccall libllama.ggml_type_name(type::ggml_type)::Ptr{Cchar}
end

function ggml_op_name(op)
    @ccall libllama.ggml_op_name(op::ggml_op)::Ptr{Cchar}
end

function ggml_op_symbol(op)
    @ccall libllama.ggml_op_symbol(op::ggml_op)::Ptr{Cchar}
end

function ggml_unary_op_name(op)
    @ccall libllama.ggml_unary_op_name(op::ggml_unary_op)::Ptr{Cchar}
end

function ggml_glu_op_name(op)
    @ccall libllama.ggml_glu_op_name(op::ggml_glu_op)::Ptr{Cchar}
end

function ggml_op_desc(t)
    @ccall libllama.ggml_op_desc(t::Ptr{ggml_tensor})::Ptr{Cchar}
end

function ggml_element_size(tensor)
    @ccall libllama.ggml_element_size(tensor::Ptr{ggml_tensor})::size_t
end

function ggml_is_quantized(type)
    @ccall libllama.ggml_is_quantized(type::ggml_type)::Bool
end

function ggml_needs_scale(type)
    @ccall libllama.ggml_needs_scale(type::ggml_type)::Bool
end

function ggml_ftype_to_ggml_type(ftype)
    @ccall libllama.ggml_ftype_to_ggml_type(ftype::ggml_ftype)::ggml_type
end

function ggml_is_transposed(tensor)
    @ccall libllama.ggml_is_transposed(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_permuted(tensor)
    @ccall libllama.ggml_is_permuted(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_empty(tensor)
    @ccall libllama.ggml_is_empty(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_view(tensor)
    @ccall libllama.ggml_is_view(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_scalar(tensor)
    @ccall libllama.ggml_is_scalar(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_vector(tensor)
    @ccall libllama.ggml_is_vector(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_matrix(tensor)
    @ccall libllama.ggml_is_matrix(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_3d(tensor)
    @ccall libllama.ggml_is_3d(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_n_dims(tensor)
    @ccall libllama.ggml_n_dims(tensor::Ptr{ggml_tensor})::Cint
end

function ggml_is_contiguous(tensor)
    @ccall libllama.ggml_is_contiguous(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_0(tensor)
    @ccall libllama.ggml_is_contiguous_0(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_1(tensor)
    @ccall libllama.ggml_is_contiguous_1(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_2(tensor)
    @ccall libllama.ggml_is_contiguous_2(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_to_1(tensor)
    @ccall libllama.ggml_is_contiguous_to_1(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_to_2(tensor)
    @ccall libllama.ggml_is_contiguous_to_2(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_to_3(tensor)
    @ccall libllama.ggml_is_contiguous_to_3(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguously_allocated(tensor)
    @ccall libllama.ggml_is_contiguously_allocated(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_channels(tensor)
    @ccall libllama.ggml_is_contiguous_channels(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_is_contiguous_rows(tensor)
    @ccall libllama.ggml_is_contiguous_rows(tensor::Ptr{ggml_tensor})::Bool
end

function ggml_are_same_shape(t0, t1)
    @ccall libllama.ggml_are_same_shape(t0::Ptr{ggml_tensor}, t1::Ptr{ggml_tensor})::Bool
end

function ggml_are_same_stride(t0, t1)
    @ccall libllama.ggml_are_same_stride(t0::Ptr{ggml_tensor}, t1::Ptr{ggml_tensor})::Bool
end

function ggml_can_repeat(t0, t1)
    @ccall libllama.ggml_can_repeat(t0::Ptr{ggml_tensor}, t1::Ptr{ggml_tensor})::Bool
end

function ggml_tensor_overhead()
    @ccall libllama.ggml_tensor_overhead()::size_t
end

function ggml_validate_row_data(type, data, nbytes)
    @ccall libllama.ggml_validate_row_data(type::ggml_type, data::Ptr{Cvoid}, nbytes::size_t)::Bool
end

function ggml_init(params)
    @ccall libllama.ggml_init(params::ggml_init_params)::Ptr{ggml_context}
end

function ggml_reset(ctx)
    @ccall libllama.ggml_reset(ctx::Ptr{ggml_context})::Cvoid
end

function ggml_free(ctx)
    @ccall libllama.ggml_free(ctx::Ptr{ggml_context})::Cvoid
end

function ggml_used_mem(ctx)
    @ccall libllama.ggml_used_mem(ctx::Ptr{ggml_context})::size_t
end

function ggml_get_no_alloc(ctx)
    @ccall libllama.ggml_get_no_alloc(ctx::Ptr{ggml_context})::Bool
end

function ggml_set_no_alloc(ctx, no_alloc)
    @ccall libllama.ggml_set_no_alloc(ctx::Ptr{ggml_context}, no_alloc::Bool)::Cvoid
end

function ggml_get_mem_buffer(ctx)
    @ccall libllama.ggml_get_mem_buffer(ctx::Ptr{ggml_context})::Ptr{Cvoid}
end

function ggml_get_mem_size(ctx)
    @ccall libllama.ggml_get_mem_size(ctx::Ptr{ggml_context})::size_t
end

function ggml_get_max_tensor_size(ctx)
    @ccall libllama.ggml_get_max_tensor_size(ctx::Ptr{ggml_context})::size_t
end

function ggml_new_tensor(ctx, type, n_dims, ne)
    @ccall libllama.ggml_new_tensor(ctx::Ptr{ggml_context}, type::ggml_type, n_dims::Cint, ne::Ptr{int64_t})::Ptr{ggml_tensor}
end

function ggml_new_tensor_1d(ctx, type, ne0)
    @ccall libllama.ggml_new_tensor_1d(ctx::Ptr{ggml_context}, type::ggml_type, ne0::int64_t)::Ptr{ggml_tensor}
end

function ggml_new_tensor_2d(ctx, type, ne0, ne1)
    @ccall libllama.ggml_new_tensor_2d(ctx::Ptr{ggml_context}, type::ggml_type, ne0::int64_t, ne1::int64_t)::Ptr{ggml_tensor}
end

function ggml_new_tensor_3d(ctx, type, ne0, ne1, ne2)
    @ccall libllama.ggml_new_tensor_3d(ctx::Ptr{ggml_context}, type::ggml_type, ne0::int64_t, ne1::int64_t, ne2::int64_t)::Ptr{ggml_tensor}
end

function ggml_new_tensor_4d(ctx, type, ne0, ne1, ne2, ne3)
    @ccall libllama.ggml_new_tensor_4d(ctx::Ptr{ggml_context}, type::ggml_type, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t)::Ptr{ggml_tensor}
end

function ggml_new_buffer(ctx, nbytes)
    @ccall libllama.ggml_new_buffer(ctx::Ptr{ggml_context}, nbytes::size_t)::Ptr{Cvoid}
end

function ggml_dup_tensor(ctx, src)
    @ccall libllama.ggml_dup_tensor(ctx::Ptr{ggml_context}, src::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_view_tensor(ctx, src)
    @ccall libllama.ggml_view_tensor(ctx::Ptr{ggml_context}, src::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_get_first_tensor(ctx)
    @ccall libllama.ggml_get_first_tensor(ctx::Ptr{ggml_context})::Ptr{ggml_tensor}
end

function ggml_get_next_tensor(ctx, tensor)
    @ccall libllama.ggml_get_next_tensor(ctx::Ptr{ggml_context}, tensor::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_get_tensor(ctx, name)
    @ccall libllama.ggml_get_tensor(ctx::Ptr{ggml_context}, name::Ptr{Cchar})::Ptr{ggml_tensor}
end

function ggml_unravel_index(tensor, i, i0, i1, i2, i3)
    @ccall libllama.ggml_unravel_index(tensor::Ptr{ggml_tensor}, i::int64_t, i0::Ptr{int64_t}, i1::Ptr{int64_t}, i2::Ptr{int64_t}, i3::Ptr{int64_t})::Cvoid
end

function ggml_get_unary_op(tensor)
    @ccall libllama.ggml_get_unary_op(tensor::Ptr{ggml_tensor})::ggml_unary_op
end

function ggml_get_glu_op(tensor)
    @ccall libllama.ggml_get_glu_op(tensor::Ptr{ggml_tensor})::ggml_glu_op
end

function ggml_get_data(tensor)
    @ccall libllama.ggml_get_data(tensor::Ptr{ggml_tensor})::Ptr{Cvoid}
end

function ggml_get_data_f32(tensor)
    @ccall libllama.ggml_get_data_f32(tensor::Ptr{ggml_tensor})::Ptr{Cfloat}
end

function ggml_get_name(tensor)
    @ccall libllama.ggml_get_name(tensor::Ptr{ggml_tensor})::Ptr{Cchar}
end

function ggml_set_name(tensor, name)
    @ccall libllama.ggml_set_name(tensor::Ptr{ggml_tensor}, name::Ptr{Cchar})::Ptr{ggml_tensor}
end

function ggml_set_input(tensor)
    @ccall libllama.ggml_set_input(tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_set_output(tensor)
    @ccall libllama.ggml_set_output(tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_set_param(tensor)
    @ccall libllama.ggml_set_param(tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_set_loss(tensor)
    @ccall libllama.ggml_set_loss(tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_dup(ctx, a)
    @ccall libllama.ggml_dup(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_dup_inplace(ctx, a)
    @ccall libllama.ggml_dup_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_add(ctx, a, b)
    @ccall libllama.ggml_add(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_add_inplace(ctx, a, b)
    @ccall libllama.ggml_add_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_add_cast(ctx, a, b, type)
    @ccall libllama.ggml_add_cast(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, type::ggml_type)::Ptr{ggml_tensor}
end

function ggml_add_id(ctx, a, b, ids)
    @ccall libllama.ggml_add_id(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, ids::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_acc(ctx, a, b, nb1, nb2, nb3, offset)
    @ccall libllama.ggml_acc(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, nb1::size_t, nb2::size_t, nb3::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_acc_inplace(ctx, a, b, nb1, nb2, nb3, offset)
    @ccall libllama.ggml_acc_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, nb1::size_t, nb2::size_t, nb3::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_sub(ctx, a, b)
    @ccall libllama.ggml_sub(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sub_inplace(ctx, a, b)
    @ccall libllama.ggml_sub_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_mul(ctx, a, b)
    @ccall libllama.ggml_mul(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_mul_inplace(ctx, a, b)
    @ccall libllama.ggml_mul_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_div(ctx, a, b)
    @ccall libllama.ggml_div(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_div_inplace(ctx, a, b)
    @ccall libllama.ggml_div_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sqr(ctx, a)
    @ccall libllama.ggml_sqr(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sqr_inplace(ctx, a)
    @ccall libllama.ggml_sqr_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sqrt(ctx, a)
    @ccall libllama.ggml_sqrt(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sqrt_inplace(ctx, a)
    @ccall libllama.ggml_sqrt_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_log(ctx, a)
    @ccall libllama.ggml_log(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_log_inplace(ctx, a)
    @ccall libllama.ggml_log_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_expm1(ctx, a)
    @ccall libllama.ggml_expm1(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_expm1_inplace(ctx, a)
    @ccall libllama.ggml_expm1_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_softplus(ctx, a)
    @ccall libllama.ggml_softplus(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_softplus_inplace(ctx, a)
    @ccall libllama.ggml_softplus_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sin(ctx, a)
    @ccall libllama.ggml_sin(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sin_inplace(ctx, a)
    @ccall libllama.ggml_sin_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_cos(ctx, a)
    @ccall libllama.ggml_cos(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_cos_inplace(ctx, a)
    @ccall libllama.ggml_cos_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sum(ctx, a)
    @ccall libllama.ggml_sum(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sum_rows(ctx, a)
    @ccall libllama.ggml_sum_rows(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_cumsum(ctx, a)
    @ccall libllama.ggml_cumsum(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_mean(ctx, a)
    @ccall libllama.ggml_mean(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_argmax(ctx, a)
    @ccall libllama.ggml_argmax(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_count_equal(ctx, a, b)
    @ccall libllama.ggml_count_equal(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_repeat(ctx, a, b)
    @ccall libllama.ggml_repeat(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_repeat_4d(ctx, a, ne0, ne1, ne2, ne3)
    @ccall libllama.ggml_repeat_4d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t)::Ptr{ggml_tensor}
end

function ggml_repeat_back(ctx, a, b)
    @ccall libllama.ggml_repeat_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_concat(ctx, a, b, dim)
    @ccall libllama.ggml_concat(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, dim::Cint)::Ptr{ggml_tensor}
end

function ggml_abs(ctx, a)
    @ccall libllama.ggml_abs(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_abs_inplace(ctx, a)
    @ccall libllama.ggml_abs_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sgn(ctx, a)
    @ccall libllama.ggml_sgn(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sgn_inplace(ctx, a)
    @ccall libllama.ggml_sgn_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_neg(ctx, a)
    @ccall libllama.ggml_neg(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_neg_inplace(ctx, a)
    @ccall libllama.ggml_neg_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_step(ctx, a)
    @ccall libllama.ggml_step(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_step_inplace(ctx, a)
    @ccall libllama.ggml_step_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_tanh(ctx, a)
    @ccall libllama.ggml_tanh(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_tanh_inplace(ctx, a)
    @ccall libllama.ggml_tanh_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_elu(ctx, a)
    @ccall libllama.ggml_elu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_elu_inplace(ctx, a)
    @ccall libllama.ggml_elu_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_relu(ctx, a)
    @ccall libllama.ggml_relu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_leaky_relu(ctx, a, negative_slope, inplace)
    @ccall libllama.ggml_leaky_relu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, negative_slope::Cfloat, inplace::Bool)::Ptr{ggml_tensor}
end

function ggml_relu_inplace(ctx, a)
    @ccall libllama.ggml_relu_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sigmoid(ctx, a)
    @ccall libllama.ggml_sigmoid(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sigmoid_inplace(ctx, a)
    @ccall libllama.ggml_sigmoid_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gelu(ctx, a)
    @ccall libllama.ggml_gelu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gelu_inplace(ctx, a)
    @ccall libllama.ggml_gelu_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gelu_erf(ctx, a)
    @ccall libllama.ggml_gelu_erf(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gelu_erf_inplace(ctx, a)
    @ccall libllama.ggml_gelu_erf_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gelu_quick(ctx, a)
    @ccall libllama.ggml_gelu_quick(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gelu_quick_inplace(ctx, a)
    @ccall libllama.ggml_gelu_quick_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_silu(ctx, a)
    @ccall libllama.ggml_silu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_silu_inplace(ctx, a)
    @ccall libllama.ggml_silu_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_silu_back(ctx, a, b)
    @ccall libllama.ggml_silu_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_sigmoid_back(ctx, a, b)
    @ccall libllama.ggml_sigmoid_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_hardswish(ctx, a)
    @ccall libllama.ggml_hardswish(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_hardsigmoid(ctx, a)
    @ccall libllama.ggml_hardsigmoid(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_exp(ctx, a)
    @ccall libllama.ggml_exp(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_exp_inplace(ctx, a)
    @ccall libllama.ggml_exp_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_floor(ctx, a)
    @ccall libllama.ggml_floor(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_floor_inplace(ctx, a)
    @ccall libllama.ggml_floor_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_ceil(ctx, a)
    @ccall libllama.ggml_ceil(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_ceil_inplace(ctx, a)
    @ccall libllama.ggml_ceil_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_round(ctx, a)
    @ccall libllama.ggml_round(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_round_inplace(ctx, a)
    @ccall libllama.ggml_round_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_trunc(ctx, a)
    @ccall libllama.ggml_trunc(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_trunc_inplace(ctx, a)
    @ccall libllama.ggml_trunc_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_xielu(ctx, a, alpha_n, alpha_p, beta, eps)
    @ccall libllama.ggml_xielu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, alpha_n::Cfloat, alpha_p::Cfloat, beta::Cfloat, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_glu(ctx, a, op, swapped)
    @ccall libllama.ggml_glu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, op::ggml_glu_op, swapped::Bool)::Ptr{ggml_tensor}
end

function ggml_reglu(ctx, a)
    @ccall libllama.ggml_reglu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_reglu_swapped(ctx, a)
    @ccall libllama.ggml_reglu_swapped(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu(ctx, a)
    @ccall libllama.ggml_geglu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_swapped(ctx, a)
    @ccall libllama.ggml_geglu_swapped(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_swiglu(ctx, a)
    @ccall libllama.ggml_swiglu(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_swiglu_swapped(ctx, a)
    @ccall libllama.ggml_swiglu_swapped(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_erf(ctx, a)
    @ccall libllama.ggml_geglu_erf(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_erf_swapped(ctx, a)
    @ccall libllama.ggml_geglu_erf_swapped(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_quick(ctx, a)
    @ccall libllama.ggml_geglu_quick(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_quick_swapped(ctx, a)
    @ccall libllama.ggml_geglu_quick_swapped(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_glu_split(ctx, a, b, op)
    @ccall libllama.ggml_glu_split(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, op::ggml_glu_op)::Ptr{ggml_tensor}
end

function ggml_reglu_split(ctx, a, b)
    @ccall libllama.ggml_reglu_split(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_split(ctx, a, b)
    @ccall libllama.ggml_geglu_split(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_swiglu_split(ctx, a, b)
    @ccall libllama.ggml_swiglu_split(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_erf_split(ctx, a, b)
    @ccall libllama.ggml_geglu_erf_split(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_geglu_quick_split(ctx, a, b)
    @ccall libllama.ggml_geglu_quick_split(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_swiglu_oai(ctx, a, b, alpha, limit)
    @ccall libllama.ggml_swiglu_oai(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, alpha::Cfloat, limit::Cfloat)::Ptr{ggml_tensor}
end

function ggml_swiglu_clamp(ctx, a, b, limit)
    @ccall libllama.ggml_swiglu_clamp(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, limit::Cfloat)::Ptr{ggml_tensor}
end

function ggml_norm(ctx, a, eps)
    @ccall libllama.ggml_norm(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_norm_inplace(ctx, a, eps)
    @ccall libllama.ggml_norm_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rms_norm(ctx, a, eps)
    @ccall libllama.ggml_rms_norm(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rms_norm_inplace(ctx, a, eps)
    @ccall libllama.ggml_rms_norm_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_group_norm(ctx, a, n_groups, eps)
    @ccall libllama.ggml_group_norm(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, n_groups::Cint, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_group_norm_inplace(ctx, a, n_groups, eps)
    @ccall libllama.ggml_group_norm_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, n_groups::Cint, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_l2_norm(ctx, a, eps)
    @ccall libllama.ggml_l2_norm(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_l2_norm_inplace(ctx, a, eps)
    @ccall libllama.ggml_l2_norm_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rms_norm_back(ctx, a, b, eps)
    @ccall libllama.ggml_rms_norm_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, eps::Cfloat)::Ptr{ggml_tensor}
end

function ggml_prec_set_acc(a, prec)
    @ccall libllama.ggml_prec_set_acc(a::Ptr{ggml_tensor}, prec::ggml_prec)::Bool
end

function ggml_prec_set_src(a, prec, idx)
    @ccall libllama.ggml_prec_set_src(a::Ptr{ggml_tensor}, prec::ggml_prec, idx::Cint)::Bool
end

function ggml_prec_get_acc(a)
    @ccall libllama.ggml_prec_get_acc(a::Ptr{ggml_tensor})::ggml_prec
end

function ggml_prec_get_src(a, idx)
    @ccall libllama.ggml_prec_get_src(a::Ptr{ggml_tensor}, idx::Cint)::ggml_prec
end

function ggml_mul_mat(ctx, a, b)
    @ccall libllama.ggml_mul_mat(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_mul_mat_ext(ctx, a, b, scale_a, scale_b)
    @ccall libllama.ggml_mul_mat_ext(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, scale_a::Ptr{ggml_tensor}, scale_b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_mul_mat_set_hint(a, hint)
    @ccall libllama.ggml_mul_mat_set_hint(a::Ptr{ggml_tensor}, hint::ggml_op_hint)::Cvoid
end

function ggml_mul_mat_id(ctx, as, b, ids)
    @ccall libllama.ggml_mul_mat_id(ctx::Ptr{ggml_context}, as::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, ids::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_mul_mat_id_ext(ctx, as, b, ids, scale_as, scale_b)
    @ccall libllama.ggml_mul_mat_id_ext(ctx::Ptr{ggml_context}, as::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, ids::Ptr{ggml_tensor}, scale_as::Ptr{ggml_tensor}, scale_b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_out_prod(ctx, a, b)
    @ccall libllama.ggml_out_prod(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_scale(ctx, a, s)
    @ccall libllama.ggml_scale(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, s::Cfloat)::Ptr{ggml_tensor}
end

function ggml_scale_inplace(ctx, a, s)
    @ccall libllama.ggml_scale_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, s::Cfloat)::Ptr{ggml_tensor}
end

function ggml_scale_bias(ctx, a, s, b)
    @ccall libllama.ggml_scale_bias(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, s::Cfloat, b::Cfloat)::Ptr{ggml_tensor}
end

function ggml_scale_bias_inplace(ctx, a, s, b)
    @ccall libllama.ggml_scale_bias_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, s::Cfloat, b::Cfloat)::Ptr{ggml_tensor}
end

function ggml_set(ctx, a, b, nb1, nb2, nb3, offset)
    @ccall libllama.ggml_set(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, nb1::size_t, nb2::size_t, nb3::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_set_inplace(ctx, a, b, nb1, nb2, nb3, offset)
    @ccall libllama.ggml_set_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, nb1::size_t, nb2::size_t, nb3::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_set_1d(ctx, a, b, offset)
    @ccall libllama.ggml_set_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_set_1d_inplace(ctx, a, b, offset)
    @ccall libllama.ggml_set_1d_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_set_2d(ctx, a, b, nb1, offset)
    @ccall libllama.ggml_set_2d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, nb1::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_set_2d_inplace(ctx, a, b, nb1, offset)
    @ccall libllama.ggml_set_2d_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, nb1::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_cpy(ctx, a, b)
    @ccall libllama.ggml_cpy(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_cast(ctx, a, type)
    @ccall libllama.ggml_cast(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, type::ggml_type)::Ptr{ggml_tensor}
end

function ggml_cont(ctx, a)
    @ccall libllama.ggml_cont(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_cont_1d(ctx, a, ne0)
    @ccall libllama.ggml_cont_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t)::Ptr{ggml_tensor}
end

function ggml_cont_2d(ctx, a, ne0, ne1)
    @ccall libllama.ggml_cont_2d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t)::Ptr{ggml_tensor}
end

function ggml_cont_3d(ctx, a, ne0, ne1, ne2)
    @ccall libllama.ggml_cont_3d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t)::Ptr{ggml_tensor}
end

function ggml_cont_4d(ctx, a, ne0, ne1, ne2, ne3)
    @ccall libllama.ggml_cont_4d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t)::Ptr{ggml_tensor}
end

function ggml_reshape(ctx, a, b)
    @ccall libllama.ggml_reshape(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_reshape_1d(ctx, a, ne0)
    @ccall libllama.ggml_reshape_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t)::Ptr{ggml_tensor}
end

function ggml_reshape_2d(ctx, a, ne0, ne1)
    @ccall libllama.ggml_reshape_2d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t)::Ptr{ggml_tensor}
end

function ggml_reshape_3d(ctx, a, ne0, ne1, ne2)
    @ccall libllama.ggml_reshape_3d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t)::Ptr{ggml_tensor}
end

function ggml_reshape_4d(ctx, a, ne0, ne1, ne2, ne3)
    @ccall libllama.ggml_reshape_4d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t)::Ptr{ggml_tensor}
end

function ggml_view_1d(ctx, a, ne0, offset)
    @ccall libllama.ggml_view_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_view_2d(ctx, a, ne0, ne1, nb1, offset)
    @ccall libllama.ggml_view_2d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, nb1::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_view_3d(ctx, a, ne0, ne1, ne2, nb1, nb2, offset)
    @ccall libllama.ggml_view_3d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t, nb1::size_t, nb2::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_view_4d(ctx, a, ne0, ne1, ne2, ne3, nb1, nb2, nb3, offset)
    @ccall libllama.ggml_view_4d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t, nb1::size_t, nb2::size_t, nb3::size_t, offset::size_t)::Ptr{ggml_tensor}
end

function ggml_permute(ctx, a, axis0, axis1, axis2, axis3)
    @ccall libllama.ggml_permute(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, axis0::Cint, axis1::Cint, axis2::Cint, axis3::Cint)::Ptr{ggml_tensor}
end

function ggml_transpose(ctx, a)
    @ccall libllama.ggml_transpose(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_get_rows(ctx, a, b)
    @ccall libllama.ggml_get_rows(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_get_rows_back(ctx, a, b, c)
    @ccall libllama.ggml_get_rows_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_set_rows(ctx, a, b, c)
    @ccall libllama.ggml_set_rows(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_diag(ctx, a)
    @ccall libllama.ggml_diag(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_clamp(ctx, a, min, max)
    @ccall libllama.ggml_clamp(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, min::Cfloat, max::Cfloat)::Ptr{ggml_tensor}
end

function ggml_clamp_inplace(ctx, a, min, max)
    @ccall libllama.ggml_clamp_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, min::Cfloat, max::Cfloat)::Ptr{ggml_tensor}
end

function ggml_soft_max(ctx, a)
    @ccall libllama.ggml_soft_max(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_soft_max_inplace(ctx, a)
    @ccall libllama.ggml_soft_max_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_soft_max_ext(ctx, a, mask, scale, max_bias)
    @ccall libllama.ggml_soft_max_ext(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, mask::Ptr{ggml_tensor}, scale::Cfloat, max_bias::Cfloat)::Ptr{ggml_tensor}
end

function ggml_soft_max_ext_inplace(ctx, a, mask, scale, max_bias)
    @ccall libllama.ggml_soft_max_ext_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, mask::Ptr{ggml_tensor}, scale::Cfloat, max_bias::Cfloat)::Ptr{ggml_tensor}
end

function ggml_soft_max_add_sinks(a, sinks)
    @ccall libllama.ggml_soft_max_add_sinks(a::Ptr{ggml_tensor}, sinks::Ptr{ggml_tensor})::Cvoid
end

function ggml_soft_max_ext_back(ctx, a, b, scale, max_bias)
    @ccall libllama.ggml_soft_max_ext_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, scale::Cfloat, max_bias::Cfloat)::Ptr{ggml_tensor}
end

function ggml_soft_max_ext_back_inplace(ctx, a, b, scale, max_bias)
    @ccall libllama.ggml_soft_max_ext_back_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, scale::Cfloat, max_bias::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope(ctx, a, b, n_dims, mode)
    @ccall libllama.ggml_rope(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, n_dims::Cint, mode::Cint)::Ptr{ggml_tensor}
end

function ggml_rope_inplace(ctx, a, b, n_dims, mode)
    @ccall libllama.ggml_rope_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, n_dims::Cint, mode::Cint)::Ptr{ggml_tensor}
end

function ggml_rope_ext(ctx, a, b, c, n_dims, mode, n_ctx_orig, freq_base, freq_scale, ext_factor, attn_factor, beta_fast, beta_slow)
    @ccall libllama.ggml_rope_ext(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, n_dims::Cint, mode::Cint, n_ctx_orig::Cint, freq_base::Cfloat, freq_scale::Cfloat, ext_factor::Cfloat, attn_factor::Cfloat, beta_fast::Cfloat, beta_slow::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope_multi(ctx, a, b, c, n_dims, sections, mode, n_ctx_orig, freq_base, freq_scale, ext_factor, attn_factor, beta_fast, beta_slow)
    @ccall libllama.ggml_rope_multi(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, n_dims::Cint, sections::Ptr{Cint}, mode::Cint, n_ctx_orig::Cint, freq_base::Cfloat, freq_scale::Cfloat, ext_factor::Cfloat, attn_factor::Cfloat, beta_fast::Cfloat, beta_slow::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope_ext_inplace(ctx, a, b, c, n_dims, mode, n_ctx_orig, freq_base, freq_scale, ext_factor, attn_factor, beta_fast, beta_slow)
    @ccall libllama.ggml_rope_ext_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, n_dims::Cint, mode::Cint, n_ctx_orig::Cint, freq_base::Cfloat, freq_scale::Cfloat, ext_factor::Cfloat, attn_factor::Cfloat, beta_fast::Cfloat, beta_slow::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope_multi_inplace(ctx, a, b, c, n_dims, sections, mode, n_ctx_orig, freq_base, freq_scale, ext_factor, attn_factor, beta_fast, beta_slow)
    @ccall libllama.ggml_rope_multi_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, n_dims::Cint, sections::Ptr{Cint}, mode::Cint, n_ctx_orig::Cint, freq_base::Cfloat, freq_scale::Cfloat, ext_factor::Cfloat, attn_factor::Cfloat, beta_fast::Cfloat, beta_slow::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope_ext_back(ctx, a, b, c, n_dims, mode, n_ctx_orig, freq_base, freq_scale, ext_factor, attn_factor, beta_fast, beta_slow)
    @ccall libllama.ggml_rope_ext_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, n_dims::Cint, mode::Cint, n_ctx_orig::Cint, freq_base::Cfloat, freq_scale::Cfloat, ext_factor::Cfloat, attn_factor::Cfloat, beta_fast::Cfloat, beta_slow::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope_multi_back(ctx, a, b, c, n_dims, sections, mode, n_ctx_orig, freq_base, freq_scale, ext_factor, attn_factor, beta_fast, beta_slow)
    @ccall libllama.ggml_rope_multi_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, n_dims::Cint, sections::Ptr{Cint}, mode::Cint, n_ctx_orig::Cint, freq_base::Cfloat, freq_scale::Cfloat, ext_factor::Cfloat, attn_factor::Cfloat, beta_fast::Cfloat, beta_slow::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rope_set_offset(a, n_offs)
    @ccall libllama.ggml_rope_set_offset(a::Ptr{ggml_tensor}, n_offs::Cint)::Ptr{ggml_tensor}
end

function ggml_rope_set_truncate(a, truncate)
    @ccall libllama.ggml_rope_set_truncate(a::Ptr{ggml_tensor}, truncate::Bool)::Ptr{ggml_tensor}
end

function ggml_im2col(ctx, a, b, s0, s1, p0, p1, d0, d1, is_2D, dst_type)
    @ccall libllama.ggml_im2col(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, s1::Cint, p0::Cint, p1::Cint, d0::Cint, d1::Cint, is_2D::Bool, dst_type::ggml_type)::Ptr{ggml_tensor}
end

function ggml_im2col_back(ctx, a, b, ne, s0, s1, p0, p1, d0, d1, is_2D)
    @ccall libllama.ggml_im2col_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, ne::Ptr{int64_t}, s0::Cint, s1::Cint, p0::Cint, p1::Cint, d0::Cint, d1::Cint, is_2D::Bool)::Ptr{ggml_tensor}
end

function ggml_col2im_1d(ctx, a, s0, oc, p0)
    @ccall libllama.ggml_col2im_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, s0::Cint, oc::Cint, p0::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_1d(ctx, a, b, s0, p0, d0)
    @ccall libllama.ggml_conv_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, p0::Cint, d0::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_1d_ph(ctx, a, b, s, d)
    @ccall libllama.ggml_conv_1d_ph(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s::Cint, d::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_1d_dw(ctx, a, b, s0, p0, d0)
    @ccall libllama.ggml_conv_1d_dw(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, p0::Cint, d0::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_1d_dw_ph(ctx, a, b, s0, d0)
    @ccall libllama.ggml_conv_1d_dw_ph(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, d0::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_transpose_1d(ctx, a, b, s0, p0, d0)
    @ccall libllama.ggml_conv_transpose_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, p0::Cint, d0::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_2d(ctx, a, b, s0, s1, p0, p1, d0, d1)
    @ccall libllama.ggml_conv_2d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, s1::Cint, p0::Cint, p1::Cint, d0::Cint, d1::Cint)::Ptr{ggml_tensor}
end

function ggml_im2col_3d(ctx, a, b, IC, s0, s1, s2, p0, p1, p2, d0, d1, d2, dst_type)
    @ccall libllama.ggml_im2col_3d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, IC::int64_t, s0::Cint, s1::Cint, s2::Cint, p0::Cint, p1::Cint, p2::Cint, d0::Cint, d1::Cint, d2::Cint, dst_type::ggml_type)::Ptr{ggml_tensor}
end

function ggml_conv_3d(ctx, a, b, IC, s0, s1, s2, p0, p1, p2, d0, d1, d2)
    @ccall libllama.ggml_conv_3d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, IC::int64_t, s0::Cint, s1::Cint, s2::Cint, p0::Cint, p1::Cint, p2::Cint, d0::Cint, d1::Cint, d2::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_2d_sk_p0(ctx, a, b)
    @ccall libllama.ggml_conv_2d_sk_p0(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_conv_2d_s1_ph(ctx, a, b)
    @ccall libllama.ggml_conv_2d_s1_ph(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_conv_2d_dw(ctx, a, b, s0, s1, p0, p1, d0, d1)
    @ccall libllama.ggml_conv_2d_dw(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, s1::Cint, p0::Cint, p1::Cint, d0::Cint, d1::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_2d_dw_direct(ctx, a, b, stride0, stride1, pad0, pad1, dilation0, dilation1)
    @ccall libllama.ggml_conv_2d_dw_direct(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, stride0::Cint, stride1::Cint, pad0::Cint, pad1::Cint, dilation0::Cint, dilation1::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_transpose_2d_p0(ctx, a, b, stride)
    @ccall libllama.ggml_conv_transpose_2d_p0(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, stride::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_2d_direct(ctx, a, b, s0, s1, p0, p1, d0, d1)
    @ccall libllama.ggml_conv_2d_direct(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, s1::Cint, p0::Cint, p1::Cint, d0::Cint, d1::Cint)::Ptr{ggml_tensor}
end

function ggml_conv_3d_direct(ctx, a, b, s0, s1, s2, p0, p1, p2, d0, d1, d2, n_channels, n_batch, n_channels_out)
    @ccall libllama.ggml_conv_3d_direct(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, s0::Cint, s1::Cint, s2::Cint, p0::Cint, p1::Cint, p2::Cint, d0::Cint, d1::Cint, d2::Cint, n_channels::Cint, n_batch::Cint, n_channels_out::Cint)::Ptr{ggml_tensor}
end

@cenum ggml_op_pool::UInt32 begin
    GGML_OP_POOL_MAX = 0
    GGML_OP_POOL_AVG = 1
    GGML_OP_POOL_COUNT = 2
end

function ggml_pool_1d(ctx, a, op, k0, s0, p0)
    @ccall libllama.ggml_pool_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, op::ggml_op_pool, k0::Cint, s0::Cint, p0::Cint)::Ptr{ggml_tensor}
end

function ggml_pool_2d(ctx, a, op, k0, k1, s0, s1, p0, p1)
    @ccall libllama.ggml_pool_2d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, op::ggml_op_pool, k0::Cint, k1::Cint, s0::Cint, s1::Cint, p0::Cfloat, p1::Cfloat)::Ptr{ggml_tensor}
end

function ggml_pool_2d_back(ctx, a, af, op, k0, k1, s0, s1, p0, p1)
    @ccall libllama.ggml_pool_2d_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, af::Ptr{ggml_tensor}, op::ggml_op_pool, k0::Cint, k1::Cint, s0::Cint, s1::Cint, p0::Cfloat, p1::Cfloat)::Ptr{ggml_tensor}
end

@cenum ggml_scale_mode::UInt32 begin
    GGML_SCALE_MODE_NEAREST = 0
    GGML_SCALE_MODE_BILINEAR = 1
    GGML_SCALE_MODE_BICUBIC = 2
    GGML_SCALE_MODE_COUNT = 3
end

@cenum ggml_scale_flag::UInt32 begin
    GGML_SCALE_FLAG_ALIGN_CORNERS = 256
    GGML_SCALE_FLAG_ANTIALIAS = 512
end

function ggml_upscale(ctx, a, scale_factor, mode)
    @ccall libllama.ggml_upscale(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, scale_factor::Cint, mode::ggml_scale_mode)::Ptr{ggml_tensor}
end

function ggml_interpolate(ctx, a, ne0, ne1, ne2, ne3, mode)
    @ccall libllama.ggml_interpolate(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t, mode::uint32_t)::Ptr{ggml_tensor}
end

function ggml_pad(ctx, a, p0, p1, p2, p3)
    @ccall libllama.ggml_pad(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, p0::Cint, p1::Cint, p2::Cint, p3::Cint)::Ptr{ggml_tensor}
end

function ggml_pad_circular(ctx, a, p0, p1, p2, p3)
    @ccall libllama.ggml_pad_circular(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, p0::Cint, p1::Cint, p2::Cint, p3::Cint)::Ptr{ggml_tensor}
end

function ggml_pad_ext(ctx, a, lp0, rp0, lp1, rp1, lp2, rp2, lp3, rp3)
    @ccall libllama.ggml_pad_ext(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, lp0::Cint, rp0::Cint, lp1::Cint, rp1::Cint, lp2::Cint, rp2::Cint, lp3::Cint, rp3::Cint)::Ptr{ggml_tensor}
end

function ggml_pad_ext_circular(ctx, a, lp0, rp0, lp1, rp1, lp2, rp2, lp3, rp3)
    @ccall libllama.ggml_pad_ext_circular(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, lp0::Cint, rp0::Cint, lp1::Cint, rp1::Cint, lp2::Cint, rp2::Cint, lp3::Cint, rp3::Cint)::Ptr{ggml_tensor}
end

function ggml_pad_reflect_1d(ctx, a, p0, p1)
    @ccall libllama.ggml_pad_reflect_1d(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, p0::Cint, p1::Cint)::Ptr{ggml_tensor}
end

function ggml_roll(ctx, a, shift0, shift1, shift2, shift3)
    @ccall libllama.ggml_roll(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, shift0::Cint, shift1::Cint, shift2::Cint, shift3::Cint)::Ptr{ggml_tensor}
end

function ggml_tri(ctx, a, type)
    @ccall libllama.ggml_tri(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, type::ggml_tri_type)::Ptr{ggml_tensor}
end

function ggml_fill(ctx, a, c)
    @ccall libllama.ggml_fill(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, c::Cfloat)::Ptr{ggml_tensor}
end

function ggml_fill_inplace(ctx, a, c)
    @ccall libllama.ggml_fill_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, c::Cfloat)::Ptr{ggml_tensor}
end

function ggml_timestep_embedding(ctx, timesteps, dim, max_period)
    @ccall libllama.ggml_timestep_embedding(ctx::Ptr{ggml_context}, timesteps::Ptr{ggml_tensor}, dim::Cint, max_period::Cint)::Ptr{ggml_tensor}
end

@cenum ggml_sort_order::UInt32 begin
    GGML_SORT_ORDER_ASC = 0
    GGML_SORT_ORDER_DESC = 1
end

function ggml_argsort(ctx, a, order)
    @ccall libllama.ggml_argsort(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, order::ggml_sort_order)::Ptr{ggml_tensor}
end

function ggml_argsort_top_k(ctx, a, k)
    @ccall libllama.ggml_argsort_top_k(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, k::Cint)::Ptr{ggml_tensor}
end

function ggml_top_k(ctx, a, k)
    @ccall libllama.ggml_top_k(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, k::Cint)::Ptr{ggml_tensor}
end

function ggml_arange(ctx, start, stop, step)
    @ccall libllama.ggml_arange(ctx::Ptr{ggml_context}, start::Cfloat, stop::Cfloat, step::Cfloat)::Ptr{ggml_tensor}
end

function ggml_flash_attn_ext(ctx, q, k, v, mask, scale, max_bias, logit_softcap)
    @ccall libllama.ggml_flash_attn_ext(ctx::Ptr{ggml_context}, q::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, mask::Ptr{ggml_tensor}, scale::Cfloat, max_bias::Cfloat, logit_softcap::Cfloat)::Ptr{ggml_tensor}
end

function ggml_flash_attn_ext_rows(ctx, q, k, v, mask, kv_rows, scale, max_bias, logit_softcap)
    @ccall libllama.ggml_flash_attn_ext_rows(ctx::Ptr{ggml_context}, q::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, mask::Ptr{ggml_tensor}, kv_rows::Ptr{ggml_tensor}, scale::Cfloat, max_bias::Cfloat, logit_softcap::Cfloat)::Ptr{ggml_tensor}
end

function ggml_flash_attn_ext_get_prec(a)
    @ccall libllama.ggml_flash_attn_ext_get_prec(a::Ptr{ggml_tensor})::ggml_prec
end

function ggml_flash_attn_ext_set_n_kv_max(a, n_kv_max)
    @ccall libllama.ggml_flash_attn_ext_set_n_kv_max(a::Ptr{ggml_tensor}, n_kv_max::int32_t)::Cvoid
end

function ggml_flash_attn_ext_set_sinks(a, sinks)
    @ccall libllama.ggml_flash_attn_ext_set_sinks(a::Ptr{ggml_tensor}, sinks::Ptr{ggml_tensor})::Cvoid
end

function ggml_flash_attn_ext_add_sinks(a, sinks)
    @ccall libllama.ggml_flash_attn_ext_add_sinks(a::Ptr{ggml_tensor}, sinks::Ptr{ggml_tensor})::Cvoid
end

function ggml_flash_attn_ext_set_bias(a, bias, bias_idxs)
    @ccall libllama.ggml_flash_attn_ext_set_bias(a::Ptr{ggml_tensor}, bias::Ptr{ggml_tensor}, bias_idxs::Ptr{ggml_tensor})::Cvoid
end

function ggml_flash_attn_ext_has_indexed_bias(a)
    @ccall libllama.ggml_flash_attn_ext_has_indexed_bias(a::Ptr{ggml_tensor})::Bool
end

function ggml_flash_attn_ext_add_indexed_bias(a, bias, bias_idxs)
    @ccall libllama.ggml_flash_attn_ext_add_indexed_bias(a::Ptr{ggml_tensor}, bias::Ptr{ggml_tensor}, bias_idxs::Ptr{ggml_tensor})::Cvoid
end

function ggml_flash_attn_back(ctx, q, k, v, d, masked)
    @ccall libllama.ggml_flash_attn_back(ctx::Ptr{ggml_context}, q::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, d::Ptr{ggml_tensor}, masked::Bool)::Ptr{ggml_tensor}
end

function ggml_ssm_conv(ctx, sx, c)
    @ccall libllama.ggml_ssm_conv(ctx::Ptr{ggml_context}, sx::Ptr{ggml_tensor}, c::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_ssm_scan(ctx, s, x, dt, A, B, C, ids, K)
    @ccall libllama.ggml_ssm_scan(ctx::Ptr{ggml_context}, s::Ptr{ggml_tensor}, x::Ptr{ggml_tensor}, dt::Ptr{ggml_tensor}, A::Ptr{ggml_tensor}, B::Ptr{ggml_tensor}, C::Ptr{ggml_tensor}, ids::Ptr{ggml_tensor}, K::int64_t)::Ptr{ggml_tensor}
end

function ggml_win_part(ctx, a, w)
    @ccall libllama.ggml_win_part(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, w::Cint)::Ptr{ggml_tensor}
end

function ggml_win_unpart(ctx, a, w0, h0, w)
    @ccall libllama.ggml_win_unpart(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, w0::Cint, h0::Cint, w::Cint)::Ptr{ggml_tensor}
end

function ggml_unary(ctx, a, op)
    @ccall libllama.ggml_unary(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, op::ggml_unary_op)::Ptr{ggml_tensor}
end

function ggml_unary_inplace(ctx, a, op)
    @ccall libllama.ggml_unary_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, op::ggml_unary_op)::Ptr{ggml_tensor}
end

function ggml_get_rel_pos(ctx, a, qh, kh)
    @ccall libllama.ggml_get_rel_pos(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, qh::Cint, kh::Cint)::Ptr{ggml_tensor}
end

function ggml_add_rel_pos(ctx, a, pw, ph)
    @ccall libllama.ggml_add_rel_pos(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, pw::Ptr{ggml_tensor}, ph::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_add_rel_pos_inplace(ctx, a, pw, ph)
    @ccall libllama.ggml_add_rel_pos_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, pw::Ptr{ggml_tensor}, ph::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_rwkv_wkv6(ctx, k, v, r, tf, td, state)
    @ccall libllama.ggml_rwkv_wkv6(ctx::Ptr{ggml_context}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, r::Ptr{ggml_tensor}, tf::Ptr{ggml_tensor}, td::Ptr{ggml_tensor}, state::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_gated_linear_attn(ctx, k, v, q, g, state, scale)
    @ccall libllama.ggml_gated_linear_attn(ctx::Ptr{ggml_context}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, q::Ptr{ggml_tensor}, g::Ptr{ggml_tensor}, state::Ptr{ggml_tensor}, scale::Cfloat)::Ptr{ggml_tensor}
end

function ggml_rwkv_wkv7(ctx, r, w, k, v, a, b, state)
    @ccall libllama.ggml_rwkv_wkv7(ctx::Ptr{ggml_context}, r::Ptr{ggml_tensor}, w::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, state::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_solve_tri(ctx, a, b, left, lower, uni)
    @ccall libllama.ggml_solve_tri(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, left::Bool, lower::Bool, uni::Bool)::Ptr{ggml_tensor}
end

function ggml_gated_delta_net_ext(ctx, q, k, v, g, beta, state, pend_k, pend_v, pend_gb, n_rep, keep)
    @ccall libllama.ggml_gated_delta_net_ext(ctx::Ptr{ggml_context}, q::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, g::Ptr{ggml_tensor}, beta::Ptr{ggml_tensor}, state::Ptr{ggml_tensor}, pend_k::Ptr{ggml_tensor}, pend_v::Ptr{ggml_tensor}, pend_gb::Ptr{ggml_tensor}, n_rep::Ptr{ggml_tensor}, keep::Bool)::Ptr{ggml_tensor}
end

function ggml_gated_delta_net(ctx, q, k, v, g, beta, state, K)
    @ccall libllama.ggml_gated_delta_net(ctx::Ptr{ggml_context}, q::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, g::Ptr{ggml_tensor}, beta::Ptr{ggml_tensor}, state::Ptr{ggml_tensor}, K::int64_t)::Ptr{ggml_tensor}
end

function ggml_lightning_indexer(ctx, q, k, weights, mask)
    @ccall libllama.ggml_lightning_indexer(ctx::Ptr{ggml_context}, q::Ptr{ggml_tensor}, k::Ptr{ggml_tensor}, weights::Ptr{ggml_tensor}, mask::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_dsv4_hc_comb(ctx, mixes, scale, base, eps, n_iter)
    @ccall libllama.ggml_dsv4_hc_comb(ctx::Ptr{ggml_context}, mixes::Ptr{ggml_tensor}, scale::Ptr{ggml_tensor}, base::Ptr{ggml_tensor}, eps::Cfloat, n_iter::int32_t)::Ptr{ggml_tensor}
end

function ggml_dsv4_hc_pre(ctx, x, weights)
    @ccall libllama.ggml_dsv4_hc_pre(ctx::Ptr{ggml_context}, x::Ptr{ggml_tensor}, weights::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_dsv4_hc_pre_gated(ctx, x, gate, scale)
    @ccall libllama.ggml_dsv4_hc_pre_gated(ctx::Ptr{ggml_context}, x::Ptr{ggml_tensor}, gate::Ptr{ggml_tensor}, scale::Cfloat)::Ptr{ggml_tensor}
end

function ggml_dsv4_hc_post(ctx, x, residual, post, comb)
    @ccall libllama.ggml_dsv4_hc_post(ctx::Ptr{ggml_context}, x::Ptr{ggml_tensor}, residual::Ptr{ggml_tensor}, post::Ptr{ggml_tensor}, comb::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_top_k_mask(ctx, mask, top_k, score, blocks, extra)
    @ccall libllama.ggml_top_k_mask(ctx::Ptr{ggml_context}, mask::Ptr{ggml_tensor}, top_k::Ptr{ggml_tensor}, score::Ptr{ggml_tensor}, blocks::Ptr{ggml_tensor}, extra::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

# typedef void ( * ggml_custom1_op_t ) ( struct ggml_tensor * dst , const struct ggml_tensor * a , int ith , int nth , void * userdata )
const ggml_custom1_op_t = Ptr{Cvoid}

# typedef void ( * ggml_custom2_op_t ) ( struct ggml_tensor * dst , const struct ggml_tensor * a , const struct ggml_tensor * b , int ith , int nth , void * userdata )
const ggml_custom2_op_t = Ptr{Cvoid}

# typedef void ( * ggml_custom3_op_t ) ( struct ggml_tensor * dst , const struct ggml_tensor * a , const struct ggml_tensor * b , const struct ggml_tensor * c , int ith , int nth , void * userdata )
const ggml_custom3_op_t = Ptr{Cvoid}

function ggml_map_custom1(ctx, a, fun, n_tasks, userdata)
    @ccall libllama.ggml_map_custom1(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, fun::ggml_custom1_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_map_custom1_inplace(ctx, a, fun, n_tasks, userdata)
    @ccall libllama.ggml_map_custom1_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, fun::ggml_custom1_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_map_custom2(ctx, a, b, fun, n_tasks, userdata)
    @ccall libllama.ggml_map_custom2(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, fun::ggml_custom2_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_map_custom2_inplace(ctx, a, b, fun, n_tasks, userdata)
    @ccall libllama.ggml_map_custom2_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, fun::ggml_custom2_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_map_custom3(ctx, a, b, c, fun, n_tasks, userdata)
    @ccall libllama.ggml_map_custom3(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, fun::ggml_custom3_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_map_custom3_inplace(ctx, a, b, c, fun, n_tasks, userdata)
    @ccall libllama.ggml_map_custom3_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor}, fun::ggml_custom3_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

# typedef void ( * ggml_custom_op_t ) ( struct ggml_tensor * dst , int ith , int nth , void * userdata )
const ggml_custom_op_t = Ptr{Cvoid}

function ggml_custom_4d(ctx, type, ne0, ne1, ne2, ne3, args, n_args, fun, n_tasks, userdata)
    @ccall libllama.ggml_custom_4d(ctx::Ptr{ggml_context}, type::ggml_type, ne0::int64_t, ne1::int64_t, ne2::int64_t, ne3::int64_t, args::Ptr{Ptr{ggml_tensor}}, n_args::Cint, fun::ggml_custom_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_custom_inplace(ctx, a, args, n_args, fun, n_tasks, userdata)
    @ccall libllama.ggml_custom_inplace(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, args::Ptr{Ptr{ggml_tensor}}, n_args::Cint, fun::ggml_custom_op_t, n_tasks::Cint, userdata::Ptr{Cvoid})::Ptr{ggml_tensor}
end

function ggml_sleep(ctx, a, us)
    @ccall libllama.ggml_sleep(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, us::int32_t)::Ptr{ggml_tensor}
end

function ggml_cross_entropy_loss(ctx, a, b)
    @ccall libllama.ggml_cross_entropy_loss(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_cross_entropy_loss_back(ctx, a, b, c)
    @ccall libllama.ggml_cross_entropy_loss_back(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, b::Ptr{ggml_tensor}, c::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_opt_step_adamw(ctx, a, grad, m, v, adamw_params)
    @ccall libllama.ggml_opt_step_adamw(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, grad::Ptr{ggml_tensor}, m::Ptr{ggml_tensor}, v::Ptr{ggml_tensor}, adamw_params::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_opt_step_sgd(ctx, a, grad, sgd_params)
    @ccall libllama.ggml_opt_step_sgd(ctx::Ptr{ggml_context}, a::Ptr{ggml_tensor}, grad::Ptr{ggml_tensor}, sgd_params::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_build_forward_select(cgraph, tensors, n_tensors, idx)
    @ccall libllama.ggml_build_forward_select(cgraph::Ptr{ggml_cgraph}, tensors::Ptr{Ptr{ggml_tensor}}, n_tensors::Cint, idx::Cint)::Ptr{ggml_tensor}
end

function ggml_build_forward_expand(cgraph, tensor)
    @ccall libllama.ggml_build_forward_expand(cgraph::Ptr{ggml_cgraph}, tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_build_forward_order(cgraph, tensor)
    @ccall libllama.ggml_build_forward_order(cgraph::Ptr{ggml_cgraph}, tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_build_backward_expand(ctx, cgraph, grad_accs)
    @ccall libllama.ggml_build_backward_expand(ctx::Ptr{ggml_context}, cgraph::Ptr{ggml_cgraph}, grad_accs::Ptr{Ptr{ggml_tensor}})::Cvoid
end

function ggml_new_graph(ctx)
    @ccall libllama.ggml_new_graph(ctx::Ptr{ggml_context})::Ptr{ggml_cgraph}
end

function ggml_new_graph_custom(ctx, size, grads)
    @ccall libllama.ggml_new_graph_custom(ctx::Ptr{ggml_context}, size::size_t, grads::Bool)::Ptr{ggml_cgraph}
end

function ggml_graph_dup(ctx, cgraph, force_grads)
    @ccall libllama.ggml_graph_dup(ctx::Ptr{ggml_context}, cgraph::Ptr{ggml_cgraph}, force_grads::Bool)::Ptr{ggml_cgraph}
end

function ggml_graph_cpy(src, dst)
    @ccall libllama.ggml_graph_cpy(src::Ptr{ggml_cgraph}, dst::Ptr{ggml_cgraph})::Cvoid
end

function ggml_graph_reset(cgraph)
    @ccall libllama.ggml_graph_reset(cgraph::Ptr{ggml_cgraph})::Cvoid
end

function ggml_graph_clear(cgraph)
    @ccall libllama.ggml_graph_clear(cgraph::Ptr{ggml_cgraph})::Cvoid
end

function ggml_graph_size(cgraph)
    @ccall libllama.ggml_graph_size(cgraph::Ptr{ggml_cgraph})::Cint
end

function ggml_graph_node(cgraph, i)
    @ccall libllama.ggml_graph_node(cgraph::Ptr{ggml_cgraph}, i::Cint)::Ptr{ggml_tensor}
end

function ggml_graph_nodes(cgraph)
    @ccall libllama.ggml_graph_nodes(cgraph::Ptr{ggml_cgraph})::Ptr{Ptr{ggml_tensor}}
end

function ggml_graph_n_nodes(cgraph)
    @ccall libllama.ggml_graph_n_nodes(cgraph::Ptr{ggml_cgraph})::Cint
end

function ggml_graph_add_node(cgraph, tensor)
    @ccall libllama.ggml_graph_add_node(cgraph::Ptr{ggml_cgraph}, tensor::Ptr{ggml_tensor})::Cvoid
end

function ggml_graph_overhead()
    @ccall libllama.ggml_graph_overhead()::size_t
end

function ggml_graph_overhead_custom(size, grads)
    @ccall libllama.ggml_graph_overhead_custom(size::size_t, grads::Bool)::size_t
end

function ggml_graph_get_tensor(cgraph, name)
    @ccall libllama.ggml_graph_get_tensor(cgraph::Ptr{ggml_cgraph}, name::Ptr{Cchar})::Ptr{ggml_tensor}
end

function ggml_graph_get_grad(cgraph, node)
    @ccall libllama.ggml_graph_get_grad(cgraph::Ptr{ggml_cgraph}, node::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_graph_get_grad_acc(cgraph, node)
    @ccall libllama.ggml_graph_get_grad_acc(cgraph::Ptr{ggml_cgraph}, node::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_graph_print(cgraph)
    @ccall libllama.ggml_graph_print(cgraph::Ptr{ggml_cgraph})::Cvoid
end

function ggml_graph_dump_dot(gb, cgraph, filename)
    @ccall libllama.ggml_graph_dump_dot(gb::Ptr{ggml_cgraph}, cgraph::Ptr{ggml_cgraph}, filename::Ptr{Cchar})::Cvoid
end

# typedef void ( * ggml_log_callback ) ( enum ggml_log_level level , const char * text , void * user_data )
const ggml_log_callback = Ptr{Cvoid}

function ggml_log_get(log_callback, user_data)
    @ccall libllama.ggml_log_get(log_callback::Ptr{ggml_log_callback}, user_data::Ptr{Ptr{Cvoid}})::Cvoid
end

function ggml_log_set(log_callback, user_data)
    @ccall libllama.ggml_log_set(log_callback::ggml_log_callback, user_data::Ptr{Cvoid})::Cvoid
end

function ggml_set_zero(tensor)
    @ccall libllama.ggml_set_zero(tensor::Ptr{ggml_tensor})::Ptr{ggml_tensor}
end

function ggml_quantize_init(type)
    @ccall libllama.ggml_quantize_init(type::ggml_type)::Cvoid
end

function ggml_quantize_free()
    @ccall libllama.ggml_quantize_free()::Cvoid
end

function ggml_quantize_requires_imatrix(type)
    @ccall libllama.ggml_quantize_requires_imatrix(type::ggml_type)::Bool
end

function ggml_quantize_chunk(type, src, dst, start, nrows, n_per_row, imatrix)
    @ccall libllama.ggml_quantize_chunk(type::ggml_type, src::Ptr{Cfloat}, dst::Ptr{Cvoid}, start::int64_t, nrows::int64_t, n_per_row::int64_t, imatrix::Ptr{Cfloat})::size_t
end

# typedef void ( * ggml_to_float_t ) ( const void * GGML_RESTRICT x , float * GGML_RESTRICT y , int64_t k )
const ggml_to_float_t = Ptr{Cvoid}

mutable struct ggml_type_traits
    type_name::Ptr{Cchar}
    blck_size::int64_t
    blck_size_interleave::int64_t
    type_size::size_t
    is_quantized::Bool
    to_float::ggml_to_float_t
    from_float_ref::ggml_from_float_t
    ggml_type_traits() = new()
end

function ggml_get_type_traits(type)
    @ccall libllama.ggml_get_type_traits(type::ggml_type)::Ptr{ggml_type_traits}
end

function ggml_threadpool_params_default(n_threads)
    @ccall libllama.ggml_threadpool_params_default(n_threads::Cint)::ggml_threadpool_params
end

function ggml_threadpool_params_init(p, n_threads)
    @ccall libllama.ggml_threadpool_params_init(p::Ptr{ggml_threadpool_params}, n_threads::Cint)::Cvoid
end

function ggml_threadpool_params_match(p0, p1)
    @ccall libllama.ggml_threadpool_params_match(p0::Ptr{ggml_threadpool_params}, p1::Ptr{ggml_threadpool_params})::Bool
end

@cenum gguf_type::UInt32 begin
    GGUF_TYPE_UINT8 = 0
    GGUF_TYPE_INT8 = 1
    GGUF_TYPE_UINT16 = 2
    GGUF_TYPE_INT16 = 3
    GGUF_TYPE_UINT32 = 4
    GGUF_TYPE_INT32 = 5
    GGUF_TYPE_FLOAT32 = 6
    GGUF_TYPE_BOOL = 7
    GGUF_TYPE_STRING = 8
    GGUF_TYPE_ARRAY = 9
    GGUF_TYPE_UINT64 = 10
    GGUF_TYPE_INT64 = 11
    GGUF_TYPE_FLOAT64 = 12
    GGUF_TYPE_COUNT = 13
end

mutable struct gguf_context end

mutable struct gguf_init_params
    no_alloc::Bool
    ctx::Ptr{Ptr{ggml_context}}
    gguf_init_params() = new()
end

# typedef size_t ( * gguf_reader_callback_t ) ( void * userdata , void * output , uint64_t offset , size_t len )
const gguf_reader_callback_t = Ptr{Cvoid}

function gguf_init_empty()
    @ccall libllama.gguf_init_empty()::Ptr{gguf_context}
end

function gguf_init_from_file_ptr(file, params)
    @ccall libllama.gguf_init_from_file_ptr(file::Ptr{FILE}, params::gguf_init_params)::Ptr{gguf_context}
end

function gguf_init_from_file(fname, params)
    @ccall libllama.gguf_init_from_file(fname::Ptr{Cchar}, params::gguf_init_params)::Ptr{gguf_context}
end

function gguf_init_from_buffer(data, size, params)
    @ccall libllama.gguf_init_from_buffer(data::Ptr{Cvoid}, size::size_t, params::gguf_init_params)::Ptr{gguf_context}
end

function gguf_init_from_callback(callback, userdata, max_chunk_read, max_expected_size, params)
    @ccall libllama.gguf_init_from_callback(callback::gguf_reader_callback_t, userdata::Ptr{Cvoid}, max_chunk_read::size_t, max_expected_size::uint64_t, params::gguf_init_params)::Ptr{gguf_context}
end

function gguf_free(ctx)
    @ccall libllama.gguf_free(ctx::Ptr{gguf_context})::Cvoid
end

function gguf_type_name(type)
    @ccall libllama.gguf_type_name(type::gguf_type)::Ptr{Cchar}
end

function gguf_get_version(ctx)
    @ccall libllama.gguf_get_version(ctx::Ptr{gguf_context})::uint32_t
end

function gguf_get_alignment(ctx)
    @ccall libllama.gguf_get_alignment(ctx::Ptr{gguf_context})::size_t
end

function gguf_get_data_offset(ctx)
    @ccall libllama.gguf_get_data_offset(ctx::Ptr{gguf_context})::size_t
end

function gguf_get_n_kv(ctx)
    @ccall libllama.gguf_get_n_kv(ctx::Ptr{gguf_context})::int64_t
end

function gguf_find_key(ctx, key)
    @ccall libllama.gguf_find_key(ctx::Ptr{gguf_context}, key::Ptr{Cchar})::int64_t
end

function gguf_get_key(ctx, key_id)
    @ccall libllama.gguf_get_key(ctx::Ptr{gguf_context}, key_id::int64_t)::Ptr{Cchar}
end

function gguf_get_kv_type(ctx, key_id)
    @ccall libllama.gguf_get_kv_type(ctx::Ptr{gguf_context}, key_id::int64_t)::gguf_type
end

function gguf_get_arr_type(ctx, key_id)
    @ccall libllama.gguf_get_arr_type(ctx::Ptr{gguf_context}, key_id::int64_t)::gguf_type
end

function gguf_get_val_u8(ctx, key_id)
    @ccall libllama.gguf_get_val_u8(ctx::Ptr{gguf_context}, key_id::int64_t)::uint8_t
end

function gguf_get_val_i8(ctx, key_id)
    @ccall libllama.gguf_get_val_i8(ctx::Ptr{gguf_context}, key_id::int64_t)::int8_t
end

function gguf_get_val_u16(ctx, key_id)
    @ccall libllama.gguf_get_val_u16(ctx::Ptr{gguf_context}, key_id::int64_t)::uint16_t
end

function gguf_get_val_i16(ctx, key_id)
    @ccall libllama.gguf_get_val_i16(ctx::Ptr{gguf_context}, key_id::int64_t)::int16_t
end

function gguf_get_val_u32(ctx, key_id)
    @ccall libllama.gguf_get_val_u32(ctx::Ptr{gguf_context}, key_id::int64_t)::uint32_t
end

function gguf_get_val_i32(ctx, key_id)
    @ccall libllama.gguf_get_val_i32(ctx::Ptr{gguf_context}, key_id::int64_t)::int32_t
end

function gguf_get_val_f32(ctx, key_id)
    @ccall libllama.gguf_get_val_f32(ctx::Ptr{gguf_context}, key_id::int64_t)::Cfloat
end

function gguf_get_val_u64(ctx, key_id)
    @ccall libllama.gguf_get_val_u64(ctx::Ptr{gguf_context}, key_id::int64_t)::uint64_t
end

function gguf_get_val_i64(ctx, key_id)
    @ccall libllama.gguf_get_val_i64(ctx::Ptr{gguf_context}, key_id::int64_t)::int64_t
end

function gguf_get_val_f64(ctx, key_id)
    @ccall libllama.gguf_get_val_f64(ctx::Ptr{gguf_context}, key_id::int64_t)::Cdouble
end

function gguf_get_val_bool(ctx, key_id)
    @ccall libllama.gguf_get_val_bool(ctx::Ptr{gguf_context}, key_id::int64_t)::Bool
end

function gguf_get_val_str(ctx, key_id)
    @ccall libllama.gguf_get_val_str(ctx::Ptr{gguf_context}, key_id::int64_t)::Ptr{Cchar}
end

function gguf_get_val_data(ctx, key_id)
    @ccall libllama.gguf_get_val_data(ctx::Ptr{gguf_context}, key_id::int64_t)::Ptr{Cvoid}
end

function gguf_get_arr_n(ctx, key_id)
    @ccall libllama.gguf_get_arr_n(ctx::Ptr{gguf_context}, key_id::int64_t)::size_t
end

function gguf_get_arr_data(ctx, key_id)
    @ccall libllama.gguf_get_arr_data(ctx::Ptr{gguf_context}, key_id::int64_t)::Ptr{Cvoid}
end

function gguf_get_arr_str(ctx, key_id, i)
    @ccall libllama.gguf_get_arr_str(ctx::Ptr{gguf_context}, key_id::int64_t, i::size_t)::Ptr{Cchar}
end

function gguf_get_n_tensors(ctx)
    @ccall libllama.gguf_get_n_tensors(ctx::Ptr{gguf_context})::int64_t
end

function gguf_find_tensor(ctx, name)
    @ccall libllama.gguf_find_tensor(ctx::Ptr{gguf_context}, name::Ptr{Cchar})::int64_t
end

function gguf_get_tensor_offset(ctx, tensor_id)
    @ccall libllama.gguf_get_tensor_offset(ctx::Ptr{gguf_context}, tensor_id::int64_t)::size_t
end

function gguf_get_tensor_name(ctx, tensor_id)
    @ccall libllama.gguf_get_tensor_name(ctx::Ptr{gguf_context}, tensor_id::int64_t)::Ptr{Cchar}
end

function gguf_get_tensor_ne(ctx, tensor_id)
    @ccall libllama.gguf_get_tensor_ne(ctx::Ptr{gguf_context}, tensor_id::int64_t)::Ptr{int64_t}
end

function gguf_get_tensor_type(ctx, tensor_id)
    @ccall libllama.gguf_get_tensor_type(ctx::Ptr{gguf_context}, tensor_id::int64_t)::ggml_type
end

function gguf_get_tensor_size(ctx, tensor_id)
    @ccall libllama.gguf_get_tensor_size(ctx::Ptr{gguf_context}, tensor_id::int64_t)::size_t
end

function gguf_remove_key(ctx, key)
    @ccall libllama.gguf_remove_key(ctx::Ptr{gguf_context}, key::Ptr{Cchar})::int64_t
end

function gguf_set_val_u8(ctx, key, val)
    @ccall libllama.gguf_set_val_u8(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::uint8_t)::Cvoid
end

function gguf_set_val_i8(ctx, key, val)
    @ccall libllama.gguf_set_val_i8(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::int8_t)::Cvoid
end

function gguf_set_val_u16(ctx, key, val)
    @ccall libllama.gguf_set_val_u16(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::uint16_t)::Cvoid
end

function gguf_set_val_i16(ctx, key, val)
    @ccall libllama.gguf_set_val_i16(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::int16_t)::Cvoid
end

function gguf_set_val_u32(ctx, key, val)
    @ccall libllama.gguf_set_val_u32(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::uint32_t)::Cvoid
end

function gguf_set_val_i32(ctx, key, val)
    @ccall libllama.gguf_set_val_i32(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::int32_t)::Cvoid
end

function gguf_set_val_f32(ctx, key, val)
    @ccall libllama.gguf_set_val_f32(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::Cfloat)::Cvoid
end

function gguf_set_val_u64(ctx, key, val)
    @ccall libllama.gguf_set_val_u64(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::uint64_t)::Cvoid
end

function gguf_set_val_i64(ctx, key, val)
    @ccall libllama.gguf_set_val_i64(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::int64_t)::Cvoid
end

function gguf_set_val_f64(ctx, key, val)
    @ccall libllama.gguf_set_val_f64(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::Cdouble)::Cvoid
end

function gguf_set_val_bool(ctx, key, val)
    @ccall libllama.gguf_set_val_bool(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::Bool)::Cvoid
end

function gguf_set_val_str(ctx, key, val)
    @ccall libllama.gguf_set_val_str(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, val::Ptr{Cchar})::Cvoid
end

function gguf_set_arr_data(ctx, key, type, data, n)
    @ccall libllama.gguf_set_arr_data(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, type::gguf_type, data::Ptr{Cvoid}, n::size_t)::Cvoid
end

function gguf_set_arr_str(ctx, key, data, n)
    @ccall libllama.gguf_set_arr_str(ctx::Ptr{gguf_context}, key::Ptr{Cchar}, data::Ptr{Ptr{Cchar}}, n::size_t)::Cvoid
end

function gguf_set_kv(ctx, src)
    @ccall libllama.gguf_set_kv(ctx::Ptr{gguf_context}, src::Ptr{gguf_context})::Cvoid
end

function gguf_add_tensor(ctx, tensor)
    @ccall libllama.gguf_add_tensor(ctx::Ptr{gguf_context}, tensor::Ptr{ggml_tensor})::Cvoid
end

function gguf_set_tensor_type(ctx, name, type)
    @ccall libllama.gguf_set_tensor_type(ctx::Ptr{gguf_context}, name::Ptr{Cchar}, type::ggml_type)::Cvoid
end

function gguf_set_tensor_data(ctx, name, data)
    @ccall libllama.gguf_set_tensor_data(ctx::Ptr{gguf_context}, name::Ptr{Cchar}, data::Ptr{Cvoid})::Cvoid
end

function gguf_write_to_file_ptr(ctx, file, only_meta)
    @ccall libllama.gguf_write_to_file_ptr(ctx::Ptr{gguf_context}, file::Ptr{FILE}, only_meta::Bool)::Bool
end

function gguf_write_to_file(ctx, fname, only_meta)
    @ccall libllama.gguf_write_to_file(ctx::Ptr{gguf_context}, fname::Ptr{Cchar}, only_meta::Bool)::Bool
end

function gguf_get_meta_size(ctx)
    @ccall libllama.gguf_get_meta_size(ctx::Ptr{gguf_context})::size_t
end

function gguf_get_meta_data(ctx, data)
    @ccall libllama.gguf_get_meta_data(ctx::Ptr{gguf_context}, data::Ptr{Cvoid})::Cvoid
end

mutable struct llama_vocab end

mutable struct llama_model end

mutable struct llama_memory_i end

const llama_memory_t = Ptr{llama_memory_i}

const llama_pos = int32_t

const llama_token = int32_t

const llama_seq_id = int32_t

@cenum llama_vocab_type::UInt32 begin
    LLAMA_VOCAB_TYPE_NONE = 0
    LLAMA_VOCAB_TYPE_SPM = 1
    LLAMA_VOCAB_TYPE_BPE = 2
    LLAMA_VOCAB_TYPE_WPM = 3
    LLAMA_VOCAB_TYPE_UGM = 4
    LLAMA_VOCAB_TYPE_RWKV = 5
    LLAMA_VOCAB_TYPE_PLAMO2 = 6
    LLAMA_VOCAB_TYPE_TEST = 7
    LLAMA_VOCAB_TYPE_PLAMO3 = 8
end

@cenum llama_rope_type::Int32 begin
    LLAMA_ROPE_TYPE_NONE = -1
    LLAMA_ROPE_TYPE_NORM = 0
    LLAMA_ROPE_TYPE_NEOX = 2
    LLAMA_ROPE_TYPE_MROPE = 8
    LLAMA_ROPE_TYPE_IMROPE = 40
    LLAMA_ROPE_TYPE_VISION = 24
end

@cenum llama_token_type::UInt32 begin
    LLAMA_TOKEN_TYPE_UNDEFINED = 0
    LLAMA_TOKEN_TYPE_NORMAL = 1
    LLAMA_TOKEN_TYPE_UNKNOWN = 2
    LLAMA_TOKEN_TYPE_CONTROL = 3
    LLAMA_TOKEN_TYPE_USER_DEFINED = 4
    LLAMA_TOKEN_TYPE_UNUSED = 5
    LLAMA_TOKEN_TYPE_BYTE = 6
end

@cenum llama_token_attr::UInt32 begin
    LLAMA_TOKEN_ATTR_UNDEFINED = 0
    LLAMA_TOKEN_ATTR_UNKNOWN = 1
    LLAMA_TOKEN_ATTR_UNUSED = 2
    LLAMA_TOKEN_ATTR_NORMAL = 4
    LLAMA_TOKEN_ATTR_CONTROL = 8
    LLAMA_TOKEN_ATTR_USER_DEFINED = 16
    LLAMA_TOKEN_ATTR_BYTE = 32
    LLAMA_TOKEN_ATTR_NORMALIZED = 64
    LLAMA_TOKEN_ATTR_LSTRIP = 128
    LLAMA_TOKEN_ATTR_RSTRIP = 256
    LLAMA_TOKEN_ATTR_SINGLE_WORD = 512
end

@cenum llama_ftype::UInt32 begin
    LLAMA_FTYPE_ALL_F32 = 0
    LLAMA_FTYPE_MOSTLY_F16 = 1
    LLAMA_FTYPE_MOSTLY_Q4_0 = 2
    LLAMA_FTYPE_MOSTLY_Q4_1 = 3
    LLAMA_FTYPE_MOSTLY_Q8_0 = 7
    LLAMA_FTYPE_MOSTLY_Q5_0 = 8
    LLAMA_FTYPE_MOSTLY_Q5_1 = 9
    LLAMA_FTYPE_MOSTLY_Q2_K = 10
    LLAMA_FTYPE_MOSTLY_Q3_K_S = 11
    LLAMA_FTYPE_MOSTLY_Q3_K_M = 12
    LLAMA_FTYPE_MOSTLY_Q3_K_L = 13
    LLAMA_FTYPE_MOSTLY_Q4_K_S = 14
    LLAMA_FTYPE_MOSTLY_Q4_K_M = 15
    LLAMA_FTYPE_MOSTLY_Q5_K_S = 16
    LLAMA_FTYPE_MOSTLY_Q5_K_M = 17
    LLAMA_FTYPE_MOSTLY_Q6_K = 18
    LLAMA_FTYPE_MOSTLY_IQ2_XXS = 19
    LLAMA_FTYPE_MOSTLY_IQ2_XS = 20
    LLAMA_FTYPE_MOSTLY_Q2_K_S = 21
    LLAMA_FTYPE_MOSTLY_IQ3_XS = 22
    LLAMA_FTYPE_MOSTLY_IQ3_XXS = 23
    LLAMA_FTYPE_MOSTLY_IQ1_S = 24
    LLAMA_FTYPE_MOSTLY_IQ4_NL = 25
    LLAMA_FTYPE_MOSTLY_IQ3_S = 26
    LLAMA_FTYPE_MOSTLY_IQ3_M = 27
    LLAMA_FTYPE_MOSTLY_IQ2_S = 28
    LLAMA_FTYPE_MOSTLY_IQ2_M = 29
    LLAMA_FTYPE_MOSTLY_IQ4_XS = 30
    LLAMA_FTYPE_MOSTLY_IQ1_M = 31
    LLAMA_FTYPE_MOSTLY_BF16 = 32
    LLAMA_FTYPE_MOSTLY_TQ1_0 = 36
    LLAMA_FTYPE_MOSTLY_TQ2_0 = 37
    LLAMA_FTYPE_MOSTLY_MXFP4_MOE = 38
    LLAMA_FTYPE_MOSTLY_NVFP4 = 39
    LLAMA_FTYPE_MOSTLY_Q1_0 = 40
    LLAMA_FTYPE_MOSTLY_Q2_0 = 41
    LLAMA_FTYPE_MOSTLY_F8_E4M3 = 42
    LLAMA_FTYPE_GUESSED = 1024
end

function llama_ftype_name(ftype)
    @ccall libllama.llama_ftype_name(ftype::llama_ftype)::Ptr{Cchar}
end

@cenum llama_rope_scaling_type::Int32 begin
    LLAMA_ROPE_SCALING_TYPE_UNSPECIFIED = -1
    LLAMA_ROPE_SCALING_TYPE_NONE = 0
    LLAMA_ROPE_SCALING_TYPE_LINEAR = 1
    LLAMA_ROPE_SCALING_TYPE_YARN = 2
    LLAMA_ROPE_SCALING_TYPE_LONGROPE = 3
    LLAMA_ROPE_SCALING_TYPE_MAX_VALUE = 3
end

@cenum llama_pooling_type::Int32 begin
    LLAMA_POOLING_TYPE_UNSPECIFIED = -1
    LLAMA_POOLING_TYPE_NONE = 0
    LLAMA_POOLING_TYPE_MEAN = 1
    LLAMA_POOLING_TYPE_CLS = 2
    LLAMA_POOLING_TYPE_LAST = 3
    LLAMA_POOLING_TYPE_RANK = 4
end

@cenum llama_attention_type::Int32 begin
    LLAMA_ATTENTION_TYPE_UNSPECIFIED = -1
    LLAMA_ATTENTION_TYPE_CAUSAL = 0
    LLAMA_ATTENTION_TYPE_NON_CAUSAL = 1
end

@cenum llama_flash_attn_type::Int32 begin
    LLAMA_FLASH_ATTN_TYPE_AUTO = -1
    LLAMA_FLASH_ATTN_TYPE_DISABLED = 0
    LLAMA_FLASH_ATTN_TYPE_ENABLED = 1
end

function llama_flash_attn_type_name(flash_attn_type)
    @ccall libllama.llama_flash_attn_type_name(flash_attn_type::llama_flash_attn_type)::Ptr{Cchar}
end

@cenum llama_split_mode::UInt32 begin
    LLAMA_SPLIT_MODE_NONE = 0
    LLAMA_SPLIT_MODE_LAYER = 1
    LLAMA_SPLIT_MODE_ROW = 2
    LLAMA_SPLIT_MODE_TENSOR = 3
end

@cenum llama_load_mode::Int32 begin
    LLAMA_LOAD_MODE_AUTO = -1
    LLAMA_LOAD_MODE_NONE = 0
    LLAMA_LOAD_MODE_MMAP = 1
    LLAMA_LOAD_MODE_MLOCK = 2
    LLAMA_LOAD_MODE_MMAP_MLOCK = 3
    LLAMA_LOAD_MODE_DIRECT_IO = 4
end

function llama_load_mode_name(load_mode)
    @ccall libllama.llama_load_mode_name(load_mode::llama_load_mode)::Ptr{Cchar}
end

function llama_load_mode_from_str(str)
    @ccall libllama.llama_load_mode_from_str(str::Ptr{Cchar})::llama_load_mode
end

@cenum llama_lazy_mode::UInt32 begin
    LLAMA_LAZY_MODE_OFF = 0
    LLAMA_LAZY_MODE_AUTO = 1
    LLAMA_LAZY_MODE_ON = 2
end

@cenum llama_context_type::UInt32 begin
    LLAMA_CONTEXT_TYPE_DEFAULT = 0
    LLAMA_CONTEXT_TYPE_MTP = 1
end

@cenum llama_dflash_variant::Int32 begin
    LLAMA_DFLASH_VARIANT_NONE = -1
    LLAMA_DFLASH_VARIANT_DFLASH = 0
    LLAMA_DFLASH_VARIANT_DFLASH2 = 1
    LLAMA_DFLASH_VARIANT_DSPARK = 2
    LLAMA_DFLASH_VARIANT_LILICORR = 3
end

struct llama_token_data
    id::llama_token
    logit::Cfloat
    p::Cfloat
end

mutable struct llama_token_data_array
    data::Ptr{llama_token_data}
    size::size_t
    selected::int64_t
    sorted::Bool
    llama_token_data_array() = new()
end

# typedef bool ( * llama_progress_callback ) ( float progress , void * user_data )
const llama_progress_callback = Ptr{Cvoid}

mutable struct llama_batch
    n_tokens::int32_t
    token::Ptr{llama_token}
    embd::Ptr{Cfloat}
    pos::Ptr{llama_pos}
    n_seq_id::Ptr{int32_t}
    seq_id::Ptr{Ptr{llama_seq_id}}
    logits::Ptr{int8_t}
    llama_batch() = new()
end

@cenum llama_model_kv_override_type::UInt32 begin
    LLAMA_KV_OVERRIDE_TYPE_INT = 0
    LLAMA_KV_OVERRIDE_TYPE_FLOAT = 1
    LLAMA_KV_OVERRIDE_TYPE_BOOL = 2
    LLAMA_KV_OVERRIDE_TYPE_STR = 3
end

@cenum llama_model_meta_key::UInt32 begin
    LLAMA_MODEL_META_KEY_SAMPLING_SEQUENCE = 0
    LLAMA_MODEL_META_KEY_SAMPLING_TOP_K = 1
    LLAMA_MODEL_META_KEY_SAMPLING_TOP_P = 2
    LLAMA_MODEL_META_KEY_SAMPLING_MIN_P = 3
    LLAMA_MODEL_META_KEY_SAMPLING_XTC_PROBABILITY = 4
    LLAMA_MODEL_META_KEY_SAMPLING_XTC_THRESHOLD = 5
    LLAMA_MODEL_META_KEY_SAMPLING_TEMP = 6
    LLAMA_MODEL_META_KEY_SAMPLING_PENALTY_LAST_N = 7
    LLAMA_MODEL_META_KEY_SAMPLING_PENALTY_REPEAT = 8
    LLAMA_MODEL_META_KEY_SAMPLING_MIROSTAT = 9
    LLAMA_MODEL_META_KEY_SAMPLING_MIROSTAT_TAU = 10
    LLAMA_MODEL_META_KEY_SAMPLING_MIROSTAT_ETA = 11
end

@cenum llama_process_type::UInt32 begin
    LLAMA_PROCESS_TYPE_ENCODE = 0
    LLAMA_PROCESS_TYPE_DECODE = 1
end

struct llama_model_kv_override
    data::NTuple{264, UInt8}
end

function Base.getproperty(x::Ptr{llama_model_kv_override}, f::Symbol)
    f === :tag && return Ptr{llama_model_kv_override_type}(x + 0)
    f === :key && return Ptr{NTuple{128, Cchar}}(x + 4)
    f === :val_i64 && return Ptr{int64_t}(x + 136)
    f === :val_f64 && return Ptr{Cdouble}(x + 136)
    f === :val_bool && return Ptr{Bool}(x + 136)
    f === :val_str && return Ptr{NTuple{128, Cchar}}(x + 136)
    return getfield(x, f)
end

function Base.getproperty(x::llama_model_kv_override, f::Symbol)
    r = Ref{llama_model_kv_override}(x)
    ptr = Base.unsafe_convert(Ptr{llama_model_kv_override}, r)
    fptr = getproperty(ptr, f)
    GC.@preserve r unsafe_load(fptr)
end

function Base.setproperty!(x::Ptr{llama_model_kv_override}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end

function Base.propertynames(x::llama_model_kv_override, private::Bool = false)
    (:tag, :key, :val_i64, :val_f64, :val_bool, :val_str, if private
            fieldnames(typeof(x))
        else
            ()
        end...)
end

struct llama_model_tensor_buft_override
    pattern::Ptr{Cchar}
    buft::ggml_backend_buffer_type_t
end

mutable struct llama_model_params
    devices::Ptr{ggml_backend_dev_t}
    tensor_buft_overrides::Ptr{llama_model_tensor_buft_override}
    n_gpu_layers::int32_t
    split_mode::llama_split_mode
    load_mode::llama_load_mode
    lazy_mode::llama_lazy_mode
    main_gpu::int32_t
    tensor_split::Ptr{Cfloat}
    progress_callback::llama_progress_callback
    progress_callback_user_data::Ptr{Cvoid}
    kv_overrides::Ptr{llama_model_kv_override}
    vocab_only::Bool
    check_tensors::Bool
    use_extra_bufts::Bool
    no_host::Bool
    no_alloc::Bool
    load_mtp::Bool
    llama_model_params() = new()
end

struct llama_sampler_i
    name::Ptr{Cvoid}
    accept::Ptr{Cvoid}
    apply::Ptr{Cvoid}
    reset::Ptr{Cvoid}
    clone::Ptr{Cvoid}
    free::Ptr{Cvoid}
    backend_init::Ptr{Cvoid}
    backend_accept::Ptr{Cvoid}
    backend_apply::Ptr{Cvoid}
    backend_set_input::Ptr{Cvoid}
    backend_reset::Ptr{Cvoid}
    copy_state::Ptr{Cvoid}
end

const llama_sampler_context_t = Ptr{Cvoid}

struct llama_sampler
    iface::Ptr{llama_sampler_i}
    ctx::llama_sampler_context_t
end

struct llama_sampler_seq_config
    seq_id::llama_seq_id
    sampler::Ptr{llama_sampler}
end

mutable struct llama_context end

mutable struct llama_context_params
    n_ctx::uint32_t
    n_batch::uint32_t
    n_ubatch::uint32_t
    n_seq_max::uint32_t
    n_rs_seq::uint32_t
    n_outputs_max::uint32_t
    n_outputs_max_per_seq::uint32_t
    n_threads::int32_t
    n_threads_batch::int32_t
    ctx_type::llama_context_type
    rope_scaling_type::llama_rope_scaling_type
    pooling_type::llama_pooling_type
    attention_type::llama_attention_type
    flash_attn_type::llama_flash_attn_type
    rope_freq_base::Cfloat
    rope_freq_scale::Cfloat
    yarn_ext_factor::Cfloat
    yarn_attn_factor::Cfloat
    yarn_beta_fast::Cfloat
    yarn_beta_slow::Cfloat
    yarn_orig_ctx::uint32_t
    cb_eval::ggml_backend_sched_eval_callback
    cb_eval_user_data::Ptr{Cvoid}
    type_k::ggml_type
    type_v::ggml_type
    moe_cache_size::size_t
    moe_cache_cpu_share::Cfloat
    abort_callback::ggml_abort_callback
    abort_callback_data::Ptr{Cvoid}
    embeddings::Bool
    offload_kqv::Bool
    no_perf::Bool
    op_offload::Bool
    swa_full::Bool
    kv_unified::Bool
    samplers::Ptr{llama_sampler_seq_config}
    n_samplers::size_t
    ctx_other::Ptr{llama_context}
    llama_context_params() = new()
end

struct llama_model_tensor_override
    pattern::Ptr{Cchar}
    type::ggml_type
end

struct llama_model_imatrix_data
    name::Ptr{Cchar}
    data::Ptr{Cfloat}
    size::size_t
end

mutable struct llama_model_quantize_params
    nthread::int32_t
    ftype::llama_ftype
    output_tensor_type::ggml_type
    token_embedding_type::ggml_type
    allow_requantize::Bool
    quantize_output_tensor::Bool
    only_copy::Bool
    pure::Bool
    keep_split::Bool
    dry_run::Bool
    imatrix::Ptr{llama_model_imatrix_data}
    kv_overrides::Ptr{llama_model_kv_override}
    tt_overrides::Ptr{llama_model_tensor_override}
    prune_layers::Ptr{int32_t}
    max_buf_size::size_t
    activations::Ptr{llama_model_imatrix_data}
    statistics::Ptr{llama_model_imatrix_data}
    stats_schema::Ptr{Ptr{Cchar}}
    target_bpw::Cfloat
    target_size::int64_t
    state_file::Ptr{Cchar}
    target_exclude::Ptr{ggml_type}
    abort_callback::ggml_abort_callback
    abort_callback_data::Ptr{Cvoid}
    llama_model_quantize_params() = new()
end

struct llama_logit_bias
    token::llama_token
    bias::Cfloat
end

mutable struct llama_sampler_chain_params
    no_perf::Bool
    llama_sampler_chain_params() = new()
end

struct llama_chat_message
    role::Ptr{Cchar}
    content::Ptr{Cchar}
end

mutable struct llama_adapter_lora end

function llama_version()
    @ccall libllama.llama_version()::Ptr{Cchar}
end

function llama_model_default_params()
    @ccall libllama.llama_model_default_params()::llama_model_params
end

function llama_context_default_params()
    @ccall libllama.llama_context_default_params()::llama_context_params
end

function llama_sampler_chain_default_params()
    @ccall libllama.llama_sampler_chain_default_params()::llama_sampler_chain_params
end

function llama_model_quantize_default_params()
    @ccall libllama.llama_model_quantize_default_params()::llama_model_quantize_params
end

function llama_backend_init()
    @ccall libllama.llama_backend_init()::Cvoid
end

function llama_backend_free()
    @ccall libllama.llama_backend_free()::Cvoid
end

function llama_numa_init(numa)
    @ccall libllama.llama_numa_init(numa::ggml_numa_strategy)::Cvoid
end

function llama_attach_threadpool(ctx, threadpool, threadpool_batch)
    @ccall libllama.llama_attach_threadpool(ctx::Ptr{llama_context}, threadpool::ggml_threadpool_t, threadpool_batch::ggml_threadpool_t)::Cvoid
end

function llama_detach_threadpool(ctx)
    @ccall libllama.llama_detach_threadpool(ctx::Ptr{llama_context})::Cvoid
end

# typedef void ( * llama_model_set_tensor_data_t ) ( struct ggml_tensor * tensor , void * userdata )
const llama_model_set_tensor_data_t = Ptr{Cvoid}

function llama_model_init_from_user(metadata, set_tensor_data, set_tensor_data_ud, params)
    @ccall libllama.llama_model_init_from_user(metadata::Ptr{gguf_context}, set_tensor_data::llama_model_set_tensor_data_t, set_tensor_data_ud::Ptr{Cvoid}, params::llama_model_params)::Ptr{llama_model}
end

function llama_model_load_from_file(path_model, params)
    @ccall libllama.llama_model_load_from_file(path_model::Ptr{Cchar}, params::llama_model_params)::Ptr{llama_model}
end

function llama_model_load_from_file_ptr(file, params)
    @ccall libllama.llama_model_load_from_file_ptr(file::Ptr{FILE}, params::llama_model_params)::Ptr{llama_model}
end

function llama_model_load_from_splits(paths, n_paths, params)
    @ccall libllama.llama_model_load_from_splits(paths::Ptr{Ptr{Cchar}}, n_paths::size_t, params::llama_model_params)::Ptr{llama_model}
end

function llama_model_save_to_file(model, path_model)
    @ccall libllama.llama_model_save_to_file(model::Ptr{llama_model}, path_model::Ptr{Cchar})::Cvoid
end

function llama_model_free(model)
    @ccall libllama.llama_model_free(model::Ptr{llama_model})::Cvoid
end

function llama_init_from_model(model, params)
    @ccall libllama.llama_init_from_model(model::Ptr{llama_model}, params::llama_context_params)::Ptr{llama_context}
end

function llama_free(ctx)
    @ccall libllama.llama_free(ctx::Ptr{llama_context})::Cvoid
end

function llama_time_us()
    @ccall libllama.llama_time_us()::int64_t
end

function llama_max_devices()
    @ccall libllama.llama_max_devices()::size_t
end

function llama_max_parallel_sequences()
    @ccall libllama.llama_max_parallel_sequences()::size_t
end

function llama_max_tensor_buft_overrides()
    @ccall libllama.llama_max_tensor_buft_overrides()::size_t
end

function llama_supports_mmap()
    @ccall libllama.llama_supports_mmap()::Bool
end

function llama_supports_mlock()
    @ccall libllama.llama_supports_mlock()::Bool
end

function llama_supports_gpu_offload()
    @ccall libllama.llama_supports_gpu_offload()::Bool
end

function llama_supports_rpc()
    @ccall libllama.llama_supports_rpc()::Bool
end

function llama_n_ctx(ctx)
    @ccall libllama.llama_n_ctx(ctx::Ptr{llama_context})::uint32_t
end

function llama_n_ctx_seq(ctx)
    @ccall libllama.llama_n_ctx_seq(ctx::Ptr{llama_context})::uint32_t
end

function llama_n_batch(ctx)
    @ccall libllama.llama_n_batch(ctx::Ptr{llama_context})::uint32_t
end

function llama_n_ubatch(ctx)
    @ccall libllama.llama_n_ubatch(ctx::Ptr{llama_context})::uint32_t
end

function llama_n_seq_max(ctx)
    @ccall libllama.llama_n_seq_max(ctx::Ptr{llama_context})::uint32_t
end

function llama_n_rs_seq(ctx)
    @ccall libllama.llama_n_rs_seq(ctx::Ptr{llama_context})::uint32_t
end

function llama_get_model(ctx)
    @ccall libllama.llama_get_model(ctx::Ptr{llama_context})::Ptr{llama_model}
end

function llama_get_memory(ctx)
    @ccall libllama.llama_get_memory(ctx::Ptr{llama_context})::llama_memory_t
end

function llama_pooling_type(ctx)
    @ccall libllama.llama_pooling_type(ctx::Ptr{llama_context})::llama_pooling_type
end

function llama_model_get_vocab(model)
    @ccall libllama.llama_model_get_vocab(model::Ptr{llama_model})::Ptr{llama_vocab}
end

function llama_model_rope_type(model)
    @ccall libllama.llama_model_rope_type(model::Ptr{llama_model})::llama_rope_type
end

function llama_model_n_ctx_train(model)
    @ccall libllama.llama_model_n_ctx_train(model::Ptr{llama_model})::int32_t
end

function llama_model_n_embd(model)
    @ccall libllama.llama_model_n_embd(model::Ptr{llama_model})::int32_t
end

function llama_model_n_embd_inp(model)
    @ccall libllama.llama_model_n_embd_inp(model::Ptr{llama_model})::int32_t
end

function llama_model_n_embd_out(model)
    @ccall libllama.llama_model_n_embd_out(model::Ptr{llama_model})::int32_t
end

function llama_model_n_layer(model)
    @ccall libllama.llama_model_n_layer(model::Ptr{llama_model})::int32_t
end

function llama_model_n_layer_nextn(model)
    @ccall libllama.llama_model_n_layer_nextn(model::Ptr{llama_model})::int32_t
end

function llama_model_n_head(model)
    @ccall libllama.llama_model_n_head(model::Ptr{llama_model})::int32_t
end

function llama_model_n_head_kv(model)
    @ccall libllama.llama_model_n_head_kv(model::Ptr{llama_model})::int32_t
end

function llama_model_n_swa(model)
    @ccall libllama.llama_model_n_swa(model::Ptr{llama_model})::int32_t
end

function llama_model_rope_freq_scale_train(model)
    @ccall libllama.llama_model_rope_freq_scale_train(model::Ptr{llama_model})::Cfloat
end

function llama_model_n_cls_out(model)
    @ccall libllama.llama_model_n_cls_out(model::Ptr{llama_model})::uint32_t
end

function llama_model_cls_label(model, i)
    @ccall libllama.llama_model_cls_label(model::Ptr{llama_model}, i::uint32_t)::Ptr{Cchar}
end

function llama_vocab_type(vocab)
    @ccall libllama.llama_vocab_type(vocab::Ptr{llama_vocab})::llama_vocab_type
end

function llama_vocab_n_tokens(vocab)
    @ccall libllama.llama_vocab_n_tokens(vocab::Ptr{llama_vocab})::int32_t
end

function llama_model_meta_val_str(model, key, buf, buf_size)
    @ccall libllama.llama_model_meta_val_str(model::Ptr{llama_model}, key::Ptr{Cchar}, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_model_meta_count(model)
    @ccall libllama.llama_model_meta_count(model::Ptr{llama_model})::int32_t
end

function llama_model_meta_key_str(key)
    @ccall libllama.llama_model_meta_key_str(key::llama_model_meta_key)::Ptr{Cchar}
end

function llama_model_meta_key_by_index(model, i, buf, buf_size)
    @ccall libllama.llama_model_meta_key_by_index(model::Ptr{llama_model}, i::int32_t, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_model_meta_val_str_by_index(model, i, buf, buf_size)
    @ccall libllama.llama_model_meta_val_str_by_index(model::Ptr{llama_model}, i::int32_t, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_model_meta_arr_n(model, key)
    @ccall libllama.llama_model_meta_arr_n(model::Ptr{llama_model}, key::Ptr{Cchar})::int32_t
end

function llama_model_meta_arr_str(model, key, i)
    @ccall libllama.llama_model_meta_arr_str(model::Ptr{llama_model}, key::Ptr{Cchar}, i::int32_t)::Ptr{Cchar}
end

function llama_model_desc(model, buf, buf_size)
    @ccall libllama.llama_model_desc(model::Ptr{llama_model}, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_model_ftype(model)
    @ccall libllama.llama_model_ftype(model::Ptr{llama_model})::llama_ftype
end

function llama_model_size(model)
    @ccall libllama.llama_model_size(model::Ptr{llama_model})::uint64_t
end

function llama_model_chat_template(model, name)
    @ccall libllama.llama_model_chat_template(model::Ptr{llama_model}, name::Ptr{Cchar})::Ptr{Cchar}
end

function llama_model_n_params(model)
    @ccall libllama.llama_model_n_params(model::Ptr{llama_model})::uint64_t
end

function llama_model_has_encoder(model)
    @ccall libllama.llama_model_has_encoder(model::Ptr{llama_model})::Bool
end

function llama_model_has_decoder(model)
    @ccall libllama.llama_model_has_decoder(model::Ptr{llama_model})::Bool
end

function llama_model_decoder_start_token(model)
    @ccall libllama.llama_model_decoder_start_token(model::Ptr{llama_model})::llama_token
end

function llama_model_is_recurrent(model)
    @ccall libllama.llama_model_is_recurrent(model::Ptr{llama_model})::Bool
end

function llama_model_is_hybrid(model)
    @ccall libllama.llama_model_is_hybrid(model::Ptr{llama_model})::Bool
end

function llama_model_is_diffusion(model)
    @ccall libllama.llama_model_is_diffusion(model::Ptr{llama_model})::Bool
end

function llama_model_quantize(fname_inp, fname_out, params)
    @ccall libllama.llama_model_quantize(fname_inp::Ptr{Cchar}, fname_out::Ptr{Cchar}, params::Ptr{llama_model_quantize_params})::uint32_t
end

function llama_model_dflash_variant(model)
    @ccall libllama.llama_model_dflash_variant(model::Ptr{llama_model})::llama_dflash_variant
end

function llama_model_dflash_selector_top_k(model)
    @ccall libllama.llama_model_dflash_selector_top_k(model::Ptr{llama_model})::int32_t
end

function llama_model_target_layer_ids(model)
    @ccall libllama.llama_model_target_layer_ids(model::Ptr{llama_model})::Ptr{int32_t}
end

function llama_model_target_layer_ids_n(model)
    @ccall libllama.llama_model_target_layer_ids_n(model::Ptr{llama_model})::uint32_t
end

function llama_adapter_lora_init(model, path_lora)
    @ccall libllama.llama_adapter_lora_init(model::Ptr{llama_model}, path_lora::Ptr{Cchar})::Ptr{llama_adapter_lora}
end

function llama_adapter_lora_init_from_file_ptr(model, file)
    @ccall libllama.llama_adapter_lora_init_from_file_ptr(model::Ptr{llama_model}, file::Ptr{FILE})::Ptr{llama_adapter_lora}
end

function llama_adapter_meta_val_str(adapter, key, buf, buf_size)
    @ccall libllama.llama_adapter_meta_val_str(adapter::Ptr{llama_adapter_lora}, key::Ptr{Cchar}, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_adapter_meta_count(adapter)
    @ccall libllama.llama_adapter_meta_count(adapter::Ptr{llama_adapter_lora})::int32_t
end

function llama_adapter_meta_key_by_index(adapter, i, buf, buf_size)
    @ccall libllama.llama_adapter_meta_key_by_index(adapter::Ptr{llama_adapter_lora}, i::int32_t, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_adapter_meta_val_str_by_index(adapter, i, buf, buf_size)
    @ccall libllama.llama_adapter_meta_val_str_by_index(adapter::Ptr{llama_adapter_lora}, i::int32_t, buf::Ptr{Cchar}, buf_size::size_t)::int32_t
end

function llama_adapter_lora_free(adapter)
    @ccall libllama.llama_adapter_lora_free(adapter::Ptr{llama_adapter_lora})::Cvoid
end

function llama_adapter_get_alora_n_invocation_tokens(adapter)
    @ccall libllama.llama_adapter_get_alora_n_invocation_tokens(adapter::Ptr{llama_adapter_lora})::uint64_t
end

function llama_adapter_get_alora_invocation_tokens(adapter)
    @ccall libllama.llama_adapter_get_alora_invocation_tokens(adapter::Ptr{llama_adapter_lora})::Ptr{llama_token}
end

function llama_set_adapters_lora(ctx, adapters, n_adapters, scales)
    @ccall libllama.llama_set_adapters_lora(ctx::Ptr{llama_context}, adapters::Ptr{Ptr{llama_adapter_lora}}, n_adapters::size_t, scales::Ptr{Cfloat})::int32_t
end

function llama_set_adapter_cvec(ctx, data, len, n_embd, il_start, il_end)
    @ccall libllama.llama_set_adapter_cvec(ctx::Ptr{llama_context}, data::Ptr{Cfloat}, len::size_t, n_embd::int32_t, il_start::int32_t, il_end::int32_t)::int32_t
end

function llama_memory_clear(mem, data)
    @ccall libllama.llama_memory_clear(mem::llama_memory_t, data::Bool)::Cvoid
end

function llama_memory_seq_rm(mem, seq_id, p0, p1)
    @ccall libllama.llama_memory_seq_rm(mem::llama_memory_t, seq_id::llama_seq_id, p0::llama_pos, p1::llama_pos)::Bool
end

function llama_memory_seq_cp(mem, seq_id_src, seq_id_dst, p0, p1)
    @ccall libllama.llama_memory_seq_cp(mem::llama_memory_t, seq_id_src::llama_seq_id, seq_id_dst::llama_seq_id, p0::llama_pos, p1::llama_pos)::Cvoid
end

function llama_memory_seq_keep(mem, seq_id)
    @ccall libllama.llama_memory_seq_keep(mem::llama_memory_t, seq_id::llama_seq_id)::Cvoid
end

function llama_memory_seq_add(mem, seq_id, p0, p1, delta)
    @ccall libllama.llama_memory_seq_add(mem::llama_memory_t, seq_id::llama_seq_id, p0::llama_pos, p1::llama_pos, delta::llama_pos)::Cvoid
end

function llama_memory_seq_div(mem, seq_id, p0, p1, d)
    @ccall libllama.llama_memory_seq_div(mem::llama_memory_t, seq_id::llama_seq_id, p0::llama_pos, p1::llama_pos, d::Cint)::Cvoid
end

function llama_memory_seq_pos_min(mem, seq_id)
    @ccall libllama.llama_memory_seq_pos_min(mem::llama_memory_t, seq_id::llama_seq_id)::llama_pos
end

function llama_memory_seq_pos_max(mem, seq_id)
    @ccall libllama.llama_memory_seq_pos_max(mem::llama_memory_t, seq_id::llama_seq_id)::llama_pos
end

function llama_memory_can_shift(mem)
    @ccall libllama.llama_memory_can_shift(mem::llama_memory_t)::Bool
end

function llama_state_get_size(ctx)
    @ccall libllama.llama_state_get_size(ctx::Ptr{llama_context})::size_t
end

function llama_state_get_data(ctx, dst, size)
    @ccall libllama.llama_state_get_data(ctx::Ptr{llama_context}, dst::Ptr{uint8_t}, size::size_t)::size_t
end

function llama_state_set_data(ctx, src, size)
    @ccall libllama.llama_state_set_data(ctx::Ptr{llama_context}, src::Ptr{uint8_t}, size::size_t)::size_t
end

function llama_state_load_file(ctx, path_session, tokens_out, n_token_capacity, n_token_count_out)
    @ccall libllama.llama_state_load_file(ctx::Ptr{llama_context}, path_session::Ptr{Cchar}, tokens_out::Ptr{llama_token}, n_token_capacity::size_t, n_token_count_out::Ptr{size_t})::Bool
end

function llama_state_save_file(ctx, path_session, tokens, n_token_count)
    @ccall libllama.llama_state_save_file(ctx::Ptr{llama_context}, path_session::Ptr{Cchar}, tokens::Ptr{llama_token}, n_token_count::size_t)::Bool
end

function llama_state_seq_get_size(ctx, seq_id)
    @ccall libllama.llama_state_seq_get_size(ctx::Ptr{llama_context}, seq_id::llama_seq_id)::size_t
end

function llama_state_seq_get_data(ctx, dst, size, seq_id)
    @ccall libllama.llama_state_seq_get_data(ctx::Ptr{llama_context}, dst::Ptr{uint8_t}, size::size_t, seq_id::llama_seq_id)::size_t
end

function llama_state_seq_set_data(ctx, src, size, dest_seq_id)
    @ccall libllama.llama_state_seq_set_data(ctx::Ptr{llama_context}, src::Ptr{uint8_t}, size::size_t, dest_seq_id::llama_seq_id)::size_t
end

function llama_state_seq_save_file(ctx, filepath, seq_id, tokens, n_token_count)
    @ccall libllama.llama_state_seq_save_file(ctx::Ptr{llama_context}, filepath::Ptr{Cchar}, seq_id::llama_seq_id, tokens::Ptr{llama_token}, n_token_count::size_t)::size_t
end

function llama_state_seq_load_file(ctx, filepath, dest_seq_id, tokens_out, n_token_capacity, n_token_count_out)
    @ccall libllama.llama_state_seq_load_file(ctx::Ptr{llama_context}, filepath::Ptr{Cchar}, dest_seq_id::llama_seq_id, tokens_out::Ptr{llama_token}, n_token_capacity::size_t, n_token_count_out::Ptr{size_t})::size_t
end

const llama_state_seq_flags = uint32_t

function llama_state_seq_get_size_ext(ctx, seq_id, flags)
    @ccall libllama.llama_state_seq_get_size_ext(ctx::Ptr{llama_context}, seq_id::llama_seq_id, flags::llama_state_seq_flags)::size_t
end

function llama_state_seq_get_data_ext(ctx, dst, size, seq_id, flags)
    @ccall libllama.llama_state_seq_get_data_ext(ctx::Ptr{llama_context}, dst::Ptr{uint8_t}, size::size_t, seq_id::llama_seq_id, flags::llama_state_seq_flags)::size_t
end

function llama_state_seq_set_data_ext(ctx, src, size, dest_seq_id, flags)
    @ccall libllama.llama_state_seq_set_data_ext(ctx::Ptr{llama_context}, src::Ptr{uint8_t}, size::size_t, dest_seq_id::llama_seq_id, flags::llama_state_seq_flags)::size_t
end

function llama_batch_get_one(tokens, n_tokens)
    @ccall libllama.llama_batch_get_one(tokens::Ptr{llama_token}, n_tokens::int32_t)::llama_batch
end

function llama_batch_init(n_tokens, embd, n_seq_max)
    @ccall libllama.llama_batch_init(n_tokens::int32_t, embd::int32_t, n_seq_max::int32_t)::llama_batch
end

function llama_batch_free(batch)
    @ccall libllama.llama_batch_free(batch::llama_batch)::Cvoid
end

function llama_encode(ctx, batch)
    @ccall libllama.llama_encode(ctx::Ptr{llama_context}, batch::llama_batch)::int32_t
end

function llama_decode(ctx, batch)
    @ccall libllama.llama_decode(ctx::Ptr{llama_context}, batch::llama_batch)::int32_t
end

mutable struct llama_batch_ext end

mutable struct llama_embd
    data::Ptr{Cfloat}
    n_rows::size_t
    n_embd::size_t
    llama_embd() = new()
end

function llama_batch_ext_init(ctx)
    @ccall libllama.llama_batch_ext_init(ctx::Ptr{llama_context})::Ptr{llama_batch_ext}
end

function llama_batch_ext_free(batch)
    @ccall libllama.llama_batch_ext_free(batch::Ptr{llama_batch_ext})::Cvoid
end

function llama_batch_ext_clear(batch)
    @ccall libllama.llama_batch_ext_clear(batch::Ptr{llama_batch_ext})::Cvoid
end

function llama_batch_ext_add(batch, seq_id)
    @ccall libllama.llama_batch_ext_add(batch::Ptr{llama_batch_ext}, seq_id::llama_seq_id)::int32_t
end

function llama_batch_ext_add_token(batch, seq_id, id)
    @ccall libllama.llama_batch_ext_add_token(batch::Ptr{llama_batch_ext}, seq_id::llama_seq_id, id::llama_token)::int32_t
end

function llama_batch_ext_add_embd(batch, seq_id, embd)
    @ccall libllama.llama_batch_ext_add_embd(batch::Ptr{llama_batch_ext}, seq_id::llama_seq_id, embd::llama_embd)::int32_t
end

function llama_batch_ext_add_seq(batch, idx, seq_id)
    @ccall libllama.llama_batch_ext_add_seq(batch::Ptr{llama_batch_ext}, idx::int32_t, seq_id::llama_seq_id)::Bool
end

function llama_batch_ext_set_embd_token(batch, idx, embd)
    @ccall libllama.llama_batch_ext_set_embd_token(batch::Ptr{llama_batch_ext}, idx::int32_t, embd::llama_embd)::Bool
end

function llama_batch_ext_set_embd_state(batch, idx, embd)
    @ccall libllama.llama_batch_ext_set_embd_state(batch::Ptr{llama_batch_ext}, idx::int32_t, embd::llama_embd)::Bool
end

function llama_batch_ext_add_embd_row(batch, seq_id, row)
    @ccall libllama.llama_batch_ext_add_embd_row(batch::Ptr{llama_batch_ext}, seq_id::llama_seq_id, row::int32_t)::int32_t
end

function llama_batch_ext_set_embd_state_row(batch, idx, row)
    @ccall libllama.llama_batch_ext_set_embd_state_row(batch::Ptr{llama_batch_ext}, idx::int32_t, row::int32_t)::Bool
end

function llama_batch_ext_set_output_embd(batch, idx, value)
    @ccall libllama.llama_batch_ext_set_output_embd(batch::Ptr{llama_batch_ext}, idx::int32_t, value::Bool)::Bool
end

function llama_batch_ext_set_output_logits(batch, idx, value)
    @ccall libllama.llama_batch_ext_set_output_logits(batch::Ptr{llama_batch_ext}, idx::int32_t, value::Bool)::Bool
end

function llama_batch_ext_set_pos(batch, idx, pos)
    @ccall libllama.llama_batch_ext_set_pos(batch::Ptr{llama_batch_ext}, idx::int32_t, pos::Ptr{llama_pos})::Bool
end

function llama_process(ctx, type, batch)
    @ccall libllama.llama_process(ctx::Ptr{llama_context}, type::llama_process_type, batch::Ptr{llama_batch_ext})::int32_t
end

function llama_set_n_threads(ctx, n_threads, n_threads_batch)
    @ccall libllama.llama_set_n_threads(ctx::Ptr{llama_context}, n_threads::int32_t, n_threads_batch::int32_t)::Cvoid
end

function llama_n_threads(ctx)
    @ccall libllama.llama_n_threads(ctx::Ptr{llama_context})::int32_t
end

function llama_n_threads_batch(ctx)
    @ccall libllama.llama_n_threads_batch(ctx::Ptr{llama_context})::int32_t
end

function llama_set_embeddings(ctx, embeddings)
    @ccall libllama.llama_set_embeddings(ctx::Ptr{llama_context}, embeddings::Bool)::Cvoid
end

function llama_set_causal_attn(ctx, causal_attn)
    @ccall libllama.llama_set_causal_attn(ctx::Ptr{llama_context}, causal_attn::Bool)::Cvoid
end

function llama_get_causal_attn(ctx)
    @ccall libllama.llama_get_causal_attn(ctx::Ptr{llama_context})::Bool
end

function llama_set_abort_callback(ctx, abort_callback, abort_callback_data)
    @ccall libllama.llama_set_abort_callback(ctx::Ptr{llama_context}, abort_callback::ggml_abort_callback, abort_callback_data::Ptr{Cvoid})::Cvoid
end

function llama_synchronize(ctx)
    @ccall libllama.llama_synchronize(ctx::Ptr{llama_context})::Cvoid
end

function llama_get_logits(ctx)
    @ccall libllama.llama_get_logits(ctx::Ptr{llama_context})::Ptr{Cfloat}
end

function llama_get_logits_ith(ctx, i)
    @ccall libllama.llama_get_logits_ith(ctx::Ptr{llama_context}, i::int32_t)::Ptr{Cfloat}
end

function llama_get_embeddings(ctx)
    @ccall libllama.llama_get_embeddings(ctx::Ptr{llama_context})::Ptr{Cfloat}
end

function llama_get_embeddings_ith(ctx, i)
    @ccall libllama.llama_get_embeddings_ith(ctx::Ptr{llama_context}, i::int32_t)::Ptr{Cfloat}
end

function llama_get_embeddings_seq(ctx, seq_id)
    @ccall libllama.llama_get_embeddings_seq(ctx::Ptr{llama_context}, seq_id::llama_seq_id)::Ptr{Cfloat}
end

function llama_set_embeddings_nextn(ctx, value, masked)
    @ccall libllama.llama_set_embeddings_nextn(ctx::Ptr{llama_context}, value::Bool, masked::Bool)::Cvoid
end

function llama_set_nextn_layer_offset(ctx, offset)
    @ccall libllama.llama_set_nextn_layer_offset(ctx::Ptr{llama_context}, offset::int32_t)::Cvoid
end

function llama_get_embeddings_nextn(ctx)
    @ccall libllama.llama_get_embeddings_nextn(ctx::Ptr{llama_context})::Ptr{Cfloat}
end

function llama_get_embeddings_nextn_ith(ctx, i)
    @ccall libllama.llama_get_embeddings_nextn_ith(ctx::Ptr{llama_context}, i::int32_t)::Ptr{Cfloat}
end

function llama_set_embeddings_layer_inp(ctx, lid, value)
    @ccall libllama.llama_set_embeddings_layer_inp(ctx::Ptr{llama_context}, lid::uint32_t, value::Bool)::Cvoid
end

function llama_get_embeddings_layer_inp(ctx, lid)
    @ccall libllama.llama_get_embeddings_layer_inp(ctx::Ptr{llama_context}, lid::uint32_t)::Ptr{Cfloat}
end

function llama_set_embeddings_layer_inp_dev(ctx, value)
    @ccall libllama.llama_set_embeddings_layer_inp_dev(ctx::Ptr{llama_context}, value::Bool)::Cvoid
end

function llama_supports_embd_row(ctx)
    @ccall libllama.llama_supports_embd_row(ctx::Ptr{llama_context})::Bool
end

function llama_set_embeddings_nextn_dev(ctx, value)
    @ccall libllama.llama_set_embeddings_nextn_dev(ctx::Ptr{llama_context}, value::Bool)::Bool
end

function llama_get_embeddings_nextn_rows(ctx, row0, n_rows, out)
    @ccall libllama.llama_get_embeddings_nextn_rows(ctx::Ptr{llama_context}, row0::int64_t, n_rows::int64_t, out::Ptr{Cfloat})::Bool
end

function llama_set_embeddings_nextn_rows(ctx, row0, n_rows, data)
    @ccall libllama.llama_set_embeddings_nextn_rows(ctx::Ptr{llama_context}, row0::int64_t, n_rows::int64_t, data::Ptr{Cfloat})::Bool
end

function llama_set_ctx_state_src(ctx, ctx_src)
    @ccall libllama.llama_set_ctx_state_src(ctx::Ptr{llama_context}, ctx_src::Ptr{llama_context})::Bool
end

function llama_get_ctx_other(ctx)
    @ccall libllama.llama_get_ctx_other(ctx::Ptr{llama_context})::Ptr{llama_context}
end

function llama_get_sampled_token_ith(ctx, i)
    @ccall libllama.llama_get_sampled_token_ith(ctx::Ptr{llama_context}, i::int32_t)::llama_token
end

function llama_get_sampled_probs_ith(ctx, i)
    @ccall libllama.llama_get_sampled_probs_ith(ctx::Ptr{llama_context}, i::int32_t)::Ptr{Cfloat}
end

function llama_get_sampled_probs_count_ith(ctx, i)
    @ccall libllama.llama_get_sampled_probs_count_ith(ctx::Ptr{llama_context}, i::int32_t)::uint32_t
end

function llama_get_sampled_logits_ith(ctx, i)
    @ccall libllama.llama_get_sampled_logits_ith(ctx::Ptr{llama_context}, i::int32_t)::Ptr{Cfloat}
end

function llama_get_sampled_logits_count_ith(ctx, i)
    @ccall libllama.llama_get_sampled_logits_count_ith(ctx::Ptr{llama_context}, i::int32_t)::uint32_t
end

function llama_get_sampled_candidates_ith(ctx, i)
    @ccall libllama.llama_get_sampled_candidates_ith(ctx::Ptr{llama_context}, i::int32_t)::Ptr{llama_token}
end

function llama_get_sampled_candidates_count_ith(ctx, i)
    @ccall libllama.llama_get_sampled_candidates_count_ith(ctx::Ptr{llama_context}, i::int32_t)::uint32_t
end

function llama_vocab_get_text(vocab, token)
    @ccall libllama.llama_vocab_get_text(vocab::Ptr{llama_vocab}, token::llama_token)::Ptr{Cchar}
end

function llama_vocab_get_score(vocab, token)
    @ccall libllama.llama_vocab_get_score(vocab::Ptr{llama_vocab}, token::llama_token)::Cfloat
end

function llama_vocab_get_attr(vocab, token)
    @ccall libllama.llama_vocab_get_attr(vocab::Ptr{llama_vocab}, token::llama_token)::llama_token_attr
end

function llama_vocab_is_eog(vocab, token)
    @ccall libllama.llama_vocab_is_eog(vocab::Ptr{llama_vocab}, token::llama_token)::Bool
end

function llama_vocab_is_control(vocab, token)
    @ccall libllama.llama_vocab_is_control(vocab::Ptr{llama_vocab}, token::llama_token)::Bool
end

function llama_vocab_bos(vocab)
    @ccall libllama.llama_vocab_bos(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_eos(vocab)
    @ccall libllama.llama_vocab_eos(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_eot(vocab)
    @ccall libllama.llama_vocab_eot(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_sep(vocab)
    @ccall libllama.llama_vocab_sep(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_nl(vocab)
    @ccall libllama.llama_vocab_nl(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_pad(vocab)
    @ccall libllama.llama_vocab_pad(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_mask(vocab)
    @ccall libllama.llama_vocab_mask(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_get_add_bos(vocab)
    @ccall libllama.llama_vocab_get_add_bos(vocab::Ptr{llama_vocab})::Bool
end

function llama_vocab_get_add_eos(vocab)
    @ccall libllama.llama_vocab_get_add_eos(vocab::Ptr{llama_vocab})::Bool
end

function llama_vocab_get_add_sep(vocab)
    @ccall libllama.llama_vocab_get_add_sep(vocab::Ptr{llama_vocab})::Bool
end

function llama_vocab_get_suppress_tokens(vocab, n_suppress_tokens)
    @ccall libllama.llama_vocab_get_suppress_tokens(vocab::Ptr{llama_vocab}, n_suppress_tokens::Ptr{int32_t})::Ptr{llama_token}
end

function llama_vocab_fim_pre(vocab)
    @ccall libllama.llama_vocab_fim_pre(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_fim_suf(vocab)
    @ccall libllama.llama_vocab_fim_suf(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_fim_mid(vocab)
    @ccall libllama.llama_vocab_fim_mid(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_fim_pad(vocab)
    @ccall libllama.llama_vocab_fim_pad(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_fim_rep(vocab)
    @ccall libllama.llama_vocab_fim_rep(vocab::Ptr{llama_vocab})::llama_token
end

function llama_vocab_fim_sep(vocab)
    @ccall libllama.llama_vocab_fim_sep(vocab::Ptr{llama_vocab})::llama_token
end

function llama_tokenize(vocab, text, text_len, tokens, n_tokens_max, add_special, parse_special)
    @ccall libllama.llama_tokenize(vocab::Ptr{llama_vocab}, text::Ptr{Cchar}, text_len::int32_t, tokens::Ptr{llama_token}, n_tokens_max::int32_t, add_special::Bool, parse_special::Bool)::int32_t
end

function llama_token_to_piece(vocab, token, buf, length, lstrip, special)
    @ccall libllama.llama_token_to_piece(vocab::Ptr{llama_vocab}, token::llama_token, buf::Ptr{Cchar}, length::int32_t, lstrip::int32_t, special::Bool)::int32_t
end

function llama_detokenize(vocab, tokens, n_tokens, text, text_len_max, remove_special, unparse_special)
    @ccall libllama.llama_detokenize(vocab::Ptr{llama_vocab}, tokens::Ptr{llama_token}, n_tokens::int32_t, text::Ptr{Cchar}, text_len_max::int32_t, remove_special::Bool, unparse_special::Bool)::int32_t
end

function llama_chat_apply_template(tmpl, chat, n_msg, add_ass, buf, length)
    @ccall libllama.llama_chat_apply_template(tmpl::Ptr{Cchar}, chat::Ptr{llama_chat_message}, n_msg::size_t, add_ass::Bool, buf::Ptr{Cchar}, length::int32_t)::int32_t
end

function llama_chat_builtin_templates(output, len)
    @ccall libllama.llama_chat_builtin_templates(output::Ptr{Ptr{Cchar}}, len::size_t)::int32_t
end

mutable struct llama_sampler_data
    logits::Ptr{ggml_tensor}
    probs::Ptr{ggml_tensor}
    sampled::Ptr{ggml_tensor}
    candidates::Ptr{ggml_tensor}
    llama_sampler_data() = new()
end

function llama_set_sampler(ctx, seq_id, smpl)
    @ccall libllama.llama_set_sampler(ctx::Ptr{llama_context}, seq_id::llama_seq_id, smpl::Ptr{llama_sampler})::Bool
end

function llama_sampler_init(iface, ctx)
    @ccall libllama.llama_sampler_init(iface::Ptr{llama_sampler_i}, ctx::llama_sampler_context_t)::Ptr{llama_sampler}
end

function llama_sampler_name(smpl)
    @ccall libllama.llama_sampler_name(smpl::Ptr{llama_sampler})::Ptr{Cchar}
end

function llama_sampler_accept(smpl, token)
    @ccall libllama.llama_sampler_accept(smpl::Ptr{llama_sampler}, token::llama_token)::Cvoid
end

function llama_sampler_apply(smpl, cur_p)
    @ccall libllama.llama_sampler_apply(smpl::Ptr{llama_sampler}, cur_p::Ptr{llama_token_data_array})::Cvoid
end

function llama_sampler_reset(smpl)
    @ccall libllama.llama_sampler_reset(smpl::Ptr{llama_sampler})::Cvoid
end

function llama_sampler_clone(smpl)
    @ccall libllama.llama_sampler_clone(smpl::Ptr{llama_sampler})::Ptr{llama_sampler}
end

function llama_sampler_copy(src, dst)
    @ccall libllama.llama_sampler_copy(src::Ptr{llama_sampler}, dst::Ptr{llama_sampler})::Cvoid
end

function llama_sampler_free(smpl)
    @ccall libllama.llama_sampler_free(smpl::Ptr{llama_sampler})::Cvoid
end

function llama_sampler_chain_init(params)
    @ccall libllama.llama_sampler_chain_init(params::llama_sampler_chain_params)::Ptr{llama_sampler}
end

function llama_sampler_chain_add(chain, smpl)
    @ccall libllama.llama_sampler_chain_add(chain::Ptr{llama_sampler}, smpl::Ptr{llama_sampler})::Cvoid
end

function llama_sampler_chain_get(chain, i)
    @ccall libllama.llama_sampler_chain_get(chain::Ptr{llama_sampler}, i::int32_t)::Ptr{llama_sampler}
end

function llama_sampler_chain_n(chain)
    @ccall libllama.llama_sampler_chain_n(chain::Ptr{llama_sampler})::int32_t
end

function llama_sampler_chain_remove(chain, i)
    @ccall libllama.llama_sampler_chain_remove(chain::Ptr{llama_sampler}, i::int32_t)::Ptr{llama_sampler}
end

function llama_sampler_init_greedy()
    @ccall libllama.llama_sampler_init_greedy()::Ptr{llama_sampler}
end

function llama_sampler_init_dist(seed)
    @ccall libllama.llama_sampler_init_dist(seed::uint32_t)::Ptr{llama_sampler}
end

function llama_sampler_init_top_k(k)
    @ccall libllama.llama_sampler_init_top_k(k::int32_t)::Ptr{llama_sampler}
end

function llama_sampler_init_top_p(p, min_keep)
    @ccall libllama.llama_sampler_init_top_p(p::Cfloat, min_keep::size_t)::Ptr{llama_sampler}
end

function llama_sampler_init_min_p(p, min_keep)
    @ccall libllama.llama_sampler_init_min_p(p::Cfloat, min_keep::size_t)::Ptr{llama_sampler}
end

function llama_sampler_init_typical(p, min_keep)
    @ccall libllama.llama_sampler_init_typical(p::Cfloat, min_keep::size_t)::Ptr{llama_sampler}
end

function llama_sampler_init_temp(t)
    @ccall libllama.llama_sampler_init_temp(t::Cfloat)::Ptr{llama_sampler}
end

function llama_sampler_init_temp_ext(t, delta, exponent)
    @ccall libllama.llama_sampler_init_temp_ext(t::Cfloat, delta::Cfloat, exponent::Cfloat)::Ptr{llama_sampler}
end

function llama_sampler_init_xtc(p, t, min_keep, seed)
    @ccall libllama.llama_sampler_init_xtc(p::Cfloat, t::Cfloat, min_keep::size_t, seed::uint32_t)::Ptr{llama_sampler}
end

function llama_sampler_init_top_n_sigma(n)
    @ccall libllama.llama_sampler_init_top_n_sigma(n::Cfloat)::Ptr{llama_sampler}
end

function llama_sampler_init_mirostat(n_vocab, seed, tau, eta, m)
    @ccall libllama.llama_sampler_init_mirostat(n_vocab::int32_t, seed::uint32_t, tau::Cfloat, eta::Cfloat, m::int32_t)::Ptr{llama_sampler}
end

function llama_sampler_init_mirostat_v2(seed, tau, eta)
    @ccall libllama.llama_sampler_init_mirostat_v2(seed::uint32_t, tau::Cfloat, eta::Cfloat)::Ptr{llama_sampler}
end

function llama_sampler_init_grammar(vocab, grammar_str, grammar_root)
    @ccall libllama.llama_sampler_init_grammar(vocab::Ptr{llama_vocab}, grammar_str::Ptr{Cchar}, grammar_root::Ptr{Cchar})::Ptr{llama_sampler}
end

function llama_sampler_init_grammar_lazy_patterns(vocab, grammar_str, grammar_root, trigger_patterns, num_trigger_patterns, trigger_tokens, num_trigger_tokens)
    @ccall libllama.llama_sampler_init_grammar_lazy_patterns(vocab::Ptr{llama_vocab}, grammar_str::Ptr{Cchar}, grammar_root::Ptr{Cchar}, trigger_patterns::Ptr{Ptr{Cchar}}, num_trigger_patterns::size_t, trigger_tokens::Ptr{llama_token}, num_trigger_tokens::size_t)::Ptr{llama_sampler}
end

function llama_sampler_init_penalties(n_vocab, penalty_last_n, penalty_repeat, penalty_freq, penalty_present)
    @ccall libllama.llama_sampler_init_penalties(n_vocab::int32_t, penalty_last_n::int32_t, penalty_repeat::Cfloat, penalty_freq::Cfloat, penalty_present::Cfloat)::Ptr{llama_sampler}
end

function llama_sampler_init_dry(vocab, dry_multiplier, dry_base, dry_allowed_length, dry_penalty_last_n, seq_breakers, num_breakers)
    @ccall libllama.llama_sampler_init_dry(vocab::Ptr{llama_vocab}, dry_multiplier::Cfloat, dry_base::Cfloat, dry_allowed_length::int32_t, dry_penalty_last_n::int32_t, seq_breakers::Ptr{Ptr{Cchar}}, num_breakers::size_t)::Ptr{llama_sampler}
end

function llama_sampler_init_adaptive_p(target, decay, seed)
    @ccall libllama.llama_sampler_init_adaptive_p(target::Cfloat, decay::Cfloat, seed::uint32_t)::Ptr{llama_sampler}
end

function llama_sampler_init_logit_bias(n_vocab, n_logit_bias, logit_bias)
    @ccall libllama.llama_sampler_init_logit_bias(n_vocab::int32_t, n_logit_bias::int32_t, logit_bias::Ptr{llama_logit_bias})::Ptr{llama_sampler}
end

function llama_sampler_init_infill(vocab)
    @ccall libllama.llama_sampler_init_infill(vocab::Ptr{llama_vocab})::Ptr{llama_sampler}
end

function llama_sampler_get_seed(smpl)
    @ccall libllama.llama_sampler_get_seed(smpl::Ptr{llama_sampler})::uint32_t
end

function llama_sampler_sample(smpl, ctx, idx)
    @ccall libllama.llama_sampler_sample(smpl::Ptr{llama_sampler}, ctx::Ptr{llama_context}, idx::int32_t)::llama_token
end

function llama_split_path(split_path, maxlen, path_prefix, split_no, split_count)
    @ccall libllama.llama_split_path(split_path::Ptr{Cchar}, maxlen::size_t, path_prefix::Ptr{Cchar}, split_no::int32_t, split_count::int32_t)::int32_t
end

function llama_split_prefix(split_prefix, maxlen, split_path, split_no, split_count)
    @ccall libllama.llama_split_prefix(split_prefix::Ptr{Cchar}, maxlen::size_t, split_path::Ptr{Cchar}, split_no::int32_t, split_count::int32_t)::int32_t
end

function llama_print_system_info()
    @ccall libllama.llama_print_system_info()::Ptr{Cchar}
end

function llama_log_get(log_callback, user_data)
    @ccall libllama.llama_log_get(log_callback::Ptr{ggml_log_callback}, user_data::Ptr{Ptr{Cvoid}})::Cvoid
end

function llama_log_set(log_callback, user_data)
    @ccall libllama.llama_log_set(log_callback::ggml_log_callback, user_data::Ptr{Cvoid})::Cvoid
end

mutable struct llama_perf_context_data
    t_start_ms::Cdouble
    t_load_ms::Cdouble
    t_p_eval_ms::Cdouble
    t_eval_ms::Cdouble
    n_p_eval::int32_t
    n_eval::int32_t
    n_reused::int32_t
    n_reallocs_same::int32_t
    n_reallocs_diff::int32_t
    llama_perf_context_data() = new()
end

mutable struct llama_perf_sampler_data
    t_sample_ms::Cdouble
    n_sample::int32_t
    llama_perf_sampler_data() = new()
end

function llama_perf_context(ctx)
    @ccall libllama.llama_perf_context(ctx::Ptr{llama_context})::llama_perf_context_data
end

function llama_perf_context_print(ctx)
    @ccall libllama.llama_perf_context_print(ctx::Ptr{llama_context})::Cvoid
end

function llama_perf_context_reset(ctx)
    @ccall libllama.llama_perf_context_reset(ctx::Ptr{llama_context})::Cvoid
end

function llama_perf_sampler(chain)
    @ccall libllama.llama_perf_sampler(chain::Ptr{llama_sampler})::llama_perf_sampler_data
end

function llama_perf_sampler_print(chain)
    @ccall libllama.llama_perf_sampler_print(chain::Ptr{llama_sampler})::Cvoid
end

function llama_perf_sampler_reset(chain)
    @ccall libllama.llama_perf_sampler_reset(chain::Ptr{llama_sampler})::Cvoid
end

# typedef bool ( * llama_opt_param_filter ) ( const struct ggml_tensor * tensor , void * userdata )
const llama_opt_param_filter = Ptr{Cvoid}

function llama_opt_param_filter_all(tensor, userdata)
    @ccall libllama.llama_opt_param_filter_all(tensor::Ptr{ggml_tensor}, userdata::Ptr{Cvoid})::Bool
end

mutable struct llama_opt_params
    n_ctx_train::uint32_t
    param_filter::llama_opt_param_filter
    param_filter_ud::Ptr{Cvoid}
    get_opt_pars::ggml_opt_get_optimizer_params
    get_opt_pars_ud::Ptr{Cvoid}
    optimizer_type::ggml_opt_optimizer_type
    llama_opt_params() = new()
end

function llama_opt_init(lctx, model, lopt_params)
    @ccall libllama.llama_opt_init(lctx::Ptr{llama_context}, model::Ptr{llama_model}, lopt_params::llama_opt_params)::Cvoid
end

function llama_opt_epoch(lctx, dataset, result_train, result_eval, idata_split, callback_train, callback_eval)
    @ccall libllama.llama_opt_epoch(lctx::Ptr{llama_context}, dataset::ggml_opt_dataset_t, result_train::ggml_opt_result_t, result_eval::ggml_opt_result_t, idata_split::int64_t, callback_train::ggml_opt_epoch_callback, callback_eval::ggml_opt_epoch_callback)::Cvoid
end

const bool = Cuchar

const _true = 1

const _false = 0

# Skipping MacroDefinition: NULL ( ( void * ) 0 )

# Skipping MacroDefinition: GGML_BACKEND_API extern

const GGML_BACKEND_META_MAX_DEVICES = 16

# Skipping MacroDefinition: GGML_API extern

const GGML_FILE_MAGIC = 0x67676d6c

const GGML_FILE_VERSION = 2

const GGML_QNT_VERSION = 2

const GGML_QNT_VERSION_FACTOR = 1000

const GGML_MAX_DIMS = 4

const GGML_MAX_PARAMS = 2048

const GGML_MAX_SRC = 10

const GGML_MAX_N_THREADS = 512

const GGML_MAX_OP_PARAMS = 64

const GGML_MAX_NAME = 64

const GGML_DEFAULT_N_THREADS = 4

const GGML_DEFAULT_GRAPH_SIZE = 2048

const GGML_MEM_ALIGN = 16

const GGML_EXIT_SUCCESS = 0

const GGML_EXIT_ABORTED = 1

const GGML_ROPE_TYPE_NORMAL = 0

const GGML_ROPE_TYPE_NEOX = 2

const GGML_ROPE_TYPE_MROPE = 8

const GGML_ROPE_TYPE_VISION = 24

const GGML_ROPE_TYPE_IMROPE = 40

const GGML_MROPE_SECTIONS = 4

const GGML_NORETURN = Union{}

const GGML_N_TASKS_MAX = -1

const GGML_INTERNAL_OP_PARAMS = 8

const GGML_RESTRICT = restrict

const LLAMA_DEFAULT_SEED = 0xffffffff

const LLAMA_TOKEN_NULL = -1

const LLAMA_FILE_MAGIC_GGLA = Cuint(0x67676c61)

const LLAMA_FILE_MAGIC_GGSN = Cuint(0x6767736e)

const LLAMA_FILE_MAGIC_GGSQ = Cuint(0x67677371)

const LLAMA_STATE_SEQ_MAGIC = LLAMA_FILE_MAGIC_GGSQ

const LLAMA_STATE_SEQ_VERSION = 4

const LLAMA_STATE_SEQ_FLAGS_NONE = 0

const LLAMA_STATE_SEQ_FLAGS_SWA_ONLY = 1

const LLAMA_STATE_SEQ_FLAGS_PARTIAL_ONLY = 1

const LLAMA_STATE_SEQ_FLAGS_ON_DEVICE = 2

const LLAMA_DRY_MAX_SEQ_BREAKERS = 64

# exports
const PREFIXES = ["llama_", "ggml_"]
for name in names(@__MODULE__; all=true), prefix in PREFIXES
    if startswith(string(name), prefix)
        @eval export $name
    end
end

end # module
