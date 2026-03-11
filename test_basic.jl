# Basic test script for FlootyLlamaCpp
# This tests the module loading and basic functionality without requiring a model

println("="^60)
println("FlootyLlamaCpp Basic Test")
println("="^60)

# Test 1: Module loading
println("\n[1/5] Testing module loading...")
try
    using FlootyLlamaCpp
    println("✓ Module loaded successfully")
catch e
    println("✗ Failed to load module: ", e)
    rethrow(e)
end

# Test 2: Check internal functions
println("\n[2/5] Testing internal functions...")
try
    artifact_name = FlootyLlamaCpp.llama_cpp_artifact_name()
    println("  Artifact name: ", artifact_name)

    artifact_dir = FlootyLlamaCpp.llama_cpp_artifact_dir()
    println("  Artifact dir: ", artifact_dir)

    lib_path = FlootyLlamaCpp.libllama_path()
    println("  Library path: ", lib_path)

    if isfile(lib_path)
        println("✓ Library file exists")
    else
        println("✗ Library file not found at: ", lib_path)
        println("  Checking artifact directory contents:")
        for (root, dirs, files) in walkdir(artifact_dir)
            for file in files
                println("    ", joinpath(root, file))
            end
        end
    end
catch e
    println("✗ Error: ", e)
    @show stacktrace(catch_backtrace())
    rethrow(e)
end

# Test 3: Initialize backend
println("\n[3/5] Testing backend initialization...")
try
    FlootyLlamaCpp.init_backend()
    println("✓ Backend initialized successfully")
catch e
    println("✗ Failed to initialize backend: ", e)
    @show stacktrace(catch_backtrace())
    rethrow(e)
end

# Test 4: System info functions
println("\n[4/5] Testing system info functions...")
try
    info = FlootyLlamaCpp.system_info()
    println("  System info: ", info)

    gpu_support = FlootyLlamaCpp.supports_gpu_offload()
    println("  GPU offload supported: ", gpu_support)

    println("✓ System info functions work")
catch e
    println("✗ Error: ", e)
    @show stacktrace(catch_backtrace())
end

# Test 5: Time functions
println("\n[5/5] Testing time functions...")
try
    t1 = FlootyLlamaCpp.time_us()
    sleep(0.1)
    t2 = FlootyLlamaCpp.time_us()
    delta = t2 - t1
    println("  Time delta: ", delta, " us (expected ~100000)")
    println("✓ Time functions work")
catch e
    println("✗ Error: ", e)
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
println("Test completed!")
println("="^60)
