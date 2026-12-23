function _test_interface(name, branches)
    return TransmissionInterface(;
        name = name,
        available = true,
        active_power_flow_limits = (min = -10.0, max = 10.0),
        branches = branches,
        input_basis = u"CU",
    )
end

function _test_interchange!(sys, name, from, to)
    interchange = AreaInterchange(;
        name = name,
        available = true,
        scheduled_transfer = 0.0,
        from_area = get_component(Area, sys, from),
        to_area = get_component(Area, sys, to),
        flow_limits = (from_to = 100.0, to_from = 100.0),
        input_basis = u"CU",
    )
    add_component!(sys, interchange)
    return interchange
end

@testset "TransmissionInterface membership on addition" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    xfr = collect(get_components(TwoWindingTransformer, sys))
    hvdc = collect(get_components(TwoTerminalGenericHVDCLine, sys))

    tx1 = _test_interface("foo1", lines[1:2])
    tx2 = _test_interface("foo2", vcat(lines[10:14], hvdc))
    tx3 = _test_interface("foo3", [lines[1:2]; xfr[1:2]])
    for tx in (tx1, tx2, tx3)
        add_component!(sys, tx)
    end
    @test length(get_components(OperationalPolicy, sys)) == 3
    @test Set(get_name.(get_members(tx2))) == Set(get_name.(vcat(lines[10:14], hvdc)))
    @test all(br -> isempty(get_services(br)), get_members(tx1))

    other = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    foreign = first(get_components(Line, other))
    @test_throws ArgumentError add_component!(sys, _test_interface("bad", [foreign]))
    @test !has_component(sys, TransmissionInterface, "bad")
end

@testset "direction_mapping must name members by id" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    good = _test_interface("good", lines[1:2])
    set_direction_mapping!(good, Dict(IS.get_id(lines[1]) => 1, IS.get_id(lines[2]) => -1))
    add_component!(sys, good)
    @test has_component(sys, TransmissionInterface, "good")

    stranger = _test_interface("stranger", lines[1:2])
    set_direction_mapping!(stranger, Dict(IS.get_id(lines[3]) => 1))
    @test_throws ArgumentError add_component!(sys, stranger)
    @test !has_component(sys, TransmissionInterface, "stranger")

    bad_sign = _test_interface("bad_sign", lines[1:2])
    set_direction_mapping!(bad_sign, Dict(IS.get_id(lines[1]) => 2))
    @test_throws ArgumentError add_component!(sys, bad_sign)
end

@testset "add_member!" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("grow", lines[1:1])
    add_component!(sys, tx)
    add_member!(sys, tx, lines[2])
    @test get_members(tx) == lines[1:2]
    @test_throws ArgumentError add_member!(sys, tx, lines[2])
    @test length(get_members(tx)) == 2

    other = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    @test_throws ArgumentError add_member!(sys, tx, first(get_components(Line, other)))
    detached = _test_interface("detached", Branch[])
    @test_throws ArgumentError add_member!(sys, detached, lines[3])
end

@testset "remove_member!" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("tx", lines[1:2])
    set_direction_mapping!(tx, Dict(IS.get_id(lines[1]) => -1, IS.get_id(lines[2]) => 1))
    add_component!(sys, tx)
    remove_member!(sys, tx, lines[1])
    @test get_members(tx) == [lines[2]]
    @test get_direction_mapping(tx) == Dict(IS.get_id(lines[2]) => 1)
    @test_throws r"not a member" remove_member!(sys, tx, lines[1])
    @test_throws ArgumentError remove_member!(
        sys,
        _test_interface("d", lines[1:2]),
        lines[1],
    )
    remove_component!(sys, lines[1])
    @test !has_component(sys, Line, get_name(lines[1]))
end

@testset "Member branch removal" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("guard", lines[1:2])
    add_component!(sys, tx)
    @test_throws ArgumentError remove_component!(sys, lines[1])
    @test has_component(sys, Line, get_name(lines[1]))
    @test get_members(tx) == lines[1:2]

    remove_component!(sys, lines[5])
    @test !has_component(sys, Line, get_name(lines[5]))

    remove_component!(sys, tx)
    @test !has_component(sys, TransmissionInterface, "guard")
    remove_component!(sys, lines[1])
    @test !has_component(sys, Line, get_name(lines[1]))
end

@testset "Policy subsystem consistency" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    line = first(get_components(Line, sys))
    tx = _test_interface("sub", [line])
    add_component!(sys, tx)
    add_subsystem!(sys, "s1")
    add_component_to_subsystem!(sys, "s1", tx)
    @test_throws IS.InvalidValue PowerSystems._check_policy_member_consistency(sys, tx)
    add_component_to_subsystem!(sys, "s1", line)
    @test isnothing(PowerSystems._check_policy_member_consistency(sys, tx))
end

@testset "from_subsystem drops a policy and its members" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("drop", lines[1:2])
    add_component!(sys, tx)
    excluded = Set(IS.get_id.([lines[1], lines[2], tx]))
    add_subsystem!(sys, "s1")
    for c in get_components(PowerSystems.Component, sys)
        if !(IS.get_id(c) in excluded)
            add_component_to_subsystem!(sys, "s1", c)
        end
    end
    sys2 = from_subsystem(sys, "s1"; runchecks = false)
    @test isempty(get_components(TransmissionInterface, sys2))
    @test length(get_components(Line, sys2)) == length(lines) - 2
end

@testset "TransmissionInterface document round trip" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    xfr = collect(get_components(TwoWindingTransformer, sys))
    hvdc = collect(get_components(TwoTerminalGenericHVDCLine, sys))
    members = Dict(
        "foo1" => lines[1:2],
        "foo2" => vcat(lines[10:14], hvdc),
        "foo3" => [lines[1:2]; xfr[1:2]],
    )
    for (name, branches) in members
        tx = _test_interface(name, branches)
        set_direction_mapping!(tx, Dict(IS.get_id(branches[1]) => -1))
        add_component!(sys, tx)
    end

    for form in (:directory, :document, :archive)
        sys2 = roundtrip_system(sys; form = form)
        @test length(get_components(TransmissionInterface, sys2)) == 3
        for (name, branches) in members
            tx2 = get_component(TransmissionInterface, sys2, name)
            @test Set((typeof(b), get_name(b)) for b in get_members(tx2)) ==
                  Set((typeof(b), get_name(b)) for b in branches)
            @test get_direction_mapping(tx2) == Dict(IS.get_id(branches[1]) => -1)
            @test all(br -> isempty(get_services(br)), get_members(tx2))
        end
    end
end

@testset "TransmissionInterface round trip with same-named members" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    line = first(get_components(Line, sys))
    xfr = first(get_components(TwoWindingTransformer, sys))
    shared = "shared_name"
    set_name!(sys, line, shared)
    set_name!(sys, xfr, shared)
    add_component!(sys, _test_interface("dup", Branch[line, xfr]))
    sys2 = roundtrip_system(sys)
    tx2 = get_component(TransmissionInterface, sys2, "dup")
    @test Set(typeof.(get_members(tx2))) == Set([Line, TwoWindingTransformer])
end

@testset "direction_mapping is keyed by member id" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    line = first(get_components(Line, sys))
    xfr = first(get_components(TwoWindingTransformer, sys))
    set_name!(sys, xfr, get_name(line))
    tx = _test_interface("by_id", Branch[line, xfr])
    set_direction_mapping!(tx, Dict(IS.get_id(line) => -1, IS.get_id(xfr) => 1))
    add_component!(sys, tx)
    set_name!(sys, line, "renamed_line")
    @test get_direction_mapping(tx) == Dict(IS.get_id(line) => -1, IS.get_id(xfr) => 1)
    sys2 = roundtrip_system(sys; form = :document)
    tx2 = get_component(TransmissionInterface, sys2, "by_id")
    @test get_direction_mapping(tx2) == Dict(IS.get_id(line) => -1, IS.get_id(xfr) => 1)
end

@testset "A member listed twice is rejected" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    line = first(get_components(Line, sys))
    @test_throws ArgumentError add_component!(sys, _test_interface("dup", [line, line]))
    @test !has_component(sys, TransmissionInterface, "dup")
end

@testset "A policy takes no CU time series" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    tx = _test_interface("ts", collect(get_components(Line, sys))[1:1])
    add_component!(sys, tx)
    stamps = range(DateTime("2020-01-01"); step = Hour(1), length = 3)
    ts = SingleTimeSeries("cu", TimeArray(stamps, [0.2, 0.4, 0.8]);
        quantity_kind = "active_power", per_unit_of = "base_power")
    @test_throws ArgumentError add_time_series!(sys, tx, ts)
end

@testset "add_member! checks subsystems" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("sub_add", Branch[])
    add_component!(sys, tx)
    add_subsystem!(sys, "A")
    add_subsystem!(sys, "B")
    add_component_to_subsystem!(sys, "A", tx)
    add_component_to_subsystem!(sys, "B", lines[5])
    @test_throws IS.InvalidValue add_member!(sys, tx, lines[5])
    @test isempty(get_members(tx))
end

@testset "from_subsystem keeps component ids" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    line = first(get_components(Line, sys))
    add_subsystem!(sys, "s1")
    for c in get_components(PowerSystems.Component, sys)
        add_component_to_subsystem!(sys, "s1", c)
    end
    sys2 = from_subsystem(sys, "s1"; runchecks = false)
    @test IS.get_id(get_component(Line, sys2, get_name(line))) == IS.get_id(line)
    @test PowerSystems.get_system_uuid(sys2) != PowerSystems.get_system_uuid(sys)
end

@testset "A member id cannot change" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("fixed_ids", lines[1:1])
    set_direction_mapping!(tx, Dict(IS.get_id(lines[1]) => -1))
    add_component!(sys, tx)
    old_id = IS.get_id(lines[1])
    @test_throws ArgumentError IS.assign_new_id!(sys, lines[1])
    @test IS.get_id(lines[1]) == old_id
    @test get_direction_mapping(tx) == Dict(old_id => -1)
    other_id = IS.get_id(lines[2])
    IS.assign_new_id!(sys, lines[2])
    @test IS.get_id(lines[2]) != other_id
end

@testset "direction_mapping names on the wire" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("wire", lines[1:2])
    @test PowerSystems._direction_mapping_from_names(tx, Dict(get_name(lines[1]) => -1)) ==
          Dict(IS.get_id(lines[1]) => -1)
    @test_throws ArgumentError PowerSystems._direction_mapping_from_names(
        tx,
        Dict("no_such_branch" => 1),
    )
end

@testset "Shared member names cannot be written" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    line = first(get_components(Line, sys))
    xfr = first(get_components(TwoWindingTransformer, sys))
    set_name!(sys, xfr, get_name(line))
    tx = _test_interface("shared", Branch[line, xfr])
    set_direction_mapping!(tx, Dict(IS.get_id(line) => -1))
    add_component!(sys, tx)
    @test_throws ArgumentError PowerSystems._direction_mapping_to_names(tx)
end

@testset "An interface does not hold an AreaInterchange" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    ai12 = _test_interchange!(sys, "ai12", "1", "2")
    line = first(get_components(Line, sys))
    @test_throws r"cannot hold.*ai12" add_component!(
        sys, _test_interface("over_ai", [ai12]))
    tx = _test_interface("lines", [line])
    add_component!(sys, tx)
    @test_throws r"cannot hold.*ai12" add_member!(sys, tx, ai12)
    @test get_members(tx) == [line]
end

@testset "An outage does not monitor an AreaInterchange" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    ai12 = _test_interchange!(sys, "ai12", "1", "2")
    line = first(get_components(Line, sys))
    @test_throws r"cannot monitor.*ai12" FixedForcedOutage(;
        outage_status = 1.0,
        monitored_components = [ai12],
    )
    outage = FixedForcedOutage(;
        outage_status = 1.0,
        monitored_components = [IS.get_id(ai12)],
    )
    @test_throws r"cannot monitor.*ai12" add_supplemental_attribute!(sys, line, outage)
    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = ai12
    refs[2] = line
    @test PSY._monitored_component_uuids(refs, [2]) == [IS.get_id(line)]
    @test_throws r"cannot monitor.*ai12" PSY._monitored_component_uuids(refs, [1])
end

@testset "A rejected item does not change the monitored set" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    ai12 = _test_interchange!(sys, "ai12", "1", "2")
    lines = collect(get_components(Line, sys))
    outage = FixedForcedOutage(; outage_status = 1.0, monitored_components = lines[1:2])
    expected = Set(IS.get_id.(lines[1:2]))
    @test_throws r"cannot monitor.*ai12" set_monitored_components!(outage, [lines[3], ai12])
    @test get_monitored_components(outage) == expected
    @test_throws r"cannot monitor.*ai12" add_monitored_components!(outage, [lines[3], ai12])
    @test get_monitored_components(outage) == expected
    set_monitored_components!(outage, get_monitored_components(outage))
    @test get_monitored_components(outage) == expected
    remove_monitored_component!(outage, ai12)
    @test get_monitored_components(outage) == expected
end

@testset "A blocked removal removes nothing" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    add_component!(sys, _test_interface("tx", [last(lines)]))
    count_before = length(lines)
    @test_throws r"member of.*tx" remove_components!(sys, Line)
    @test length(get_components(Line, sys)) == count_before
    @test_throws r"member of.*tx" remove_components!(x -> true, sys, Line)
    @test length(get_components(Line, sys)) == count_before
end

@testset "A subsystem filter with a member outside removes nothing" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("tx", lines[1:2])
    add_component!(sys, tx)
    add_subsystem!(sys, "sub")
    add_component_to_subsystem!(sys, "sub", tx)
    add_component_to_subsystem!(sys, "sub", lines[1])
    count_before = length(collect(iterate_components(sys)))
    @test_throws r"member of.*tx" PSY.filter_components_by_subsystem!(
        sys, "sub"; runchecks = false)
    @test length(collect(iterate_components(sys))) == count_before
end

# A thermal, a multi-start and a logical unit, and a load, which cannot be a member.
function _sys_with_exclusive_candidates()
    sys, thermal = _sys_with_thermal()
    multi_start = ThermalMultiStart(nothing)
    logical = LogicalGenerationUnit(nothing)
    load = PowerLoad(nothing)
    for (component, name) in ((multi_start, "multi"), (logical, "cc_1x1"), (load, "load"))
        set_name!(component, name)
        set_bus!(component, get_bus(thermal))
        add_component!(sys, component)
    end
    return sys, (thermal, multi_start, logical), load
end

_exclusive_set(name, members) =
    MutuallyExclusiveUnits(; name, available = true, members)

@testset "MutuallyExclusiveUnits" begin
    sys, units, load = _sys_with_exclusive_candidates()
    thermal, _, logical = units
    plant = _exclusive_set("plant", collect(units))
    add_component!(sys, plant)
    # A unit can be in several sets.
    pair = _exclusive_set("pair", [thermal, logical])
    add_component!(sys, pair)
    @test get_members(plant) == collect(units)
    @test [PowerSystems.has_member(pair, unit) for unit in units] == [true, false, true]
    @test !supports_time_series(plant)
    @test PowerSystems.should_encode_as_id(Vector{StaticInjection})

    for (reason, bad) in (
        "has no units" => StaticInjection[],
        "more than once" => [thermal, thermal],
        "cannot hold.*load" => [thermal, load],
        "not attached" => [ThermalStandard(nothing)],
    )
        @test_throws Regex(reason) add_component!(sys, _exclusive_set("bad", bad))
    end
    @test_throws ArgumentError add_component!(sys, _exclusive_set("plant", [thermal]))
    @test length(get_components(MutuallyExclusiveUnits, sys)) == 2

    # Output rows are written under the id of the set.
    @test IS.resolve_ids_and_names(sys, MutuallyExclusiveUnits, ["plant", "pair"]) ==
          (IS.get_id.([plant, pair]), ["plant", "pair"])
    @test_throws ArgumentError IS.resolve_ids_and_names(
        sys, MutuallyExclusiveUnits, ["no_such_set"])
end

@testset "MutuallyExclusiveUnits member removal" begin
    sys, units, load = _sys_with_exclusive_candidates()
    add_component!(sys, _exclusive_set("plant", collect(units)))
    for unit in units
        @test_throws r"while it is a member" remove_component!(sys, unit)
        @test_throws r"while it is a member" remove_component!(
            typeof(unit), sys, get_name(unit))
        @test_throws r"while it is a member" remove_components!(sys, typeof(unit))
    end
    remove_component!(sys, load)
    @test length(get_components(StaticInjection, sys)) == 3

    remove_component!(MutuallyExclusiveUnits, sys, "plant")
    remove_component!(sys, first(units))
    @test length(get_components(StaticInjection, sys)) == 2
end

@testset "MutuallyExclusiveUnits round trip" begin
    sys, units, load = _sys_with_exclusive_candidates()
    plant = _exclusive_set("plant", collect(units))
    pair = _exclusive_set("pair", [units[1], units[3]])
    set_available!(pair, false)
    get_ext(plant)["note"] = "cc"
    add_component!(sys, plant)
    add_component!(sys, pair)
    for form in (:directory, :document, :archive)
        sys2 = roundtrip_system(sys; form = form)
        plant2 = get_component(MutuallyExclusiveUnits, sys2, "plant")
        pair2 = get_component(MutuallyExclusiveUnits, sys2, "pair")
        @test get_name.(get_members(plant2)) == get_name.(get_members(plant))
        @test get_name.(get_members(pair2)) == get_name.(get_members(pair))
        @test get_available(plant2) && !get_available(pair2)
        @test get_ext(plant2)["note"] == "cc"
        @test first(get_members(plant2)) ===
              get_component(ThermalStandard, sys2, get_name(units[1]))
    end

    # The document import checks the members too.
    push!(get_members(plant), load)
    @test_throws r"cannot hold.*load" roundtrip_system(sys)
end

@testset "MutuallyExclusiveUnits subsystems" begin
    sys, units, _ = _sys_with_exclusive_candidates()
    set = _exclusive_set("plant", collect(units))
    add_component!(sys, set)
    add_subsystem!(sys, "s1")
    add_component_to_subsystem!(sys, "s1", set)
    @test_throws IS.InvalidValue PowerSystems.check_subsystems(sys, set)
    foreach(unit -> add_component_to_subsystem!(sys, "s1", unit), units)
    @test isnothing(PowerSystems.check_subsystems(sys, set))

    # A derived system without the set and its units. Two subsystems need two buses.
    bus = ACBus(; number = 2, name = "b2", available = true, bustype = ACBusTypes.PQ,
        voltage_limits = (min = 0.9, max = 1.1), base_voltage = 138.0,
        input_basis = u"CU")
    add_component!(sys, bus)
    add_subsystem!(sys, "s2")
    for topology in get_components(Topology, sys)
        add_component_to_subsystem!(sys, "s2", topology)
    end
    sys2 = from_subsystem(sys, "s2"; runchecks = false)
    @test isempty(get_components(MutuallyExclusiveUnits, sys2))
    @test isempty(get_components(StaticInjection, sys2))
end
