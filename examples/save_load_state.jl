#!/usr/bin/env julia

"""
Save/Load State Example for FlootyLlamaCpp

Demonstrates:
- Saving context state (RNG, logits, embeddings, KV cache)
- Loading state to continue generation
- State serialization to memory and files
- Verifying deterministic continuation after state restoration

Based on llama.cpp/examples/save-load-state/save-load-state.cpp
"""

using FlootyLlamaCpp
using Printf

const MODEL_PATH = raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf"

const PROMPT = "The quick brown fox jumps over the lazy dog. "
const N_PREDICT = 16

function main()
    println("="^60)
    println("Save/Load State Example")
    println("="^60)
    println()

    println("Configuration:")
    println("  Model: $(basename(MODEL_PATH))")
    println("  Prompt: \"$PROMPT\"")
    println("  Tokens to predict: $N_PREDICT")
    println()

    # Initialize
    println("[1/6] Initializing backend...")
    FlootyLlamaCpp.init_backend()

    # Load model
    println("[2/6] Loading model...")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded")

    # Initialize sampler with fixed seed for reproducibility
    sampler_params = FlootyLlamaCpp.LibLlama.llama_sampler_chain_default_params()
    sampler = FlootyLlamaCpp.LibLlama.llama_sampler_chain_init(sampler_params)
    FlootyLlamaCpp.LibLlama.llama_sampler_chain_add(sampler,
        FlootyLlamaCpp.LibLlama.llama_sampler_init_dist(UInt32(1234)))

    # Create context
    println("[3/6] Creating context...")
    ctx1 = FlootyLlamaCpp.create_context(model; n_ctx=256)
    vocab = FlootyLlamaCpp.LibLlama.llama_model_get_vocab(model.ptr)
    println("  ✓ Context created")

    # Tokenize prompt
    println("[4/6] Tokenizing prompt...")
    tokens = FlootyLlamaCpp.tokenize(model, PROMPT; add_special=true)
    println("  Prompt tokens: $(length(tokens))")

    # Process prompt
    println("  Processing prompt...")
    n_past = 0

    # Create and fill batch
    batch = FlootyLlamaCpp.LibLlama.llama_batch_init(length(tokens), 0, 1)
    for (i, token) in enumerate(tokens)
        FlootyLlamaCpp.LibLlama.common_batch_add(batch, token, i-1, [0], i == length(tokens))
    end

    # Decode prompt
    result = FlootyLlamaCpp.LibLlama.llama_decode(ctx1.ptr, batch)
    result != 0 && error("Failed to decode prompt")
    n_past += length(tokens)

    FlootyLlamaCpp.LibLlama.llama_batch_free(batch)
    println("  ✓ Prompt processed")

    # First run: Generate some tokens
    println()
    println("[5/6] First run - generating $N_PREDICT tokens...")
    print("  Output: $PROMPT")

    result1 = ""
    for i in 1:N_PREDICT
        # Sample next token
        new_token = FlootyLlamaCpp.LibLlama.llama_sampler_sample(sampler, ctx1.ptr, -1)

        # Convert to piece
        piece = FlootyLlamaCpp.token_to_piece(model, new_token; special=false)
        print(piece)
        result1 *= piece

        # Check for end of generation
        if FlootyLlamaCpp.LibLlama.llama_vocab_is_eog(vocab, new_token)
            println()
            println("  (End of generation at token $i)")
            break
        end

        # Prepare next batch with single token
        batch = FlootyLlamaCpp.LibLlama.llama_batch_init(1, 0, 1)
        FlootyLlamaCpp.LibLlama.common_batch_add(batch, new_token, n_past, [0], true)

        result = FlootyLlamaCpp.LibLlama.llama_decode(ctx1.ptr, batch)
        result != 0 && error("Failed to decode token $i")

        FlootyLlamaCpp.LibLlama.llama_batch_free(batch)
        n_past += 1
    end
    println()
    println("  ✓ First run complete")

    # Save state
    println()
    println("  Saving state...")
    state_data = FlootyLlamaCpp.save_state(ctx1)
    n_past_saved = n_past
    println("  ✓ State saved ($(length(state_data)) bytes)")

    # Also save to file for demonstration
    state_file = tempname() * ".llama_state"
    FlootyLlamaCpp.save_state_to_file(ctx1, state_file, tokens)
    println("  ✓ State saved to file: $state_file")

    # Second run: Create new context and load state
    println()
    println("[6/6] Second run - restoring state and continuing...")

    # Create new context
    ctx2 = FlootyLlamaCpp.create_context(model; n_ctx=256)

    # Create new sampler with same seed for fair comparison
    sampler2 = FlootyLlamaCpp.LibLlama.llama_sampler_chain_init(sampler_params)
    FlootyLlamaCpp.LibLlama.llama_sampler_chain_add(sampler2,
        FlootyLlamaCpp.LibLlama.llama_sampler_init_dist(UInt32(1234)))

    # Load state from memory
    println("  Loading state from memory...")
    FlootyLlamaCpp.load_state!(ctx2, state_data)
    n_past = n_past_saved  # Restore position
    println("  ✓ State loaded")

    # Continue generation
    print("  Output: $PROMPT")

    result2 = ""
    for i in 1:N_PREDICT
        # Sample next token
        new_token = FlootyLlamaCpp.LibLlama.llama_sampler_sample(sampler2, ctx2.ptr, -1)

        # Convert to piece
        piece = FlootyLlamaCpp.token_to_piece(model, new_token; special=false)
        print(piece)
        result2 *= piece

        # Check for end of generation
        if FlootyLlamaCpp.LibLlama.llama_vocab_is_eog(vocab, new_token)
            println()
            println("  (End of generation at token $i)")
            break
        end

        # Prepare next batch
        batch = FlootyLlamaCpp.LibLlama.llama_batch_init(1, 0, 1)
        FlootyLlamaCpp.LibLlama.common_batch_add(batch, new_token, n_past, [0], true)

        result = FlootyLlamaCpp.LibLlama.llama_decode(ctx2.ptr, batch)
        result != 0 && error("Failed to decode token $i")

        FlootyLlamaCpp.LibLlama.llama_batch_free(batch)
        n_past += 1
    end
    println()
    println("  ✓ Second run complete")

    # Verify results match
    println()
    println("-"^60)
    println("Verification:")
    if result1 == result2
        println("  ✓ SUCCESS: Both runs produced identical output!")
        println("  This confirms state save/load works correctly.")
    else
        println("  ✗ FAILURE: Outputs differ!")
        println("  Run 1: $(result1[1:min(50, length(result1))])...")
        println("  Run 2: $(result2[1:min(50, length(result2))])...")
    end
    println("-"^60)

    # Test file loading
    println()
    println("Testing state file load...")
    ctx3 = FlootyLlamaCpp.create_context(model; n_ctx=256)
    loaded_tokens, n_loaded = FlootyLlamaCpp.load_state_from_file!(ctx3, state_file)
    println("  ✓ Loaded from file with $n_loaded tokens")

    # Cleanup
    FlootyLlamaCpp.LibLlama.llama_sampler_free(sampler)
    FlootyLlamaCpp.LibLlama.llama_sampler_free(sampler2)
    isfile(state_file) && rm(state_file)
    FlootyLlamaCpp.free_backend()

    println()
    println("="^60)
    println("Save/Load State example completed!")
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
