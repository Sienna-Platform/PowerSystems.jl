#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct GENQEC <: SynchronousMachineDynamics
        R::Float64
        Td0_p::Float64
        Td0_pp::Float64
        Tq0_p::Float64
        Tq0_pp::Float64
        Xd::Float64
        Xq::Float64
        Xd_p::Float64
        Xq_p::Float64
        Xd_pp::Float64
        Xq_pp::Float64
        Xl::Float64
        Se::Tuple{Float64, Float64}
        Kw::Float64
        sat_flag::Int
        saturation_coeffs::Tuple{Float64, Float64}
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

WECC synchronous machine GENQEC, with the same saturation in the two axes and a compensation of the field current. GENQECU in PSS/E, and GENQEC in PSLF.

# Arguments
- `R::Float64`: Armature resistance (pu), validation range: `(0, nothing)`
- `Td0_p::Float64`: Time constant of transient d-axis voltage, above zero (s), validation range: `(0, nothing)`
- `Td0_pp::Float64`: Time constant of sub-transient d-axis voltage (s), validation range: `(0, nothing)`
- `Tq0_p::Float64`: Time constant of transient q-axis voltage. Zero for a salient pole machine, which has `Xq_p = Xq` (s), validation range: `(0, nothing)`
- `Tq0_pp::Float64`: Time constant of sub-transient q-axis voltage (s), validation range: `(0, nothing)`
- `Xd::Float64`: Unsaturated synchronous reactance in d-axis (pu), validation range: `(0, nothing)`
- `Xq::Float64`: Unsaturated synchronous reactance in q-axis (pu), validation range: `(0, nothing)`
- `Xd_p::Float64`: Unsaturated transient reactance in d-axis (pu), validation range: `(0, nothing)`
- `Xq_p::Float64`: Unsaturated transient reactance in q-axis (pu), validation range: `(0, nothing)`
- `Xd_pp::Float64`: Unsaturated sub-transient reactance in d-axis (pu), validation range: `(0, nothing)`
- `Xq_pp::Float64`: Unsaturated sub-transient reactance in q-axis (pu), validation range: `(0, nothing)`
- `Xl::Float64`: Stator leakage reactance (pu), validation range: `(0, nothing)`
- `Se::Tuple{Float64, Float64}`: Saturation factors at 1.0 and 1.2 pu flux. A zero value means no saturation
- `Kw::Float64`: (default: `0.0`) Compensation factor of the field current
- `sat_flag::Int`: (default: `1`) Saturation function: 0 exponential, 1 scaled quadratic, 2 quadratic
- `saturation_coeffs::Tuple{Float64, Float64}`: (**Do not modify.**) Coefficients (A, B) of the saturation function
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	eq_p: q-axis generator voltage behind the transient reactance,
	ed_p: d-axis generator voltage behind the transient reactance,
	ψ_kd: flux linkage in the first equivalent damping circuit in the d-axis,
	ψ_kq: flux linkage in the first equivalent damping circuit in the q-axis,
	Sat: Saturation, an algebraic state
- `n_states::Int`: (**Do not modify.**) GENQEC has 5 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) GENQEC has 5 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct GENQEC <: SynchronousMachineDynamics
    "Armature resistance (pu)"
    R::Float64
    "Time constant of transient d-axis voltage, above zero (s)"
    Td0_p::Float64
    "Time constant of sub-transient d-axis voltage (s)"
    Td0_pp::Float64
    "Time constant of transient q-axis voltage. Zero for a salient pole machine, which has `Xq_p = Xq` (s)"
    Tq0_p::Float64
    "Time constant of sub-transient q-axis voltage (s)"
    Tq0_pp::Float64
    "Unsaturated synchronous reactance in d-axis (pu)"
    Xd::Float64
    "Unsaturated synchronous reactance in q-axis (pu)"
    Xq::Float64
    "Unsaturated transient reactance in d-axis (pu)"
    Xd_p::Float64
    "Unsaturated transient reactance in q-axis (pu)"
    Xq_p::Float64
    "Unsaturated sub-transient reactance in d-axis (pu)"
    Xd_pp::Float64
    "Unsaturated sub-transient reactance in q-axis (pu)"
    Xq_pp::Float64
    "Stator leakage reactance (pu)"
    Xl::Float64
    "Saturation factors at 1.0 and 1.2 pu flux. A zero value means no saturation"
    Se::Tuple{Float64, Float64}
    "Compensation factor of the field current"
    Kw::Float64
    "Saturation function: 0 exponential, 1 scaled quadratic, 2 quadratic"
    sat_flag::Int
    "(**Do not modify.**) Coefficients (A, B) of the saturation function"
    saturation_coeffs::Tuple{Float64, Float64}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	eq_p: q-axis generator voltage behind the transient reactance,
	ed_p: d-axis generator voltage behind the transient reactance,
	ψ_kd: flux linkage in the first equivalent damping circuit in the d-axis,
	ψ_kq: flux linkage in the first equivalent damping circuit in the q-axis,
	Sat: Saturation, an algebraic state"
    states::Vector{Symbol}
    "(**Do not modify.**) GENQEC has 5 states"
    n_states::Int
    "(**Do not modify.**) GENQEC has 5 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function GENQEC(R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kw=0.0, sat_flag=1, ext=Dict{String, Any}(), )
    GENQEC(R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kw, sat_flag, PowerSystems.get_genqec_saturation(sat_flag, Se), ext, [:eq_p, :ed_p, :ψ_kd, :ψ_kq, :Sat], 5, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Algebraic], InfrastructureSystemsInternal(), )
end

function GENQEC(; R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kw=0.0, sat_flag=1, saturation_coeffs=PowerSystems.get_genqec_saturation(sat_flag, Se), ext=Dict{String, Any}(), states=[:eq_p, :ed_p, :ψ_kd, :ψ_kq, :Sat], n_states=5, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Algebraic], internal=InfrastructureSystemsInternal(), )
    GENQEC(R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kw, sat_flag, saturation_coeffs, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function GENQEC(::Nothing)
    GENQEC(;
        R=0,
        Td0_p=0,
        Td0_pp=0,
        Tq0_p=0,
        Tq0_pp=0,
        Xd=0,
        Xq=0,
        Xd_p=0,
        Xq_p=0,
        Xd_pp=0,
        Xq_pp=0,
        Xl=0,
        Se=(0.0, 0.0),
        Kw=0,
        sat_flag=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`GENQEC`](@ref) `R`."""
get_R(value::GENQEC) = value.R
"""Get [`GENQEC`](@ref) `Td0_p`."""
get_Td0_p(value::GENQEC) = value.Td0_p
"""Get [`GENQEC`](@ref) `Td0_pp`."""
get_Td0_pp(value::GENQEC) = value.Td0_pp
"""Get [`GENQEC`](@ref) `Tq0_p`."""
get_Tq0_p(value::GENQEC) = value.Tq0_p
"""Get [`GENQEC`](@ref) `Tq0_pp`."""
get_Tq0_pp(value::GENQEC) = value.Tq0_pp
"""Get [`GENQEC`](@ref) `Xd`."""
get_Xd(value::GENQEC) = value.Xd
"""Get [`GENQEC`](@ref) `Xq`."""
get_Xq(value::GENQEC) = value.Xq
"""Get [`GENQEC`](@ref) `Xd_p`."""
get_Xd_p(value::GENQEC) = value.Xd_p
"""Get [`GENQEC`](@ref) `Xq_p`."""
get_Xq_p(value::GENQEC) = value.Xq_p
"""Get [`GENQEC`](@ref) `Xd_pp`."""
get_Xd_pp(value::GENQEC) = value.Xd_pp
"""Get [`GENQEC`](@ref) `Xq_pp`."""
get_Xq_pp(value::GENQEC) = value.Xq_pp
"""Get [`GENQEC`](@ref) `Xl`."""
get_Xl(value::GENQEC) = value.Xl
"""Get [`GENQEC`](@ref) `Se`."""
get_Se(value::GENQEC) = value.Se
"""Get [`GENQEC`](@ref) `Kw`."""
get_Kw(value::GENQEC) = value.Kw
"""Get [`GENQEC`](@ref) `sat_flag`."""
get_sat_flag(value::GENQEC) = value.sat_flag
"""Get [`GENQEC`](@ref) `saturation_coeffs`."""
get_saturation_coeffs(value::GENQEC) = value.saturation_coeffs
"""Get [`GENQEC`](@ref) `ext`."""
get_ext(value::GENQEC) = value.ext
"""Get [`GENQEC`](@ref) `states`."""
get_states(value::GENQEC) = value.states
"""Get [`GENQEC`](@ref) `n_states`."""
get_n_states(value::GENQEC) = value.n_states
"""Get [`GENQEC`](@ref) `states_types`."""
get_states_types(value::GENQEC) = value.states_types
"""Get [`GENQEC`](@ref) `internal`."""
get_internal(value::GENQEC) = value.internal

"""Set [`GENQEC`](@ref) `R`."""
set_R!(value::GENQEC, val) = value.R = val
"""Set [`GENQEC`](@ref) `Td0_p`."""
set_Td0_p!(value::GENQEC, val) = value.Td0_p = val
"""Set [`GENQEC`](@ref) `Td0_pp`."""
set_Td0_pp!(value::GENQEC, val) = value.Td0_pp = val
"""Set [`GENQEC`](@ref) `Tq0_p`."""
set_Tq0_p!(value::GENQEC, val) = value.Tq0_p = val
"""Set [`GENQEC`](@ref) `Tq0_pp`."""
set_Tq0_pp!(value::GENQEC, val) = value.Tq0_pp = val
"""Set [`GENQEC`](@ref) `Xd`."""
set_Xd!(value::GENQEC, val) = value.Xd = val
"""Set [`GENQEC`](@ref) `Xq`."""
set_Xq!(value::GENQEC, val) = value.Xq = val
"""Set [`GENQEC`](@ref) `Xd_p`."""
set_Xd_p!(value::GENQEC, val) = value.Xd_p = val
"""Set [`GENQEC`](@ref) `Xq_p`."""
set_Xq_p!(value::GENQEC, val) = value.Xq_p = val
"""Set [`GENQEC`](@ref) `Xd_pp`."""
set_Xd_pp!(value::GENQEC, val) = value.Xd_pp = val
"""Set [`GENQEC`](@ref) `Xq_pp`."""
set_Xq_pp!(value::GENQEC, val) = value.Xq_pp = val
"""Set [`GENQEC`](@ref) `Xl`."""
set_Xl!(value::GENQEC, val) = value.Xl = val
"""Set [`GENQEC`](@ref) `Se`."""
set_Se!(value::GENQEC, val) = value.Se = val
"""Set [`GENQEC`](@ref) `Kw`."""
set_Kw!(value::GENQEC, val) = value.Kw = val
"""Set [`GENQEC`](@ref) `sat_flag`."""
set_sat_flag!(value::GENQEC, val) = value.sat_flag = val
"""Set [`GENQEC`](@ref) `saturation_coeffs`."""
set_saturation_coeffs!(value::GENQEC, val) = value.saturation_coeffs = val
"""Set [`GENQEC`](@ref) `ext`."""
set_ext!(value::GENQEC, val) = value.ext = val
"""Set [`GENQEC`](@ref) `states_types`."""
set_states_types!(value::GENQEC, val) = value.states_types = val



function from_openapi(po::PD.GENQEC, refs::OpenAPIRefs)
    return GENQEC(;
        R = _wire_required(po.r, "GENQEC", "R"),
        Td0_p = _wire_required(po.td0_p, "GENQEC", "Td0_p"),
        Td0_pp = _wire_required(po.td0_pp, "GENQEC", "Td0_pp"),
        Tq0_p = _wire_required(po.tq0_p, "GENQEC", "Tq0_p"),
        Tq0_pp = _wire_required(po.tq0_pp, "GENQEC", "Tq0_pp"),
        Xd = _wire_required(po.xd, "GENQEC", "Xd"),
        Xq = _wire_required(po.xq, "GENQEC", "Xq"),
        Xd_p = _wire_required(po.xd_p, "GENQEC", "Xd_p"),
        Xq_p = _wire_required(po.xq_p, "GENQEC", "Xq_p"),
        Xd_pp = _wire_required(po.xd_pp, "GENQEC", "Xd_pp"),
        Xq_pp = _wire_required(po.xq_pp, "GENQEC", "Xq_pp"),
        Xl = _wire_required(po.xl, "GENQEC", "Xl"),
        Se = _wire_to_psy(Tuple{Float64, Float64}, po.se),
        Kw = _or_default(po.kw, 0.0),
        sat_flag = _or_default(po.sat_flag, 1),
    )
end

function to_openapi(value::GENQEC, refs::OpenAPIRefs)
    return PD.GENQEC(;
        id = component_id(refs, value),
        r = get_R(value),
        td0_p = get_Td0_p(value),
        td0_pp = get_Td0_pp(value),
        tq0_p = get_Tq0_p(value),
        tq0_pp = get_Tq0_pp(value),
        xd = get_Xd(value),
        xq = get_Xq(value),
        xd_p = get_Xd_p(value),
        xq_p = get_Xq_p(value),
        xd_pp = get_Xd_pp(value),
        xq_pp = get_Xq_pp(value),
        xl = get_Xl(value),
        se = _psy_to_wire(get_Se(value)),
        kw = get_Kw(value),
        sat_flag = get_sat_flag(value),
    )
end
