@testset "Test Hydro Turbine constructors" begin
    turbine = HydroTurbine(; name = "TestTurbine",
        available = true,
        bus = ACBus(nothing),
        active_power_setpoint = 0.0,
        reactive_power_setpoint = 0.0,
        rating = 1,
        base_power = 100,
        active_power_limits = (min = 0, max = 1),
        reactive_power_limits = nothing,
        outflow_limits = nothing,
        powerhouse_elevation = 0.0,
        ramp_limits = nothing,
        time_limits = nothing,
        input_basis = u"CU",
    )

    set_powerhouse_elevation!(turbine, 10.0)
    @test get_powerhouse_elevation(turbine) == 10.0
end

@testset "Test Hydro Reservoir constructors and getters" begin
    reservoir = HydroReservoir(;
        name = "init",
        available = false,
        initial_level = 1.0,
        storage_level_limits = (min = 0.0, max = 1.0),
        spillage_limits = nothing,
        inflow = 0.0,
        outflow = 0.0,
        level_targets = 0.0,
        intake_elevation = 0.0,
        head_to_volume_factor = LinearFunctionData(0.0),
    )
    @test get_storage_level_limits(reservoir) == (min = 0.0, max = 1.0)
    @test get_initial_level(reservoir) == 1.0
    @test get_level_data_type(reservoir) == ReservoirDataType.USABLE_VOLUME
    @test get_inflow(reservoir) == 0.0
    @test get_outflow(reservoir) == 0.0
    @test get_intake_elevation(reservoir) == 0.0
    @test get_head_to_volume_factor(reservoir) == LinearFunctionData(0.0)
    @test get_evaporative_loss(reservoir) == 0.0
    set_intake_elevation!(reservoir, 10.0)
    @test get_intake_elevation(reservoir) == 10.0
end

@testset "Test Hydro Reservoir constructors and setters" begin
    reservoir = HydroReservoir(nothing)
    @test set_storage_level_limits!(reservoir, (min = 0.0, max = 0.0)) ==
          (min = 0.0, max = 0.0)
    @test set_level_data_type!(reservoir, ReservoirDataType.HEAD) == ReservoirDataType.HEAD
    @test set_inflow!(reservoir, 10.0) == 10.0
    @test set_outflow!(reservoir, 10.0) == 10.0
    @test get_evaporative_loss(reservoir) == 0.0
    @test set_evaporative_loss!(reservoir, 0.01) == 0.01
    @test get_evaporative_loss(reservoir) == 0.01
end

@testset "Test single `HydroTurbine` with single `HydroReservoir`" begin
    sys = System(100.0)

    bus = nodes5()[4]
    bus.name = "bus1"
    bus.number = 1
    add_component!(sys, bus)

    reservoir = HydroReservoir(nothing)
    add_component!(sys, reservoir)
    turbine = HydroTurbine(nothing)
    turbine.bus = bus
    add_component!(sys, turbine)
    set_downstream_turbine!(reservoir, turbine)

    @test !has_upstream_turbine(reservoir)
    @test has_downstream_turbine(reservoir)
    @test !has_upstream_turbine(reservoir, turbine)
    @test has_downstream_turbine(reservoir, turbine)
    @test length(get_components(HydroTurbine, sys)) == 1
    @test length(get_connected_head_reservoirs(sys, turbine)) == 1

    remove_turbine!(reservoir, turbine)
    @test_throws ArgumentError remove_turbine!(reservoir, turbine)
    @test !has_downstream_turbine(reservoir)
    @test !has_downstream_turbine(reservoir, turbine)
    @test length(get_connected_head_reservoirs(sys, turbine)) == 0

    remove_component!(sys, turbine)
    @test_throws ArgumentError get_connected_head_reservoirs(sys, turbine)
end

@testset "Test multiple `HydroTurbine` with single `HydroReservoir`" begin
    sys = System(100.0)

    bus = nodes5()[4]
    bus.name = "bus1"
    bus.number = 1
    add_component!(sys, bus)

    hydro_reservoir = HydroReservoir(nothing)
    add_component!(sys, hydro_reservoir)
    turbines = []
    for i in 1:5
        turbine = HydroTurbine(nothing)
        turbine.name = "Turbine" * string(i)
        turbine.bus = bus
        add_component!(sys, turbine)
        push!(turbines, turbine)
    end
    set_downstream_turbines!(hydro_reservoir, turbines)

    collected_turbines = collect(get_components(HydroTurbine, sys))
    @test length(turbines) == length(collected_turbines)
    @test !has_upstream_turbine(hydro_reservoir)
    @test has_downstream_turbine(hydro_reservoir)
    @test length(get_downstream_turbines(hydro_reservoir)) == 5
    @test isempty(get_upstream_turbines(hydro_reservoir))

    get_turbine_head_reservoirs_mapping(sys)
    @test length(get_connected_head_reservoirs(sys, turbines[1])) == 1

    remove_turbine!(hydro_reservoir, turbines[1])
    @test length(get_downstream_turbines(hydro_reservoir)) == 4
    clear_turbines!(hydro_reservoir)
    @test isempty(get_downstream_turbines(hydro_reservoir))
end

@testset "Test single `HydroTurbine` with multiple `HydroReservoir`" begin
    sys = System(100.0)

    bus = nodes5()[4]
    bus.name = "bus1"
    bus.number = 1
    add_component!(sys, bus)

    hydro_reservoir_01 = HydroReservoir(nothing)
    hydro_reservoir_02 = HydroReservoir(nothing)
    hydro_reservoir_02.name = "reservoir02"
    add_component!(sys, hydro_reservoir_01)
    add_component!(sys, hydro_reservoir_02)
    turbine = HydroTurbine(nothing)
    turbine.bus = bus
    add_component!(sys, turbine)
    set_downstream_turbine!(hydro_reservoir_01, turbine)
    set_downstream_turbine!(hydro_reservoir_02, turbine)
    @test length(get_connected_head_reservoirs(sys, turbine)) == 2
    @test isempty(get_connected_tail_reservoirs(sys, turbine))
end

@testset "Test hydro units reject a zero or out-of-range efficiency" begin
    sys = System(100.0)
    bus = nodes5()[4]
    add_component!(sys, bus)

    turbine = HydroTurbine(nothing)
    set_name!(turbine, "zero_efficiency_turbine")
    set_bus!(turbine, bus)
    set_efficiency!(turbine, 0.0)
    @test_logs(
        (:error, r"efficiency of 0.0"),
        match_mode = :any,
        @test_throws IS.InvalidValue add_component!(sys, turbine)
    )
    set_efficiency!(turbine, 0.9)
    add_component!(sys, turbine)
    @test get_efficiency(get_component(HydroTurbine, sys, "zero_efficiency_turbine")) == 0.9

    # A value zeroed after the addition is caught by the system-level check.
    set_efficiency!(turbine, 0.0)
    @test_logs(
        (:error, r"efficiency of 0.0"),
        match_mode = :any,
        @test_throws IS.InvalidValue PowerSystems.check_component(sys, turbine)
    )

    for (efficiency, label) in (
        ((turbine = 0.0, pump = 0.85), r"turbine efficiency of 0.0"),
        ((turbine = 0.9, pump = 0.0), r"pump efficiency of 0.0"),
    )
        pump_turbine = HydroPumpTurbine(nothing)
        set_name!(pump_turbine, "zero_efficiency_pump_turbine")
        set_bus!(pump_turbine, bus)
        set_efficiency!(pump_turbine, efficiency)
        @test_logs(
            (:error, label),
            match_mode = :any,
            @test_throws IS.InvalidValue add_component!(sys, pump_turbine)
        )
    end
    pump_turbine = HydroPumpTurbine(nothing)
    set_name!(pump_turbine, "pump_turbine")
    set_bus!(pump_turbine, bus)
    set_efficiency!(pump_turbine, (turbine = 0.9, pump = 0.85))
    @test_logs min_level = Logging.Warn add_component!(sys, pump_turbine)
    @test length(get_components(HydroPumpTurbine, sys)) == 1

    # Each mode is checked against the descriptor's [0, 1] range.
    for efficiency in (
        (turbine = 1.2, pump = 0.85),
        (turbine = 0.9, pump = 1.2),
        (turbine = -0.5, pump = 0.85),
        (turbine = 0.9, pump = -0.5),
    )
        out_of_range = HydroPumpTurbine(nothing)
        set_name!(out_of_range, "out_of_range_pump_turbine")
        set_bus!(out_of_range, bus)
        set_efficiency!(out_of_range, efficiency)
        @test_logs(
            (:error, r"Invalid range"),
            match_mode = :any,
            @test_throws IS.InvalidValue add_component!(sys, out_of_range)
        )
    end

    for efficiency in (1.2, -0.5)
        out_of_range = HydroTurbine(nothing)
        set_name!(out_of_range, "out_of_range_turbine")
        set_bus!(out_of_range, bus)
        set_efficiency!(out_of_range, efficiency)
        @test_logs(
            (:error, r"Invalid range"),
            match_mode = :any,
            @test_throws IS.InvalidValue add_component!(sys, out_of_range)
        )
    end
end
