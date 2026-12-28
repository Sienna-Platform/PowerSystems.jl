#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ESAC7C <: ExcitationSystemDynamics
        Tr::Float64
        K_pr::Float64
        K_ir::Float64
        K_dr::Float64
        T_dr::Float64
        Vr_lim::MinMax
        K_pa::Float64
        K_ia::Float64
        Va_lim::MinMax
        Kp::Float64
        Kl::Float64
        K_f1::Float64
        K_f2::Float64
        K_f3::Float64
        T_f3::Float64
        Kc::Float64
        Kd::Float64
        Ke::Float64
        Te::Float64
        VFE_max::Float64
        VE_min::Float64
        E_sat::Tuple{Float64, Float64}
        Se::Tuple{Float64, Float64}
        SW1_Flag::Int
        SW2_Flag::Int
        Ki::Float64
        Xl::Float64
        thetap::Float64
        Kc1::Float64
        VB_max::Float64
        Kr::Float64
        V_ref::Float64
        thetap_rad::Float64
        saturation_coeffs::Tuple{Float64, Float64}
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

IEEE 421.5 (2016) type AC7C excitation system: an alternator with a rectifier, a voltage regulator and a field current regulator. The type AC7B has `SW1_Flag = 1`, `SW2_Flag = 1` and zero for `Ki`, `Kc1` and `VB_max`. AC7B or AC7C in PSS/E, and ESAC7B or ESAC7C in PSLF.

# Arguments
- `Tr::Float64`: Voltage measurement time constant (s), validation range: `(0, nothing)`
- `K_pr::Float64`: Voltage regulator proportional gain
- `K_ir::Float64`: Voltage regulator integral gain
- `K_dr::Float64`: Voltage regulator derivative gain
- `T_dr::Float64`: Voltage regulator derivative time constant (s), validation range: `(0, nothing)`
- `Vr_lim::MinMax`: Limits of the voltage regulator output `(Vr_min, Vr_max)` (pu)
- `K_pa::Float64`: Field current regulator proportional gain
- `K_ia::Float64`: Field current regulator integral gain
- `Va_lim::MinMax`: Limits of the field current regulator output `(Va_min, Va_max)` (pu)
- `Kp::Float64`: Potential gain of the power source. With zero the regulator output has no factor, validation range: `(0, nothing)`
- `Kl::Float64`: Factor of the exciter field current in the lower limit of the regulator voltage, validation range: `(0, nothing)`
- `K_f1::Float64`: Feedback gain of the generator field voltage
- `K_f2::Float64`: Feedback gain of the exciter field current
- `K_f3::Float64`: Rate feedback gain of the exciter field current
- `T_f3::Float64`: Rate feedback time constant, above zero (s), validation range: `(0, nothing)`
- `Kc::Float64`: Rectifier loading factor proportional to the commutating reactance, validation range: `(0, nothing)`
- `Kd::Float64`: Demagnetizing factor, function of the exciter reactances, validation range: `(0, nothing)`
- `Ke::Float64`: Exciter constant of the self-excited field
- `Te::Float64`: Exciter time constant, above zero (s), validation range: `(0, nothing)`
- `VFE_max::Float64`: Maximum exciter field current, above zero (pu), validation range: `(0, nothing)`
- `VE_min::Float64`: Minimum exciter voltage (pu), validation range: `(0, nothing)`
- `E_sat::Tuple{Float64, Float64}`: Exciter output voltages for the saturation factors: (E1, E2)
- `Se::Tuple{Float64, Float64}`: Exciter saturation factors at these voltages: (Se(E1), Se(E2))
- `SW1_Flag::Int`: (default: `1`) Power source: 1 from the terminal of the generator, 2 independent of it
- `SW2_Flag::Int`: (default: `1`) Factor of the regulator output: 1 the power source, 2 `Kr` times the field voltage
- `Ki::Float64`: (default: `0.0`) Current gain of the power source, validation range: `(0, nothing)`
- `Xl::Float64`: (default: `0.0`) Reactance of the power source (pu), validation range: `(0, nothing)`
- `thetap::Float64`: (default: `0.0`) Phase angle of the potential gain `Kp` (degrees), validation range: `(-90, 90)`
- `Kc1::Float64`: (default: `0.0`) Rectifier loading factor of the power source, validation range: `(0, nothing)`
- `VB_max::Float64`: (default: `0.0`) Maximum voltage of the power source. Zero means no limit (pu), validation range: `(0, nothing)`
- `Kr::Float64`: (default: `0.0`) Gain of the field voltage in the regulator output
- `V_ref::Float64`: (default: `1.0`) Reference Voltage Set-point (pu), validation range: `(0, nothing)`
- `thetap_rad::Float64`: (**Do not modify.**) Phase angle of the potential gain (radians)
- `saturation_coeffs::Tuple{Float64, Float64}`: (**Do not modify.**) Coefficients (A, B) of the saturation function
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vr: Integral of the voltage regulator,
	Vd: Derivative of the voltage regulator,
	Va: Integral of the field current regulator,
	Ve: Exciter voltage,
	Vf: Rate feedback
- `n_states::Int`: (**Do not modify.**) ESAC7C has 6 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) ESAC7C has 6 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct ESAC7C <: ExcitationSystemDynamics
    "Voltage measurement time constant (s)"
    Tr::Float64
    "Voltage regulator proportional gain"
    K_pr::Float64
    "Voltage regulator integral gain"
    K_ir::Float64
    "Voltage regulator derivative gain"
    K_dr::Float64
    "Voltage regulator derivative time constant (s)"
    T_dr::Float64
    "Limits of the voltage regulator output `(Vr_min, Vr_max)` (pu)"
    Vr_lim::MinMax
    "Field current regulator proportional gain"
    K_pa::Float64
    "Field current regulator integral gain"
    K_ia::Float64
    "Limits of the field current regulator output `(Va_min, Va_max)` (pu)"
    Va_lim::MinMax
    "Potential gain of the power source. With zero the regulator output has no factor"
    Kp::Float64
    "Factor of the exciter field current in the lower limit of the regulator voltage"
    Kl::Float64
    "Feedback gain of the generator field voltage"
    K_f1::Float64
    "Feedback gain of the exciter field current"
    K_f2::Float64
    "Rate feedback gain of the exciter field current"
    K_f3::Float64
    "Rate feedback time constant, above zero (s)"
    T_f3::Float64
    "Rectifier loading factor proportional to the commutating reactance"
    Kc::Float64
    "Demagnetizing factor, function of the exciter reactances"
    Kd::Float64
    "Exciter constant of the self-excited field"
    Ke::Float64
    "Exciter time constant, above zero (s)"
    Te::Float64
    "Maximum exciter field current, above zero (pu)"
    VFE_max::Float64
    "Minimum exciter voltage (pu)"
    VE_min::Float64
    "Exciter output voltages for the saturation factors: (E1, E2)"
    E_sat::Tuple{Float64, Float64}
    "Exciter saturation factors at these voltages: (Se(E1), Se(E2))"
    Se::Tuple{Float64, Float64}
    "Power source: 1 from the terminal of the generator, 2 independent of it"
    SW1_Flag::Int
    "Factor of the regulator output: 1 the power source, 2 `Kr` times the field voltage"
    SW2_Flag::Int
    "Current gain of the power source"
    Ki::Float64
    "Reactance of the power source (pu)"
    Xl::Float64
    "Phase angle of the potential gain `Kp` (degrees)"
    thetap::Float64
    "Rectifier loading factor of the power source"
    Kc1::Float64
    "Maximum voltage of the power source. Zero means no limit (pu)"
    VB_max::Float64
    "Gain of the field voltage in the regulator output"
    Kr::Float64
    "Reference Voltage Set-point (pu)"
    V_ref::Float64
    "(**Do not modify.**) Phase angle of the potential gain (radians)"
    thetap_rad::Float64
    "(**Do not modify.**) Coefficients (A, B) of the saturation function"
    saturation_coeffs::Tuple{Float64, Float64}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vr: Integral of the voltage regulator,
	Vd: Derivative of the voltage regulator,
	Va: Integral of the field current regulator,
	Ve: Exciter voltage,
	Vf: Rate feedback"
    states::Vector{Symbol}
    "(**Do not modify.**) ESAC7C has 6 states"
    n_states::Int
    "(**Do not modify.**) ESAC7C has 6 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function ESAC7C(Tr, K_pr, K_ir, K_dr, T_dr, Vr_lim, K_pa, K_ia, Va_lim, Kp, Kl, K_f1, K_f2, K_f3, T_f3, Kc, Kd, Ke, Te, VFE_max, VE_min, E_sat, Se, SW1_Flag=1, SW2_Flag=1, Ki=0.0, Xl=0.0, thetap=0.0, Kc1=0.0, VB_max=0.0, Kr=0.0, V_ref=1.0, ext=Dict{String, Any}(), )
    ESAC7C(Tr, K_pr, K_ir, K_dr, T_dr, Vr_lim, K_pa, K_ia, Va_lim, Kp, Kl, K_f1, K_f2, K_f3, T_f3, Kc, Kd, Ke, Te, VFE_max, VE_min, E_sat, Se, SW1_Flag, SW2_Flag, Ki, Xl, thetap, Kc1, VB_max, Kr, V_ref, thetap*π*inv(180), PowerSystems.get_avr_saturation(E_sat, Se), ext, [:Vt, :Vr, :Vd, :Va, :Ve, :Vf], 6, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function ESAC7C(; Tr, K_pr, K_ir, K_dr, T_dr, Vr_lim, K_pa, K_ia, Va_lim, Kp, Kl, K_f1, K_f2, K_f3, T_f3, Kc, Kd, Ke, Te, VFE_max, VE_min, E_sat, Se, SW1_Flag=1, SW2_Flag=1, Ki=0.0, Xl=0.0, thetap=0.0, Kc1=0.0, VB_max=0.0, Kr=0.0, V_ref=1.0, thetap_rad=thetap*π*inv(180), saturation_coeffs=PowerSystems.get_avr_saturation(E_sat, Se), ext=Dict{String, Any}(), states=[:Vt, :Vr, :Vd, :Va, :Ve, :Vf], n_states=6, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    ESAC7C(Tr, K_pr, K_ir, K_dr, T_dr, Vr_lim, K_pa, K_ia, Va_lim, Kp, Kl, K_f1, K_f2, K_f3, T_f3, Kc, Kd, Ke, Te, VFE_max, VE_min, E_sat, Se, SW1_Flag, SW2_Flag, Ki, Xl, thetap, Kc1, VB_max, Kr, V_ref, thetap_rad, saturation_coeffs, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function ESAC7C(::Nothing)
    ESAC7C(;
        Tr=0,
        K_pr=0,
        K_ir=0,
        K_dr=0,
        T_dr=0,
        Vr_lim=(min=0.0, max=0.0),
        K_pa=0,
        K_ia=0,
        Va_lim=(min=0.0, max=0.0),
        Kp=0,
        Kl=0,
        K_f1=0,
        K_f2=0,
        K_f3=0,
        T_f3=0,
        Kc=0,
        Kd=0,
        Ke=0,
        Te=0,
        VFE_max=0,
        VE_min=0,
        E_sat=(0.0, 0.0),
        Se=(0.0, 0.0),
        SW1_Flag=0,
        SW2_Flag=0,
        Ki=0,
        Xl=0,
        thetap=0,
        Kc1=0,
        VB_max=0,
        Kr=0,
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ESAC7C`](@ref) `Tr`."""
get_Tr(value::ESAC7C) = value.Tr
"""Get [`ESAC7C`](@ref) `K_pr`."""
get_K_pr(value::ESAC7C) = value.K_pr
"""Get [`ESAC7C`](@ref) `K_ir`."""
get_K_ir(value::ESAC7C) = value.K_ir
"""Get [`ESAC7C`](@ref) `K_dr`."""
get_K_dr(value::ESAC7C) = value.K_dr
"""Get [`ESAC7C`](@ref) `T_dr`."""
get_T_dr(value::ESAC7C) = value.T_dr
"""Get [`ESAC7C`](@ref) `Vr_lim`."""
get_Vr_lim(value::ESAC7C) = value.Vr_lim
"""Get [`ESAC7C`](@ref) `K_pa`."""
get_K_pa(value::ESAC7C) = value.K_pa
"""Get [`ESAC7C`](@ref) `K_ia`."""
get_K_ia(value::ESAC7C) = value.K_ia
"""Get [`ESAC7C`](@ref) `Va_lim`."""
get_Va_lim(value::ESAC7C) = value.Va_lim
"""Get [`ESAC7C`](@ref) `Kp`."""
get_Kp(value::ESAC7C) = value.Kp
"""Get [`ESAC7C`](@ref) `Kl`."""
get_Kl(value::ESAC7C) = value.Kl
"""Get [`ESAC7C`](@ref) `K_f1`."""
get_K_f1(value::ESAC7C) = value.K_f1
"""Get [`ESAC7C`](@ref) `K_f2`."""
get_K_f2(value::ESAC7C) = value.K_f2
"""Get [`ESAC7C`](@ref) `K_f3`."""
get_K_f3(value::ESAC7C) = value.K_f3
"""Get [`ESAC7C`](@ref) `T_f3`."""
get_T_f3(value::ESAC7C) = value.T_f3
"""Get [`ESAC7C`](@ref) `Kc`."""
get_Kc(value::ESAC7C) = value.Kc
"""Get [`ESAC7C`](@ref) `Kd`."""
get_Kd(value::ESAC7C) = value.Kd
"""Get [`ESAC7C`](@ref) `Ke`."""
get_Ke(value::ESAC7C) = value.Ke
"""Get [`ESAC7C`](@ref) `Te`."""
get_Te(value::ESAC7C) = value.Te
"""Get [`ESAC7C`](@ref) `VFE_max`."""
get_VFE_max(value::ESAC7C) = value.VFE_max
"""Get [`ESAC7C`](@ref) `VE_min`."""
get_VE_min(value::ESAC7C) = value.VE_min
"""Get [`ESAC7C`](@ref) `E_sat`."""
get_E_sat(value::ESAC7C) = value.E_sat
"""Get [`ESAC7C`](@ref) `Se`."""
get_Se(value::ESAC7C) = value.Se
"""Get [`ESAC7C`](@ref) `SW1_Flag`."""
get_SW1_Flag(value::ESAC7C) = value.SW1_Flag
"""Get [`ESAC7C`](@ref) `SW2_Flag`."""
get_SW2_Flag(value::ESAC7C) = value.SW2_Flag
"""Get [`ESAC7C`](@ref) `Ki`."""
get_Ki(value::ESAC7C) = value.Ki
"""Get [`ESAC7C`](@ref) `Xl`."""
get_Xl(value::ESAC7C) = value.Xl
"""Get [`ESAC7C`](@ref) `thetap`."""
get_thetap(value::ESAC7C) = value.thetap
"""Get [`ESAC7C`](@ref) `Kc1`."""
get_Kc1(value::ESAC7C) = value.Kc1
"""Get [`ESAC7C`](@ref) `VB_max`."""
get_VB_max(value::ESAC7C) = value.VB_max
"""Get [`ESAC7C`](@ref) `Kr`."""
get_Kr(value::ESAC7C) = value.Kr
"""Get [`ESAC7C`](@ref) `V_ref`."""
get_V_ref(value::ESAC7C) = value.V_ref
"""Get [`ESAC7C`](@ref) `thetap_rad`."""
get_thetap_rad(value::ESAC7C) = value.thetap_rad
"""Get [`ESAC7C`](@ref) `saturation_coeffs`."""
get_saturation_coeffs(value::ESAC7C) = value.saturation_coeffs
"""Get [`ESAC7C`](@ref) `ext`."""
get_ext(value::ESAC7C) = value.ext
"""Get [`ESAC7C`](@ref) `states`."""
get_states(value::ESAC7C) = value.states
"""Get [`ESAC7C`](@ref) `n_states`."""
get_n_states(value::ESAC7C) = value.n_states
"""Get [`ESAC7C`](@ref) `states_types`."""
get_states_types(value::ESAC7C) = value.states_types
"""Get [`ESAC7C`](@ref) `internal`."""
get_internal(value::ESAC7C) = value.internal

"""Set [`ESAC7C`](@ref) `Tr`."""
set_Tr!(value::ESAC7C, val) = value.Tr = val
"""Set [`ESAC7C`](@ref) `K_pr`."""
set_K_pr!(value::ESAC7C, val) = value.K_pr = val
"""Set [`ESAC7C`](@ref) `K_ir`."""
set_K_ir!(value::ESAC7C, val) = value.K_ir = val
"""Set [`ESAC7C`](@ref) `K_dr`."""
set_K_dr!(value::ESAC7C, val) = value.K_dr = val
"""Set [`ESAC7C`](@ref) `T_dr`."""
set_T_dr!(value::ESAC7C, val) = value.T_dr = val
"""Set [`ESAC7C`](@ref) `Vr_lim`."""
set_Vr_lim!(value::ESAC7C, val) = value.Vr_lim = val
"""Set [`ESAC7C`](@ref) `K_pa`."""
set_K_pa!(value::ESAC7C, val) = value.K_pa = val
"""Set [`ESAC7C`](@ref) `K_ia`."""
set_K_ia!(value::ESAC7C, val) = value.K_ia = val
"""Set [`ESAC7C`](@ref) `Va_lim`."""
set_Va_lim!(value::ESAC7C, val) = value.Va_lim = val
"""Set [`ESAC7C`](@ref) `Kp`."""
set_Kp!(value::ESAC7C, val) = value.Kp = val
"""Set [`ESAC7C`](@ref) `Kl`."""
set_Kl!(value::ESAC7C, val) = value.Kl = val
"""Set [`ESAC7C`](@ref) `K_f1`."""
set_K_f1!(value::ESAC7C, val) = value.K_f1 = val
"""Set [`ESAC7C`](@ref) `K_f2`."""
set_K_f2!(value::ESAC7C, val) = value.K_f2 = val
"""Set [`ESAC7C`](@ref) `K_f3`."""
set_K_f3!(value::ESAC7C, val) = value.K_f3 = val
"""Set [`ESAC7C`](@ref) `T_f3`."""
set_T_f3!(value::ESAC7C, val) = value.T_f3 = val
"""Set [`ESAC7C`](@ref) `Kc`."""
set_Kc!(value::ESAC7C, val) = value.Kc = val
"""Set [`ESAC7C`](@ref) `Kd`."""
set_Kd!(value::ESAC7C, val) = value.Kd = val
"""Set [`ESAC7C`](@ref) `Ke`."""
set_Ke!(value::ESAC7C, val) = value.Ke = val
"""Set [`ESAC7C`](@ref) `Te`."""
set_Te!(value::ESAC7C, val) = value.Te = val
"""Set [`ESAC7C`](@ref) `VFE_max`."""
set_VFE_max!(value::ESAC7C, val) = value.VFE_max = val
"""Set [`ESAC7C`](@ref) `VE_min`."""
set_VE_min!(value::ESAC7C, val) = value.VE_min = val
"""Set [`ESAC7C`](@ref) `E_sat`."""
set_E_sat!(value::ESAC7C, val) = value.E_sat = val
"""Set [`ESAC7C`](@ref) `Se`."""
set_Se!(value::ESAC7C, val) = value.Se = val
"""Set [`ESAC7C`](@ref) `SW1_Flag`."""
set_SW1_Flag!(value::ESAC7C, val) = value.SW1_Flag = val
"""Set [`ESAC7C`](@ref) `SW2_Flag`."""
set_SW2_Flag!(value::ESAC7C, val) = value.SW2_Flag = val
"""Set [`ESAC7C`](@ref) `Ki`."""
set_Ki!(value::ESAC7C, val) = value.Ki = val
"""Set [`ESAC7C`](@ref) `Xl`."""
set_Xl!(value::ESAC7C, val) = value.Xl = val
"""Set [`ESAC7C`](@ref) `Kc1`."""
set_Kc1!(value::ESAC7C, val) = value.Kc1 = val
"""Set [`ESAC7C`](@ref) `VB_max`."""
set_VB_max!(value::ESAC7C, val) = value.VB_max = val
"""Set [`ESAC7C`](@ref) `Kr`."""
set_Kr!(value::ESAC7C, val) = value.Kr = val
"""Set [`ESAC7C`](@ref) `V_ref`."""
set_V_ref!(value::ESAC7C, val) = value.V_ref = val
"""Set [`ESAC7C`](@ref) `thetap_rad`."""
set_thetap_rad!(value::ESAC7C, val) = value.thetap_rad = val
"""Set [`ESAC7C`](@ref) `saturation_coeffs`."""
set_saturation_coeffs!(value::ESAC7C, val) = value.saturation_coeffs = val
"""Set [`ESAC7C`](@ref) `ext`."""
set_ext!(value::ESAC7C, val) = value.ext = val
"""Set [`ESAC7C`](@ref) `states_types`."""
set_states_types!(value::ESAC7C, val) = value.states_types = val



function from_openapi(po::PD.ESAC7C, refs::OpenAPIRefs)
    return ESAC7C(;
        Tr = _wire_required(po.tr, "ESAC7C", "Tr"),
        K_pr = _wire_required(po.k_pr, "ESAC7C", "K_pr"),
        K_ir = _wire_required(po.k_ir, "ESAC7C", "K_ir"),
        K_dr = _wire_required(po.k_dr, "ESAC7C", "K_dr"),
        T_dr = _wire_required(po.t_dr, "ESAC7C", "T_dr"),
        Vr_lim = _or_default(po.vr_lim, nothing),
        K_pa = _wire_required(po.k_pa, "ESAC7C", "K_pa"),
        K_ia = _wire_required(po.k_ia, "ESAC7C", "K_ia"),
        Va_lim = _or_default(po.va_lim, nothing),
        Kp = _wire_required(po.kp, "ESAC7C", "Kp"),
        Kl = _wire_required(po.kl, "ESAC7C", "Kl"),
        K_f1 = _wire_required(po.k_f1, "ESAC7C", "K_f1"),
        K_f2 = _wire_required(po.k_f2, "ESAC7C", "K_f2"),
        K_f3 = _wire_required(po.k_f3, "ESAC7C", "K_f3"),
        T_f3 = _wire_required(po.t_f3, "ESAC7C", "T_f3"),
        Kc = _wire_required(po.kc, "ESAC7C", "Kc"),
        Kd = _wire_required(po.kd, "ESAC7C", "Kd"),
        Ke = _wire_required(po.ke, "ESAC7C", "Ke"),
        Te = _wire_required(po.te, "ESAC7C", "Te"),
        VFE_max = _wire_required(po.vfe_max, "ESAC7C", "VFE_max"),
        VE_min = _wire_required(po.ve_min, "ESAC7C", "VE_min"),
        E_sat = _wire_to_psy(Tuple{Float64, Float64}, po.e_sat),
        Se = _wire_to_psy(Tuple{Float64, Float64}, po.se),
        SW1_Flag = _or_default(po.sw1_flag, 1),
        SW2_Flag = _or_default(po.sw2_flag, 1),
        Ki = _or_default(po.ki, 0.0),
        Xl = _or_default(po.xl, 0.0),
        thetap = _or_default(po.thetap, 0.0),
        Kc1 = _or_default(po.kc1, 0.0),
        VB_max = _or_default(po.vb_max, 0.0),
        Kr = _or_default(po.kr, 0.0),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::ESAC7C, refs::OpenAPIRefs)
    return PD.ESAC7C(;
        id = component_id(refs, value),
        tr = get_Tr(value),
        k_pr = get_K_pr(value),
        k_ir = get_K_ir(value),
        k_dr = get_K_dr(value),
        t_dr = get_T_dr(value),
        vr_lim = _minmax_po(get_Vr_lim(value)),
        k_pa = get_K_pa(value),
        k_ia = get_K_ia(value),
        va_lim = _minmax_po(get_Va_lim(value)),
        kp = get_Kp(value),
        kl = get_Kl(value),
        k_f1 = get_K_f1(value),
        k_f2 = get_K_f2(value),
        k_f3 = get_K_f3(value),
        t_f3 = get_T_f3(value),
        kc = get_Kc(value),
        kd = get_Kd(value),
        ke = get_Ke(value),
        te = get_Te(value),
        vfe_max = get_VFE_max(value),
        ve_min = get_VE_min(value),
        e_sat = _psy_to_wire(get_E_sat(value)),
        se = _psy_to_wire(get_Se(value)),
        sw1_flag = get_SW1_Flag(value),
        sw2_flag = get_SW2_Flag(value),
        ki = get_Ki(value),
        xl = get_Xl(value),
        thetap = get_thetap(value),
        kc1 = get_Kc1(value),
        vb_max = get_VB_max(value),
        kr = get_Kr(value),
        v_ref = get_V_ref(value),
    )
end
