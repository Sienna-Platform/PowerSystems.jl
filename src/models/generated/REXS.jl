#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct REXS <: ExcitationSystemDynamics
        Tr::Float64
        K_vp::Float64
        K_vi::Float64
        Vi_max::Float64
        Ta::Float64
        Tb1::Float64
        Tc1::Float64
        Tb2::Float64
        Tc2::Float64
        Vr_lim::MinMax
        Kf::Float64
        Tf::Float64
        T_f1::Float64
        T_f2::Float64
        feedback_flag::Int
        K_ip::Float64
        K_ii::Float64
        Tp::Float64
        Vf_lim::MinMax
        Kh::Float64
        Kc::Float64
        Kd::Float64
        Ke::Float64
        Te::Float64
        E_sat::Tuple{Float64, Float64}
        Se::Tuple{Float64, Float64}
        F_1imf::Float64
        limit_flag::Int
        Xc::Float64
        VC_max::Float64
        speed_flag::Bool
        V_ref::Float64
        saturation_coeffs::Tuple{Float64, Float64}
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

General purpose rotating excitation system. REXSYS or REXSY1 in PSS/E, and REXS in PSLF.

# Arguments
- `Tr::Float64`: Voltage measurement time constant (s), validation range: `(0, nothing)`
- `K_vp::Float64`: Voltage regulator proportional gain
- `K_vi::Float64`: Voltage regulator integral gain
- `Vi_max::Float64`: Limit of the voltage regulator input. Zero means no limit (pu), validation range: `(0, nothing)`
- `Ta::Float64`: Time constant of the regulator output (s), validation range: `(0, nothing)`
- `Tb1::Float64`: First lag time constant (s), validation range: `(0, nothing)`
- `Tc1::Float64`: First lead time constant (s), validation range: `(0, nothing)`
- `Tb2::Float64`: Second lag time constant (s), validation range: `(0, nothing)`
- `Tc2::Float64`: Second lead time constant (s), validation range: `(0, nothing)`
- `Vr_lim::MinMax`: Limits of the regulator output `(Vr_min, Vr_max)` (pu)
- `Kf::Float64`: Rate feedback gain
- `Tf::Float64`: Rate feedback time constant, above zero (s), validation range: `(0, nothing)`
- `T_f1::Float64`: Lead time constant of the feedback (s), validation range: `(0, nothing)`
- `T_f2::Float64`: Lag time constant of the feedback (s), validation range: `(0, nothing)`
- `feedback_flag::Int`: Signal of the rate feedback: 0 regulator output, 1 exciter field current, 2 generator field voltage
- `K_ip::Float64`: Field current regulator proportional gain
- `K_ii::Float64`: Field current regulator integral gain
- `Tp::Float64`: Time constant of the field current bridge (s), validation range: `(0, nothing)`
- `Vf_lim::MinMax`: Limits of the field current bridge `(Vf_min, Vf_max)` (pu)
- `Kh::Float64`: Feedback gain of the exciter field current
- `Kc::Float64`: Rectifier loading factor proportional to the commutating reactance, validation range: `(0, nothing)`
- `Kd::Float64`: Demagnetizing factor, function of the exciter reactances, validation range: `(0, nothing)`
- `Ke::Float64`: Exciter constant of the self-excited field
- `Te::Float64`: Exciter time constant, above zero (s), validation range: `(0, nothing)`
- `E_sat::Tuple{Float64, Float64}`: Exciter output voltages for the saturation factors: (E1, E2)
- `Se::Tuple{Float64, Float64}`: Exciter saturation factors at these voltages: (Se(E1), Se(E2))
- `F_1imf::Float64`: (default: `0.0`) Dependence of the limits `Vr_lim` and `Vf_lim` on the terminal voltage: 0 constant, 1 in proportion, validation range: `(0, nothing)`
- `limit_flag::Int`: (default: `0`) Base of the limits `Vr_lim` and `Vf_lim`: 0 exciter field current, 1 exciter voltage, which multiplies them by `Ke + Kd + Se`
- `Xc::Float64`: (default: `0.0`) Compounding reactance of the terminal current (pu), validation range: `(0, nothing)`
- `VC_max::Float64`: (default: `0.0`) Maximum compounding voltage (pu), validation range: `(0, nothing)`
- `speed_flag::Bool`: (default: `false`) `true`: the field voltage is in proportion to the speed
- `V_ref::Float64`: (default: `1.0`) Reference Voltage Set-point (pu), validation range: `(0, nothing)`
- `saturation_coeffs::Tuple{Float64, Float64}`: (**Do not modify.**) Coefficients (A, B) of the saturation function
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vi: Integral of the voltage regulator,
	Vl1: First lead-lag block,
	Vl2: Second lead-lag block,
	Vr: Regulator output,
	If: Integral of the field current regulator,
	Vf: Field current bridge,
	Ve: Exciter voltage,
	Vl3: Lead-lag block of the feedback,
	Vw: Rate feedback
- `n_states::Int`: (**Do not modify.**) REXS has 10 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) REXS has 10 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct REXS <: ExcitationSystemDynamics
    "Voltage measurement time constant (s)"
    Tr::Float64
    "Voltage regulator proportional gain"
    K_vp::Float64
    "Voltage regulator integral gain"
    K_vi::Float64
    "Limit of the voltage regulator input. Zero means no limit (pu)"
    Vi_max::Float64
    "Time constant of the regulator output (s)"
    Ta::Float64
    "First lag time constant (s)"
    Tb1::Float64
    "First lead time constant (s)"
    Tc1::Float64
    "Second lag time constant (s)"
    Tb2::Float64
    "Second lead time constant (s)"
    Tc2::Float64
    "Limits of the regulator output `(Vr_min, Vr_max)` (pu)"
    Vr_lim::MinMax
    "Rate feedback gain"
    Kf::Float64
    "Rate feedback time constant, above zero (s)"
    Tf::Float64
    "Lead time constant of the feedback (s)"
    T_f1::Float64
    "Lag time constant of the feedback (s)"
    T_f2::Float64
    "Signal of the rate feedback: 0 regulator output, 1 exciter field current, 2 generator field voltage"
    feedback_flag::Int
    "Field current regulator proportional gain"
    K_ip::Float64
    "Field current regulator integral gain"
    K_ii::Float64
    "Time constant of the field current bridge (s)"
    Tp::Float64
    "Limits of the field current bridge `(Vf_min, Vf_max)` (pu)"
    Vf_lim::MinMax
    "Feedback gain of the exciter field current"
    Kh::Float64
    "Rectifier loading factor proportional to the commutating reactance"
    Kc::Float64
    "Demagnetizing factor, function of the exciter reactances"
    Kd::Float64
    "Exciter constant of the self-excited field"
    Ke::Float64
    "Exciter time constant, above zero (s)"
    Te::Float64
    "Exciter output voltages for the saturation factors: (E1, E2)"
    E_sat::Tuple{Float64, Float64}
    "Exciter saturation factors at these voltages: (Se(E1), Se(E2))"
    Se::Tuple{Float64, Float64}
    "Dependence of the limits `Vr_lim` and `Vf_lim` on the terminal voltage: 0 constant, 1 in proportion"
    F_1imf::Float64
    "Base of the limits `Vr_lim` and `Vf_lim`: 0 exciter field current, 1 exciter voltage, which multiplies them by `Ke + Kd + Se`"
    limit_flag::Int
    "Compounding reactance of the terminal current (pu)"
    Xc::Float64
    "Maximum compounding voltage (pu)"
    VC_max::Float64
    "`true`: the field voltage is in proportion to the speed"
    speed_flag::Bool
    "Reference Voltage Set-point (pu)"
    V_ref::Float64
    "(**Do not modify.**) Coefficients (A, B) of the saturation function"
    saturation_coeffs::Tuple{Float64, Float64}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vi: Integral of the voltage regulator,
	Vl1: First lead-lag block,
	Vl2: Second lead-lag block,
	Vr: Regulator output,
	If: Integral of the field current regulator,
	Vf: Field current bridge,
	Ve: Exciter voltage,
	Vl3: Lead-lag block of the feedback,
	Vw: Rate feedback"
    states::Vector{Symbol}
    "(**Do not modify.**) REXS has 10 states"
    n_states::Int
    "(**Do not modify.**) REXS has 10 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function REXS(Tr, K_vp, K_vi, Vi_max, Ta, Tb1, Tc1, Tb2, Tc2, Vr_lim, Kf, Tf, T_f1, T_f2, feedback_flag, K_ip, K_ii, Tp, Vf_lim, Kh, Kc, Kd, Ke, Te, E_sat, Se, F_1imf=0.0, limit_flag=0, Xc=0.0, VC_max=0.0, speed_flag=false, V_ref=1.0, ext=Dict{String, Any}(), )
    REXS(Tr, K_vp, K_vi, Vi_max, Ta, Tb1, Tc1, Tb2, Tc2, Vr_lim, Kf, Tf, T_f1, T_f2, feedback_flag, K_ip, K_ii, Tp, Vf_lim, Kh, Kc, Kd, Ke, Te, E_sat, Se, F_1imf, limit_flag, Xc, VC_max, speed_flag, V_ref, PowerSystems.get_avr_saturation(E_sat, Se), ext, [:Vt, :Vi, :Vl1, :Vl2, :Vr, :If, :Vf, :Ve, :Vl3, :Vw], 10, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function REXS(; Tr, K_vp, K_vi, Vi_max, Ta, Tb1, Tc1, Tb2, Tc2, Vr_lim, Kf, Tf, T_f1, T_f2, feedback_flag, K_ip, K_ii, Tp, Vf_lim, Kh, Kc, Kd, Ke, Te, E_sat, Se, F_1imf=0.0, limit_flag=0, Xc=0.0, VC_max=0.0, speed_flag=false, V_ref=1.0, saturation_coeffs=PowerSystems.get_avr_saturation(E_sat, Se), ext=Dict{String, Any}(), states=[:Vt, :Vi, :Vl1, :Vl2, :Vr, :If, :Vf, :Ve, :Vl3, :Vw], n_states=10, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    REXS(Tr, K_vp, K_vi, Vi_max, Ta, Tb1, Tc1, Tb2, Tc2, Vr_lim, Kf, Tf, T_f1, T_f2, feedback_flag, K_ip, K_ii, Tp, Vf_lim, Kh, Kc, Kd, Ke, Te, E_sat, Se, F_1imf, limit_flag, Xc, VC_max, speed_flag, V_ref, saturation_coeffs, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function REXS(::Nothing)
    REXS(;
        Tr=0,
        K_vp=0,
        K_vi=0,
        Vi_max=0,
        Ta=0,
        Tb1=0,
        Tc1=0,
        Tb2=0,
        Tc2=0,
        Vr_lim=(min=0.0, max=0.0),
        Kf=0,
        Tf=0,
        T_f1=0,
        T_f2=0,
        feedback_flag=0,
        K_ip=0,
        K_ii=0,
        Tp=0,
        Vf_lim=(min=0.0, max=0.0),
        Kh=0,
        Kc=0,
        Kd=0,
        Ke=0,
        Te=0,
        E_sat=(0.0, 0.0),
        Se=(0.0, 0.0),
        F_1imf=0,
        limit_flag=0,
        Xc=0,
        VC_max=0,
        speed_flag=false,
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`REXS`](@ref) `Tr`."""
get_Tr(value::REXS) = value.Tr
"""Get [`REXS`](@ref) `K_vp`."""
get_K_vp(value::REXS) = value.K_vp
"""Get [`REXS`](@ref) `K_vi`."""
get_K_vi(value::REXS) = value.K_vi
"""Get [`REXS`](@ref) `Vi_max`."""
get_Vi_max(value::REXS) = value.Vi_max
"""Get [`REXS`](@ref) `Ta`."""
get_Ta(value::REXS) = value.Ta
"""Get [`REXS`](@ref) `Tb1`."""
get_Tb1(value::REXS) = value.Tb1
"""Get [`REXS`](@ref) `Tc1`."""
get_Tc1(value::REXS) = value.Tc1
"""Get [`REXS`](@ref) `Tb2`."""
get_Tb2(value::REXS) = value.Tb2
"""Get [`REXS`](@ref) `Tc2`."""
get_Tc2(value::REXS) = value.Tc2
"""Get [`REXS`](@ref) `Vr_lim`."""
get_Vr_lim(value::REXS) = value.Vr_lim
"""Get [`REXS`](@ref) `Kf`."""
get_Kf(value::REXS) = value.Kf
"""Get [`REXS`](@ref) `Tf`."""
get_Tf(value::REXS) = value.Tf
"""Get [`REXS`](@ref) `T_f1`."""
get_T_f1(value::REXS) = value.T_f1
"""Get [`REXS`](@ref) `T_f2`."""
get_T_f2(value::REXS) = value.T_f2
"""Get [`REXS`](@ref) `feedback_flag`."""
get_feedback_flag(value::REXS) = value.feedback_flag
"""Get [`REXS`](@ref) `K_ip`."""
get_K_ip(value::REXS) = value.K_ip
"""Get [`REXS`](@ref) `K_ii`."""
get_K_ii(value::REXS) = value.K_ii
"""Get [`REXS`](@ref) `Tp`."""
get_Tp(value::REXS) = value.Tp
"""Get [`REXS`](@ref) `Vf_lim`."""
get_Vf_lim(value::REXS) = value.Vf_lim
"""Get [`REXS`](@ref) `Kh`."""
get_Kh(value::REXS) = value.Kh
"""Get [`REXS`](@ref) `Kc`."""
get_Kc(value::REXS) = value.Kc
"""Get [`REXS`](@ref) `Kd`."""
get_Kd(value::REXS) = value.Kd
"""Get [`REXS`](@ref) `Ke`."""
get_Ke(value::REXS) = value.Ke
"""Get [`REXS`](@ref) `Te`."""
get_Te(value::REXS) = value.Te
"""Get [`REXS`](@ref) `E_sat`."""
get_E_sat(value::REXS) = value.E_sat
"""Get [`REXS`](@ref) `Se`."""
get_Se(value::REXS) = value.Se
"""Get [`REXS`](@ref) `F_1imf`."""
get_F_1imf(value::REXS) = value.F_1imf
"""Get [`REXS`](@ref) `limit_flag`."""
get_limit_flag(value::REXS) = value.limit_flag
"""Get [`REXS`](@ref) `Xc`."""
get_Xc(value::REXS) = value.Xc
"""Get [`REXS`](@ref) `VC_max`."""
get_VC_max(value::REXS) = value.VC_max
"""Get [`REXS`](@ref) `speed_flag`."""
get_speed_flag(value::REXS) = value.speed_flag
"""Get [`REXS`](@ref) `V_ref`."""
get_V_ref(value::REXS) = value.V_ref
"""Get [`REXS`](@ref) `saturation_coeffs`."""
get_saturation_coeffs(value::REXS) = value.saturation_coeffs
"""Get [`REXS`](@ref) `ext`."""
get_ext(value::REXS) = value.ext
"""Get [`REXS`](@ref) `states`."""
get_states(value::REXS) = value.states
"""Get [`REXS`](@ref) `n_states`."""
get_n_states(value::REXS) = value.n_states
"""Get [`REXS`](@ref) `states_types`."""
get_states_types(value::REXS) = value.states_types
"""Get [`REXS`](@ref) `internal`."""
get_internal(value::REXS) = value.internal

"""Set [`REXS`](@ref) `Tr`."""
set_Tr!(value::REXS, val) = value.Tr = val
"""Set [`REXS`](@ref) `K_vp`."""
set_K_vp!(value::REXS, val) = value.K_vp = val
"""Set [`REXS`](@ref) `K_vi`."""
set_K_vi!(value::REXS, val) = value.K_vi = val
"""Set [`REXS`](@ref) `Vi_max`."""
set_Vi_max!(value::REXS, val) = value.Vi_max = val
"""Set [`REXS`](@ref) `Ta`."""
set_Ta!(value::REXS, val) = value.Ta = val
"""Set [`REXS`](@ref) `Tb1`."""
set_Tb1!(value::REXS, val) = value.Tb1 = val
"""Set [`REXS`](@ref) `Tc1`."""
set_Tc1!(value::REXS, val) = value.Tc1 = val
"""Set [`REXS`](@ref) `Tb2`."""
set_Tb2!(value::REXS, val) = value.Tb2 = val
"""Set [`REXS`](@ref) `Tc2`."""
set_Tc2!(value::REXS, val) = value.Tc2 = val
"""Set [`REXS`](@ref) `Vr_lim`."""
set_Vr_lim!(value::REXS, val) = value.Vr_lim = val
"""Set [`REXS`](@ref) `Kf`."""
set_Kf!(value::REXS, val) = value.Kf = val
"""Set [`REXS`](@ref) `Tf`."""
set_Tf!(value::REXS, val) = value.Tf = val
"""Set [`REXS`](@ref) `T_f1`."""
set_T_f1!(value::REXS, val) = value.T_f1 = val
"""Set [`REXS`](@ref) `T_f2`."""
set_T_f2!(value::REXS, val) = value.T_f2 = val
"""Set [`REXS`](@ref) `feedback_flag`."""
set_feedback_flag!(value::REXS, val) = value.feedback_flag = val
"""Set [`REXS`](@ref) `K_ip`."""
set_K_ip!(value::REXS, val) = value.K_ip = val
"""Set [`REXS`](@ref) `K_ii`."""
set_K_ii!(value::REXS, val) = value.K_ii = val
"""Set [`REXS`](@ref) `Tp`."""
set_Tp!(value::REXS, val) = value.Tp = val
"""Set [`REXS`](@ref) `Vf_lim`."""
set_Vf_lim!(value::REXS, val) = value.Vf_lim = val
"""Set [`REXS`](@ref) `Kh`."""
set_Kh!(value::REXS, val) = value.Kh = val
"""Set [`REXS`](@ref) `Kc`."""
set_Kc!(value::REXS, val) = value.Kc = val
"""Set [`REXS`](@ref) `Kd`."""
set_Kd!(value::REXS, val) = value.Kd = val
"""Set [`REXS`](@ref) `Ke`."""
set_Ke!(value::REXS, val) = value.Ke = val
"""Set [`REXS`](@ref) `Te`."""
set_Te!(value::REXS, val) = value.Te = val
"""Set [`REXS`](@ref) `E_sat`."""
set_E_sat!(value::REXS, val) = value.E_sat = val
"""Set [`REXS`](@ref) `Se`."""
set_Se!(value::REXS, val) = value.Se = val
"""Set [`REXS`](@ref) `F_1imf`."""
set_F_1imf!(value::REXS, val) = value.F_1imf = val
"""Set [`REXS`](@ref) `limit_flag`."""
set_limit_flag!(value::REXS, val) = value.limit_flag = val
"""Set [`REXS`](@ref) `Xc`."""
set_Xc!(value::REXS, val) = value.Xc = val
"""Set [`REXS`](@ref) `VC_max`."""
set_VC_max!(value::REXS, val) = value.VC_max = val
"""Set [`REXS`](@ref) `speed_flag`."""
set_speed_flag!(value::REXS, val) = value.speed_flag = val
"""Set [`REXS`](@ref) `V_ref`."""
set_V_ref!(value::REXS, val) = value.V_ref = val
"""Set [`REXS`](@ref) `saturation_coeffs`."""
set_saturation_coeffs!(value::REXS, val) = value.saturation_coeffs = val
"""Set [`REXS`](@ref) `ext`."""
set_ext!(value::REXS, val) = value.ext = val
"""Set [`REXS`](@ref) `states_types`."""
set_states_types!(value::REXS, val) = value.states_types = val



function from_openapi(po::PD.REXS, refs::OpenAPIRefs)
    return REXS(;
        Tr = _wire_required(po.tr, "REXS", "Tr"),
        K_vp = _wire_required(po.k_vp, "REXS", "K_vp"),
        K_vi = _wire_required(po.k_vi, "REXS", "K_vi"),
        Vi_max = _wire_required(po.vi_max, "REXS", "Vi_max"),
        Ta = _wire_required(po.ta, "REXS", "Ta"),
        Tb1 = _wire_required(po.tb1, "REXS", "Tb1"),
        Tc1 = _wire_required(po.tc1, "REXS", "Tc1"),
        Tb2 = _wire_required(po.tb2, "REXS", "Tb2"),
        Tc2 = _wire_required(po.tc2, "REXS", "Tc2"),
        Vr_lim = _or_default(po.vr_lim, nothing),
        Kf = _wire_required(po.kf, "REXS", "Kf"),
        Tf = _wire_required(po.tf, "REXS", "Tf"),
        T_f1 = _wire_required(po.t_f1, "REXS", "T_f1"),
        T_f2 = _wire_required(po.t_f2, "REXS", "T_f2"),
        feedback_flag = _wire_required(po.feedback_flag, "REXS", "feedback_flag"),
        K_ip = _wire_required(po.k_ip, "REXS", "K_ip"),
        K_ii = _wire_required(po.k_ii, "REXS", "K_ii"),
        Tp = _wire_required(po.tp, "REXS", "Tp"),
        Vf_lim = _or_default(po.vf_lim, nothing),
        Kh = _wire_required(po.kh, "REXS", "Kh"),
        Kc = _wire_required(po.kc, "REXS", "Kc"),
        Kd = _wire_required(po.kd, "REXS", "Kd"),
        Ke = _wire_required(po.ke, "REXS", "Ke"),
        Te = _wire_required(po.te, "REXS", "Te"),
        E_sat = _wire_to_psy(Tuple{Float64, Float64}, po.e_sat),
        Se = _wire_to_psy(Tuple{Float64, Float64}, po.se),
        F_1imf = _or_default(po.f_1imf, 0.0),
        limit_flag = _or_default(po.limit_flag, 0),
        Xc = _or_default(po.xc, 0.0),
        VC_max = _or_default(po.vc_max, 0.0),
        speed_flag = _or_default(po.speed_flag, false),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::REXS, refs::OpenAPIRefs)
    return PD.REXS(;
        id = component_id(refs, value),
        tr = get_Tr(value),
        k_vp = get_K_vp(value),
        k_vi = get_K_vi(value),
        vi_max = get_Vi_max(value),
        ta = get_Ta(value),
        tb1 = get_Tb1(value),
        tc1 = get_Tc1(value),
        tb2 = get_Tb2(value),
        tc2 = get_Tc2(value),
        vr_lim = _minmax_po(get_Vr_lim(value)),
        kf = get_Kf(value),
        tf = get_Tf(value),
        t_f1 = get_T_f1(value),
        t_f2 = get_T_f2(value),
        feedback_flag = get_feedback_flag(value),
        k_ip = get_K_ip(value),
        k_ii = get_K_ii(value),
        tp = get_Tp(value),
        vf_lim = _minmax_po(get_Vf_lim(value)),
        kh = get_Kh(value),
        kc = get_Kc(value),
        kd = get_Kd(value),
        ke = get_Ke(value),
        te = get_Te(value),
        e_sat = _psy_to_wire(get_E_sat(value)),
        se = _psy_to_wire(get_Se(value)),
        f_1imf = get_F_1imf(value),
        limit_flag = get_limit_flag(value),
        xc = get_Xc(value),
        vc_max = get_VC_max(value),
        speed_flag = get_speed_flag(value),
        v_ref = get_V_ref(value),
    )
end
