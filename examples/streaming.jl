#!/usr/bin/env julia

"""
Streaming Generation Example for FlootyLlamaCpp

Demonstrates real-time token streaming using the callback parameter
of the generate() function. This is useful for:
- Chat interfaces that show text as it generates
- Progress indicators
- Real-time applications

Based on llama.cpp streaming capabilities
"""

using FlootyLlamaCpp
using Printf

const MODEL_PATH = get(ENV, "MODEL_PATH", raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf")

"""
Callback function that prints tokens as they arrive
"""
function stream_callback(token::String)::Bool
    # Print without newline (streaming effect)
    print(token)
    flush(stdout)
    return true  # Continue generation
end

"""
Callback with word buffering for cleaner output
"""
mutable struct WordBuffer
    buffer::String
    word_count::Int

    WordBuffer() = new("", 0)
end

function (wb::WordBuffer)(token::String)::Bool
    wb.buffer *= token

    # Check if we have a complete word
    if endswith(token, " ") || endswith(token, "\n") || endswith(token, ".") || endswith(token, "!")
        word = strip(wb.buffer)
        if !isempty(word)
            wb.word_count += 1
            # Clear and print word with counter
            print("\rWord $(wb.word_count): $(word[1:min(50, length(word))])")
            flush(stdout)
            wb.buffer = ""
        end
    end

    return true
end

"""
Callback with progress tracking
"""
mutable struct ProgressTracker
    tokens::Int
    start_time::Int64

    ProgressTracker() = new(0, FlootyLlamaCpp.time_us())
end

function (pt::ProgressTracker)(token::String)::Bool
    pt.tokens += 1

    elapsed = (FlootyLlamaCpp.time_us() - pt.start_time) / 1_000_000.0
    speed = pt.tokens / elapsed

    # Update progress line
    print("\rGenerated $(lpad(pt.tokens, 3)) tokens | $(round(elapsed, digits=1))s | $(round(speed, digits=1)) t/s | Current: $(repr(token)[1:min(20, length(repr(token)))])")
    flush(stdout)

    # Also print the actual token
    print(token)
    flush(stdout)

    # Move cursor back to start of line for next progress update
    print("\r")

    return true
end

function main()
    println("="^70)
    println("Streaming Generation Example")
    println("="^70)
    println()

    # Initialize
    println("[1/3] Initializing backend...")
    FlootyLlamaCpp.init_backend()

    # Load model
    println("[2/3] Loading model...")
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)
    println("  ✓ Model loaded")

    # Create context
    println("[3/3] Creating context...")
    ctx = FlootyLlamaCpp.create_context(model; n_ctx=1024, n_batch=512)
    println("  ✓ Context created")
    println()

    # Create sampler chain
    # Note: sampler_chain needs a final token-producing sampler (greedy or dist)
    temp_sampler = FlootyLlamaCpp.sampler_temperature(0.8f0)
    top_p_sampler = FlootyLlamaCpp.sampler_top_p(0.95f0, 1)
    greedy_sampler = FlootyLlamaCpp.sampler_greedy()

    sampler = FlootyLlamaCpp.sampler_chain([
        temp_sampler,
        top_p_sampler,
        greedy_sampler,
    ])

    prompt = "Write a short poem about technology:"

    # Demo 1: Simple character streaming
    println("="^70)
    println("Demo 1: Character-by-Character Streaming")
    println("="^70)
    println("Prompt: $prompt")
    println()
    println("Response (streaming):")
    print("  ")

    response1 = FlootyLlamaCpp.generate(ctx, prompt;
        n_predict=100,
        sampler=sampler,
        callback=stream_callback
    )

    println()  # Final newline
    println()
    println("Complete response length: $(length(response1)) chars")
    println()

    # Demo 2: Word-by-word streaming
    println("="^70)
    println("Demo 2: Word-by-Word Streaming")
    println("="^70)
    println("Prompt: $prompt")
    println()

    word_buffer = WordBuffer()

    response2 = FlootyLlamaCpp.generate(ctx, prompt;
        n_predict=100,
        sampler=sampler,
        callback=word_buffer
    )

    println()
    println("Total words: $(word_buffer.word_count)")
    println()

    # Demo 3: Progress tracking
    println("="^70)
    println("Demo 3: Progress Tracking with Streaming")
    println("="^70)
    prompt3 = "Explain quantum computing in simple terms:"
    println("Prompt: $prompt3")
    println()

    tracker = ProgressTracker()

    response3 = FlootyLlamaCpp.generate(ctx, prompt3;
        n_predict=150,
        sampler=sampler,
        callback=tracker
    )

    println()  # Move to new line after progress
    println()
    println("Final stats:")
    println("  Total tokens: $(tracker.tokens)")
    elapsed = (FlootyLlamaCpp.time_us() - tracker.start_time) / 1_000_000.0
    println("  Total time: $(round(elapsed, digits=2))s")
    println("  Average speed: $(round(tracker.tokens/elapsed, digits=1)) tokens/s")
    println()

    # Demo 4: Conditional stopping
    println("="^70)
    println("Demo 4: Conditional Stopping (stop on specific word)")
    println("="^70)

    stop_word = "end"
    println("Will stop generation when '$stop_word' is encountered")
    println()

    buffer = ""
    function stop_callback(token::String)::Bool
        global buffer
        buffer *= token
        print(token)
        flush(stdout)

        # Check if stop word appears
        if occursin(stop_word, lowercase(buffer))
            println()
            println("[Stopped on trigger word: '$stop_word']")
            return false  # Stop generation
        end

        return true
    end

    response4 = FlootyLlamaCpp.generate(ctx, "Tell me a story:";
        n_predict=200,
        sampler=sampler,
        callback=stop_callback
    )

    println()

    # Cleanup
    FlootyLlamaCpp.free_backend()

    println()
    println("="^70)
    println("Streaming example completed!")
    println("="^70)
    println()
    println("Key Points:")
    println("  - Callback receives each token as it's generated")
    println("  - Return true to continue, false to stop early")
    println("  - Use flush(stdout) for real-time display")
    println("  - Callbacks can track progress, buffer words, etc.")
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
