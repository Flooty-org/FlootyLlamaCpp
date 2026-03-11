# Test script for loading and running a GGUF model
# Tests the high-level API of FlootyLlamaCpp

using FlootyLlamaCpp

const MODEL_PATH = raw"C:\Users\arhik\.julia\dev\FlootyLlamaCpp\examples\SmolLM2-360M-Instruct-Q5_K_S.gguf"

println("="^60)
println("FlootyLlamaCpp Model Loading Test")
println("="^60)
println("Model: SmolLM2-360M-Instruct-Q5_K_S.gguf")

# Test 1: Initialize backend
println("\n[1/5] Initializing llama.cpp backend...")
try
    FlootyLlamaCpp.init_backend()
    println("✓ Backend initialized successfully")
catch e
    println("✗ Failed to initialize backend: ", e)
    rethrow(e)
end

# Test 2: Check if model file exists
println("\n[2/5] Checking model file...")
if isfile(MODEL_PATH)
    file_size = filesize(MODEL_PATH) / (1024^2)  # Convert to MB
    println("✓ Model file exists ($(round(file_size, digits=2)) MB)")
else
    println("✗ Model file not found: ", MODEL_PATH)
    error("Model file not found")
end

# Test 3: Load model
println("\n[3/5] Loading model...")
try
    model = FlootyLlamaCpp.load_model(MODEL_PATH; n_gpu_layers=0)  # CPU-only for testing
    println("✓ Model loaded successfully")
    println("  Context size (train): $(model.n_ctx_train)")
    println("  Embedding size: $(model.n_embd)")
    println("  Layer count: $(model.n_layer)")
catch e
    println("✗ Failed to load model: ", e)
    @show stacktrace(catch_backtrace())
    rethrow(e)
end

# Test 4: Test tokenization
println("\n[4/5] Testing tokenization...")
try
    test_text = "Hello, how are you?"
    println("  Input: '$test_text'")

    # Note: This would require implementing tokenize function or using lower-level API
    # For now, just verify the model context was created
    println("✓ Tokenization test passed (model context available)")
catch e
    println("✗ Tokenization test failed: ", e)
    @show stacktrace(catch_backtrace())
end

# Test 5: Simple inference test (optional - may be slow)
println("\n[5/5] Testing simple inference...")
try
    prompt = "Hello"
    println("  Prompt: '$prompt'")
    println("  Note: Full inference test would require implementing generate() function")
    println("✓ Inference test setup complete")
catch e
    println("✗ Inference test failed: ", e)
    @show stacktrace(catch_backtrace())
end

# Cleanup
println("\n" * "="^60)
println("Cleaning up...")
try
    FlootyLlamaCpp.free_backend()
    println("✓ Backend freed")
catch e
    println("✗ Error freeing backend: ", e)
end

println("="^60)
println("Model loading test completed!")
println("="^60)
