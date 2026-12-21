@testset "OperationalPolicy category" begin
    @test OperationalPolicy <: PowerSystems.Component
    @test isabstracttype(OperationalPolicy)
    @test PowerSystems.get_members isa Function
end

@testset "TransmissionInterface is an OperationalPolicy" begin
    @test TransmissionInterface <: OperationalPolicy
    @test !(TransmissionInterface <: Service)
    @test Set(IS.get_all_concrete_subtypes(OperationalPolicy)) ==
          Set([TransmissionInterface])
    @test !hasfield(TransmissionInterface, :violation_penalty)
    @test isempty(get_branches(TransmissionInterface("bare", true, (min = 0.0, max = 1.0))))
end

@testset "TransmissionInterface members" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))[1:2]
    tx = TransmissionInterface(;
        name = "iface",
        available = true,
        active_power_flow_limits = (min = -10.0, max = 10.0),
        branches = lines,
        input_basis = u"CU",
    )
    @test get_branches(tx) == lines
    @test get_members(tx) == lines
    @test PowerSystems.supports_time_series(tx)
    @test PowerSystems.should_encode_as_id(Vector{Branch})
end

function _test_interface(name, branches)
    return TransmissionInterface(;
        name = name,
        available = true,
        active_power_flow_limits = (min = -10.0, max = 10.0),
        branches = branches,
        input_basis = u"CU",
    )
end

@testset "TransmissionInterface rule helpers" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    tx = _test_interface("rules", lines[1:2])
    @test isnothing(PowerSystems._check_direction_mapping(tx))
    set_direction_mapping!(tx, Dict(IS.get_id(lines[1]) => 1, IS.get_id(lines[2]) => -1))
    @test isnothing(PowerSystems._check_direction_mapping(tx))
    set_direction_mapping!(tx, Dict(IS.get_id(lines[3]) => 1))
    @test_throws ArgumentError PowerSystems._check_direction_mapping(tx)
    set_direction_mapping!(tx, Dict(IS.get_id(lines[1]) => 2))
    @test_throws ArgumentError PowerSystems._check_direction_mapping(tx)

    ai = AreaInterchange(; name = "interchange_a1_a2", available = true,
        scheduled_transfer = 0.0, from_area = get_component(Area, sys, "1"),
        to_area = get_component(Area, sys, "2"),
        flow_limits = (from_to = 100.0, to_from = 100.0), input_basis = u"CU")
    @test isnothing(PowerSystems._check_interface_branch_mix(tx, Branch[ai]))
    @test isnothing(PowerSystems._check_interface_branch_mix(tx, lines[1:2]))
    @test_throws ArgumentError PowerSystems._check_interface_branch_mix(
        tx,
        Branch[ai, lines[1]],
    )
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

@testset "TransmissionInterface AreaInterchange rule" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    area1 = get_component(Area, sys, "1")
    area2 = get_component(Area, sys, "2")
    area3 = get_component(Area, sys, "3")
    ai12 = AreaInterchange(; name = "interchange_a1_a2", available = true,
        scheduled_transfer = 0.0, from_area = area1, to_area = area2,
        flow_limits = (from_to = 100.0, to_from = 100.0), input_basis = u"CU")
    ai13 = AreaInterchange(; name = "interchange_a1_a3", available = true,
        scheduled_transfer = 0.0, from_area = area1, to_area = area3,
        flow_limits = (from_to = 100.0, to_from = 100.0), input_basis = u"CU")
    add_component!(sys, ai12)
    add_component!(sys, ai13)
    line = first(get_components(Line, sys))

    add_component!(sys, _test_interface("area_level", [ai12, ai13]))
    @test_throws ArgumentError add_component!(
        sys,
        _test_interface("mixed", [ai12, ai13, line]),
    )

    tx = get_component(TransmissionInterface, sys, "area_level")
    @test_throws ArgumentError add_member!(sys, tx, line)
    @test length(get_members(tx)) == 2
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

@testset "TransmissionInterface export rows" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    lines = collect(get_components(Line, sys))
    add_component!(sys, _test_interface("rows", lines[1:2]))
    doc =
        PSY.to_openapi(sys; time_series_storage_path = joinpath(mktempdir(), "sidecar.h5"))
    @test length(doc.service_associations) == 512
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

@testset "AreaInterchange interface round trip" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    area1 = get_component(Area, sys, "1")
    ai12 = AreaInterchange(; name = "ai12", available = true, scheduled_transfer = 0.0,
        from_area = area1, to_area = get_component(Area, sys, "2"),
        flow_limits = (from_to = 100.0, to_from = 100.0), input_basis = u"CU")
    ai13 = AreaInterchange(; name = "ai13", available = true, scheduled_transfer = 0.0,
        from_area = area1, to_area = get_component(Area, sys, "3"),
        flow_limits = (from_to = 100.0, to_from = 100.0), input_basis = u"CU")
    add_component!(sys, ai12)
    add_component!(sys, ai13)
    tx = _test_interface("area_level", [ai12, ai13])
    set_direction_mapping!(tx, Dict(IS.get_id(ai13) => -1))
    add_component!(sys, tx)
    sys2 = roundtrip_system(sys; form = :document)
    tx2 = get_component(TransmissionInterface, sys2, "area_level")
    @test Set(get_name.(get_members(tx2))) == Set(["ai12", "ai13"])
    @test get_direction_mapping(tx2) == Dict(IS.get_id(ai13) => -1)
end

@testset "A policy takes no CU time series" begin
    sys = PSB.build_system(PSITestSystems, "test_RTS_GMLC_sys")
    tx = _test_interface("ts", collect(get_components(Line, sys))[1:1])
    add_component!(sys, tx)
    stamps = range(DateTime("2020-01-01"); step = Hour(1), length = 3)
    ts = SingleTimeSeries("cu", TimeArray(stamps, [0.2, 0.4, 0.8]);
        quantity_kind = "active_power", per_unit_of = "base_power")
    @test_throws ArgumentError add_time_series!(sys, tx, ts)
    @test isnothing(PowerSystems._per_unit_of(tx, :ActivePower))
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
