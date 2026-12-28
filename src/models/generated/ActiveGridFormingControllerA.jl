#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ActiveGridFormingControllerA <: ActivePowerControl
        TPf::Float64
        mp::Float64
        P_lim::MinMax
        kppmax::Float64
        kipmax::Float64
        P_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Active power control of a grid-forming inverter with droop (WECC model REGFM_A1, PNNL-35110, Figure 3 (a)): a P-f droop with controllers of the active power limits. <https://www.osti.gov/servlets/purl/2229442>

# Arguments
- `TPf::Float64`: Time constant of the active power measurement filter (s), validation range: `(0, nothing)`
- `mp::Float64`: P-f droop gain (pu), validation range: `(0, nothing)`
- `P_lim::MinMax`: Active power limits `(Pmin, Pmax)`. `Pmin` is negative for storage (pu)
- `kppmax::Float64`: Proportional gain of the active power limit controllers (pu), validation range: `(0, nothing)`
- `kipmax::Float64`: Integral gain of the active power limit controllers (pu/s), validation range: `(0, nothing)`
- `P_ref::Float64`: (default: `1.0`) Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ActiveGridFormingControllerA are:
	θ_oc: Phase angle displacement of the inverter model,
	p_oc: Measured active power of the inverter model,
	x_Pmax: Integrator of the controller of the upper power limit,
	x_Pmin: Integrator of the controller of the lower power limit
- `n_states::Int`: (**Do not modify.**) ActiveGridFormingControllerA has four states
"""
mutable struct ActiveGridFormingControllerA <: ActivePowerControl
    "Time constant of the active power measurement filter (s)"
    TPf::Float64
    "P-f droop gain (pu)"
    mp::Float64
    "Active power limits `(Pmin, Pmax)`. `Pmin` is negative for storage (pu)"
    P_lim::MinMax
    "Proportional gain of the active power limit controllers (pu)"
    kppmax::Float64
    "Integral gain of the active power limit controllers (pu/s)"
    kipmax::Float64
    "Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    P_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ActiveGridFormingControllerA are:
	θ_oc: Phase angle displacement of the inverter model,
	p_oc: Measured active power of the inverter model,
	x_Pmax: Integrator of the controller of the upper power limit,
	x_Pmin: Integrator of the controller of the lower power limit"
    states::Vector{Symbol}
    "(**Do not modify.**) ActiveGridFormingControllerA has four states"
    n_states::Int
end

function ActiveGridFormingControllerA(TPf, mp, P_lim, kppmax, kipmax, P_ref=1.0, ext=Dict{String, Any}(), )
    ActiveGridFormingControllerA(TPf, mp, P_lim, kppmax, kipmax, P_ref, ext, [:θ_oc, :p_oc, :x_Pmax, :x_Pmin], 4, )
end

function ActiveGridFormingControllerA(; TPf, mp, P_lim, kppmax, kipmax, P_ref=1.0, ext=Dict{String, Any}(), states=[:θ_oc, :p_oc, :x_Pmax, :x_Pmin], n_states=4, )
    ActiveGridFormingControllerA(TPf, mp, P_lim, kppmax, kipmax, P_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ActiveGridFormingControllerA(::Nothing)
    ActiveGridFormingControllerA(;
        TPf=0,
        mp=0,
        P_lim=(min=0.0, max=0.0),
        kppmax=0,
        kipmax=0,
        P_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ActiveGridFormingControllerA`](@ref) `TPf`."""
get_TPf(value::ActiveGridFormingControllerA) = value.TPf
"""Get [`ActiveGridFormingControllerA`](@ref) `mp`."""
get_mp(value::ActiveGridFormingControllerA) = value.mp
"""Get [`ActiveGridFormingControllerA`](@ref) `P_lim`."""
get_P_lim(value::ActiveGridFormingControllerA) = value.P_lim
"""Get [`ActiveGridFormingControllerA`](@ref) `kppmax`."""
get_kppmax(value::ActiveGridFormingControllerA) = value.kppmax
"""Get [`ActiveGridFormingControllerA`](@ref) `kipmax`."""
get_kipmax(value::ActiveGridFormingControllerA) = value.kipmax
"""Get [`ActiveGridFormingControllerA`](@ref) `P_ref`."""
get_P_ref(value::ActiveGridFormingControllerA) = value.P_ref
"""Get [`ActiveGridFormingControllerA`](@ref) `ext`."""
get_ext(value::ActiveGridFormingControllerA) = value.ext
"""Get [`ActiveGridFormingControllerA`](@ref) `states`."""
get_states(value::ActiveGridFormingControllerA) = value.states
"""Get [`ActiveGridFormingControllerA`](@ref) `n_states`."""
get_n_states(value::ActiveGridFormingControllerA) = value.n_states

"""Set [`ActiveGridFormingControllerA`](@ref) `TPf`."""
set_TPf!(value::ActiveGridFormingControllerA, val) = value.TPf = val
"""Set [`ActiveGridFormingControllerA`](@ref) `mp`."""
set_mp!(value::ActiveGridFormingControllerA, val) = value.mp = val
"""Set [`ActiveGridFormingControllerA`](@ref) `P_lim`."""
set_P_lim!(value::ActiveGridFormingControllerA, val) = value.P_lim = val
"""Set [`ActiveGridFormingControllerA`](@ref) `kppmax`."""
set_kppmax!(value::ActiveGridFormingControllerA, val) = value.kppmax = val
"""Set [`ActiveGridFormingControllerA`](@ref) `kipmax`."""
set_kipmax!(value::ActiveGridFormingControllerA, val) = value.kipmax = val
"""Set [`ActiveGridFormingControllerA`](@ref) `P_ref`."""
set_P_ref!(value::ActiveGridFormingControllerA, val) = value.P_ref = val
"""Set [`ActiveGridFormingControllerA`](@ref) `ext`."""
set_ext!(value::ActiveGridFormingControllerA, val) = value.ext = val



function from_openapi(po::PD.ActiveGridFormingControllerA, refs::OpenAPIRefs)
    return ActiveGridFormingControllerA(;
        TPf = _wire_required(po.tpf, "ActiveGridFormingControllerA", "TPf"),
        mp = _wire_required(po.mp, "ActiveGridFormingControllerA", "mp"),
        P_lim = _or_default(po.p_lim, nothing),
        kppmax = _wire_required(po.kppmax, "ActiveGridFormingControllerA", "kppmax"),
        kipmax = _wire_required(po.kipmax, "ActiveGridFormingControllerA", "kipmax"),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::ActiveGridFormingControllerA, refs::OpenAPIRefs)
    return PD.ActiveGridFormingControllerA(;
        id = component_id(refs, value),
        tpf = get_TPf(value),
        mp = get_mp(value),
        p_lim = _minmax_po(get_P_lim(value)),
        kppmax = get_kppmax(value),
        kipmax = get_kipmax(value),
        p_ref = get_P_ref(value),
    )
end
