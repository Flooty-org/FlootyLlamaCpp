using Downloads
using Tar, SHA, Inflate

const LLAMA_VERSION = "b7992"
const BASE_URL = "https://github.com/ggml-org/llama.cpp/releases/download/$(LLAMA_VERSION)"

const KERNELS = ["linux", "macos", "windows"]
const ARCHS = ["aarch64", "x86_64"]

function get_archive_name(kernel, arch)
    if kernel == "linux" && arch == "x86_64"
        return "llama-$(LLAMA_VERSION)-bin-ubuntu-x64"
    elseif kernel == "macos" && arch == "x86_64"
        return "llama-$(LLAMA_VERSION)-bin-macos-x64"
    elseif kernel == "macos" && arch == "aarch64"
        return "llama-$(LLAMA_VERSION)-bin-macos-arm64"
    elseif kernel == "windows" && arch == "x86_64"
        return "llama-$(LLAMA_VERSION)-bin-win-cpu-x64"
    else
        return nothing
    end
end

function get_lib_name(kernel)
    if kernel == "windows"
        return "llama.dll"
    elseif kernel == "macos"
        return "libllama.dylib"
    else
        return "libllama.so"
    end
end

function get_lib_ext(kernel)
    if kernel == "windows"
        return ".dll"
    elseif kernel == "macos"
        return ".dylib"
    else
        return ".so"
    end
end

function generate_artifacts()
    for kernel in KERNELS
        for arch in ARCHS
            archive_name = get_archive_name(kernel, arch)
            archive_name === nothing && continue

            releasefile = kernel == "windows" ? "$(archive_name).zip" : "$(archive_name).tar.gz"
            tarfile = "llama_cpp.$(LLAMA_VERSION).$(arch)-$(kernel).tar.gz"

            isfile(tarfile) && (println("Skipping $tarfile"); continue)

            try
                url = "$(BASE_URL)/$(releasefile)"
                println("Downloading: $url")
                Downloads.download(url, releasefile)

                # Extract
                rm("extract_$(arch)_$(kernel)", force=true, recursive=true)
                mkdir("extract_$(arch)_$(kernel)")

                if endswith(releasefile, ".zip")
                    run(`unzip -q $(releasefile) -d extract_$(arch)_$(kernel)`)
                else
                    run(`tar -xzf $(releasefile) -C extract_$(arch)_$(kernel)`)
                end

                # Build directory with JLL structure
                build_dir = "build_$(arch)_$(kernel)"
                rm(build_dir, force=true, recursive=true)
                mkpath(joinpath(build_dir, "lib"))

                # Find and copy libraries
                lib_name = get_lib_name(kernel)
                lib_ext = get_lib_ext(kernel)

                for (root, dirs, files) in walkdir("extract_$(arch)_$(kernel)")
                    for file in files
                        full_path = joinpath(root, file)
                        # Skip symlinks - only copy actual files
                        islink(full_path) && continue
                        if endswith(lowercase(file), lib_ext)
                            # Copy ALL libraries (llama, ggml, and backends)
                            cp(full_path, joinpath(build_dir, "lib", file), force=true)
                        end
                    end
                end

                # Create symlinks for all libraries (unversioned and versioned names)
                if kernel != "windows"
                    lib_dir = joinpath(build_dir, "lib")
                    ext = kernel == "macos" ? "dylib" : "so"
                    for file in readdir(lib_dir)
                        # Skip if not a file or is a symlink
                        full_path = joinpath(lib_dir, file)
                        isfile(full_path) || continue
                        islink(full_path) && continue
                        # Match pattern: libNAME.X.Y.Z.ext
                        m = match(Regex("^(lib[^.]+)\\.(\\d+)\\..*\\.$(ext)\$"), file)
                        if m !== nothing
                            lib_name = m.captures[1]  # e.g., "libllama"
                            major_ver = m.captures[2]  # e.g., "0"
                            # Create unversioned symlink: libllama.ext -> libllama.X.Y.Z.ext
                            unversioned = "$(lib_name).$(ext)"
                            if !isfile(joinpath(lib_dir, unversioned)) && !islink(joinpath(lib_dir, unversioned))
                                symlink(file, joinpath(lib_dir, unversioned))
                            end
                            # Create versioned symlink: libllama.X.ext -> libllama.X.Y.Z.ext
                            versioned = "$(lib_name).$(major_ver).$(ext)"
                            if !isfile(joinpath(lib_dir, versioned)) && !islink(joinpath(lib_dir, versioned))
                                symlink(file, joinpath(lib_dir, versioned))
                            end
                        end
                    end
                end

                # Create tarball
                println("Creating $tarfile")
                run(`tar -C $(build_dir) -czf $(tarfile) .`)

                # Cleanup
                rm(build_dir, recursive=true)
                rm("extract_$(arch)_$(kernel)", recursive=true)
                rm(releasefile)

                println("Generated $tarfile")

            catch e
                println("Error for $(kernel)-$(arch): $e")
            end
        end
    end
end

function write_artifacts_toml()
    io = IOBuffer()

    for kernel in KERNELS
        for arch in ARCHS
            archive_name = get_archive_name(kernel, arch)
            archive_name === nothing && continue

            tarfile = "llama_cpp.$(LLAMA_VERSION).$(arch)-$(kernel).tar.gz"
            isfile(tarfile) || continue

            sha256_val = bytes2hex(open(sha256, tarfile))
            sha1_val = Tar.tree_hash(IOBuffer(inflate_gzip(tarfile)))

            abs_path = abspath(tarfile)
            file_url = "file://$(replace(abs_path, "\\" => "/"))"

            write(io, """
[[llama_cpp]]
arch = "$(arch)"
git-tree-sha1 = "$(sha1_val)"
os = "$(kernel)"
lazy = true

    [[llama_cpp.download]]
    sha256 = "$(sha256_val)"
    url = "$(file_url)"

""")

            println("Processed $tarfile")
        end
    end

    seek(io, 0)
    root_dir = dirname(@__DIR__)
    artifacts_path = joinpath(root_dir, "Artifacts.toml")
    write(artifacts_path, read(io, String))
    println("\nArtifacts.toml written to: $(artifacts_path)")
end

println("Generating llama.cpp artifacts...")
println("Version: $(LLAMA_VERSION)")
println()

generate_artifacts()

println()
println("Writing Artifacts.toml...")
write_artifacts_toml()

println()
println("Done!")
