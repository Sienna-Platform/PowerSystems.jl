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
    @test parentmodule(which(IS.write_system_bundle, Tuple{System, String})) ===
          PowerSystems
end

const _BUNDLE_T0 = Dates.DateTime(2024, 1, 1)

_cost_keys(sys, T, name) =
    get_time_series_keys(get_operation_cost(get_component(T, sys, name)))

_load_without_series(dir; kwargs...) =
    from_file(dir; read_time_series_data = false, kwargs...)

@testset "a bundle loaded without time series keeps every cost key" begin
    sys = _ts_cost_fixture()
    mktempdir() do root
        dir = joinpath(root, "bundle")
        write_system_bundle(sys, dir)
        loaded = _load_without_series(dir)
        @test IS.loaded_without_time_series(loaded.data.time_series_manager)
        for (T, name, count) in (
            (ThermalStandard, "market_gen", 6),
            (ThermalStandard, "fuel_gen", 1),
            (Source, "import_source", 2),
        )
            expected = _cost_keys(sys, T, name)
            actual = _cost_keys(loaded, T, name)
            @test length(actual) == count
            @test actual == expected
            @test typeof.(actual) == typeof.(expected)
        end
    end
end

@testset "a System loaded without time series refuses reads and adds" begin
    sys = _ts_cost_fixture()
    mktempdir() do root
        dir = joinpath(root, "bundle")
        write_system_bundle(sys, dir)
        loaded = _load_without_series(dir)
        market = get_component(ThermalStandard, loaded, "market_gen")
        fuel = get_component(ThermalStandard, loaded, "fuel_gen")
        source = get_component(Source, loaded, "import_source")
        extra = SingleTimeSeries(
            "extra",
            TimeSeries.TimeArray(
                collect(_BUNDLE_T0:Dates.Hour(1):(_BUNDLE_T0 + Dates.Hour(23))),
                fill(1.0, 24),
            ),
        )
        for f in (
            () -> get_start_up(market, get_operation_cost(market); start_time = _BUNDLE_T0),
            () -> get_energy_input_cost(fuel; start_time = _BUNDLE_T0, len = 24),
            () -> get_import_variable_cost(
                source, get_operation_cost(source); start_time = _BUNDLE_T0),
            () -> add_time_series!(loaded, fuel, extra),
        )
            @test_throws ArgumentError f()
            @test_throws "read_time_series_data = false" f()
        end
    end
end

@testset "a System without time series round trips through a bundle" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do root
        dir = joinpath(root, "bundle")
        write_system_bundle(sys, dir)
        @test_throws IS.DataFormatError from_file(dir)
        loaded = _load_without_series(dir)
        @test get_name(loaded) == "bundle-fixture"
        @test get_description(loaded) == "round-trip check"
        gen = get_component(ThermalStandard, loaded, "g1")
        @test get_name(get_bus(gen)) == "b1"
        @test get_name(get_area(get_bus(gen))) == "a1"
        @test get_name(get_load_zone(get_bus(gen))) == "z1"
        @test get_name.(collect(get_supplemental_attributes(EmissionsData, gen))) ==
              ["g1_CO2"]
    end
end

@testset "read_time_series_data = false reads every from_file form" begin
    sys = _ts_cost_fixture()
    expected = _cost_keys(sys, ThermalStandard, "market_gen")
    mktempdir() do root
        to_file(sys, joinpath(root, "full"))
        to_file(sys, joinpath(root, "doc.json"))
        to_file(sys, joinpath(root, "arch.sns"))
        tsdir = mkpath(joinpath(root, "extract"))
        for (path, kwargs) in (
            (joinpath(root, "full"), (;)),
            (joinpath(root, "doc.json"), (;)),
            (joinpath(root, "arch.sns"), (; time_series_directory = tsdir)),
            (joinpath(root, "arch.sns"),
                (; time_series_directory = tsdir, time_series_read_only = true)),
        )
            loaded = _load_without_series(path; kwargs...)
            @test IS.loaded_without_time_series(loaded.data.time_series_manager)
            actual = _cost_keys(loaded, ThermalStandard, "market_gen")
            @test actual == expected
            @test typeof.(actual) == typeof.(expected)
            @test isempty(readdir(tsdir))
        end
    end
end

@testset "from_openapi refuses a storage path when told not to read time series" begin
    sys = _ts_cost_fixture()
    mktempdir() do root
        to_file(sys, joinpath(root, "full"))
        doc = PSY.PC.read_document(joinpath(root, "full", "system.json"))
        h5 = joinpath(root, "full", "time_series.h5")
        @test_throws ArgumentError from_openapi(
            System, doc; time_series_storage_path = h5, read_time_series_data = false)
        @test_throws "time_series_storage_path" from_openapi(
            System, doc; time_series_storage_path = h5, read_time_series_data = false)
        loaded = from_openapi(System, doc; read_time_series_data = false)
        @test IS.loaded_without_time_series(loaded.data.time_series_manager)
    end
end

@testset "a cost naming an association id with no row fails the load" begin
    sys = _ts_cost_fixture()
    start_up =
        get_start_up(get_operation_cost(get_component(ThermalStandard, sys, "market_gen")))
    start_up_id = IS.get_association_id(start_up)
    mktempdir() do root
        dir = joinpath(root, "bundle")
        write_system_bundle(sys, dir)
        path = joinpath(dir, "system.json")
        raw = JSON.parsefile(path; dicttype = Dict{String, Any})
        filter!(
            row -> row["association_id"] != start_up_id,
            raw["time_series_associations"],
        )
        write(path, JSON.json(raw))
        @test_throws ArgumentError _load_without_series(dir)
        @test_throws "association_id=$start_up_id" _load_without_series(dir)
    end
end

@testset "re-exporting a System loaded without time series" begin
    mktempdir() do root
        write_system_bundle(
            _file_io_fixture(; with_time_series = false),
            joinpath(root, "static"),
        )
        static = _load_without_series(joinpath(root, "static"))
        @test isnothing(write_system_bundle(static, joinpath(root, "static2")))
        @test readdir(joinpath(root, "static2")) == ["system.json"]

        write_system_bundle(_ts_cost_fixture(), joinpath(root, "ts"))
        with_costs = _load_without_series(joinpath(root, "ts"))
        @test_throws IS.DataFormatError write_system_bundle(
            with_costs,
            joinpath(root, "ts2"),
        )
        @test !ispath(joinpath(root, "ts2"))
        @test_throws IS.DataFormatError to_file(with_costs, joinpath(root, "ts3"))
    end
end

@testset "contract signatures" begin
    @test Base.kwarg_decl(which(from_file, Tuple{String})) ==
          [:read_time_series_data, Symbol("system_kwargs...")]
    @test Base.kwarg_decl(
        which(from_openapi, Tuple{Type{System}, PSY.PC.SystemDocument}),
    ) ==
          [:base_power, :time_series_storage_path, :read_time_series_data,
        Symbol("system_kwargs...")]
end
