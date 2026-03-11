#!/usr/bin/env julia

# Chat example using FlootyLlamaCpp
# Demonstrates using chat templates for multi-turn conversations

using FlootyLlamaCpp

# Initialize the backend
println("Initializing FlootyLlamaCpp...")
FlootyLlamaCpp.init_backend()

# Path to your GGUF model (should support chat/ instruction tuning)
model_path = if length(ARGS) >= 1
    ARGS[1]
else
    println("Usage: julia chat.jl <path_to_chat_model.gguf>")
    println("Example: julia chat.jl models/llama-2-7b-chat.Q4_K_M.gguf")
    exit(1)
end

# Load the model
println("\nLoading model: $model_path")
model = FlootyLlamaCpp.load_model(model_path; n_gpu_layers=0)
println("Model loaded: $model")

# Check if model has a chat template
template = FlootyLlamaCpp.LibLlama.llama_model_chat_template(model.ptr, C_NULL)
if template != C_NULL
    println("Model chat template: ", FlootyLlamaCpp.LibLlama.unsafe_string(template))
else
    println("Warning: Model does not have a chat template. Using default.")
end

# Create a context
ctx = FlootyLlamaCpp.create_context(model; n_ctx=4096, n_batch=512)
println("Context created: $ctx")

# Chat history
messages = FlootyLlamaCpp.ChatMessage[]

println("\n" * "="^50)
println("Chat session started!")
println("Type 'quit', 'exit', or press Ctrl+C to end.")
println("="^50 * "\n")

# System prompt (optional)
print("Enter system prompt (or press Enter for none): ")
system_prompt = strip(readline())
if !isempty(system_prompt)
    push!(messages, FlootyLlamaCpp.ChatMessage("system", system_prompt))
    println("System prompt set.\n")
end

# Create sampler
sampler = FlootyLlamaCpp.sampler_chain([
    FlootyLlamaCpp.Sampler(FlootyLlamaCpp.sampler_temperature(0.7f0).ptr),
    FlootyLlamaCpp.Sampler(FlootyLlamaCpp.sampler_top_k(40).ptr),
    FlootyLlamaCpp.Sampler(FlootyLlamaCpp.sampler_top_p(0.9f0).ptr),
    FlootyLlamaCpp.Sampler(FlootyLlamaCpp.sampler_dist(UInt32(rand(1:1000000))).ptr)
])

# Chat loop
while true
    # Get user input
    print("User: ")
    flush(stdout)
    user_input = strip(readline())

    # Check for quit commands
    if user_input in ["quit", "exit", "q", "bye"]
        println("\nGoodbye!")
        break
    end

    # Skip empty input
    isempty(user_input) && continue

    # Add user message to history
    push!(messages, FlootyLlamaCpp.ChatMessage("user", user_input))

    # Apply chat template to get the formatted prompt
    prompt = FlootyLlamaCpp.apply_chat_template(model, messages; add_generation_prompt=true)

    # Generate response with streaming
    print("\nAssistant: ")
    flush(stdout)

    function on_token(token::String)::Bool
        print(token)
        flush(stdout)
        return true
    end

    # Generate text
    response = FlootyLlamaCpp.generate(
        ctx, prompt;
        n_predict=1024,
        sampler=sampler,
        callback=on_token
    )

    # Extract only the new part (after the prompt)
    println() # Newline after response

    # Add assistant response to history
    # Note: In a real implementation, we'd parse the generated text properly
    push!(messages, FlootyLlamaCpp.ChatMessage("assistant", strip(response)))

    println() # Empty line between turns
end

# Print final stats
println("\nPerformance statistics:")
FlootyLlamaCpp.perf_print(ctx)

# Cleanup
FlootyLlamaCpp.free_backend()
println("\nSession ended.")
