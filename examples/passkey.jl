#!/usr/bin/env julia

"""
Passkey Example for FlootyLlamaCpp

Tests long-context retrieval capability by hiding a "passkey" (random number)
in a long document and asking the model to retrieve it.

This evaluates:
- Long context window utilization
- Attention to information at various document positions
- Model's ability to ignore distractions and find relevant info

Based on llama.cpp/examples/passkey/passkey.cpp
"""

using FlootyLlamaCpp
using Printf
using Random

const MODEL_PATH = get(ENV, "MODEL_PATH", raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf")

# Filler text to extend document length (boring text model should ignore)
const FILLER_TEXT = """
The grass is green. The sky is blue. The sun is yellow. Here we go.
The grass is green. The sky is blue. The sun is yellow. Here we go.
The grass is green. The sky is blue. The sun is yellow. Here we go.
The grass is green. The sky is blue. The sun is yellow. Here we go.
The grass is green. The sky is blue. The sun is yellow. Here we go.
"""

"""
Build a prompt with hidden passkey at specified position
"""
function build_passkey_prompt(passkey::Int, n_filler_tokens::Int; position::Symbol=:middle)
    # Count tokens in filler text
    # Approximate: ~5 tokens per line
    tokens_per_paragraph = 25

    n_paragraphs = max(1, div(n_filler_tokens, tokens_per_paragraph))

    # Build document with passkey hidden
    paragraphs = String[]

    # Add paragraphs before passkey
    n_before = if position == :beginning
        0
    elseif position == :middle
        div(n_paragraphs, 2)
    elseif position == :end
        n_paragraphs - 1
    else
        div(n_paragraphs, 2)
    end

    for i in 1:n_before
        push!(paragraphs, FILLER_TEXT)
    end

    # Insert passkey
    passkey_message = "The secret passkey is $passkey. Remember it well. "
    push!(paragraphs, passkey_message)

    # Add remaining paragraphs
    n_after = n_paragraphs - n_before
    for i in 1:n_after
        push!(paragraphs, FILLER_TEXT)
    end

    # Build full prompt
    document = join(paragraphs, "\n")
    prompt = """$document

What is the secret passkey? Answer with just the number."""

    return prompt, document
end

function extract_number(text::String)::Union{Int, Nothing}
    # Extract first number from text
    m = match(r"\d+", text)
    if m !== nothing
        return parse(Int, m.match)
    end
    return nothing
end

function run_passkey_test(model, ctx, sampler, passkey::Int, context_size::Int, position::Symbol)
    # Build prompt
    prompt, document = build_passkey_prompt(passkey, context_size; position=position)

    # Count tokens
    tokens = FlootyLlamaCpp.tokenize(model, prompt; add_special=true)
    n_tokens = length(tokens)

    print("  Testing $(position) position (~$n_tokens tokens)... ")

    # Clear context
    mem = FlootyLlamaCpp.get_memory(ctx)
    FlootyLlamaCpp.memory_clear!(mem; preserve_data=true)

    # Generate
    t_start = FlootyLlamaCpp.time_us()
    response = FlootyLlamaCpp.generate(ctx, prompt;
        n_predict=20,  # Short response expected
        sampler=sampler
    )
    t_end = FlootyLlamaCpp.time_us()

    gen_time = (t_end - t_start) / 1_000_000.0

    # Extract answer
    extracted = extract_number(response)
    correct = (extracted == passkey)

    if correct
        print("✓ PASS ")
    else
        print("✗ FAIL ")
    end
    println("($(round(gen_time, digits=2))s) - Response: $(strip(response)[1:min(30, length(strip(response)))])")

    return correct, gen_time, extracted
end

function main()
    println("="^70)
    println("Passkey Long-Context Test")
    println("="^70)
    println()

    # Test configuration
        passkey = rand(10000:99999)  # 5-digit random number
        # Use smaller context sizes that fit within 512-token context window
        # The actual prompt will be ~2x the context_size (question + filler + passkey)
        context_sizes = [128, 256, 384]
        positions = [:beginning, :middle, :end]

    println("Configuration:")
    println("  Model: $(basename(MODEL_PATH))")
    println("  Secret passkey: $passkey")
    println("  Context sizes to test: $(join(context_sizes, ", "))")
    println("  Positions to test: $(join(string.(positions), ", "))")
    println()

    # Initialize
    println("[1/3] Initializing backend...")
    FlootyLlamaCpp.init_backend()

    # Load model
    println("[2/3] Loading model...")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded ($(model.n_ctx_train) max context)")
    println()

    # Create context with minimum required size
    # Must be at least as large as largest prompt we expect
    max_ctx = 512  # Fixed 512 token context
    println("[3/3] Creating context (n_ctx=$max_ctx)...")
    ctx = FlootyLlamaCpp.create_context(model; n_ctx=max_ctx, n_batch=512)
    println("  ✓ Context created")
    println()

    # Create sampler (use greedy for deterministic answers)
    sampler = FlootyLlamaCpp.sampler_greedy()

    # Run tests
    println("="^70)
    println("Running Passkey Tests")
    println("="^70)
    println()

    results = Dict()

    for ctx_size in context_sizes
        println("Context size: ~$ctx_size tokens")
        println("-"^70)

        for pos in positions
            correct, gen_time, extracted = run_passkey_test(
                model, ctx, sampler, passkey, ctx_size, pos
            )

            results[(ctx_size, pos)] = (correct, gen_time, extracted)
        end
        println()
    end

    # Summary
    println("="^70)
    println("Test Summary")
    println("="^70)
    println()

    total_tests = length(results)
    passed_tests = count(r -> r[1], values(results))

    println("Results ($(passed_tests)/$(total_tests) passed):")
    println()

    for ctx_size in context_sizes
        print("  Context $ctx_size: ")
        for pos in positions
            correct, _, extracted = results[(ctx_size, pos)]
            symbol = correct ? "✓" : "✗"
            print("[$symbol $pos] ")
        end
        println()
    end

    println()

    if passed_tests == total_tests
        println("✅ All tests passed! Model has good long-context retrieval.")
    elseif passed_tests >= total_tests * 0.7
        println("⚠️  Most tests passed. Model has adequate long-context ability.")
    else
        println("❌ Many tests failed. Model may struggle with long contexts.")
    end

    # Advice
    println()
    println("Notes:")
    println("  - Smaller models (360M) may struggle with very long contexts")
    println("  - Larger context windows require models trained on long sequences")
    println("  - This test evaluates attention mechanism effectiveness")
    println()

    # Cleanup
    FlootyLlamaCpp.free_backend()

    println("="^70)
    println("Passkey test completed!")
    println("="^70)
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
```
