#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct GENTPJ <: SynchronousMachineDynamics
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
        Kis::Float64
        saturation_coeffs::Tuple{Float64, Float64}
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

WECC Type J synchronous machine. The saturation of the two axes depends on the air-gap flux and on the stator current. With `Kis = 0` it is GENTPF. GENTPJ1 in PSS/E, and GENTPJ or GENTPF in PSLF.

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
- `Kis::Float64`: (default: `0.0`) Factor of the stator current in the saturation, validation range: `(0, nothing)`
- `saturation_coeffs::Tuple{Float64, Float64}`: (**Do not modify.**) Coefficients (A, B) of the saturation function
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	eq_p: q-axis generator voltage behind the transient reactance,
	ed_p: d-axis generator voltage behind the transient reactance,
	eq_pp: q-axis generator voltage behind the sub-transient reactance,
	ed_pp: d-axis generator voltage behind the sub-transient reactance,
	Sat: Saturation, an algebraic state
- `n_states::Int`: (**Do not modify.**) GENTPJ has 5 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) GENTPJ has 5 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct GENTPJ <: SynchronousMachineDynamics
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
    "Factor of the stator current in the saturation"
    Kis::Float64
    "(**Do not modify.**) Coefficients (A, B) of the saturation function"
    saturation_coeffs::Tuple{Float64, Float64}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	eq_p: q-axis generator voltage behind the transient reactance,
	ed_p: d-axis generator voltage behind the transient reactance,
	eq_pp: q-axis generator voltage behind the sub-transient reactance,
	ed_pp: d-axis generator voltage behind the sub-transient reactance,
	Sat: Saturation, an algebraic state"
    states::Vector{Symbol}
    "(**Do not modify.**) GENTPJ has 5 states"
    n_states::Int
    "(**Do not modify.**) GENTPJ has 5 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function GENTPJ(R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kis=0.0, ext=Dict{String, Any}(), )
    GENTPJ(R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kis, PowerSystems.get_quadratic_saturation(Se), ext, [:eq_p, :ed_p, :eq_pp, :ed_pp, :Sat], 5, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Algebraic], InfrastructureSystemsInternal(), )
end

function GENTPJ(; R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kis=0.0, saturation_coeffs=PowerSystems.get_quadratic_saturation(Se), ext=Dict{String, Any}(), states=[:eq_p, :ed_p, :eq_pp, :ed_pp, :Sat], n_states=5, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Algebraic], internal=InfrastructureSystemsInternal(), )
    GENTPJ(R, Td0_p, Td0_pp, Tq0_p, Tq0_pp, Xd, Xq, Xd_p, Xq_p, Xd_pp, Xq_pp, Xl, Se, Kis, saturation_coeffs, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function GENTPJ(::Nothing)
    GENTPJ(;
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
        Kis=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`GENTPJ`](@ref) `R`."""
get_R(value::GENTPJ) = value.R
"""Get [`GENTPJ`](@ref) `Td0_p`."""
get_Td0_p(value::GENTPJ) = value.Td0_p
"""Get [`GENTPJ`](@ref) `Td0_pp`."""
get_Td0_pp(value::GENTPJ) = value.Td0_pp
"""Get [`GENTPJ`](@ref) `Tq0_p`."""
get_Tq0_p(value::GENTPJ) = value.Tq0_p
"""Get [`GENTPJ`](@ref) `Tq0_pp`."""
get_Tq0_pp(value::GENTPJ) = value.Tq0_pp
"""Get [`GENTPJ`](@ref) `Xd`."""
get_Xd(value::GENTPJ) = value.Xd
"""Get [`GENTPJ`](@ref) `Xq`."""
get_Xq(value::GENTPJ) = value.Xq
"""Get [`GENTPJ`](@ref) `Xd_p`."""
get_Xd_p(value::GENTPJ) = value.Xd_p
"""Get [`GENTPJ`](@ref) `Xq_p`."""
get_Xq_p(value::GENTPJ) = value.Xq_p
"""Get [`GENTPJ`](@ref) `Xd_pp`."""
get_Xd_pp(value::GENTPJ) = value.Xd_pp
"""Get [`GENTPJ`](@ref) `Xq_pp`."""
get_Xq_pp(value::GENTPJ) = value.Xq_pp
"""Get [`GENTPJ`](@ref) `Xl`."""
get_Xl(value::GENTPJ) = value.Xl
"""Get [`GENTPJ`](@ref) `Se`."""
get_Se(value::GENTPJ) = value.Se
"""Get [`GENTPJ`](@ref) `Kis`."""
get_Kis(value::GENTPJ) = value.Kis
"""Get [`GENTPJ`](@ref) `saturation_coeffs`."""
get_saturation_coeffs(value::GENTPJ) = value.saturation_coeffs
"""Get [`GENTPJ`](@ref) `ext`."""
get_ext(value::GENTPJ) = value.ext
"""Get [`GENTPJ`](@ref) `states`."""
get_states(value::GENTPJ) = value.states
"""Get [`GENTPJ`](@ref) `n_states`."""
get_n_states(value::GENTPJ) = value.n_states
"""Get [`GENTPJ`](@ref) `states_types`."""
get_states_types(value::GENTPJ) = value.states_types
"""Get [`GENTPJ`](@ref) `internal`."""
get_internal(value::GENTPJ) = value.internal

"""Set [`GENTPJ`](@ref) `R`."""
set_R!(value::GENTPJ, val) = value.R = val
"""Set [`GENTPJ`](@ref) `Td0_p`."""
set_Td0_p!(value::GENTPJ, val) = value.Td0_p = val
"""Set [`GENTPJ`](@ref) `Td0_pp`."""
set_Td0_pp!(value::GENTPJ, val) = value.Td0_pp = val
"""Set [`GENTPJ`](@ref) `Tq0_p`."""
set_Tq0_p!(value::GENTPJ, val) = value.Tq0_p = val
"""Set [`GENTPJ`](@ref) `Tq0_pp`."""
set_Tq0_pp!(value::GENTPJ, val) = value.Tq0_pp = val
"""Set [`GENTPJ`](@ref) `Xd`."""
set_Xd!(value::GENTPJ, val) = value.Xd = val
"""Set [`GENTPJ`](@ref) `Xq`."""
set_Xq!(value::GENTPJ, val) = value.Xq = val
"""Set [`GENTPJ`](@ref) `Xd_p`."""
set_Xd_p!(value::GENTPJ, val) = value.Xd_p = val
"""Set [`GENTPJ`](@ref) `Xq_p`."""
set_Xq_p!(value::GENTPJ, val) = value.Xq_p = val
"""Set [`GENTPJ`](@ref) `Xd_pp`."""
set_Xd_pp!(value::GENTPJ, val) = value.Xd_pp = val
"""Set [`GENTPJ`](@ref) `Xq_pp`."""
set_Xq_pp!(value::GENTPJ, val) = value.Xq_pp = val
"""Set [`GENTPJ`](@ref) `Xl`."""
set_Xl!(value::GENTPJ, val) = value.Xl = val
"""Set [`GENTPJ`](@ref) `Se`."""
set_Se!(value::GENTPJ, val) = value.Se = val
"""Set [`GENTPJ`](@ref) `Kis`."""
set_Kis!(value::GENTPJ, val) = value.Kis = val
"""Set [`GENTPJ`](@ref) `saturation_coeffs`."""
set_saturation_coeffs!(value::GENTPJ, val) = value.saturation_coeffs = val
"""Set [`GENTPJ`](@ref) `ext`."""
set_ext!(value::GENTPJ, val) = value.ext = val
"""Set [`GENTPJ`](@ref) `states_types`."""
set_states_types!(value::GENTPJ, val) = value.states_types = val



function from_openapi(po::PD.GENTPJ, refs::OpenAPIRefs)
    return GENTPJ(;
        R = _wire_required(po.r, "GENTPJ", "R"),
        Td0_p = _wire_required(po.td0_p, "GENTPJ", "Td0_p"),
        Td0_pp = _wire_required(po.td0_pp, "GENTPJ", "Td0_pp"),
        Tq0_p = _wire_required(po.tq0_p, "GENTPJ", "Tq0_p"),
        Tq0_pp = _wire_required(po.tq0_pp, "GENTPJ", "Tq0_pp"),
        Xd = _wire_required(po.xd, "GENTPJ", "Xd"),
        Xq = _wire_required(po.xq, "GENTPJ", "Xq"),
        Xd_p = _wire_required(po.xd_p, "GENTPJ", "Xd_p"),
        Xq_p = _wire_required(po.xq_p, "GENTPJ", "Xq_p"),
        Xd_pp = _wire_required(po.xd_pp, "GENTPJ", "Xd_pp"),
        Xq_pp = _wire_required(po.xq_pp, "GENTPJ", "Xq_pp"),
        Xl = _wire_required(po.xl, "GENTPJ", "Xl"),
        Se = _wire_to_psy(Tuple{Float64, Float64}, po.se),
        Kis = _or_default(po.kis, 0.0),
    )
end

function to_openapi(value::GENTPJ, refs::OpenAPIRefs)
    return PD.GENTPJ(;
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
        kis = get_Kis(value),
    )
end
