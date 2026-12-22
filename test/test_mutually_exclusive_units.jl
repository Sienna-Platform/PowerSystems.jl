@testset "MutuallyExclusiveUnits supplemental attribute" begin
    sys, thermal = _sys_with_thermal()
    bus = get_bus(thermal)
    multi_start = ThermalMultiStart(nothing)
    logical = LogicalGenerationUnit(nothing)
    load = PowerLoad(nothing)
    for (component, name) in ((multi_start, "multi"), (logical, "cc_1x1"), (load, "load"))
        set_name!(component, name)
        set_bus!(component, bus)
        add_component!(sys, component)
    end
    members = (thermal, multi_start, logical)
    member_names(system, set) = Set(get_name.(get_associated_components(system, set)))

    plant = MutuallyExclusiveUnits(; name = "plant")
    for member in members
        add_supplemental_attribute!(sys, member, plant)
    end
    # A unit can be in several sets.
    pair = MutuallyExclusiveUnits(; name = "pair")
    add_supplemental_attribute!(sys, thermal, pair)
    add_supplemental_attribute!(sys, logical, pair)

    @test get_name(plant) == "plant"
    @test member_names(sys, plant) == Set(get_name.(members))
    @test Set(get_name.(get_supplemental_attributes(MutuallyExclusiveUnits, thermal))) ==
          Set(["plant", "pair"])
    @test_throws ArgumentError add_supplemental_attribute!(sys, load, plant)
    @test !has_supplemental_attributes(load)

    # Output rows are written under the id of the set.
    @test IS.resolve_ids_and_names(sys, MutuallyExclusiveUnits, ["plant", "pair"]) ==
          (IS.get_id.([plant, pair]), ["plant", "pair"])
    @test_throws ArgumentError IS.resolve_ids_and_names(
        sys, MutuallyExclusiveUnits, ["no_such_set"])

    sys2 = roundtrip_system(sys)
    sets2 = Dict(
        get_name(set) => member_names(sys2, set) for
        set in get_supplemental_attributes(MutuallyExclusiveUnits, sys2)
    )
    @test sets2 == Dict(
        "plant" => Set(get_name.(members)),
        "pair" => Set(get_name.((thermal, logical))),
    )

    remove_supplemental_attribute!(sys, logical, plant)
    @test member_names(sys, plant) == Set(get_name.((thermal, multi_start)))
    @test member_names(sys, pair) == Set(get_name.((thermal, logical)))

    # The document import rejects an unsupported member too.
    IS.add_supplemental_attribute!(sys.data, load, plant)
    @test_throws ArgumentError roundtrip_system(sys)
end
