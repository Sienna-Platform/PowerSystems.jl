#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ESST4C <: ExcitationSystemDynamics
        Tr::Float64
        K_pr::Float64
        K_ir::Float64
        Vr_lim::MinMax
        K_pm::Float64
        K_im::Float64
        Vm_lim::MinMax
        Ta::Float64
        Va_lim::MinMax
        Kg::Float64
        Tg::Float64
        VG_max::Float64
        Kp::Float64
        Ki::Float64
        Xl::Float64
        thetap::Float64
        Kc::Float64
        VB_max::Float64
        SW1_Flag::Int
        V_ref::Float64
        thetap_rad::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

IEEE 421.5 (2016) type ST4C static excitation system: a voltage regulator, a field voltage regulator and a compound source. ST4C in PSS/E, and ESST4C in PSLF.

# Arguments
- `Tr::Float64`: Voltage measurement time constant (s), validation range: `(0, nothing)`
- `K_pr::Float64`: Voltage regulator proportional gain
- `K_ir::Float64`: Voltage regulator integral gain
- `Vr_lim::MinMax`: Limits of the voltage regulator output `(Vr_min, Vr_max)` (pu)
- `K_pm::Float64`: Field voltage regulator proportional gain
- `K_im::Float64`: Field voltage regulator integral gain
- `Vm_lim::MinMax`: Limits of the field voltage regulator output `(Vm_min, Vm_max)` (pu)
- `Ta::Float64`: Time constant of the bridge (s), validation range: `(0, nothing)`
- `Va_lim::MinMax`: Limits of the bridge `(Va_min, Va_max)` (pu)
- `Kg::Float64`: Feedback gain of the field voltage regulator
- `Tg::Float64`: Feedback time constant of the field voltage regulator (s), validation range: `(0, nothing)`
- `VG_max::Float64`: Maximum feedback of the field voltage regulator (pu), validation range: `(0, nothing)`
- `Kp::Float64`: Potential gain of the power source, validation range: `(0, nothing)`
- `Ki::Float64`: Current gain of the power source, validation range: `(0, nothing)`
- `Xl::Float64`: Reactance of the power source (pu), validation range: `(0, nothing)`
- `thetap::Float64`: Phase angle of the potential gain `Kp` (degrees), validation range: `(-90, 90)`
- `Kc::Float64`: Rectifier loading factor proportional to the commutating reactance, validation range: `(0, nothing)`
- `VB_max::Float64`: Maximum voltage of the power source (pu), validation range: `(0, nothing)`
- `SW1_Flag::Int`: (default: `1`) Power source: 1 from the terminal of the generator, 2 independent of it
- `V_ref::Float64`: (default: `1.0`) Reference Voltage Set-point (pu), validation range: `(0, nothing)`
- `thetap_rad::Float64`: (**Do not modify.**) Phase angle of the potential gain (radians)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vr: Integral of the voltage regulator,
	Vm: Integral of the field voltage regulator,
	Va: Bridge output,
	Vg: Feedback of the field voltage
- `n_states::Int`: (**Do not modify.**) ESST4C has 5 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) ESST4C has 5 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct ESST4C <: ExcitationSystemDynamics
    "Voltage measurement time constant (s)"
    Tr::Float64
    "Voltage regulator proportional gain"
    K_pr::Float64
    "Voltage regulator integral gain"
    K_ir::Float64
    "Limits of the voltage regulator output `(Vr_min, Vr_max)` (pu)"
    Vr_lim::MinMax
    "Field voltage regulator proportional gain"
    K_pm::Float64
    "Field voltage regulator integral gain"
    K_im::Float64
    "Limits of the field voltage regulator output `(Vm_min, Vm_max)` (pu)"
    Vm_lim::MinMax
    "Time constant of the bridge (s)"
    Ta::Float64
    "Limits of the bridge `(Va_min, Va_max)` (pu)"
    Va_lim::MinMax
    "Feedback gain of the field voltage regulator"
    Kg::Float64
    "Feedback time constant of the field voltage regulator (s)"
    Tg::Float64
    "Maximum feedback of the field voltage regulator (pu)"
    VG_max::Float64
    "Potential gain of the power source"
    Kp::Float64
    "Current gain of the power source"
    Ki::Float64
    "Reactance of the power source (pu)"
    Xl::Float64
    "Phase angle of the potential gain `Kp` (degrees)"
    thetap::Float64
    "Rectifier loading factor proportional to the commutating reactance"
    Kc::Float64
    "Maximum voltage of the power source (pu)"
    VB_max::Float64
    "Power source: 1 from the terminal of the generator, 2 independent of it"
    SW1_Flag::Int
    "Reference Voltage Set-point (pu)"
    V_ref::Float64
    "(**Do not modify.**) Phase angle of the potential gain (radians)"
    thetap_rad::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vr: Integral of the voltage regulator,
	Vm: Integral of the field voltage regulator,
	Va: Bridge output,
	Vg: Feedback of the field voltage"
    states::Vector{Symbol}
    "(**Do not modify.**) ESST4C has 5 states"
    n_states::Int
    "(**Do not modify.**) ESST4C has 5 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function ESST4C(Tr, K_pr, K_ir, Vr_lim, K_pm, K_im, Vm_lim, Ta, Va_lim, Kg, Tg, VG_max, Kp, Ki, Xl, thetap, Kc, VB_max, SW1_Flag=1, V_ref=1.0, ext=Dict{String, Any}(), )
    ESST4C(Tr, K_pr, K_ir, Vr_lim, K_pm, K_im, Vm_lim, Ta, Va_lim, Kg, Tg, VG_max, Kp, Ki, Xl, thetap, Kc, VB_max, SW1_Flag, V_ref, thetap*π*inv(180), ext, [:Vt, :Vr, :Vm, :Va, :Vg], 5, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function ESST4C(; Tr, K_pr, K_ir, Vr_lim, K_pm, K_im, Vm_lim, Ta, Va_lim, Kg, Tg, VG_max, Kp, Ki, Xl, thetap, Kc, VB_max, SW1_Flag=1, V_ref=1.0, thetap_rad=thetap*π*inv(180), ext=Dict{String, Any}(), states=[:Vt, :Vr, :Vm, :Va, :Vg], n_states=5, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    ESST4C(Tr, K_pr, K_ir, Vr_lim, K_pm, K_im, Vm_lim, Ta, Va_lim, Kg, Tg, VG_max, Kp, Ki, Xl, thetap, Kc, VB_max, SW1_Flag, V_ref, thetap_rad, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function ESST4C(::Nothing)
    ESST4C(;
        Tr=0,
        K_pr=0,
        K_ir=0,
        Vr_lim=(min=0.0, max=0.0),
        K_pm=0,
        K_im=0,
        Vm_lim=(min=0.0, max=0.0),
        Ta=0,
        Va_lim=(min=0.0, max=0.0),
        Kg=0,
        Tg=0,
        VG_max=0,
        Kp=0,
        Ki=0,
        Xl=0,
        thetap=0,
        Kc=0,
        VB_max=0,
        SW1_Flag=0,
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ESST4C`](@ref) `Tr`."""
get_Tr(value::ESST4C) = value.Tr
"""Get [`ESST4C`](@ref) `K_pr`."""
get_K_pr(value::ESST4C) = value.K_pr
"""Get [`ESST4C`](@ref) `K_ir`."""
get_K_ir(value::ESST4C) = value.K_ir
"""Get [`ESST4C`](@ref) `Vr_lim`."""
get_Vr_lim(value::ESST4C) = value.Vr_lim
"""Get [`ESST4C`](@ref) `K_pm`."""
get_K_pm(value::ESST4C) = value.K_pm
"""Get [`ESST4C`](@ref) `K_im`."""
get_K_im(value::ESST4C) = value.K_im
"""Get [`ESST4C`](@ref) `Vm_lim`."""
get_Vm_lim(value::ESST4C) = value.Vm_lim
"""Get [`ESST4C`](@ref) `Ta`."""
get_Ta(value::ESST4C) = value.Ta
"""Get [`ESST4C`](@ref) `Va_lim`."""
get_Va_lim(value::ESST4C) = value.Va_lim
"""Get [`ESST4C`](@ref) `Kg`."""
get_Kg(value::ESST4C) = value.Kg
"""Get [`ESST4C`](@ref) `Tg`."""
get_Tg(value::ESST4C) = value.Tg
"""Get [`ESST4C`](@ref) `VG_max`."""
get_VG_max(value::ESST4C) = value.VG_max
"""Get [`ESST4C`](@ref) `Kp`."""
get_Kp(value::ESST4C) = value.Kp
"""Get [`ESST4C`](@ref) `Ki`."""
get_Ki(value::ESST4C) = value.Ki
"""Get [`ESST4C`](@ref) `Xl`."""
get_Xl(value::ESST4C) = value.Xl
"""Get [`ESST4C`](@ref) `thetap`."""
get_thetap(value::ESST4C) = value.thetap
"""Get [`ESST4C`](@ref) `Kc`."""
get_Kc(value::ESST4C) = value.Kc
"""Get [`ESST4C`](@ref) `VB_max`."""
get_VB_max(value::ESST4C) = value.VB_max
"""Get [`ESST4C`](@ref) `SW1_Flag`."""
get_SW1_Flag(value::ESST4C) = value.SW1_Flag
"""Get [`ESST4C`](@ref) `V_ref`."""
get_V_ref(value::ESST4C) = value.V_ref
"""Get [`ESST4C`](@ref) `thetap_rad`."""
get_thetap_rad(value::ESST4C) = value.thetap_rad
"""Get [`ESST4C`](@ref) `ext`."""
get_ext(value::ESST4C) = value.ext
"""Get [`ESST4C`](@ref) `states`."""
get_states(value::ESST4C) = value.states
"""Get [`ESST4C`](@ref) `n_states`."""
get_n_states(value::ESST4C) = value.n_states
"""Get [`ESST4C`](@ref) `states_types`."""
get_states_types(value::ESST4C) = value.states_types
"""Get [`ESST4C`](@ref) `internal`."""
get_internal(value::ESST4C) = value.internal

"""Set [`ESST4C`](@ref) `Tr`."""
set_Tr!(value::ESST4C, val) = value.Tr = val
"""Set [`ESST4C`](@ref) `K_pr`."""
set_K_pr!(value::ESST4C, val) = value.K_pr = val
"""Set [`ESST4C`](@ref) `K_ir`."""
set_K_ir!(value::ESST4C, val) = value.K_ir = val
"""Set [`ESST4C`](@ref) `Vr_lim`."""
set_Vr_lim!(value::ESST4C, val) = value.Vr_lim = val
"""Set [`ESST4C`](@ref) `K_pm`."""
set_K_pm!(value::ESST4C, val) = value.K_pm = val
"""Set [`ESST4C`](@ref) `K_im`."""
set_K_im!(value::ESST4C, val) = value.K_im = val
"""Set [`ESST4C`](@ref) `Vm_lim`."""
set_Vm_lim!(value::ESST4C, val) = value.Vm_lim = val
"""Set [`ESST4C`](@ref) `Ta`."""
set_Ta!(value::ESST4C, val) = value.Ta = val
"""Set [`ESST4C`](@ref) `Va_lim`."""
set_Va_lim!(value::ESST4C, val) = value.Va_lim = val
"""Set [`ESST4C`](@ref) `Kg`."""
set_Kg!(value::ESST4C, val) = value.Kg = val
"""Set [`ESST4C`](@ref) `Tg`."""
set_Tg!(value::ESST4C, val) = value.Tg = val
"""Set [`ESST4C`](@ref) `VG_max`."""
set_VG_max!(value::ESST4C, val) = value.VG_max = val
"""Set [`ESST4C`](@ref) `Kp`."""
set_Kp!(value::ESST4C, val) = value.Kp = val
"""Set [`ESST4C`](@ref) `Ki`."""
set_Ki!(value::ESST4C, val) = value.Ki = val
"""Set [`ESST4C`](@ref) `Xl`."""
set_Xl!(value::ESST4C, val) = value.Xl = val
"""Set [`ESST4C`](@ref) `Kc`."""
set_Kc!(value::ESST4C, val) = value.Kc = val
"""Set [`ESST4C`](@ref) `VB_max`."""
set_VB_max!(value::ESST4C, val) = value.VB_max = val
"""Set [`ESST4C`](@ref) `SW1_Flag`."""
set_SW1_Flag!(value::ESST4C, val) = value.SW1_Flag = val
"""Set [`ESST4C`](@ref) `V_ref`."""
set_V_ref!(value::ESST4C, val) = value.V_ref = val
"""Set [`ESST4C`](@ref) `thetap_rad`."""
set_thetap_rad!(value::ESST4C, val) = value.thetap_rad = val
"""Set [`ESST4C`](@ref) `ext`."""
set_ext!(value::ESST4C, val) = value.ext = val
"""Set [`ESST4C`](@ref) `states_types`."""
set_states_types!(value::ESST4C, val) = value.states_types = val



function from_openapi(po::PD.ESST4C, refs::OpenAPIRefs)
    return ESST4C(;
        Tr = _wire_required(po.tr, "ESST4C", "Tr"),
        K_pr = _wire_required(po.k_pr, "ESST4C", "K_pr"),
        K_ir = _wire_required(po.k_ir, "ESST4C", "K_ir"),
        Vr_lim = _or_default(po.vr_lim, nothing),
        K_pm = _wire_required(po.k_pm, "ESST4C", "K_pm"),
        K_im = _wire_required(po.k_im, "ESST4C", "K_im"),
        Vm_lim = _or_default(po.vm_lim, nothing),
        Ta = _wire_required(po.ta, "ESST4C", "Ta"),
        Va_lim = _or_default(po.va_lim, nothing),
        Kg = _wire_required(po.kg, "ESST4C", "Kg"),
        Tg = _wire_required(po.tg, "ESST4C", "Tg"),
        VG_max = _wire_required(po.vg_max, "ESST4C", "VG_max"),
        Kp = _wire_required(po.kp, "ESST4C", "Kp"),
        Ki = _wire_required(po.ki, "ESST4C", "Ki"),
        Xl = _wire_required(po.xl, "ESST4C", "Xl"),
        thetap = _wire_required(po.thetap, "ESST4C", "thetap"),
        Kc = _wire_required(po.kc, "ESST4C", "Kc"),
        VB_max = _wire_required(po.vb_max, "ESST4C", "VB_max"),
        SW1_Flag = _or_default(po.sw1_flag, 1),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::ESST4C, refs::OpenAPIRefs)
    return PD.ESST4C(;
        id = component_id(refs, value),
        tr = get_Tr(value),
        k_pr = get_K_pr(value),
        k_ir = get_K_ir(value),
        vr_lim = _minmax_po(get_Vr_lim(value)),
        k_pm = get_K_pm(value),
        k_im = get_K_im(value),
        vm_lim = _minmax_po(get_Vm_lim(value)),
        ta = get_Ta(value),
        va_lim = _minmax_po(get_Va_lim(value)),
        kg = get_Kg(value),
        tg = get_Tg(value),
        vg_max = get_VG_max(value),
        kp = get_Kp(value),
        ki = get_Ki(value),
        xl = get_Xl(value),
        thetap = get_thetap(value),
        kc = get_Kc(value),
        vb_max = get_VB_max(value),
        sw1_flag = get_SW1_Flag(value),
        v_ref = get_V_ref(value),
    )
end
