using FlootyLlamaCpp
using Test

@testset "Batch API Tests" begin
    # Initialize backend
    FlootyLlamaCpp.init_backend()

    @testset "Batch Creation" begin
        # Test basic batch creation
        batch = FlootyLlamaCpp.Batch(10, 0, 1)
        @test batch.capacity == 10
        @test batch.n_seq_max == 1
        @test batch.data.n_tokens == 0

        # Clean up
        FlootyLlamaCpp.free_batch(batch)
    end

    @testset "Batch Add" begin
        batch = FlootyLlamaCpp.Batch(5, 0, 1)

        # Add single token
        FlootyLlamaCpp.batch_add!(batch, Int32(100), 0, [0], true)
        @test batch.data.n_tokens == 1

        # Add more tokens
        FlootyLlamaCpp.batch_add!(batch, Int32(101), 1, [0], false)
        @test batch.data.n_tokens == 2

        FlootyLlamaCpp.batch_add!(batch, Int32(102), 2, [0], false)
        @test batch.data.n_tokens == 3

        # Clean up
        FlootyLlamaCpp.free_batch(batch)
    end

    @testset "Batch Clear" begin
        batch = FlootyLlamaCpp.Batch(5, 0, 1)

        # Add some tokens
        FlootyLlamaCpp.batch_add!(batch, Int32(100), 0, [0], true)
        FlootyLlamaCpp.batch_add!(batch, Int32(101), 1, [0], false)
        @test batch.data.n_tokens == 2

        # Clear the batch
        FlootyLlamaCpp.batch_clear!(batch)
        @test batch.data.n_tokens == 0

        # Can add tokens again after clear
        FlootyLlamaCpp.batch_add!(batch, Int32(200), 0, [0], true)
        @test batch.data.n_tokens == 1

        FlootyLlamaCpp.free_batch(batch)
    end

    @testset "Batch Get One" begin
        tokens = Int32[1, 2, 3, 4, 5]

        batch = FlootyLlamaCpp.batch_get_one(tokens, true)
        @test batch.data.n_tokens == 5

        FlootyLlamaCpp.free_batch(batch)
    end

    @testset "Batch Capacity Limits" begin
        batch = FlootyLlamaCpp.Batch(3, 0, 1)

        # Fill to capacity
        FlootyLlamaCpp.batch_add!(batch, Int32(100), 0, [0], false)
        FlootyLlamaCpp.batch_add!(batch, Int32(101), 1, [0], false)
        FlootyLlamaCpp.batch_add!(batch, Int32(102), 2, [0], true)
        @test batch.data.n_tokens == 3

        # Should throw when over capacity
        @test_throws ErrorException FlootyLlamaCpp.batch_add!(batch, Int32(103), 3, [0], false)

        FlootyLlamaCpp.free_batch(batch)
    end

    @testset "Batch with Multiple Seq IDs" begin
        batch = FlootyLlamaCpp.Batch(5, 0, 3)  # Allow up to 3 sequence IDs per token

        # Add token with multiple sequence IDs
        FlootyLlamaCpp.batch_add!(batch, Int32(100), 0, [0, 1, 2], true)
        @test batch.data.n_tokens == 1

        # Add token with single sequence ID
        FlootyLlamaCpp.batch_add!(batch, Int32(101), 1, [0], false)
        @test batch.data.n_tokens == 2

        FlootyLlamaCpp.free_batch(batch)
    end

    FlootyLlamaCpp.free_backend()
end

println("All batch tests passed!")
