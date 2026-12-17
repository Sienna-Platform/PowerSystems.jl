@testset "HybridPowerPlant attribute" begin
    sys, thermal = _sys_with_thermal()
    bus = get_bus(thermal)
    load = PowerLoad(nothing)
    renewable = RenewableDispatch(nothing)
    storage = EnergyReservoirStorage(nothing)
    for (member, name) in ((load, "load"), (renewable, "ren"), (storage, "storage"))
        set_name!(member, name)
        set_bus!(member, bus)
        add_component!(sys, member)
    end
    members = (thermal, load, storage, renewable)

    plant = HybridPowerPlant(;
        name = "Test H",
        bus = get_bus(thermal),
        operation_cost = MarketBidCost(nothing),
        interconnection_rating = 150.0,
        input_active_power_limits = (min = 0.0, max = 50.0),
        output_active_power_limits = (min = 0.0, max = 120.0),
        reactive_power_limits = (min = -30.0, max = 30.0),
        interconnection_efficiency = (in = 0.98, out = 0.97),
    )
    add_supplemental_attribute!(sys, thermal, plant)
    @test_throws ArgumentError add_supplemental_attribute!(sys, thermal, plant)
    for member in (load, storage, renewable)
        add_supplemental_attribute!(sys, member, plant)
    end

    @test get_name(plant) == "Test H"
    @test get_interconnection_rating(plant) == 150.0
    @test get_interconnection_efficiency(plant) == (in = 0.98, out = 0.97)
    @test sort(get_pcc_map(plant)[1]) == sort([IS.get_id(c) for c in members])
    @test Set(IS.get_id.(get_components_in_pcc(sys, plant, 1))) ==
          Set(IS.get_id.(members))
    @test_throws ArgumentError get_components_in_pcc(sys, plant, 2)
    # Members stay ordinary components of the system.
    for member in members
        @test PSY.is_attached(member, sys)
    end

    plant2 = only(get_supplemental_attributes(HybridPowerPlant, roundtrip_system(sys)))
    @test get_name(plant2) == "Test H"
    @test get_interconnection_rating(plant2) == 150.0
    @test get_interconnection_efficiency(plant2) == (in = 0.98, out = 0.97)
    @test length(get_pcc_map(plant2)[1]) == 4

    remove_supplemental_attribute!(sys, load, plant)
    @test !(IS.get_id(load) in get_pcc_map(plant)[1])
    @test_throws ArgumentError remove_supplemental_attribute!(sys, load, plant)

    remove_component!(sys, renewable)
    @test !(IS.get_id(renewable) in get_pcc_map(plant)[1])
end

@testset "HybridPowerPlant optional fields default to nothing" begin
    _, thermal = _sys_with_thermal()
    bus = get_bus(thermal)
    plant = HybridPowerPlant(; name = "bare", bus = bus)
    @test isnothing(get_operation_cost(plant))
    @test isnothing(get_interconnection_rating(plant))
    @test isnothing(get_interconnection_efficiency(plant))
    @test isempty(get_pcc_map(plant))
end
