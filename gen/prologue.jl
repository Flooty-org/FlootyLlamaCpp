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
