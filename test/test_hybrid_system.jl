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
    @test Set(IS.get_id.(get_associated_components(sys, plant))) ==
          Set(IS.get_id.(members))
    # Members stay ordinary components of the system.
    for member in members
        @test PSY.is_attached(member, sys)
    end

    sys2 = roundtrip_system(sys)
    plant2 = only(get_supplemental_attributes(HybridPowerPlant, sys2))
    @test get_name(plant2) == "Test H"
    @test get_interconnection_rating(plant2) == 150.0
    @test get_interconnection_efficiency(plant2) == (in = 0.98, out = 0.97)
    @test length(get_associated_components(sys2, plant2)) == 4

    remove_supplemental_attribute!(sys, load, plant)
    @test !(IS.get_id(load) in IS.get_id.(get_associated_components(sys, plant)))
    @test_throws ArgumentError remove_supplemental_attribute!(sys, load, plant)

    remove_component!(sys, renewable)
    @test !(
        IS.get_id(renewable) in IS.get_id.(get_associated_components(sys, plant))
    )
end

@testset "HybridPowerPlant attach checks" begin
    sys, thermal = _sys_with_thermal()
    bus = get_bus(thermal)
    plant = HybridPowerPlant(; name = "H1", bus = bus)
    plant2 = HybridPowerPlant(; name = "H2", bus = bus)

    turbine = HydroTurbine(nothing)
    set_name!(turbine, "turbine")
    set_bus!(turbine, bus)
    add_component!(sys, turbine)
    @test_throws ArgumentError add_supplemental_attribute!(sys, turbine, plant)

    add_supplemental_attribute!(sys, thermal, plant)
    @test_throws ArgumentError add_supplemental_attribute!(sys, thermal, plant2)

    other_bus = ACBus(nothing)
    set_name!(other_bus, "not attached")
    detached_plant = HybridPowerPlant(; name = "H3", bus = other_bus)
    load = PowerLoad(nothing)
    set_name!(load, "load")
    set_bus!(load, bus)
    add_component!(sys, load)
    @test_throws ArgumentError add_supplemental_attribute!(sys, load, detached_plant)
end

@testset "HybridPowerPlant optional fields default to nothing" begin
    _, thermal = _sys_with_thermal()
    bus = get_bus(thermal)
    plant = HybridPowerPlant(; name = "bare", bus = bus)
    @test isnothing(get_operation_cost(plant))
    @test isnothing(get_interconnection_rating(plant))
    @test isnothing(get_interconnection_efficiency(plant))
end
