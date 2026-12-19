function _test_component_ids(sys, ::Type{T}, names) where {T}
    ids = Vector{Int}(undef, length(names))
    for (i, name) in enumerate(names)
        ids[i] = IS.get_id(get_component(T, sys, name))
    end
    return ids
end

function _test_bus(::Type{B}, number::Int, name::String) where {B <: Bus}
    return B(;
        input_basis = u"CU",
        number = number,
        name = name,
        available = true,
        voltage_limits = (min = 0.9, max = 1.1),
        base_voltage = 100.0,
    )
end

@testset "test_resolve_ids_and_names_by_name_and_bus_number" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5")
    names = sort(get_name.(get_components(ThermalStandard, sys)))
    (ids, labels) = IS.resolve_ids_and_names(sys, ThermalStandard, names)
    @test ids == _test_component_ids(sys, ThermalStandard, names)
    @test labels == names
    (bus_ids, bus_names) = IS.resolve_ids_and_names(sys, ACBus, ["1", "2"])
    @test bus_ids == [IS.get_id(get_bus(sys, 1)), IS.get_id(get_bus(sys, 2))]
    @test bus_names == [get_name(get_bus(sys, 1)), get_name(get_bus(sys, 2))]
end

@testset "test_resolve_ids_and_names_unresolved_labels" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5")
    thermal = first(get_components(ThermalStandard, sys))
    err = try
        IS.resolve_ids_and_names(
            sys, ThermalStandard, [get_name(thermal), "1_2_double_circuit"],
        )
    catch e
        e
    end
    @test err isa ArgumentError
    @test occursin("1_2_double_circuit", err.msg)
    @test occursin("ThermalStandard", err.msg)
    @test !occursin(get_name(thermal), err.msg)
    many = ["missing_$i" for i in 1:30]
    err = try
        IS.resolve_ids_and_names(sys, ThermalStandard, many)
    catch e
        e
    end
    @test occursin("missing_10", err.msg)
    @test !occursin("missing_11", err.msg)
    @test occursin("and 20 more", err.msg)
    @test_throws ArgumentError IS.resolve_ids_and_names(sys, ACBus, ["no_such_bus"])
end

@testset "test_resolve_bus_ids_errors_on_number_name_collision" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5")
    # "901" is the number of the first bus and the name of the second.
    add_component!(sys, _test_bus(DCBus, 901, "dc_a"))
    add_component!(sys, _test_bus(DCBus, 902, "901"))
    @test_throws ErrorException IS.resolve_ids_and_names(sys, DCBus, ["901"])
end

@testset "test_resolve_ids_errors_on_duplicate_names_across_concrete_types" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5")
    add_component!(sys, Area("dup_name", 0.0, 0.0, 0.0))
    add_component!(sys, LoadZone("dup_name", 0.0, 0.0))
    @test_throws ErrorException IS.resolve_ids_and_names(
        sys, AggregationTopology, ["dup_name"],
    )
    # A shared name that the labels do not ask for is not an error.
    area = Area("unique_area", 0.0, 0.0, 0.0)
    add_component!(sys, area)
    (ids, _) = IS.resolve_ids_and_names(sys, AggregationTopology, ["unique_area"])
    @test ids == [IS.get_id(area)]
    # A bus name shared by an ACBus and a DCBus under the abstract Bus type.
    name = get_name(first(get_components(ACBus, sys)))
    add_component!(sys, _test_bus(DCBus, 903, name))
    @test_throws ErrorException IS.resolve_ids_and_names(sys, Bus, [name])
end

@testset "test_resolve_service_labels_to_ids" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5_uc"; add_reserves = true)
    services = collect(get_components(Service, sys))
    T = typeof(first(services))
    names = [get_name(s) for s in get_components(T, sys)]
    (ids, labels) = IS.resolve_ids_and_names(sys, T, names)
    @test ids == [IS.get_id(get_component(T, sys, n)) for n in names]
    @test labels == names
end

@testset "test_resolve_ids_and_names_has_no_system_method" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5")
    @test_throws ArgumentError IS.resolve_ids_and_names(sys, System, ["1"])
end

function _test_system_with_three_winding_transformer()
    sys = System(100.0)
    buses = ACBus[]
    for (number, name) in ((1, "b1"), (2, "b2"), (3, "b3"), (901, "star"))
        bus = ACBus(nothing)
        set_name!(bus, name)
        set_number!(bus, number)
        set_base_voltage!(bus, 100.0)
        set_bustype!(bus, number == 1 ? ACBusTypes.REF : ACBusTypes.PQ)
        add_component!(sys, bus)
        push!(buses, bus)
    end
    arcs = [Arc(buses[i], buses[4]) for i in 1:3]
    foreach(a -> add_component!(sys, a), arcs)
    t3w = ThreeWindingTransformer(nothing)
    set_name!(t3w, "t3w")
    set_arc!(get_primary_circuit(t3w), arcs[1])
    set_arc!(get_secondary_circuit(t3w), arcs[2])
    set_arc!(get_tertiary_circuit(t3w), arcs[3])
    foreach(c -> set_available!(c, true), get_circuits(t3w))
    set_star_bus!(t3w, buses[4])
    add_component!(sys, t3w)
    return sys
end

@testset "test_resolve_three_winding_transformer_names_not_winding_labels" begin
    sys = _test_system_with_three_winding_transformer()
    t = only(get_components(ThreeWindingTransformer, sys))
    @test IS.resolve_ids_and_names(sys, ThreeWindingTransformer, [get_name(t)]) ==
          ([IS.get_id(t)], [get_name(t)])
    winding = "$(get_name(t))_winding_1"
    err = try
        IS.resolve_ids_and_names(sys, ThreeWindingTransformer, [winding])
    catch e
        e
    end
    @test err isa ArgumentError
    @test occursin(winding, err.msg)
end

@testset "test_resolve_outage_labels_to_ids" begin
    sys = deepcopy(PSB.build_system(PSITestSystems, "c_sys5"))
    line = first(get_components(Line, sys))
    outage = GeometricDistributionForcedOutage(;
        mean_time_to_recovery = 10.0,
        outage_transition_probability = 0.1,
    )
    add_supplemental_attribute!(sys, line, outage)
    label = string(IS.get_id(outage))
    @test IS.output_label(outage) == label
    @test IS.resolve_ids_and_names(sys, GeometricDistributionForcedOutage, [label]) ==
          ([IS.get_id(outage)], [label])
    @test_throws ArgumentError IS.resolve_ids_and_names(
        sys, GeometricDistributionForcedOutage, ["999999"],
    )
end

@testset "test_resolve_power_plant_labels_to_ids" begin
    sys = deepcopy(PSB.build_system(PSITestSystems, "c_sys5_re"))
    thermals = sort!(collect(get_components(ThermalStandard, sys)); by = get_name)
    coal = ThermalPowerPlant(; name = "coal")
    add_supplemental_attribute!(sys, thermals[1], coal; shaft_number = 1)
    @test IS.output_label(coal) == "coal"
    @test IS.resolve_ids_and_names(sys, ThermalPowerPlant, ["coal"]) ==
          ([IS.get_id(coal)], ["coal"])
    err = try
        IS.resolve_ids_and_names(sys, ThermalPowerPlant, ["coal", "no_such_plant"])
    catch e
        e
    end
    @test err isa ArgumentError
    @test occursin("no_such_plant", err.msg)
    @test occursin("plant name", err.msg)
    # A plant name shared by two plant types under the abstract PowerPlant type.
    wind = RenewablePowerPlant(; name = "coal")
    renewable = first(get_components(RenewableDispatch, sys))
    add_supplemental_attribute!(sys, renewable, wind, 1)
    @test_throws ErrorException IS.resolve_ids_and_names(sys, PowerPlant, ["coal"])
end
