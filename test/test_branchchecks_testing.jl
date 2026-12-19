import TimeSeries: TimeArray

@testset "Time resolution" begin
    twomins = TimeArray([DateTime(today()) + Dates.Minute(i * 2) for i in 1:5], ones(5))
    oneday = TimeArray([DateTime(today()) + Dates.Day(i) for i in 1:5], ones(5))
    onesec = TimeArray([DateTime(today()) + Dates.Second(i) for i in 1:5], ones(5))
    onehour = TimeArray([DateTime(today()) + Dates.Hour(i) for i in 1:5], ones(5))

    @test PowerSystems.get_resolution(twomins) == Dates.Minute(2)
    @test PowerSystems.get_resolution(oneday) == Dates.Day(1)
    @test PowerSystems.get_resolution(onesec) == Dates.Second(1)
    @test PowerSystems.get_resolution(onehour) == Dates.Hour(1)
end

@testset "Angle limits" begin
    nodes5 = [
        ACBus(
            1,
            "nodeA",
            true,
            PowerSystems.ACBusTypes.PV,
            (min = 0.9, max = 1.05),
            230,
            nothing,
            nothing,
        ),
        ACBus(
            2,
            "nodeB",
            true,
            PowerSystems.ACBusTypes.PQ,
            (min = 0.9, max = 1.05),
            230,
            nothing,
            nothing,
        ),
        ACBus(
            3,
            "nodeC",
            true,
            PowerSystems.ACBusTypes.PV,
            (min = 0.9, max = 1.05),
            230,
            nothing,
            nothing,
        ),
        ACBus(
            4,
            "nodeD",
            true,
            PowerSystems.ACBusTypes.REF,
            (min = 0.9, max = 1.05),
            230,
            nothing,
            nothing,
        ),
        ACBus(
            5,
            "nodeE",
            true,
            PowerSystems.ACBusTypes.PV,
            (min = 0.9, max = 1.05),
            230,
            nothing,
            nothing,
        ),
    ]

    branches_test = [
        Line(
            "1",
            true,
            Arc(; from = nodes5[1], to = nodes5[2]),
            0.00281,
            0.0281,
            (from = 0.00356, to = 0.00356),
            400.0,
            (min = -360.0, max = 360.0),
        ),
        Line(
            "2",
            true,
            Arc(; from = nodes5[1], to = nodes5[4]),
            0.00304,
            0.0304,
            (from = 0.00329, to = 0.00329),
            3960.0,
            (min = -360.0, max = 75.0),
        ),
        Line(
            "3",
            true,
            Arc(; from = nodes5[1], to = nodes5[5]),
            0.00064,
            0.0064,
            (from = 0.01563, to = 0.01563),
            18812.0,
            (min = -75.0, max = 360.0),
        ),
        Line(
            "4",
            true,
            Arc(; from = nodes5[2], to = nodes5[3]),
            0.00108,
            0.0108,
            (from = 0.00926, to = 0.00926),
            11148.0,
            (min = 0.0, max = 0.0),
        ),
        Line(
            "5",
            true,
            Arc(; from = nodes5[3], to = nodes5[4]),
            0.00297,
            0.0297,
            (from = 0.00337, to = 0.00337),
            4053.0,
            (min = -1.2, max = 60.0),
        ),
        Line(
            "6",
            true,
            Arc(; from = nodes5[4], to = nodes5[5]),
            0.00297,
            0.0297,
            (from = 0.00337, to = 00.00337),
            240.0,
            (min = -1.17, max = 1.17),
        ),
    ]

    foreach(x -> PowerSystems.sanitize_angle_limits!(x), branches_test)

    @test branches_test[1].angle_limits == (min = -pi / 2, max = pi / 2)
    @test branches_test[2].angle_limits == (min = -pi / 2, max = 75.0 * (π / 180))
    @test branches_test[3].angle_limits == (min = -75.0 * (π / 180), max = pi / 2)
    @test branches_test[4].angle_limits == (min = -pi / 2, max = pi / 2)
    @test branches_test[5].angle_limits == (min = -1.2, max = 60.0 * (π / 180))
    @test branches_test[6].angle_limits == (min = -1.17, max = 1.17)

    bad_angle_limits = Line(
        "1",
        true,
        Arc(; from = nodes5[1], to = nodes5[2]),
        0.00281,
        0.0281,
        (from = 0.00356, to = 0.00356),
        400.0,
        (min = 360.0, max = -360.0),
    )

    @test_throws(
        PowerSystems.DataFormatError,
        PowerSystems.sanitize_angle_limits!(bad_angle_limits)
    )
end

@testset "Negative branch rating fails validation cleanly" begin
    # Two buses at equal base voltage so the endpoint-voltage check passes and
    # validation reaches correct_rate_limits!.
    bus_from = ACBus(
        1, "from", true, ACBusTypes.REF, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    bus_to = ACBus(
        2, "to", true, ACBusTypes.PQ, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    sys = System(100.0; runchecks = false)
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    neg_line = Line(
        "negline",
        true,
        Arc(; from = bus_from, to = bus_to),
        0.01,
        0.1,
        (from = 0.00356, to = 0.00356),
        -1.0,                       # negative rating
        (min = -pi / 2, max = pi / 2),
    )
    add_component!(sys, neg_line)

    # An IS.MultiLogger is enabled at Error and rethrows log-record-generation
    # errors (catch_exceptions(::MultiLogger) == false), exactly like the loggers
    # Sienna test suites install. Under such a logger the previous `$(rating)`
    # typo raised UndefVarError instead of the intended IS.InvalidValue. A
    # NullLogger would *not* catch this regression because Julia never evaluates a
    # disabled log message.
    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue PowerSystems.check_component(sys, neg_line)
    end
end

@testset "line_rating_calculation uses to-side minimum voltage" begin
    # Asymmetric endpoint voltage limits expose whether the to-side minimum
    # voltage is read from the correct bus.
    bus_from = ACBus(
        1, "from", true, ACBusTypes.REF, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    bus_to = ACBus(
        2, "to", true, ACBusTypes.PQ, (min = 0.5, max = 1.05), 230,
        nothing, nothing,
    )
    line = Line(
        "l",
        true,
        Arc(; from = bus_from, to = bus_to),
        0.01,
        0.1,
        (from = 0.00356, to = 0.00356),
        100.0,
        (min = -0.2, max = 0.3),
    )

    r, x = 0.01, 0.1
    g = r / (r^2 + x^2)
    b = -x / (r^2 + x^2)
    y_mag = sqrt(g^2 + b^2)
    fr_vmin, to_vmin = 0.9, 0.5
    theta_max = 0.3
    c_max = sqrt(fr_vmin^2 + to_vmin^2 - 2 * fr_vmin * to_vmin * cos(theta_max))
    expected = y_mag * max(fr_vmin, to_vmin) * c_max

    @test PowerSystems.line_rating_calculation(line) ≈ expected
end

@testset "Negative transformer rating fails validation cleanly" begin
    bus_from = ACBus(
        1, "from", true, ACBusTypes.REF, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    bus_to = ACBus(
        2, "to", true, ACBusTypes.PQ, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    sys = System(100.0; runchecks = false)
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    # rating_b has no descriptor valid_range, so only the PSY-level guard can
    # reject a negative secondary rating.
    circuit = TransformerCircuit(;
        arc = Arc(; from = bus_from, to = bus_to),
        available = true,
        rating = 1.0,
        rating_b = -1.0,            # negative secondary rating
        base_power = 100.0,
        r = 0.01,
        x = 0.1,
        input_basis = u"CU",
    )
    xfrm = TwoWindingTransformer(;
        name = "negxfrm",
        circuit = circuit,
        input_basis = u"CU",
    )
    add_component!(sys, xfrm)

    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue PowerSystems.check_component(sys, xfrm)
    end
end

function _circuit_check_buses()
    bus_from = ACBus(
        1, "wcfrom", true, ACBusTypes.REF, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    bus_to = ACBus(
        2, "wcto", true, ACBusTypes.PQ, (min = 0.9, max = 1.05), 138,
        nothing, nothing,
    )
    return bus_from, bus_to
end

function _circuit_check_xfrm(name, bus_from, bus_to)
    xfrm = TwoWindingTransformer(nothing)
    set_name!(xfrm, name)
    w = get_circuit(xfrm)
    set_arc!(w, Arc(; from = bus_from, to = bus_to))
    set_rating!(w, 1.0 * u"CU")
    set_x!(xfrm, 0.1 * u"CU")
    return xfrm
end

@testset "Circuit tap outside [0, 2] throws on add_component!" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _circuit_check_xfrm("badtap", bus_from, bus_to)
    set_tap!(get_circuit(xfrm), 2.5)   # outside [0, 2]

    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue add_component!(sys, xfrm)
    end
    @test get_component(TwoWindingTransformer, sys, "badtap") === nothing
end

@testset "Circuit alpha outside typical range warns but adds" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _circuit_check_xfrm("badalpha", bus_from, bus_to)
    set_alpha!(get_circuit(xfrm), 2.0)   # outside [-1.571, 1.571]

    @test_logs (:warn, r"phase shift") match_mode = :any add_component!(sys, xfrm)
    @test get_component(TwoWindingTransformer, sys, "badalpha") !== nothing
end

@testset "Circuit base_voltage_primary <= 0 throws on add_component!" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _circuit_check_xfrm("badbasevoltage", bus_from, bus_to)
    set_base_voltage_primary!(get_circuit(xfrm), -10.0)

    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue add_component!(sys, xfrm)
    end
    @test get_component(TwoWindingTransformer, sys, "badbasevoltage") === nothing
end

@testset "Circuit base_voltage_secondary <= 0 throws on add_component!" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _circuit_check_xfrm("badbasevoltage2", bus_from, bus_to)
    set_base_voltage_secondary!(get_circuit(xfrm), -10.0)

    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue add_component!(sys, xfrm)
    end
    @test get_component(TwoWindingTransformer, sys, "badbasevoltage2") === nothing
end

"""A circuit with `objective` and the given bands set; convertible bands take tagged values."""
function _controlled_xfrm(name, bus_from, bus_to, objective; bands...)
    xfrm = _circuit_check_xfrm(name, bus_from, bus_to)
    w = get_circuit(xfrm)
    set_control_objective!(w, objective)
    for (field, band) in pairs(bands)
        getfield(PowerSystems, Symbol("set_", field, "!"))(w, band)
    end
    return xfrm
end

function _expect_invalid_circuit(xfrm, bus_from, bus_to)
    sys = System(100.0)
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue add_component!(sys, xfrm)
    end
    @test get_component(TwoWindingTransformer, sys, get_name(xfrm)) === nothing
end

# One inverted band per fixed-quantity field, each under an objective that selects it.
@testset "Circuit tap_ratio_limits.min > max throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    _expect_invalid_circuit(
        _controlled_xfrm(
            "badtap", bus_from, bus_to, TransformerControlObjective.VOLTAGE;
            tap_ratio_limits = (min = 1.1, max = 0.9),
            controlled_voltage_limits = (min = 0.95, max = 1.05),
            regulated_bus = bus_to,
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit phase_angle_limits.min > max throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    _expect_invalid_circuit(
        _controlled_xfrm(
            "badangle", bus_from, bus_to, TransformerControlObjective.ACTIVE_POWER_FLOW;
            phase_angle_limits = (min = 0.5, max = -0.5),
            controlled_active_power_flow_limits = (min = -1.0u"CU", max = 1.0u"CU"),
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit controlled_voltage_limits.min > max throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    _expect_invalid_circuit(
        _controlled_xfrm(
            "badcvl", bus_from, bus_to, TransformerControlObjective.VOLTAGE;
            tap_ratio_limits = (min = 0.9, max = 1.1),
            controlled_voltage_limits = (min = 1.05, max = 0.95),
            regulated_bus = bus_to,
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit controlled_reactive_power_flow_limits.min > max throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    _expect_invalid_circuit(
        _controlled_xfrm(
            "badcq", bus_from, bus_to, TransformerControlObjective.REACTIVE_POWER_FLOW;
            tap_ratio_limits = (min = 0.9, max = 1.1),
            controlled_reactive_power_flow_limits = (min = 0.5u"CU", max = -0.5u"CU"),
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit controlled_active_power_flow_limits.min > max throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    _expect_invalid_circuit(
        _controlled_xfrm(
            "badcp", bus_from, bus_to, TransformerControlObjective.ACTIVE_POWER_FLOW;
            phase_angle_limits = (min = -0.5, max = 0.5),
            controlled_active_power_flow_limits = (min = 1.0u"CU", max = -1.0u"CU"),
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit missing the band its control_objective selects throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    # VOLTAGE selects the tap band and the voltage band; only the tap band is set.
    _expect_invalid_circuit(
        _controlled_xfrm(
            "missingband", bus_from, bus_to, TransformerControlObjective.VOLTAGE;
            tap_ratio_limits = (min = 0.9, max = 1.1),
            regulated_bus = bus_to,
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit band its control_objective does not use warns but adds" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _controlled_xfrm(
        "strayband", bus_from, bus_to, TransformerControlObjective.VOLTAGE;
        tap_ratio_limits = (min = 0.9, max = 1.1),
        controlled_voltage_limits = (min = 0.95, max = 1.05),
        controlled_active_power_flow_limits = (min = -1.0u"CU", max = 1.0u"CU"),
        regulated_bus = bus_to,
    )
    @test_logs (:warn, r"does not use it") match_mode = :any add_component!(sys, xfrm)
    @test get_component(TwoWindingTransformer, sys, "strayband") !== nothing
end

@testset "Circuit VOLTAGE objective without regulated_bus throws on add_component!" begin
    bus_from, bus_to = _circuit_check_buses()
    _expect_invalid_circuit(
        _controlled_xfrm(
            "noregbus", bus_from, bus_to, TransformerControlObjective.VOLTAGE;
            tap_ratio_limits = (min = 0.9, max = 1.1),
            controlled_voltage_limits = (min = 0.95, max = 1.05),
        ),
        bus_from, bus_to,
    )
end

@testset "Circuit VOLTAGE_DISABLED objective without regulated_bus adds" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _controlled_xfrm(
        "disablednoregbus", bus_from, bus_to,
        TransformerControlObjective.VOLTAGE_DISABLED;
        tap_ratio_limits = (min = 0.9, max = 1.1),
        controlled_voltage_limits = (min = 0.95, max = 1.05),
    )
    add_component!(sys, xfrm)
    @test get_component(TwoWindingTransformer, sys, "disablednoregbus") !== nothing
end

@testset "Circuit voltage objective with regulated_bus adds" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _controlled_xfrm(
        "withregbus", bus_from, bus_to, TransformerControlObjective.VOLTAGE;
        tap_ratio_limits = (min = 0.9, max = 1.1),
        controlled_voltage_limits = (min = 0.95, max = 1.05),
        regulated_bus = bus_to,
    )
    add_component!(sys, xfrm)
    @test get_component(TwoWindingTransformer, sys, "withregbus") !== nothing
end

@testset "Circuit FIXED objective without regulated_bus adds" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _controlled_xfrm(
        "fixednoregbus", bus_from, bus_to, TransformerControlObjective.FIXED;
        tap_ratio_limits = (min = 0.9, max = 1.1),
        controlled_voltage_limits = (min = 0.95, max = 1.05),
    )
    add_component!(sys, xfrm)
    @test get_component(TwoWindingTransformer, sys, "fixednoregbus") !== nothing
end

function _switched_shunt(name, bus, mode; bands...)
    shunt = SwitchedAdmittance(nothing)
    set_name!(shunt, name)
    set_bus!(shunt, bus)
    set_available!(shunt, true)
    set_control_mode!(shunt, mode)
    for (field, band) in pairs(bands)
        getfield(PowerSystems, Symbol("set_", field, "!"))(shunt, band)
    end
    return shunt
end

@testset "TModelHVDCLine DC buses must share one base voltage" begin
    dcbus(number, base_voltage) = DCBus(; input_basis = u"CU",
        number = number, name = "dcbus$number", available = true,
        voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = base_voltage,
    )
    tmodel(name, arc) = TModelHVDCLine(;
        name = name, available = true, arc = arc,
        r = 0.01, l = 0.0, c = 0.0, base_current = 0.2, input_basis = u"CU",
    )
    sys = System(100.0)
    b1, b2, b3 = dcbus(1, 500.0), dcbus(2, 500.0), dcbus(3, 320.0)
    foreach(b -> add_component!(sys, b), (b1, b2, b3))
    same = Arc(; from = b1, to = b2)
    mixed = Arc(; from = b1, to = b3)
    add_component!(sys, same)
    add_component!(sys, mixed)
    add_component!(sys, tmodel("same_base", same))
    @test !isnothing(get_component(TModelHVDCLine, sys, "same_base"))
    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue add_component!(sys, tmodel("mixed_base", mixed))
    end
end

@testset "SwitchedAdmittance control_mode selects its band on add_component!" begin
    bus_from, _ = _circuit_check_buses()
    sys = System(100.0)
    add_component!(sys, bus_from)
    band = (min = 0.95, max = 1.05)
    add_component!(
        sys,
        _switched_shunt("fixed", bus_from, SwitchedAdmittanceControlMode.FIXED),
    )
    add_component!(
        sys,
        _switched_shunt(
            "voltage", bus_from, SwitchedAdmittanceControlMode.DISCRETE_VOLTAGE;
            voltage_limits = band,
        ),
    )
    add_component!(
        sys,
        _switched_shunt(
            "reactive", bus_from, SwitchedAdmittanceControlMode.DISCRETE_REACTIVE_FACTS;
            reactive_power_range_limits = (min = 0.2, max = 0.8),
        ),
    )
    @test length(collect(get_components(SwitchedAdmittance, sys))) == 3

    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        # the selected band missing, and the selected band inverted
        @test_throws IS.InvalidValue add_component!(
            sys,
            _switched_shunt(
                "missing",
                bus_from,
                SwitchedAdmittanceControlMode.CONTINUOUS_VOLTAGE,
            ),
        )
        @test_throws IS.InvalidValue add_component!(
            sys,
            _switched_shunt(
                "inverted", bus_from, SwitchedAdmittanceControlMode.DISCRETE_REACTIVE_VSC;
                reactive_power_range_limits = (min = 0.8, max = 0.2),
            ),
        )
    end
    # an unselected band populated warns but adds
    @test_logs (:warn, r"does not use it") match_mode = :any add_component!(
        sys,
        _switched_shunt(
            "stray", bus_from, SwitchedAdmittanceControlMode.DISCRETE_VOLTAGE;
            voltage_limits = band, reactive_power_range_limits = (min = 0.2, max = 0.8),
        ),
    )
    @test get_component(SwitchedAdmittance, sys, "stray") !== nothing
end

@testset "Circuit UNDEFINED objective with every band nothing adds" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _circuit_check_xfrm("uncontrolled", bus_from, bus_to)
    add_component!(sys, xfrm)
    w = get_circuit(get_component(TwoWindingTransformer, sys, "uncontrolled"))
    @test get_control_objective(w) == TransformerControlObjective.UNDEFINED
    @test all(
        isnothing(getfield(w, f)) for
        f in PSY._all_fields(PSY.CONTROL_OBJECTIVE_BAND_FIELDS)
    )
end

@testset "Circuit number_of_tap_positions < 0 throws on add_component!" begin
    sys = System(100.0)
    bus_from, bus_to = _circuit_check_buses()
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    xfrm = _circuit_check_xfrm("badntp", bus_from, bus_to)
    set_number_of_tap_positions!(get_circuit(xfrm), -1)

    test_logger = IS.MultiLogger([ConsoleLogger(devnull, Logging.Error)])
    Logging.with_logger(test_logger) do
        @test_throws IS.InvalidValue add_component!(sys, xfrm)
    end
    @test get_component(TwoWindingTransformer, sys, "badntp") === nothing
end

@testset "Zero switch ratings warn on add_component!" begin
    sys = System(100.0)
    bus_from = ACBus(
        1, "swfrom", true, ACBusTypes.REF, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    bus_to = ACBus(
        2, "swto", true, ACBusTypes.PQ, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    arc = Arc(; from = bus_from, to = bus_to)
    add_component!(sys, arc)
    make_switch(name, rating, rating_b) = DiscreteControlledACBranch(;
        name = name, available = true,
        arc = arc, r = 0.0, x = 0.0001,
        rating = rating, rating_b = rating_b, input_basis = u"CU",
    )

    @test_logs (
        :warn,
        r"rating = 0\. A zero rating is treated as a real limit.*INFINITE_BOUND",
    ) match_mode =
        :any add_component!(sys, make_switch("zero", 0.0, nothing))
    @test_logs (:warn, r"rating_b = 0\..*leave rating_b as nothing") match_mode = :any add_component!(
        sys,
        make_switch("zero_b", 1.0, 0.0),
    )
    @test_logs min_level = Logging.Warn add_component!(sys, make_switch("rated", 1.0, 0.8))
    @test_logs min_level = Logging.Warn add_component!(
        sys,
        make_switch("unbounded", PSY.INFINITE_BOUND, nothing),
    )
end

@testset "Placeholder branches leave optional ratings unset" begin
    for T in (Line, DiscreteControlledACBranch)
        branch = T(nothing)
        @test get_rating(branch, u"CU") == 0.0
        @test isnothing(get_rating_b(branch, u"CU"))
        @test isnothing(get_rating_c(branch, u"CU"))
    end

    sys = System(100.0)
    bus_from = ACBus(
        1, "phfrom", true, ACBusTypes.REF, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    bus_to = ACBus(
        2, "phto", true, ACBusTypes.PQ, (min = 0.9, max = 1.05), 230,
        nothing, nothing,
    )
    add_component!(sys, bus_from)
    add_component!(sys, bus_to)
    arc = Arc(; from = bus_from, to = bus_to)
    add_component!(sys, arc)
    switch = DiscreteControlledACBranch(nothing)
    set_arc!(switch, arc)
    @test_logs (:warn, r"has rating = 0\. A zero rating") min_level = Logging.Warn add_component!(
        sys,
        switch,
    )
end

@testset "InterconnectingConverter DC voltage modes need a DC bus voltage_setpoint" begin
    dc_bus = DCBus(;
        input_basis = u"CU", number = 1, name = "dc1", available = true,
        voltage_limits = (min = 0.9, max = 1.1), base_voltage = 320.0,
    )
    ac_bus = ACBus(nothing)
    set_voltage_setpoint!(ac_bus, 1.0)
    converter(mode) = InterconnectingConverter(;
        name = "ipc", available = true, bus = ac_bus, dc_bus = dc_bus,
        rating = 1.0, active_power_limits = (min = -1.0, max = 1.0), base_power = 100.0,
        dc_control = mode, ac_control = VSCACControlModes.AC_VOLTAGE,
        input_basis = u"CU",
    )
    sys = System(100.0)
    for mode in (VSCDCControlModes.DC_VOLTAGE, VSCDCControlModes.DC_VOLTAGE_DROOP)
        @test_logs (:error, r"requires voltage_setpoint of dc_bus") match_mode = :any begin
            @test !PSY.validate_component_with_system(converter(mode), sys)
        end
    end
    @test PSY.validate_component_with_system(
        converter(VSCDCControlModes.UNDEFINED),
        sys,
    )
    add_component!(sys, dc_bus)
    set_voltage_setpoint!(dc_bus, 320.0 * u"kV")
    @test PSY.validate_component_with_system(
        converter(VSCDCControlModes.DC_VOLTAGE),
        sys,
    )
end

@testset "AC voltage modes need a regulated-bus voltage_setpoint" begin
    sys = System(100.0)
    bus_set(setpoint) = begin
        bus = ACBus(nothing)
        set_voltage_setpoint!(bus, setpoint)
        return bus
    end
    unset_bus = bus_set(nothing)
    set_bus = bus_set(1.02)
    msg = r"requires voltage_setpoint of regulated bus"

    condenser(bus, remote) = SynchronousCondenser(;
        name = "sc", available = true, bus = bus, remote_regulated_bus = remote,
        control_mode = SynchronousCondenserControlMode.VOLTAGE,
        rating = 0.2, reactive_power_limits = (min = -0.2, max = 0.2),
        reactive_power_setpoint = nothing, base_power = 100.0, input_basis = u"CU",
    )
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(condenser(unset_bus, nothing), sys)
    end
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(condenser(set_bus, unset_bus), sys)
    end
    @test PSY.validate_component_with_system(condenser(set_bus, nothing), sys)
    @test PSY.validate_component_with_system(condenser(unset_bus, set_bus), sys)

    converter(bus, remote) = InterconnectingConverter(;
        name = "ipc", available = true, bus = bus, remote_regulated_bus = remote,
        dc_bus = DCBus(nothing), rating = 1.0,
        active_power_limits = (min = -1.0, max = 1.0), base_power = 100.0,
        dc_control = VSCDCControlModes.UNDEFINED,
        ac_control = VSCACControlModes.AC_VOLTAGE, input_basis = u"CU",
    )
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(converter(unset_bus, nothing), sys)
    end
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(converter(set_bus, unset_bus), sys)
    end
    @test PSY.validate_component_with_system(converter(set_bus, nothing), sys)
    @test PSY.validate_component_with_system(converter(unset_bus, set_bus), sys)

    vsc(from, to, remote_from, remote_to, mode_from, mode_to, q = nothing) =
        TwoTerminalVSCLine(;
            name = "vsc", available = true, arc = Arc(; from = from, to = to), rating = 2.0,
            dc_control_from = VSCDCControlModes.DC_POWER,
            ac_control_from = mode_from,
            dc_control_to = VSCDCControlModes.DC_VOLTAGE,
            ac_control_to = mode_to,
            dc_power_setpoint_from = 0.1,
            dc_voltage_setpoint_to = 1.0,
            reactive_power_setpoint_from = q,
            reactive_power_setpoint_to = q,
            remote_regulated_bus_from = remote_from,
            remote_regulated_bus_to = remote_to,
            input_basis = u"CU",
        )
    AC_Q = VSCACControlModes.AC_REACTIVE_POWER
    AC_V = VSCACControlModes.AC_VOLTAGE
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(
            vsc(unset_bus, set_bus, nothing, nothing, AC_V, AC_V), sys)
    end
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(
            vsc(set_bus, unset_bus, nothing, nothing, AC_V, AC_V), sys)
    end
    @test_logs (:error, msg) match_mode = :any begin
        @test !PSY.validate_component_with_system(
            vsc(set_bus, set_bus, unset_bus, nothing, AC_V, AC_V), sys)
    end
    @test PSY.validate_component_with_system(
        vsc(set_bus, set_bus, nothing, nothing, AC_V, AC_V), sys)
    @test PSY.validate_component_with_system(
        vsc(unset_bus, set_bus, set_bus, nothing, AC_V, AC_V), sys)
    @test PSY.validate_component_with_system(
        vsc(unset_bus, unset_bus, nothing, nothing, AC_Q, AC_Q, 0.0), sys)
end
