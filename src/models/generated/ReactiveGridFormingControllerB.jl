#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ReactiveGridFormingControllerB <: ReactivePowerControl
        VdrpFlag::Bool
        QVFlag::Bool
        mq::Float64
        TQf::Float64
        V_ref::Float64
        Q_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Reactive power control of a grid-forming inverter with virtual synchronous machine control (WECC model REGFM_B1, UNIFI-2024-6-1, Figure 3): a droop of the voltage with the reactive power or with the reactive current. Its output is the voltage reference of the inner control. <https://www.osti.gov/servlets/purl/2376832>

# Arguments
- `VdrpFlag::Bool`: Input of the Q-V droop. `true`: reactive current. `false`: reactive power
- `QVFlag::Bool`: `true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power. No effect with `VdrpFlag = true`
- `mq::Float64`: Q-V droop gain. With `VdrpFlag = true` it is a virtual impedance (pu)
- `TQf::Float64`: Time constant of the reactive power measurement filter (s), validation range: `(0, nothing)`
- `V_ref::Float64`: (default: `1.0`) Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu), validation range: `(0, nothing)`
- `Q_ref::Float64`: (default: `0.0`) Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ReactiveGridFormingControllerB are:
	q_oc: Measured reactive power of the inverter model
- `n_states::Int`: (**Do not modify.**) ReactiveGridFormingControllerB has one state
"""
mutable struct ReactiveGridFormingControllerB <: ReactivePowerControl
    "Input of the Q-V droop. `true`: reactive current. `false`: reactive power"
    VdrpFlag::Bool
    "`true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power. No effect with `VdrpFlag = true`"
    QVFlag::Bool
    "Q-V droop gain. With `VdrpFlag = true` it is a virtual impedance (pu)"
    mq::Float64
    "Time constant of the reactive power measurement filter (s)"
    TQf::Float64
    "Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    V_ref::Float64
    "Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    Q_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ReactiveGridFormingControllerB are:
	q_oc: Measured reactive power of the inverter model"
    states::Vector{Symbol}
    "(**Do not modify.**) ReactiveGridFormingControllerB has one state"
    n_states::Int
end

function ReactiveGridFormingControllerB(VdrpFlag, QVFlag, mq, TQf, V_ref=1.0, Q_ref=0.0, ext=Dict{String, Any}(), )
    ReactiveGridFormingControllerB(VdrpFlag, QVFlag, mq, TQf, V_ref, Q_ref, ext, [:q_oc], 1, )
end

function ReactiveGridFormingControllerB(; VdrpFlag, QVFlag, mq, TQf, V_ref=1.0, Q_ref=0.0, ext=Dict{String, Any}(), states=[:q_oc], n_states=1, )
    ReactiveGridFormingControllerB(VdrpFlag, QVFlag, mq, TQf, V_ref, Q_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ReactiveGridFormingControllerB(::Nothing)
    ReactiveGridFormingControllerB(;
        VdrpFlag=false,
        QVFlag=false,
        mq=0,
        TQf=0,
        V_ref=0,
        Q_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ReactiveGridFormingControllerB`](@ref) `VdrpFlag`."""
get_VdrpFlag(value::ReactiveGridFormingControllerB) = value.VdrpFlag
"""Get [`ReactiveGridFormingControllerB`](@ref) `QVFlag`."""
get_QVFlag(value::ReactiveGridFormingControllerB) = value.QVFlag
"""Get [`ReactiveGridFormingControllerB`](@ref) `mq`."""
get_mq(value::ReactiveGridFormingControllerB) = value.mq
"""Get [`ReactiveGridFormingControllerB`](@ref) `TQf`."""
get_TQf(value::ReactiveGridFormingControllerB) = value.TQf
"""Get [`ReactiveGridFormingControllerB`](@ref) `V_ref`."""
get_V_ref(value::ReactiveGridFormingControllerB) = value.V_ref
"""Get [`ReactiveGridFormingControllerB`](@ref) `Q_ref`."""
get_Q_ref(value::ReactiveGridFormingControllerB) = value.Q_ref
"""Get [`ReactiveGridFormingControllerB`](@ref) `ext`."""
get_ext(value::ReactiveGridFormingControllerB) = value.ext
"""Get [`ReactiveGridFormingControllerB`](@ref) `states`."""
get_states(value::ReactiveGridFormingControllerB) = value.states
"""Get [`ReactiveGridFormingControllerB`](@ref) `n_states`."""
get_n_states(value::ReactiveGridFormingControllerB) = value.n_states

"""Set [`ReactiveGridFormingControllerB`](@ref) `VdrpFlag`."""
set_VdrpFlag!(value::ReactiveGridFormingControllerB, val) = value.VdrpFlag = val
"""Set [`ReactiveGridFormingControllerB`](@ref) `QVFlag`."""
set_QVFlag!(value::ReactiveGridFormingControllerB, val) = value.QVFlag = val
"""Set [`ReactiveGridFormingControllerB`](@ref) `mq`."""
set_mq!(value::ReactiveGridFormingControllerB, val) = value.mq = val
"""Set [`ReactiveGridFormingControllerB`](@ref) `TQf`."""
set_TQf!(value::ReactiveGridFormingControllerB, val) = value.TQf = val
"""Set [`ReactiveGridFormingControllerB`](@ref) `V_ref`."""
set_V_ref!(value::ReactiveGridFormingControllerB, val) = value.V_ref = val
"""Set [`ReactiveGridFormingControllerB`](@ref) `Q_ref`."""
set_Q_ref!(value::ReactiveGridFormingControllerB, val) = value.Q_ref = val
"""Set [`ReactiveGridFormingControllerB`](@ref) `ext`."""
set_ext!(value::ReactiveGridFormingControllerB, val) = value.ext = val



function from_openapi(po::PD.ReactiveGridFormingControllerB, refs::OpenAPIRefs)
    return ReactiveGridFormingControllerB(;
        VdrpFlag = _wire_required(po.vdrpflag, "ReactiveGridFormingControllerB", "VdrpFlag"),
        QVFlag = _wire_required(po.qvflag, "ReactiveGridFormingControllerB", "QVFlag"),
        mq = _wire_required(po.mq, "ReactiveGridFormingControllerB", "mq"),
        TQf = _wire_required(po.tqf, "ReactiveGridFormingControllerB", "TQf"),
        V_ref = _or_default(po.v_ref, 1.0),
        Q_ref = _or_default(po.q_ref, 0.0),
    )
end

function to_openapi(value::ReactiveGridFormingControllerB, refs::OpenAPIRefs)
    return PD.ReactiveGridFormingControllerB(;
        id = component_id(refs, value),
        vdrpflag = get_VdrpFlag(value),
        qvflag = get_QVFlag(value),
        mq = get_mq(value),
        tqf = get_TQf(value),
        v_ref = get_V_ref(value),
        q_ref = get_Q_ref(value),
    )
end
