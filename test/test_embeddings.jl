using FlootyLlamaCpp
using Test

@testset "Embeddings Utility Functions" begin

    @testset "normalize_embedding!" begin
        # Test normalizing a simple vector
        v = Float32[3.0, 4.0]  # Length 5
        FlootyLlamaCpp.normalize_embedding!(v)
        @test isapprox(v[1], 0.6, atol=0.01)  # 3/5
        @test isapprox(v[2], 0.8, atol=0.01)  # 4/5
        @test isapprox(sqrt(sum(x -> x^2, v)), 1.0, atol=0.0001)  # Should be unit length

        # Test normalizing a 3D vector
        v3 = Float32[1.0, 2.0, 2.0]  # Length 3
        FlootyLlamaCpp.normalize_embedding!(v3)
        @test isapprox(sqrt(sum(x -> x^2, v3)), 1.0, atol=0.0001)

        # Test normalizing a zero vector (should not crash)
        zero_vec = Float32[0.0, 0.0, 0.0]
        result = FlootyLlamaCpp.normalize_embedding!(zero_vec)
        @test result == zero_vec
    end

    @testset "cosine_similarity" begin
        # Test identical vectors (similarity = 1)
        v1 = Float32[1.0, 2.0, 3.0]
        sim = FlootyLlamaCpp.cosine_similarity(v1, v1)
        @test isapprox(sim, 1.0, atol=0.0001)

        # Test orthogonal vectors (similarity = 0)
        v2 = Float32[1.0, 0.0, 0.0]
        v3 = Float32[0.0, 1.0, 0.0]
        sim = FlootyLlamaCpp.cosine_similarity(v2, v3)
        @test isapprox(sim, 0.0, atol=0.0001)

        # Test opposite vectors (similarity = -1)
        v4 = Float32[1.0, 2.0, 3.0]
        v5 = Float32[-1.0, -2.0, -3.0]
        sim = FlootyLlamaCpp.cosine_similarity(v4, v5)
        @test isapprox(sim, -1.0, atol=0.0001)

        # Test similar vectors
        v6 = Float32[1.0, 1.0, 1.0]
        v7 = Float32[2.0, 2.0, 2.0]  # Same direction, different magnitude
        sim = FlootyLlamaCpp.cosine_similarity(v6, v7)
        @test isapprox(sim, 1.0, atol=0.0001)

        # Test with zero vector (should return 0)
        zero_vec = Float32[0.0, 0.0, 0.0]
        normal_vec = Float32[1.0, 0.0, 0.0]
        sim = FlootyLlamaCpp.cosine_similarity(zero_vec, normal_vec)
        @test sim == 0.0f0

        # Test dimension mismatch
        v8 = Float32[1.0, 2.0]
        v9 = Float32[1.0, 2.0, 3.0]
        @test_throws ErrorException FlootyLlamaCpp.cosine_similarity(v8, v9)
    end

    @testset "Realistic embedding scenario" begin
        # Simulate actual embedding vectors (like those from a model)
        embedding_dim = 256
        emb1 = randn(Float32, embedding_dim)
        emb2 = copy(emb1) .+ 0.01f0 .* randn(Float32, embedding_dim)  # Slightly perturbed
        emb3 = randn(Float32, embedding_dim)  # Random different embedding

        # Similar embeddings should have high similarity
        sim_same = FlootyLlamaCpp.cosine_similarity(emb1, emb2)
        @test sim_same > 0.9  # Very similar

        # Different random embeddings should have lower similarity
        sim_different = FlootyLlamaCpp.cosine_similarity(emb1, emb3)
        @test sim_different < sim_same  # Less similar

        # Normalize and verify
        FlootyLlamaCpp.normalize_embedding!(emb1)
        FlootyLlamaCpp.normalize_embedding!(emb2)
        FlootyLlamaCpp.normalize_embedding!(emb3)

        @test isapprox(sqrt(sum(x -> x^2, emb1)), 1.0, atol=0.0001)
        @test isapprox(sqrt(sum(x -> x^2, emb2)), 1.0, atol=0.0001)
        @test isapprox(sqrt(sum(x -> x^2, emb3)), 1.0, atol=0.0001)
    end

end

println("All embeddings utility tests passed!")
