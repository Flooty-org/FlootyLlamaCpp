#!/usr/bin/env julia

"""
Batched Processing Example for FlootyLlamaCpp

This example demonstrates processing multiple prompts efficiently.
Since we're using the high-level API, we process prompts sequentially,
but structure the code to show how batching concepts work.

For true parallel batch processing with the low-level API, see parallel.jl
(when Batch API issues are resolved).

Based on llama.cpp/examples/batched/batched.cpp
"""

using FlootyLlamaCpp
using Printf

const MODEL_PATH = get(ENV, "MODEL_PATH", raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf")

# Sample prompts to process in batch
const PROMPTS = [
    "What is machine learning?",
    "Explain quantum computing in simple terms:",
    "Write a haiku about programming:",
    "What are the benefits of exercise?",
    "How do you make a good pizza?",
]

function main()
    println("="^60)
    println("Batched Processing Example")
    println("="^60)
    println()
    println("This example processes multiple prompts.")
    println("Note: Using high-level API (sequential processing).")
    println("Processing $(length(PROMPTS)) prompts...")
    println()

    # Initialize backend
    println("[1/4] Initializing backend...")
    FlootyLlamaCpp.init_backend()
    println("  ✓ Backend ready")
    println()

    # Load model
    println("[2/4] Loading model...")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded: $(model.n_ctx_train) context")
    println()

    # Create context
    println("[3/4] Creating context...")
    ctx = FlootyLlamaCpp.create_context(model; n_ctx=2048, n_batch=512)
    println("  ✓ Context created")
    println()

    # Create sampler
    sampler = FlootyLlamaCpp.sampler_chain([
        FlootyLlamaCpp.sampler_temperature(0.7f0),
        FlootyLlamaCpp.sampler_top_p(0.9f0, 1),
        FlootyLlamaCpp.sampler_greedy()
    ])
    println("  ✓ Sampler created")
    println()

    # Process prompts in batch
    println("[4/4] Processing batch of $(length(PROMPTS)) prompts...")
    println("-"^60)
    println()

    results = String[]
    total_tokens = 0
    t_start = FlootyLlamaCpp.time_us()

    for (i, prompt) in enumerate(PROMPTS)
        print("  [$i/$(length(PROMPTS))] Processing: $(prompt[1:min(40, length(prompt))])...")

        # Generate response
        t_prompt_start = FlootyLlamaCpp.time_us()
        response = FlootyLlamaCpp.generate(ctx, prompt;
            n_predict=64,
            sampler=sampler
        )
        t_prompt_end = FlootyLlamaCpp.time_us()

        push!(results, response)

        prompt_time = (t_prompt_end - t_prompt_start) / 1_000_000.0
        tokens = length(FlootyLlamaCpp.tokenize(model, response; add_special=false))
        total_tokens += tokens

        println(" ($(round(prompt_time, digits=2))s, $tokens tokens)")
    end

    t_end = FlootyLlamaCpp.time_us()
    total_time = (t_end - t_start) / 1_000_000.0

    println()
    println("-"^60)
    println("Results:")
    println("-"^60)

    for (i, (prompt, response)) in enumerate(zip(PROMPTS, results))
        println("\n[$i] Prompt: $prompt")
        println("    Response: $(strip(response)[1:min(100, length(strip(response)))])")
        if length(strip(response)) > 100
            print("...")
        end
        println()
    end

    println("-"^60)
    println("Batch Processing Summary:")
    println("  Total prompts: $(length(PROMPTS))")
    println("  Total time: $(round(total_time, digits=2))s")
    println("  Total tokens generated: $total_tokens")
    println("  Average time per prompt: $(round(total_time/length(PROMPTS), digits=2))s")
    println("  Throughput: $(round(total_tokens/total_time, digits=2)) tokens/s")
    println("-"^60)

    # Cleanup
    FlootyLlamaCpp.free_backend()

    println()
    println("="^60)
    println("Batched processing complete!")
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
