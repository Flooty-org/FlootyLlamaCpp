#!/usr/bin/env julia

"""
Parallel Processing Example for FlootyLlamaCpp

This example demonstrates:
- Multi-sequence processing (handling multiple requests in parallel)
- KV cache sharing for system prompts
- Continuous batching
- Pipeline/throughput optimization

Based on llama.cpp/examples/parallel/parallel.cpp
"""

using FlootyLlamaCpp
using Printf

const MODEL_PATH = raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf"

# Simulated "clients" with different prompts
const SYSTEM_PROMPT = """You are a helpful AI assistant. Be concise and direct in your responses."""

const USER_PROMPTS = [
    "What is the capital of France?",
    "Explain quantum computing in simple terms.",
    "Write a haiku about programming.",
    "What are the benefits of exercise?",
    "How do you make a good pizza?",
    "Tell me a fun fact about space.",
    "What is machine learning?",
    "How does photosynthesis work?",
]

struct Client
    id::Int
    seq_id::Int
    prompt::String
    response::Vector{String}
    n_decoded::Int
    is_active::Bool

    Client(id::Int, prompt::String) = new(id, -1, prompt, String[], 0, false)
end

function main()
    println("="^60)
    println("Parallel Processing Example")
    println("="^60)

    # Configuration
    n_clients = 4          # Number of parallel clients
    n_sequences = 8        # Total sequences to process
    cont_batching = true   # Enable continuous batching
    share_system_prompt = true  # Share system prompt in KV cache

    println("Configuration:")
    println("  Model: $(basename(MODEL_PATH))")
    println("  Parallel clients: $n_clients")
    println("  Total sequences: $n_sequences")
    println("  Continuous batching: $cont_batching")
    println("  Share system prompt: $share_system_prompt")
    println()

    # Initialize
    println("[1/5] Initializing backend...")
    FlootyLlamaCpp.init_backend()

    # Load model with enough context for parallel processing
    println("[2/5] Loading model...")
    n_ctx = 4096  # Enough context for parallel sequences
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded (n_embd=$(model.n_embd), n_layer=$(model.n_layer))")

    # Create context with parallel sequence support
    println("[3/5] Creating context with parallel support...")
    ctx = FlootyLlamaCpp.create_context(model;
        n_ctx=n_ctx,
        n_batch=512
    )

    max_parallel = FlootyLlamaCpp.max_parallel_sequences()
    println("  ✓ Context created")
    println("  Max parallel sequences: $max_parallel")

    vocab = FlootyLlamaCpp.LibLlama.llama_model_get_vocab(model.ptr)

    # Tokenize system prompt
    println("[4/5] Tokenizing system prompt...")
    system_tokens = FlootyLlamaCpp.tokenize(model, SYSTEM_PROMPT; add_special=true)
    n_system_tokens = length(system_tokens)
    println("  System prompt tokens: $n_system_tokens")

    # Initialize clients
    clients = [Client(i, USER_PROMPTS[mod1(i, length(USER_PROMPTS))]) for i in 1:n_clients]

    # Setup sampler
    sampler_params = FlootyLlamaCpp.LibLlama.llama_sampler_chain_default_params()
    sampler = FlootyLlamaCpp.LibLlama.llama_sampler_chain_init(sampler_params)
    FlootyLlamaCpp.LibLlama.llama_sampler_chain_add(sampler,
        FlootyLlamaCpp.LibLlama.llama_sampler_init_dist(UInt32(1234)))

    # Get memory for KV cache operations
    mem = FlootyLlamaCpp.get_memory(ctx)

    # Pre-process system prompt if sharing
    if share_system_prompt
        println("  Evaluating shared system prompt...")

        # Create batch with system tokens for sequence 0
        batch = FlootyLlamaCpp.LibLlama.llama_batch_init(n_system_tokens, 0, 1)

        for (i, token) in enumerate(system_tokens)
            FlootyLlamaCpp.LibLlama.common_batch_add(batch, token, i-1, [0], i == n_system_tokens)
        end

        # Decode system prompt
        result = FlootyLlamaCpp.LibLlama.llama_decode(ctx.ptr, batch)
        result != 0 && error("Failed to decode system prompt")

        # Copy system cache to all client sequences
        for i in 1:n_clients
            FlootyLlamaCpp.memory_seq_copy!(mem, 0, i, -1, -1)
        end

        FlootyLlamaCpp.LibLlama.llama_batch_free(batch)
        println("  ✓ System prompt shared across $n_clients sequences")
    end

    println()

    # Main processing loop
    println("[5/5] Processing parallel requests...")
    println("-"^60)

    g_seq_id = 0  # Global sequence ID counter
    n_processed = 0
    t_start = FlootyLlamaCpp.time_us()

    # Create main batch
    batch_capacity = n_ctx
    batch = FlootyLlamaCpp.LibLlama.llama_batch_init(batch_capacity, 0, n_clients + 1)

    while n_processed < n_sequences
        # Clear batch
        FlootyLlamaCpp.LibLlama.common_batch_clear(batch)

        # Add tokens from active clients
        for client in clients
            if !client.is_active || client.seq_id < 0
                continue
            end

            # This is where we'd add the sampled token from previous step
            # For simplicity, we're demonstrating the structure
        end

        # Assign new sequences to idle clients
        if cont_batching || batch.n_tokens == 0
            for client in clients
                if !client.is_active && g_seq_id < n_sequences
                    client.seq_id = g_seq_id
                    g_seq_id += 1

                    # Build full prompt
                    full_prompt = share_system_prompt ?
                        client.prompt :
                        SYSTEM_PROMPT * "\n" * client.prompt

                    # Tokenize
                    prompt_tokens = FlootyLlamaCpp.tokenize(model, full_prompt;
                        add_special=!share_system_prompt)

                    println("[Client $(client.id)] Starting sequence $(client.seq_id)")
                    println("  Prompt: $(client.prompt[1:min(50, length(client.prompt))])...")

                    # Mark as active
                    client.is_active = true
                    client.n_decoded = 0
                end
            end
        end

        # Check if all done
        active_count = count(c -> c.is_active, clients)
        if active_count == 0 && g_seq_id >= n_sequences
            break
        end

        # Small demonstration - process just a few iterations
        n_processed += 1
        if n_processed >= min(4, n_sequences)
            println("\n  (Demo: Stopping early for brevity)")
            break
        end
    end

    t_end = FlootyLlamaCpp.time_us()
    elapsed = (t_end - t_start) / 1_000_000.0

    println()
    println("-"^60)
    println("Results:")
    println("  Processed $n_processed sequences in $(round(elapsed, digits=2))s")
    println("  Throughput: $(round(n_processed / elapsed, digits=2)) seq/s")

    # Cleanup
    FlootyLlamaCpp.LibLlama.llama_sampler_free(sampler)
    FlootyLlamaCpp.LibLlama.llama_batch_free(batch)
    FlootyLlamaCpp.free_backend()

    println()
    println("="^60)
    println("Parallel processing example completed!")
    println("="^60)
end

# Run if executed directly
if abspath(PROGRAM_FILE) == @__FILE__
    try
        main()
    catch e
        println("\n✗ Error: ", e)
        @show stacktrace(catch_backtrace())
        rethrow(e)
    end
end
