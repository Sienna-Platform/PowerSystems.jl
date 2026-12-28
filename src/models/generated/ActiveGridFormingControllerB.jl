#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ActiveGridFormingControllerB <: ActivePowerControl
        wFlag::Bool
        FFlag::Bool
        mp::Float64
        Tp::Float64
        H::Float64
        D1::Float64
        D2::Float64
        wD::Float64
        dw_lim::MinMax
        TPf::Float64
        P_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Active power control of a grid-forming inverter with virtual synchronous machine control (WECC model REGFM_B1, UNIFI-2024-6-1, Figure 2): a swing equation with damping, transient damping and a P-f droop. <https://www.osti.gov/servlets/purl/2376832>

# Arguments
- `wFlag::Bool`: Input of the P-f droop. `true`: frequency of the PLL. `false`: virtual speed
- `FFlag::Bool`: `true`: the P-f droop is on
- `mp::Float64`: P-f droop gain, above zero with `FFlag = true` (pu), validation range: `(0, nothing)`
- `Tp::Float64`: Time constant of the P-f droop (s), validation range: `(0, nothing)`
- `H::Float64`: Inertia constant, above zero (s), validation range: `(0, nothing)`
- `D1::Float64`: Damping (pu), validation range: `(0, nothing)`
- `D2::Float64`: Transient damping (pu), validation range: `(0, nothing)`
- `wD::Float64`: Corner of the transient damping. At zero, `D2` is a permanent damping (1/s), validation range: `(0, nothing)`
- `dw_lim::MinMax`: Limits of the deviation of the virtual speed, below and above zero (pu)
- `TPf::Float64`: Time constant of the active power measurement filter (s), validation range: `(0, nothing)`
- `P_ref::Float64`: (default: `1.0`) Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ActiveGridFormingControllerB are:
	θ_oc: Phase angle displacement of the virtual synchronous machine,
	ω_oc: Virtual speed,
	p_oc: Measured active power of the inverter model,
	ΔP: Output of the P-f droop,
	x_D2: State of the transient damping
- `n_states::Int`: (**Do not modify.**) ActiveGridFormingControllerB has five states
"""
mutable struct ActiveGridFormingControllerB <: ActivePowerControl
    "Input of the P-f droop. `true`: frequency of the PLL. `false`: virtual speed"
    wFlag::Bool
    "`true`: the P-f droop is on"
    FFlag::Bool
    "P-f droop gain, above zero with `FFlag = true` (pu)"
    mp::Float64
    "Time constant of the P-f droop (s)"
    Tp::Float64
    "Inertia constant, above zero (s)"
    H::Float64
    "Damping (pu)"
    D1::Float64
    "Transient damping (pu)"
    D2::Float64
    "Corner of the transient damping. At zero, `D2` is a permanent damping (1/s)"
    wD::Float64
    "Limits of the deviation of the virtual speed, below and above zero (pu)"
    dw_lim::MinMax
    "Time constant of the active power measurement filter (s)"
    TPf::Float64
    "Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    P_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ActiveGridFormingControllerB are:
	θ_oc: Phase angle displacement of the virtual synchronous machine,
	ω_oc: Virtual speed,
	p_oc: Measured active power of the inverter model,
	ΔP: Output of the P-f droop,
	x_D2: State of the transient damping"
    states::Vector{Symbol}
    "(**Do not modify.**) ActiveGridFormingControllerB has five states"
    n_states::Int
end

function ActiveGridFormingControllerB(wFlag, FFlag, mp, Tp, H, D1, D2, wD, dw_lim, TPf, P_ref=1.0, ext=Dict{String, Any}(), )
    ActiveGridFormingControllerB(wFlag, FFlag, mp, Tp, H, D1, D2, wD, dw_lim, TPf, P_ref, ext, [:θ_oc, :ω_oc, :p_oc, :ΔP, :x_D2], 5, )
end

function ActiveGridFormingControllerB(; wFlag, FFlag, mp, Tp, H, D1, D2, wD, dw_lim, TPf, P_ref=1.0, ext=Dict{String, Any}(), states=[:θ_oc, :ω_oc, :p_oc, :ΔP, :x_D2], n_states=5, )
    ActiveGridFormingControllerB(wFlag, FFlag, mp, Tp, H, D1, D2, wD, dw_lim, TPf, P_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ActiveGridFormingControllerB(::Nothing)
    ActiveGridFormingControllerB(;
        wFlag=false,
        FFlag=false,
        mp=0,
        Tp=0,
        H=0,
        D1=0,
        D2=0,
        wD=0,
        dw_lim=(min=0.0, max=0.0),
        TPf=0,
        P_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ActiveGridFormingControllerB`](@ref) `wFlag`."""
get_wFlag(value::ActiveGridFormingControllerB) = value.wFlag
"""Get [`ActiveGridFormingControllerB`](@ref) `FFlag`."""
get_FFlag(value::ActiveGridFormingControllerB) = value.FFlag
"""Get [`ActiveGridFormingControllerB`](@ref) `mp`."""
get_mp(value::ActiveGridFormingControllerB) = value.mp
"""Get [`ActiveGridFormingControllerB`](@ref) `Tp`."""
get_Tp(value::ActiveGridFormingControllerB) = value.Tp
"""Get [`ActiveGridFormingControllerB`](@ref) `H`."""
get_H(value::ActiveGridFormingControllerB) = value.H
"""Get [`ActiveGridFormingControllerB`](@ref) `D1`."""
get_D1(value::ActiveGridFormingControllerB) = value.D1
"""Get [`ActiveGridFormingControllerB`](@ref) `D2`."""
get_D2(value::ActiveGridFormingControllerB) = value.D2
"""Get [`ActiveGridFormingControllerB`](@ref) `wD`."""
get_wD(value::ActiveGridFormingControllerB) = value.wD
"""Get [`ActiveGridFormingControllerB`](@ref) `dw_lim`."""
get_dw_lim(value::ActiveGridFormingControllerB) = value.dw_lim
"""Get [`ActiveGridFormingControllerB`](@ref) `TPf`."""
get_TPf(value::ActiveGridFormingControllerB) = value.TPf
"""Get [`ActiveGridFormingControllerB`](@ref) `P_ref`."""
get_P_ref(value::ActiveGridFormingControllerB) = value.P_ref
"""Get [`ActiveGridFormingControllerB`](@ref) `ext`."""
get_ext(value::ActiveGridFormingControllerB) = value.ext
"""Get [`ActiveGridFormingControllerB`](@ref) `states`."""
get_states(value::ActiveGridFormingControllerB) = value.states
"""Get [`ActiveGridFormingControllerB`](@ref) `n_states`."""
get_n_states(value::ActiveGridFormingControllerB) = value.n_states

"""Set [`ActiveGridFormingControllerB`](@ref) `wFlag`."""
set_wFlag!(value::ActiveGridFormingControllerB, val) = value.wFlag = val
"""Set [`ActiveGridFormingControllerB`](@ref) `FFlag`."""
set_FFlag!(value::ActiveGridFormingControllerB, val) = value.FFlag = val
"""Set [`ActiveGridFormingControllerB`](@ref) `mp`."""
set_mp!(value::ActiveGridFormingControllerB, val) = value.mp = val
"""Set [`ActiveGridFormingControllerB`](@ref) `Tp`."""
set_Tp!(value::ActiveGridFormingControllerB, val) = value.Tp = val
"""Set [`ActiveGridFormingControllerB`](@ref) `H`."""
set_H!(value::ActiveGridFormingControllerB, val) = value.H = val
"""Set [`ActiveGridFormingControllerB`](@ref) `D1`."""
set_D1!(value::ActiveGridFormingControllerB, val) = value.D1 = val
"""Set [`ActiveGridFormingControllerB`](@ref) `D2`."""
set_D2!(value::ActiveGridFormingControllerB, val) = value.D2 = val
"""Set [`ActiveGridFormingControllerB`](@ref) `wD`."""
set_wD!(value::ActiveGridFormingControllerB, val) = value.wD = val
"""Set [`ActiveGridFormingControllerB`](@ref) `dw_lim`."""
set_dw_lim!(value::ActiveGridFormingControllerB, val) = value.dw_lim = val
"""Set [`ActiveGridFormingControllerB`](@ref) `TPf`."""
set_TPf!(value::ActiveGridFormingControllerB, val) = value.TPf = val
"""Set [`ActiveGridFormingControllerB`](@ref) `P_ref`."""
set_P_ref!(value::ActiveGridFormingControllerB, val) = value.P_ref = val
"""Set [`ActiveGridFormingControllerB`](@ref) `ext`."""
set_ext!(value::ActiveGridFormingControllerB, val) = value.ext = val



function from_openapi(po::PD.ActiveGridFormingControllerB, refs::OpenAPIRefs)
    return ActiveGridFormingControllerB(;
        wFlag = _wire_required(po.wflag, "ActiveGridFormingControllerB", "wFlag"),
        FFlag = _wire_required(po.fflag, "ActiveGridFormingControllerB", "FFlag"),
        mp = _wire_required(po.mp, "ActiveGridFormingControllerB", "mp"),
        Tp = _wire_required(po.tp, "ActiveGridFormingControllerB", "Tp"),
        H = _wire_required(po.h, "ActiveGridFormingControllerB", "H"),
        D1 = _wire_required(po.d1, "ActiveGridFormingControllerB", "D1"),
        D2 = _wire_required(po.d2, "ActiveGridFormingControllerB", "D2"),
        wD = _wire_required(po.wd, "ActiveGridFormingControllerB", "wD"),
        dw_lim = _or_default(po.dw_lim, nothing),
        TPf = _wire_required(po.tpf, "ActiveGridFormingControllerB", "TPf"),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::ActiveGridFormingControllerB, refs::OpenAPIRefs)
    return PD.ActiveGridFormingControllerB(;
        id = component_id(refs, value),
        wflag = get_wFlag(value),
        fflag = get_FFlag(value),
        mp = get_mp(value),
        tp = get_Tp(value),
        h = get_H(value),
        d1 = get_D1(value),
        d2 = get_D2(value),
        wd = get_wD(value),
        dw_lim = _minmax_po(get_dw_lim(value)),
        tpf = get_TPf(value),
        p_ref = get_P_ref(value),
    )
end
