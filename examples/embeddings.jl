#!/usr/bin/env julia

"""
Embeddings Example for FlootyLlamaCpp

This example demonstrates:
- Computing text embeddings
- Token-level vs sequence-level embeddings
- Pooling types (NONE, MEAN, CLS)
- Cosine similarity between embeddings
- Batch processing for multiple texts

Based on llama.cpp/examples/embedding/embedding.cpp
"""

using FlootyLlamaCpp
using Printf

const MODEL_PATH = raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf"

const SAMPLE_TEXTS = [
    "The quick brown fox jumps over the lazy dog.",
    "A fast brown fox leaps over a sleepy dog.",
    "Machine learning is a subset of artificial intelligence.",
    "Deep learning uses neural networks with many layers.",
    "The cat sat on the mat.",
    "Python is a popular programming language.",
    "Julia is a high-performance programming language.",
    "Dogs are loyal companions and great pets.",
]

function main()
    println("="^60)
    println("Text Embeddings Example")
    println("="^60)
    println()

    # Configuration
    texts = SAMPLE_TEXTS[1:4]  # Use subset for demo
    normalize = true

    println("Configuration:")
    println("  Model: $(basename(MODEL_PATH))")
    println("  Texts to embed: $(length(texts))")
    println("  Normalization: $normalize")
    println()

    # Initialize
    println("[1/4] Initializing backend...")
    FlootyLlamaCpp.init_backend()

    # Load model - use model_n_embd to check embedding size
    println("[2/4] Loading model...")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded")
    println("  Embedding dimension: $(model.n_embd)")

    # Create context for embeddings
    println("[3/4] Creating embedding context...")

    # Get max parallel sequences
    max_parallel = FlootyLlamaCpp.max_parallel_sequences()
    println("  Max parallel sequences: $max_parallel")

    # For embeddings, we want larger context and unified KV cache
    ctx_params = FlootyLlamaCpp.LibLlama.llama_context_default_params()
    n_ctx = 2048

    ctx = FlootyLlamaCpp.create_context(model;
        n_ctx=n_ctx,
        n_batch=n_ctx,     # Full batch size for efficiency
        n_ubatch=n_ctx,
        flash_attn=true
    )

    # Check pooling type
    pooling = FlootyLlamaCpp.pooling_type(ctx)
    println("  Pooling type: $pooling")
    println("  ✓ Context created")

    # Compute embeddings
    println("[4/4] Computing embeddings...")
    println()

    embeddings = Vector{Vector{Float32}}(undef, length(texts))

    for (idx, text) in enumerate(texts)
        print("  Processing [$idx/$(length(texts))]: $(text[1:min(40, length(text))])... ")

        # Tokenize
        tokens = FlootyLlamaCpp.tokenize(model, text; add_special=true)

        # Create batch for single sequence
        batch = FlootyLlamaCpp.LibLlama.llama_batch_init(length(tokens), 0, 1)

        for (i, token) in enumerate(tokens)
            FlootyLlamaCpp.LibLlama.common_batch_add(batch, token, i-1, [0], i == length(tokens))
        end

        # Clear previous KV cache values
        mem = FlootyLlamaCpp.get_memory(ctx)
        FlootyLlamaCpp.memory_clear!(ctx, false)

        # Run model
        result = FlootyLlamaCpp.LibLlama.llama_decode(ctx.ptr, batch)
        result != 0 && error("Failed to decode")

        # Get embeddings based on pooling type
        if pooling == :none
            # Token-level embeddings - get mean of all token embeddings
            n_embd = model.n_embd
            emb_sum = zeros(Float32, n_embd)
            n_tokens_with_logits = 0

            for i in 0:length(tokens)-1
                if unsafe_load(batch.logits, i+1) != 0
                    emb_ptr = FlootyLlamaCpp.LibLlama.llama_get_embeddings_ith(ctx.ptr, i)
                    emb_slice = unsafe_wrap(Vector{Float32}, emb_ptr, n_embd; own=false)
                    emb_sum .+= emb_slice
                    n_tokens_with_logits += 1
                end
            end

            if n_tokens_with_logits > 0
                embeddings[idx] = emb_sum ./ n_tokens_with_logits
            else
                embeddings[idx] = emb_sum
            end
        else
            # Sequence-level embeddings
            embeddings[idx] = FlootyLlamaCpp.get_embeddings(ctx)
        end

        # Normalize if requested
        if normalize
            emb = embeddings[idx]
            norm = sqrt(sum(x -> x^2, emb))
            if norm > 0
                embeddings[idx] = emb ./ norm
            end
        end

        # Cleanup batch
        FlootyLlamaCpp.LibLlama.llama_batch_free(batch)

        println("✓ ($(length(embeddings[idx])) dims)")
    end

    # Print results
    println()
    println("-"^60)
    println("Embeddings computed!")
    println("-"^60)
    println()

    # Display first few dimensions of each embedding
    println("Sample dimensions (first 5) for each text:")
    for (i, emb) in enumerate(embeddings)
        dims = emb[1:min(5, length(emb))]
        @printf "  [%d] %s: [%s]\n" i texts[i][1:30] join([@sprintf("%.4f", d) for d in dims], ", ")
    end
    println()

    # Compute similarity matrix
    println("Cosine Similarity Matrix:")
    println("-"^40)

    n = length(embeddings)
    println("        " * join([@sprintf("%7d", i) for i in 1:n], "  "))

    for i in 1:n
        sims = [@sprintf("%7.3f", FlootyLlamaCpp.cosine_similarity(embeddings[i], embeddings[j])) for j in 1:n]
        println(@sprintf("[%d]     ", i) * join(sims, "  "))
    end

    println()
    println("Observation:")
    println("  - Similar texts (1&2) should have high similarity")
    println("  - Related topics (ML & Deep Learning: 3&4) should be similar")
    println("  - Unrelated texts should have lower similarity")

    # Cleanup
    FlootyLlamaCpp.free_backend()

    println()
    println("="^60)
    println("Embeddings example completed!")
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
