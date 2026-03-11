# Artifact Preparation for FlootyLlamaCpp

This directory contains scripts to prepare llama.cpp binaries as tar.gz artifacts for local use.

## Quick Start

Run the preparation script:

```bash
cd deps
julia prepare_artifacts.jl
```

This will:
1. Download llama.cpp binaries from GitHub releases
2. Repackage them as tar.gz files
3. Place them in `../artifacts/` directory
4. Update `../Artifacts.toml` with local file:// URLs

## Output Structure

After running, you'll have:

```
FlootyLlamaCpp/
├── artifacts/
│   ├── llama-b7988-win-x64.tar.gz
│   ├── llama-b7988-win-cuda13.1-x64.tar.gz
│   ├── llama-b7988-linux-x64.tar.gz
│   ├── llama-b7988-macos-arm64.tar.gz
│   └── llama-b7988-macos-x64.tar.gz
└── Artifacts.toml  # Updated with local paths
```

## Manual Steps

If you prefer to manually prepare artifacts:

1. Download binaries from https://github.com/ggml-org/llama.cpp/releases
2. Extract and repackage as tar.gz:

```bash
# Example for Windows
mkdir -p llama_package/bin llama_package/lib
unzip llama-b7988-bin-win-x64.zip -d llama_package/bin/
tar -czf llama-b7988-win-x64.tar.gz -C llama_package .

# Place in artifacts directory
mv llama-b7988-win-x64.tar.gz ../artifacts/
```

3. Compute SHA256:
```julia
using SHA
sha256 = bytes2hex(open(sha256, "artifacts/llama-b7988-win-x64.tar.gz"))
```

4. Update Artifacts.toml with the SHA256 and local file:// URL

## Distribution

To share with others, upload the tarballs to:
- GitHub releases
- S3 bucket
- Any HTTP server

Then update Artifacts.toml URLs from `file://` to `https://`.

## Platform Support

| Platform | Artifact Name |
|----------|---------------|
| Windows x64 | llama_cpp_windows |
| Windows x64 CUDA | llama_cpp_windows_cuda |
| Linux x64 | llama_cpp_linux |
| macOS ARM64 | llama_cpp_macos_arm64 |
| macOS x64 | llama_cpp_macos_x64 |