# Basic text generation example using FlootyLlamaCpp

using FlootyLlamaCpp
using FlootyLlamaCpp: load_model, create_context, generate, sampler_greedy, sampler_top_k, sampler_top_p, sampler_temperature, sampler_chain, Sampler

# Initialize the backend
FlootyLlamaCpp.init_backend()

@info "System info: $(FlootyLlamaCpp.system_info() |> unsafe_string)"
model = "SmolLM2-360M-Instruct-Q5_K_S.gguf"
url = "https://huggingface.co/bartowski/SmolLM2-360M-Instruct-GGUF/resolve/main/SmolLM2-360M-Instruct-Q5_K_S.gguf"
using Downloads
Downloads.download(url, model)
# Path to your GGUF model
model_path = "SmolLM2-360M-Instruct-Q5_K_S.gguf"

# Load the model
# Use n_gpu_layers > 0 to offload layers to GPU
@info "Loading model..."
model = load_model(model_path; n_gpu_layers=0)

@info "Model loaded: $model"

# Create a context
@info "Creating context..."
ctx = create_context(model; n_ctx=4096, n_batch=512)

@info "Context created: $ctx"

# Prompt
prompt = "The quick brown fox"

# Generate text
@info "Generating from prompt: \"$prompt\""

# Option 1: Greedy sampling (deterministic)
generated = generate(ctx, prompt; n_predict=128)

println("\n--- Generated text (greedy) ---")
println(generated)
println("---")

# Option 2: With a custom sampler chain
@info "Creating sampler chain..."
greedy = sampler_greedy()
top_k = sampler_top_k(40)
top_p = sampler_top_p(0.9f0, 1)
temp = sampler_temperature(0.8f0)

# Chain them: top_k -> top_p -> temperature -> greedy
sampler = Sampler(sampler_chain([Sampler(top_k.ptr), Sampler(top_p.ptr), Sampler(temp.ptr), Sampler(greedy.ptr)]).ptr)

# Reset context for new generation
# (In real usage, you'd create a fresh context or clear the KV cache)

generated_sampled = generate(ctx, prompt; n_predict=128, sampler=sampler)

println("\n--- Generated text (sampled) ---")
println(generated_sampled)
println("---")

# Clean up
@info "Cleaning up..."
FlootyLlamaCpp.free_backend()

@info "Done!"
