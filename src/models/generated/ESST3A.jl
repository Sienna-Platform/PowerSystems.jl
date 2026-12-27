#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ESST3A <: ExcitationSystemDynamics
        Tr::Float64
        Vi_lim::MinMax
        Km::Float64
        Tc::Float64
        Tb::Float64
        Ka::Float64
        Ta::Float64
        Vr_lim::MinMax
        Kg::Float64
        Kp::Float64
        Ki::Float64
        VB_max::Float64
        Kc::Float64
        Xl::Float64
        VG_max::Float64
        thetap::Float64
        Tm::Float64
        Vm_lim::MinMax
        V_ref::Float64
        thetap_rad::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

IEEE Type ST3A static exciter: a voltage regulator, an inner field voltage regulator, and a controlled rectifier with a compound source, which uses the voltage and the current of the terminal. ESST3A in PSS/E. Block diagram: <https://www.powerworld.com/WebHelp/Content/TransientModels_HTML/Exciter%20ESST3A.htm>

# Arguments
- `Tr::Float64`: Voltage measurement time constant (s), validation range: `(0, nothing)`
- `Vi_lim::MinMax`: Limits of the voltage error `(Vi_min, Vi_max)` (pu)
- `Km::Float64`: Gain of the inner regulator, above zero, validation range: `(0, nothing)`
- `Tc::Float64`: Lead time constant of the regulator (s), validation range: `(0, nothing)`
- `Tb::Float64`: Lag time constant of the regulator (s), validation range: `(0, nothing)`
- `Ka::Float64`: Gain of the regulator, above zero, validation range: `(0, nothing)`
- `Ta::Float64`: Time constant of the regulator (s), validation range: `(0, nothing)`
- `Vr_lim::MinMax`: Limits of the regulator output `(Vr_min, Vr_max)` (pu)
- `Kg::Float64`: Feedback gain of the inner regulator, validation range: `(0, nothing)`
- `Kp::Float64`: Gain of the voltage in the source, validation range: `(0, nothing)`
- `Ki::Float64`: Gain of the current in the source, validation range: `(0, nothing)`
- `VB_max::Float64`: Maximum source voltage (pu), validation range: `(0, nothing)`
- `Kc::Float64`: Rectifier loading factor proportional to the commutating reactance, validation range: `(0, nothing)`
- `Xl::Float64`: Reactance of the source (pu), validation range: `(0, nothing)`
- `VG_max::Float64`: Maximum feedback voltage of the inner regulator (pu), validation range: `(0, nothing)`
- `thetap::Float64`: Phase angle of the voltage gain `Kp` (degrees), validation range: `(-90, 90)`
- `Tm::Float64`: Time constant of the inner regulator, above zero (s), validation range: `(0, nothing)`
- `Vm_lim::MinMax`: Limits of the inner regulator output `(Vm_min, Vm_max)` (pu)
- `V_ref::Float64`: (default: `1.0`) Reference Voltage Set-point (pu), validation range: `(0, nothing)`
- `thetap_rad::Float64`: (**Do not modify.**) Phase angle of the voltage gain (radians)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vr1: Lead-lag block,
	Vr2: Regulator output,
	Vm: Inner regulator output
- `n_states::Int`: (**Do not modify.**) ESST3A has 4 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) ESST3A has 4 states
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct ESST3A <: ExcitationSystemDynamics
    "Voltage measurement time constant (s)"
    Tr::Float64
    "Limits of the voltage error `(Vi_min, Vi_max)` (pu)"
    Vi_lim::MinMax
    "Gain of the inner regulator, above zero"
    Km::Float64
    "Lead time constant of the regulator (s)"
    Tc::Float64
    "Lag time constant of the regulator (s)"
    Tb::Float64
    "Gain of the regulator, above zero"
    Ka::Float64
    "Time constant of the regulator (s)"
    Ta::Float64
    "Limits of the regulator output `(Vr_min, Vr_max)` (pu)"
    Vr_lim::MinMax
    "Feedback gain of the inner regulator"
    Kg::Float64
    "Gain of the voltage in the source"
    Kp::Float64
    "Gain of the current in the source"
    Ki::Float64
    "Maximum source voltage (pu)"
    VB_max::Float64
    "Rectifier loading factor proportional to the commutating reactance"
    Kc::Float64
    "Reactance of the source (pu)"
    Xl::Float64
    "Maximum feedback voltage of the inner regulator (pu)"
    VG_max::Float64
    "Phase angle of the voltage gain `Kp` (degrees)"
    thetap::Float64
    "Time constant of the inner regulator, above zero (s)"
    Tm::Float64
    "Limits of the inner regulator output `(Vm_min, Vm_max)` (pu)"
    Vm_lim::MinMax
    "Reference Voltage Set-point (pu)"
    V_ref::Float64
    "(**Do not modify.**) Phase angle of the voltage gain (radians)"
    thetap_rad::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	Vt: Measured terminal voltage,
	Vr1: Lead-lag block,
	Vr2: Regulator output,
	Vm: Inner regulator output"
    states::Vector{Symbol}
    "(**Do not modify.**) ESST3A has 4 states"
    n_states::Int
    "(**Do not modify.**) ESST3A has 4 states"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function ESST3A(Tr, Vi_lim, Km, Tc, Tb, Ka, Ta, Vr_lim, Kg, Kp, Ki, VB_max, Kc, Xl, VG_max, thetap, Tm, Vm_lim, V_ref=1.0, ext=Dict{String, Any}(), )
    ESST3A(Tr, Vi_lim, Km, Tc, Tb, Ka, Ta, Vr_lim, Kg, Kp, Ki, VB_max, Kc, Xl, VG_max, thetap, Tm, Vm_lim, V_ref, thetap*π*inv(180), ext, [:Vt, :Vr1, :Vr2, :Vm], 4, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function ESST3A(; Tr, Vi_lim, Km, Tc, Tb, Ka, Ta, Vr_lim, Kg, Kp, Ki, VB_max, Kc, Xl, VG_max, thetap, Tm, Vm_lim, V_ref=1.0, thetap_rad=thetap*π*inv(180), ext=Dict{String, Any}(), states=[:Vt, :Vr1, :Vr2, :Vm], n_states=4, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    ESST3A(Tr, Vi_lim, Km, Tc, Tb, Ka, Ta, Vr_lim, Kg, Kp, Ki, VB_max, Kc, Xl, VG_max, thetap, Tm, Vm_lim, V_ref, thetap_rad, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function ESST3A(::Nothing)
    ESST3A(;
        Tr=0,
        Vi_lim=(min=0.0, max=0.0),
        Km=0,
        Tc=0,
        Tb=0,
        Ka=0,
        Ta=0,
        Vr_lim=(min=0.0, max=0.0),
        Kg=0,
        Kp=0,
        Ki=0,
        VB_max=0,
        Kc=0,
        Xl=0,
        VG_max=0,
        thetap=0,
        Tm=0,
        Vm_lim=(min=0.0, max=0.0),
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ESST3A`](@ref) `Tr`."""
get_Tr(value::ESST3A) = value.Tr
"""Get [`ESST3A`](@ref) `Vi_lim`."""
get_Vi_lim(value::ESST3A) = value.Vi_lim
"""Get [`ESST3A`](@ref) `Km`."""
get_Km(value::ESST3A) = value.Km
"""Get [`ESST3A`](@ref) `Tc`."""
get_Tc(value::ESST3A) = value.Tc
"""Get [`ESST3A`](@ref) `Tb`."""
get_Tb(value::ESST3A) = value.Tb
"""Get [`ESST3A`](@ref) `Ka`."""
get_Ka(value::ESST3A) = value.Ka
"""Get [`ESST3A`](@ref) `Ta`."""
get_Ta(value::ESST3A) = value.Ta
"""Get [`ESST3A`](@ref) `Vr_lim`."""
get_Vr_lim(value::ESST3A) = value.Vr_lim
"""Get [`ESST3A`](@ref) `Kg`."""
get_Kg(value::ESST3A) = value.Kg
"""Get [`ESST3A`](@ref) `Kp`."""
get_Kp(value::ESST3A) = value.Kp
"""Get [`ESST3A`](@ref) `Ki`."""
get_Ki(value::ESST3A) = value.Ki
"""Get [`ESST3A`](@ref) `VB_max`."""
get_VB_max(value::ESST3A) = value.VB_max
"""Get [`ESST3A`](@ref) `Kc`."""
get_Kc(value::ESST3A) = value.Kc
"""Get [`ESST3A`](@ref) `Xl`."""
get_Xl(value::ESST3A) = value.Xl
"""Get [`ESST3A`](@ref) `VG_max`."""
get_VG_max(value::ESST3A) = value.VG_max
"""Get [`ESST3A`](@ref) `thetap`."""
get_thetap(value::ESST3A) = value.thetap
"""Get [`ESST3A`](@ref) `Tm`."""
get_Tm(value::ESST3A) = value.Tm
"""Get [`ESST3A`](@ref) `Vm_lim`."""
get_Vm_lim(value::ESST3A) = value.Vm_lim
"""Get [`ESST3A`](@ref) `V_ref`."""
get_V_ref(value::ESST3A) = value.V_ref
"""Get [`ESST3A`](@ref) `thetap_rad`."""
get_thetap_rad(value::ESST3A) = value.thetap_rad
"""Get [`ESST3A`](@ref) `ext`."""
get_ext(value::ESST3A) = value.ext
"""Get [`ESST3A`](@ref) `states`."""
get_states(value::ESST3A) = value.states
"""Get [`ESST3A`](@ref) `n_states`."""
get_n_states(value::ESST3A) = value.n_states
"""Get [`ESST3A`](@ref) `states_types`."""
get_states_types(value::ESST3A) = value.states_types
"""Get [`ESST3A`](@ref) `internal`."""
get_internal(value::ESST3A) = value.internal

"""Set [`ESST3A`](@ref) `Tr`."""
set_Tr!(value::ESST3A, val) = value.Tr = val
"""Set [`ESST3A`](@ref) `Vi_lim`."""
set_Vi_lim!(value::ESST3A, val) = value.Vi_lim = val
"""Set [`ESST3A`](@ref) `Km`."""
set_Km!(value::ESST3A, val) = value.Km = val
"""Set [`ESST3A`](@ref) `Tc`."""
set_Tc!(value::ESST3A, val) = value.Tc = val
"""Set [`ESST3A`](@ref) `Tb`."""
set_Tb!(value::ESST3A, val) = value.Tb = val
"""Set [`ESST3A`](@ref) `Ka`."""
set_Ka!(value::ESST3A, val) = value.Ka = val
"""Set [`ESST3A`](@ref) `Ta`."""
set_Ta!(value::ESST3A, val) = value.Ta = val
"""Set [`ESST3A`](@ref) `Vr_lim`."""
set_Vr_lim!(value::ESST3A, val) = value.Vr_lim = val
"""Set [`ESST3A`](@ref) `Kg`."""
set_Kg!(value::ESST3A, val) = value.Kg = val
"""Set [`ESST3A`](@ref) `Kp`."""
set_Kp!(value::ESST3A, val) = value.Kp = val
"""Set [`ESST3A`](@ref) `Ki`."""
set_Ki!(value::ESST3A, val) = value.Ki = val
"""Set [`ESST3A`](@ref) `VB_max`."""
set_VB_max!(value::ESST3A, val) = value.VB_max = val
"""Set [`ESST3A`](@ref) `Kc`."""
set_Kc!(value::ESST3A, val) = value.Kc = val
"""Set [`ESST3A`](@ref) `Xl`."""
set_Xl!(value::ESST3A, val) = value.Xl = val
"""Set [`ESST3A`](@ref) `VG_max`."""
set_VG_max!(value::ESST3A, val) = value.VG_max = val
"""Set [`ESST3A`](@ref) `Tm`."""
set_Tm!(value::ESST3A, val) = value.Tm = val
"""Set [`ESST3A`](@ref) `Vm_lim`."""
set_Vm_lim!(value::ESST3A, val) = value.Vm_lim = val
"""Set [`ESST3A`](@ref) `V_ref`."""
set_V_ref!(value::ESST3A, val) = value.V_ref = val
"""Set [`ESST3A`](@ref) `thetap_rad`."""
set_thetap_rad!(value::ESST3A, val) = value.thetap_rad = val
"""Set [`ESST3A`](@ref) `ext`."""
set_ext!(value::ESST3A, val) = value.ext = val
"""Set [`ESST3A`](@ref) `states_types`."""
set_states_types!(value::ESST3A, val) = value.states_types = val



function from_openapi(po::PD.ESST3A, refs::OpenAPIRefs)
    return ESST3A(;
        Tr = _wire_required(po.tr, "ESST3A", "Tr"),
        Vi_lim = _or_default(po.vi_lim, nothing),
        Km = _wire_required(po.km, "ESST3A", "Km"),
        Tc = _wire_required(po.tc, "ESST3A", "Tc"),
        Tb = _wire_required(po.tb, "ESST3A", "Tb"),
        Ka = _wire_required(po.ka, "ESST3A", "Ka"),
        Ta = _wire_required(po.ta, "ESST3A", "Ta"),
        Vr_lim = _or_default(po.vr_lim, nothing),
        Kg = _wire_required(po.kg, "ESST3A", "Kg"),
        Kp = _wire_required(po.kp, "ESST3A", "Kp"),
        Ki = _wire_required(po.ki, "ESST3A", "Ki"),
        VB_max = _wire_required(po.vb_max, "ESST3A", "VB_max"),
        Kc = _wire_required(po.kc, "ESST3A", "Kc"),
        Xl = _wire_required(po.xl, "ESST3A", "Xl"),
        VG_max = _wire_required(po.vg_max, "ESST3A", "VG_max"),
        thetap = _wire_required(po.thetap, "ESST3A", "thetap"),
        Tm = _wire_required(po.tm, "ESST3A", "Tm"),
        Vm_lim = _or_default(po.vm_lim, nothing),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::ESST3A, refs::OpenAPIRefs)
    return PD.ESST3A(;
        id = component_id(refs, value),
        tr = get_Tr(value),
        vi_lim = _minmax_po(get_Vi_lim(value)),
        km = get_Km(value),
        tc = get_Tc(value),
        tb = get_Tb(value),
        ka = get_Ka(value),
        ta = get_Ta(value),
        vr_lim = _minmax_po(get_Vr_lim(value)),
        kg = get_Kg(value),
        kp = get_Kp(value),
        ki = get_Ki(value),
        vb_max = get_VB_max(value),
        kc = get_Kc(value),
        xl = get_Xl(value),
        vg_max = get_VG_max(value),
        thetap = get_thetap(value),
        tm = get_Tm(value),
        vm_lim = _minmax_po(get_Vm_lim(value)),
        v_ref = get_V_ref(value),
    )
end
