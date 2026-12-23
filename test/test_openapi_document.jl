# Document-level OpenAPI import path. A small synthetic document exercises the
# dependency-ordered component pass, reserve membership, time series adoption from a real
# InfraStore sidecar and every loud-error path.

# The shared document fixture lives in common.jl (`make_openapi_test_doc`,
# `openapi_raw`), also used by test_openapi_export.jl.

"""Build a real InfraStore sidecar holding one `SingleTimeSeries` owned by document id
`owner_id`, and return `(path, values, resolution, initial_timestamp)`.

The store's catalog is the association table — it keys the series by owner id, name, type
and resolution — so the document carries no `time_series_associations` row for it. Import
adopts this store wholesale; `owner_id` is a *document* id, which is what the imported
component's id is set to.
"""
function _openapi_test_sidecar(dir; owner_id = 7, owner_type = "PowerLoad")
    timestamps = [
        Dates.DateTime(2024, 1, 1, 0),
        Dates.DateTime(2024, 1, 1, 1),
        Dates.DateTime(2024, 1, 1, 2),
    ]
    values = [0.5, 0.6, 0.7]
    series = SingleTimeSeries(;
        name = "max_active_power",
        data = TimeSeries.TimeArray(timestamps, values),
    )
    path = joinpath(dir, "doc_time_series_storage.h5")
    store = IS.Store(; in_memory = true)
    try
        IS.add_time_series!(
            store,
            owner_id,
            owner_type,
            IS.get_owner_category(IS.InfrastructureSystemsComponent),
            series,
        )
        IS.serialize(store, path)
    finally
        IS.close!(store)
    end
    return (
        path = path,
        values = values,
        resolution = Dates.Hour(1),
        initial_timestamp = timestamps[1],
    )
end

@testset "from_openapi(System, doc): end-to-end synthetic document" begin
    mktempdir() do dir
        sidecar = _openapi_test_sidecar(dir)
        doc = make_openapi_test_doc()
        # The sidecar carries the series and its metadata; the document only names the file.
        doc["time_series_storage_file"] = basename(sidecar.path)

        sys = PSY.from_openapi(
            System, to_test_document(doc); time_series_storage_path = sidecar.path,
        )

        # Component counts.
        @test length(collect(get_components(Area, sys))) == 1
        @test length(collect(get_components(LoadZone, sys))) == 1
        @test length(collect(get_components(ACBus, sys))) == 2
        @test length(collect(get_components(Arc, sys))) == 1
        @test length(collect(get_components(ThermalStandard, sys))) == 1
        @test length(collect(get_components(PowerLoad, sys))) == 1
        @test length(collect(get_components(OnlineReserve, sys))) == 1
        @test length(collect(get_components(FixedAdmittance, sys))) == 1

        # A resolved reference: bus2's area/load_zone are the actual objects, not copies.
        bus2 = get_component(ACBus, sys, "bus2")
        @test get_name(get_area(bus2)) == "area1"
        @test get_name(get_load_zone(bus2)) == "lz1"

        # COMPONENT_MVAR divides by the document's system base
        # (100 MVA) to land on PSY's SYSTEM_BASE pu storage: -50 MVAr / 100 MVA.
        shunt = get_component(FixedAdmittance, sys, "shunt1")
        @test get_bus(shunt) === bus2
        @test get_Y(shunt) == Complex(0.0, -0.5)

        # Reserve device membership, from a service_associations row.
        gen = get_component(ThermalStandard, sys, "gen1")
        reserve = get_component(OnlineReserve, sys, "spin_up")
        @test has_service(gen, reserve)

        # Time series, adopted from the InfraStore sidecar.
        load = get_component(PowerLoad, sys, "load1")
        ts = get_time_series(SingleTimeSeries, load, "max_active_power")
        @test get_resolution(ts) == sidecar.resolution
        @test TimeSeries.values(get_data(ts)) == sidecar.values
        @test first(TimeSeries.timestamp(get_data(ts))) == sidecar.initial_timestamp
    end
end

@testset "from_openapi(System, doc): loud errors" begin
    mktempdir() do dir
        sidecar = _openapi_test_sidecar(dir)

        # Unconverted component type: no from_openapi registered for "FooBarType".
        doc = make_openapi_test_doc()
        doc["components"]["FooBarType"] = [Dict{String, Any}("id" => 999)]
        @test_throws DocumentError PSY.from_openapi(System, to_test_document(doc))

        # Unresolved entity_id on a service-membership row: service_id (8) resolves to
        # the real "spin_up" reserve, but no component exists under entity_id 999.
        doc = make_openapi_test_doc()
        doc["service_associations"] = [
            Dict{String, Any}("service_id" => 8, "entity_id" => 999),
        ]
        @test_throws DocumentError PSY.from_openapi(System, to_test_document(doc))

        # A named sidecar that is not on disk. This is the one time-series error path left:
        # the rest — unmapped time_series_type, a mismatched owner_category, series
        # declared with no storage path — all validated a
        # `time_series_associations` row, and the sidecar's own catalog is the association
        # table now, written by the store rather than by a producer filling in columns.
        doc = make_openapi_test_doc()
        doc["time_series_storage_file"] = basename(sidecar.path)
        @test_throws DocumentError PSY.from_openapi(
            System, to_test_document(doc);
            time_series_storage_path = joinpath(dir, "no_such_sidecar.h5"),
        )

        # Unmapped attribute_type: the association resolves to a real row, but no
        # converter is registered for the type it names.
        doc = make_openapi_test_doc()
        doc["supplemental_attributes"] =
            [Dict{String, Any}("id" => 1, "name" => "whatever")]
        doc["supplemental_attribute_associations"] = [
            Dict{String, Any}(
                "attribute_id" => 1, "component_id" => 3, "component_type" => "ACBus",
                "attribute_type" => "BogusType",
            ),
        ]
        @test_throws DocumentError PSY.from_openapi(System, to_test_document(doc))

        # Association references an attribute_id with no matching row.
        doc = make_openapi_test_doc()
        doc["supplemental_attribute_associations"] = [
            Dict{String, Any}(
                "attribute_id" => 999, "component_id" => 3, "component_type" => "ACBus",
                "attribute_type" => "GeographicInfo",
            ),
        ]
        @test_throws DocumentError PSY.from_openapi(System, to_test_document(doc))

        # Association references an unresolved entity_id.
        doc = make_openapi_test_doc()
        doc["supplemental_attributes"] =
            [
                openapi_raw(
                    PSY.IC.GeographicInfo(;
                        id = 1,
                        geo_json = PSY.IC.GeographicInfoGeoJson(;
                            additional_properties = Dict{String, Any}(),
                        ),
                    ),
                ),
            ]
        doc["supplemental_attribute_associations"] = [
            Dict{String, Any}(
                "attribute_id" => 1, "component_id" => 999, "component_type" => "ACBus",
                "attribute_type" => "GeographicInfo",
            ),
        ]
        @test_throws DocumentError PSY.from_openapi(System, to_test_document(doc))
    end
end

@testset "from_openapi(System, doc): supplemental attribute real dispatch" begin
    doc = make_openapi_test_doc()
    geo_po = PSY.IC.GeographicInfo(;
        id = 100,
        geo_json = PSY.IC.GeographicInfoGeoJson(;
            additional_properties = Dict{String, Any}(
                "type" => "Point",
                "coordinates" => [1.0, 2.0],
            ),
        ),
    )
    emissions_po = PSY.PO.EmissionsData(;
        id = 101, name = "gen1_CO2", pollutant = PSY.PC.PollutantType("CO2"),
        emission_rate = PSY.PC.ValueCurve(
            PSY.PC.IncrementalCurve(;
                function_data = PSY.PC.IncrementalCurveFunctionData(
                    PSY.IC.LinearFunctionData(;
                        proportional_term = 0.0,
                        constant_term = 1.5,
                    ),
                ),
                initial_input = 0.0,
            ),
        ),
        basis = PSY.PC.EmissionBasis("FUEL_INPUT"), start_up_adder = 0.0,
        mass_unit = PSY.PC.MassUnit("LB"),
        energy_unit = PSY.PC.EnergyUnit("MMBTU"), gwp = 1.0, available = true,
    )
    doc["supplemental_attributes"] = [openapi_raw(geo_po), openapi_raw(emissions_po)]
    doc["supplemental_attribute_associations"] = [
        Dict{String, Any}(
            "attribute_id" => 100,
            "component_id" => 3,
            "component_type" => "ACBus",
            "attribute_type" => "GeographicInfo",
        ),
        Dict{String, Any}(
            "attribute_id" => 101,
            "component_id" => 6,
            "component_type" => "ThermalStandard",
            "attribute_type" => "EmissionsData",
        ),
    ]

    sys = PSY.from_openapi(System, to_test_document(doc))

    bus1 = get_component(ACBus, sys, "bus1")
    geo_attrs = get_supplemental_attributes(GeographicInfo, bus1)
    @test length(geo_attrs) == 1
    @test get_geo_json(only(geo_attrs))["type"] == "Point"

    gen = get_component(ThermalStandard, sys, "gen1")
    emissions_attrs = get_supplemental_attributes(EmissionsData, gen)
    @test length(emissions_attrs) == 1
    @test get_pollutant(only(emissions_attrs)) == PollutantType.CO2
end

@testset "OpenAPI supplemental attribute converters" begin
    refs = PSY.OpenAPIRefs(100.0)
    bus = ACBus(; input_basis = u"CU",
        number = 1, name = "bus1", available = true, bustype = ACBusTypes.REF,
        voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = 138.0,
    )
    refs[1] = bus

    emissions_po = PSY.PO.EmissionsData(;
        id = 2, name = "gen1_CO2", pollutant = PSY.PC.PollutantType("CO2"),
        emission_rate = PSY.PC.ValueCurve(
            PSY.PC.IncrementalCurve(;
                function_data = PSY.PC.IncrementalCurveFunctionData(
                    PSY.IC.LinearFunctionData(;
                        proportional_term = 0.0,
                        constant_term = 1.5,
                    ),
                ),
                initial_input = 0.0,
            ),
        ),
        basis = PSY.PC.EmissionBasis("FUEL_INPUT"), start_up_adder = 0.0,
        mass_unit = PSY.PC.MassUnit("LB"),
        energy_unit = PSY.PC.EnergyUnit("MMBTU"), gwp = 1.0, available = true,
    )
    emissions = PSY.from_openapi(emissions_po, refs)
    @test get_pollutant(emissions) == PollutantType.CO2
    @test get_basis(emissions) == EmissionBasis.FUEL_INPUT
    @test get_mass_unit(emissions) == MassUnit.LB
    @test get_energy_unit(emissions) == EnergyUnit.MMBTU

    outage_po = PSY.PO.GeometricDistributionForcedOutage(;
        id = 3, mean_time_to_recovery = 480.0, outage_transition_probability = 0.001,
        monitored_components = [1],
    )
    outage = PSY.from_openapi(outage_po, refs)
    @test get_mean_time_to_recovery(outage) == 480.0
    @test get_monitored_components(outage) == Set([IS.get_id(bus)])

    fixed_po = PSY.PO.FixedForcedOutage(;
        id = 4,
        outage_status = 1.0,
        monitored_components = nothing,
    )
    fixed = PSY.from_openapi(fixed_po, refs)
    @test PSY.get_outage_status(fixed) == 1.0
    @test get_monitored_components(fixed) == Set{Base.UUID}()
    @test isnothing(get_identifier(fixed))

    planned_po = PSY.PO.PlannedOutage(;
        id = 5, outage_schedule = "maintenance_2024",
        identifier = "block_12",
    )
    planned = PSY.from_openapi(planned_po, refs)
    @test get_outage_schedule(planned) == "maintenance_2024"
    @test get_identifier(planned) == "block_12"

    plant_po = PSY.PO.ThermalPowerPlant(; id = 6, name = "plant1")
    plant = PSY.from_openapi(plant_po, refs)
    @test get_name(plant) == "plant1"

    hydro_plant =
        PSY.from_openapi(PSY.PO.HydroPowerPlant(; id = 7, name = "hp1"), refs)
    @test get_name(hydro_plant) == "hp1"
    @test isempty(get_unit_group_map(hydro_plant))

    grouped_hydro_plant = PSY.from_openapi(
        PSY.PO.HydroPowerPlant(;
            id = 7, name = "hp1",
            unit_group_map = PSY.PO.HydroPowerPlantUnitGroupMap(;
                additional_properties = Dict("3" => [12, 11]),
            ),
        ),
        refs,
    )
    @test get_unit_group_map(grouped_hydro_plant) == Dict(3 => [12, 11])
    @test isempty(get_penstock_map(grouped_hydro_plant))

    renewable_plant =
        PSY.from_openapi(PSY.PO.RenewablePowerPlant(; id = 8, name = "rp1"), refs)
    @test get_name(renewable_plant) == "rp1"

    cc_block_po = PSY.PO.CombinedCycleBlock(;
        id = 9, name = "cc1",
        configuration = PSY.PO.CombinedCycleConfiguration("SingleShaftCombustionSteam"),
        heat_recovery_to_steam_factor = 0.5,
    )
    cc_block = PSY.from_openapi(cc_block_po, refs)
    @test get_configuration(cc_block) ==
          CombinedCycleConfiguration.SingleShaftCombustionSteam
    @test get_heat_recovery_to_steam_factor(cc_block) == 0.5

    cc_frac_po =
        PSY.PO.CombinedCycleFractional(;
            id = 10,
            name = "cc2",
            configuration = PSY.PO.CombinedCycleConfiguration("Other"),
        )
    cc_frac = PSY.from_openapi(cc_frac_po, refs)
    @test get_configuration(cc_frac) == CombinedCycleConfiguration.Other

    geo_po = PSY.IC.GeographicInfo(;
        id = 11,
        geo_json = PSY.IC.GeographicInfoGeoJson(;
            additional_properties = Dict{String, Any}(
                "type" => "Point",
                "coordinates" => [1.0, 2.0],
            ),
        ),
    )
    geo = PSY.from_openapi(geo_po, refs)
    @test get_geo_json(geo)["type"] == "Point"

    # The PO layer's own OpenAPI-generated enum validation rejects an unmapped
    # pollutant before construction even completes (mirrors the reserve-direction
    # test in test_openapi_converters.jl) — and the scoped-enum constructor the
    # converter uses errors loudly too, exercised directly since a real PO struct can
    # never carry a value outside its own enum whitelist.
    @test_throws Exception PSY.PO.EmissionsData(;
        id = 12, name = "bad", pollutant = "BOGUS",
        emission_rate = emissions_po.emission_rate, basis = "FUEL_INPUT",
        mass_unit = "LB", energy_unit = "MMBTU",
    )
    @test_throws Exception PollutantType.Value("BOGUS")
end

@testset "MarketBidCost round trip: fields and ancillary service offer ids" begin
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
    svc = OnlineReserve{ReserveUp}(;
        name = "RESERVE", available = true, time_frame = 10.0, requirement = 0.1)
    add_service!(sys, svc, [gen])

    mbc = MarketBidCost(;
        minimum_energy_offer = LinearCurve(5.0),
        start_up = (hot = 100.0, warm = 200.0, cold = 300.0),
        shut_down = LinearCurve(2.0),
        incremental_offer_curves = make_market_bid_curve(
            [0.0, 50.0, 100.0], [10.0, 20.0], 0.0; power_units = IS.NaturalUnit(),
        ),
        incremental_slope = true,
    )
    push!(get_ancillary_service_offers(mbc), svc)
    set_operation_cost!(gen, mbc)

    doc = to_openapi(sys; units = NU)
    sys2 = from_openapi(System, doc)

    gen2 = get_component(ThermalStandard, sys2, "gen1")
    mbc2 = get_operation_cost(gen2)
    @test mbc2 isa MarketBidCost
    @test get_minimum_energy_offer(mbc2) == LinearCurve(5.0)
    @test get_start_up(mbc2) == (hot = 100.0, warm = 200.0, cold = 300.0)
    @test get_shut_down(mbc2) == LinearCurve(2.0)
    @test get_incremental_offer_curves(mbc2) == get_incremental_offer_curves(mbc)
    @test get_decremental_offer_curves(mbc2) == get_decremental_offer_curves(mbc)
    @test get_incremental_slope(mbc2)
    @test !get_decremental_slope(mbc2)
    @test get_curve_style(mbc2) == CurveStyles.VARIABLE
    @test get_curve_multistep(mbc2) == CurveMultiStep.SINGLE_STEP
    offers = get_ancillary_service_offers(mbc2)
    @test length(offers) == 1
    @test get_name(only(offers)) == "RESERVE"
    @test only(offers) === get_component(OnlineReserve{ReserveUp}, sys2, "RESERVE")
end

"""Build a `System` with one `ThermalStandard` (`gen1`) carrying a plain `MarketBidCost`.
Returns `(sys, gen)`. Used to reach the wire-level `curve_style`/`incremental_slope` fields
by patching the raw JSON text: patching the parsed `PO.MarketBidCost` in place instead would
go through `OpenAPI.jl`'s own `setproperty!` validation (rejects an out-of-range enum value
immediately) or would drop a `nothing` field entirely on write (turning "explicit null" back
into "key omitted, use the struct default")."""
function _market_bid_cost_fixture()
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
    mbc = MarketBidCost(;
        minimum_energy_offer = LinearCurve(5.0),
        start_up = (hot = 100.0, warm = 200.0, cold = 300.0),
        shut_down = LinearCurve(2.0),
        incremental_offer_curves = make_market_bid_curve(
            [0.0, 50.0, 100.0], [10.0, 20.0], 0.0; power_units = IS.NaturalUnit(),
        ),
    )
    set_operation_cost!(gen, mbc)
    return (sys, gen)
end

@testset "convert_cost(MarketBidCost): explicit null curve_style errors loudly, not MethodError" begin
    # `_decode` validates the raw JSON against the schema eagerly: a malformed `curve_style`
    # is rejected at document decode, before PSY's own `_curve_style_from_wire` ever runs,
    # with a generic `oneOf` mismatch on the owning device's `operation_cost`.
    sys, gen = _market_bid_cost_fixture()
    mktempdir() do dir
        to_file(sys, dir; force = true)
        document_path = joinpath(dir, "system.json")
        txt = read(document_path, String)
        @test occursin("\"curve_style\":0", txt)
        write(document_path, replace(txt, "\"curve_style\":0" => "\"curve_style\":null"))
        @test_throws "schema validation failed while decoding ThermalStandard" from_file(
            dir,
        )
    end
end

@testset "convert_cost(MarketBidCost): explicit null incremental_slope errors loudly" begin
    # Same decode-time schema rejection as the curve_style testset above.
    sys, gen = _market_bid_cost_fixture()
    mktempdir() do dir
        to_file(sys, dir; force = true)
        document_path = joinpath(dir, "system.json")
        txt = read(document_path, String)
        @test occursin("\"incremental_slope\":false", txt)
        write(
            document_path,
            replace(txt, "\"incremental_slope\":false" => "\"incremental_slope\":null"),
        )
        @test_throws "schema validation failed while decoding ThermalStandard" from_file(
            dir,
        )
    end
end

@testset "_curve_style_from_wire rejects an out-of-range integer" begin
    # Same decode-time schema rejection: the schema's own `curve_style` enum whitelist
    # (0/1) rejects 2 before `_curve_style_from_wire` would ever see it.
    sys, gen = _market_bid_cost_fixture()
    mktempdir() do dir
        to_file(sys, dir; force = true)
        document_path = joinpath(dir, "system.json")
        txt = read(document_path, String)
        write(document_path, replace(txt, "\"curve_style\":0" => "\"curve_style\":2"))
        @test_throws "schema validation failed while decoding ThermalStandard" from_file(
            dir,
        )
    end
end

@testset "_curve_multistep_from_wire rejects an out-of-range integer" begin
    # Same decode-time schema rejection as the curve_style testset above.
    sys, gen = _market_bid_cost_fixture()
    mktempdir() do dir
        to_file(sys, dir; force = true)
        document_path = joinpath(dir, "system.json")
        txt = read(document_path, String)
        @test occursin("\"curve_multistep\":0", txt)
        write(
            document_path,
            replace(txt, "\"curve_multistep\":0" => "\"curve_multistep\":2"),
        )
        @test_throws "schema validation failed while decoding ThermalStandard" from_file(
            dir,
        )
    end
end

"""Build a `System` with one `ThermalStandard` (`gen1`) carrying a
`MarketBidTimeSeriesCost` and one `OnlineReserve{ReserveUp}` (`RESERVE`) the generator
contributes to. Returns `(sys, gen, svc)`. Shared by the two testsets below: one round-trips
the cost's `ancillary_service_offers` through `to_file`/`from_file`; the other hand-patches
the ids into a document, as an external producer would write it, and checks that import
resolves them."""
function _mbtc_service_offer_fixture()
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
    svc = OnlineReserve{ReserveUp}(;
        name = "RESERVE", available = true, time_frame = 10.0, requirement = 0.1)
    add_service!(sys, svc, [gen])

    timestamps =
        collect(Dates.DateTime(2024, 1, 1):Dates.Hour(1):Dates.DateTime(2024, 1, 1, 23))
    pwl_values = fill(PiecewiseStepData([0.0, 100.0], [10.0]), 24)
    linear_values = fill(LinearFunctionData(1.0, 0.0), 24)
    _mbtc_sts(name, values) =
        IS.SingleTimeSeries(; name = name, data = TimeSeries.TimeArray(timestamps, values))

    inc_key = add_time_series!(sys, gen, _mbtc_sts("inc_offer", pwl_values))
    dec_key = add_time_series!(sys, gen, _mbtc_sts("dec_offer", pwl_values))
    no_load_key = add_time_series!(sys, gen, _mbtc_sts("no_load", linear_values))
    shut_down_key = add_time_series!(sys, gen, _mbtc_sts("shut_down", linear_values))
    start_up_key = add_time_series!(
        sys, gen, _mbtc_sts("start_up", fill((100.0, 200.0, 300.0), 24)),
    )
    mbtc = MarketBidTimeSeriesCost(;
        minimum_energy_offer = TimeSeriesLinearCurve(no_load_key),
        start_up = start_up_key,
        shut_down = TimeSeriesLinearCurve(shut_down_key),
        incremental_offer_curves = make_market_bid_ts_curve(inc_key),
        decremental_offer_curves = make_market_bid_ts_curve(dec_key),
    )
    set_operation_cost!(gen, mbtc)
    return (sys, gen, svc)
end

@testset "MarketBidTimeSeriesCost: ancillary_service_offers round-trip" begin
    sys, gen, svc = _mbtc_service_offer_fixture()
    push!(get_ancillary_service_offers(get_operation_cost(gen)), svc)

    # The per-cost converter has no id registry, so it exports the list empty and the
    # document-level pass fills it in.
    @test isempty(
        PSY.convert_cost_to_openapi(get_operation_cost(gen)).ancillary_service_offers,
    )

    mktempdir() do dir
        to_file(sys, dir; force = true)
        doc = PSY.PC.read_document(joinpath(dir, "system.json"))
        gen_row = only(PSY.PC.get_components(doc, "ThermalStandard"))
        @test PSY._unwrap_oneof(gen_row.operation_cost).ancillary_service_offers ==
              Int64[IS.get_id(svc)]

        sys2 = from_file(dir)
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        mbtc2 = get_operation_cost(gen2)
        @test mbtc2 isa MarketBidTimeSeriesCost
        offers = get_ancillary_service_offers(mbtc2)
        @test length(offers) == 1
        @test only(offers) === get_component(OnlineReserve{ReserveUp}, sys2, "RESERVE")
    end
end

@testset "MarketBidTimeSeriesCost: ancillary_service_offers resolve on import" begin
    # Stand in for an external producer's document: export with no offers, then hand-patch
    # the id in. That is exactly the shape `_load_market_bid_service_offers!` must resolve.
    sys, gen, svc = _mbtc_service_offer_fixture()
    gen_id = IS.get_id(gen)
    svc_id = IS.get_id(svc)

    mktempdir() do dir
        to_file(sys, dir; force = true)
        document_path = joinpath(dir, "system.json")
        doc = PSY.PC.read_document(document_path)
        thermal_rows = PSY.PC.get_components(doc, "ThermalStandard")
        gen_index = only(
            i for i in eachindex(thermal_rows) if Int(thermal_rows[i].id) == gen_id
        )
        gen_row = thermal_rows[gen_index]
        # `PC.read_document` parses the oneOf wrapper (`PO.ThermalStandardOperationCost`),
        # not the bare cost `to_openapi`'s in-memory path hands back — set the field on the
        # unwrapped `.value`, exactly what `_load_market_bid_service_offers!` reads. Every PO
        # struct is immutable, so rebuild the cost, its wrapper, and the owning row rather
        # than mutating in place, and replace the row by index.
        new_cost = PSY._po_with(
            gen_row.operation_cost.value; ancillary_service_offers = Int64[svc_id],
        )
        new_wrapper = typeof(gen_row.operation_cost)(new_cost)
        thermal_rows[gen_index] = PSY._po_with(gen_row; operation_cost = new_wrapper)
        PSY.PC.write_document(doc, document_path; force = true)

        sys2 = from_file(dir)
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        mbtc2 = get_operation_cost(gen2)
        @test mbtc2 isa MarketBidTimeSeriesCost
        offers = get_ancillary_service_offers(mbtc2)
        @test length(offers) == 1
        @test get_name(only(offers)) == "RESERVE"
        @test only(offers) === get_component(OnlineReserve{ReserveUp}, sys2, "RESERVE")
    end
end

"""Build a system whose one `ThermalStandard` carries a fully time-series-backed
`MarketBidTimeSeriesCost`, with `slope_kwargs` forwarded to its constructor."""
function _mbtc_extension_fixture(; slope_kwargs...)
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

    timestamps =
        collect(Dates.DateTime(2024, 1, 1):Dates.Hour(1):Dates.DateTime(2024, 1, 1, 23))
    pwl_values = fill(PiecewiseStepData([0.0, 100.0], [10.0]), 24)
    linear_values = fill(LinearFunctionData(1.0, 0.0), 24)
    _mbtc_ext_sts(name, values) =
        IS.SingleTimeSeries(; name = name, data = TimeSeries.TimeArray(timestamps, values))

    inc_key = add_time_series!(sys, gen, _mbtc_ext_sts("inc_offer_ext", pwl_values))
    dec_key = add_time_series!(sys, gen, _mbtc_ext_sts("dec_offer_ext", pwl_values))
    no_load_key = add_time_series!(sys, gen, _mbtc_ext_sts("no_load_ext", linear_values))
    shut_down_key =
        add_time_series!(sys, gen, _mbtc_ext_sts("shut_down_ext", linear_values))
    start_up_key = add_time_series!(
        sys, gen, _mbtc_ext_sts("start_up_ext", fill((100.0, 200.0, 300.0), 24)),
    )
    mbtc = MarketBidTimeSeriesCost(;
        minimum_energy_offer = TimeSeriesLinearCurve(no_load_key),
        start_up = start_up_key,
        shut_down = TimeSeriesLinearCurve(shut_down_key),
        incremental_offer_curves = make_market_bid_ts_curve(inc_key),
        decremental_offer_curves = make_market_bid_ts_curve(dec_key),
        slope_kwargs...,
    )
    set_operation_cost!(gen, mbtc)
    return (sys, gen)
end

@testset "MarketBidTimeSeriesCost round trip: slope flags" begin
    sys, gen = _mbtc_extension_fixture(; incremental_slope = true)
    mktempdir() do dir
        to_file(sys, dir; force = true)
        sys2 = from_file(dir)
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        mbtc2 = get_operation_cost(gen2)
        @test mbtc2 isa MarketBidTimeSeriesCost
        @test get_incremental_slope(mbtc2)
        @test !get_decremental_slope(mbtc2)
        @test get_curve_style(mbtc2) == CurveStyles.VARIABLE
    end
end

@testset "MarketBidTimeSeriesCost round trip: curve_style" begin
    sys, gen = _mbtc_extension_fixture(; curve_style = CurveStyles.FIXED)

    # The wire representation is a plain integer (0/1), not a string enum.
    wire = PSY.convert_cost_to_openapi(get_operation_cost(gen))
    @test wire.curve_style.value == 1

    mktempdir() do dir
        to_file(sys, dir; force = true)
        sys2 = from_file(dir)
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        mbtc2 = get_operation_cost(gen2)
        @test mbtc2 isa MarketBidTimeSeriesCost
        @test !get_incremental_slope(mbtc2)
        @test !get_decremental_slope(mbtc2)
        @test get_curve_style(mbtc2) == CurveStyles.FIXED
    end
end

@testset "MarketBidTimeSeriesCost round trip: curve_multistep" begin
    sys, gen = _mbtc_extension_fixture(;
        curve_style = CurveStyles.VARIABLE,
        curve_multistep = CurveMultiStep.MULTI_STEP,
    )

    # Same wire convention as curve_style: a plain integer (0/1).
    wire = PSY.convert_cost_to_openapi(get_operation_cost(gen))
    @test wire.curve_style.value == 0
    @test wire.curve_multistep.value == 1

    mktempdir() do dir
        to_file(sys, dir; force = true)
        sys2 = from_file(dir)
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        mbtc2 = get_operation_cost(gen2)
        @test mbtc2 isa MarketBidTimeSeriesCost
        @test get_curve_style(mbtc2) == CurveStyles.VARIABLE
        @test get_curve_multistep(mbtc2) == CurveMultiStep.MULTI_STEP
    end
end

@testset "ThermalMultiStart round trip: multi-start fields and MarketBidCost" begin
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    gen = ThermalMultiStart(nothing)
    gen.bus = bus
    gen.name = "ms1"
    gen.base_power = 50.0
    gen.active_power_limits = (min = 0.2, max = 1.0)
    gen.ramp_limits = (up = 0.1, down = 0.1)
    gen.power_trajectory = (startup = 0.3, shutdown = 0.25)
    gen.time_limits = (up = 2.0, down = 1.0)
    gen.start_time_limits = (hot = 2.0, warm = 4.0, cold = 8.0)
    gen.start_types = 3
    gen.commitment_mode = CommitmentModes.MUST_RUN
    add_component!(sys, gen)
    svc = OnlineReserve{ReserveUp}(;
        name = "RESERVE", available = true, time_frame = 10.0, requirement = 0.1)
    add_service!(sys, svc, [gen])
    mbc = MarketBidCost(;
        incremental_offer_curves = make_market_bid_curve(
            [0.0, 25.0, 50.0], [12.0, 24.0], 0.0; power_units = IS.NaturalUnit(),
        ),
    )
    push!(get_ancillary_service_offers(mbc), svc)
    set_operation_cost!(gen, mbc)

    for units in (CU, NU)
        doc = to_openapi(sys; units = units)
        sys2 = from_openapi(System, doc)
        gen2 = get_component(ThermalMultiStart, sys2, "ms1")
        @test !isnothing(gen2)
        @test get_base_power(gen2) == 50.0
        @test get_active_power_limits(gen2, u"CU") == (min = 0.2, max = 1.0)
        @test get_ramp_limits(gen2, u"CU/minute") == (up = 0.1, down = 0.1)
        @test get_power_trajectory(gen2, u"CU") == (startup = 0.3, shutdown = 0.25)
        @test get_time_limits(gen2) == (up = 2.0, down = 1.0)
        @test get_start_time_limits(gen2) == (hot = 2.0, warm = 4.0, cold = 8.0)
        @test get_start_types(gen2) == 3
        @test get_commitment_mode(gen2) == CommitmentModes.MUST_RUN
        mbc2 = get_operation_cost(gen2)
        @test mbc2 isa MarketBidCost
        @test get_incremental_offer_curves(mbc2) == get_incremental_offer_curves(mbc)
        @test get_name(only(get_ancillary_service_offers(mbc2))) == "RESERVE"
    end
end

@testset "Thermal units round trip OUT and NOT_COMMITTABLE" begin
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    # Series store these integers, so they must not change.
    @test Int(OperationalStates.OUT) == 4
    @test Int(CommitmentModes.NOT_COMMITTABLE) == 5
    expected = Dict(
        "out" => (OperationalStates.OUT, CommitmentModes.UNCOMMITTED),
        "blocked" => (OperationalStates.OFFLINE, CommitmentModes.NOT_COMMITTABLE),
    )
    types = (ThermalStandard, ThermalMultiStart, LogicalGenerationUnit)
    for T in types, (name, (status, mode)) in expected
        unit = T(nothing)
        unit.name = name
        unit.bus = bus
        unit.base_power = 50.0
        set_status!(unit, status)
        set_commitment_mode!(unit, mode)
        add_component!(sys, unit)
    end
    copies = [from_openapi(System, to_openapi(sys; units = units)) for units in (CU, NU)]
    mktempdir() do dir
        to_file(sys, dir; force = true)
        push!(copies, from_file(dir))
    end
    for sys2 in copies
        for T in types, (name, (status, mode)) in expected
            unit = get_component(T, sys2, name)
            @test get_status(unit) == status
            @test get_commitment_mode(unit) == mode
        end
    end
end

@testset "LogicalGenerationUnit round trip" begin
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)
    unit = LogicalGenerationUnit(;
        input_basis = u"CU",
        name = "cc1_2x1",
        available = true,
        status = OperationalStates.ONLINE,
        bus = bus,
        active_power_setpoint = 0.5,
        reactive_power_setpoint = 0.0,
        rating = 1.2,
        prime_mover_type = PrimeMovers.CC,
        fuel = ThermalFuels.NATURAL_GAS,
        active_power_limits = (min = 0.3, max = 1.0),
        reactive_power_limits = nothing,
        ramp_limits = (up = 0.05, down = 0.04),
        power_trajectory = (startup = 0.3, shutdown = 0.3),
        time_limits = (up = 4.0, down = 2.0),
        start_time_limits = (hot = 8.0, warm = 12.0, cold = 24.0),
        start_types = 3,
        operation_cost = ThermalGenerationCost(nothing),
        base_power = 400.0,
        commitment_mode = CommitmentModes.MUST_RUN,
    )
    add_component!(sys, unit)

    for units in (CU, NU)
        sys2 = from_openapi(System, to_openapi(sys; units = units))
        unit2 = get_component(LogicalGenerationUnit, sys2, "cc1_2x1")
        @test get_base_power(unit2) == 400.0
        @test get_prime_mover_type(unit2) == PrimeMovers.CC
        @test get_fuel(unit2) == ThermalFuels.NATURAL_GAS
        @test get_active_power_limits(unit2, u"CU") == (min = 0.3, max = 1.0)
        @test get_ramp_limits(unit2, u"CU/minute") == (up = 0.05, down = 0.04)
        @test get_power_trajectory(unit2, u"CU") == (startup = 0.3, shutdown = 0.3)
        @test get_time_limits(unit2) == (up = 4.0, down = 2.0)
        @test get_start_time_limits(unit2) == (hot = 8.0, warm = 12.0, cold = 24.0)
        @test get_start_types(unit2) == 3
        @test get_commitment_mode(unit2) == CommitmentModes.MUST_RUN
        @test get_name(get_bus(unit2)) == "bus1"
    end
end

@testset "SeriesCompensator round trip: bypassed and optional fields" begin
    sys = System(100.0)
    buses = map(1:2) do n
        bus = ACBus(nothing)
        bus.name = "bus$n"
        bus.number = n
        bus.bustype = n == 1 ? ACBusTypes.REF : ACBusTypes.PQ
        bus.base_voltage = 500.0
        add_component!(sys, bus)
        bus
    end
    arc = Arc(; from = buses[1], to = buses[2])
    add_component!(sys, arc)
    compensator(name; kwargs...) = SeriesCompensator(;
        name = name, available = true,
        arc = arc, r = 0.0, x = -0.0125, rating = 17.0,
        input_basis = u"CU", kwargs...,
    )
    add_component!(
        sys,
        compensator("fixed";
            rating_b = 20.0,
            operational_flow_limit = (
                from_to = (min = 0.0, max = 15.0), to_from = (min = 0.0, max = 12.0)),
        ),
    )
    add_component!(sys, compensator("bypassed"; bypassed = true))

    function check(sys2)
        unit(name) = get_component(SeriesCompensator, sys2, name)
        fixed = unit("fixed")
        @test get_x(fixed, u"SU") == -0.0125
        @test get_r(fixed, u"SU") == 0.0
        @test get_rating(fixed, u"SU") == 17.0
        @test get_rating_b(fixed, u"SU") == 20.0
        @test isnothing(get_rating_c(fixed, u"SU"))
        @test get_operational_flow_limit(fixed, u"SU") ==
              (from_to = (min = 0.0, max = 15.0), to_from = (min = 0.0, max = 12.0))
        @test !get_bypassed(fixed)
        bypassed = unit("bypassed")
        @test get_bypassed(bypassed)
        # Bypassing keeps the in-service impedance.
        @test get_x(bypassed, u"SU") == -0.0125
        @test get_name(get_from(get_arc(bypassed))) == "bus1"
    end

    for units in (CU, NU)
        check(from_openapi(System, to_openapi(sys; units = units)))
    end
    mktempdir() do dir
        document = joinpath(dir, "case.json")
        to_file(sys, document)
        check(from_file(document))
    end
end

@testset "HydroReservoir round trip: forward turbine and cascading reservoir references" begin
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)

    # `DOCUMENT_PLAN` now converts both `HydroUnit` subtypes before `HydroReservoir`, so the
    # turbine reference below is no longer a genuine forward reference — the reservoir-to-
    # reservoir reference two components down still is (the cascading case no `DOCUMENT_PLAN`
    # reordering can fix, since a reservoir can reference another reservoir). Both are read
    # through the same [`PSY.defer_ref!`](@ref)/[`PSY.resolve_deferred_refs!`](@ref) queue,
    # which does not care whether the id it resolves was already registered when queued.
    pump = HydroPumpTurbine(nothing)
    pump.bus = bus
    pump.name = "pump1"
    add_component!(sys, pump)

    head = HydroReservoir(;
        name = "head", available = true,
        storage_level_limits = (min = 0.0, max = 1000.0),
        initial_level = 0.5, spillage_limits = nothing,
        inflow = 10.0, outflow = 8.0, level_targets = nothing,
        intake_elevation = 50.0,
        head_to_volume_factor = LinearFunctionData(0.001, 0.0),
        downstream_turbines = PSY.HydroUnit[pump],
    )
    add_component!(sys, head)

    # `tail` references `head` — both `HydroReservoir`s, so this is a same-type reference
    # within HydroReservoir's own document-key pass, the cascading case no `DOCUMENT_PLAN`
    # reordering could fix.
    tail = HydroReservoir(;
        name = "tail", available = true,
        storage_level_limits = (min = 0.0, max = 1000.0),
        initial_level = 0.5, spillage_limits = nothing,
        inflow = 10.0, outflow = 8.0, level_targets = nothing,
        intake_elevation = 40.0,
        head_to_volume_factor = LinearFunctionData(0.001, 0.0),
        upstream_turbines = PSY.HydroUnit[pump],
        upstream_reservoirs = Device[head],
    )
    add_component!(sys, tail)

    for units in (CU, NU)
        doc = to_openapi(sys; units = units)
        sys2 = from_openapi(System, doc)

        pump2 = get_component(HydroPumpTurbine, sys2, "pump1")
        head2 = get_component(HydroReservoir, sys2, "head")
        tail2 = get_component(HydroReservoir, sys2, "tail")
        @test !isnothing(pump2)
        @test !isnothing(head2)
        @test !isnothing(tail2)

        @test get_downstream_turbines(head2) == [pump2]
        @test get_upstream_turbines(tail2) == [pump2]
        @test get_upstream_reservoirs(tail2) == [head2]
        @test isempty(get_upstream_reservoirs(head2))
    end
end

@testset "HydroPowerPlant round trip: unit group order and penstocks" begin
    sys = System(100.0)
    bus = ACBus(nothing)
    bus.name = "bus1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    add_component!(sys, bus)

    plant = HydroPowerPlant(; name = "dam")
    for (name, penstock) in (("turb1", 1), ("turb2", 1), ("turb3", 2))
        turb = HydroTurbine(nothing)
        turb.bus = bus
        turb.name = name
        add_component!(sys, turb)
        add_supplemental_attribute!(sys, turb, plant, penstock)
    end
    # Priority order deliberately differs from creation order.
    for name in ("turb3", "turb1", "turb2")
        set_unit_group!(sys, get_component(HydroTurbine, sys, name), plant, 1)
    end

    for units in (CU, NU)
        doc = to_openapi(sys; units = units)
        sys2 = from_openapi(System, doc)

        plant2 = only(get_supplemental_attributes(HydroPowerPlant, sys2))
        @test get_name(plant2) == "dam"
        @test get_name.(get_components_in_unit_group(sys2, plant2, 1)) ==
              ["turb3", "turb1", "turb2"]
        @test collect(keys(get_unit_group_map(plant2))) == [1]
        @test Set(get_name.(get_components_in_penstock(sys2, plant2, 1))) ==
              Set(["turb1", "turb2"])
        @test get_name.(get_components_in_penstock(sys2, plant2, 2)) == ["turb3"]
    end

    doc = to_openapi(sys)
    plant_po = only(filter(a -> a isa PSY.PO.HydroPowerPlant, doc.supplemental_attributes))
    push!(plant_po.unit_group_map.additional_properties["1"], IS.get_id(bus))
    @test_throws r"unit group 1 of plant dam names id .* not a HydroTurbine" from_openapi(
        System,
        doc,
    )
end

@testset "DOCUMENT_PLAN: turbines convert before the reservoirs referencing them" begin
    # No longer load-bearing — the `defer_ref!`/`resolve_deferred_refs!` queue (see the
    # round-trip testset above) resolves a turbine or same-type reservoir reference
    # regardless of plan order. Kept as a harmless extra guard on the plan's declared intent.
    order = [p.key for p in PSY.DOCUMENT_PLAN]
    plan_position(key) = findfirst(==(key), order)
    @test plan_position("HydroTurbine") < plan_position("HydroReservoir")
    @test plan_position("HydroPumpTurbine") < plan_position("HydroReservoir")
end

@testset "DOCUMENT_PLAN: converters match the declared pair" begin
    # `from_openapi` dispatches on the PO type, so `psy_type` no longer reaches the import
    # call and a mis-paired entry would go unnoticed at run time — `is_document_exportable`
    # is generated from it. Assert the pairing here instead: the converters exist in both
    # directions, and `from_openapi` on the `po_type` really does return the `psy_type`.
    #
    # A test rather than a load-time assertion on purpose: `generate_structs` runs inside
    # `PowerSystems`, so an assertion that fired on stale generated code would make the
    # module unloadable and take regeneration down with it.
    for (po_type, psy_type, key, _addable) in PSY.DOCUMENT_PLAN
        for units in (typeof(CU), typeof(NU))
            @test hasmethod(PSY.from_openapi, (po_type, PSY.OpenAPIRefs, units))
            @test hasmethod(PSY.to_openapi, (psy_type, PSY.OpenAPIRefs, units))
            returned = Base.return_types(
                PSY.from_openapi, (po_type, PSY.OpenAPIRefs, units),
            )
            @test length(returned) == 1
            @test only(returned) <: psy_type
        end
    end
end

@testset "ImpedanceCorrectionData round trips through the document" begin
    # Both enum fields are wrapper structs on the OpenAPI side, and neither direction
    # converts implicitly: import must unwrap `.value`, export must construct the wrapper.
    attr = ImpedanceCorrectionData(;
        table_number = 3,
        tap_ratio_correction_curve = PiecewiseLinearData([
            (x = 0.9, y = 1.0),
            (x = 1.1, y = 1.2),
        ]),
        transformer_winding = WindingCategory.PRIMARY_WINDING,
        transformer_control_mode = ImpedanceCorrectionTransformerControlMode.TAP_RATIO,
    )
    refs = PSY.OpenAPIRefs()
    refs[7] = attr
    po = PSY.to_openapi(attr, refs)
    @test po.transformer_winding.value == "PRIMARY_WINDING"
    @test po.transformer_control_mode.value == "TAP_RATIO"

    back = PSY.from_openapi(po, refs)
    @test get_table_number(back) == 3
    @test get_transformer_winding(back) == WindingCategory.PRIMARY_WINDING
    @test get_transformer_control_mode(back) ==
          ImpedanceCorrectionTransformerControlMode.TAP_RATIO
    @test get_tap_ratio_correction_curve(back) == get_tap_ratio_correction_curve(attr)
    @test isnothing(get_phase_angle_correction_curve(back))
    @test po.phase_angle_correction_curve isa PSY.IC.Absent
end

@testset "ImpedanceCorrectionData requires the curve its control mode selects" begin
    curve = PiecewiseLinearData([(x = 0.9, y = 1.0), (x = 1.1, y = 1.2)])
    @test_throws ArgumentError ImpedanceCorrectionData(;
        table_number = 1,
        phase_angle_correction_curve = curve,
        transformer_winding = WindingCategory.PRIMARY_WINDING,
        transformer_control_mode = ImpedanceCorrectionTransformerControlMode.TAP_RATIO,
    )
    angle = ImpedanceCorrectionData(;
        table_number = 2,
        phase_angle_correction_curve = curve,
        transformer_winding = WindingCategory.PRIMARY_WINDING,
        transformer_control_mode = ImpedanceCorrectionTransformerControlMode.PHASE_SHIFT_ANGLE,
    )
    @test get_phase_angle_correction_curve(angle) == curve
    @test isnothing(get_tap_ratio_correction_curve(angle))
end

"""`make_openapi_test_doc` with `bus2` moved to a second area, so `load1` (at `bus2`) is an
off-area load of `area1`."""
function _off_area_load_doc(out_of_area_load_ids)
    doc = make_openapi_test_doc()
    area1 = only(doc["components"]["Area"])
    area1["scheduled_net_interchange"] = nothing
    area1["out_of_area_load_ids"] = out_of_area_load_ids
    area2 = openapi_raw(
        PSY.PO.Area(;
            id = 10, name = "area2", base_power = 100.0,
            power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
            scheduled_net_interchange = -25.0,
        ),
    )
    push!(doc["components"]["Area"], area2)
    doc["components"]["ACBus"][2]["area"] = 10
    return doc
end

@testset "from_openapi(System, doc): Area net interchange and off-area loads" begin
    sys = PSY.from_openapi(System, to_test_document(_off_area_load_doc([7])))
    area1 = get_component(Area, sys, "area1")
    area2 = get_component(Area, sys, "area2")
    @test get_scheduled_net_interchange(area1, u"MW") === nothing
    @test get_out_of_area_loads(area1) == [get_component(PowerLoad, sys, "load1")]
    @test get_scheduled_net_interchange(area2, u"MW") ≈ -25.0
    @test isempty(get_out_of_area_loads(area2))

    unknown = to_test_document(_off_area_load_doc([999]))
    @test_throws r"area1.*999" PSY.from_openapi(System, unknown)

    not_a_load = to_test_document(_off_area_load_doc([3]))
    @test_throws r"area1.*3.*ElectricLoad" PSY.from_openapi(System, not_a_load)
end
