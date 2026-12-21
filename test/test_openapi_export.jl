# Field-for-field tests for the OpenAPI export converters — the reverse of
# test_openapi_converters.jl/test_openapi_document.jl. Each per-type testset builds a PSY
# component directly (not via `from_openapi`), exports it, and asserts the resulting PO
# struct's fields, including the exact inverted unit-conversion numbers. The round-trip
# assertions follow the exact specification.

_export_bus(;
    number = 1,
    area = nothing,
    load_zone = nothing,
    bustype = ACBusTypes.REF,
    voltage_setpoint = nothing,
) =
    ACBus(; input_basis = u"CU",
        number = number, name = "bus$number", available = true, bustype = bustype,
        voltage_limits = (min = 0.9, max = 1.1), voltage_setpoint = voltage_setpoint,
        base_voltage = 138.0, area = area, load_zone = load_zone,
    )

"""The setpoint keyword one terminal's DC mode selects, as a splattable pair."""
_dc_setpoint_kwarg(mode, side, value) =
    if mode == VSCDCControlModes.DC_POWER
        (Symbol("dc_power_setpoint_", side) => value,)
    else
        (Symbol("dc_voltage_setpoint_", side) => value,)
    end

"""The setpoint keyword one terminal's AC mode selects, as a splattable tuple: `AC_VOLTAGE` has none."""
_ac_setpoint_kwarg(mode, side, value) =
    if mode == VSCACControlModes.AC_POWER_FACTOR
        (Symbol("power_factor_setpoint_", side) => value,)
    else
        ()
    end

"""
A `TwoTerminalVSCLine` on a 100 MVA / 200 kV DC base, with one converter on each DC control
mode so both DC setpoint fields are exercised at once, and a quadratic loss on the `to` side
to cover the second arm of the `Union{LinearCurve, QuadraticCurve}` field. Each mode's
selected setpoint is populated and its partner left `nothing`.
"""
_export_vsc(
    arc;
    ac_control_from = VSCACControlModes.AC_POWER_FACTOR,
    ac_control_to = VSCACControlModes.AC_POWER_FACTOR,
    dc_control_to = VSCDCControlModes.DC_VOLTAGE,
    rated_dc_voltage = 200.0,
    rated_ac_voltage_from = 0.0,
    rated_ac_voltage_to = 0.0,
) = TwoTerminalVSCLine(;
    name = "vsc1", available = true, arc = arc,
    rating = 2.0,
    g = 0.5,
    dc_control_from = VSCDCControlModes.DC_POWER,
    ac_control_from = ac_control_from,
    dc_power_setpoint_from = 0.4,
    _ac_setpoint_kwarg(ac_control_from, "from", 0.95)...,
    rated_ac_voltage_from = rated_ac_voltage_from,
    converter_loss_from = LossCurve(LinearCurve(1.2, 0.5), NaturalUnit()),
    max_dc_current_from = 1.0, rating_from = 2.0,
    reactive_power_limits_from = (min = -1.0, max = 1.0),
    power_factor_weighting_fraction_from = 0.5,
    voltage_limits_from = (min = 0.9, max = 1.1),
    dc_voltage_droop_from = 0.0,
    dc_control_to = dc_control_to,
    ac_control_to = ac_control_to,
    _dc_setpoint_kwarg(dc_control_to, "to", 1.02)...,
    _ac_setpoint_kwarg(ac_control_to, "to", 0.98)...,
    rated_ac_voltage_to = rated_ac_voltage_to,
    converter_loss_to = LossCurve(QuadraticCurve(0.01, 1.1, 0.4), NaturalUnit()),
    max_dc_current_to = 1.0, rating_to = 2.0,
    reactive_power_limits_to = (min = -1.0, max = 1.0),
    power_factor_weighting_fraction_to = 0.5,
    voltage_limits_to = (min = 0.9, max = 1.1),
    dc_voltage_droop_to = 0.0, rated_dc_voltage = rated_dc_voltage,
    remote_regulated_bus_from = nothing, remote_regulated_bus_to = get_from(arc),
    base_power = 100.0,
    input_basis = u"CU",
)

@testset "OpenAPI export converters: ACBus / Area / LoadZone / Arc" begin
    area = Area(;
        name = "area1",
        peak_active_power = 2.5,
        peak_reactive_power = 0.5,
        input_basis = u"CU",
    )
    lz = LoadZone(;
        name = "lz1",
        peak_active_power = 2.5,
        peak_reactive_power = 0.5,
        input_basis = u"CU",
    )
    bus1 = _export_bus(; number = 1, area = area, load_zone = lz)
    bus2 = _export_bus(; number = 2, area = area, load_zone = lz, bustype = ACBusTypes.PQ)

    sys = System(100.0)
    add_component!(sys, area)
    add_component!(sys, lz)
    add_component!(sys, bus1)
    add_component!(sys, bus2)
    arc = Arc(; from = bus1, to = bus2)
    add_component!(sys, arc)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = area
    refs[2] = lz
    refs[3] = bus1
    refs[4] = bus2
    refs[5] = arc

    expected_peak(::ComponentBaseUnit, pu) = pu
    expected_peak(::NaturalUnit, pu) = pu * 100.0

    for val in (CU, NU)
        area_po = PSY.to_openapi(area, refs, val)
        @test area_po.id == 1
        @test area_po.name == "area1"
        @test area_po.peak_active_power == expected_peak(val, 2.5)
        @test area_po.peak_reactive_power == expected_peak(val, 0.5)
        @test area_po.load_response == 0.0
        @test area_po.power_units == PSY._power_units_string(val)

        lz_po = PSY.to_openapi(lz, refs, val)
        @test lz_po.peak_active_power == expected_peak(val, 2.5)
        @test lz_po.peak_reactive_power == expected_peak(val, 0.5)
        @test lz_po.power_units == PSY._power_units_string(val)

        bus_po = PSY.to_openapi(bus1, refs, val)
        @test bus_po.id == 3
        @test bus_po.number == 1
        @test bus_po.bustype.value == "REF"
        @test bus_po.area == 1
        @test bus_po.load_zone == 2

        arc_po = PSY.to_openapi(arc, refs, val)
        @test arc_po.from_id == 3
        @test arc_po.to_id == 4
    end
end

@testset "OpenAPI export converters: Line" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    line = Line(;
        name = "line1", available = true,
        arc = arc, r = 0.01, x = 0.1, b = (from = 0.001, to = 0.002), rating = 1.75,
        angle_limits = (min = -1.57, max = 1.57), rating_b = 1.75, rating_c = nothing,
        g = (from = 0.0, to = 0.0),
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, bus1)
    add_component!(sys, bus2)
    add_component!(sys, arc)
    add_component!(sys, line)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc
    refs[4] = line

    device_po = PSY.to_openapi(line, refs, CU)
    @test device_po.rating == 1.75
    @test device_po.base_power == 100.0
    @test device_po.rating_c isa PSY.IC.Absent

    natural_po = PSY.to_openapi(line, refs, NU)
    @test natural_po.rating == 175.0
    @test natural_po.rating_b == 175.0
    @test natural_po.rating_c isa PSY.IC.Absent
    @test natural_po.r == 0.01
    @test natural_po.b.from == 0.001
    @test natural_po.base_power == PSY.get_base_power(refs)
end

@testset "OpenAPI export converters: TransformerCircuit / TwoWindingTransformer" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    circuit = TransformerCircuit(;
        available = true, arc = arc, tap = 1.0, alpha = 0.05, r = 0.01, x = 0.1,
        control_objective = TransformerControlObjective.UNDEFINED,
        number_of_tap_positions = 33, rating = 2.0, rating_b = nothing,
        rating_c = nothing,
        base_power = 50.0,
        base_voltage_primary = 138.0, base_voltage_secondary = 69.0,
        input_basis = u"CU",
    )
    xfmr = TwoWindingTransformer(;
        name = "xfmr1", circuit = circuit,
        magnetizing_shunt = Complex(0.01, 0.02),
        shunt_location = TwoWindingTransformerShuntLocation.PRIMARY,
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, bus1)
    add_component!(sys, bus2)
    add_component!(sys, arc)
    add_component!(sys, xfmr)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc
    refs[4] = circuit
    refs[5] = xfmr

    circuit_natural = PSY.to_openapi(circuit, refs, NU)
    @test circuit_natural.alpha == 0.05
    @test circuit_natural.r == 0.01
    @test circuit_natural.rating == 100.0
    @test circuit_natural.rating_b isa PSY.IC.Absent
    @test circuit_natural.control_objective.value == "UNDEFINED"
    @test circuit_natural.parameter_units.value == "COMPONENT_BASE"

    circuit_device = PSY.to_openapi(circuit, refs, CU)
    @test circuit_device.rating == 2.0

    for val in (CU, NU)
        xfmr_po = PSY.to_openapi(xfmr, refs, val)
        @test xfmr_po.circuit == 4
        @test xfmr_po.magnetizing_shunt.real == 0.01
        @test xfmr_po.magnetizing_shunt.imag == 0.02
        @test xfmr_po.shunt_location.value == "PRIMARY"
    end
end

@testset "OpenAPI export converters: TransmissionInterface" begin
    bus1 = _export_bus(; number = 1)
    line = Line(;
        name = "line1", available = true,
        arc = Arc(; from = bus1, to = bus1), r = 0.01,
        x = 0.1, b = (from = 0.0, to = 0.0), rating = 1.0,
        angle_limits = (min = -1.57, max = 1.57),
        input_basis = u"CU",
    )
    tx = TransmissionInterface(; name = "iface1", available = true,
        active_power_flow_limits = (min = -10.0, max = 10.0),
        branches = [line],
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, bus1)
    add_component!(sys, get_arc(line))
    add_component!(sys, line)
    set_direction_mapping!(tx, Dict(IS.get_id(line) => 1))
    add_component!(sys, tx)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = get_arc(line)
    refs[3] = line
    refs[4] = tx

    expected_limits(::ComponentBaseUnit) = (min = -10.0, max = 10.0)
    expected_limits(::NaturalUnit) = (min = -1000.0, max = 1000.0)

    for val in (CU, NU)
        tx_po = PSY.to_openapi(tx, refs, val)
        @test tx_po.id == 4
        limits = expected_limits(val)
        @test tx_po.active_power_flow_limits.min == limits.min
        @test tx_po.active_power_flow_limits.max == limits.max
        @test tx_po.violation_penalty === PSY.IC.ABSENT
        @test tx_po.direction_mapping.additional_properties ==
              Dict("line1" => 1)
        @test tx_po.power_units == PSY._power_units_string(val)

        # Round-trip: import(export(x)) == x.
        round_tripped = PSY.from_openapi(tx_po, refs, val)
        @test get_active_power_flow_limits(round_tripped, u"CU") ==
              get_active_power_flow_limits(tx, u"CU")
    end
end

@testset "OpenAPI export converters: ThreeWindingTransformer" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    bus3 = _export_bus(; number = 3, bustype = ACBusTypes.PQ)
    star = _export_bus(; number = 901, bustype = ACBusTypes.PQ)
    arc1 = Arc(; from = bus1, to = star)
    arc2 = Arc(; from = bus2, to = star)
    arc3 = Arc(; from = bus3, to = star)

    t3w = ThreeWindingTransformer(nothing)
    set_name!(t3w, "t3w1")
    set_arc!(get_primary_circuit(t3w), arc1)
    set_arc!(get_secondary_circuit(t3w), arc2)
    set_arc!(get_tertiary_circuit(t3w), arc3)
    foreach(c -> set_available!(c, true), get_circuits(t3w))
    set_star_bus!(t3w, star)
    set_r_12!(t3w, 0.01 * u"CU")
    set_x_12!(t3w, 0.1 * u"CU")
    set_r_23!(t3w, 0.015 * u"CU")
    set_x_23!(t3w, 0.15 * u"CU")
    set_r_31!(t3w, 0.02 * u"CU")
    set_x_31!(t3w, 0.2 * u"CU")
    set_base_power_12!(t3w, 100.0)
    set_base_power_23!(t3w, 100.0)
    set_base_power_31!(t3w, 100.0)
    set_magnetizing_shunt!(t3w, (0.03 + 0.0im) * u"CU")
    set_shunt_location!(t3w, ThreeWindingTransformerShuntLocation.STAR)

    sys = System(100.0)
    for b in (bus1, bus2, bus3, star)
        add_component!(sys, b)
    end
    foreach(a -> add_component!(sys, a), (arc1, arc2, arc3))
    add_component!(sys, t3w)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = bus3
    refs[4] = star
    refs[5] = arc1
    refs[6] = arc2
    refs[7] = arc3
    refs[8] = get_primary_circuit(t3w)
    refs[9] = get_secondary_circuit(t3w)
    refs[10] = get_tertiary_circuit(t3w)
    refs[11] = t3w

    for val in (CU, NU)
        t3w_po = PSY.to_openapi(t3w, refs, val)
        @test t3w_po.primary_circuit == 8
        @test t3w_po.secondary_circuit == 9
        @test t3w_po.tertiary_circuit == 10
        @test t3w_po.star_bus == 4
        @test t3w_po.parameter_units.value == "COMPONENT_BASE"
        @test t3w_po.r_12 == 0.01
        @test t3w_po.r_31 == 0.02
        @test t3w_po.base_power_23 == 100.0
        @test t3w_po.admittance_units.value == "COMPONENT_BASE"
        @test t3w_po.magnetizing_shunt.real == 0.03
        @test t3w_po.shunt_location.value == "STAR"
    end

    # A pairwise block left unstated (PSY validates it as all or none) is omitted from the
    # blob, which the schema allows; written as `nothing` it would encode as null.
    t3w_bare = ThreeWindingTransformer(nothing)
    set_name!(t3w_bare, "t3w_bare")
    set_arc!(get_primary_circuit(t3w_bare), arc1)
    set_arc!(get_secondary_circuit(t3w_bare), arc2)
    set_arc!(get_tertiary_circuit(t3w_bare), arc3)
    foreach(c -> set_available!(c, true), get_circuits(t3w_bare))
    set_star_bus!(t3w_bare, star)
    set_magnetizing_shunt!(t3w_bare, (0.03 + 0.0im) * u"CU")
    set_shunt_location!(t3w_bare, ThreeWindingTransformerShuntLocation.STAR)
    add_component!(sys, t3w_bare)
    refs[12] = get_primary_circuit(t3w_bare)
    refs[13] = get_secondary_circuit(t3w_bare)
    refs[14] = get_tertiary_circuit(t3w_bare)
    refs[15] = t3w_bare
    bare_po = PSY.to_openapi(t3w_bare, refs, CU)
    @test bare_po.r_12 === PSY.IC.ABSENT
    @test bare_po.x_31 === PSY.IC.ABSENT
    @test bare_po.base_power_12 === PSY.IC.ABSENT
    @test PSY.PO._encode(bare_po) !== nothing
end

@testset "OpenAPI export converters: Source" begin
    bus1 = _export_bus(; number = 1)
    src = Source(;
        name = "src1", available = true, bus = bus1, active_power_setpoint = 0.1,
        reactive_power_setpoint = 0.0, R_th = 0.01,
        X_th = 0.1, base_power = 100.0,
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, bus1)
    add_component!(sys, src)
    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = src

    # An unstated base voltage is omitted from the blob rather than written as null.
    natural_po = PSY.to_openapi(src, refs, NU)
    @test natural_po.active_power_setpoint == 10.0
    @test natural_po.base_voltage === PSY.IC.ABSENT
    @test PSY.PO._encode(natural_po) !== nothing

    set_base_voltage!(src, 230.0)
    @test PSY.to_openapi(src, refs, NU).base_voltage == 230.0
end

@testset "OpenAPI export converters: FixedAdmittance" begin
    bus1 = _export_bus(; number = 1)
    shunt = FixedAdmittance(;
        name = "shunt1", available = true, bus = bus1, Y = Complex(0.0, -1.0),
    )
    sys = System(100.0)
    add_component!(sys, bus1)
    add_component!(sys, shunt)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = shunt

    # The wire enum has no system-base member, so PSY's system-base pu Y rides as
    # COMPONENT_MVAR (MVAr at unity voltage) scaled by the document's system base —
    # the same value regardless of the document's unit_system.
    for val in (CU, NU)
        shunt_po = PSY.to_openapi(shunt, refs, val)
        @test shunt_po.id == 2
        @test shunt_po.bus == 1
        @test shunt_po.admittance_units.value == "COMPONENT_MVAR"
        @test shunt_po.y.real == 0.0
        @test shunt_po.y.imag == -100.0

        # Round-trip: import(export(x)) == x.
        round_tripped = PSY.from_openapi(shunt_po, refs, val)
        @test get_Y(round_tripped) == get_Y(shunt)
    end
end

@testset "OpenAPI export converters: TwoTerminalGenericHVDCLine" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    hvdc = TwoTerminalGenericHVDCLine(;
        name = "hvdc1", available = true, arc = arc, active_power_setpoint = 0.5,
        rating = 1.0,
        reactive_power_limits_from = (min = -0.5, max = 0.5),
        reactive_power_limits_to = (min = -0.5, max = 0.5),
        loss = LossCurve(LinearCurve(0.01, 0.0), NaturalUnit()),
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, bus1)
    add_component!(sys, bus2)
    add_component!(sys, arc)
    add_component!(sys, hvdc)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc
    refs[4] = hvdc

    natural_po = PSY.to_openapi(hvdc, refs, NU)
    @test natural_po.active_power_setpoint == 50.0
    @test natural_po.rating == 100.0
    @test natural_po.reactive_power_limits_to.max == 50.0
    @test natural_po.loss.value_curve.value.function_data.value.proportional_term == 0.01

    device_po = PSY.to_openapi(hvdc, refs, CU)
    @test device_po.active_power_setpoint == 0.5
    @test device_po.rating == 1.0

    # A loss authored on the component base is written on that basis, not refused.
    hvdc_cu = TwoTerminalGenericHVDCLine(;
        name = "hvdc_cu", available = true, arc = arc, active_power_setpoint = 0.5,
        rating = 1.0,
        reactive_power_limits_from = (min = -0.5, max = 0.5),
        reactive_power_limits_to = (min = -0.5, max = 0.5),
        loss = LossCurve(LinearCurve(0.01, 0.0), ComponentBaseUnit()),
        input_basis = u"CU",
    )
    add_component!(sys, hvdc_cu)
    refs[5] = hvdc_cu
    cu_po = PSY.to_openapi(hvdc_cu, refs, NU)
    @test cu_po.loss.power_units.value == "COMPONENT_BASE"
    @test cu_po.loss.value_curve.value.function_data.value.proportional_term == 0.01
end

@testset "OpenAPI export converters: TModelHVDCLine" begin
    # Exception among the branches: `active_power_flow`/`operational_flow_limit`
    # declare x-unit "MW" outright, fixed natural units with no `power_units` discriminator
    # and no `base_power` field. Both export
    # methods multiply by `get_base_power(refs)` and are identical; `base_current` (not a
    # power base) is `r`/`l`/`c`'s own anchor and rides through untouched.
    dcbus1 = DCBus(; input_basis = u"CU",
        number = 1, name = "dcbus1", available = true,
        voltage_limits = (min = 0.9, max = 1.1), base_voltage = 500.0,
    )
    dcbus2 = DCBus(; input_basis = u"CU",
        number = 2, name = "dcbus2", available = true,
        voltage_limits = (min = 0.9, max = 1.1), base_voltage = 500.0,
    )
    arc = Arc(; from = dcbus1, to = dcbus2)
    tmodel = TModelHVDCLine(;
        name = "tmodel1", available = true, arc = arc,
        r = 0.01, l = 0.02, c = 0.03,
        operational_flow_limit = (
            from_to = (min = 0.0, max = 1.0), to_from = (min = 0.0, max = 1.0),
        ),
        base_current = 0.2,
        input_basis = u"CU",
    )
    sys = System(250.0)
    add_component!(sys, dcbus1)
    add_component!(sys, dcbus2)
    add_component!(sys, arc)
    add_component!(sys, tmodel)

    refs = PSY.OpenAPIRefs(250.0)
    refs[1] = dcbus1
    refs[2] = dcbus2
    refs[3] = arc
    refs[4] = tmodel

    natural_po = PSY.to_openapi(tmodel, refs, NU)
    @test !hasfield(typeof(natural_po), :power_units)
    @test !hasfield(typeof(natural_po), :base_power)
    @test natural_po.operational_flow_limit.from_to_max == 250.0
    @test natural_po.operational_flow_limit.to_from_max == 250.0
    @test natural_po.base_current == 0.2

    device_po = PSY.to_openapi(tmodel, refs, CU)
    @test device_po.operational_flow_limit.from_to_max == 250.0
    @test device_po.base_current == 0.2
end

@testset "OpenAPI export converters: AreaInterchange (generated import, hand-written export)" begin
    # Codegen emits only `from_openapi` (see export_generated_types.jl's header); `to_openapi`
    # for this newly openapi_type-annotated struct is hand-written here to match exactly
    # what such a generator would emit, same as every other generated-import type in
    # export_generated_types.jl.
    area1 = Area(; name = "area1", input_basis = u"CU")
    area2 = Area(; name = "area2", input_basis = u"CU")
    interchange = AreaInterchange(;
        name = "flow12", available = true, scheduled_transfer = 0.25,
        from_area = area1, to_area = area2,
        flow_limits = (from_to = 1.0, to_from = -1.0),
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, area1)
    add_component!(sys, area2)
    add_component!(sys, interchange)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = area1
    refs[2] = area2
    refs[3] = interchange

    device_po = PSY.to_openapi(interchange, refs, CU)
    @test device_po.scheduled_transfer == 0.25
    @test device_po.flow_limits.from_to == 1.0
    @test device_po.flow_limits.to_from == -1.0
    @test device_po.base_power == 100.0

    natural_po = PSY.to_openapi(interchange, refs, NU)
    @test natural_po.scheduled_transfer == 25.0
    @test natural_po.flow_limits.from_to == 100.0
    @test natural_po.flow_limits.to_from == -100.0
    @test natural_po.base_power == 100.0

    # Round trip through the generated `from_openapi` reproduces the original component.
    import_refs = PSY.OpenAPIRefs(100.0)
    import_refs[1] = area1
    import_refs[2] = area2
    reimported =
        PSY.from_openapi(device_po, import_refs, CU)
    @test get_scheduled_transfer(reimported, u"CU") ≈
          get_scheduled_transfer(interchange, u"CU")
    @test get_flow_limits(reimported, u"CU") == get_flow_limits(interchange, u"SU")
end

@testset "OpenAPI export converters: ThermalStandard / PowerLoad" begin
    bus = _export_bus(; number = 1)
    cost = ThermalGenerationCost(;
        variable_operation_cost = CostCurve(;
            value_curve = InputOutputCurve(LinearFunctionData(10.0, 5.0)),
        ),
        fixed = 100.0, start_up = 200.0, shut_down = 50.0,
    )
    gen = ThermalStandard(;
        name = "gen1", available = true, status = OperationalStates.ONLINE, bus = bus,
        active_power_setpoint = 0.25, reactive_power_setpoint = 0.05, rating = 0.5,
        active_power_limits = (min = 0.05, max = 0.5),
        reactive_power_limits = (min = -0.25, max = 0.25),
        ramp_limits = (up = 0.1, down = 0.1), operation_cost = cost, base_power = 200.0,
        time_limits = (up = 2.0, down = 2.0),
        prime_mover_type = PrimeMovers.OT, fuel = ThermalFuels.NATURAL_GAS,
        time_at_status = 100.0,
        input_basis = u"CU",
    )
    load = PowerLoad(;
        name = "load1", available = true, bus = bus, active_power = 0.3,
        reactive_power = 0.05,
        base_power = 100.0, max_active_power = 0.5, max_reactive_power = 0.1,
        conformity = LoadConformity.CONFORMING,
        input_basis = u"CU",
    )
    sys = System(100.0)
    add_component!(sys, bus)
    add_component!(sys, gen)
    add_component!(sys, load)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus
    refs[2] = gen
    refs[3] = load

    gen_natural = PSY.to_openapi(gen, refs, NU)
    @test gen_natural.active_power_setpoint == 50.0
    @test gen_natural.rating == 100.0
    @test gen_natural.active_power_limits.min == 10.0
    @test gen_natural.active_power_limits.max == 100.0
    @test gen_natural.prime_mover_type.value == "OT"
    @test gen_natural.fuel.value == "NATURAL_GAS"
    @test gen_natural.operation_cost.value.fixed == 100.0
    @test gen_natural.status.value == "ONLINE"
    @test gen_natural.commitment_mode.value == "COMMITTED"

    gen_device = PSY.to_openapi(gen, refs, CU)
    @test gen_device.active_power_setpoint == 0.25
    @test gen_device.rating == 0.5

    load_natural = PSY.to_openapi(load, refs, NU)
    @test load_natural.active_power == 30.0
    @test load_natural.max_active_power == 50.0
    @test load_natural.conformity.value == "CONFORMING"

    load_device = PSY.to_openapi(load, refs, CU)
    @test load_device.active_power == 0.3
end

@testset "OpenAPI export converters: InterruptiblePowerLoad / ShiftablePowerLoad" begin
    bus = _export_bus(; number = 1)
    cost = LoadCost(CostCurve(LinearCurve(150.0)), 2400.0)
    iload = InterruptiblePowerLoad(
        "iload1", true, bus, 0.3, 0.05, 0.3, 0.05, 100.0, cost,
    )
    sload = ShiftablePowerLoad(
        "sload1", true, bus, 0.3, (min = 0.03, max = 0.3), 0.05, 0.3, 0.05, 100.0, 24,
        cost,
    )
    sys = System(100.0)
    add_component!(sys, bus)
    add_component!(sys, iload)
    add_component!(sys, sload)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus
    refs[2] = iload
    refs[3] = sload

    iload_natural = PSY.to_openapi(iload, refs, NU)
    @test iload_natural.active_power == 30.0
    @test iload_natural.max_active_power == 30.0
    @test iload_natural.conformity.value == "UNDEFINED"
    @test iload_natural.operation_cost.value.fixed == 2400.0

    iload_device = PSY.to_openapi(iload, refs, CU)
    @test iload_device.active_power == 0.3

    sload_natural = PSY.to_openapi(sload, refs, NU)
    @test sload_natural.active_power == 30.0
    @test sload_natural.active_power_limits.min == 3.0
    @test sload_natural.active_power_limits.max == 30.0
    @test sload_natural.load_balance_time_horizon == 24

    sload_device = PSY.to_openapi(sload, refs, CU)
    @test sload_device.active_power_limits.min == 0.03
end

@testset "OpenAPI export converters: Hydro / Renewable / SynchronousCondenser / EnergyReservoirStorage" begin
    bus = _export_bus(; number = 1)
    hydro_cost = HydroGenerationCost(;
        fixed = 1.0,
        variable_operation_cost = CostCurve(;
            value_curve = InputOutputCurve(LinearFunctionData(1.0, 0.0)),
        ),
    )
    turbine = HydroTurbine(;
        name = "turb1", available = true, bus = bus, active_power_setpoint = 0.2,
        reactive_power_setpoint = 0.05,
        rating = 0.5, active_power_limits = (min = 0.0, max = 0.5),
        reactive_power_limits = (min = -0.2, max = 0.2), base_power = 100.0,
        operation_cost = hydro_cost, powerhouse_elevation = 100.0,
        ramp_limits = (up = 0.1, down = 0.1), time_limits = (up = 1.0, down = 1.0),
        outflow_limits = (min = 0.0, max = 500.0), efficiency = 0.9,
        turbine_type = HydroTurbineType.FRANCIS, conversion_factor = 1.0,
        prime_mover_type = PrimeMovers.HY, travel_time = 5.0,
        input_basis = u"CU",
    )
    ror = HydroDispatch(;
        name = "ror1", available = true, bus = bus, active_power_setpoint = 0.15,
        reactive_power_setpoint = 0.03,
        rating = 0.4, prime_mover_type = PrimeMovers.HY,
        active_power_limits = (min = 0.0, max = 0.4),
        reactive_power_limits = (min = -0.15, max = 0.15),
        ramp_limits = (up = 0.1, down = 0.1), time_limits = (up = 1.0, down = 1.0),
        base_power = 100.0, status = OperationalStates.ONLINE, time_at_status = 50.0,
        operation_cost = hydro_cost,
        input_basis = u"CU",
    )
    ren_cost = RenewableGenerationCost(;
        variable_operation_cost = CostCurve(;
            value_curve = InputOutputCurve(LinearFunctionData(0.0, 0.0)),
        ),
    )
    wind = RenewableDispatch(;
        name = "wind1", available = true, bus = bus, active_power_setpoint = 0.25,
        reactive_power_setpoint = 0.05,
        rating = 0.5, prime_mover_type = PrimeMovers.WT,
        reactive_power_limits = (min = -0.2, max = 0.2), power_factor_setpoint = 0.95,
        operation_cost = ren_cost, base_power = 100.0,
        input_basis = u"CU",
    )
    solar = RenewableNonDispatch(;
        name = "solar1", available = true, bus = bus, active_power_setpoint = 0.15,
        reactive_power_setpoint = 0.02,
        rating = 0.3, prime_mover_type = PrimeMovers.PVe, power_factor_setpoint = 0.98,
        base_power = 100.0,
        input_basis = u"CU",
    )
    condenser = SynchronousCondenser(;
        name = "syncon1", available = true, bus = bus, reactive_power_setpoint = 0.05,
        rating = 0.2,
        reactive_power_limits = (min = -0.2, max = 0.2), base_power = 100.0,
        active_power_losses = 0.01,
        input_basis = u"CU",
    )
    storage_cost = StorageCost(; fixed = 0.0, shut_down = 0.0, start_up = 0.0)
    storage = EnergyReservoirStorage(;
        name = "storage1", available = true, bus = bus,
        prime_mover_type = PrimeMovers.BA,
        storage_technology_type = StorageTech.LIB, storage_capacity = 2.0,
        storage_level_limits = (min = 0.0, max = 1.0),
        initial_storage_capacity_level = 0.5,
        rating = 0.5, active_power_setpoint = 0.1,
        input_active_power_limits = (min = 0.0, max = 0.5),
        output_active_power_limits = (min = 0.0, max = 0.5),
        efficiency = (in = 0.9, out = 0.9),
        reactive_power_setpoint = 0.025,
        reactive_power_limits = (min = -0.25, max = 0.25),
        base_power = 200.0, operation_cost = storage_cost, conversion_factor = 1.0,
        storage_target = 0.5, cycle_limits = 10000,
        ramp_limits = (up = 0.5, down = 0.5),
        self_discharge = 0.0, standing_loss = 0.01,
        input_basis = u"CU",
    )

    sys = System(100.0)
    add_component!(sys, bus)
    for c in (turbine, ror, wind, solar, condenser, storage)
        add_component!(sys, c)
    end

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus
    refs[2] = turbine
    refs[3] = ror
    refs[4] = wind
    refs[5] = solar
    refs[6] = condenser
    refs[7] = storage

    turbine_natural = PSY.to_openapi(turbine, refs, NU)
    @test turbine_natural.active_power_setpoint == 20.0
    @test turbine_natural.rating == 50.0
    @test turbine_natural.turbine_type.value == "FRANCIS"
    @test turbine_natural.operation_cost.value.fixed == 1.0

    ror_natural = PSY.to_openapi(ror, refs, NU)
    @test ror_natural.active_power_setpoint == 15.0
    @test ror_natural.rating == 40.0

    wind_natural = PSY.to_openapi(wind, refs, NU)
    @test wind_natural.active_power_setpoint == 25.0
    @test wind_natural.rating == 50.0
    @test wind_natural.prime_mover_type.value == "WT"
    @test wind_natural.power_factor_setpoint == 0.95

    solar_natural = PSY.to_openapi(solar, refs, NU)
    @test solar_natural.active_power_setpoint == 15.0
    @test solar_natural.rating == 30.0

    condenser_natural = PSY.to_openapi(condenser, refs, NU)
    @test condenser_natural.reactive_power_setpoint == 5.0
    @test condenser_natural.rating == 20.0
    @test condenser_natural.active_power_losses == 1.0

    storage_natural = PSY.to_openapi(storage, refs, NU)
    @test storage_natural.storage_capacity == 400.0
    @test storage_natural.rating == 100.0
    @test storage_natural.active_power_setpoint == 20.0
    @test storage_natural.input_active_power_limits.max == 100.0
    @test storage_natural.reactive_power_limits.min == -50.0
    @test storage_natural.ramp_limits.up == 100.0
    @test storage_natural.standing_loss == 2.0
    @test storage_natural.storage_technology_type.value == "LIB"
    @test storage_natural.energy_units.value == "MWH"

    storage_device = PSY.to_openapi(storage, refs, CU)
    @test storage_device.storage_capacity == 2.0
    @test storage_device.rating == 0.5
end

@testset "OpenAPI export converters: HydroReservoir" begin
    bus = _export_bus(; number = 1)
    hydro_cost = HydroGenerationCost(;
        fixed = 1.0,
        variable_operation_cost = CostCurve(;
            value_curve = InputOutputCurve(LinearFunctionData(1.0, 0.0)),
        ),
    )
    turbine = HydroTurbine(;
        name = "turb1", available = true, bus = bus, active_power_setpoint = 0.2,
        reactive_power_setpoint = 0.05,
        rating = 0.5, active_power_limits = (min = 0.0, max = 0.5),
        reactive_power_limits = (min = -0.2, max = 0.2), base_power = 100.0,
        operation_cost = hydro_cost,
        input_basis = u"CU",
    )
    reservoir = HydroReservoir(;
        name = "reservoir1", available = true,
        storage_level_limits = (min = 0.0, max = 1000.0),
        initial_level = 0.5, spillage_limits = (min = 0.0, max = 100.0), inflow = 10.0,
        outflow = 8.0, level_targets = 0.6, intake_elevation = 50.0,
        head_to_volume_factor = LinearFunctionData(0.001, 0.0),
        upstream_turbines = PSY.HydroUnit[turbine],
        downstream_turbines = PSY.HydroUnit[],
        upstream_reservoirs = Device[],
        operation_cost = HydroReservoirCost(;
            level_shortage_cost = 1.0, level_surplus_cost = 2.0, spillage_cost = 3.0,
        ),
        evaporative_loss = 0.0, level_data_type = ReservoirDataType.USABLE_VOLUME,
    )
    reservoir_no_assoc = HydroReservoir(;
        name = "reservoir2", available = true,
        storage_level_limits = (min = 0.0, max = 1000.0),
        initial_level = 0.5, spillage_limits = nothing, inflow = 10.0, outflow = 8.0,
        level_targets = nothing, intake_elevation = 50.0,
        head_to_volume_factor = LinearFunctionData(0.001, 0.0),
        operation_cost = HydroReservoirCost(nothing),
    )

    sys = System(100.0)
    add_component!(sys, bus)
    add_component!(sys, turbine)
    add_component!(sys, reservoir)
    add_component!(sys, reservoir_no_assoc)

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus
    refs[2] = turbine
    refs[3] = reservoir
    refs[4] = reservoir_no_assoc

    for val in (CU, NU)
        po = PSY.to_openapi(reservoir, refs, val)
        @test po.initial_level == 500.0
        @test po.level_targets == 600.0
        @test po.inflow == 10.0
        @test po.upstream_turbines == [2]
        @test po.level_data_type.value == "USABLE_VOLUME"
        @test po.operation_cost.value.level_shortage_cost == 1.0

        po_empty = PSY.to_openapi(reservoir_no_assoc, refs, val)
        @test po_empty.upstream_turbines isa PSY.IC.Absent
        @test po_empty.upstream_reservoirs isa PSY.IC.Absent
        @test po_empty.level_targets isa PSY.IC.Absent
        @test po_empty.spillage_limits isa PSY.IC.Absent
    end
end

@testset "OpenAPI export converters: reserves" begin
    up_reserve = OnlineReserve{ReserveUp}(;
        name = "spin_up", available = true, time_frame = 10.0, requirement = 100.0,
        variable = PSY.ZERO_OFFER_CURVE, sustained_time = 60.0,
        max_output_fraction = 1.0,
        max_participation_factor = 1.0, deployed_fraction = 1.0,
    )
    down_reserve = OnlineReserve{ReserveDown}(;
        name = "spin_down", available = true, time_frame = 10.0, requirement = 50.0,
        sustained_time = 60.0, max_output_fraction = 1.0,
        max_participation_factor = 1.0,
        deployed_fraction = 1.0,
    )
    offline_reserve = OfflineReserve(;
        name = "nonspin", available = true, time_frame = 10.0, requirement = 50.0,
        sustained_time = 60.0, max_output_fraction = 1.0,
        max_participation_factor = 1.0,
        deployed_fraction = 1.0,
    )
    group =
        GroupReserve{ReserveUp}(; name = "group_up", available = true, requirement = 150.0)

    ordc_reserve = OnlineReserve{ReserveUp}(;
        name = "spin_ordc", available = true, time_frame = 10.0, requirement = 100.0,
        variable = CostCurve(;
            value_curve = IncrementalCurve(;
                function_data = PiecewiseStepData([0.0, 100.0], [10.0]),
                initial_input = 0.0,
            ),
        ),
        sustained_time = 60.0, max_output_fraction = 1.0,
        max_participation_factor = 1.0,
        deployed_fraction = 1.0,
    )

    sys = System(100.0)
    for r in (up_reserve, down_reserve, offline_reserve, group, ordc_reserve)
        add_component!(sys, r)
    end

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = up_reserve
    refs[2] = down_reserve
    refs[3] = offline_reserve
    refs[4] = group
    refs[5] = ordc_reserve

    up_natural = PSY.to_openapi(up_reserve, refs, NU)
    @test up_natural.requirement == 100.0
    @test up_natural.reserve_direction.value == "UP"
    @test up_natural.variable isa PSY.IC.Absent

    up_device = PSY.to_openapi(up_reserve, refs, CU)
    @test up_device.requirement == 100.0

    down_natural = PSY.to_openapi(down_reserve, refs, NU)
    @test down_natural.reserve_direction.value == "DOWN"

    offline_natural = PSY.to_openapi(offline_reserve, refs, NU)
    @test offline_natural.requirement == 50.0

    group_natural = PSY.to_openapi(group, refs, NU)
    @test group_natural.requirement == 150.0
    @test group_natural.reserve_direction.value == "UP"

    ordc_natural = PSY.to_openapi(ordc_reserve, refs, NU)
    @test !(ordc_natural.variable isa PSY.IC.Absent)
end

@testset "OpenAPI export: GroupReserve contributing services round-trip" begin
    contributing = OnlineReserve{ReserveUp}(;
        name = "spin_up_member", available = true, time_frame = 10.0,
        requirement = 1.0, variable = PSY.ZERO_OFFER_CURVE, sustained_time = 60.0,
        max_output_fraction = 1.0, max_participation_factor = 1.0,
        deployed_fraction = 1.0,
    )
    group = GroupReserve{ReserveUp}(;
        name = "group_up_member", available = true, requirement = 1.5,
    )
    sys = System(100.0)
    add_component!(sys, contributing)
    add_component!(sys, group)
    push!(get_contributing_services(group), contributing)

    # to_openapi's output is from_openapi's input directly: both sides speak SystemDocument,
    # so the round-trip needs no re-serialization through JSON.
    out = PSY.to_openapi(sys; units = CU)
    sys2 = PSY.from_openapi(System, out)
    group2 = only(get_components(GroupReserve, sys2))
    @test get_name.(get_contributing_services(group2)) == ["spin_up_member"]
end

@testset "OpenAPI export: TradingHub membership round-trip" begin
    sys, b1, b2, hub = _market_hub_fixture()

    out = PSY.to_openapi(sys; units = CU)
    sys2 = PSY.from_openapi(System, out)
    hub2 = only(get_components(TradingHub, sys2))
    @test get_name.(get_associated_buses(hub2)) == ["b1", "b2"]
end

@testset "OpenAPI import: duplicate trading hub bus association errors loudly" begin
    sys, b1, b2, hub = _market_hub_fixture()
    out = PSY.to_openapi(sys; units = CU)
    duplicate_row = deepcopy(first(out.trading_hub_associations))
    push!(out.trading_hub_associations, duplicate_row)
    @test_throws ArgumentError PSY.from_openapi(System, out)
end

@testset "OpenAPI document round trip: VirtualParticipant settlement point, hub association, hub bid" begin
    sys, b1, b2, hub = _market_hub_fixture()

    vp_hub = VirtualParticipant(; name = "vp_hub", available = true,
        max_supply = 100.0, max_demand = 50.0, operation_cost = MarketBidCost(nothing))
    add_component!(sys, vp_hub)
    add_trading_hub!(sys, vp_hub, hub)

    dates = collect(DateTime("2026-01-01T00:00:00"):Hour(1):DateTime("2026-01-01T01:00:00"))
    data = PiecewiseStepData.(
        [[0.0, 50.0, 100.0], [0.0, 50.0, 100.0]],
        [[25.0, 30.0], [26.0, 31.0]],
    )
    ta = TimeSeries.TimeArray(dates, data)
    hub_ts = SingleTimeSeries(; name = get_name(hub), data = ta)
    set_hub_bid!(sys, vp_hub, hub, hub_ts, IS.NaturalUnit())

    vp_nodal = VirtualParticipant(; name = "vp_nodal", available = true,
        settlement_point = b2, max_supply = 10.0, max_demand = 10.0,
        operation_cost = MarketBidCost(nothing))
    add_component!(sys, vp_nodal)

    mktempdir() do dir
        to_file(sys, dir; force = true)
        sys2 = from_file(dir)

        hub2 = only(get_components(TradingHub, sys2))
        vp_hub2 = get_component(VirtualParticipant, sys2, "vp_hub")
        @test get_name.(get_trading_hubs(vp_hub2)) == ["western_hub"]
        @test has_trading_hub(vp_hub2, hub2)
        hub_ts2 = get_time_series(SingleTimeSeries, vp_hub2, get_name(hub2))
        @test hub_ts2 isa SingleTimeSeries
        @test TimeSeries.values(get_data(hub_ts2)) == TimeSeries.values(ta)

        vp_nodal2 = get_component(VirtualParticipant, sys2, "vp_nodal")
        @test get_name(get_settlement_point(vp_nodal2)) == "b2"
        @test isempty(get_trading_hubs(vp_nodal2))
    end
end

@testset "OpenAPI document round trip: PointToPointBid bus-to-hub terminals, FIXED curve style" begin
    sys, b1, b2, hub = _market_hub_fixture()

    ptp = PointToPointBid(; name = "utc1", available = true, from = b1, to = hub,
        max_active_power = 50.0,
        spread_bid = MarketBidCost(;
            curve_style = CurveStyles.FIXED,
            curve_multistep = CurveMultiStep.MULTI_STEP,
        ),
        price_limits = (min = -50.0, max = 50.0), linked_crr = "crr1")
    add_component!(sys, ptp)

    mktempdir() do dir
        to_file(sys, dir; force = true)
        sys2 = from_file(dir)

        ptp2 = get_component(PointToPointBid, sys2, "utc1")
        @test get_name(get_from(ptp2)) == "b1"
        @test get_name(get_to(ptp2)) == "western_hub"
        @test get_max_active_power(ptp2) == 50.0
        @test get_price_limits(ptp2) == (min = -50.0, max = 50.0)
        @test get_curve_style(get_spread_bid(ptp2)) == CurveStyles.FIXED
        @test get_curve_multistep(get_spread_bid(ptp2)) == CurveMultiStep.MULTI_STEP
        @test get_linked_crr(ptp2) == "crr1"
    end
end

@testset "OpenAPI export: supplemental attribute converters" begin
    # The exporters read their own id back from `refs` via `component_id`, exactly like
    # the generated component exporters, so each attribute registers first.
    refs = PSY.OpenAPIRefs(100.0)
    emissions = EmissionsData(;
        name = "gen1_CO2", pollutant = PollutantType.CO2,
        emission_rate = IncrementalCurve(;
            function_data = LinearFunctionData(0.0, 1.5), initial_input = 0.0,
        ),
        basis = EmissionBasis.FUEL_INPUT, start_up_adder = 0.0, mass_unit = MassUnit.LB,
        energy_unit = EnergyUnit.MMBTU, gwp = 1.0, available = true,
    )
    refs[1] = emissions
    po = PSY.to_openapi(emissions, refs)
    @test po.id == 1
    @test po.pollutant.value == "CO2"
    @test po.basis.value == "FUEL_INPUT"
    @test po.mass_unit.value == "LB"
    @test po.energy_unit.value == "MMBTU"

    geo = GeographicInfo(;
        geo_json = Dict{String, Any}("type" => "Point", "coordinates" => [1.0, 2.0]),
    )
    refs[2] = geo
    geo_po = PSY.to_openapi(geo, refs)
    @test geo_po.geo_json.additional_properties["type"] == "Point"

    cc_block = CombinedCycleBlock(;
        name = "cc1",
        configuration = CombinedCycleConfiguration.SingleShaftCombustionSteam,
        heat_recovery_to_steam_factor = 0.5,
    )
    refs[3] = cc_block
    cc_po = PSY.to_openapi(cc_block, refs)
    @test cc_po.configuration.value == "SingleShaftCombustionSteam"
    @test cc_po.heat_recovery_to_steam_factor == 0.5

    plant = ThermalPowerPlant(; name = "plant1")
    refs[4] = plant
    plant_po = PSY.to_openapi(plant, refs)
    @test plant_po.name == "plant1"

    # Substation has no descriptor entry, so both directions are hand-written in
    # src/substation.jl.
    substation = Substation(; name = "SUB1", number = 7, grounding_resistance = 0.25)
    refs[5] = substation
    substation_po = PSY.to_openapi(substation, refs)
    @test substation_po.id == 5
    @test substation_po.name == "SUB1"
    @test substation_po.number == 7
    @test substation_po.grounding_resistance == 0.25
    reimported = PSY.from_openapi(substation_po, refs)
    @test get_name(reimported) == get_name(substation)
    @test get_number(reimported) == get_number(substation)
    @test get_grounding_resistance(reimported) == get_grounding_resistance(substation)
end

# ── Round-trip assertions ─────────────────────────────────────────────────────────

# Shared fixture from common.jl; SLACK exercises the bustype round trip asserted below,
# and the round-trip testset predates the FixedAdmittance row.

@testset "OpenAPI export: round-trip" begin
    doc = make_openapi_test_doc(; bus1_bustype = "SLACK", include_fixed_admittance = false)

    @testset "COMPONENT_BASE -> PSY -> COMPONENT_BASE is exact" begin
        device_doc = deepcopy(doc)
        set_all_power_units!(device_doc, "COMPONENT_BASE")
        sys = PSY.from_openapi(System, to_test_document(device_doc))
        out = PSY.to_openapi(sys; units = CU)
        gen_out = only(PSY.PC.get_components(out, "ThermalStandard"))
        @test gen_out.power_units.value == "COMPONENT_BASE"
        @test gen_out.active_power_setpoint == 50.0
        @test gen_out.rating == 100.0
        gen_in = only(device_doc["components"]["ThermalStandard"])
        @test gen_out.active_power_setpoint === gen_in["active_power_setpoint"]
        @test gen_out.rating === gen_in["rating"]
    end

    @testset "NATURAL_UNITS -> PSY -> NATURAL_UNITS is approximate only" begin
        sys = PSY.from_openapi(System, to_test_document(doc))
        out = PSY.to_openapi(sys; units = NU)
        gen_out = only(PSY.PC.get_components(out, "ThermalStandard"))
        @test gen_out.power_units.value == "NATURAL_UNITS"
        gen_in = only(doc["components"]["ThermalStandard"])
        @test gen_out.active_power_setpoint ≈ gen_in["active_power_setpoint"] rtol = 1e-15
        @test gen_out.rating ≈ gen_in["rating"] rtol = 1e-15
        load_out = only(PSY.PC.get_components(out, "PowerLoad"))
        load_in = only(doc["components"]["PowerLoad"])
        @test load_out.active_power ≈ load_in["active_power"] rtol = 1e-15
    end

    @testset "bustype SLACK round-trips as SLACK" begin
        sys = PSY.from_openapi(System, to_test_document(doc))
        out = PSY.to_openapi(sys; units = NU)
        bus1_out = first(b for b in PSY.PC.get_components(out, "ACBus") if b.number == 1)
        @test bus1_out.bustype.value == "SLACK"
    end

    @testset "to_openapi with an unmapped power_units errors" begin
        sys = System(100.0)
        add_component!(sys, ACBus(nothing))
        @test_throws ErrorException PSY.to_openapi(sys; units = SU)
    end

    @testset "Line.base_power on export == get_base_power(sys) exactly" begin
        sys = System(100.0)
        bus1 = _export_bus(; number = 1)
        bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
        add_component!(sys, bus1)
        add_component!(sys, bus2)
        arc = Arc(; from = bus1, to = bus2)
        add_component!(sys, arc)
        line = Line(;
            name = "line1", available = true,
            arc = arc, r = 0.01, x = 0.1,
            b = (from = 0.0, to = 0.0), rating = 1.0,
            angle_limits = (min = -1.57, max = 1.57),
            input_basis = u"CU",
        )
        add_component!(sys, line)
        out = PSY.to_openapi(sys; units = NU)
        line_out = only(PSY.PC.get_components(out, "Line"))
        @test line_out.base_power == PSY.get_base_power(sys)
    end
end

@testset "OpenAPI export: fresh System (never round-tripped) is exportable" begin
    bus = _export_bus(; number = 1)
    sys = System(100.0)
    add_component!(sys, bus)
    load = PowerLoad(;
        name = "load1", available = true, bus = bus, active_power = 0.3,
        reactive_power = 0.05,
        base_power = 100.0, max_active_power = 0.5, max_reactive_power = 0.1,
        input_basis = u"CU",
    )
    add_component!(sys, load)

    out_device = PSY.to_openapi(sys; units = CU)
    load_out = only(PSY.PC.get_components(out_device, "PowerLoad"))
    @test load_out.power_units.value == "COMPONENT_BASE"
    @test load_out.active_power == 0.3

    out_natural = PSY.to_openapi(sys; units = NU)
    load_out_nat = only(PSY.PC.get_components(out_natural, "PowerLoad"))
    @test load_out_nat.power_units.value == "NATURAL_UNITS"
    @test load_out_nat.active_power == 30.0
end

@testset "OpenAPI export: multi-type synthetic round trip (component + reserve + time series + attribute)" begin
    mktempdir() do dir
        area_po = PSY.PO.Area(;
            id = 1, name = "area1", peak_active_power = 100.0,
            peak_reactive_power = 20.0,
            load_response = 0.0, base_power = 100.0,
            power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
        )
        lz_po = PSY.PO.LoadZone(;
            id = 2, name = "lz1", peak_active_power = 100.0, peak_reactive_power = 20.0,
            base_power = 100.0, power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
        )
        bus1_po = PSY.PO.ACBus(;
            id = 3, number = 1, name = "bus1", available = true,
            bustype = PSY.PC.ACBusType("REF"),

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
        line_po = PSY.PO.Line(;
            id = 6, name = "line1", available = true,
            arc = 5, r = 0.01, x = 0.1, base_power = 100.0,
            power_units = PSY.IC.UnitSystem("NATURAL_UNITS"),
            b = PSY.IC.FromTo(; from = 0.0, to = 0.0), rating = 175.0,
            angle_limits = PSY.IC.MinMax(; min = -1.57, max = 1.57),
            g = PSY.IC.FromTo(; from = 0.0, to = 0.0),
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
        emissions_po = PSY.PO.EmissionsData(;
            id = 9, name = "load1_CO2", pollutant = PSY.PC.PollutantType("CO2"),
            emission_rate = PSY.PC.ValueCurve(
                PSY.PC.IncrementalCurve(;
                    function_data = PSY.PC.IncrementalCurveFunctionData(
                        PSY.IC.LinearFunctionData(;
                            proportional_term = 0.0, constant_term = 1.5,
                        ),
                    ),
                    initial_input = 0.0,
                ),
            ),
            basis = PSY.PC.EmissionBasis("FUEL_INPUT"), start_up_adder = 0.0,
            mass_unit = PSY.PC.MassUnit("LB"),
            energy_unit = PSY.PC.EnergyUnit("MMBTU"), gwp = 1.0, available = true,
        )
        doc = Dict{String, Any}(
            "schema_version" => PSY.IC.READER_VERSION,
            "components" => Dict{String, Any}(
                "Area" => [openapi_raw(area_po)],
                "LoadZone" => [openapi_raw(lz_po)],
                "ACBus" => [openapi_raw(bus1_po), openapi_raw(bus2_po)],
                "Arc" => [openapi_raw(arc_po)],
                "Line" => [openapi_raw(line_po)],
                "PowerLoad" => [openapi_raw(load_po)],
                "OnlineReserve" => [openapi_raw(reserve_po)],
            ),
            "supplemental_attributes" => [openapi_raw(emissions_po)],
            "supplemental_attribute_associations" => [
                Dict{String, Any}(
                    "attribute_id" => 9, "component_id" => 7,
                    "component_type" => "PowerLoad",
                    "attribute_type" => "EmissionsData",
                ),
            ],
            "plant_associations" => [],
            "combined_cycle_associations" => [],
            # Service membership: service_id names the service component (spin_up), entity_id
            # the contributing device (load1).
            "service_associations" => [
                Dict{String, Any}("service_id" => 8, "entity_id" => 7),
            ],
            "trading_hub_associations" => [],
            "time_series_associations" => [],
            "ext" => Dict{String, Any}(),
            "time_series_storage_file" => nothing,
        )

        sys = PSY.from_openapi(System, to_test_document(doc))
        load = get_component(PowerLoad, sys, "load1")
        ta = TimeSeries.TimeArray(
            [Dates.DateTime(2024, 1, 1, h) for h in 0:2], [0.5, 0.6, 0.7],
        )
        series = SingleTimeSeries(; name = "max_active_power", data = ta)
        add_time_series!(sys, load, series)

        ts_out_path = joinpath(dir, "export_time_series_storage.h5")
        out = PSY.to_openapi(
            sys;
            units = NU,
            time_series_storage_path = ts_out_path,
        )

        @test only(PSY.PC.get_components(out, "Line")).power_units.value == "NATURAL_UNITS"
        @test length(PSY.PC.get_components(out, "ACBus")) == 2
        @test length(only(PSY.PC.get_components(out, "Line")) |> x -> [x]) == 1
        @test length(PSY.PC.get_components(out, "OnlineReserve")) == 1
        @test length(out.supplemental_attributes) == 1
        @test length(out.supplemental_attribute_associations) == 1
        assoc = only(out.supplemental_attribute_associations)
        @test assoc.attribute_type == "EmissionsData"
        @test length(out.service_associations) == 1
        service_assoc = only(out.service_associations)
        # A component's document id is its IS component id, so the membership row points at
        # the load by that id directly — no export-refs rebuild needed to resolve it.
        @test service_assoc.entity_id == IS.get_id(load)
        # The sidecar holds the values; the document lists one row per series so a consumer
        # can see what the bundle contains without opening the store.
        @test isfile(ts_out_path)
        # `.value` unwraps the oneOf: the discriminator selects one of the six concrete row
        # types, and the type itself carries the columns.
        ts_row = only(out.time_series_associations).value
        @test ts_row isa PSY.PTS.SingleTimeSeries
        @test ts_row.name == "max_active_power"
        @test ts_row.time_series_type == "SingleTimeSeries"
        @test ts_row.owner_category.value == "Component"
        @test ts_row.owner_type == "PowerLoad"
        @test ts_row.owner_id == IS.get_id(load)
        @test ts_row.resolution == "PT1H"
        @test ts_row.length == 3
        @test ts_row.element_type == "f64"
        # `uri`/`data_hash` are the store's own content hash, never a caller-supplied
        # locator.
        @test occursin(r"^[0-9a-f]{64}$", ts_row.uri)
        @test ts_row.data_hash == ts_row.uri
    end
end

@testset "OpenAPI export/import: forecast time series round trip" begin
    mktempdir() do dir
        bus = _export_bus(; number = 1)
        sys = System(100.0)
        add_component!(sys, bus)
        load = PowerLoad(;
            name = "load1", available = true, bus = bus, active_power = 0.3,
            reactive_power = 0.05,
            base_power = 100.0, max_active_power = 0.5, max_reactive_power = 0.1,
            input_basis = u"CU",
        )
        add_component!(sys, load)

        resolution = Dates.Hour(1)
        initial_timestamp = Dates.DateTime(2024, 1, 1, 0)
        sts = SingleTimeSeries(;
            name = "load_hist",
            data = TimeSeries.TimeArray(
                [initial_timestamp + resolution * (i - 1) for i in 1:4],
                [0.11, 0.12, 0.13, 0.14],
            ),
        )
        add_time_series!(sys, load, sts)
        transform_single_time_series!(sys, Dates.Hour(2), Dates.Hour(1))

        det_data = SortedDict(
            initial_timestamp + Dates.Hour(i - 1) => [0.1 * i, 0.2 * i] for i in 1:3
        )
        deterministic = Deterministic(;
            name = "max_active_power", data = det_data, resolution = resolution,
            interval = Dates.Hour(1),
        )
        add_time_series!(sys, load, deterministic)

        counts_before = get_time_series_counts(sys)
        @test counts_before.forecast_count == 2

        ts_out_path = joinpath(dir, "forecast_time_series_storage.h5")
        doc = PSY.to_openapi(
            sys; units = CU, time_series_storage_path = ts_out_path,
        )
        @test isfile(ts_out_path)
        # 3 rows: the "load_hist" SingleTimeSeries, the DeterministicSingleTimeSeries its
        # transform produced, and the real Deterministic. The forecast shape columns are
        # carried on the rows, not just in the sidecar's catalog.
        @test length(doc.time_series_associations) == 3
        rows = [a.value for a in doc.time_series_associations]
        det_row = only(filter(r -> r isa PSY.PTS.Deterministic, rows))
        # Durations carry the store's unit-style ISO-8601 spelling (`PT2H`), not the
        # seconds-only style (`PT7200S`).
        @test det_row.horizon == "PT2H"
        @test det_row.interval == "PT1H"
        @test det_row.count == 3
        # A forecast's shape is horizon/interval/count; `length` is not a column its type
        # declares, so it is absent rather than null.
        @test !hasfield(typeof(det_row), :length)
        dsts_row = only(filter(r -> r isa PSY.PTS.DeterministicSingleTimeSeries, rows))
        @test dsts_row.horizon == "PT2H"
        @test dsts_row.count == 3
        # The transform's derived forecast is its own stored type, so it does not collide
        # with the real Deterministic under the discriminator.
        @test dsts_row.time_series_type == "DeterministicSingleTimeSeries"

        sys2 = PSY.from_openapi(System, doc; time_series_storage_path = ts_out_path)
        load2 = get_component(PowerLoad, sys2, "load1")
        counts_after = get_time_series_counts(sys2)
        @test counts_after.forecast_count == 2

        det2 = get_time_series(Deterministic, load2, "max_active_power")
        @test get_horizon(det2) == Dates.Hour(2)
        @test IS.get_interval(det2) == Dates.Hour(1)
        @test IS.get_count(det2) == 3
        @test collect(values(get_data(det2))) == collect(values(det_data))

        dsts2 = get_time_series(DeterministicSingleTimeSeries, load2, "load_hist")
        @test get_horizon(dsts2) == Dates.Hour(2)
        @test IS.get_count(dsts2) == 3
        # `DeterministicSingleTimeSeries` is a query-only marker on the rust-backed store —
        # reads materialize a `Deterministic`, and there is no `get_single_time_series` to
        # unwrap. The array it is derived from is its own `SingleTimeSeries`.
        sts2 = get_time_series(SingleTimeSeries, load2, "load_hist")
        @test TimeSeries.values(get_data(sts2)) == [0.11, 0.12, 0.13, 0.14]
    end
end

@testset "OpenAPI export converters: TwoTerminalVSCLine" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    vsc = _export_vsc(arc)
    sys = System(100.0)
    for component in (bus1, bus2, arc, vsc)
        add_component!(sys, component)
    end

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc
    refs[4] = vsc

    natural_po = PSY.to_openapi(vsc, refs, NU)
    @test natural_po.rating == 200.0
    @test natural_po.rating_from == 200.0
    @test natural_po.reactive_power_limits_to.max == 100.0
    # DC_POWER setpoint scales with the other power fields; the voltage setpoints are stored
    # per unit of the rated voltage and written in kV.
    @test natural_po.dc_power_setpoint_from == 40.0
    @test natural_po.dc_voltage_setpoint_from isa PSY.IC.Absent
    @test natural_po.dc_voltage_setpoint_to ≈ 204.0
    @test natural_po.dc_power_setpoint_to isa PSY.IC.Absent
    @test natural_po.power_factor_setpoint_from == 0.95
    @test natural_po.remote_regulated_bus_from isa PSY.IC.Absent
    @test natural_po.remote_regulated_bus_to == 1
    @test natural_po.g == 0.5
    @test natural_po.voltage_limits_from.max == 1.1
    @test natural_po.dc_control_to.value == "DC_VOLTAGE"
    @test natural_po.ac_control_from.value == "AC_POWER_FACTOR"
    @test natural_po.converter_loss_to.power_units.value == "NATURAL_UNITS"
    @test natural_po.converter_loss_to.value_curve.value.function_data.value.quadratic_term ==
          0.01

    device_po = PSY.to_openapi(vsc, refs, CU)
    @test device_po.rating_from == 2.0
    @test device_po.dc_power_setpoint_from == 0.4
    @test device_po.dc_voltage_setpoint_to ≈ 204.0
    @test device_po.g == 0.5
end

@testset "OpenAPI export converters: TwoTerminalVSCLine AC_VOLTAGE mode" begin
    bus1 = _export_bus(; number = 1, voltage_setpoint = 1.02)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    vsc = _export_vsc(
        arc; ac_control_from = VSCACControlModes.AC_VOLTAGE,
        rated_ac_voltage_from = 230.0,
    )
    sys = System(100.0)
    for component in (bus1, bus2, arc, vsc)
        add_component!(sys, component)
    end

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc
    refs[4] = vsc

    # The regulated voltage is the `voltage_setpoint` of the regulated bus; the converter
    # writes no setpoint, and `rated_ac_voltage_from` is independent of the unit system.
    natural_po = PSY.to_openapi(vsc, refs, NU)
    @test natural_po.power_factor_setpoint_from isa PSY.IC.Absent
    @test natural_po.rated_ac_voltage_from == 230.0
    component_po = PSY.to_openapi(vsc, refs, CU)
    @test component_po.rated_ac_voltage_from == 230.0
end

@testset "OpenAPI export: TwoTerminalVSCLine survives a document round trip" begin
    for units in (NU, CU)
        bus1 = _export_bus(; number = 1)
        bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
        arc = Arc(; from = bus1, to = bus2)
        vsc = _export_vsc(arc)
        sys = System(100.0)
        for component in (bus1, bus2, arc, vsc)
            add_component!(sys, component)
        end

        dir = mktempdir()
        PSY.to_file(sys, dir; units = units, force = true)
        restored = get_component(TwoTerminalVSCLine, PSY.from_file(dir), "vsc1")
        for field in fieldnames(TwoTerminalVSCLine)
            field in (:internal, :arc, :services) && continue
            field in (:remote_regulated_bus_from, :remote_regulated_bus_to) && continue
            @test getfield(restored, field) == getfield(vsc, field)
        end
        @test isnothing(get_remote_regulated_bus_from(restored))
        @test get_name(get_remote_regulated_bus_to(restored)) == get_name(bus1)
    end
end

@testset "OpenAPI export: TwoTerminalVSCLine AC voltage bases survive a document round trip" begin
    # `ac_control_*` on `AC_VOLTAGE` with a non-zero `rated_ac_voltage_from`/`_to`: the wire
    # row must carry both bases (not just convert the setpoints through them) for a
    # PSY→doc→PSY round trip to reproduce the same PSY values back.
    for units in (NU, CU)
        bus1 = _export_bus(; number = 1, voltage_setpoint = 1.02)
        bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
        arc = Arc(; from = bus1, to = bus2)
        vsc = _export_vsc(
            arc;
            ac_control_from = VSCACControlModes.AC_VOLTAGE,
            ac_control_to = VSCACControlModes.AC_VOLTAGE,
            rated_ac_voltage_from = 230.0,
            rated_ac_voltage_to = 225.0,
        )
        sys = System(100.0)
        for component in (bus1, bus2, arc, vsc)
            add_component!(sys, component)
        end

        dir = mktempdir()
        PSY.to_file(sys, dir; units = units, force = true)
        restored = get_component(TwoTerminalVSCLine, PSY.from_file(dir), "vsc1")
        for field in fieldnames(TwoTerminalVSCLine)
            field in (:internal, :arc, :services) && continue
            field in (:remote_regulated_bus_from, :remote_regulated_bus_to) && continue
            @test getfield(restored, field) == getfield(vsc, field)
        end
        @test isnothing(get_remote_regulated_bus_from(restored))
        @test get_name(get_remote_regulated_bus_to(restored)) == get_name(bus1)
    end
end

@testset "OpenAPI export: TwoTerminalVSCLine DC voltage setpoint needs its rated voltage" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc

    # A present DC setpoint with `rated_dc_voltage == 0.0` has no base: export errors.
    dc_voltage = _export_vsc(arc; rated_dc_voltage = 0.0)
    sys = System(100.0)
    for component in (bus1, bus2, arc, dc_voltage)
        add_component!(sys, component)
    end
    refs[4] = dc_voltage
    @test_throws ErrorException PSY.to_openapi(dc_voltage, refs, NU)
end

@testset "OpenAPI export: TwoTerminalVSCLine with no setpoint tolerates a missing DC voltage base" begin
    bus1 = _export_bus(; number = 1)
    bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
    arc = Arc(; from = bus1, to = bus2)
    vsc =
        _export_vsc(arc; rated_dc_voltage = 0.0, dc_control_to = VSCDCControlModes.DC_POWER)
    sys = System(100.0)
    for component in (bus1, bus2, arc, vsc)
        add_component!(sys, component)
    end

    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = bus1
    refs[2] = bus2
    refs[3] = arc
    refs[4] = vsc
    po = PSY.to_openapi(vsc, refs, NU)
    @test po.g == 0.5
    @test po.rated_dc_voltage == 0.0

    # `g` is natural, so the missing base does not block the round trip either.
    dir = mktempdir()
    PSY.to_file(sys, dir; units = NU, force = true)
    restored = get_component(TwoTerminalVSCLine, PSY.from_file(dir), "vsc1")
    @test get_g(restored) == 0.5
end

_export_thermal_gen(bus; name = "gen1") = ThermalStandard(;
    name = name, available = true, status = OperationalStates.ONLINE, bus = bus,
    active_power_setpoint = 0.4, reactive_power_setpoint = 0.01, rating = 0.5,
    prime_mover_type = PrimeMovers.ST, fuel = ThermalFuels.COAL,
    active_power_limits = (min = 0.0, max = 0.4),
    reactive_power_limits = (min = -0.3, max = 0.3),
    time_limits = nothing, ramp_limits = nothing,
    operation_cost = ThermalGenerationCost(CostCurve(LinearCurve(1400.0)), 0.0, 4.0, 2.0),
    base_power = 100.0,
    input_basis = u"CU",
)

@testset "OpenAPI export: remote_regulated_bus and ACBus.voltage_setpoint round trip" begin
    for units in (NU, CU)
        bus1 = _export_bus(; number = 1)
        bus2 = _export_bus(; number = 2, bustype = ACBusTypes.PQ)
        set_voltage_setpoint!(bus2, 1.02)
        gen = _export_thermal_gen(bus1)
        set_remote_regulated_bus!(gen, bus2)
        local_gen = _export_thermal_gen(bus1; name = "gen2")
        sys = System(100.0)
        for component in (bus1, bus2, gen, local_gen)
            add_component!(sys, component)
        end

        dir = mktempdir()
        PSY.to_file(sys, dir; units = units, force = true)
        sys2 = PSY.from_file(dir)
        @test isnothing(get_voltage_setpoint(get_component(ACBus, sys2, "bus1")))
        @test get_voltage_setpoint(get_component(ACBus, sys2, "bus2")) == 1.02
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        @test get_remote_regulated_bus(gen2) === get_component(ACBus, sys2, "bus2")
        @test isnothing(
            get_remote_regulated_bus(get_component(ThermalStandard, sys2, "gen2")),
        )
    end
end

@testset "OpenAPI export: time series owned by a supplemental attribute round-trips" begin
    # An attribute's document id is its own IS id, exactly like a component's, so the
    # sidecar catalog's owner id resolves back on import.
    mktempdir() do dir
        bus = _export_bus(; number = 1)
        gen = _export_thermal_gen(bus)
        sys = System(100.0)
        add_component!(sys, bus)
        add_component!(sys, gen)

        outage = GeometricDistributionForcedOutage(;
            mean_time_to_recovery = 1.0, outage_transition_probability = 0.5,
            identifier = "gen1_forced",
        )
        add_supplemental_attribute!(sys, gen, outage)

        ta = TimeSeries.TimeArray(
            [Dates.DateTime(2024, 1, 1, h) for h in 0:2], [0.1, 0.2, 0.3],
        )
        add_time_series!(sys, outage, SingleTimeSeries(; name = "outage_series", data = ta))

        ts_out_path = joinpath(dir, "attr_owned_series.h5")
        doc = PSY.to_openapi(
            sys; units = CU, time_series_storage_path = ts_out_path,
        )
        @test isfile(ts_out_path)
        ts_row = only(doc.time_series_associations).value
        @test ts_row.owner_category.value == "SupplementalAttribute"
        @test ts_row.owner_id == IS.get_id(outage)
        @test ts_row.name == "outage_series"

        sys2 = PSY.from_openapi(System, doc; time_series_storage_path = ts_out_path)
        gen2 = get_component(ThermalStandard, sys2, "gen1")
        outage2 = only(get_supplemental_attributes(GeometricDistributionForcedOutage, gen2))
        # The attribute's id is stable across the round trip, exactly like a component's.
        @test IS.get_id(outage2) == IS.get_id(outage)
        @test get_identifier(outage2) == "gen1_forced"
        ts2 = get_time_series(SingleTimeSeries, outage2, "outage_series")
        @test TimeSeries.values(PSY.get_data(ts2)) == [0.1, 0.2, 0.3]
    end
end

@testset "OpenAPI export: time series on a dynamics owner is described" begin
    mktempdir() do dir
        bus = _export_bus(; number = 1)
        static_gen = _export_thermal_gen(bus)
        dyn_gen = DynamicGenerator(;
            name = get_name(static_gen),
            frequency_ref = 60.0,
            synchronous_machine_dynamics = BaseMachine(;
                R = 0.0,
                Xd_p = 0.2995,
                eq_p = 1.05,
            ),
            shaft = SingleMass(; H = 5.148, D = 2.0),
            excitation_system_dynamics = AVRFixed(; Vf = 1.05, V_ref = 1.0),
            turbine_governor_dynamics = TGFixed(; efficiency = 1.0),
            power_system_stabilizer_dynamics = PSSFixed(; V_pss = 0.0),
        )

        sys = System(100.0)
        add_component!(sys, bus)
        add_component!(sys, static_gen)
        add_component!(sys, dyn_gen, static_gen)

        ta = TimeSeries.TimeArray(
            [Dates.DateTime(2024, 1, 1, h) for h in 0:2], [0.1, 0.2, 0.3],
        )
        add_time_series!(sys, dyn_gen, SingleTimeSeries(; name = "dyn_series", data = ta))
        add_time_series!(
            sys, static_gen, SingleTimeSeries(; name = "static_series", data = ta),
        )

        ts_out_path = joinpath(dir, "dynamics_owner.h5")
        out = PSY.to_openapi(
            sys; units = CU,
            time_series_storage_path = ts_out_path,
        )
        @test isfile(ts_out_path)
        @test sort([r.value.name for r in out.time_series_associations]) ==
              ["dyn_series", "static_series"]
    end
end

_cc_thermal_gen(bus, name, prime_mover) = ThermalStandard(;
    name = name, available = true, status = OperationalStates.ONLINE, bus = bus,
    active_power_setpoint = 0.0, reactive_power_setpoint = 0.0, rating = 1.0,
    active_power_limits = (min = 0.0, max = 1.0),
    reactive_power_limits = (min = -1.0, max = 1.0), ramp_limits = nothing,
    operation_cost = ThermalGenerationCost(nothing), base_power = 100.0,
    time_limits = nothing, prime_mover_type = prime_mover,
    fuel = ThermalFuels.NATURAL_GAS,
    input_basis = u"CU",
)

"""The issue's MWE: a CT and a CA on the same bus, both members of one `CombinedCycleBlock`,
with the CA fed by two HRSGs (`hrsg_number = 1` and `hrsg_number = 2`)."""
function _build_combined_cycle_system()
    bus = _export_bus(; number = 1)
    ct = _cc_thermal_gen(bus, "CT", PrimeMovers.CT)
    ca = _cc_thermal_gen(bus, "CA", PrimeMovers.CA)
    sys = System(100.0)
    add_component!(sys, bus)
    add_component!(sys, ct)
    add_component!(sys, ca)
    block = CombinedCycleBlock(;
        name = "block",
        configuration = CombinedCycleConfiguration.DoubleCombustionOneSteam,
    )
    add_supplemental_attribute!(sys, ct, block; hrsg_number = 1)
    add_supplemental_attribute!(sys, ca, block; hrsg_number = 1)
    add_supplemental_attribute!(sys, ca, block; hrsg_number = 2)
    return sys, ct, ca, block
end

@testset "OpenAPI export: multi-HRSG combined cycle associations" begin
    sys, ct, ca, block = _build_combined_cycle_system()
    ct_id = IS.get_id(ct)
    ca_id = IS.get_id(ca)
    block_id = IS.get_id(block)

    doc = PSY.to_openapi(sys)
    @test length(doc.combined_cycle_associations) == 3
    ct_rows = filter(
        row -> row.entity_id == ct_id, doc.combined_cycle_associations,
    )
    ca_rows = filter(
        row -> row.entity_id == ca_id, doc.combined_cycle_associations,
    )
    @test length(ca_rows) == 2
    @test all(row -> row.plant_id == block_id && row.role.value == "CA", ca_rows)
    @test sort([row.hrsg_index for row in ca_rows]) == [1, 2]
    @test length(ct_rows) == 1
    @test only(ct_rows).plant_id == block_id
    @test only(ct_rows).role.value == "CT"
    @test only(ct_rows).hrsg_index == 1

    sys2 = PSY.from_openapi(System, doc)
    block2 = only(get_supplemental_attributes(CombinedCycleBlock, sys2))
    @test get_hrsg_ct_map(block2) == get_hrsg_ct_map(block)
    @test get_hrsg_ca_map(block2) == get_hrsg_ca_map(block)

    mktempdir() do dir
        PSY.to_file(sys, dir; force = true)
        sys3 = PSY.from_file(dir)
        block3 = only(get_supplemental_attributes(CombinedCycleBlock, sys3))
        @test get_hrsg_ct_map(block3) == get_hrsg_ct_map(block)
        @test get_hrsg_ca_map(block3) == get_hrsg_ca_map(block)
    end

    # A document that maps the CT to a second HRSG is refused on import.
    doc_two_hrsgs = deepcopy(doc)
    push!(
        doc_two_hrsgs.combined_cycle_associations,
        PSY.PO.CombinedCycleAssociation(;
            plant_id = block_id,
            entity_id = ct_id,
            role = PSY.PO.CombinedCycleAssociationRole("CT"),
            hrsg_index = 2,
        ),
    )
    @test_throws r"each CT feeds a single HRSG" PSY.from_openapi(System, doc_two_hrsgs)

    duplicate_row = deepcopy(first(ct_rows))
    push!(doc.combined_cycle_associations, duplicate_row)
    @test_throws ErrorException PSY.from_openapi(System, doc)
end

@testset "OpenAPI document round trip: feature-keyed time series" begin
    sys = System(100.0)
    bus = _export_bus(; number = 1)
    add_component!(sys, bus)
    zone = LoadZone(;
        name = "lz1",
        peak_active_power = 1.0,
        peak_reactive_power = 0.0,
        input_basis = u"CU",
    )
    add_component!(sys, zone)
    stamps = collect(range(DateTime(2026, 1, 1); step = Hour(1), length = 3))
    for (number, value) in ((1, 0.25), (2, 0.75))
        ts = SingleTimeSeries(;
            name = "factor",
            data = TimeSeries.TimeArray(stamps, fill(value, 3)),
        )
        add_time_series!(sys, zone, ts; features = Dict("bus" => number))
    end
    mktempdir() do dir
        to_file(sys, dir; force = true)
        sys2 = from_file(dir)
        zone2 = get_component(LoadZone, sys2, "lz1")
        @test get_time_series_values(
            SingleTimeSeries, zone2, "factor"; features = Dict("bus" => 1),
        ) == fill(0.25, 3)
        @test get_time_series_values(
            SingleTimeSeries, zone2, "factor"; features = Dict("bus" => 2),
        ) == fill(0.75, 3)
    end
end

@testset "OpenAPI export: write_time_series_data = false points at arrays it did not write" begin
    mktempdir() do dir
        bus = _export_bus(; number = 1)
        sys = System(100.0)
        add_component!(sys, bus)
        load = PowerLoad(;
            input_basis = u"CU",
            name = "load1", available = true, bus = bus, active_power = 0.3,
            reactive_power = 0.05, base_power = 100.0, max_active_power = 0.5,
            max_reactive_power = 0.1,
        )
        add_component!(sys, load)
        ta = TimeSeries.TimeArray(
            [Dates.DateTime(2024, 1, 1, h) for h in 0:2], [0.5, 0.6, 0.7],
        )
        add_time_series!(
            sys,
            load,
            SingleTimeSeries(; name = "max_active_power", data = ta),
        )

        # Somebody else writes the arrays -- here, a normal bundle write standing in for a
        # results writer's parameter store.
        bundle = joinpath(dir, "bundle")
        to_file(sys, bundle)
        sidecar = joinpath(bundle, PSY.TIME_SERIES_FILE)
        @test isfile(sidecar)
        before = mtime(sidecar)

        doc = PSY.to_openapi(sys; time_series_storage_path = sidecar,
            write_time_series_data = false)
        # The document names the file and carries its rows, but wrote nothing.
        @test doc.time_series_storage_file == PSY.TIME_SERIES_FILE
        @test length(doc.time_series_associations) == 1
        @test mtime(sidecar) == before
    end
end

@testset "OpenAPI export: a document carrying rows must name their file" begin
    bus = _export_bus(; number = 1)
    sys = System(100.0)
    add_component!(sys, bus)
    load = PowerLoad(;
        input_basis = u"CU",
        name = "load1", available = true, bus = bus, active_power = 0.3,
        reactive_power = 0.05, base_power = 100.0, max_active_power = 0.5,
        max_reactive_power = 0.1,
    )
    add_component!(sys, load)
    ta = TimeSeries.TimeArray(
        [Dates.DateTime(2024, 1, 1, h) for h in 0:2], [0.5, 0.6, 0.7],
    )
    add_time_series!(sys, load, SingleTimeSeries(; name = "max_active_power", data = ta))

    # No path, either way: the rows would name a sidecar the document does not.
    @test_throws ErrorException PSY.to_openapi(sys)
    @test_throws ErrorException PSY.to_openapi(sys; write_time_series_data = false)
end

@testset "OpenAPI export: a cost's association_id survives a values-free document" begin
    mktempdir() do dir
        bus = _export_bus(; number = 1)
        sys = System(100.0)
        add_component!(sys, bus)
        gen = _export_thermal_gen(bus)
        add_component!(sys, gen)
        fuel = TimeSeries.TimeArray(
            [Dates.DateTime(2024, 1, 1, h) for h in 0:2], [3.0, 3.5, 4.0],
        )
        key =
            add_time_series!(
                sys,
                gen,
                SingleTimeSeries(; name = "energy_input_cost", data = fuel),
            )
        set_operation_cost!(
            gen,
            ThermalGenerationCost(
                EnergyInputCurve(
                    LinearCurve(1.0), u"MMBtu", key, u"USD/MMBtu", EnergyInputType.FUEL,
                ), 0.0, 0.0,
                0.0,
            ),
        )

        bundle = joinpath(dir, "bundle")
        to_file(sys, bundle)
        doc = PSY.to_openapi(
            sys;
            time_series_storage_path = joinpath(bundle, PSY.TIME_SERIES_FILE),
            write_time_series_data = false,
        )
        # The arrays are on disk, so the rows replay into a real store and the cost's key
        # resolves through the ordinary path -- no key rebuilt from the document.
        sys2 = PSY.from_openapi(
            System, doc;
            time_series_storage_path = joinpath(bundle, PSY.TIME_SERIES_FILE),
        )
        cost = get_operation_cost(get_component(ThermalStandard, sys2, "gen1"))
        @test get_energy_input_cost_time_series(get_variable_operation_cost(cost)) == key
        @test !iszero(IS.get_num_time_series(sys2.data))
    end
end

@testset "OpenAPI export: association_id_map remaps cost keys onto a foreign store's rows" begin
    mktempdir() do dir
        bus = _export_bus(; number = 1)
        sys = System(100.0)
        add_component!(sys, bus)
        gen = _export_thermal_gen(bus)
        add_component!(sys, gen)
        stamps = [Dates.DateTime(2024, 1, 1, h) for h in 0:2]
        filler = TimeSeries.TimeArray(stamps, zeros(length(stamps)))
        # Two throwaway series ahead of the real one so `original_id` lands past every id
        # the foreign store below ever mints: both stores count from 1, and without this
        # gap the "no map" case below could pass by an accidental id collision with an
        # unrelated foreign row rather than by exercising the remap at all.
        add_time_series!(sys, gen, SingleTimeSeries(; name = "filler1", data = filler))
        add_time_series!(sys, gen, SingleTimeSeries(; name = "filler2", data = filler))
        fuel = TimeSeries.TimeArray(stamps, [3.0, 3.5, 4.0])
        original_key =
            add_time_series!(
                sys,
                gen,
                SingleTimeSeries(; name = "energy_input_cost", data = fuel),
            )
        original_id = IS.get_association_id(original_key)
        set_operation_cost!(
            gen,
            ThermalGenerationCost(
                EnergyInputCurve(
                    LinearCurve(1.0), u"MMBtu", original_key, u"USD/MMBtu",
                    EnergyInputType.FUEL,
                ),
                0.0, 0.0, 0.0,
            ),
        )

        # A second store standing in for a results writer's parameter store. A dummy series
        # first, so the remapped id cannot collide with the original by accident.
        foreign = IS.Store(; in_memory = true)
        dummy = TimeSeries.TimeArray(stamps, zeros(length(stamps)))
        IS.add_time_series!(
            foreign, IS.get_id(gen), "ThermalStandard",
            IS.get_owner_category(IS.InfrastructureSystemsComponent),
            SingleTimeSeries(; name = "unrelated", data = dummy),
        )
        new_key = IS.add_time_series!(
            foreign, IS.get_id(gen), "ThermalStandard",
            IS.get_owner_category(IS.InfrastructureSystemsComponent),
            SingleTimeSeries(; name = "energy_input_cost", data = fuel),
        )
        new_id = IS.get_association_id(new_key)
        @test new_id != original_id

        sidecar = joinpath(dir, PSY.TIME_SERIES_FILE)
        IS.serialize(foreign, sidecar)
        rows = IS.openapi_time_series_association_rows(foreign)
        store_rows = PSY.ExportStoreRows(
            IS.openapi_supplemental_attribute_association_rows(sys.data),
            length(rows),
            rows,
        )

        # Without the map the cost still names the original id, which the foreign rows do
        # not declare: the declared-series check must refuse.
        @test_throws IS.DataFormatError PSY.to_openapi(
            sys; time_series_storage_path = sidecar, write_time_series_data = false,
            store_rows = store_rows,
        )

        doc = PSY.to_openapi(
            sys; time_series_storage_path = sidecar, write_time_series_data = false,
            store_rows = store_rows, association_id_map = Dict(original_id => new_id),
        )
        gen_out = only(PSY.PC.get_components(doc, "ThermalStandard"))
        @test gen_out.operation_cost.value.variable_operation_cost.value.energy_input_cost.value.association_id ==
              new_id

        # A map in force that omits an emitted id is an error, not a fall-through.
        @test_throws IS.DataFormatError PSY.to_openapi(
            sys; time_series_storage_path = sidecar, write_time_series_data = false,
            store_rows = store_rows, association_id_map = Dict(
            original_id + 1000 => new_id,
        ),
        )
        IS.close!(foreign)
    end
end

_is_block_po(::PSY.PO.CombinedCycleBlock) = true
_is_block_po(_) = false
_block_po(doc) = only(filter(_is_block_po, doc.supplemental_attributes))

@testset "OpenAPI export: combined cycle duct firing and HRSG heat loss" begin
    bus = _export_bus(; number = 1)
    ct = _cc_thermal_gen(bus, "CT", PrimeMovers.CT)
    ca = _cc_thermal_gen(bus, "CA", PrimeMovers.CA)
    sys = System(100.0)
    add_component!(sys, bus)
    add_component!(sys, ct)
    add_component!(sys, ca)
    block = CombinedCycleBlock(;
        name = "block",
        configuration = CombinedCycleConfiguration.SeparateShaftCombustionSteam,
        heat_recovery_to_steam_factor = 0.6,
        hrsg_heat_loss = HeatLossCurve(LinearCurve(0.5, 15.0), NaturalUnit(), u"MMBtu"),
    )
    add_supplemental_attribute!(sys, ct, block; hrsg_number = 1)
    add_supplemental_attribute!(sys, ca, block; hrsg_number = 1)
    curve = EnergyInputCurve(;
        value_curve = LinearCurve(8.5, 1.0),
        energy_input_units = u"MMBtu", energy_input_cost_units = u"USD/MMBtu",
        energy_input_cost = 3.2,
        vom_cost = LinearCurve(0.5),
    )
    set_duct_firing!(
        block, ca,
        DuctFiring(; active_power_limits = (min = 0.0, max = 40.0),
            energy_input_curve = curve),
    )
    set_operation_cost!(ct, ThermalGenerationCost(curve, 0.0, 0.0, 0.0))

    doc = PSY.to_openapi(sys)
    block_po = _block_po(doc)
    heat_loss_po = block_po.hrsg_heat_loss
    @test heat_loss_po.energy_input_units == "MMBtu"
    @test heat_loss_po.value_curve.value.function_data.value.constant_term == 15.0
    @test heat_loss_po.value_curve.value.function_data.value.proportional_term == 0.5
    duct_po = only(block_po.duct_firing)
    @test duct_po.unit_id == IS.get_id(ca)
    @test duct_po.active_power_limits.max == 40.0

    function check_block(restored_sys)
        restored = only(get_supplemental_attributes(CombinedCycleBlock, restored_sys))
        ca2 = get_component(ThermalStandard, restored_sys, "CA")
        loss = get_hrsg_heat_loss(restored)
        @test get_constant_term(get_function_data(loss)) == 15.0
        @test get_proportional_term(get_function_data(loss)) == 0.5
        @test get_energy_input_units(loss) == u"MMBtu"
        @test get_power_units(loss) == NaturalUnit()
        @test get_heat_recovery_to_steam_factor(restored) == 0.6
        duct = get_duct_firing(restored, ca2)
        @test get_active_power_limits(duct) == (min = 0.0, max = 40.0)
        @test get_energy_input_curve(duct) == curve
        @test !has_duct_firing(restored, get_component(ThermalStandard, restored_sys, "CT"))
    end
    check_block(PSY.from_openapi(System, doc))
    mktempdir() do dir
        PSY.to_file(sys, dir; force = true)
        check_block(PSY.from_file(dir))
    end

    push!(block_po.duct_firing, deepcopy(duct_po))
    @test_throws r"more than one duct firing" PSY.from_openapi(System, doc)
    empty!(block_po.duct_firing)
    push!(
        block_po.duct_firing,
        PSY.PO.DuctFiring(;
            unit_id = 999_999,
            active_power_limits = duct_po.active_power_limits,
            energy_input_curve = duct_po.energy_input_curve,
        ),
    )
    @test_throws r"unresolved unit_id=999999" PSY.from_openapi(System, doc)
end

function _cc_block_system(;
    hrsg_heat_loss = HeatLossCurve(LinearCurve(0.0, 15.0), NaturalUnit(), u"MMBtu"),
    ct_units = u"MMBtu",
    cost_units = u"USD/MMBtu",
)
    bus = _export_bus(; number = 1)
    ct = _cc_thermal_gen(bus, "CT", PrimeMovers.CT)
    ca = _cc_thermal_gen(bus, "CA", PrimeMovers.CA)
    sys = System(100.0)
    add_component!(sys, bus)
    add_component!(sys, ct)
    add_component!(sys, ca)
    block = CombinedCycleBlock(;
        name = "block",
        configuration = CombinedCycleConfiguration.SeparateShaftCombustionSteam,
        hrsg_heat_loss = hrsg_heat_loss,
    )
    add_supplemental_attribute!(sys, ct, block; hrsg_number = 1)
    add_supplemental_attribute!(sys, ca, block; hrsg_number = 1)
    curve = EnergyInputCurve(;
        value_curve = LinearCurve(8.5, 1.0),
        energy_input_units = ct_units, energy_input_cost_units = cost_units,
        energy_input_cost = 3.2,
    )
    set_operation_cost!(ct, ThermalGenerationCost(curve, 0.0, 0.0, 0.0))
    return sys, ct, ca, block, curve
end

function _replace_block_po!(doc, block_po; overrides...)
    index = findfirst(a -> a === block_po, doc.supplemental_attributes)
    doc.supplemental_attributes[index] = PSY._po_with(block_po; overrides...)
    return nothing
end

@testset "OpenAPI energy input unit keys: quantity and price vocabularies are separate" begin
    @test PSY._energy_input_cost_units_to_wire(PSY.CommodityUnits.USD / u"L") == "USD/L"
    @test PSY._energy_input_cost_units_to_wire(PSY.CommodityUnits.USD / u"m^3") ==
          "USD/m3"
    @test_throws ArgumentError PSY._energy_input_cost_units_to_wire(
        PSY.CommodityUnits.USD / u"km^3",
    )
    @test PSY._energy_unit_from_wire(PSY._ENERGY_INPUT_QUANTITY_FROM_WIRE, "km3") ==
          u"km^3"
    @test_throws ArgumentError PSY._energy_unit_from_wire(
        PSY._ENERGY_INPUT_PRICE_FROM_WIRE, "USD/km3",
    )
    @test_throws ArgumentError PSY._energy_unit_from_wire(
        PSY._ENERGY_INPUT_QUANTITY_FROM_WIRE, "USD/GJ",
    )
end

@testset "OpenAPI export: duct firing unit must be a steam turbine of the block" begin
    sys, ct, _, block, curve = _cc_block_system()
    get_duct_firing(block)[IS.get_id(ct)] = DuctFiring(;
        active_power_limits = (min = 0.0, max = 40.0), energy_input_curve = curve,
    )
    @test_throws r"not a steam turbine \(CA\)" PSY.to_openapi(sys)
end

@testset "OpenAPI import: duct firing unit must be a steam turbine of the block" begin
    sys, ct, ca, block, curve = _cc_block_system()
    set_duct_firing!(
        block, ca,
        DuctFiring(; active_power_limits = (min = 0.0, max = 40.0),
            energy_input_curve = curve),
    )
    doc = PSY.to_openapi(sys)
    block_po = _block_po(doc)
    duct_po = only(block_po.duct_firing)
    _replace_block_po!(
        doc, block_po;
        duct_firing = [
            PSY._po_with(duct_po; unit_id = Int64(IS.get_id(ct))),
        ],
    )
    @test_throws r"not a steam turbine \(CA\)" PSY.from_openapi(System, doc)
end

@testset "OpenAPI import: hrsg_heat_loss keeps its own units" begin
    sys, _, _, _, _ = _cc_block_system()
    doc = PSY.to_openapi(sys)
    block_po = _block_po(doc)
    gj = PSY._po_with(block_po.hrsg_heat_loss; energy_input_units = "GJ")
    _replace_block_po!(doc, block_po; hrsg_heat_loss = gj)
    restored =
        only(get_supplemental_attributes(CombinedCycleBlock, PSY.from_openapi(System, doc)))
    loss = get_hrsg_heat_loss(restored)
    @test get_energy_input_units(loss) == u"GJ"
    @test get_constant_term(get_function_data(loss)) == 15.0

    block_po = only(
        filter(a -> a isa PSY.PO.CombinedCycleBlock, doc.supplemental_attributes),
    )
    litres = PSY._po_with(block_po.hrsg_heat_loss; energy_input_units = "L")
    _replace_block_po!(doc, block_po; hrsg_heat_loss = litres)
    @test_throws ArgumentError PSY.from_openapi(System, doc)

    block_po = only(
        filter(a -> a isa PSY.PO.CombinedCycleBlock, doc.supplemental_attributes),
    )
    component_base = PSY._po_with(
        block_po.hrsg_heat_loss;
        energy_input_units = "MMBtu",
        power_units = PSY._power_units_string(CU),
    )
    _replace_block_po!(doc, block_po; hrsg_heat_loss = component_base)
    @test_throws r"natural units" PSY.from_openapi(System, doc)
end

@testset "OpenAPI round trip: hybrid plant ancillary service offers" begin
    sys, thermal = _sys_with_thermal()
    svc = OnlineReserve{ReserveUp}(;
        name = "RESERVE", available = true, time_frame = 10.0, requirement = 0.1)
    add_service!(sys, svc, [thermal])
    mbc = MarketBidCost(nothing)
    push!(get_ancillary_service_offers(mbc), svc)
    plant = HybridPowerPlant(;
        name = "hybrid", bus = get_bus(thermal), operation_cost = mbc,
    )
    add_supplemental_attribute!(sys, thermal, plant)
    sys2 = PSY.from_openapi(System, PSY.to_openapi(sys))
    plant2 = only(get_supplemental_attributes(HybridPowerPlant, sys2))
    offers = get_ancillary_service_offers(get_operation_cost(plant2))
    @test get_name.(offers) == ["RESERVE"]
    @test only(offers) === get_component(OnlineReserve{ReserveUp}, sys2, "RESERVE")
end
