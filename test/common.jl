import InfrastructureSystems
import Unitful
# PSY no longer exports `ustrip`; Unitful's strips every quantity, per-unit included.
using Unitful: ustrip

# Strip unit wrappers so accessor return values can be compared against the
# raw struct field type. Compound values (NamedTuple of units) are unwrapped
# element-wise.
_unwrap_units(x) = x
_unwrap_units(x::Unitful.Quantity) = Unitful.ustrip(x)
_unwrap_units(x::NamedTuple) = map(_unwrap_units, x)

mutable struct TestDevice <: Device
    name::String
end

mutable struct TestRenDevice <: RenewableGen
    name::String
end

mutable struct TestInjector <: StaticInjection
    name::String
end

struct NonexistentComponent <: StaticInjection end

"""A detached transformer circuit with the given base (circuits have no base setter)."""
_circuit_with_base(base_power::Float64; base_voltage_primary = nothing) =
    TransformerCircuit(;
        available = false, arc = Arc(ACBus(nothing), ACBus(nothing)),
        rating = 0.0,
        base_power = base_power, base_voltage_primary = base_voltage_primary,
        input_basis = u"CU",
    )

"""Build a minimal `System` + `ThermalStandard` with the requested component base
so unit-conversion tests don't depend on PSB-built fixtures."""
function _sys_with_thermal(; system_base = 100.0, component_base = 250.0)
    sys = System(system_base)
    bus = ACBus(; input_basis = u"CU",
        number = 1, name = "b1", available = true,
        bustype = ACBusTypes.REF,
        voltage_limits = (min = 0.9, max = 1.1), base_voltage = 138.0,
    )
    add_component!(sys, bus)
    gen = ThermalStandard(;
        name = "g1", available = true, status = OperationalStates.ONLINE, bus = bus,
        active_power_setpoint = 0.5, reactive_power_setpoint = 0.1, rating = 1.0,
        active_power_limits = (min = 0.0, max = 1.0),
        reactive_power_limits = (min = -1.0, max = 1.0),
        ramp_limits = nothing,
        operation_cost = ThermalGenerationCost(nothing),
        base_power = component_base,
        input_basis = u"CU",
    )
    add_component!(sys, gen)
    return sys, gen
end

"""
Create a system with supplemental attributes with the criteria below.

- Two GeographicInfo instances each assigned to multiple components.
- Two ThermalStandards each with two ForcedOutage instances and two PlannedOutage instances.
- Each outage has time series.
"""
function create_system_with_outages()
    sys = PSB.build_system(
        PSITestSystems,
        "c_sys5_uc";
        add_forecasts = true,
    )
    gens = collect(get_components(ThermalStandard, sys))
    gen1 = gens[1]
    gen2 = gens[2]
    geo1 = GeographicInfo(; geo_json = Dict("type" => "Point", "coordinates" => [1.0, 2.0]))
    geo2 = GeographicInfo(; geo_json = Dict("type" => "Point", "coordinates" => [3.0, 4.0]))
    time_series_transaction(sys) do txn
        begin_supplemental_attributes_update(sys) do
            add_supplemental_attribute!(sys, gen1, geo1)
            add_supplemental_attribute!(sys, gen1.bus, geo1)
            add_supplemental_attribute!(sys, gen2, geo2)
            add_supplemental_attribute!(sys, gen2.bus, geo2)
            initial_time = Dates.DateTime("2020-01-01T00:00:00")
            end_time = Dates.DateTime("2020-01-01T23:00:00")
            dates = collect(initial_time:Dates.Hour(1):end_time)
            fo1 = GeometricDistributionForcedOutage(;
                mean_time_to_recovery = 1.0,
                outage_transition_probability = 0.5,
            )
            fo2 = GeometricDistributionForcedOutage(;
                mean_time_to_recovery = 2.0,
                outage_transition_probability = 0.5,
            )
            po1 = PlannedOutage(; outage_schedule = "1")
            po2 = PlannedOutage(; outage_schedule = "2")
            add_supplemental_attribute!(sys, gen1, fo1)
            add_supplemental_attribute!(sys, gen1, po1)
            add_supplemental_attribute!(sys, gen2, fo2)
            add_supplemental_attribute!(sys, gen2, po2)
            for (i, outage) in enumerate((fo1, fo2, po1, po2))
                data = collect(i:(i + 23))
                ta = TimeSeries.TimeArray(dates, data, ["1"])
                name = "ts_$(i)"
                ts = SingleTimeSeries(; name = name, data = ta)
                add_time_series!(txn, outage, ts)
            end
        end
    end

    return sys
end

function create_system_with_subsystems()
    sys = PSB.build_system(
        PSITestSystems,
        "test_RTS_GMLC_sys";
        add_forecasts = true,
        time_series_read_only = false,
    )
    add_subsystem!(sys, "subsystem_1")
    for component in iterate_components(sys)
        add_component_to_subsystem!(sys, "subsystem_1", component)
    end

    # TODO: Replace with multiple valid subsystems
    return sys
end

function test_accessors(component)
    ps_type = typeof(component)

    for (field_name, field_type) in zip(fieldnames(ps_type), fieldtypes(ps_type))
        if field_name === :name
            func = getfield(InfrastructureSystems, Symbol("get_" * string(field_name)))
            _func! =
                getfield(InfrastructureSystems, Symbol("set_" * string(field_name) * "!"))
        else
            getter_name = Symbol("get_" * string(field_name))
            if !hasproperty(PowerSystems, getter_name)
                continue
            end
            func = getfield(PowerSystems, getter_name)
            if !hasmethod(func, (ps_type,))
                continue
            end
            setter_name = Symbol("set_" * string(field_name) * "!")
            # In some cases there is a getter but no setter.
            if hasproperty(PowerSystems, setter_name)
                _func! = getfield(PowerSystems, setter_name)
            else
                _func! = nothing
            end
        end

        # Unit-aware getters are tagged via `display_units_arg`. For unattached
        # test components, swap the tag's per-unit base for `u"CU"` (keeping a rate's
        # time) so the SU path, which needs system attachment, is skipped. Getters
        # tagged `u"NU"` (e.g. `get_base_power`, which rejects per-unit bases) keep it.
        units_arg = IS.display_units_arg(func, ps_type)
        val = if ismissing(units_arg)
            func(component)
        elseif units_arg == u"NU"
            func(component, u"NU")
        else
            func(component, PSY._with_generic(units_arg, u"CU"))
        end
        # Getters now wrap values (e.g. `0.5 SU` instead of raw `0.5`), so
        # compare the unwrapped value's type to `field_type`.
        @test _unwrap_units(val) isa field_type
        try
            if typeof(val) == Float64 || typeof(val) == Int
                if !isnan(val)
                    aux = val + 1
                    if _func! !== nothing
                        _func!(component, aux)
                        @test func(component) == aux
                    end
                end
            elseif typeof(val) == String
                aux = val * "1"
                if _func! !== nothing
                    _func!(component, aux)
                    @test func(component) == aux
                end
            elseif typeof(val) == Bool
                aux = !val
                if _func! !== nothing
                    _func!(component, aux)
                    @test func(component) == aux
                end
            else
                _func! !== nothing && _func!(component, val)
            end
        catch MethodError
            continue
        end
    end
end

"""
Round-trip `sys` through `to_file`/`from_file` and return the rebuilt system.

`form` picks which of the three `to_file` writes to exercise: `:directory` (default),
`:document` (a `.json` file plus its stem-named sidecar) or `:archive` (a `.sns` file).

The serde itself is tested once, in `test_openapi_file_io.jl`. Use this only where a test needs
a restored system to check that some *component* survives conversion. A document carries
component ids rather than UUIDs and does not carry component `ext`, so neither survives.
`:archive` only ever writes on `CU`, same as `to_file` itself — passing any other `units` with
it throws.
"""
function roundtrip_system(
    sys::System;
    form::Symbol = :directory,
    units::IS.AbstractUnitSystem = PSY.CU,
    kwargs...,
)
    dir = mktempdir()
    if form === :directory
        bundle = joinpath(dir, "case")
        to_file(sys, bundle; units = units, force = true)
        return from_file(bundle; kwargs...)
    elseif form === :document
        document = joinpath(dir, "case.json")
        to_file(sys, document; units = units, force = true)
        return from_file(document; kwargs...)
    elseif form === :archive
        archive = joinpath(dir, "case.sns")
        to_file(sys, archive; units = units, force = true)
        return from_file(archive; kwargs...)
    else
        error("form = $form is not supported. Use :directory, :document or :archive.")
    end
end

"""Round-trip a PO/PC struct through JSON, the same shape `JSON.parsefile` would hand to
`PowerCoreOpenAPIModels.document_from_json`. Uses `_encode`, not generic `JSON.json`, which
would serialize an enum wrapper's raw fields (`{"value": "SLACK"}`) instead of the wire
shape (`"SLACK"`)."""
openapi_raw(po) = JSON.parse(JSON.json(PSY.PC._encode(po)); dicttype = Dict{String, Any})

"""
Parse a JSON-shaped test document into the `SystemDocument` `from_openapi` takes.

The fixtures build plain `Dict`s because that is the shape a document has on disk and it is
easy to mutate for negative tests; this is the same step `from_file` performs via
`read_document`.
"""
to_test_document(doc::AbstractDict) = PSY.PC.document_from_json(doc)

"""
Errors a malformed document can raise.

Which one fires depends on where the defect is caught: `PowerCoreOpenAPIModels` raises
`DocumentFormatError` for structural problems it can see on its own (an unregistered type name,
an unresolved id, a duplicate id), while PowerSystems `error()`s for semantic ones only it can
judge (a component type with no converter, an unmapped time series type or multiplier).
"""
const DocumentError = Union{ErrorException, PSY.IC.DocumentFormatError}

"""A minimal, internally-consistent OpenAPI document: Area/LoadZone, two buses, an arc, a
thermal generator with a real cost curve, a load, and an online reserve the generator
contributes to. Shared by test_openapi_document.jl and test_openapi_export.jl;
`bus1_bustype = "SLACK"` exercises SLACK surviving the round trip as a distinct enum value,
and `include_fixed_admittance = false` drops the shunt row the export round-trip
predates."""
function make_openapi_test_doc(;
    bus1_bustype = "REF",
    include_fixed_admittance = true,
)
    area_po = PSY.PO.Area(;
        id = 1, name = "area1", peak_active_power = 100.0, peak_reactive_power = 20.0,
        load_response = 0.0, base_power = 100.0,
        power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
    )
    lz_po = PSY.PO.LoadZone(;
        id = 2, name = "lz1", peak_active_power = 100.0, peak_reactive_power = 20.0,
        base_power = 100.0, power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
    )
    bus1_po = PSY.PO.ACBus(;
        id = 3, number = 1, name = "bus1", available = true,
        bustype = PSY.PC.ACBusType(bus1_bustype),

        voltage_limits = PSY.IC.MinMax(; min = 0.9, max = 1.1),
        base_voltage = 138.0, area = 1, load_zone = 2,
    )
    bus2_po = PSY.PO.ACBus(;
        id = 4, number = 2, name = "bus2", available = true,
        bustype = PSY.PC.ACBusType("PQ"),

        voltage_limits = PSY.IC.MinMax(; min = 0.9, max = 1.1),
        base_voltage = 138.0, area = 1, load_zone = 2,
    )
    arc_po = PSY.PO.Arc(; id = 5, from_id = 3, to_id = 4)

    cost_po = PSY.PC.ThermalGenerationCost(;
        cost_type = "THERMAL",
        fixed = 100.0, shut_down = 50.0,
        start_up = PSY.PC.ThermalGenerationCostStartUp(200.0),
        variable_operation_cost = PSY.PC.ProductionVariableCostCurve(
            PSY.PC.CostCurve(;
                power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
                value_curve = PSY.PC.ValueCurve(
                    PSY.PC.InputOutputCurve(;
                        function_data = PSY.PC.InputOutputCurveFunctionData(
                            PSY.IC.LinearFunctionData(;
                                proportional_term = 10.0, constant_term = 5.0,
                            ),
                        ),
                    ),
                ),
                vom_cost = PSY.PC.InputOutputCurve(;
                    function_data = PSY.PC.InputOutputCurveFunctionData(
                        PSY.IC.LinearFunctionData(;
                            proportional_term = 0.0, constant_term = 0.0,
                        ),
                    ),
                ),
            ),
        ),
    )
    thermal_po = PSY.PO.ThermalStandard(;
        id = 6, name = "gen1", available = true,
        status = PSY.PO.OperationalStates("ONLINE"), bus = 4,
        active_power_setpoint = 50.0, reactive_power_setpoint = 10.0, rating = 100.0,
        active_power_limits = PSY.IC.MinMax(; min = 10.0, max = 100.0),
        reactive_power_limits = PSY.IC.MinMax(; min = -50.0, max = 50.0),
        ramp_limits = PSY.IC.UpDown(; up = 20.0, down = 20.0),
        operation_cost = PSY.PO.ThermalStandardOperationCost(cost_po),
        base_power = 100.0,
        power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
        time_limits = PSY.IC.UpDown(; up = 2.0, down = 2.0),
        prime_mover_type = PSY.PC.PrimeMovers("OT"),
        fuel = PSY.PC.ThermalFuels("NATURAL_GAS"),
        time_at_status = 100.0,
    )
    load_po = PSY.PO.PowerLoad(;
        id = 7, name = "load1", available = true, bus = 4,
        active_power = 30.0, reactive_power = 5.0, base_power = 100.0,
        power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
        max_active_power = 50.0, max_reactive_power = 10.0,
        conformity = PSY.PO.LoadConformity("CONFORMING"),
    )
    reserve_po = PSY.PO.OnlineReserve(;
        id = 8, name = "spin_up", available = true, time_frame = 10.0,
        requirement = 100.0, variable = PSY.IC.ABSENT, sustained_time = 60.0,
        max_output_fraction = 1.0, max_participation_factor = 1.0,
        deployed_fraction = 1.0, reserve_direction = PSY.PO.ReserveDirection("UP"),
    )

    components = Dict{String, Any}(
        "Area" => [openapi_raw(area_po)],
        "LoadZone" => [openapi_raw(lz_po)],
        "ACBus" => [openapi_raw(bus1_po), openapi_raw(bus2_po)],
        "Arc" => [openapi_raw(arc_po)],
        "ThermalStandard" => [openapi_raw(thermal_po)],
        "PowerLoad" => [openapi_raw(load_po)],
        "OnlineReserve" => [openapi_raw(reserve_po)],
    )
    if include_fixed_admittance
        shunt_po = PSY.PO.FixedAdmittance(;
            id = 9, name = "shunt1", available = true, bus = 4,
            admittance_units = PSY.PO.ShuntAdmittanceUnitBasis("COMPONENT_MVAR"),
            y = PSY.IC.ComplexNumber(; real = 0.0, imag = -50.0),
            base_power = 100.0,
        )
        components["FixedAdmittance"] = [openapi_raw(shunt_po)]
    end

    # Every field the SystemDocument schema marks required is present, including the empty
    # ones: a real producer always emits all of them, so a fixture that omits some would let
    # a reader regress into tolerating incomplete documents.
    return Dict{String, Any}(
        "schema_version" => PSY.IC.READER_VERSION,
        "components" => components,
        "supplemental_attributes" => [],
        "supplemental_attribute_associations" => [],
        "plant_associations" => [],
        "combined_cycle_associations" => [],
        # Service membership: service_id names the service component (spin_up), entity_id
        # the contributing device (gen1).
        "service_associations" => [
            Dict{String, Any}("service_id" => 8, "entity_id" => 6),
        ],
        "trading_hub_associations" => [],
        "time_series_associations" => [],
        "ext" => Dict{String, Any}(),
        "time_series_storage_file" => nothing,
    )
end

"""Stamp `power_units` to `value` on every raw component row in a JSON-shaped test document
that carries the field (rows of types without a `power_units` member are left alone)."""
function set_all_power_units!(doc::AbstractDict, value::AbstractString)
    for rows in values(doc["components"])
        for row in rows
            haskey(row, "power_units") && (row["power_units"] = value)
        end
    end
    return doc
end

"""
A small System exercising every member of a serialized bundle: topology, an injector, a
supplemental attribute, and (unless `with_time_series = false`) a time series so the HDF5
sidecar is written.

Shared by test_openapi_file_io.jl.
"""
function _file_io_fixture(; with_time_series = true)
    sys = System(100.0)
    PSY.set_name!(sys, "bundle-fixture")
    PSY.set_description!(sys, "round-trip check")

    area = Area(nothing)
    area.name = "a1"
    add_component!(sys, area)
    zone = LoadZone(nothing)
    zone.name = "z1"
    add_component!(sys, zone)

    bus = ACBus(nothing)
    bus.name = "b1"
    bus.number = 1
    bus.bustype = ACBusTypes.REF
    bus.base_voltage = 230.0
    bus.area = area
    bus.load_zone = zone
    add_component!(sys, bus)

    gen = ThermalStandard(nothing)
    set_bus!(gen, bus)
    gen.name = "g1"
    add_component!(sys, gen)

    add_supplemental_attribute!(
        sys,
        gen,
        EmissionsData(;
            name = "g1_CO2", pollutant = PollutantType.CO2,
            emission_rate = IncrementalCurve(;
                function_data = LinearFunctionData(0.0, 1.5), initial_input = 0.0,
            ),
            basis = EmissionBasis.FUEL_INPUT, start_up_adder = 0.0,
            mass_unit = MassUnit.LB, energy_unit = EnergyUnit.MMBTU, gwp = 1.0,
            available = true,
        ),
    )

    if with_time_series
        add_time_series!(
            sys,
            gen,
            SingleTimeSeries(
                "max_active_power",
                TimeSeries.TimeArray(
                    collect(
                        Dates.DateTime(2024, 1, 1):Dates.Hour(1):Dates.DateTime(
                            2024, 1, 1, 5,
                        ),
                    ),
                    collect(0.1:0.1:0.6),
                ),
            ),
        )
    end
    return sys
end

"""Fresh 100 MVA system with two attached buses (`b1` REF, `b2` PV) and a `TradingHub`
named `western_hub` over both. Returns `(sys, b1, b2, hub)`."""
function _market_hub_fixture()
    sys = System(100.0)
    b1 = ACBus(; input_basis = u"CU", number = 1, name = "b1", available = true,
        bustype = ACBusTypes.REF,
        voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = 230.0)
    b2 = ACBus(; input_basis = u"CU", number = 2, name = "b2", available = true,
        bustype = ACBusTypes.PV,
        voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = 230.0)
    add_component!(sys, b1)
    add_component!(sys, b2)
    hub = TradingHub(; name = "western_hub", buses = [b1, b2])
    add_component!(sys, hub)
    return (sys, b1, b2, hub)
end

# Time-series cost-resolution helpers shared by test_cost_functions.jl and
# test_market_components.jl. They live here so either file runs on its own; a helper
# defined in one test file and used by another only works when the files run in order.
# Each timestamp gets a *distinct* PiecewiseStepData so that resolving at a known
# `start_time` produces an unambiguous expected slice.
const _TS_RESOLVE_INITIAL_TIME = Dates.DateTime("2020-01-01")
const _TS_RESOLVE_RESOLUTION = Dates.Hour(1)
# Match RTS_GMLC's 24h forecast horizon. First step is distinct so the resolution
# at `_TS_RESOLVE_INITIAL_TIME` is unambiguously identifiable.
const _TS_RESOLVE_PWL_DATA = vcat(
    [PiecewiseStepData([1.0, 3.0, 5.0], [2.0, 4.0])],
    fill(PiecewiseStepData([2.0, 4.0, 6.0], [3.0, 5.0]), 23),
)

function _attach_pwl_forecast(sys, component, name)
    fcst = IS.Deterministic(;
        data = SortedDict(_TS_RESOLVE_INITIAL_TIME => _TS_RESOLVE_PWL_DATA),
        name = name,
        resolution = _TS_RESOLVE_RESOLUTION,
    )
    return add_time_series!(sys, component, fcst)
end

function _attach_linear_forecast(sys, component, name)
    fcst = IS.Deterministic(;
        data = SortedDict(
            _TS_RESOLVE_INITIAL_TIME => fill(IS.LinearFunctionData(1.0, 0.0), 24),
        ),
        name = name,
        resolution = _TS_RESOLVE_RESOLUTION,
    )
    return add_time_series!(sys, component, fcst)
end

"""
A System whose three costs are backed by 9 time series: a `MarketBidTimeSeriesCost` on
`market_gen` (6 keys), a time series price on `fuel_gen` (1 key) and an
`ImportExportTimeSeriesCost` on `import_source` (2 keys). Shared by
`test_openapi_cost_conversion.jl` and `test_openapi_bundle.jl`.
"""
function _ts_cost_fixture()
    sys = System(100.0)
    bus = ACBus(;
        number = 1, name = "bus1", available = true,
        bustype = ACBusTypes.REF,
        voltage_limits = (min = 0.9, max = 1.1), base_voltage = 230.0,
        input_basis = u"CU",
    )
    add_component!(sys, bus)

    t0 = Dates.DateTime(2024, 1, 1)
    stamps = collect(t0:Dates.Hour(1):(t0 + Dates.Hour(23)))
    add_static!(component, name, value) = add_time_series!(
        sys,
        component,
        SingleTimeSeries(;
            name = name,
            data = TimeSeries.TimeArray(stamps, fill(value, 24)),
        ),
    )
    add_forecast!(component, name, value) = add_time_series!(
        sys,
        component,
        IS.Deterministic(;
            name = name,
            data = SortedDict(t0 => fill(value, 24)),
            resolution = Dates.Hour(1),
        ),
    )
    function add_thermal!(name)
        gen = ThermalStandard(;
            name = name, available = true, status = OperationalStates.ONLINE, bus = bus,
            active_power_setpoint = 0.5, reactive_power_setpoint = 0.1, rating = 1.0,
            active_power_limits = (min = 0.0, max = 1.0),
            reactive_power_limits = (min = -1.0, max = 1.0),
            ramp_limits = nothing,
            operation_cost = ThermalGenerationCost(nothing),
            base_power = 100.0,
            input_basis = u"CU",
        )
        add_component!(sys, gen)
        return gen
    end

    market_gen = add_thermal!("market_gen")
    inc_offer =
        add_forecast!(market_gen, "inc_offer", PiecewiseStepData([0.0, 5.0], [2.0]))
    inc_initial_input = add_forecast!(market_gen, "inc_initial_input", 10.0)
    dec_offer = add_static!(market_gen, "dec_offer", PiecewiseStepData([0.0, 5.0], [1.0]))
    no_load = add_static!(market_gen, "no_load", LinearFunctionData(1.0, 0.0))
    shut_down = add_static!(market_gen, "shut_down", LinearFunctionData(2.0, 0.0))
    start_up = add_static!(market_gen, "start_up", (100.0, 200.0, 300.0))
    set_operation_cost!(
        market_gen,
        MarketBidTimeSeriesCost(;
            minimum_energy_offer = IS.TimeSeriesLinearCurve(no_load),
            start_up = start_up,
            shut_down = IS.TimeSeriesLinearCurve(shut_down),
            incremental_offer_curves = make_market_bid_ts_curve(
                inc_offer,
                inc_initial_input,
            ),
            decremental_offer_curves = make_market_bid_ts_curve(dec_offer),
        ),
    )

    fuel_gen = add_thermal!("fuel_gen")
    fuel_price = add_static!(fuel_gen, "fuel_price", 3.3)
    set_operation_cost!(
        fuel_gen,
        ThermalGenerationCost(
            EnergyInputCurve(
                LinearCurve(1.0),
                u"MMBtu",
                fuel_price,
                u"USD/MMBtu",
                EnergyInputType.FUEL,
            ),
            0.0,
            0.0,
            0.0,
        ),
    )

    import_source = Source(;
        name = "import_source",
        available = true,
        bus = bus,
        active_power_setpoint = 0.0,
        reactive_power_setpoint = 0.0,
        active_power_limits = (min = -2.0, max = 2.0),
        reactive_power_limits = (min = -2.0, max = 2.0),
        R_th = 0.01,
        X_th = 0.02,
        internal_voltage = 1.0,
        internal_angle = 0.0,
        base_power = 100.0,
        input_basis = u"CU",
    )
    add_component!(sys, import_source)
    import_offer = add_static!(
        import_source,
        "import_offer",
        PiecewiseStepData([0.0, 100.0], [10.0]),
    )
    export_offer =
        add_static!(import_source, "export_offer", PiecewiseStepData([0.0, 50.0], [8.0]))
    set_operation_cost!(
        import_source,
        ImportExportTimeSeriesCost(;
            import_offer_curves = make_import_export_ts_curve(import_offer),
            export_offer_curves = make_import_export_ts_curve(export_offer),
            energy_import_weekly_limit = 1000.0,
            energy_export_weekly_limit = 2000.0,
        ),
    )
    return sys
end
