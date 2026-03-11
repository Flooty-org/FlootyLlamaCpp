#!/usr/bin/env julia

# Simple text generation example using FlootyLlamaCpp
# This demonstrates basic model loading and text generation

using FlootyLlamaCpp

# Configuration
const MODEL_PATH = raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf"
const PROMPT = "Once upon a time, in a distant galaxy,"
const N_PREDICT = 64  # Number of tokens to generate

function main()
    println("="^60)
    println("FlootyLlamaCpp Simple Generation Example")
    println("="^60)

    # Step 1: Initialize backend
    println("\n[1/4] Initializing llama.cpp backend...")
    FlootyLlamaCpp.init_backend()
    println("✓ Backend ready")

    # Step 2: Load model
    println("\n[2/4] Loading model...")
    println("   Model: $(basename(MODEL_PATH))")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("✓ Model loaded")
    println("   Context size: $(model.n_ctx_train)")
    println("   Embedding size: $(model.n_embd)")
    println("   Layers: $(model.n_layer)")

    # Step 3: Create context
    println("\n[3/4] Creating context...")
    ctx = FlootyLlamaCpp.create_context(model; n_ctx=2048)
    println("✓ Context created")

    # Step 4: Generate text
    println("\n[4/4] Generating text...")
    println("   Prompt: '$PROMPT'")
    println("   Max tokens: $N_PREDICT")
    println("\n" * "-"^60)

    # Simple greedy generation
    output = FlootyLlamaCpp.generate(ctx, PROMPT; n_predict=N_PREDICT)

    println("Generated text:")
    println(output)
    println("-"^60)

    # Optional: Try with different samplers
    println("\nTrying with temperature sampling...")
    sampler = FlootyLlamaCpp.sampler_chain([
        FlootyLlamaCpp.sampler_temperature(0.8f0),
        FlootyLlamaCpp.sampler_greedy()
    ])

    output2 = FlootyLlamaCpp.generate(ctx, PROMPT; n_predict=32, sampler=sampler)
    println("Temperature 0.8: $output2")

    # Cleanup
    println("\n" * "="^60)
    println("Cleaning up...")
    FlootyLlamaCpp.free_backend()
    println("✓ Done!")
    println("="^60)
end

# Run if executed directly
if abspath(PROGRAM_FILE) == @__FILE__
    try
        main()
    catch e
        println("\n✗ Error: ", e)
        rethrow(e)
    end
end
