@testset "write_system_bundle writes the document alone" begin
    sys = _ts_cost_fixture()
    mktempdir() do root
        dir = joinpath(root, "bundle")
        @test isnothing(write_system_bundle(sys, dir))
        @test readdir(dir) == ["system.json"]
        doc = PSY.PC.read_document(joinpath(dir, "system.json"))
        @test PSY.PC.get_time_series_storage_file(doc) == "time_series.h5"
        @test length(doc.time_series_associations) == 9
        @test_throws IS.DataFormatError from_file(dir)
        @test_throws "read_time_series_data = false" from_file(dir)
    end
end

@testset "write_system_bundle accepts an empty directory and refuses anything else" begin
    sys = _ts_cost_fixture()
    mktempdir() do root
        empty_dir = mkpath(joinpath(root, "empty"))
        @test isnothing(write_system_bundle(sys, empty_dir))
        @test readdir(empty_dir) == ["system.json"]

        @test_throws ArgumentError write_system_bundle(sys, empty_dir)
        @test_throws "not an empty directory" write_system_bundle(sys, empty_dir)
        @test readdir(empty_dir) == ["system.json"]

        other = mkpath(joinpath(root, "other"))
        write(joinpath(other, "notes.txt"), "keep")
        @test_throws ArgumentError write_system_bundle(sys, other)
        @test readdir(other) == ["notes.txt"]

        file = joinpath(root, "file")
        write(file, "keep")
        @test_throws ArgumentError write_system_bundle(sys, file)
        @test read(file, String) == "keep"
    end
end

@testset "write_system_bundle warns that subsystems are not written" begin
    sys = _ts_cost_fixture()
    add_subsystem!(sys, "area")
    mktempdir() do root
        @test_logs (:warn, r"subsystems") match_mode = :any write_system_bundle(
            sys,
            joinpath(root, "bundle"),
        )
    end
end

@testset "write_system_bundle is the InfrastructureSystems hook" begin
    @test PSY.write_system_bundle === IS.write_system_bundle
    @test parentmodule(which(IS.write_system_bundle, Tuple{System, String})) === PowerSystems
end
