# Simple HTTP server example using FlootyLlamaCpp
# Similar to llama-server but simplified

using FlootyLlamaCpp
using Sockets
using JSON3

# Simple HTTP server without external dependencies
# This is a basic implementation for demonstration

struct ServerConfig
    host::String
    port::Int
    model_path::String
    n_ctx::Int
    n_batch::Int
    n_gpu_layers::Int
end

function ServerConfig(;
    host="0.0.0.0",
    port=8080,
    model_path="",
    n_ctx=4096,
    n_batch=512,
    n_gpu_layers=0
)
    ServerConfig(host, port, model_path, n_ctx, n_batch, n_gpu_layers)
end

mutable struct ServerState
    model::Union{FlootyLlamaCpp.LLamaModel, Nothing}
    ctx::Union{FlootyLlamaCpp.LLamaContext, Nothing}
    config::ServerConfig
    running::Bool

    ServerState(config::ServerConfig) = new(nothing, nothing, config, false)
end

"""
    parse_http_request(conn::TCPSocket)

Parse a simple HTTP request from the socket.
Returns (method, path, headers, body)
"""
function parse_http_request(conn::TCPSocket)
    # Read the request line
    request_line = readline(conn)
    parts = split(request_line)
    length(parts) < 2 && return ("GET", "/", Dict{String,String}(), "")

    method = parts[1]
    path = parts[2]

    # Parse headers
    headers = Dict{String,String}()
    while true
        line = readline(conn)
        isempty(line) && break
        if occursin(":", line)
            key, val = split(line, ":", limit=2)
            headers[strip(lowercase(key))] = strip(val)
        end
    end

    # Read body if present
    body = ""
    if haskey(headers, "content-length")
        content_length = parse(Int, headers["content-length"])
        if content_length > 0
            body_bytes = read(conn, content_length)
            body = String(body_bytes)
        end
    end

    return (method, path, headers, body)
end

"""
    send_http_response(conn::TCPSocket, status_code::Int, content::String, content_type="application/json")

Send an HTTP response.
"""
function send_http_response(conn::TCPSocket, status_code::Int, content::String, content_type="application/json")
    status_text = status_code == 200 ? "OK" :
                  status_code == 404 ? "Not Found" :
                  status_code == 400 ? "Bad Request" :
                  status_code == 500 ? "Internal Server Error" : "Unknown"

    response = "HTTP/1.1 $status_code $status_text\r\n" *
               "Content-Type: $content_type\r\n" *
               "Content-Length: $(sizeof(content))\r\n" *
               "Connection: close\r\n" *
               "\r\n" *
               content

    write(conn, response)
end

"""
    handle_health(state::ServerState)

Health check endpoint.
"""
function handle_health(state::ServerState)
    health = Dict(
        "status" => "healthy",
        "model_loaded" => state.model !== nothing,
        "timestamp" => string(Dates.now())
    )
    return JSON3.write(health)
end

"""
    handle_completions(state::ServerState, request_body::String)

Handle text completion request.
"""
function handle_completions(state::ServerState, request_body::String)
    state.model === nothing && error("Model not loaded")
    state.ctx === nothing && error("Context not created")

    # Parse request
    req = JSON3.read(request_body)

    prompt = get(req, :prompt, "")
    max_tokens = get(req, :max_tokens, 128)
    temperature = Float32(get(req, :temperature, 0.8))
    top_p = Float32(get(req, :top_p, 0.9))
    top_k = get(req, :top_k, 40)
    stream = get(req, :stream, false)

    isempty(prompt) && error("Empty prompt")

    # Create sampler
    temp_sampler = FlootyLlamaCpp.sampler_temperature(temperature)
    top_k_sampler = FlootyLlamaCpp.sampler_top_k(Int32(top_k))
    top_p_sampler = FlootyLlamaCpp.sampler_top_p(top_p)
    dist_sampler = FlootyLlamaCpp.sampler_dist(UInt32(rand(1:1000000)))

    sampler = FlootyLlamaCpp.sampler_chain([
        temp_sampler, top_k_sampler, top_p_sampler, dist_sampler
    ])

    # Generate
    generated_text = FlootyLlamaCpp.generate(
        state.ctx, prompt;
        n_predict=Int32(max_tokens),
        sampler=sampler
    )

    # Build response
    response = Dict(
        "id" => "cmpl-$(randstring(10))",
        "object" => "text_completion",
        "created" => Int(time()),
        "model" => basename(state.config.model_path),
        "choices" => [
            Dict(
                "text" => generated_text,
                "index" => 0,
                "logprobs" => nothing,
                "finish_reason" => "stop"
            )
        ],
        "usage" => Dict(
            "prompt_tokens" => length(FlootyLlamaCpp.tokenize(state.model, prompt)),
            "completion_tokens" => length(FlootyLlamaCpp.tokenize(state.model, generated_text)),
            "total_tokens" => 0
        )
    )
    response["usage"]["total_tokens"] = response["usage"]["prompt_tokens"] + response["usage"]["completion_tokens"]

    return JSON3.write(response)
end

"""
    handle_chat_completions(state::ServerState, request_body::String)

Handle chat completion request.
"""
function handle_chat_completions(state::ServerState, request_body::String)
    state.model === nothing && error("Model not loaded")
    state.ctx === nothing && error("Context not created")

    # Parse request
    req = JSON3.read(request_body)

    messages = get(req, :messages, [])
    max_tokens = get(req, :max_tokens, 128)
    temperature = Float32(get(req, :temperature, 0.8))
    top_p = Float32(get(req, :top_p, 0.9))
    top_k = get(req, :top_k, 40)

    isempty(messages) && error("Empty messages")

    # Convert to ChatMessage format
    chat_messages = FlootyLlamaCpp.ChatMessage[]
    for msg in messages
        role = get(msg, :role, "user")
        content = get(msg, :content, "")
        push!(chat_messages, FlootyLlamaCpp.ChatMessage(role, content))
    end

    # Apply chat template
    prompt = try
        FlootyLlamaCpp.apply_chat_template(state.model, chat_messages; add_generation_prompt=true)
    catch e
        # Fallback
        join(["$(m.role): $(m.content)\\n" for m in chat_messages], "") * "assistant:"
    end

    # Create sampler
    temp_sampler = FlootyLlamaCpp.sampler_temperature(temperature)
    top_k_sampler = FlootyLlamaCpp.sampler_top_k(Int32(top_k))
    top_p_sampler = FlootyLlamaCpp.sampler_top_p(top_p)
    dist_sampler = FlootyLlamaCpp.sampler_dist(UInt32(rand(1:1000000)))

    sampler = FlootyLlamaCpp.sampler_chain([
        temp_sampler, top_k_sampler, top_p_sampler, dist_sampler
    ])

    # Generate
    generated_text = FlootyLlamaCpp.generate(
        state.ctx, prompt;
        n_predict=Int32(max_tokens),
        sampler=sampler
    )

    # Build response
    response = Dict(
        "id" => "chatcmpl-$(randstring(10))",
        "object" => "chat.completion",
        "created" => Int(time()),
        "model" => basename(state.config.model_path),
        "choices" => [
            Dict(
                "index" => 0,
                "message" => Dict(
                    "role" => "assistant",
                    "content" => generated_text
                ),
                "finish_reason" => "stop"
            )
        ],
        "usage" => Dict(
            "prompt_tokens" => length(FlootyLlamaCpp.tokenize(state.model, prompt)),
            "completion_tokens" => length(FlootyLlamaCpp.tokenize(state.model, generated_text)),
            "total_tokens" => 0
        )
    )
    response["usage"]["total_tokens"] = response["usage"]["prompt_tokens"] + response["usage"]["completion_tokens"]

    return JSON3.write(response)
end

"""
Handle a single client connection.
"""
function handle_client(server::ServerState, conn::TCPSocket)
    try
        method, path, headers, body = parse_http_request(conn)

        @info "[$method $path]"

        response_body = ""
        status_code = 200

        try
            if method == "GET" && path == "/health"
                response_body = handle_health(server)

            elseif method == "POST" && path == "/v1/completions"
                response_body = handle_completions(server, body)

            elseif method == "POST" && path == "/v1/chat/completions"
                response_body = handle_chat_completions(server, body)

            elseif method == "GET" && path == "/"
                response_body = JSON3.write(Dict(
                    "status" => "running",
                    "model" => basename(server.config.model_path),
                    "endpoints" => ["/v1/completions", "/v1/chat/completions", "/health"]
                ))

            else
                status_code = 404
                response_body = JSON3.write(Dict(
                    "error" => "Not found",
                    "path" => path
                ))
            end

        catch e
            @error "Error handling request: $e"
            status_code = 500
            response_body = JSON3.write(Dict(
                "error" => string(e)
            ))
        end

        send_http_response(conn, status_code, response_body)

    catch e
        @error "Error parsing request: $e"
    finally
        close(conn)
    end
end

"""
    run_server(config::ServerConfig)

Run the HTTP server.
"""
function run_server(config::ServerConfig)
    # Initialize backend
    @info "Initializing FlootyLlamaCpp..."
    FlootyLlamaCpp.init_backend()

    # Load model
    @info "Loading model: $(config.model_path)"
    model = FlootyLlamaCpp.load_model(
        config.model_path;
        n_gpu_layers=config.n_gpu_layers
    )

    # Create context
    @info "Creating context..."
    ctx = FlootyLlamaCpp.create_context(
        model;
        n_ctx=config.n_ctx,
        n_batch=config.n_batch
    )

    # Initialize server state
    server = ServerState(config)
    server.model = model
    server.ctx = ctx
    server.running = true

    # Start listening
    @info "Starting server on $(config.host):$(config.port)"
    server_socket = listen(IPv4(config.host), config.port)

    @info "Server ready! Available endpoints:"
    @info "  POST http://$(config.host):$(config.port)/v1/completions"
    @info "  POST http://$(config.host):$(config.port)/v1/chat/completions"
    @info "  GET  http://$(config.host):$(config.port)/health"
    @info "Press Ctrl+C to stop"

    try
        while server.running
            conn = accept(server_socket)
            @async handle_client(server, conn)
        end
    catch e
        if isa(e, InterruptException)
            @info "Shutting down server..."
        else
            rethrow(e)
        end
    finally
        close(server_socket)
        FlootyLlamaCpp.free_backend()
        @info "Server stopped"
    end
end

# Main entry point
function main()
    if length(ARGS) < 1
        println("Usage: julia simple_server.jl <model.gguf> [port] [n_gpu_layers]")
        println("")
        println("Examples:")
        println("  julia simple_server.jl models/model.gguf")
        println("  julia simple_server.jl models/model.gguf 8080")
        println("  julia simple_server.jl models/model.gguf 8080 35")
        exit(1)
    end

    model_path = ARGS[1]
    port = length(ARGS) >= 2 ? parse(Int, ARGS[2]) : 8080
    n_gpu_layers = length(ARGS) >= 3 ? parse(Int, ARGS[3]) : 0

    config = ServerConfig(;
        host="0.0.0.0",
        port=port,
        model_path=model_path,
        n_ctx=4096,
        n_batch=512,
        n_gpu_layers=n_gpu_layers
    )

    run_server(config)
end

# Run if executed directly
if abspath(PROGRAM_FILE) == @__FILE__
    using Dates
    main()
end
```

 Now let me create a README file to document the package: <|tool_calls_section_begin|> <|tool_call_begin|> functions.edit_file:25 <|tool_call_argument_begin|> {"display_description": "Create README with documentation", "path": "FlootyLlamaCpp/README.md", "mode": "create", "edit": {"operations": [{"type": "replace", "content": "# FlootyLlamaCpp.jl\n\nJulia bindings for [llama.cpp](https://github.com/ggml-org/llama.cpp) - a C++ library for running LLMs locally.\n\nThis package provides both low-level bindings to the llama.cpp C API and a high-level Julia API for working with language models.\n\n## Features\n\n- **Automatic binary downloads**: Downloads pre-built Windows binaries with CUDA 13.1 support\n- **Low-level bindings**: Direct access to the llama.cpp C API via `LibLlama` module\n- **High-level API**: Easy-to-use Julia types for model loading, tokenization, and generation\n- **Chat templates**: Built-in support for model chat templates\n- **Samplers**: Flexible sampling with chainable samplers (temperature, top-k, top-p, etc.)\n- **Examples**: Includes chat, server, and basic generation examples\n\n## Installation\n\n```julia\nusing Pkg\nPkg.add(url=\"https://github.com/yourusername/FlootyLlamaCpp.jl\")\n```\n\n## Quick Start\n\n```julia\nusing FlootyLlamaCpp\n\n# Initialize the backend (downloads binaries if needed)\nFlootyLlamaCpp.init_backend()\n\n# Load a GGUF model\nmodel = FlootyLlamaCpp.load_model(\"path/to/model.gguf\"; n_gpu_layers=0)\n\n# Create a context\nctx = FlootyLlamaCpp.create_context(model; n_ctx=4096)\n\n# Generate text\noutput = FlootyLlamaCpp.generate(ctx, \"Hello, my name is\"; n_predict=100)\nprintln(output)\n\n# Cleanup\nFlootyLlamaCpp.free_backend()\n```\n\n## Examples\n\n### Basic Text Generation\n\n```julia\nusing FlootyLlamaCpp\n\nFlootyLlamaCpp.init_backend()\n\nmodel = load_model(\"models/model.gguf\")\nctx = create_context(model)\n\n# Simple greedy generation\noutput = generate(ctx, \"The quick brown fox\"; n_predict=50)\nprintln(output)\n\n# With custom sampler\nsampler = sampler_chain([\n    sampler_temperature(0.8f0),\n    sampler_top_k(40),\n    sampler_top_p(0.9f0),\n    sampler_dist(UInt32(12345))\n])\n\noutput = generate(ctx, \"Once upon a time\"; n_predict=100, sampler=sampler)\nprintln(output)\n\nfree_backend()\n```\n\n### Chat Mode\n\n```julia\nusing FlootyLlamaCpp\n\nFlootyLlamaCpp.init_backend()\nmodel = load_model(\"models/chat-model.gguf\")\nctx = create_context(model)\n\n# Define conversation\nmessages = [\n    ChatMessage(\"system\", \"You are a helpful assistant.\"),\n    ChatMessage(\"user\", \"What is Julia?\"),\n]\n\n# Apply chat template\nprompt = apply_chat_template(model, messages)\n\n# Generate response\nresponse = generate(ctx, prompt; n_predict=256)\nprintln(response)\n\nfree_backend()\n```\n\n### Interactive Chat\n\nSee `examples/chat.jl` for a full interactive chat example:\n\n```bash\njulia examples/chat.jl models/llama-2-7b-chat.Q4_K_M.gguf\n```\n\n### HTTP Server\n\nRun a simple HTTP API server similar to llama-server:\n\n```bash\njulia examples/simple_server.jl models/model.gguf 8080\n```\n\nThen query it:\n```bash\ncurl http://localhost:8080/v1/completions \\\n  -H \"Content-Type: application/json\" \\\n  -d '{\n    \"prompt\": \"Hello, my name is\",\n    \"max_tokens\": 50,\n    \"temperature\": 0.8\n  }'\n```\n\n## GPU Acceleration\n\nTo use GPU acceleration on Windows with CUDA:\n\n```julia\n# Check if GPU offloading is available\nif FlootyLlamaCpp.supports_gpu_offload()\n    println(\"GPU support available!\")\nend\n\n# Load model with GPU layers\nmodel = load_model(\"model.gguf\"; n_gpu_layers=35)  # Offload 35 layers to GPU\n# Or use n_gpu_layers=-1 for all layers\n```\n\n## Low-Level API\n\nFor direct access to the llama.cpp C API:\n\n```julia\nusing FlootyLlamaCpp.LibLlama\n\n# These functions directly call the C library\nLibLlama.llama_backend_init()\n\n# Load model with raw C parameters\nparams = LibLlama.llama_model_default_params()\nmodel_ptr = LibLlama.llama_model_load_from_file(\"model.gguf\", params)\n\n# Don't forget to free resources!\nLibLlama.llama_model_free(model_ptr)\nLibLlama.llama_backend_free()\n```\n\n## API Reference\n\n### High-Level Types\n\n- `LLamaModel`: Wrapper around a loaded GGUF model\n- `LLamaContext`: Execution context for a model\n- `Sampler`: Token sampling strategy\n- `ChatMessage`: A message in a chat conversation\n\n### Key Functions\n\n#### Backend\n- `init_backend()`: Initialize the llama.cpp backend\n- `free_backend()`: Free backend resources\n- `system_info()`: Get system information\n\n#### Model Loading\n- `load_model(path; n_gpu_layers=0, use_mmap=true)`: Load a GGUF model\n- `create_context(model; n_ctx=0, n_batch=512)`: Create inference context\n\n#### Tokenization\n- `tokenize(model, text)`: Convert text to tokens\n- `detokenize(model, tokens)`: Convert tokens to text\n- `token_to_piece(model, token)`: Convert single token to text\n\n#### Generation\n- `generate(ctx, prompt; n_predict=128, sampler=nothing, callback=nothing)`: Generate text\n\n#### Samplers\n- `sampler_greedy()`: Always picks highest probability token\n- `sampler_dist(seed)`: Random sampling with seed\n- `sampler_top_k(k)`: Top-k sampling\n- `sampler_top_p(p, min_keep)`: Top-p (nucleus) sampling\n- `sampler_min_p(p, min_keep)`: Min-p sampling\n- `sampler_temperature(t)`: Temperature scaling\n- `sampler_chain(samplers)`: Chain multiple samplers\n\n#### Chat\n- `apply_chat_template(model, messages)`: Apply model's chat template\n- `apply_chat_template(template, messages)`: Apply custom template\n\n## Binary Information\n\nThis package automatically downloads pre-built binaries from the [llama.cpp releases](https://github.com/ggml-org/llama.cpp/releases). The current version uses:\n\n- **Release**: b7988\n- **Platform**: Windows x64 with CUDA 13.1\n\nBinaries are stored in `~/.julia/scratchspaces/FlootyLlamaCpp/binaries/`.\n\n## Requirements\n\n- Julia 1.9 or later\n- Windows 10/11 (for pre-built binaries)\n- CUDA 13.1 toolkit (optional, for GPU acceleration)\n\n## Building from Source\n\nIf you need to use different binaries or build from source:\n\n1. Download or build llama.dll from [llama.cpp](https://github.com/ggml-org/llama.cpp)\n2. Place `llama.dll` and dependencies in the appropriate scratch directory\n3. The package will detect and use them\n\n## License\n\nMIT License - See LICENSE file for details.\n\nllama.cpp is licensed under the MIT License by Georgi Gerganov.\n\n## Acknowledgments\n\n- [llama.cpp](https://github.com/ggml-org/llama.cpp) by Georgi Gerganov\n- Inspired by [LlamaCpp.jl](https://github.com/marcom/LlamaCpp.jl)\n\n## Contributing\n\nContributions are welcome! Please feel free to submit a Pull Request.\n"}]}} <|tool_call_end|> <|tool_calls_section_end|>
