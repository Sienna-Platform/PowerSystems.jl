@testset "Inverter Components" begin
    converter = AverageConverter(690.0, 2750000.0) #S_rated goes in Watts
    dc_source = FixedDCSource(600.0) #Not in the original data, guessed.
    filter = LCLFilter(0.08, 0.003, 0.074, 0.2, 0.01)
    pll = KauraPLL(500.0, 0.084, 4.69)
    reduced_pll = ReducedOrderPLL(500.0, 0.084, 4.69)
    virtual_H = VirtualInertia(2.0, 400.0, 20.0, 2 * pi * 50.0)
    P_control = ActivePowerDroop(0.2, 1000.0)
    P_control_PI = ActivePowerPI(2.0, 20.0, 50.0)
    P_VOC = ActiveVirtualOscillator(0.0033, pi / 4)
    Q_control = ReactivePowerDroop(0.2, 1000.0)
    Q_control_PI = ReactivePowerPI(2.0, 20.0, 50.0)
    Q_VOC = ReactiveVirtualOscillator(0.0796)
    for block in (
        virtual_H,
        P_control,
        P_control_PI,
        P_VOC,
        Q_control,
        Q_control_PI,
        Q_VOC,
    )
        test_accessors(block)
    end
    vsc = VoltageModeControl(0.59, 736.0, 0.0, 0.0, 0.2, 1.27, 14.3, 0.0, 50.0, 0.2)
    vsc3 = CurrentModeControl(1.27, 14.3, 0.0)
    BESS_source = ZeroOrderBESS(
        (sqrt(8) / sqrt(3)) * 690.0,
        (sqrt(3) / sqrt(8)) * 2750000.0,
        370.0,
        0.001,
        4.63,
        3200.0,
        0.6,
        4.0,
        0.39,
        10.34,
        1.08,
    )
end

@testset "Dynamic Inverter" begin
    sys = PSB.build_system(PSB.PSYTestSystems, "dynamic_inverter_sys")
    inverters = collect(get_components(DynamicInverter, sys))
    @test length(inverters) == 1
    test_inverter = inverters[1]
    test_accessors(test_inverter)
end

@testset "Dynamic Inverter Limiters" begin
    converter = AverageConverter(690.0, 2750000.0) #S_rated goes in Watts
    dc_source = FixedDCSource(600.0) #Not in the original data, guessed.
    filt = LCLFilter(0.08, 0.003, 0.074, 0.2, 0.01)
    pll = KauraPLL(500.0, 0.084, 4.69)
    virtual_H = VirtualInertia(2.0, 400.0, 20.0, 2 * pi * 50.0)
    Q_control = ReactivePowerDroop(0.2, 1000.0)
    vsc = VoltageModeControl(0.59, 736.0, 0.0, 0.0, 0.2, 1.27, 14.3, 0.0, 50.0, 0.2)
    inverter = DynamicInverter(
        "TestInverter",
        60.0,
        converter,
        virtual_H,
        Q_control,
        vsc,
        dc_source,
        pll,
        filt,
    )
    test_accessors(inverter)
    inv_magnitude = DynamicInverter(;
        name = "TestInverter",
        frequency_ref = 60.0,
        converter = converter,
        active_power_control = virtual_H,
        reactive_power_control = Q_control,
        inner_control = vsc,
        dc_source = dc_source,
        reference_frame_rotation = pll,
        filter = filt,
        current_limitation = MagnitudeOutputCurrentLimiter(; I_max = 1.0),
    )
    test_accessors(inv_magnitude)
    inv_inst = DynamicInverter(;
        name = "TestInverter",
        frequency_ref = 60.0,
        converter = converter,
        active_power_control = virtual_H,
        reactive_power_control = Q_control,
        inner_control = vsc,
        dc_source = dc_source,
        reference_frame_rotation = pll,
        filter = filt,
        current_limitation = InstantaneousOutputCurrentLimiter(;
            Id_max = 1.0 / sqrt(2),
            Iq_max = 1.0 / sqrt(2),
        ),
    )
    test_accessors(inv_inst)
    inv_priority = DynamicInverter(;
        name = "TestInverter",
        frequency_ref = 60.0,
        converter = converter,
        active_power_control = virtual_H,
        reactive_power_control = Q_control,
        inner_control = vsc,
        dc_source = dc_source,
        reference_frame_rotation = pll,
        filter = filt,
        current_limitation = PriorityOutputCurrentLimiter(; I_max = 1.0, phi_I = 0.1),
    )
    test_accessors(inv_priority)
end

@testset "Generic Renewable Models" begin
    converter_regca1 = RenewableEnergyConverterTypeA(;
        T_g = 0.02,
        Rrpwr = 10.0,
        Brkpt = 0.9,
        Zerox = 0.4,
        Lvpl1 = 1.22,
        Vo_lim = 1.2,
        Lv_pnts = (0.5, 0.9),
        Io_lim = -1.3,
        T_fltr = 0.2,
        K_hv = 0.0,
        Iqr_lims = (-100.0, 100.0),
        Accel = 0.7,
        Lvpl_sw = 0,
    )
    filt_current = RLFilter(; rf = 0.0, lf = 0.1)
    inner_ctrl_typeB = RECurrentControlB(;
        Q_Flag = false,
        PQ_Flag = false,
        Vdip_lim = (-99.0, 99.0),
        T_rv = 0.02,
        dbd_pnts = (-1.0, 1.0),
        K_qv = 0.0,
        Iqinj_lim = (-1.1, 1.1),
        V_ref0 = 0.0,
        K_vp = 10.0,
        K_vi = 60.0,
        T_iq = 0.02,
        I_max = 1.11,
    )
    # Creates 2^5 = 32 combinations of flags for an outer control
    for (F_flag, VC_flag, R_flag, PF_flag, V_flag) in
        reverse.(Iterators.product(fill((false, true), 5)...))[:]
        P_control_typeAB = ActiveRenewableControllerAB(;
            bus_control = 0,
            from_branch_control = 0,
            to_branch_control = 0,
            branch_id_control = "0",
            Freq_Flag = F_flag,
            K_pg = 1.0,
            K_ig = 0.05,
            T_p = 0.25,
            fdbd_pnts = (-1.0, 1.0),
            fe_lim = (-99.0, 99.0),
            P_lim = (0.0, 1.2),
            T_g = 0.1,
            D_dn = 0.0,
            D_up = 0.0,
            dP_lim = (-99.0, 99.0),
            P_lim_inner = (0.0, 1.2),
            T_pord = 0.02,
        )
        Q_control_typeAB = ReactiveRenewableControllerAB(;
            bus_control = 0,
            from_branch_control = 0,
            to_branch_control = 0,
            branch_id_control = "0",
            VC_Flag = VC_flag,
            Ref_Flag = R_flag,
            PF_Flag = PF_flag,
            V_Flag = V_flag,
            T_fltr = 0.02,
            K_p = 18.0,
            K_i = 5.0,
            T_ft = 0.0,
            T_fv = 0.05,
            V_frz = 0.0,
            R_c = 0.0,
            X_c = 0.0,
            K_c = 0.0,
            e_lim = (-0.1, 0.1),
            dbd_pnts = (-1.0, 1.0),
            Q_lim = (-0.43, 0.43),
            T_p = 0.0,
            Q_lim_inner = (-0.44, 0.44),
            V_lim = (0.9, 1.05),
            K_qp = 0.0,
            K_qi = 0.01,
        )
        plant = R_flag ? [:V_cflt, :ξq_oc, :q_LL] : [:q_flt, :ξq_oc, :q_LL]
        for plant_flag in (true, false)
            set_Plant_Flag!(P_control_typeAB, plant_flag)
            set_Plant_Flag!(Q_control_typeAB, plant_flag)
            @test get_states(P_control_typeAB) ==
                  (plant_flag && F_flag ? [:p_flt, :ξ_P, :p_ext, :p_ord] : [:p_ord])
            @test get_states(Q_control_typeAB) == vcat(
                PF_flag ? [:pr_flt] : plant_flag ? plant : Symbol[],
                V_flag ? [:ξ_Q] : Symbol[],
            )
            @test get_n_states(Q_control_typeAB) == length(get_states(Q_control_typeAB))
        end
        test_accessors(P_control_typeAB)
        test_accessors(Q_control_typeAB)
    end
end

const NO_RAMP_LIMIT = (min = -99.0, max = 99.0)

@testset "A flag of an inverter model sets its states" begin
    inner = RECurrentControlB(nothing)
    PSY.set_Q_Flag!(inner, true)
    @test get_states(inner) == [:Vt_filt, :ξ_icv]

    inner = RECurrentControlD(nothing)
    PSY.set_Q_Flag!(inner, false)
    @test get_states(inner) == [:Vt_filt, :I_icv]
    PSY.set_Q_Flag!(inner, true)
    @test get_states(inner) == [:Vt_filt, :V_cmp, :ξ_icv]

    converter = RenewableEnergyConverterTypeC(nothing)
    PSY.set_Rrpwr!(converter, 99.0)
    PSY.set_Iqr_lims!(converter, NO_RAMP_LIMIT)
    @test get_n_states(converter) == 9
    PSY.set_Rrpwr!(converter, 10.0)
    PSY.set_Iqr_lims!(converter, (min = -99.0, max = 5.0))
    @test get_states(converter)[10:end] == [:Ip_rl, :Iq_rl]

    active = ActiveRenewableControllerAD(nothing)
    for plant_flag in (true, false), freq_flag in (true, false), ramp in (true, false)
        set_Plant_Flag!(active, plant_flag)
        PSY.set_Freq_Flag!(active, freq_flag)
        PSY.set_dP_lim!(active, ramp ? (min = -1.0, max = 1.0) : NO_RAMP_LIMIT)
        @test get_states(active) == vcat(
            plant_flag && freq_flag ? [:p_flt, :ξ_P, :p_ext] : Symbol[],
            [:P_ord],
            ramp ? [:P_rl] : Symbol[],
        )
        @test get_n_states(active) == length(get_states(active))
    end

    reactive = ReactiveRenewableControllerAD(nothing)
    for (plant_flag, ref_flag, pf_flag, v_flag) in
        Iterators.product(fill((false, true), 4)...)
        set_Plant_Flag!(reactive, plant_flag)
        PSY.set_Ref_Flag!(reactive, ref_flag)
        PSY.set_PF_Flag!(reactive, pf_flag)
        PSY.set_V_Flag!(reactive, v_flag)
        plant = [ref_flag ? :V_cflt : :q_flt, :ξq_oc, :q_LL]
        @test get_states(reactive) == vcat(
            plant_flag && !pf_flag ? plant : Symbol[],
            v_flag ? [:ξ_Q] : Symbol[],
            pf_flag ? [:P_filt] : Symbol[],
        )
        @test get_n_states(reactive) == length(get_states(reactive))
    end
end

@testset "A flag of a battery control sets its states" begin
    active = ActiveOuterBESSController(nothing)
    PSY.set_K_d!(active, 0.0)
    PSY.set_dP_lim!(active, NO_RAMP_LIMIT)
    for (flag, count) in ((0, 0), (1, 4), (2, 2), (3, 5))
        PSY.set_FL_P!(active, flag)
        @test get_n_states(active) == length(get_states(active)) == count
    end
    PSY.set_K_d!(active, 500.0)
    PSY.set_dP_lim!(active, (min = -1.0, max = 1.0))
    @test get_states(active) == [:P_rl, :Δf_m, :x_w, :x_l, :x_lg]
    @test_throws ErrorException PSY.set_FL_P!(active, 4)

    reactive = ReactiveOuterBESSController(nothing)
    for (flag, states) in ((0, [:V_m]), (1, [:V_m, :P_m]), (2, [:V_m, :x_vr]))
        PSY.set_FL_Q!(reactive, flag)
        @test get_states(reactive) == states
    end
end

@testset "Ramp limits can be plain tuples" begin
    for (T, field, state) in (
        (RenewableEnergyConverterTypeC, :Iqr_lims, :Iq_rl),
        (ActiveRenewableControllerAD, :dP_lim, :P_rl),
        (ActiveOuterBESSController, :dP_lim, :P_rl),
    )
        base = T(nothing)
        names = filter(x -> x ∉ (:states, :n_states), fieldnames(T))
        values = (; (x => getfield(base, x) for x in names)...)
        for (limits, has_state) in (((-1.0, 1.0), true), ((-99.0, 99.0), false))
            plain = T(; merge(values, (; field => limits))...)
            @test (state in get_states(plain)) == has_state
        end
    end
end

@testset "The voltage control flag of a grid-forming control sets its states" begin
    control = GridFormingVoltageControllerA(nothing)
    for (flag, states) in ((true, [:Vt_filt, :x_E]), (false, [:Vt_filt]))
        PSY.set_VFlag!(control, flag)
        @test get_states(control) == states
        @test get_n_states(control) == length(states)
    end
end

@testset "An inverter follows a change of its components" begin
    active = ActiveRenewableControllerAB(nothing)
    PSY.set_Freq_Flag!(active, false)
    set_Plant_Flag!(active, true)
    inverter = DynamicInverter(;
        name = "inverter",
        frequency_ref = 60.0,
        converter = AverageConverter(nothing),
        active_power_control = active,
        reactive_power_control = ReactiveRenewableControllerAB(nothing),
        inner_control = RECurrentControlB(nothing),
        dc_source = FixedDCSource(nothing),
        reference_frame_rotation = KauraPLL(nothing),
        filter = LCLFilter(nothing),
        current_limitation = MagnitudeOutputCurrentLimiter(nothing),
    )
    before = get_n_states(inverter)
    PSY.set_Freq_Flag!(active, true)
    @test get_n_states(inverter) == length(get_states(inverter)) == before + 3
    set_frequency_ref!(inverter, 50.0)
    @test get_frequency_ref(inverter) == 50.0
    limiter = MagnitudeOutputCurrentLimiter(nothing)
    set_current_limitation!(inverter, limiter)
    @test get_current_limitation(inverter) === limiter
end
