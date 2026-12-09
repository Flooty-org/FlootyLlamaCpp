#!/usr/bin/env julia

# Clang.jl-based binding generator for llama.cpp
# Generates LibLlama.jl from llama.h header with JLL-style library loading

using Downloads
using Clang
using Clang.Generators
using Clang_jll
using Pkg.Artifacts

const LLAMA_VERSION = "b12970"   # llama.cpp 1.1.0-dev, commit 2d4f84836 (build 12970)
const LLAMA_REPO = "ggml-org/llama.cpp"
const GGML_REPO = "ggml-org/ggml"
const GGML_VERSION = "v1.1.1"    # ggml version shipped with llama.cpp b12970
const GEN_DIR = @__DIR__
const ROOT_DIR = dirname(GEN_DIR)
const SRC_DIR = joinpath(ROOT_DIR, "src")
const INCLUDE_DIR = joinpath(GEN_DIR, "include")

"""
    download_headers()

Download llama.cpp and ggml headers from GitHub.
"""
function download_headers()
    mkpath(INCLUDE_DIR)

    # Download llama.h from llama.cpp repo
    llama_url = "https://raw.githubusercontent.com/$(LLAMA_REPO)/$(LLAMA_VERSION)/include/llama.h"
    llama_path = joinpath(INCLUDE_DIR, "llama.h")

    if !isfile(llama_path)
        println("Downloading: llama.h")
        Downloads.download(llama_url, llama_path)
        println("  Saved to: $(llama_path)")
    else
        println("Header exists: llama.h")
    end

    # Download ggml headers from ggml repo
    ggml_headers = ["ggml.h", "ggml-backend.h", "ggml-cpu.h", "ggml-alloc.h"]
    for header in ggml_headers
        url = "https://raw.githubusercontent.com/$(GGML_REPO)/$(GGML_VERSION)/include/$(header)"
        output_path = joinpath(INCLUDE_DIR, header)

        if !isfile(output_path)
            println("Downloading: $(header)")
            try
                Downloads.download(url, output_path)
                println("  Saved to: $(output_path)")
            catch e
                @warn "Failed to download $(header)" exception=e
            end
        else
            println("Header exists: $(header)")
        end
    end

    return INCLUDE_DIR
end

"""
    get_system_include_paths()

Get system include paths for finding standard headers like stdbool.h
"""
function get_system_include_paths()
    args = String[]

    # Add Clang_jll include path for standard headers when the JLL exposes one.
    if isdefined(Clang_jll, :artifact_dir)
        clang_include = normpath(Clang_jll.artifact_dir, "include")
        if isdir(clang_include)
            push!(args, "-I$(clang_include)")
        end
    end

    # On Windows, try to find MSVC or Windows SDK headers
    if Sys.iswindows()
        # Common Windows SDK paths
        win_sdk_paths = [
            "C:/Program Files (x86)/Windows Kits/10/Include/10.0.22621.0/ucrt",
            "C:/Program Files (x86)/Windows Kits/10/Include/10.0.22000.0/ucrt",
            "C:/Program Files (x86)/Windows Kits/10/Include/10.0.19041.0/ucrt",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.40.33807/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.39.33519/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.38.33130/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.37.32822/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.36.32532/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.35.32215/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Community/VC/Tools/MSVC/14.34.31933/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Enterprise/VC/Tools/MSVC/14.40.33807/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Enterprise/VC/Tools/MSVC/14.39.33519/include",
            "C:/Program Files/Microsoft Visual Studio/2022/Enterprise/VC/Tools/MSVC/14.38.33130/include",
        ]

        for path in win_sdk_paths
            if isdir(path)
                push!(args, "-I$(path)")
                break  # Found one, that's enough
            end
        end
    end

    try
        includedir = readchomp(`clang -print-file-name=include`)
        if isdir(includedir)
            push!(args, "-I$(includedir)")
        end
    catch
    end

    return args
end



function sanitize_generated_bindings(path)
    text = read(path, String)
    first_macro = findfirst("const INT64_MAX =", text)
    first_ggml = findfirst("# Skipping MacroDefinition: GGML_BACKEND_API extern", text)
    if first_macro !== nothing && first_ggml !== nothing && first(first_macro) < first(first_ggml)
        text = text[1:first(first_macro)-1] * text[first(first_ggml):end]
        write(path, text)
    end
end

"""
    generate_bindings()

Generate Julia bindings using Clang.jl.
"""
function generate_bindings()
    # Download headers first
    include_dir = download_headers()

    # Find all header files
    header_files = String[]
    for file in readdir(include_dir)
        if endswith(file, ".h")
            push!(header_files, joinpath(include_dir, file))
        end
    end

    isempty(header_files) && error("No headers found in $(include_dir)")

    println("\nGenerating bindings from headers:")
    for h in header_files
        println("  - $(basename(h))")
    end

    output_file = joinpath(SRC_DIR, "LibLlama.jl")

    # Load options from generator.toml
    options = load_options(joinpath(GEN_DIR, "generator.toml"))

    # Build compiler arguments
    args = String[]

    # Add include directories - local headers first to override system
    push!(args, "-I$(joinpath(GEN_DIR, "compat"))")
    push!(args, "-I$(include_dir)")
    # Clang/resource and platform SDK includes are still needed for stdbool.h etc.
    append!(args, get_system_include_paths())

    # Define macros to help parsing
    push!(args, "-D__STDC_LIMIT_MACROS")
    push!(args, "-D__STDC_CONSTANT_MACROS")
    push!(args, "-D__STDC_FORMAT_MACROS")

    # Define API macros as empty (they're for dllexport/dllimport)
    push!(args, "-DLLAMA_API=")
    push!(args, "-DLLAMA_CALL=")
    push!(args, "-DGGML_API=")
    push!(args, "-DGGML_CALL=")
    push!(args, "-DGGML_BACKEND_API=")
    push!(args, "-DGGML_ATTRIBUTE_FORMAT(...)=")

    # Platform-specific defines
    if Sys.iswindows()
        push!(args, "-D_WIN32")
        push!(args, "-D_WIN64")
        push!(args, "-D_WINDOWS")
        push!(args, "-D_CRT_SECURE_NO_WARNINGS")
        push!(args, "-D_CRT_NONSTDC_NO_DEPRECATE")
    elseif Sys.islinux()
        push!(args, "-D__linux__")
        push!(args, "-D_GNU_SOURCE")
    elseif Sys.isapple()
        push!(args, "-D__APPLE__")
        push!(args, "-D_DARWIN_C_SOURCE")
    end

    # C standard
    push!(args, "-std=c11")

    # Disable warnings that might cause issues
    push!(args, "-Wno-macro-redefined")
    push!(args, "-Wno-pragma-once-outside-header")
    push!(args, "-Wno-ignored-attributes")
    push!(args, "-Wno-incompatible-pointer-types")
    push!(args, "-Wno-unknown-pragmas")
    push!(args, "-Wno-unused-command-line-argument")

    # Use local minimal headers instead of system headers
    # This avoids parsing complex system headers that Clang.jl can't handle
    push!(args, "-nostdinc")
    push!(args, "-nostdinc++")

    println("\nCompiler arguments:")
    for arg in args
        println("  $(arg)")
    end

    println("\nCreating generator context...")
    ctx = create_context(header_files, args, options)

    println("Building bindings (code gen)...")
    build!(ctx, BUILDSTAGE_NO_PRINTING)
    build!(ctx, BUILDSTAGE_PRINTING_ONLY)
    sanitize_generated_bindings(output_file)

    println("\n✓ Bindings generated successfully!")
    println("  Output: $(output_file)")

    return output_file
end

# Main execution - no post-processing needed, Clang.jl handles everything
println("FlootyLlamaCpp Binding Generator")
println("================================")
println("Version: $(LLAMA_VERSION)")
println("")

try
    output_file = generate_bindings()

    println("\n" * "="^60)
    println("\n================================")
    println("Success! Bindings written to:")
    println("  $(output_file)")
    println("\nNext steps:")
    println("1. Review the generated bindings in src/LibLlama.jl")
    println("2. Update FlootyLlamaCpp.jl to use the new bindings")
    println("3. Test with: julia --project -e \"using FlootyLlamaCpp; FlootyLlamaCpp.init_backend()\"")
catch e
    println("\n✗ Error generating bindings:")
    println(e)
    @error "Exception details" exception=(e, catch_backtrace())
    exit(1)
end
