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
    @test_throws r"ai12.*NetInterchangeLimit" add_component!(
        sys, _test_interface("over_ai", [ai12]))
    tx = _test_interface("lines", [line])
    add_component!(sys, tx)
    @test_throws r"ai12.*NetInterchangeLimit" add_member!(sys, tx, ai12)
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

function _test_net_limit(name, areas)
    return NetInterchangeLimit(;
        name = name,
        available = true,
        active_power_flow_limits = (min = -110.4, max = 50.0),
        areas = areas,
        input_basis = u"CU",
    )
end

@testset "NetInterchangeLimit" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    area1 = get_component(Area, sys, "1")
    area2 = get_component(Area, sys, "2")
    limit = _test_net_limit("group", [area1, area2])
    add_component!(sys, limit)
    @test NetInterchangeLimit <: OperationalPolicy
    @test get_members(limit) == [area1, area2]
    @test get_active_power_flow_limits(limit, u"MW") == (min = -11040.0, max = 5000.0)
    @test PowerSystems.should_encode_as_id(Vector{Area})

    @test_throws ArgumentError add_component!(sys, _test_net_limit("empty", Area[]))
    @test_throws ArgumentError add_component!(sys, _test_net_limit("twice", [area1, area1]))
    @test_throws ArgumentError add_component!(
        sys, _test_net_limit("stranger", [Area(; name = "x", input_basis = u"CU")]))
    @test length(get_components(NetInterchangeLimit, sys)) == 1

    @test_throws ArgumentError remove_component!(sys, area1)
    remove_component!(sys, limit)
    @test isempty(get_components(NetInterchangeLimit, sys))
end

@testset "NetInterchangeLimit round trip" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    areas = [get_component(Area, sys, "1"), get_component(Area, sys, "3")]
    limit = _test_net_limit("group", areas)
    add_component!(sys, limit)
    sys2 = roundtrip_system(sys; form = :document)
    limit2 = get_component(NetInterchangeLimit, sys2, "group")
    @test Set(get_name.(get_areas(limit2))) == Set(["1", "3"])
    @test get_active_power_flow_limits(limit2, u"SU") == (min = -110.4, max = 50.0)

    refs = PSY.OpenAPIRefs(100.0)
    for (i, component) in enumerate([areas; limit])
        refs[i] = component
    end
    for (units, scale) in ((CU, 1.0), (NU, 100.0))
        po = PSY.to_openapi(limit, refs, units)
        @test po.area_ids == [1, 2]
        @test po.active_power_flow_limits.min ≈ -110.4 * scale
        back = PSY.from_openapi(po, refs)
        @test get_areas(back) == areas
        @test get_active_power_flow_limits(back, u"CU").min ≈ -110.4
        @test get_active_power_flow_limits(back, u"CU").max ≈ 50.0
    end
end

@testset "NetInterchangeLimit with one side" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    areas = [get_component(Area, sys, "1")]
    cases = Dict(
        "import" => (min = -110.4, max = Inf),
        "export" => (min = -Inf, max = 50.0),
        "open" => (min = -Inf, max = Inf),
    )
    for (name, limits) in cases
        limit = _test_net_limit(name, areas)
        add_component!(sys, limit)
        set_active_power_flow_limits!(limit, map(x -> x * u"SU", limits))
    end
    refs = PSY.OpenAPIRefs(100.0)
    refs[1] = first(areas)
    refs[2] = get_component(NetInterchangeLimit, sys, "import")
    for units in (CU, NU)
        po = PSY.to_openapi(refs[2], refs, units)
        @test po.active_power_flow_limits.max === PSY.IC.ABSENT
        restored = roundtrip_system(sys; form = :document, units = units)
        for (name, limits) in cases
            limit = get_component(NetInterchangeLimit, restored, name)
            limits2 = get_active_power_flow_limits(limit, u"SU")
            @test limits2.min ≈ limits.min
            @test limits2.max ≈ limits.max
        end
    end
end

@testset "NetInterchangeLimit subsystems" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    area1 = get_component(Area, sys, "1")
    limit = _test_net_limit("group", [area1, get_component(Area, sys, "2")])
    add_component!(sys, limit)
    add_subsystem!(sys, "s1")
    add_subsystem!(sys, "s2")
    for area in get_areas(limit)
        add_component_to_subsystem!(sys, "s1", area)
    end
    add_component_to_subsystem!(sys, "s1", limit)
    # An area can be in more subsystems than the limit, but not in fewer.
    add_component_to_subsystem!(sys, "s2", area1)
    @test isnothing(PowerSystems.check_subsystems(sys, limit))
    add_component_to_subsystem!(sys, "s2", limit)
    @test_throws IS.InvalidValue PowerSystems.check_subsystems(sys, limit)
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

@testset "The export rejects a NetInterchangeLimit that the import cannot read" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    area = get_component(Area, sys, "1")
    limit = NetInterchangeLimit(;
        name = "bad_limits",
        available = true,
        active_power_flow_limits = (min = Inf, max = Inf),
        areas = [area],
        input_basis = u"CU",
    )
    add_component!(sys, limit)
    path = joinpath(mktempdir(), "case.json")
    @test_throws r"bad_limits has the flow limits" to_file(sys, path)
    set_active_power_flow_limits!(limit, (min = -1.0 * u"SU", max = -Inf * u"SU"))
    @test_throws r"bad_limits has the flow limits" to_file(sys, path)
    set_active_power_flow_limits!(limit, (min = NaN * u"SU", max = 1.0 * u"SU"))
    @test_throws r"bad_limits has the flow limits" to_file(sys, path)
    set_active_power_flow_limits!(limit, (min = -1.0 * u"SU", max = 1.0 * u"SU"))
    set_areas!(limit, Area[])
    @test_throws r"bad_limits has no areas" to_file(sys, path)
    set_areas!(limit, [area, area])
    @test_throws r"bad_limits lists an area more than once" to_file(sys, path)
end
