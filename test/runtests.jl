using FlootyLlamaCpp
using Test

@testset "FlootyLlamaCpp.jl" begin
    @testset "Module loading" begin
        @test isdefined(Main, :FlootyLlamaCpp)
        @test isdefined(FlootyLlamaCpp, :LibLlama)
    end

    @testset "Types defined" begin
        @test isdefined(FlootyLlamaCpp, :LLamaModel)
        @test isdefined(FlootyLlamaCpp, :LLamaContext)
        @test isdefined(FlootyLlamaCpp, :Sampler)
        @test isdefined(FlootyLlamaCpp, :ChatMessage)
    end

    @testset "Functions defined" begin
        @test isdefined(FlootyLlamaCpp, :init_backend)
        @test isdefined(FlootyLlamaCpp, :free_backend)
        @test isdefined(FlootyLlamaCpp, :load_model)
        @test isdefined(FlootyLlamaCpp, :create_context)
        @test isdefined(FlootyLlamaCpp, :generate)
        @test isdefined(FlootyLlamaCpp, :tokenize)
        @test isdefined(FlootyLlamaCpp, :detokenize)
        @test isdefined(FlootyLlamaCpp, :apply_chat_template)
        @test isdefined(FlootyLlamaCpp, :system_info)
        @test isdefined(FlootyLlamaCpp, :supports_gpu_offload)
        @test isdefined(FlootyLlamaCpp, :hardware_backend)
        @test isdefined(FlootyLlamaCpp, :recommended_gpu_layers)
    end

    @testset "Hardware specialization" begin
        backend = FlootyLlamaCpp.hardware_backend()
        @test backend in (:metal, :cuda, :cpu)
        @test FlootyLlamaCpp.recommended_gpu_layers() ==
              (backend === :cpu ? 0 : -1)
    end

    @testset "Samplers defined" begin
        @test isdefined(FlootyLlamaCpp, :sampler_greedy)
        @test isdefined(FlootyLlamaCpp, :sampler_dist)
        @test isdefined(FlootyLlamaCpp, :sampler_top_k)
        @test isdefined(FlootyLlamaCpp, :sampler_top_p)
        @test isdefined(FlootyLlamaCpp, :sampler_min_p)
        @test isdefined(FlootyLlamaCpp, :sampler_temperature)
        @test isdefined(FlootyLlamaCpp, :sampler_penalties)
        @test isdefined(FlootyLlamaCpp, :sampler_chain)
    end

    @testset "ChatMessage construction" begin
        msg = FlootyLlamaCpp.ChatMessage("user", "Hello")
        @test msg.role == "user"
        @test msg.content == "Hello"
    end
end
