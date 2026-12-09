#!/usr/bin/env julia

# Rebuilds the *release-binary* artifacts for all platforms.
# NOTE: the aarch64-linux artifact is built locally from llama.cpp b12970
# (commit 2d4f84836) and must not be replaced by the
# upstream release tarball (higher GLIBC requirement). Re-run only after
# restoring that entry in Artifacts.toml.

using Downloads
using Pkg
using Pkg.GitTools
using SHA
using TOML

const VERSION = get(ENV, "LLAMA_VERSION", "b12970")
const REPO = "ggml-org/llama.cpp"
const ROOT = normpath(joinpath(@__DIR__, ".."))
const DOWNLOAD_DIR = joinpath(@__DIR__, "downloads")
const WORK_DIR = joinpath(@__DIR__, "work")
const OUT_DIR = joinpath(ROOT, "gen")
const ARTIFACTS_TOML = joinpath(ROOT, "Artifacts.toml")

const ASSETS = [
    (os = "linux", arch = "x86_64", kind = :tar,
     asset = "llama-$VERSION-bin-ubuntu-x64.tar.gz"),
    (os = "linux", arch = "aarch64", kind = :tar,
     asset = "llama-$VERSION-bin-ubuntu-arm64.tar.gz"),
    (os = "macos", arch = "aarch64", kind = :tar,
     asset = "llama-$VERSION-bin-macos-arm64.tar.gz"),
    (os = "macos", arch = "x86_64", kind = :tar,
     asset = "llama-$VERSION-bin-macos-x64.tar.gz"),
    (os = "windows", arch = "x86_64", kind = :zip,
     asset = "llama-$VERSION-bin-win-cpu-x64.zip"),
]

asset_url(name) = "https://github.com/$REPO/releases/download/$VERSION/$name"

is_library(name) = occursin(r"\.(dylib|so(\.\d+)*|dll)$", name)

is_executable(name) =
    !is_library(name) &&
    !occursin(r"\.(txt|md|json)$", name) &&
    !startswith(name, ".") &&
    !startswith(name, "._") &&
    !isempty(name)

function clean_dir(path)
    isdir(path) && rm(path; recursive = true, force = true)
    mkpath(path)
    return path
end

function download_asset(asset::String, kind::Symbol)
    mkpath(DOWNLOAD_DIR)
    dest = joinpath(DOWNLOAD_DIR, asset)
    isfile(dest) && return dest
    println("Downloading $asset")
    Downloads.download(asset_url(asset), dest)
    return dest
end

function extract_asset(path::AbstractString, dest::AbstractString, kind::Symbol)
    clean_dir(dest)
    if kind === :tar
        run(pipeline(`tar -xzf $path -C $dest`))
    else
        run(pipeline(`unzip -q -o $path -d $dest`))
    end
    entries = filter(readdir(dest)) do e
        !startswith(e, ".") && !startswith(e, "._")
    end
    length(entries) == 1 && isdir(joinpath(dest, entries[1])) &&
        return joinpath(dest, entries[1])
    return dest
end

function stage_package(root::AbstractString, dest::AbstractString; windows::Bool)
    clean_dir(dest)
    libdir = mkpath(joinpath(dest, "lib"))
    bindir = mkpath(joinpath(dest, "bin"))
    for entry in readdir(root)
        (startswith(entry, "._") || entry == ".DS_Store") && continue
        src = joinpath(root, entry)
        isfile(src) || continue
        if is_library(entry)
            cp(src, joinpath(libdir, entry); force = true)
        elseif is_executable(entry)
            cp(src, joinpath(bindir, entry); force = true)
        end
    end
    if windows
        for f in readdir(libdir)
            cp(joinpath(libdir, f), joinpath(bindir, f); force = true)
        end
    else
        for f in readdir(libdir)
            link = joinpath(bindir, f)
            isfile(link) || islink(link) || symlink(joinpath("..", "lib", f), link)
        end
    end
    return dest
end

function package_artifact(stage::AbstractString, os::String, arch::String)
    tarball = joinpath(OUT_DIR, "llama_cpp.$VERSION.$arch-$os.tar.gz")
    isfile(tarball) && rm(tarball)
    run(pipeline(addenv(`tar -czf $tarball -C $stage .`, "COPYFILE_DISABLE" => "1")))
    tree = bytes2hex(GitTools.tree_hash(stage))
    check = mktempdir()
    run(pipeline(`tar -xzf $tarball -C $check`))
    packed = bytes2hex(GitTools.tree_hash(check))
    tree == packed || error("tarball tree hash $packed does not match staging tree $tree")
    sha = open(SHA.sha256, tarball) |> bytes2hex
    return (tarball = tarball, tree = tree, sha = sha)
end

function write_artifacts_toml(results)
    entries = Any[]
    for r in results
        push!(entries, Dict(
            "os" => r.os,
            "arch" => r.arch,
            "git-tree-sha1" => r.tree,
            "lazy" => true,
            "download" => [Dict(
                "url" => "file://" * r.tarball,
                "sha256" => r.sha,
            )],
        ))
    end
    data = Dict("llama_cpp" => entries)
    open(ARTIFACTS_TOML, "w") do io
        TOML.print(io, data; sorted = false)
    end
    println("Wrote $ARTIFACTS_TOML")
end

function install_local(artifacts)
    for a in artifacts
        matches = (Sys.iswindows() && a.os == "windows") ||
                  (Sys.isapple() && a.os == "macos") ||
                  (Sys.islinux() && a.os == "linux")
        matches || continue
        arch = Sys.ARCH === :aarch64 ? "aarch64" : "x86_64"
        arch == a.arch || continue
        println("Installing local artifact for $(a.arch)-$(a.os)")
        hash = Base.SHA1(hex2bytes(a.tree))
        Pkg.Artifacts.download_artifact(
            hash,
            "file://" * a.tarball,
            a.sha;
            verbose = false,
        )
        Pkg.Artifacts.artifact_path(hash) === nothing &&
            error("failed to install artifact $(a.tree)")
    end
end

function main()
    mkpath(OUT_DIR)
    mkpath(WORK_DIR)
    results = NamedTuple[]
    for spec in ASSETS
        println("\n=== $(spec.arch)-$(spec.os) ===")
        path = download_asset(spec.asset, spec.kind)
        work = extract_asset(path, joinpath(WORK_DIR, "$(spec.arch)-$(spec.os)"), spec.kind)
        stage = stage_package(work, joinpath(WORK_DIR, "$(spec.arch)-$(spec.os)", "package");
                              windows = spec.os == "windows")
        result = package_artifact(stage, spec.os, spec.arch)
        println("tree: $(result.tree)")
        println("sha256: $(result.sha)")
        push!(results, merge(spec, result))
    end
    write_artifacts_toml(results)
    install_local(results)
    println("\nDone. llama.cpp $VERSION artifacts updated.")
end

main()
