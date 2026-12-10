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
        magnitude = 1.0,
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
    @test IS.resolve_ids_and_names(sys, System, ["1"]) == (Int[], ["1"])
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
    @test IS.resolve_ids_and_names(sys, ThreeWindingTransformer, ["t_winding_1"]) ==
          (Int[], ["t_winding_1"])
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

@testset "test_resolve_service_labels_have_no_ids" begin
    sys = PSB.build_system(PSITestSystems, "c_sys5_uc")
    @test IS.resolve_ids_and_names(sys, Reserve{ReserveUp}, ["r"]) == (Int[], ["r"])
end
