nodes_OMIB = [
    ACBus(
        1, #number
        "Bus 1", #Name
        true, #available
        "REF", #BusType (REF, PV, PQ)
        (min = 0.94, max = 1.06), #Voltage limits in pu
        69,
        nothing,
        nothing,
    ), #Base voltage in kV
    ACBus(2, "Bus 2", true, "PV", (min = 0.94, max = 1.06), 69, nothing, nothing),
]

static_gen = ThermalStandard(;
    name = "TestGen",
    available = true,
    status = OperationalStates.ONLINE,
    bus = nodes_OMIB[2],
    active_power_setpoint = 0.40,
    reactive_power_setpoint = 0.010,
    rating = 0.5,
    prime_mover_type = PrimeMovers.ST,
    fuel = ThermalFuels.COAL,
    active_power_limits = (min = 0.0, max = 0.40),
    reactive_power_limits = (min = -0.30, max = 0.30),
    time_limits = nothing,
    ramp_limits = nothing,
    operation_cost = ThermalGenerationCost(
        CostCurve(LinearCurve(1400.0)),
        0.0,
        4.0,
        2.0,
    ),
    base_power = 1.0,
    input_basis = u"CU",
)

branch_OMIB = [
    Line(
        "Line1", #name
        true, #available
        Arc(; from = nodes_OMIB[1], to = nodes_OMIB[2]), #Connection between buses
        0.01, #resistance in pu
        0.05, #reactance in pu
        (from = 0.0, to = 0.0), #susceptance in pu
        1.14, #rate in MW
        1.04,
    ),
]  #angle limits (-min and max)

@testset "Dynamic Machines" begin
    Basic = BaseMachine(; R = 0.0, Xd_p = 0.2995, eq_p = 1.05)

    GENROU = RoundRotorQuadratic(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_p = 0.06,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.646,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )

    GENROE = RoundRotorExponential(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_p = 0.06,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.646,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )

    GENSAL = SalientPoleQuadratic(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )

    GENSAE = SalientPoleExponential(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )

    oneDoneQ = OneDOneQMachine(;
        R = 0.0,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.04,
        Td0_p = 7.4,
        Tq0_p = 0.033,
    )

    SauerPai = SauerPaiMachine(;
        R = 0.0,
        Xd = 0.920,
        Xq = 0.130,
        Xd_p = 0.300,
        Xq_p = 0.228,
        Xd_pp = 0.220,
        Xq_pp = 0.290,
        Xl = 0.1,
        Td0_p = 5.2,
        Tq0_p = 0.85,
        Td0_pp = 0.029,
        Tq0_pp = 0.034,
    )

    AndersonFouad = AndersonFouadMachine(;
        R = 0.0,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.646,
        Xd_pp = 0.23,
        Xq_pp = 0.4,
        Td0_p = 7.4,
        Tq0_p = 0.01, #Data not available in Milano: Used 0.01
        Td0_pp = 0.03,
        Tq0_pp = 0.033,
    )

    KundurMachine = SimpleFullMachine(;
        R = 0.003, #Example 3.1 and 4.1 of Kundur
        R_f = 0.0006,
        R_1d = 0.0284, #RD in Machowski
        R_1q = 0.0062, #RQ on Machowski
        L_d = 1.81,
        L_q = 1.76,
        L_ad = 1.66, #k*M_f or k*M_D in Machowski
        L_aq = 1.61, #k*M_Q in Machowski
        L_f1d = 1.66, #L_fD in Machowski. Assumed to be equal to L_ad
        L_ff = 1.825,
        L_1d = 0.1713, #L_D in Machowski
        L_1q = 0.7525, #L_Q in Machowski
    )

    KundurFullMachine = FullMachine(;
        R = 0.003, #Example 3.1 and 4.1 of Kundur
        R_f = 0.0006,
        R_1d = 0.0284, #RD in Machowski
        R_1q = 0.0062, #RQ on Machowski
        L_d = 1.81,
        L_q = 1.76,
        L_ad = 1.66, #k*M_f or k*M_D in Machowski
        L_aq = 1.61, #k*M_Q in Machowski
        L_f1d = 1.66, #L_fD in Machowski. Assumed to be equal to L_ad
        L_ff = 1.825,
        L_1d = 0.1713, #L_D in Machowski
        L_1q = 0.7525, #L_Q in Machowski
    )

    Mach2_benchmark = OneDOneQMachine(;
        R = 0.0,
        Xd = 1.3125,
        Xq = 1.2578,
        Xd_p = 0.1813,
        Xq_p = 0.25,
        Td0_p = 5.89,
        Tq0_p = 0.6,
    )
end

################ Shaft Data #####################
@testset "Dynamic Shaft" begin
    BaseShaft = SingleMass(; H = 5.148, D = 2.0)

    FiveShaft = FiveMassShaft(;
        H = 5.148,
        H_hp = 0.3348,
        H_ip = 0.7306,
        H_lp = 0.8154,
        H_ex = 0.0452,
        D = 2.0,
        D_hp = 0.5180,
        D_ip = 0.2240,
        D_lp = 0.2240,
        D_ex = 0.1450,
        D_12 = 0.0518,
        D_23 = 0.0224,
        D_34 = 0.0224,
        D_45 = 0.0145,
        K_hp = 33.07,
        K_ip = 28.59,
        K_lp = 44.68,
        K_ex = 21.984,
    )
end

################# PSS Data #####################
@testset "Dynamic PSS" begin
    no_pss = PSSFixed(; V_pss = 0.0)
end
################ TG Data #####################
@testset "Dynamic Turbine Governor Constructors" begin
    fixed_tg = TGFixed(; efficiency = 1.0)

    typeI_tg = TGTypeI(;
        R = 0.02,
        Ts = 0.1,
        Tc = 0.45,
        T3 = 0.0,
        T4 = 0.0,
        T5 = 50.0,
        valve_position_limits = (min = 0.3, max = 1.2),
    )
    @test get_frequency_droop(typeI_tg) == 0.02

    typeII_tg =
        TGTypeII(; R = 0.05, T1 = 0.3, T2 = 0.1, tau_limits = (min = 0.1, max = 1.0))
    @test get_frequency_droop(typeII_tg) == 0.05

    gast_tg = GasTG(;
        R = 0.05,
        T1 = 0.40,
        T2 = 0.10,
        T3 = 2.0,
        AT = 1.0,
        Kt = 2.0,
        V_lim = (0.417, 0.8),
        D_turb = 0.0,
    )
    @test get_frequency_droop(gast_tg) == 0.05

    degov_tg = PSY.DEGOV(;
        T1 = 0.0,
        T2 = 0.0,
        T3 = 0.0,
        K = 18.0,
        T4 = 12.0,
        T5 = 5.0,
        T6 = 0.2,
        Td = 0.0,
        P_ref = 0.0,
    )
    @test get_frequency_droop(degov_tg) == (1/18.0)
end

################ AVR Data #####################
@testset "Dynamic AVR Constructors" begin
    proportional_avr = AVRSimple(; Kv = 5000.0)

    fixed_avr = AVRFixed(; Vf = 1.05, V_ref = 1.0)

    typeI_avr = AVRTypeI(;
        Ka = 200.0,
        Ke = 1.0,
        Kf = 0.0012,
        Ta = 0.02,
        Te = 0.19,
        Tf = 1.0,
        Tr = 0.001,
        Va_lim = (0.0, 0.0),
        Ae = 0.0006,
        Be = 0.9,
    )

    ac1a_avr = ESAC1A(;
        Tr = 0.0,
        Tb = 0.0,
        Tc = 0.0,
        Ka = 200,
        Ta = 0.5,
        Va_lim = (-7.0, 7.0),
        Te = 1.333,
        Kf = 0.02,
        Tf = 0.8,
        Kc = 0.0,
        Kd = 0.0,
        Ke = 1.0,
        E_sat = (0.0, 0.0),
        Se = (0.0, 0.0),
        Vr_lim = (-99.0, 99.0),
    )

    mod_ac1a_avr = EXAC1(;
        Tr = 0.0,
        Tb = 0.0,
        Tc = 0.0,
        Ka = 400,
        Ta = 0.5,
        Vr_lim = (-5.2477, 5.2477),
        Te = 1.1,
        Kf = 0.035,
        Tf = 1.0,
        Kc = 0.2469,
        Kd = 0.5,
        Ke = 1.0,
        E_sat = (2.707, 3.6102),
        Se = (0.0366, 0.1831),
    )

    st1a_avr = ESST1A(;
        UEL_flags = 1,
        PSS_flags = 1,
        Tr = 0.0,
        Vi_lim = (-99.0, 99.0),
        Tc = 2.5,
        Tb = 13.25,
        Tc1 = 0.0,
        Tb1 = 0.0,
        Ka = 200.0,
        Ta = 0.1,
        Va_lim = (-9.5, 9.5),
        Vr_lim = (-9.5, 9.5),
        Kc = 0.0,
        Kf = 0.0,
        Tf = 1.0,
        K_lr = 0.0,
        I_lr = 999.0,
    )

    gen2_avr_benchmark = AVRTypeII(;
        K0 = 20.0,
        T1 = 0.2,
        T2 = 0.063,
        T3 = 0.35,
        T4 = 0.01,
        Te = 0.314,
        Tr = 0.001,
        Va_lim = (-5.0, 5.0),
        Ae = 0.0039,
        Be = 1.555,
    )
end
######################### Generators ########################
@testset "Dynamic Generators" begin
    #Components for the test
    Basic = BaseMachine(; R = 0.0, Xd_p = 0.2995, eq_p = 1.05)

    BaseShaft = SingleMass(; H = 5.148, D = 2.0)

    fixed_avr = AVRFixed(; Vf = 1.05, V_ref = 1.0)

    proportional_avr = AVRSimple(; Kv = 5000.0)

    sexs_avr = SEXS(; Ta_Tb = 0.1, Tb = 10.0, K = 100.0, Te = 0.1, V_lim = (-4.0, 5.0))

    fixed_tg = TGFixed(; efficiency = 1.0)
    typeI_tg = TGTypeI(;
        R = 0.02,
        Ts = 0.1,
        Tc = 0.45,
        T3 = 0.0,
        T4 = 0.0,
        T5 = 50.0,
        valve_position_limits = (min = 0.3, max = 1.2),
    )
    no_pss = PSSFixed(; V_pss = 0.0)

    oneDoneQ = OneDOneQMachine(;
        R = 0.0,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.04,
        Td0_p = 7.4,
        Tq0_p = 0.033,
    )

    Gen1AVR = DynamicGenerator(;
        name = get_name(static_gen),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = Basic,
        shaft = BaseShaft,
        excitation_system_dynamics = proportional_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )
    Gen1AVRnoAVR = DynamicGenerator(;
        name = get_name(static_gen),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = Basic,
        shaft = BaseShaft,
        excitation_system_dynamics = fixed_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )

    Gen2AVRnoAVR = DynamicGenerator(;
        name = get_name(static_gen),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = oneDoneQ,
        shaft = BaseShaft,
        excitation_system_dynamics = fixed_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )

    Gen2AVR = DynamicGenerator(;
        name = get_name(static_gen),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = oneDoneQ,
        shaft = BaseShaft,
        excitation_system_dynamics = proportional_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )

    Gen3AVR = DynamicGenerator(;
        name = get_name(static_gen),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = oneDoneQ,
        shaft = BaseShaft,
        excitation_system_dynamics = sexs_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )

    Gen4AVR = DynamicGenerator(;
        name = get_name(static_gen),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = oneDoneQ,
        shaft = BaseShaft,
        excitation_system_dynamics = sexs_avr,
        turbine_governor_dynamics = typeI_tg,
        power_system_stabilizer_dynamics = no_pss,
    )
    @test get_frequency_droop(Gen4AVR) == 0.02

    sys = System(100.0)
    for bus in nodes_OMIB
        add_component!(sys, bus)
    end
    for lines in branch_OMIB
        add_component!(sys, lines)
    end

    # Names must be the same.
    Gen1AVR.name = "bad_name"
    @test_throws ArgumentError add_component!(sys, Gen1AVR, static_gen)

    Gen1AVR.name = get_name(static_gen)
    # static_injector must be passed.
    @test_throws ArgumentError add_component!(sys, Gen1AVR)

    # static_injector must be attached to the system.
    @test_throws ArgumentError add_component!(sys, Gen1AVR, static_gen)

    add_component!(sys, static_gen)
    @test isnothing(get_dynamic_injector(static_gen))

    # The default base takes the one of the static device without a message.
    @test_logs min_level = Logging.Warn add_component!(sys, Gen1AVR, static_gen)
    dynamics = collect(get_components(DynamicGenerator, sys))
    @test length(dynamics) == 1
    @test dynamics[1] == Gen1AVR
    @test get_dynamic_injector(static_gen) == Gen1AVR
    @test PSY._get_base_power(static_gen) == PSY._get_base_power(Gen1AVR)
    @test PSY.compare_values(static_gen, deepcopy(static_gen))

    remove_component!(sys, Gen1AVR)
    @test isnothing(get_dynamic_injector(static_gen))
    # The parameters are in per unit of the base, so a change of a given base needs a message.
    Gen1AVR.base_power = 2.5 * PSY._get_base_power(static_gen)
    @test_logs (:warn, r"base_power.*2\.5.*1\.0") match_mode = :any add_component!(
        sys,
        Gen1AVR,
        static_gen,
    )
    @test PSY._get_base_power(Gen1AVR) == PSY._get_base_power(static_gen)
    remove_component!(sys, Gen1AVR)
    # Without a change there is no message.
    @test_logs min_level = Logging.Warn add_component!(sys, Gen1AVR, static_gen)
    remove_component!(sys, Gen1AVR)
    add_component!(sys, Gen2AVR, static_gen)
    @test get_dynamic_injector(static_gen) === Gen2AVR
    @test PSY._get_base_power(static_gen) == PSY._get_base_power(Gen2AVR)

    @test PSY._get_system_base_power(static_gen) == PSY._get_base_power(sys)

    # Rule: Can't set the pair injector if the current injector is already set.
    @test_throws ArgumentError set_dynamic_injector!(static_gen, Gen1AVR)

    # Rule: Can't remove a static injector if it is attached to a dynamic injector.
    @test_throws ArgumentError remove_component!(sys, static_gen)

    #Rule: Can't add saturation if Se(1.2) <= Se(1.0)
    @test_throws IS.ConflictingInputsError PSY.get_quadratic_saturation((0.5, 0.1))
    @test_throws IS.ConflictingInputsError PSY.get_quadratic_saturation((0.1, 0.1))
    @test_throws IS.ConflictingInputsError PSY.get_avr_saturation((0.2, 0.1), (0.1, 0.1))

    @test length(collect(get_dynamic_components(Gen2AVR))) == 5

    remove_component!(sys, Gen2AVR)
    @test isnothing(get_dynamic_injector(static_gen))
    add_component!(sys, Gen3AVR, static_gen)

    retrieved_gen = collect(get_components(DynamicGenerator, sys))
    # A round trip through a document is not asserted here: dynamics has no OpenAPI
    # converter (campaign index section 7), so `to_openapi` omits dynamic components and warns.
    @test get_name(retrieved_gen[1]) ==
          get_name(only(get_components(DynamicGenerator, sys)))
end

@testset "Replace Dynamic Injector" begin
    nodes = [
        ACBus(
            1,
            "Bus 1",
            true,
            "REF",
            (min = 0.94, max = 1.06),
            69,
            nothing,
            nothing,
        ),
        ACBus(
            2,
            "Bus 2",
            true,
            "PV",
            (min = 0.94, max = 1.06),
            69,
            nothing,
            nothing,
        ),
    ]

    static = ThermalStandard(;
        name = "ReplaceTestGen",
        available = true,
        status = OperationalStates.ONLINE,
        bus = nodes[2],
        active_power_setpoint = 0.40,
        reactive_power_setpoint = 0.010,
        rating = 0.5,
        prime_mover_type = PrimeMovers.ST,
        fuel = ThermalFuels.COAL,
        active_power_limits = (min = 0.0, max = 0.40),
        reactive_power_limits = (min = -0.30, max = 0.30),
        time_limits = nothing,
        ramp_limits = nothing,
        operation_cost = ThermalGenerationCost(
            CostCurve(LinearCurve(1400.0)),
            0.0,
            4.0,
            2.0,
        ),
        base_power = 1.0,
        input_basis = u"CU",
    )

    branches = [
        Line(
            "ReplaceLine1",
            true,
            Arc(; from = nodes[1], to = nodes[2]),
            0.01,
            0.05,
            (from = 0.0, to = 0.0),
            1.14,
            (min = -0.7, max = 0.7),
        ),
    ]

    Basic = BaseMachine(; R = 0.0, Xd_p = 0.2995, eq_p = 1.05)
    BaseShaft = SingleMass(; H = 5.148, D = 2.0)
    fixed_avr = AVRFixed(; Vf = 1.05, V_ref = 1.0)
    proportional_avr = AVRSimple(; Kv = 5000.0)
    fixed_tg = TGFixed(; efficiency = 1.0)
    no_pss = PSSFixed(; V_pss = 0.0)

    oneDoneQ = OneDOneQMachine(;
        R = 0.0,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.04,
        Td0_p = 7.4,
        Tq0_p = 0.033,
    )

    Gen1 = DynamicGenerator(;
        name = get_name(static),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = Basic,
        shaft = BaseShaft,
        excitation_system_dynamics = proportional_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )

    Gen2 = DynamicGenerator(;
        name = get_name(static),
        frequency_ref = 60.0,
        synchronous_machine_dynamics = oneDoneQ,
        shaft = BaseShaft,
        excitation_system_dynamics = fixed_avr,
        turbine_governor_dynamics = fixed_tg,
        power_system_stabilizer_dynamics = no_pss,
    )

    sys = System(100.0)
    for bus in nodes
        add_component!(sys, bus)
    end
    for line in branches
        add_component!(sys, line)
    end
    add_component!(sys, static)
    add_component!(sys, Gen1, static)

    @test get_dynamic_injector(static) === Gen1

    # Replace the dynamic injector
    replace_dynamic_injector!(sys, static, Gen2)
    @test get_dynamic_injector(static) === Gen2
    @test PSY._get_base_power(static) == PSY._get_base_power(Gen2)

    # Old dynamic injector should be removed from the system
    @test length(collect(get_components(DynamicGenerator, sys))) == 1

    # Error: static injector has no dynamic injector
    remove_component!(sys, Gen2)
    @test isnothing(get_dynamic_injector(static))
    @test_throws ArgumentError replace_dynamic_injector!(sys, static, Gen1)

    # Error: name mismatch
    add_component!(sys, Gen1, static)
    bad_name_gen = DynamicGenerator(;
        name = "wrong_name",
        frequency_ref = 60.0,
        synchronous_machine_dynamics = BaseMachine(; R = 0.0, Xd_p = 0.2995, eq_p = 1.05),
        shaft = SingleMass(; H = 5.148, D = 2.0),
        excitation_system_dynamics = AVRSimple(; Kv = 5000.0),
        turbine_governor_dynamics = TGFixed(; efficiency = 1.0),
        power_system_stabilizer_dynamics = PSSFixed(; V_pss = 0.0),
    )
    @test_throws ArgumentError replace_dynamic_injector!(sys, static, bad_name_gen)
end

@testset "Generic DER (DERD)" begin
    #valid (non-default) Qref_Flag
    derd = GenericDER(;
        name = "init",
        Qref_Flag = 2,
        PQ_Flag = false,
        Gen_Flag = false,
        PerOp_Flag = false,
        Recon_Flag = false,
        Trv = 0,
        VV_pnts = (V1 = 0.0, V2 = 0.0, V3 = 0.0, V4 = 0.0),
        Q_lim = (min = 0.0, max = 0.0),
        Tp = 0,
        e_lim = (min = 0.0, max = 0.0),
        Kpq = 0,
        Kiq = 0,
        Iqr_lim = (min = 0.0, max = 0.0),
        I_max = 0,
        Tg = 0,
        kWh_Cap = 0,
        SOC_ini = 0,
        SOC_lim = (min = 0.0, max = 0.0),
        Trf = 0,
        fdbd_pnts = (fdbd1 = 0.0, fdbd2 = 0.0),
        D_dn = 0,
        D_up = 0,
        fe_lim = (min = 0.0, max = 0.0),
        Kpp = 0,
        Kip = 0,
        P_lim = (min = 0.0, max = 0.0),
        dP_lim = (min = 0.0, max = 0.0),
        T_pord = 0,
        rrpwr = 0,
        VRT_pnts = (vrt1 = 0.0, vrt2 = 0.0, vrt3 = 0.0, vrt4 = 0.0, vrt5 = 0.0),
        TVRT_pnts = (tvrt1 = 0.0, tvrt2 = 0.0, tvrt3 = 0.0),
        tV_delay = 0,
        VES_lim = (min = 0.0, max = 0.0),
        FRT_pnts = (frt1 = 0.0, frt2 = 0.0, frt3 = 0.0, frt4 = 0.0),
        TFRT_pnts = (tfrt1 = 0.0, tfrt2 = 0.0),
        tF_delay = 0,
        FES_lim = (min = 0.0, max = 0.0),
        Pfa_ref = 0,
        Q_ref = 0,
        P_ref = 0,
        base_power = 0,
        ext = Dict{String, Any}(),
    )

    #invalid Qref_Flag
    @test_throws ErrorException GenericDER(
        name = "init",
        Qref_Flag = 4,
        PQ_Flag = false,
        Gen_Flag = false,
        PerOp_Flag = false,
        Recon_Flag = false,
        Trv = 0,
        VV_pnts = (V1 = 0.0, V2 = 0.0, V3 = 0.0, V4 = 0.0),
        Q_lim = (min = 0.0, max = 0.0),
        Tp = 0,
        e_lim = (min = 0.0, max = 0.0),
        Kpq = 0,
        Kiq = 0,
        Iqr_lim = (min = 0.0, max = 0.0),
        I_max = 0,
        Tg = 0,
        kWh_Cap = 0,
        SOC_ini = 0,
        SOC_lim = (min = 0.0, max = 0.0),
        Trf = 0,
        fdbd_pnts = (fdbd1 = 0.0, fdbd2 = 0.0),
        D_dn = 0,
        D_up = 0,
        fe_lim = (min = 0.0, max = 0.0),
        Kpp = 0,
        Kip = 0,
        P_lim = (min = 0.0, max = 0.0),
        dP_lim = (min = 0.0, max = 0.0),
        T_pord = 0,
        rrpwr = 0,
        VRT_pnts = (vrt1 = 0.0, vrt2 = 0.0, vrt3 = 0.0, vrt4 = 0.0, vrt5 = 0.0),
        TVRT_pnts = (tvrt1 = 0.0, tvrt2 = 0.0, tvrt3 = 0.0),
        tV_delay = 0,
        VES_lim = (min = 0.0, max = 0.0),
        FRT_pnts = (frt1 = 0.0, frt2 = 0.0, frt3 = 0.0, frt4 = 0.0),
        TFRT_pnts = (tfrt1 = 0.0, tfrt2 = 0.0),
        tF_delay = 0,
        FES_lim = (min = 0.0, max = 0.0),
        Pfa_ref = 0,
        Q_ref = 0,
        P_ref = 0,
        base_power = 0,
        ext = Dict{String, Any}(),
    )

    sys = System(100.0)
    bus = ACBus(nothing)
    add_component!(sys, bus)
    static_injector = ThermalStandard(nothing)
    static_injector.bus = bus
    add_component!(sys, static_injector)
    add_component!(sys, derd, static_injector)
    DERDs = collect(get_components(GenericDER, sys))
    @test length(DERDs) == 1
end

@testset "Aggregate Distributed Generation" begin
    #valid (non-default) Freq_Flag
    dera = AggregateDistributedGenerationA(;
        name = "init",
        Pf_Flag = false,
        Freq_Flag = true,
        PQ_Flag = false,
        Gen_Flag = false,
        Vtrip_Flag = false,
        Ftrip_Flag = false,
        T_rv = 0,
        Trf = 0,
        dbd_pnts = (0.0, 0.0),
        K_qv = 0,
        Tp = 0,
        T_iq = 0,
        D_dn = 0,
        D_up = 0,
        fdbd_pnts = (0.0, 0.0),
        fe_lim = (min = 0.0, max = 0.0),
        P_lim = (min = 0.0, max = 0.0),
        dP_lim = (min = 0.0, max = 0.0),
        Tpord = 0,
        Kpg = 0,
        Kig = 0,
        I_max = 0,
        vl_pnts = [(0.0, 0.0), (0.0, 0.0)],
        vh_pnts = [(0.0, 0.0), (0.0, 0.0)],
        Vrfrac = 0,
        fl = 0,
        fh = 0,
        tfl = 0,
        tfh = 0,
        Tg = 0,
        rrpwr = 0,
        Tv = 0,
        Vpr = 0,
        Iq_lim = (min = 0.0, max = 0.0),
        V_ref = 0,
        Pfa_ref = 0,
        Q_ref = 0,
        P_ref = 0,
        base_power = 0,
        ext = Dict{String, Any}(),
    )

    sys = System(100.0)
    bus = ACBus(nothing)
    add_component!(sys, bus)
    static_injector = ThermalStandard(nothing)
    static_injector.bus = bus
    add_component!(sys, static_injector)
    add_component!(sys, dera, static_injector)
    DERAs = collect(get_components(AggregateDistributedGenerationA, sys))
    @test length(DERAs) == 1
end

@testset "Forward functions" begin
    GENROU = RoundRotorQuadratic(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_p = 0.06,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.646,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )
    test_accessors(GENROU)

    GENROE = RoundRotorExponential(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_p = 0.06,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xq_p = 0.646,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )
    test_accessors(GENROE)

    GENSAL = SalientPoleQuadratic(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )
    test_accessors(GENSAL)

    GENSAE = SalientPoleExponential(;
        R = 0.0,
        Td0_p = 7.4,
        Td0_pp = 0.03,
        Tq0_pp = 0.033,
        Xd = 0.8979,
        Xq = 0.646,
        Xd_p = 0.2995,
        Xd_pp = 0.23,
        Xl = 0.1,
        Se = (0.1, 0.5),
    )
    test_accessors(GENSAE)

    #Test GENROU
    @test get_R(GENROU) == 0.0
    @test get_Td0_p(GENROU) == 7.4
    @test get_Td0_pp(GENROU) == 0.03
    @test get_Tq0_p(GENROU) == 0.06
    @test get_Tq0_pp(GENROU) == 0.033
    @test get_Xd(GENROU) == 0.8979
    @test get_Xq(GENROU) == 0.646
    @test get_Xd_p(GENROU) == 0.2995
    @test get_Xq_p(GENROU) == 0.646
    @test get_Xd_pp(GENROU) == 0.23
    @test get_Xl(GENROU) == 0.1
    @test get_Se(GENROU) == (0.1, 0.5)
    @test get_states(GENROU) == [:eq_p, :ed_p, :ψ_kd, :ψ_kq]
    @test get_n_states(GENROU) == 4
    @test get_saturation_coeffs(GENROU)[1] == 0.8620204102886728
    @test get_saturation_coeffs(GENROU)[2] == 5.252551286084109

    #Test GENROE
    @test get_R(GENROE) == 0.0
    @test get_Td0_p(GENROE) == 7.4
    @test get_Td0_pp(GENROE) == 0.03
    @test get_Tq0_p(GENROE) == 0.06
    @test get_Tq0_pp(GENROE) == 0.033
    @test get_Xd(GENROE) == 0.8979
    @test get_Xq(GENROE) == 0.646
    @test get_Xd_p(GENROE) == 0.2995
    @test get_Xq_p(GENROE) == 0.646
    @test get_Xd_pp(GENROE) == 0.23
    @test get_Xl(GENROE) == 0.1
    @test get_Se(GENROE) == (0.1, 0.5)
    @test get_states(GENROE) == [:eq_p, :ed_p, :ψ_kd, :ψ_kq]
    @test get_n_states(GENROE) == 4
    @test abs(get_saturation_coeffs(GENROE)[1] - 8.827469119589406) <= 1e-6
    @test abs(get_saturation_coeffs(GENROE)[2] - 0.1) <= 1e-6

    #Test GENSAL
    @test get_R(GENSAL) == 0.0
    @test get_Td0_p(GENSAL) == 7.4
    @test get_Td0_pp(GENSAL) == 0.03
    @test get_Tq0_pp(GENSAL) == 0.033
    @test get_Xd(GENSAL) == 0.8979
    @test get_Xq(GENSAL) == 0.646
    @test get_Xd_p(GENSAL) == 0.2995
    @test get_Xd_pp(GENSAL) == 0.23
    @test get_Xl(GENSAL) == 0.1
    @test get_Se(GENSAL) == (0.1, 0.5)
    @test get_states(GENSAL) == [:eq_p, :ψ_kd, :ψq_pp]
    @test get_n_states(GENSAL) == 3
    @test get_saturation_coeffs(GENSAL)[1] == 0.8620204102886728
    @test get_saturation_coeffs(GENSAL)[2] == 5.252551286084109

    #Test GENSAE
    @test get_R(GENSAE) == 0.0
    @test get_Td0_p(GENSAE) == 7.4
    @test get_Td0_pp(GENSAE) == 0.03
    @test get_Tq0_pp(GENSAE) == 0.033
    @test get_Xd(GENSAE) == 0.8979
    @test get_Xq(GENSAE) == 0.646
    @test get_Xd_p(GENSAE) == 0.2995
    @test get_Xd_pp(GENSAE) == 0.23
    @test get_Xl(GENSAE) == 0.1
    @test get_Se(GENSAE) == (0.1, 0.5)
    @test get_states(GENSAE) == [:eq_p, :ψ_kd, :ψq_pp]
    @test get_n_states(GENSAE) == 3
    @test abs(get_saturation_coeffs(GENSAE)[1] - 8.827469119589406) <= 1e-6
    @test abs(get_saturation_coeffs(GENSAE)[2] - 0.1) <= 1e-6
end

@testset "A flag of a generator or injection model sets its states" begin
    governor = DEGOV1(nothing)
    PSY.set_droop_flag!(governor, 0)
    generator = DynamicGenerator(;
        name = "generator",
        frequency_ref = 60.0,
        synchronous_machine_dynamics = BaseMachine(nothing),
        shaft = SingleMass(nothing),
        excitation_system_dynamics = AVRFixed(nothing),
        turbine_governor_dynamics = governor,
        power_system_stabilizer_dynamics = PSSFixed(nothing),
    )
    before = get_n_states(generator)
    PSY.set_droop_flag!(governor, 1)
    @test get_n_states(governor) == 6
    @test get_n_states(generator) == length(get_states(generator)) == before + 1
    set_frequency_ref!(generator, 50.0)
    @test get_frequency_ref(generator) == 50.0
    @test get_R_comp(generator) == get_X_comp(generator) == 0.0
    set_X_comp!(generator, -0.05)
    @test get_X_comp(generator) == -0.05

    hydro = HYG3(nothing)
    PSY.set_PID_Flag!(hydro, true)
    @test get_n_states(hydro) == 7
    PSY.set_PID_Flag!(hydro, false)
    @test get_n_states(hydro) == 9 && :x_dd2 in get_states(hydro)

    dera = AggregateDistributedGenerationA(nothing)
    PSY.set_Freq_Flag!(dera, true)
    @test get_n_states(dera) == 10

    der = GenericDER(nothing)
    PSY.set_Qref_Flag!(der, 2)
    @test get_n_states(der) == 8
end

@testset "Positional constructors without ext" begin
    computed =
        (
            :ext,
            :saturation_coeffs,
            :thetap_rad,
            :states,
            :n_states,
            :states_types,
            :internal,
        )
    for T in (
        ESDC1A, ESDC2A, IEEET1, ESAC1A, EXAC1A, EXAC1, EXAC2, ESAC6A, ESAC8B, EXPIC1,
        ESST4B, ESST3A, PeriodicVariableSource,
    )
        base = T(nothing)
        value = T((getfield(base, f) for f in fieldnames(T) if !(f in computed))...)
        @test value.ext == Dict{String, Any}()
        @test value.states == base.states
    end
end

@testset "The setters of the saturation data update the coefficients of $T" for T in (
    ESDC1A,
    ESDC2A,
    IEEET1,
    ESAC1A,
    EXAC1A,
    EXAC1,
    EXAC2,
    ESAC6A,
    ESAC8B,
    EXPIC1,
    ESAC7C,
    REXS,
)
    avr = T(nothing)
    PSY.set_E_sat!(avr, (3, 4))
    PSY.set_Se!(avr, (0.1, 0.4))
    coeffs = PSY.get_avr_saturation((3.0, 4.0), (0.1, 0.4))
    @test get_saturation_coeffs(avr) == coeffs
    PSY.set_E_sat!(avr, (2.0, 4.0))
    @test get_saturation_coeffs(avr) == PSY.get_avr_saturation((2.0, 4.0), (0.1, 0.4))
    PSY.set_E_sat!(avr, (3.0, 4.0))
    # Inconsistent data does not change the exciter
    @test_throws IS.ConflictingInputsError PSY.set_Se!(avr, (0.4, 0.1))
    @test get_Se(avr) == (0.1, 0.4)
    @test get_saturation_coeffs(avr) == coeffs
end

@testset "The setters of the saturation data update the coefficients of $T" for (
    T,
    get_coeffs,
) in (
    (GENTPJ, PSY.get_quadratic_saturation),
    (RoundRotorQuadratic, PSY.get_quadratic_saturation),
    (RoundRotorExponential, PSY.get_exponential_saturation),
    (SalientPoleQuadratic, PSY.get_quadratic_saturation),
    (SalientPoleExponential, PSY.get_exponential_saturation),
)
    machine = T(nothing)
    PSY.set_Se!(machine, (0.1, 0.4))
    @test get_Se(machine) == (0.1, 0.4)
    @test get_saturation_coeffs(machine) == get_coeffs((0.1, 0.4))
end

@testset "A new base machine or flag updates the saturation coefficients" begin
    machine, other = RoundRotorQuadratic(nothing), RoundRotorQuadratic(nothing)
    PSY.set_Se!(other, (0.1, 0.4))
    PSY.set_base_machine!(machine, PSY.get_base_machine(other))
    @test get_saturation_coeffs(machine) == get_saturation_coeffs(other)
    machine = GENQEC(nothing)
    PSY.set_Se!(machine, (0.1, 0.4))
    for sat_flag in 0:2
        PSY.set_sat_flag!(machine, sat_flag)
        @test get_saturation_coeffs(machine) ==
              PSY.get_genqec_saturation(sat_flag, (0.1, 0.4))
    end
end

@testset "Saturation, transformer angle and droop" begin
    # As in PSS/E, a zero value of Se means no saturation
    for Se in ((0.0, 0.0), (0.0, 0.5))
        @test PSY.calculate_saturation_coefficients((1.0, 1.2), Se) == (0.0, 0.0)
    end

    for sat_flag in 0:2, (x, Se) in ((1.0, 0.1), (1.2, 0.4))
        A, B = PSY.get_genqec_saturation(sat_flag, (0.1, 0.4))
        @test (B * x^A, B * (x - A)^2 / x, B * (x - A)^2)[sat_flag + 1] ≈ Se
        @test PSY.get_genqec_saturation(sat_flag, (0.0, 0.4)) == (0.0, 0.0)
        @test_throws IS.ConflictingInputsError PSY.get_genqec_saturation(
            sat_flag,
            (0.4, 0.1),
        )
    end
    @test_throws IS.ConflictingInputsError PSY.get_genqec_saturation(3, (0.1, 0.4))

    for T in (ESST3A, ESST4B, ESST4C, ESAC7C)
        avr = T(nothing)
        PSY.set_thetap!(avr, 30.0)
        @test get_thetap_rad(avr) ≈ π / 6
    end

    for (T, set_value!, value, droop) in (
        (PIDGOV, PSY.set_Rperm!, 0.04, 0.04),
        (WPIDHY, PSY.set_reg!, 0.05, 0.05),
        (TGSimple, PSY.set_d_t!, 20.0, 0.05),
        (HYG3, PSY.set_R_elec!, 0.05, 0.05),
        (HYGOV4, PSY.set_R_perm!, 0.05, 0.05),
        (HYGOVR, PSY.set_R!, 0.05, 0.05),
        (GGOV3, PSY.set_R!, 0.05, 0.05),
    )
        governor = T(nothing)
        set_value!(governor, value)
        @test get_frequency_droop(governor) ≈ droop
    end
end
