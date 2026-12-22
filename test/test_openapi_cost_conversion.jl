@testset "convert_cost: EnergyInputCurve price unit" begin
    curve = EnergyInputCurve(;
        value_curve = LinearCurve(9.5),
        energy_input_units = PSY.MMBtu,
        energy_input_cost = 3.3,
        energy_input_cost_units = u"USD/GJ",
    )
    wire = PSY.convert_cost_to_openapi(curve)
    @test wire.energy_input_units == "MMBtu"
    @test wire.energy_input_cost_units == "USD/GJ"
    back = PSY.convert_cost(wire)
    @test back == curve
    @test get_energy_input_cost_units(back) == u"USD/GJ"
    # A price unit with no vocabulary key is refused, not written as a wrong unit.
    per_mwh = EnergyInputCurve(;
        value_curve = LinearCurve(9.5),
        energy_input_units = PSY.MMBtu,
        energy_input_cost = 30.0,
        energy_input_cost_units = u"USD/(MW*hr)",
    )
    @test_throws ArgumentError PSY.convert_cost_to_openapi(per_mwh)
end

# Cost/curve shapes constructed directly from PowerCoreOpenAPIModels kwargs (PC = PSY.PC),

_po_linear_io(prop, const_) = PSY.PC.InputOutputCurve(;
    function_data = PSY.PC.InputOutputCurveFunctionData(
        PSY.IC.LinearFunctionData(; proportional_term = prop, constant_term = const_),
    ),
)

_po_cost_curve(; power_units = "NATURAL_UNITS", vom_cost = _po_linear_io(0.0, 0.0)) =
    PSY.PC.CostCurve(;
        power_units = PSY.IC.UnitSystem(power_units),
        value_curve = PSY.PC.ValueCurve(_po_linear_io(10.0, 5.0)),
        vom_cost = vom_cost,
    )

@testset "convert_cost: FunctionData variants" begin
    @test PSY.convert_cost(
        PSY.IC.LinearFunctionData(; proportional_term = 2.0, constant_term = 3.0),
    ) == LinearFunctionData(2.0, 3.0)

    @test PSY.convert_cost(
        PSY.IC.QuadraticFunctionData(;
            quadratic_term = 1.0,
            proportional_term = 2.0,
            constant_term = 3.0,
        ),
    ) == QuadraticFunctionData(1.0, 2.0, 3.0)

    @test PSY.convert_cost(
        PSY.IC.PiecewiseLinearData(;
            points = [
                PSY.IC.TwoDimensionalFunctionPoint(; x = 0.0, y = 0.0),
                PSY.IC.TwoDimensionalFunctionPoint(; x = 10.0, y = 100.0),
            ],
        ),
    ) == PiecewiseLinearData([(x = 0.0, y = 0.0), (x = 10.0, y = 100.0)])

    @test PSY.convert_cost(
        PSY.IC.PiecewiseStepData(; x_coords = [0.0, 10.0, 20.0], y_coords = [5.0, 6.0]),
    ) == PiecewiseStepData([0.0, 10.0, 20.0], [5.0, 6.0])

    @test_throws ErrorException PSY.convert_cost(nothing)
end

@testset "convert_cost: ValueCurve variants" begin
    io = PSY.convert_cost(_po_linear_io(10.0, 5.0))
    @test io == InputOutputCurve(LinearFunctionData(10.0, 5.0))

    inc = PSY.convert_cost(
        PSY.PC.IncrementalCurve(;
            function_data = PSY.PC.IncrementalCurveFunctionData(
                PSY.IC.PiecewiseStepData(; x_coords = [0.0, 10.0], y_coords = [5.0]),
            ),
            initial_input = 50.0,
        ),
    )
    @test inc == IncrementalCurve(PiecewiseStepData([0.0, 10.0], [5.0]), 50.0)

    avg = PSY.convert_cost(
        PSY.PC.AverageRateCurve(;
            function_data = PSY.PC.AverageRateCurveFunctionData(
                PSY.IC.LinearFunctionData(; proportional_term = 1.0, constant_term = 0.0),
            ),
            initial_input = 20.0,
        ),
    )
    @test avg == AverageRateCurve(LinearFunctionData(1.0, 0.0), 20.0)
end

@testset "convert_cost: power_units marker mapping" begin
    # The wire enum is COMPONENT_BASE/NATURAL_UNITS only — there is no system-base member.
    for (str, marker) in (
        ("NATURAL_UNITS", NaturalUnit()),
        ("COMPONENT_BASE", ComponentBaseUnit()),
    )
        curve = PSY.convert_cost(_po_cost_curve(; power_units = str))
        @test get_power_units(curve) == marker
        @test PSY._power_units_to_string(marker, curve).value == str
    end
    # Tested directly against the barrier: PC.CostCurve's own OpenAPI-generated enum
    # validator would reject "BOGUS"/"SYSTEM_BASE" at construction time, before
    # convert_cost ever runs.
    @test_throws ErrorException PSY._with_power_units(identity, "BOGUS")
    @test_throws ErrorException PSY._with_power_units(identity, "SYSTEM_BASE")
    @test_throws ErrorException PSY._with_power_units(identity, nothing)

    # The barrier hands `f` a CONCRETE marker, never a Union — that is the whole point of
    # its being higher-order, since the marker is a type parameter of the curve it builds.
    for (str, marker) in
        (("NATURAL_UNITS", NaturalUnit()), ("COMPONENT_BASE", ComponentBaseUnit()))
        @test PSY._with_power_units(typeof, str) === typeof(marker)
    end

    # A SystemBaseUnit curve has no valid wire value and no reachable base_power to
    # rescale against, so export errors rather than silently relabelling it COMPONENT_BASE.
    sb_curve = CostCurve(LinearCurve(10.0, 5.0), SystemBaseUnit())
    @test_throws ErrorException PSY.convert_cost_to_openapi(sb_curve)
end

@testset "convert_cost: CostCurve and EnergyInputCurve" begin
    cc = PSY.convert_cost(_po_cost_curve())
    @test cc isa CostCurve{LinearCurve, NaturalUnit}
    @test get_function_data(get_value_curve(cc)) == LinearFunctionData(10.0, 5.0)
    @test get_vom_cost(cc) == LinearCurve(0.0)

    cc_with_vom = PSY.convert_cost(_po_cost_curve(; vom_cost = _po_linear_io(2.0, 0.0)))
    @test get_vom_cost(cc_with_vom) == LinearCurve(2.0, 0.0)

    fc = PSY.convert_cost(
        PSY.PC.EnergyInputCurve(;
            energy_input_units = "MMBtu",
            energy_input_cost_units = "USD/MMBtu",
            power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
            value_curve = PSY.PC.ValueCurve(
                PSY.PC.IncrementalCurve(;
                    function_data = PSY.PC.IncrementalCurveFunctionData(
                        PSY.IC.PiecewiseStepData(;
                            x_coords = [0.0, 10.0, 20.0],
                            y_coords = [5.0, 6.0],
                        ),
                    ),
                    initial_input = 50.0,
                ),
            ),
            energy_input_cost = PSY.PC.EnergyInputCurveEnergyInputCost(3.5),
            vom_cost = _po_linear_io(0.0, 0.0),
        ),
    )
    @test fc isa EnergyInputCurve
    @test get_energy_input_cost(fc) == 3.5
    @test get_vom_cost(fc) == LinearCurve(0.0)

    @test get_energy_input_units(fc) == PSY.MMBtu

    # Both energy units the wire states as text round-trip.
    fc_gj = PSY.convert_cost(
        PSY.PC.EnergyInputCurve(;
            energy_input_units = "GJ",
            energy_input_cost_units = "USD/GJ",
            power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
            value_curve = PSY.PC.ValueCurve(_po_linear_io(1.0, 0.0)),
            energy_input_cost = PSY.PC.EnergyInputCurveEnergyInputCost(3.5),
            vom_cost = _po_linear_io(0.0, 0.0),
        ),
    )
    @test get_energy_input_units(fc_gj) == u"GJ"
    @test PSY.convert_cost_to_openapi(fc_gj).energy_input_units == "GJ"
    @test PSY.convert_cost_to_openapi(fc).energy_input_units == "MMBtu"

    # A curve without energy_input_type on the wire reads as fuel, with no startup offtake.
    @test get_energy_input_type(fc) == EnergyInputType.FUEL
    @test PSY.get_startup_energy_input_offtake(fc) == LinearCurve(0.0)
end

@testset "convert_cost: EnergyInputCurve keeps its input type and startup offtake" begin
    heat = EnergyInputCurve(;
        value_curve = LinearCurve(7.2, 12.5),
        energy_input_units = PSY.MMBtu, energy_input_cost_units = u"USD" / PSY.MMBtu,
        energy_input_cost = 0.0,
        startup_energy_input_offtake = LinearCurve(0.0, 40.0),
        energy_input_type = EnergyInputType.HEAT,
    )
    wire = PSY.convert_cost_to_openapi(heat)
    @test wire.energy_input_type.value == "HEAT"
    @test wire.variable_cost_type == "ENERGY_INPUT"
    back = PSY.convert_cost(wire)
    @test back == heat
    @test get_energy_input_type(back) == EnergyInputType.HEAT
    @test PSY.get_startup_energy_input_offtake(back) == LinearCurve(0.0, 40.0)
end

@testset "convert_cost: vom_cost must be LINEAR" begin
    bad = _po_cost_curve(;
        vom_cost = PSY.PC.InputOutputCurve(;
            function_data = PSY.PC.InputOutputCurveFunctionData(
                PSY.IC.QuadraticFunctionData(;
                    quadratic_term = 1.0,
                    proportional_term = 1.0,
                    constant_term = 1.0,
                ),
            ),
        ),
    )
    @test_throws ErrorException PSY.convert_cost(bad)
end

@testset "convert_cost: ThermalGenerationCost" begin
    po = PSY.PC.ThermalGenerationCost(;
        fixed = 100.0,
        shut_down = 50.0,
        start_up = PSY.PC.ThermalGenerationCostStartUp(200.0),
        variable_operation_cost = PSY.PC.ProductionVariableCostCurve(_po_cost_curve()),
    )
    cost = PSY.convert_cost(po)
    @test cost isa ThermalGenerationCost
    @test get_fixed(cost) == 100.0
    @test get_shut_down(cost) == 50.0
    @test get_start_up(cost) == 200.0
    @test get_function_data(get_value_curve(get_variable_operation_cost(cost))) ==
          LinearFunctionData(10.0, 5.0)

    po_stages = PSY.PC.ThermalGenerationCost(;
        fixed = 0.0,
        shut_down = 0.0,
        start_up = PSY.PC.ThermalGenerationCostStartUp(
            PSY.PC.StartUpStages(; hot = 1.0, warm = 2.0, cold = 3.0),
        ),
        variable_operation_cost = PSY.PC.ProductionVariableCostCurve(_po_cost_curve()),
    )
    cost_stages = PSY.convert_cost(po_stages)
    @test get_start_up(cost_stages) == (hot = 1.0, warm = 2.0, cold = 3.0)

    # `variable_operation_cost` has no `Nothing`/`Absent` variant on the wire, so a document
    # cannot express its absence — a missing value fails at construction.
    @test_throws UndefKeywordError PSY.PC.ThermalGenerationCost(;
        fixed = 0.0,
        shut_down = 0.0,
        start_up = PSY.PC.ThermalGenerationCostStartUp(0.0),
    )
end

@testset "convert_cost: RenewableGenerationCost" begin
    po = PSY.PC.RenewableGenerationCost(;
        variable_operation_cost = _po_cost_curve(), fixed = 10.0,
    )
    cost = PSY.convert_cost(po)
    @test cost isa RenewableGenerationCost
    @test get_fixed(cost) == 10.0
    @test get_curtailment_cost(cost) == zero(CostCurve)
    @test get_function_data(get_value_curve(get_variable_operation_cost(cost))) ==
          LinearFunctionData(10.0, 5.0)
end

@testset "convert_cost: HydroGenerationCost" begin
    po = PSY.PC.HydroGenerationCost(;
        fixed = 1.0,
        variable_operation_cost = PSY.PC.ProductionVariableCostCurve(_po_cost_curve()),
    )
    cost = PSY.convert_cost(po)
    @test cost isa HydroGenerationCost
    @test get_fixed(cost) == 1.0
end

@testset "convert_cost: HydroReservoirCost" begin
    po = PSY.PC.HydroReservoirCost(;
        level_shortage_cost = 1.0,
        level_surplus_cost = 2.0,
        spillage_cost = 3.0,
    )
    cost = PSY.convert_cost(po)
    @test cost isa HydroReservoirCost
    @test get_level_shortage_cost(cost) == 1.0
    @test get_level_surplus_cost(cost) == 2.0
    @test get_spillage_cost(cost) == 3.0
end

@testset "convert_cost: StorageCost" begin
    po = PSY.PC.StorageCost(;
        charge_variable_cost = nothing,
        discharge_variable_cost = _po_cost_curve(),
        fixed = 5.0,
        shut_down = 0.0,
        start_up = PSY.PC.StorageCostStartUp(
            PSY.PC.ChargeDischarge(; charge = 1.0, discharge = 2.0),
        ),
        energy_shortage_cost = 3.0,
        energy_surplus_cost = 4.0,
    )
    cost = PSY.convert_cost(po)
    @test cost isa StorageCost
    @test get_charge_variable_cost(cost) == zero(CostCurve)
    @test get_function_data(get_value_curve(get_discharge_variable_cost(cost))) ==
          LinearFunctionData(10.0, 5.0)
    @test get_start_up(cost) == (charge = 1.0, discharge = 2.0)
    @test get_energy_shortage_cost(cost) == 3.0
    @test get_energy_surplus_cost(cost) == 4.0
end

_po_offer_curve(x_coords, y_coords; power_units = "NATURAL_UNITS") = PSY.PC.CostCurve(;
    power_units = PSY.IC.UnitSystem(power_units),
    value_curve = PSY.PC.ValueCurve(
        PSY.PC.IncrementalCurve(;
            function_data = PSY.PC.IncrementalCurveFunctionData(
                PSY.IC.PiecewiseStepData(; x_coords = x_coords, y_coords = y_coords),
            ),
            initial_input = 0.0,
        ),
    ),
    vom_cost = _po_linear_io(0.0, 0.0),
)

@testset "convert_cost: ImportExportCost" begin
    po = PSY.PC.ImportExportCost(;
        import_offer_curves = _po_offer_curve([0.0, 100.0, 200.0], [10.0, 20.0]),
        export_offer_curves = _po_offer_curve([0.0, 50.0], [8.0]),
        energy_import_weekly_limit = 1000.0,
        energy_export_weekly_limit = 2000.0,
    )
    cost = PSY.convert_cost(po)
    @test cost isa ImportExportCost
    import_curve = get_import_offer_curves(cost)
    @test import_curve isa CostCurve{PiecewiseIncrementalCurve}
    @test get_function_data(get_value_curve(import_curve)) ==
          PiecewiseStepData([0.0, 100.0, 200.0], [10.0, 20.0])
    @test get_function_data(get_value_curve(get_export_offer_curves(cost))) ==
          PiecewiseStepData([0.0, 50.0], [8.0])
    @test get_energy_import_weekly_limit(cost) == 1000.0
    @test get_energy_export_weekly_limit(cost) == 2000.0
    # The schema has no `ancillary_service_offers`, so the export drops it and the import
    # cannot invent one.
    @test isempty(get_ancillary_service_offers(cost))
end

@testset "convert_cost: ImportExportCost with an unoffered side" begin
    po = PSY.PC.ImportExportCost(;
        import_offer_curves = _po_offer_curve([0.0, 100.0], [10.0]),
        export_offer_curves = nothing,
        energy_import_weekly_limit = 1000.0,
        energy_export_weekly_limit = 2000.0,
    )
    cost = PSY.convert_cost(po)
    @test get_export_offer_curves(cost) === PSY.ZERO_OFFER_CURVE
end

@testset "convert_cost: ImportExportCost offer curves must be piecewise incremental" begin
    po = PSY.PC.ImportExportCost(;
        import_offer_curves = _po_cost_curve(),
        export_offer_curves = nothing,
        energy_import_weekly_limit = 1000.0,
        energy_export_weekly_limit = 2000.0,
    )
    @test_throws ErrorException PSY.convert_cost(po)
end

@testset "convert_cost: ImportExportCost round trip" begin
    cost = ImportExportCost(;
        import_offer_curves = make_import_curve([0.0, 100.0, 200.0], [10.0, 20.0]),
        export_offer_curves = make_export_curve([0.0, 50.0], [8.0]),
        energy_import_weekly_limit = 1000.0,
        energy_export_weekly_limit = 2000.0,
    )
    # `ImportExportCost` has no `==`, so compare the fields the conversion carries.
    round_tripped = PSY.convert_cost(PSY.convert_cost_to_openapi(cost))
    @test get_import_offer_curves(round_tripped) == get_import_offer_curves(cost)
    @test get_export_offer_curves(round_tripped) == get_export_offer_curves(cost)
    @test get_energy_import_weekly_limit(round_tripped) ==
          get_energy_import_weekly_limit(cost)
    @test get_energy_export_weekly_limit(round_tripped) ==
          get_energy_export_weekly_limit(cost)
end

@testset "convert_reserve_variable: reserve Operating Reserve Demand Curve" begin
    @test PSY.convert_reserve_variable(nothing) === PSY.ZERO_OFFER_CURVE

    po_ordc = PSY.PC.CostCurve(;
        power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
        value_curve = PSY.PC.ValueCurve(
            PSY.PC.IncrementalCurve(;
                function_data = PSY.PC.IncrementalCurveFunctionData(
                    PSY.IC.PiecewiseStepData(; x_coords = [0.0, 100.0], y_coords = [10.0]),
                ),
                initial_input = 0.0,
            ),
        ),
        vom_cost = _po_linear_io(0.0, 0.0),
    )
    ordc = PSY.convert_reserve_variable(po_ordc)
    @test ordc isa CostCurve{PiecewiseIncrementalCurve}

    @test_throws ErrorException PSY.convert_reserve_variable(_po_cost_curve())
end

@testset "convert_cost: EnergyInputCurve with a time-series value curve and a fixed energy_input_cost" begin
    # A doubly-TS-backed shape only in the sense that the store binding is exercised twice
    # over: `value_curve` is a TIME_SERIES_INCREMENTAL curve (needs the store) while
    # `energy_input_cost` is a plain scalar (does not). The 1-arg ambient form must resolve the
    # store for the value curve regardless of which form `energy_input_cost` takes.
    store = IS.Store(; in_memory = true)
    try
        # `LinearFunctionData` values, not bare floats: the wire type below is a
        # `TimeSeriesLinearFunctionData`, and a key naming a `Float64`-valued series
        # cannot back one — the element type is part of the key's type now.
        series = SingleTimeSeries(;
            name = "heat_rate",
            data = TimeSeries.TimeArray(
                [
                    Dates.DateTime(2024, 1, 1, 0),
                    Dates.DateTime(2024, 1, 1, 1),
                    Dates.DateTime(2024, 1, 1, 2),
                ],
                [
                    IS.LinearFunctionData(8.0, 0.0),
                    IS.LinearFunctionData(8.5, 0.0),
                    IS.LinearFunctionData(9.0, 0.0),
                ],
            ),
        )
        IS.add_time_series!(
            store,
            1,
            "ThermalStandard",
            IS.get_owner_category(IS.InfrastructureSystemsComponent),
            series,
        )
        assoc_id = IS.get_association_id(only(IS.list_time_series_metadata(store)))

        fc = PSY._with_key_resolver(PSY.StoreKeyResolver(store)) do
            PSY.convert_cost(
                PSY.PC.EnergyInputCurve(;
                    energy_input_units = "MMBtu",
                    energy_input_cost_units = "USD/MMBtu",
                    power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
                    value_curve = PSY.PC.ValueCurve(
                        PSY.PC.TimeSeriesIncrementalCurve(;
                            function_data = PSY.IC.FunctionData(
                                PSY.IC.TimeSeriesLinearFunctionData(;
                                    association_id = assoc_id,
                                ),
                            ),
                            initial_input_association_id = nothing,
                        ),
                    ),
                    energy_input_cost = PSY.PC.EnergyInputCurveEnergyInputCost(3.5),
                    vom_cost = _po_linear_io(0.0, 0.0),
                ),
            )
        end
        @test fc isa EnergyInputCurve
        @test get_energy_input_cost(fc) == 3.5
        @test get_energy_input_cost_time_series(fc) === nothing
        @test get_function_data(get_value_curve(fc)) isa PSY.TimeSeriesFunctionData
    finally
        IS.close!(store)
    end
end

@testset "key resolvers: document rows resolve the keys the store resolves" begin
    sys = _ts_cost_fixture()
    doc = to_openapi(
        sys;
        time_series_storage_path = joinpath(mktempdir(), "time_series.h5"),
        write_time_series_data = false,
    )
    @test length(doc.time_series_associations) == 9
    by_store = PSY.StoreKeyResolver(IS.get_data_store(sys.data))
    by_rows = PSY.DocumentKeyResolver(doc)
    ids = [PSY._unwrap_oneof(row).association_id for row in doc.time_series_associations]
    @test length(unique(ids)) == 9
    for id in ids
        expected = PSY._resolve_time_series_key(by_store, id)
        actual = PSY._resolve_time_series_key(by_rows, id)
        @test typeof(actual) == typeof(expected)
        @test IS.get_association_id(actual) == id
    end
    start_up =
        get_start_up(get_operation_cost(get_component(ThermalStandard, sys, "market_gen")))
    @test typeof(PSY._resolve_time_series_key(by_rows, IS.get_association_id(start_up))) ==
          IS.TimeSeriesKey{IS.SingleTimeSeries{NTuple{3, Float64}}}

    missing_id = maximum(ids) + 1
    @test_throws ArgumentError PSY._resolve_time_series_key(by_rows, missing_id)
    @test_throws "association_id=$missing_id" PSY._resolve_time_series_key(
        by_rows,
        missing_id,
    )
    @test_throws ArgumentError PSY._resolve_time_series_key(
        PSY.DocumentKeyResolver(),
        first(ids),
    )

    push!(doc.time_series_associations, first(doc.time_series_associations))
    @test_throws IS.DataFormatError PSY.DocumentKeyResolver(doc)
    @test_throws "association_id=$(first(ids))" PSY.DocumentKeyResolver(doc)
end

@testset "convert_cost: EnergyInputCurve/MarketBidTimeSeriesCost need a bound import store" begin
    # `energy_input_cost_time_series` present but no active `from_openapi(System, doc)` import bound:
    # the 1-arg ambient form errors rather than silently treating it as absent.
    @test_throws ErrorException PSY.convert_cost(
        PSY.PC.EnergyInputCurve(;
            energy_input_units = "MMBtu",
            energy_input_cost_units = "USD/MMBtu",
            power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
            value_curve = PSY.PC.ValueCurve(_po_linear_io(1.0, 0.0)),
            energy_input_cost = PSY.PC.EnergyInputCurveEnergyInputCost(
                PSY.PC.ScalarTimeSeriesReference(; association_id = 7),
            ),
            vom_cost = _po_linear_io(0.0, 0.0),
        ),
    )
    @test_throws ErrorException PSY.convert_cost(
        PSY.PC.MarketBidTimeSeriesCost(;
            minimum_energy_offer = PSY.PC.TimeSeriesInputOutputCurve(;
                function_data = PSY.IC.FunctionData(
                    PSY.IC.TimeSeriesLinearFunctionData(; association_id = 1),
                ),
            ),
            start_up_association_id = 2,
            shut_down = PSY.PC.TimeSeriesInputOutputCurve(;
                function_data = PSY.IC.FunctionData(
                    PSY.IC.TimeSeriesLinearFunctionData(; association_id = 3),
                ),
            ),
            incremental_offer_curves = PSY.PC.CostCurve(;
                power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
                value_curve = PSY.PC.ValueCurve(
                    PSY.PC.TimeSeriesIncrementalCurve(;
                        function_data = PSY.IC.FunctionData(
                            PSY.IC.TimeSeriesPiecewiseStepData(; association_id = 4),
                        ),
                    ),
                ),
                vom_cost = _po_linear_io(0.0, 0.0),
            ),
            decremental_offer_curves = PSY.PC.CostCurve(;
                power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
                value_curve = PSY.PC.ValueCurve(
                    PSY.PC.TimeSeriesIncrementalCurve(;
                        function_data = PSY.IC.FunctionData(
                            PSY.IC.TimeSeriesPiecewiseStepData(; association_id = 5),
                        ),
                    ),
                ),
                vom_cost = _po_linear_io(0.0, 0.0),
            ),
            ancillary_service_offers = Int64[],
        ),
    )
end

@testset "weekly limits are MWh, unscaled, in both directions" begin
    # `INFINITE_BOUND` is a real value on the wire now, not a sentinel a scaling step has
    # to dodge — it rides across every conversion identically to any other MWh value.
    cost = ImportExportCost(;
        import_offer_curves = make_import_curve([0.0, 100.0], [10.0]),
        export_offer_curves = make_export_curve([0.0, 50.0], [8.0]),
        energy_import_weekly_limit = PSY.INFINITE_BOUND,
        energy_export_weekly_limit = 4321.0,
    )
    wire = PSY.convert_cost_to_openapi(cost)
    @test wire.energy_import_weekly_limit == PSY.INFINITE_BOUND
    @test wire.energy_export_weekly_limit == 4321.0
    round_tripped = PSY.convert_cost(wire)
    @test get_energy_import_weekly_limit(round_tripped) == PSY.INFINITE_BOUND
    @test get_energy_export_weekly_limit(round_tripped) == 4321.0
end

@testset "convert_cost_to_openapi(ImportExportTimeSeriesCost): no base_power argument" begin
    # The 2-arg fallback and base_power threading this converter used to need for scaling
    # are gone now that the field is MWh; it takes the cost alone.
    @test !hasmethod(
        PSY.convert_cost_to_openapi, Tuple{ImportExportTimeSeriesCost, Real},
    )
    @test !hasmethod(PSY.convert_cost_to_openapi, Tuple{OperationalCost, Real})
end

@testset "convert_cost: ImportExportCost and ImportExportTimeSeriesCost weekly limits round trip identically" begin
    # Regression test for the fixed asymmetry: a static `ImportExportCost` and a
    # time-series-backed `ImportExportTimeSeriesCost` carrying the same weekly limit value
    # must produce the same wire value and round-trip back to the same PSY value —
    # previously the time-series cost alone divided/multiplied by `base_power`, so a
    # non-1.0 base_power made the two diverge.
    store = IS.Store(; in_memory = true)
    try
        # An import/export offer curve is backed by `PiecewiseStepData` values; a
        # `Float64`-valued series' key no longer types as one.
        series = SingleTimeSeries(;
            name = "import_price",
            data = TimeSeries.TimeArray(
                [Dates.DateTime(2024, 1, 1, 0), Dates.DateTime(2024, 1, 1, 1)],
                [
                    PiecewiseStepData([0.0, 100.0], [10.0]),
                    PiecewiseStepData([0.0, 100.0], [12.0]),
                ],
            ),
        )
        IS.add_time_series!(
            store,
            1,
            "Source",
            IS.get_owner_category(IS.InfrastructureSystemsComponent),
            series,
        )
        assoc_id = IS.get_association_id(only(IS.list_time_series_metadata(store)))
        ts_key = IS.get_time_series_key(store, Int(assoc_id))

        static_cost = ImportExportCost(;
            import_offer_curves = make_import_curve([0.0, 100.0], [10.0]),
            export_offer_curves = make_export_curve([0.0, 50.0], [8.0]),
            energy_import_weekly_limit = 1000.0,
            energy_export_weekly_limit = 2000.0,
        )
        ts_cost = ImportExportTimeSeriesCost(;
            import_offer_curves = make_import_export_ts_curve(ts_key),
            export_offer_curves = make_import_export_ts_curve(ts_key),
            energy_import_weekly_limit = 1000.0,
            energy_export_weekly_limit = 2000.0,
        )

        static_wire = PSY.convert_cost_to_openapi(static_cost)
        ts_wire = PSY.convert_cost_to_openapi(ts_cost)
        @test static_wire.energy_import_weekly_limit == ts_wire.energy_import_weekly_limit
        @test static_wire.energy_export_weekly_limit == ts_wire.energy_export_weekly_limit

        # A wildly non-1.0 base_power must not perturb the round trip.
        ts_round_tripped = PSY.convert_cost(ts_wire, PSY.StoreKeyResolver(store), 250.0)
        @test get_energy_import_weekly_limit(ts_round_tripped) ==
              get_energy_import_weekly_limit(ts_cost)
        @test get_energy_export_weekly_limit(ts_round_tripped) ==
              get_energy_export_weekly_limit(ts_cost)
    finally
        IS.close!(store)
    end
end

@testset "to_openapi describes a cost's series owned by a dynamic injection" begin
    sys = System(100.0)
    bus = ACBus(; input_basis = u"CU",
        number = 1, name = "b", available = true, bustype = ACBusTypes.REF,
        voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = 230.0,
    )
    add_component!(sys, bus)

    gen = ThermalStandard(;
        name = "A", available = true, status = OperationalStates.ONLINE, bus = bus,
        active_power_setpoint = 1.0, reactive_power_setpoint = 0.0, rating = 2.0,
        active_power_limits = (min = 0.0, max = 2.0), reactive_power_limits = nothing,
        ramp_limits = nothing, operation_cost = ThermalGenerationCost(nothing),
        base_power = 100.0, time_limits = nothing,
        prime_mover_type = PrimeMovers.OT, fuel = ThermalFuels.OTHER,
        input_basis = u"CU",
    )
    add_component!(sys, gen)

    src = Source(;
        name = "S", available = true, bus = bus, active_power_setpoint = 0.0,
        reactive_power_setpoint = 0.0, R_th = 0.0, X_th = 1.0, internal_voltage = 1.0,
        internal_angle = 0.0,
        input_basis = u"CU",
    )
    add_component!(sys, src)

    # A dynamic injection is described by the document, so the series it owns is too.
    dyn = PeriodicVariableSource(; name = "S", R_th = 0.0, X_th = 1.0)
    add_component!(sys, dyn, src)
    @test PowerSystems.is_document_exportable(dyn)

    series = SingleTimeSeries(;
        name = "fuel_price",
        data = TimeSeries.TimeArray(
            [Dates.DateTime(2030, 1, 1, 0), Dates.DateTime(2030, 1, 1, 1)],
            [10.0, 12.0],
        ),
    )
    key = add_time_series!(sys, dyn, series)
    set_operation_cost!(
        gen,
        ThermalGenerationCost(;
            variable_operation_cost = EnergyInputCurve(
                LinearCurve(1.0),
                u"MMBtu",
                key,
                u"USD/MMBtu",
                EnergyInputType.FUEL,
            ),
            fixed = 0.0, start_up = 0.0, shut_down = 0.0,
        ),
    )

    dir = mktempdir()
    doc = to_openapi(sys; time_series_storage_path = joinpath(dir, "sidecar.h5"))
    @test any(
        row.value.owner_id == IS.get_id(dyn) for row in doc.time_series_associations
    )
end

@testset "convert_cost: EnergyInputCurve unit strings are vocabulary keys" begin
    for (units, cost_units, quantity, cost_quantity) in (
        (PSY.MMBtu, u"USD" / PSY.MMBtu, "EnergyInput", "CostPerEnergyInput"),
        (u"GJ", u"USD" / u"GJ", "EnergyInput", "CostPerEnergyInput"),
        (u"m^3", u"USD" / u"m^3", "Volume", "CostPerVolume"),
    )
        curve = EnergyInputCurve(;
            value_curve = LinearCurve(1.0),
            energy_input_units = units,
            energy_input_cost_units = cost_units,
            energy_input_cost = 2.0,
        )
        wire = PSY.convert_cost_to_openapi(curve)
        @test PSY.IC.has_conversion_factor(quantity, wire.energy_input_units)
        @test PSY.IC.has_conversion_factor(cost_quantity, wire.energy_input_cost_units)
        @test PSY.convert_cost(wire) == curve
    end
    @test PSY._energy_input_cost_units_to_wire(u"USD" / PSY.MMBtu) == "USD/MMBtu"
    @test_throws ArgumentError PSY.convert_cost_to_openapi(
        EnergyInputCurve(;
            value_curve = LinearCurve(1.0),
            energy_input_units = PSY.MMBtu,
            energy_input_cost_units = u"USD/(MW*hr)",
            energy_input_cost = 2.0,
        ),
    )
end
