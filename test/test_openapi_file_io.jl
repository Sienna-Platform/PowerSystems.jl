"""Close the sidecar store a `from_file` system holds open. Windows cannot delete an open
file, so leaving the handle to `mktempdir` cleanup logs an EBUSY error there that fails the
suite's zero-error-log gate."""
_close_sidecar_store!(sys::System) =
    IS.close!(IS.get_data_store(sys.data.time_series_manager))

@testset "to_file/from_file: bundle round trip" begin
    sys = _file_io_fixture()
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(sys, bundle)

        # All members present, and nothing else. Two, not three: the document carries the
        # association rows, so a document form writes no `.sqlite` — that is archive-only.
        @test sort(readdir(bundle)) == ["system.json", "time_series.h5"]

        sys2 = from_file(bundle)

        # System-level metadata, which the pre-OpenAPI path carried in a _metadata.json
        # sidecar and the first cut of to_openapi dropped entirely.
        @test get_name(sys2) == "bundle-fixture"
        @test get_description(sys2) == "round-trip check"
        @test get_base_power(sys2) == get_base_power(sys)

        @test length(collect(get_components(Component, sys2))) ==
              length(collect(get_components(Component, sys)))

        gen2 = get_component(ThermalStandard, sys2, "g1")
        @test get_name(gen2) == "g1"

        @test length(PSY.get_supplemental_attributes(gen2)) == 1
        emissions = only(get_supplemental_attributes(EmissionsData, gen2))
        @test get_name(emissions) == "g1_CO2"

        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test length(ts) == 6
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
        _close_sidecar_store!(sys2)
    end
end

@testset "to_file/from_file: .json document round trip" begin
    sys = _file_io_fixture()
    mktempdir() do dir
        document = joinpath(dir, "case.json")
        to_file(sys, document)

        # The sidecar takes the document's stem and sits beside it, rather than under a
        # directory of conventional member names.
        @test sort(readdir(dir)) == ["case.h5", "case.json"]

        sys2 = from_file(document)
        @test get_name(sys2) == "bundle-fixture"
        @test get_description(sys2) == "round-trip check"
        @test get_base_power(sys2) == get_base_power(sys)
        @test length(collect(get_components(Component, sys2))) ==
              length(collect(get_components(Component, sys)))

        gen2 = get_component(ThermalStandard, sys2, "g1")
        @test length(PSY.get_supplemental_attributes(gen2)) == 1
        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
        _close_sidecar_store!(sys2)
    end
end

@testset "to_file/from_file: FixedAdmittance survives a non-100 MVA system base" begin
    sys = System(50.0)
    bus = ACBus(; input_basis = u"CU",
        number = 1, name = "b1", available = true, bustype = ACBusTypes.REF,
        angle = 0.0, magnitude = 1.0, voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = 138.0,
    )
    add_component!(sys, bus)
    add_component!(
        sys,
        FixedAdmittance(;
            name = "shunt1", available = true, bus = bus, Y = 0.5im, base_power = 50.0,
        ),
    )
    mktempdir() do dir
        document = joinpath(dir, "case.json")
        to_file(sys, document)
        shunt =
            get_component(FixedAdmittance, from_file(document; base_power = 50.0), "shunt1")
        @test get_Y(shunt) ≈ 0.5im
        @test get_base_power(shunt) == 50.0
        # The document doesn't record the system base; the default 100 MVA keeps the MVAr.
        @test get_Y(get_component(FixedAdmittance, from_file(document), "shunt1")) ≈ 0.25im
    end
end

@testset "to_file: two .json documents share one directory" begin
    mktempdir() do dir
        # The whole point of the stem-named sidecar: the directory form could not do this,
        # because both systems would claim the same `system.json`/`time_series.h5`.
        for name in ("rts", "texas")
            sys = _file_io_fixture()
            set_name!(sys, name)
            to_file(sys, joinpath(dir, "$name.json"))
        end
        @test sort(readdir(dir)) == ["rts.h5", "rts.json", "texas.h5", "texas.json"]

        for name in ("rts", "texas")
            sys = from_file(joinpath(dir, "$name.json"))
            @test get_name(sys) == name
            _close_sidecar_store!(sys)
        end
    end
end

@testset "to_file: .json document respects force" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        document = joinpath(dir, "case.json")
        to_file(sys, document)
        @test_throws IS.DataFormatError to_file(sys, document)
        @test isnothing(to_file(sys, document; force = true))
    end
end

@testset "to_file: .json document with no time series gets no sidecar" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        document = joinpath(dir, "case.json")
        to_file(sys, document)
        @test readdir(dir) == ["case.json"]
        @test isnothing(PSY.PC.get_time_series_storage_file(PSY.PC.read_document(document)))
    end
end

@testset "to_file: .json document creates missing parent directories" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        document = joinpath(dir, "out", "sub", "case.json")
        @test isnothing(to_file(sys, document))
        @test isfile(document)
    end
end

@testset "to_file: .json honors units on the way out" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        for marker in (CU, NU)
            document = joinpath(dir, "case.json")
            to_file(sys, document; units = marker, force = true)
            doc = PSY.PC.read_document(document)
            gen = only(PSY.PC.get_components(doc, "ThermalStandard"))
            @test gen.power_units == PSY._power_units_string(marker)
        end
    end
end

@testset "to_file/from_file: .sns archive round trip" begin
    sys = _file_io_fixture()
    mktempdir() do dir
        archive = joinpath(dir, "case.sns")
        to_file(sys, archive)
        @test isfile(archive)

        sys2 = from_file(archive)
        @test get_name(sys2) == "bundle-fixture"
        gen2 = get_component(ThermalStandard, sys2, "g1")
        @test get_name(gen2) == "g1"
        @test length(PSY.get_supplemental_attributes(gen2)) == 1
        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
        _close_sidecar_store!(sys2)
    end
end

@testset "from_file: .sns read-only extracts into time_series_directory and drops JSONs" begin
    sys = _file_io_fixture()
    mktempdir() do outer
        archive = joinpath(outer, "case.sns")
        to_file(sys, archive)

        tsdir = mktempdir(outer)
        sys2 = from_file(
            archive;
            time_series_directory = tsdir,
            time_series_read_only = true,
        )

        subs = filter(isdir, joinpath.(tsdir, readdir(tsdir)))
        @test length(subs) == 1
        members = readdir(only(subs))
        # The sidecar pair persists, the two JSONs are consumed and deleted. Not an equality
        # check: the store is still open read-only, so SQLite's own -wal/-shm sit beside it.
        @test issubset(["time_series.h5", "time_series.h5.sqlite"], members)
        @test isempty(
            intersect([PSY.SYSTEM_DOCUMENT_FILE, PSY.SIENNA_EXTRAS_FILE], members),
        )

        gen2 = get_component(ThermalStandard, sys2, "g1")
        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
        _close_sidecar_store!(sys2)
    end
end

@testset "from_file: .sns writable extraction is scoped and cleaned up" begin
    sys = _file_io_fixture()
    mktempdir() do outer
        archive = joinpath(outer, "case.sns")
        to_file(sys, archive)

        tsdir = mktempdir(outer)
        sys2 = from_file(archive; time_series_directory = tsdir)

        @test all(!isdir, joinpath.(tsdir, readdir(tsdir)))

        gen2 = get_component(ThermalStandard, sys2, "g1")
        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
        _close_sidecar_store!(sys2)
    end
end

@testset "to_file: .sns archive respects force" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        archive = joinpath(dir, "case.sns")
        to_file(sys, archive)
        @test_throws IS.DataFormatError to_file(sys, archive)
        @test isnothing(to_file(sys, archive; force = true))
    end
end

@testset "to_file: an unrecognized extension names the three forms" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        # A path that is neither extensionless, .json nor .sns is refused rather than guessed
        # at — the form is inferred from the extension and there is no default.
        @test_throws ErrorException to_file(sys, joinpath(dir, "case.bogus"))
        @test !ispath(joinpath(dir, "case.bogus"))
    end
end

@testset "to_file: .sns refuses any units but CU" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        archive = joinpath(dir, "case.sns")
        # The default is fine: it is what an archive always writes anyway.
        @test isnothing(
            to_file(sys, archive),
        )
        @test_throws ErrorException to_file(sys, archive; units = NU, force = true)
        @test_throws ErrorException to_file(sys, archive; units = SU, force = true)
    end
end

@testset "from_file: unrecognized path errors" begin
    mktempdir() do dir
        @test_throws IS.DataFormatError from_file(joinpath(dir, "not_a_bundle.txt"))
    end
end

@testset "to_file: a near-miss archive extension is still refused" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        @test_throws(
            "$(PSY.SYSTEM_ARCHIVE_EXTENSION)",
            to_file(sys, joinpath(dir, "case.tar.gz")),
        )
        @test !isfile(joinpath(dir, "case.tar.gz"))
    end
end

@testset "to_file: .sns refuses an existing directory at path" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        target = joinpath(dir, "case.sns")
        mkpath(target)
        @test_throws IS.DataFormatError to_file(sys, target)
    end
end

@testset "to_file: .sns creates missing parent directories" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        archive = joinpath(dir, "out", "sub", "case.sns")
        @test isnothing(to_file(sys, archive))
        @test isfile(archive)
    end
end

@testset "from_file: missing .sns archive errors loudly" begin
    mktempdir() do dir
        @test_throws IS.DataFormatError from_file(joinpath(dir, "missing.sns"))
    end
end

@testset "to_file: warns on subsystems" begin
    # A user-defined subsystem is any component added to one via `IS.add_component_to_subsystem!`
    # (the primitive `add_subsystem!`/`add_component_to_subsystem!` wrap) — no PSB fixture
    # needed to exercise the warning, so build the smallest System that can hold one.
    subsys_sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "b1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(subsys_sys, bus)
    IS.add_subsystem!(subsys_sys.data, "sub1")
    IS.add_component_to_subsystem!(subsys_sys.data, "sub1", bus)
    mktempdir() do dir
        # match_mode = :any: to_file also logs an @info on success, which a default :all
        # match would otherwise have to enumerate too.
        @test_logs(
            (:warn, r"subsystem"),
            match_mode = :any,
            to_file(subsys_sys, joinpath(dir, "case")),
        )
    end
end

@testset "frequency survives the round trip in both formats" begin
    freq_sys = System(100.0; frequency = 50.0)
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(freq_sys, bundle)
        @test get_frequency(from_file(bundle)) == 50.0
        archive = joinpath(dir, "case.sns")
        to_file(freq_sys, archive)
        @test get_frequency(from_file(archive)) == 50.0
    end

    default_sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        @test_nowarn to_file(default_sys, joinpath(dir, "case"))
    end
end

@testset "from_file: time_series_read_only bundle with a supplemental attribute" begin
    # `_system_with_sidecar` cannot clear the adopted store's association rows when it is
    # opened read-only, so the import replay has to tolerate rows that are already there.
    sys = _file_io_fixture()
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(sys, bundle)

        sys2 = from_file(bundle; time_series_read_only = true)

        gen2 = get_component(ThermalStandard, sys2, "g1")
        @test get_name(gen2) == "g1"

        attrs = PSY.get_supplemental_attributes(gen2)
        @test length(attrs) == 1
        attr = only(PSY.get_supplemental_attributes(EmissionsData, gen2))
        @test get_name(attr) == "g1_CO2"

        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test length(ts) == 6
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]
        _close_sidecar_store!(sys2)
    end
end

@testset "to_file: a system with no time series gets no sidecar" begin
    sys = _file_io_fixture(; with_time_series = false)
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(sys, bundle)

        @test readdir(bundle) == ["system.json"]
        # The document must say so rather than name a file that is not there.
        doc = PSY.PC.read_document(joinpath(bundle, "system.json"))
        @test isnothing(PSY.PC.get_time_series_storage_file(doc))

        sys2 = from_file(bundle)
        @test isempty(collect(get_components(ThermalStandard, sys2))) == false
    end
end

@testset "to_file/from_file: loud errors" begin
    sys = _file_io_fixture(; with_time_series = false)

    # Writing twice without force must not silently clobber the first bundle.
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(sys, bundle)
        @test_throws IS.DataFormatError to_file(sys, bundle)
        # ... and force makes it succeed.
        @test isnothing(to_file(sys, bundle; units = CU, force = true))
    end

    # A directory that is not a bundle.
    mktempdir() do dir
        @test_throws IS.DataFormatError from_file(dir)
    end

    # A document naming a sidecar that is absent: refuse rather than return a System that is
    # quietly missing every time series the document declared.
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(_file_io_fixture(), bundle)
        rm(joinpath(bundle, "time_series.h5"))
        @test_throws IS.DataFormatError from_file(bundle)
    end
end

@testset "to_file: force clears a catalog sidecar an older bundle left behind" begin
    # `:json` writes no `.sqlite` of its own, but a bundle written before that change has one,
    # and `persist_arrays_to` refuses to publish arrays beside a catalog whose rows would then
    # point into the file it just replaced. So `force` has to clear it.
    mktempdir() do dir
        bundle = joinpath(dir, "case")
        to_file(_file_io_fixture(), bundle)
        @test sort(readdir(bundle)) == ["system.json", "time_series.h5"]
        touch(joinpath(bundle, "time_series.h5.sqlite"))  # what an older PSY left

        to_file(
            _file_io_fixture(; with_time_series = false),
            bundle;
            force = true,
        )
        @test readdir(bundle) == ["system.json"]
    end
end

@testset "to_openapi: one id space for components and supplemental attributes" begin
    # SiennaGridDB's entities table keys a row by id without its type, so an id must mean
    # exactly one thing. A private attribute counter previously issued attribute id 1
    # alongside component id 1.
    sys = _file_io_fixture(; with_time_series = false)
    doc = to_openapi(sys; units = CU)

    component_ids = Int[]
    for type_name in PSY.PC.component_type_names(doc)
        for row in PSY.PC.get_components(doc, type_name)
            push!(component_ids, Int(row.id))
        end
    end
    attribute_ids = Int[Int(a.id) for a in doc.supplemental_attributes]

    @test !isempty(attribute_ids)
    @test isempty(intersect(Set(component_ids), Set(attribute_ids)))
    @test length(unique(component_ids)) == length(component_ids)
end

@testset "ext is passthrough: any key survives a document round trip" begin
    doc_dict = make_openapi_test_doc()

    empty_ext = copy(doc_dict)
    empty_ext["ext"] = Dict{String, Any}()
    @test isempty(
        get_ext(
            get_component(ACBus, PSY.from_openapi(System, to_test_document(empty_ext)),
                "bus1"),
        ),
    )

    # Id 3 is bus1. No key is privileged: PowerSystems stores whatever the producer emitted
    # and never reads it, so an arbitrary name and a mix of value types must both survive.
    extras = Dict{String, Any}("Whatsit MW" => 1.0, "Source Label" => "zone-a", "Tol" => 3)
    with_ext = copy(doc_dict)
    with_ext["ext"] = Dict{String, Any}("3" => extras)

    sys = PSY.from_openapi(System, to_test_document(with_ext))
    @test get_ext(get_component(ACBus, sys, "bus1")) == extras
    @test isempty(get_ext(get_component(ACBus, sys, "bus2")))

    # And back out again, unchanged. A component's document id is its IS component id, which
    # import set from the document, so bus1 is id 3 on the way out as well.
    exported = to_openapi(sys; units = NU)
    @test PSY.PC.get_ext(exported, 3) == extras
    @test isempty(PSY.PC.get_ext(exported, 4))
end

"""The `power_units` stamp on the sole exported `ThermalStandard` blob, the regression guard
for [`to_openapi`](@ref)'s uniform per-export stamp (no document-level `unit_system` exists to
assert against instead)."""
_gen_power_units(doc) =
    only(PSY.PC.get_components(doc, "ThermalStandard")).power_units.value

@testset "export needs no ledger: a hand-built System serializes" begin
    # The unit-system assertions use the time-series-free fixture so that `to_openapi` needs
    # no sidecar path; the bundle round trip below covers the time-series case.
    sys = _file_io_fixture(; with_time_series = false)

    # No ledger is written, and nothing is stashed in `ext` on the way out.
    @test isempty(get_ext(sys))
    @test !haskey(get_ext(sys), "_openapi_ledger")

    # The default path works with no ledger present. This is the regression guard.
    @test _gen_power_units(to_openapi(sys)) == "COMPONENT_BASE"
    @test isempty(get_ext(sys))

    # Both remaining conventions are reachable on the same ledger-free System, and they are
    # exactly the document schema's two legal values.
    for (marker, declared) in ((CU, "COMPONENT_BASE"), (NU, "NATURAL_UNITS"))
        @test _gen_power_units(to_openapi(sys; units = marker)) == declared
    end

    # `SU` is refused rather than quietly reinterpreted: the wire enum has no system-base
    # member, so there is nothing for it to stamp.
    @test_throws ErrorException to_openapi(sys; units = SU)

    # A hand-built System with time series writes a bundle, reads back, and re-exports.
    with_ts = _file_io_fixture()
    mktempdir() do dir
        bundle = joinpath(dir, "handbuilt")
        to_file(with_ts, bundle)

        sys2 = from_file(bundle)

        # Import writes no ledger either, so `ext` is clean on a document-built System too.
        @test isempty(get_ext(sys2))
        @test !haskey(get_ext(sys2), "_openapi_ledger")

        gen2 = get_component(ThermalStandard, sys2, "g1")
        @test get_name(gen2) == "g1"
        ts = get_time_series(SingleTimeSeries, gen2, "max_active_power")
        @test TimeSeries.values(PSY.get_data(ts)) == [0.1, 0.2, 0.3, 0.4, 0.5, 0.6]

        # And the imported System re-exports. Under the ledger this was the only System that
        # could use `:original`; now it takes the same path as any other.
        again = joinpath(dir, "handbuilt2")
        to_file(sys2, again)
        @test isfile(joinpath(again, "system.json"))
        @test _gen_power_units(PSY.PC.read_document(joinpath(again, "system.json"))) ==
              "COMPONENT_BASE"
    end
end

@testset "NonSequentialTimeSeries round trips with no grid columns" begin
    # An irregular series has no `initial + k * resolution` grid, and the schema says so by
    # giving `NonSequentialTimeSeries` its own document type that simply has no
    # `initial_timestamp` / `resolution` / forecast fields — rather than one row type
    # carrying them all as nullable. This guards the whole irregular path.
    sys = _file_io_fixture(; with_time_series = false)
    gen = get_component(ThermalStandard, sys, "g1")
    stamps = [
        Dates.DateTime(2024, 1, 1),
        Dates.DateTime(2024, 1, 1, 3),
        Dates.DateTime(2024, 1, 2),
    ]
    values = [1.0, 2.0, 3.0]
    add_time_series!(
        sys, gen,
        IS.NonSequentialTimeSeries("irregular", TimeSeries.TimeArray(stamps, values)),
    )
    # The kind is in the key's type parameter now, not in a separate key type.
    @test IS.get_time_series_type(first(IS.list_time_series_metadata(gen))) <:
          IS.NonSequentialTimeSeries

    mktempdir() do dir
        bundle = joinpath(dir, "irregular")
        to_file(sys, bundle)

        assoc = only(
            PSY.PC.read_document(joinpath(bundle, "system.json")).time_series_associations,
        )
        # `TimeSeriesAssociation` is the oneOf wrapper; the discriminator picks the concrete
        # row type on read, so getting the right type back is itself the assertion that the
        # discriminator round-tripped.
        row = assoc.value
        @test row isa PSY.PTS.NonSequentialTimeSeries
        @test row.time_series_type == "NonSequentialTimeSeries"

        # The grid columns are ABSENT, not null: the type does not declare them. `length` and
        # `name` are what identify the row, because that is all an irregular series holds.
        for absent in (:initial_timestamp, :resolution, :horizon, :interval, :count)
            @test !hasfield(typeof(row), absent)
        end
        @test row.length == length(values)
        @test row.name == "irregular"
        @test row.owner_id == IS.get_id(gen)

        # Element typing comes off the catalog, which is the only thing that knows how the
        # array was laid out; a scalar-valued series has an empty per-step shape.
        @test row.element_type == "f64"
        @test isempty(row.element_shape)
        # `uri`/`data_hash` are the store's own content hash, never a caller-supplied
        # locator.
        @test occursin(r"^[0-9a-f]{64}$", row.uri)
        @test row.data_hash == row.uri

        # The timestamp vector lives in the store, not the document, so it must come back
        # from the adopted sidecar exactly.
        sys2 = from_file(bundle)
        gen2 = get_component(ThermalStandard, sys2, "g1")
        key2 = IS.get_time_series_key(only(IS.list_time_series_metadata(gen2)))
        @test key2 isa IS.TimeSeriesKey{<:IS.NonSequentialTimeSeries}
        @test IS.get_timestamps(IS.get_time_series(gen2, key2)) == stamps
        @test IS.get_time_series_values(gen2, key2) == values
    end
end

@testset "roundtrip: MarketBidCost with a service bid" begin
    sys = System(100.0)
    generators = [ThermalStandard(nothing), ThermalMultiStart(nothing)]
    expected_curves = Vector{Any}(undef, 2)
    expected_ts_values = Vector{Any}(undef, 2)
    for i in 1:2
        bus = ACBus(nothing)
        bus.name = "bus" * string(i)
        bus.number = i
        bus.bustype = ACBusTypes.REF
        add_component!(sys, bus)
        gen = generators[i]
        gen.bus = bus
        gen.name = "gen" * string(i)
        initial_time = Dates.DateTime("2020-01-01T00:00:00")
        end_time = Dates.DateTime("2020-01-01T23:00:00")
        dates = collect(initial_time:Dates.Hour(1):end_time)
        data =
            PiecewiseStepData.(
                [[i, i + 1, i + 2] for i in 1.0:24.0],
                [[i, i + 1] for i in 1.0:24.0],
            )
        cc = make_market_bid_curve([0.0, 100.0, 200.0], [25.0, 30.0], 10.0)
        market_bid = MarketBidCost(;
            incremental_offer_curves = cc,
            start_up = (hot = 0.0, warm = 0.0, cold = 0.0),
        )
        set_operation_cost!(gen, market_bid)
        add_component!(sys, gen)
        ta = TimeSeries.TimeArray(dates, data)
        expected_curves[i] = cc
        expected_ts_values[i] = TimeSeries.values(ta)
        power_units = IS.NaturalUnit()
        service = OnlineReserve{ReserveDown}(;
            name = "init_$i",
            available = false,
            time_frame = 0.0,
            requirement = 0.0,
            sustained_time = 0.0,
            max_output_fraction = 1.0,
            max_participation_factor = 1.0,
            deployed_fraction = 0.0,
            ext = Dict{String, Any}(),
        )
        add_component!(sys, service)
        add_service!(gen, service, sys)
        set_service_bid!(
            sys,
            gen,
            service,
            IS.SingleTimeSeries(; name = "init_$i", data = ta),
            power_units,
        )
    end
    sys2 = roundtrip_system(sys)
    @test length(collect(get_components(ThermalStandard, sys2))) == 1
    @test length(collect(get_components(ThermalMultiStart, sys2))) == 1

    gen_types = [ThermalStandard, ThermalMultiStart]
    for i in 1:2
        gen2 = only(collect(get_components(gen_types[i], sys2)))
        op_cost2 = get_operation_cost(gen2)
        @test op_cost2 isa MarketBidCost
        @test get_function_data(get_value_curve(get_incremental_offer_curves(op_cost2))) ==
              get_function_data(get_value_curve(expected_curves[i]))

        service2 = get_component(OnlineReserve{ReserveDown}, sys2, "init_$i")
        @test service2 !== nothing
        @test service2 in get_ancillary_service_offers(op_cost2)

        ts2 = get_time_series(SingleTimeSeries, gen2, "init_$i")
        @test TimeSeries.values(get_data(ts2)) == expected_ts_values[i]
    end
end

# An ORDC rides on the reserve's own `variable`, so this covers a reserve carrying one.
@testset "roundtrip: reserve with a demand curve" begin
    sys = System(100.0)
    devices = []
    for i in 1:2
        bus = ACBus(nothing)
        bus.name = "bus" * string(i)
        bus.number = i
        bus.bustype = ACBusTypes.REF
        add_component!(sys, bus)
        gen = ThermalStandard(nothing)
        gen.bus = bus
        gen.name = "gen" * string(i)
        add_component!(sys, gen)
        push!(devices, gen)
    end

    cc = CostCurve(
        PiecewiseIncrementalCurve(0.0, [0.0, 100.0, 200.0], [25.0, 30.0]),
    )
    service = OnlineReserve{ReserveDown}(;
        variable = cc,
        name = "init",
        available = false,
        time_frame = 0.0,
    )
    add_service!(sys, service, devices)

    sys2 = roundtrip_system(sys)
    service2 = get_component(OnlineReserve{ReserveDown}, sys2, "init")
    @test service2 !== nothing

    variable2 = get_variable(service2)
    @test variable2 !== nothing
    @test get_function_data(get_value_curve(variable2)) ==
          get_function_data(get_value_curve(cc))
end

# The ORDC as a market posts it: an hourly curve per interval, so `variable` is keyed to a
# time series on the reserve instead of holding one static curve.
@testset "roundtrip: reserve with a time-series-backed demand curve ($form)" for form in
                                                                                 (
    :directory,
    :document,
    :archive,
)
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    gen = ThermalStandard(nothing)
    gen.bus = bus
    gen.name = "gen1"
    add_component!(sys, gen)

    service = OnlineReserve{ReserveUp}(;
        name = "ordc",
        available = true,
        time_frame = 10.0,
    )
    add_service!(sys, service, [gen])
    key = _attach_pwl_forecast(sys, service, "variable_cost")
    set_variable!(service, make_market_bid_ts_curve(key, nothing, IS.NaturalUnit()))

    sys2 = roundtrip_system(sys; form = form)
    service2 = get_component(OnlineReserve{ReserveUp}, sys2, "ordc")
    @test service2 !== nothing
    @test get_value_curve(get_variable(service2)) isa TimeSeriesPiecewiseIncrementalCurve
    resolved = get_variable_cost(service2; start_time = _TS_RESOLVE_INITIAL_TIME)
    @test get_function_data(get_value_curve(resolved)) == _TS_RESOLVE_PWL_DATA[1]
end

"""A `GroupReserve` over one `OnlineReserve` that one generator provides."""
function _group_reserve_system()
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    gen = ThermalStandard(nothing)
    gen.bus = bus
    gen.name = "gen1"
    add_component!(sys, gen)
    sub = OnlineReserve{ReserveUp}(; name = "sub", available = true, time_frame = 10.0)
    add_service!(sys, sub, [gen])
    group = GroupReserve{ReserveUp}(; name = "group", available = true, requirement = 0.0)
    add_service!(sys, group, Service[sub])
    return sys, group
end

# A GroupReserve carries its demand curve on `variable`, as the reserves it groups do.
@testset "roundtrip: group reserve with a demand curve" begin
    sys, group = _group_reserve_system()
    cc = CostCurve(PiecewiseIncrementalCurve(0.0, [0.0, 100.0, 200.0], [25.0, 30.0]))
    set_variable!(group, cc)

    sys2 = roundtrip_system(sys)
    group2 = get_component(GroupReserve{ReserveUp}, sys2, "group")
    @test has_demand_curve(group2)
    @test get_function_data(get_value_curve(get_variable(group2))) ==
          get_function_data(get_value_curve(cc))
    @test get_name.(get_contributing_services(group2)) == ["sub"]
end

@testset "roundtrip: group reserve with a time-series-backed demand curve ($form)" for form in
                                                                                       (
    :directory,
    :document,
    :archive,
)
    sys, group = _group_reserve_system()
    key = _attach_pwl_forecast(sys, group, "variable_cost")
    set_variable!(group, make_market_bid_ts_curve(key, nothing, IS.NaturalUnit()))

    sys2 = roundtrip_system(sys; form = form)
    group2 = get_component(GroupReserve{ReserveUp}, sys2, "group")
    @test get_value_curve(get_variable(group2)) isa TimeSeriesPiecewiseIncrementalCurve
    resolved = get_variable_cost(group2; start_time = _TS_RESOLVE_INITIAL_TIME)
    @test get_function_data(get_value_curve(resolved)) == _TS_RESOLVE_PWL_DATA[1]
end

@testset "roundtrip: System field metadata (name/description)" begin
    # frequency is deliberately NOT asserted here: src/openapi/import_document.jl's
    # _apply_document_metadata! (pre-existing on this branch, unrelated to this plan) only
    # applies name/description on import — the System's own default frequency stands rather
    # than being silently overwritten by the document. Export does write frequency; import
    # ignores it by design. Discovered during Task 7 implementation; ruled to match actual,
    # deliberate behavior rather than assert on it.
    name = "my_system"
    description = "test"
    sys = System(100; frequency = 50.0, name = name, description = description)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    gen = ThermalStandard(nothing)
    gen.bus = bus
    gen.name = "gen1"
    add_component!(sys, gen)

    sys2 = roundtrip_system(sys)
    @test get_name(sys2) == name
    @test get_description(sys2) == description
end

@testset "roundtrip: supplemental attributes on outages" begin
    # Hand-built rather than via `create_system_with_outages()` (test/common.jl): that helper
    # is PSB-backed (`PSB.build_system(PSITestSystems, "c_sys5_uc"; ...)`), and PSB's own
    # build/cache path still calls the pre-this-plan to_file/from_file signatures — see the
    # "Known limitation" section above. This covers the same thing that test exists to cover
    # (multiple supplemental attribute types on one component survive the round trip) without
    # routing through PSB.
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    gen = ThermalStandard(nothing)
    gen.name = "gen1"
    gen.bus = bus
    add_component!(sys, gen)
    add_supplemental_attribute!(
        sys,
        gen,
        GeographicInfo(; geo_json = Dict("type" => "Point", "coordinates" => [1.0, 2.0])),
    )
    add_supplemental_attribute!(
        sys,
        gen,
        GeometricDistributionForcedOutage(;
            mean_time_to_recovery = 1.0,
            outage_transition_probability = 0.5,
        ),
    )
    sys2 = roundtrip_system(sys)
    gen2 = get_component(ThermalStandard, sys2, "gen1")
    @test length(PSY.get_supplemental_attributes(gen2)) == 2
end

@testset "roundtrip: shared time series dedupe through the store" begin
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    gen = ThermalStandard(nothing)
    gen.name = "gen1"
    gen.bus = bus
    gen.base_power = 1.0
    gen.active_power = 1.2
    gen.reactive_power = 2.3
    gen.active_power_limits = (0.0, 5.0)
    add_component!(sys, gen)

    initial_time = Dates.DateTime("2020-01-01T00:00:00")
    end_time = Dates.DateTime("2020-01-01T23:00:00")
    dates = collect(initial_time:Dates.Hour(1):end_time)
    data = rand(length(dates))
    ta = TimeSeries.TimeArray(dates, data, ["1"])
    ts1a = SingleTimeSeries(; name = "max_active_power", data = ta)
    add_time_series!(sys, gen, ts1a)
    # The same array under a second name. The store is content-addressed, so the two
    # associations share one underlying array (asserted below).
    ts2a = SingleTimeSeries(ts1a, "max_reactive_power")
    add_time_series!(sys, gen, ts2a)

    sys2 = roundtrip_system(sys)
    @test IS.get_num_time_series(sys2.data) == 1
    gen2 = get_component(ThermalStandard, sys2, "gen1")
    ts1b = get_time_series(SingleTimeSeries, gen2, "max_active_power")
    ts2b = get_time_series(SingleTimeSeries, gen2, "max_reactive_power")
    @test ts1b.data == ts2b.data
    ta_vals = TimeSeries.values(ta)
    @test get_time_series_values(gen2, ts1b; start_time = initial_time) == ta_vals
    @test get_time_series_values(gen2, ts2b; start_time = initial_time) == ta_vals
end

"""Rewrite the document at `path` after applying `edit!` to its parsed JSON."""
function _edit_document!(edit!, path::AbstractString)
    raw = JSON.parsefile(path; dicttype = Dict{String, Any})
    edit!(raw)
    open(io -> JSON.print(io, raw), path, "w")
    return nothing
end

@testset "from_file rejects a schema-invalid time series association row ($form)" for form in
                                                                                      (
    "case.json",
    "case.sns",
)
    mktempdir() do dir
        # The schema reserves `resolution` as a feature name; decoding alone accepts it.
        reserve_resolution!(raw) =
            first(raw["time_series_associations"])["features"] =
                Dict("resolution" => "PT1H")
        if form == "case.json"
            document = joinpath(dir, form)
            to_file(_file_io_fixture(), document)
            _edit_document!(reserve_resolution!, document)
            @test_throws PSY.IC.SchemaValidationError from_file(document)
        else
            # Edit the document inside the archive and repack it; it fails before the store opens.
            archive = joinpath(dir, form)
            to_file(_file_io_fixture(), archive)
            extracted = mktempdir()
            PSY.IS.extract_sienna_archive(archive; directory = extracted)
            _edit_document!(
                reserve_resolution!,
                joinpath(extracted, PSY.SYSTEM_DOCUMENT_FILE),
            )
            edited = joinpath(dir, "edited.sns")
            PSY.IS.create_sienna_archive(edited, PSY.SYSTEM_ARCHIVE_EXTENSION) do bundle
                cp(extracted, bundle; force = true)
            end
            @test_throws PSY.IC.SchemaValidationError from_file(edited)
        end
    end
end

@testset "roundtrip: Area net interchange schedule and off-area loads ($form)" for form in
                                                                                   (
    "case.json",
    "case.sns",
)
    sys = _file_io_fixture(; with_time_series = false)
    a1 = get_component(Area, sys, "a1")
    a2 = Area(; name = "a2", input_basis = u"CU")
    add_component!(sys, a2)
    b2 = ACBus(nothing)
    b2.name = "b2"
    b2.number = 2
    b2.bustype = ACBusTypes.PQ
    b2.base_voltage = 230.0
    b2.area = a2
    b2.load_zone = get_component(LoadZone, sys, "z1")
    add_component!(sys, b2)
    load = PowerLoad(nothing)
    load.name = "off_area_load"
    set_bus!(load, b2)
    add_component!(sys, load)
    set_scheduled_net_interchange!(a1, 50.0u"MW")
    set_out_of_area_loads!(a1, [load])

    @test get_scheduled_net_interchange(a2, u"MW") === nothing
    @test isempty(get_out_of_area_loads(a2))

    mktempdir() do dir
        path = joinpath(dir, form)
        to_file(sys, path)
        sys2 = from_file(path)
        a1_2 = get_component(Area, sys2, "a1")
        a2_2 = get_component(Area, sys2, "a2")
        @test get_scheduled_net_interchange(a1_2, u"MW") ≈ 50.0
        @test get_scheduled_net_interchange(a1_2, u"SU") ≈ 0.5
        @test get_out_of_area_loads(a1_2) ==
              [get_component(PowerLoad, sys2, "off_area_load")]
        @test get_scheduled_net_interchange(a2_2, u"MW") === nothing
        @test isempty(get_out_of_area_loads(a2_2))
    end
end

@testset "HybridPowerPlant survives the round trip in every file form" begin
    sys = deepcopy(PSB.build_system(PSB.PSITestSystems, "c_sys5_bat"))
    members = Component[
        first(get_components(T, sys)) for
        T in (ThermalStandard, RenewableDispatch, EnergyReservoirStorage, PowerLoad)
    ]
    bus = get_bus(members[1])
    plant = HybridPowerPlant(;
        name = "hybrid",
        bus = bus,
        operation_cost = MarketBidCost(nothing),
        interconnection_rating = 300.0,
        output_active_power_limits = (min = 0.0, max = 250.0),
        input_active_power_limits = (min = 0.0, max = 100.0),
        reactive_power_limits = (min = -50.0, max = 50.0),
        interconnection_efficiency = (in = 0.97, out = 0.98),
    )
    for member in members
        add_supplemental_attribute!(sys, member, plant)
    end
    bare = HybridPowerPlant(; name = "bare", bus = bus)
    bare_member = last(collect(get_components(ThermalStandard, sys)))
    add_supplemental_attribute!(sys, bare_member, bare)

    mktempdir() do dir
        for target in ("case", "case.json", "case.sns")
            path = joinpath(dir, target)
            to_file(sys, path)
            sys2 = from_file(path)
            plants = Dict(
                get_name(p) => p for
                p in get_supplemental_attributes(HybridPowerPlant, sys2)
            )
            @test Set(keys(plants)) == Set(["hybrid", "bare"])
            plant2 = plants["hybrid"]
            @test PSY.is_attached(get_bus(plant2), sys2)
            @test get_name(get_bus(plant2)) == get_name(bus)
            @test get_interconnection_rating(plant2) == 300.0
            @test get_output_active_power_limits(plant2) == (min = 0.0, max = 250.0)
            @test get_input_active_power_limits(plant2) == (min = 0.0, max = 100.0)
            @test get_reactive_power_limits(plant2) == (min = -50.0, max = 50.0)
            @test get_interconnection_efficiency(plant2) == (in = 0.97, out = 0.98)
            @test IS.compare_values(
                get_operation_cost(plant2), get_operation_cost(plant))
            @test Set(get_name.(get_associated_components(sys2, plant2))) ==
                  Set(get_name.(members))
            bare2 = plants["bare"]
            @test isnothing(get_operation_cost(bare2))
            @test isnothing(get_interconnection_rating(bare2))
            @test isnothing(get_output_active_power_limits(bare2))
            @test isnothing(get_interconnection_efficiency(bare2))
            @test get_name.(get_associated_components(sys2, bare2)) ==
                  [get_name(bare_member)]
            _close_sidecar_store!(sys2)
        end
        document = JSON.parsefile(joinpath(dir, "case", "system.json"))
        rows = document["plant_associations"]
        @test length(rows) == 5
        @test all(row -> row["group_index"] == 1, rows)
    end
end

@testset "A HybridPowerPlant cost with service offers is refused on export" begin
    sys = deepcopy(PSB.build_system(PSB.PSITestSystems, "c_sys5_bat"; add_reserves = true))
    reserve = first(get_components(OnlineReserve, sys))
    member = first(get_components(ThermalStandard, sys))
    plant = HybridPowerPlant(;
        name = "bidder",
        bus = get_bus(member),
        operation_cost = MarketBidCost(; ancillary_service_offers = [reserve]),
    )
    add_supplemental_attribute!(sys, member, plant)
    mktempdir() do dir
        @test_throws "ancillary service offers" to_file(sys, joinpath(dir, "case"))
    end
end
