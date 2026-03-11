#!/usr/bin/env julia

"""
Simple RAG (Retrieval-Augmented Generation) Example for FlootyLlamaCpp

Demonstrates:
- Loading a "knowledge base" of documents
- Searching for relevant documents based on query
- Generating responses with retrieved context

This is a simplified RAG implementation. For production use, you would:
- Use proper vector embeddings for semantic search
- Use a vector database (e.g., FAISS, Chroma, Milvus)
- Implement chunking strategies for large documents

Based on llama.cpp/examples/retrieval/retrieval.cpp
"""

using FlootyLlamaCpp
using Printf

const MODEL_PATH = get(ENV, "MODEL_PATH", raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf")

# Simulated knowledge base
const KNOWLEDGE_BASE = [
    # Document 1: About Julia
    """
    Julia is a high-level, high-performance, dynamic programming language.
    While it is a general-purpose language and can be used to write any application,
    many of its features are well suited for numerical analysis and computational science.
    Julia was created by Jeff Bezanson, Alan Edelman, Stefan Karpinski, and Viral B. Shah
    and first appeared in 2012.
    """,

    # Document 2: About Python
    """
    Python is a high-level, general-purpose programming language.
    Its design philosophy emphasizes code readability with the use of significant indentation.
    Python is dynamically typed and garbage-collected. It supports multiple programming paradigms,
    including structured, object-oriented and functional programming. Python was created by
    Guido van Rossum and first released in 1991.
    """,

    # Document 3: About Rust
    """
    Rust is a general-purpose programming language emphasizing performance, type safety, and concurrency.
    It enforces memory safety—that is, that all references point to valid memory—without a garbage collector.
    Rust was first released in 2010 and has gained popularity for systems programming.
    """,

    # Document 4: About Machine Learning
    """
    Machine learning is a subset of artificial intelligence (AI) that focuses on building systems
    that learn from data. It involves algorithms that improve through experience and by the use of data.
    Common applications include image recognition, natural language processing, and recommendation systems.
    """,

    # Document 5: About Neural Networks
    """
    Neural networks are computing systems inspired by biological neural networks.
    They consist of artificial neurons that can learn from and make decisions from data.
    Deep learning uses neural networks with many layers (hence "deep") and has achieved
    state-of-the-art results in many AI tasks.
    """
]

"""
Simple keyword-based retrieval (in production, use embeddings + vector DB)
"""
function retrieve_documents(query::String, documents::Vector{String}; top_k::Int=2)
    # Simple scoring based on word overlap
    query_words = Set(lowercase.(split(query)))

    scores = Float64[]
    for doc in documents
        doc_words = Set(lowercase.(split(doc)))
        # Jaccard similarity
        intersection = length(intersect(query_words, doc_words))
        union_size = length(union(query_words, doc_words))
        score = union_size > 0 ? intersection / union_size : 0.0
        push!(scores, score)
    end

    # Get top-k documents
    sorted_indices = sortperm(scores, rev=true)
    return [(i, documents[i], scores[i]) for i in sorted_indices[1:min(top_k, length(documents))]]
end

"""
Build prompt with retrieved context
"""
function build_rag_prompt(query::String, retrieved_docs::Vector{Tuple{Int,String,Float64}})
    prompt = "Based on the following context, answer the question:\n\n"

    for (i, (doc_idx, doc_content, score)) in enumerate(retrieved_docs)
        prompt *= "Context $i (Document $doc_idx, relevance: $(round(score, digits=2))):\n"
        prompt *= "$(strip(doc_content))\n\n"
    end

    prompt *= "Question: $query\n\n"
    prompt *= "Answer:"

    return prompt
end

function main()
    println("="^70)
    println("Simple RAG (Retrieval-Augmented Generation) Example")
    println("="^70)
    println()

    # Query
    query = "What is Julia programming language and who created it?"
    println("Query: $query")
    println()

    # Step 1: Initialize
    println("[1/5] Initializing backend...")
    FlootyLlamaCpp.init_backend()
    println("  ✓ Backend ready")
    println()

    # Step 2: Load model
    println("[2/5] Loading model...")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded: $(model.n_ctx_train) context")
    println()

    # Step 3: Retrieve relevant documents
    println("[3/5] Retrieving relevant documents...")
    retrieved = retrieve_documents(query, KNOWLEDGE_BASE; top_k=2)

    println("  Found $(length(retrieved)) relevant documents:")
    for (i, (doc_idx, doc_content, score)) in enumerate(retrieved)
        preview = strip(doc_content)[1:min(60, length(strip(doc_content)))]
        println("  [$i] Document $doc_idx (score: $(round(score, digits=3))): $preview...")
    end
    println()

    # Step 4: Build RAG prompt
    println("[4/5] Building prompt with context...")
    rag_prompt = build_rag_prompt(query, retrieved)

    # Show prompt preview
    lines = split(rag_prompt, '\n')
    println("  Prompt preview ($(length(rag_prompt)) chars, $(length(lines)) lines):")
    for (i, line) in enumerate(lines[1:min(5, length(lines))])
        println("    $line")
    end
    if length(lines) > 5
        println("    ... ($(length(lines) - 5) more lines)")
    end
    println()

    # Step 5: Generate response
    println("[5/5] Generating response...")

    # Create context
    ctx = FlootyLlamaCpp.create_context(model; n_ctx=2048, n_batch=512)

    # Create sampler
    sampler = FlootyLlamaCpp.sampler_chain([
        FlootyLlamaCpp.sampler_temperature(0.7f0),
        FlootyLlamaCpp.sampler_top_p(0.9f0, 1),
        FlootyLlamaCpp.sampler_greedy()
    ])

    # Generate
    t_start = FlootyLlamaCpp.time_us()
    response = FlootyLlamaCpp.generate(ctx, rag_prompt;
        n_predict=256,
        sampler=sampler
    )
    t_end = FlootyLlamaCpp.time_us()

    gen_time = (t_end - t_start) / 1_000_000.0
    tokens = length(FlootyLlamaCpp.tokenize(model, response; add_special=false))

    println()
    println("="^70)
    println("RESPONSE")
    println("="^70)
    println()
    println(strip(response))
    println()
    println("="^70)
    println("Generation: $(round(gen_time, digits=2))s, $tokens tokens ($(round(tokens/gen_time, digits=1)) t/s)")
    println("="^70)
    println()

    # Demonstrate without RAG for comparison
    println("Comparison - Without RAG (query only)...")
    simple_response = FlootyLlamaCpp.generate(ctx, query; n_predict=256, sampler=sampler)
    println()
    println("Simple response:")
    println(strip(simple_response)[1:min(200, length(strip(simple_response)))])
    println()

    # Cleanup
    FlootyLlamaCpp.free_backend()

    println("="^70)
    println("RAG example completed!")
    println("="^70)
    println()
    println("Note: This example uses simple keyword matching for retrieval.")
    println("For production RAG, use vector embeddings and a vector database.")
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
