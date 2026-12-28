#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ReactiveGridFormingControllerA <: ReactivePowerControl
        TQf::Float64
        mq::Float64
        Q_lim::MinMax
        kpqmax::Float64
        kiqmax::Float64
        QVFlag::Bool
        V_ref::Float64
        Q_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Reactive power control of a grid-forming inverter with droop (WECC model REGFM_A1, PNNL-35110, Figure 3 (b)): a Q-V droop with controllers of the reactive power limits. Its output is the voltage reference of the inner control. <https://www.osti.gov/servlets/purl/2229442>

# Arguments
- `TQf::Float64`: Time constant of the reactive power measurement filter (s), validation range: `(0, nothing)`
- `mq::Float64`: Q-V droop gain (pu), validation range: `(0, nothing)`
- `Q_lim::MinMax`: Reactive power limits `(Qmin, Qmax)` (pu)
- `kpqmax::Float64`: Proportional gain of the reactive power limit controllers. Its usual value depends on the `VFlag` of the inner control (pu), validation range: `(0, nothing)`
- `kiqmax::Float64`: Integral gain of the reactive power limit controllers. Its usual value depends on the `VFlag` of the inner control (pu/s), validation range: `(0, nothing)`
- `QVFlag::Bool`: `true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power
- `V_ref::Float64`: (default: `1.0`) Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu), validation range: `(0, nothing)`
- `Q_ref::Float64`: (default: `0.0`) Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ReactiveGridFormingControllerA are:
	q_oc: Measured reactive power of the inverter model,
	x_Qmax: Integrator of the controller of the upper power limit,
	x_Qmin: Integrator of the controller of the lower power limit
- `n_states::Int`: (**Do not modify.**) ReactiveGridFormingControllerA has three states
"""
mutable struct ReactiveGridFormingControllerA <: ReactivePowerControl
    "Time constant of the reactive power measurement filter (s)"
    TQf::Float64
    "Q-V droop gain (pu)"
    mq::Float64
    "Reactive power limits `(Qmin, Qmax)` (pu)"
    Q_lim::MinMax
    "Proportional gain of the reactive power limit controllers. Its usual value depends on the `VFlag` of the inner control (pu)"
    kpqmax::Float64
    "Integral gain of the reactive power limit controllers. Its usual value depends on the `VFlag` of the inner control (pu/s)"
    kiqmax::Float64
    "`true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power"
    QVFlag::Bool
    "Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    V_ref::Float64
    "Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    Q_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ReactiveGridFormingControllerA are:
	q_oc: Measured reactive power of the inverter model,
	x_Qmax: Integrator of the controller of the upper power limit,
	x_Qmin: Integrator of the controller of the lower power limit"
    states::Vector{Symbol}
    "(**Do not modify.**) ReactiveGridFormingControllerA has three states"
    n_states::Int
end

function ReactiveGridFormingControllerA(TQf, mq, Q_lim, kpqmax, kiqmax, QVFlag, V_ref=1.0, Q_ref=0.0, ext=Dict{String, Any}(), )
    ReactiveGridFormingControllerA(TQf, mq, Q_lim, kpqmax, kiqmax, QVFlag, V_ref, Q_ref, ext, [:q_oc, :x_Qmax, :x_Qmin], 3, )
end

function ReactiveGridFormingControllerA(; TQf, mq, Q_lim, kpqmax, kiqmax, QVFlag, V_ref=1.0, Q_ref=0.0, ext=Dict{String, Any}(), states=[:q_oc, :x_Qmax, :x_Qmin], n_states=3, )
    ReactiveGridFormingControllerA(TQf, mq, Q_lim, kpqmax, kiqmax, QVFlag, V_ref, Q_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ReactiveGridFormingControllerA(::Nothing)
    ReactiveGridFormingControllerA(;
        TQf=0,
        mq=0,
        Q_lim=(min=0.0, max=0.0),
        kpqmax=0,
        kiqmax=0,
        QVFlag=false,
        V_ref=0,
        Q_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ReactiveGridFormingControllerA`](@ref) `TQf`."""
get_TQf(value::ReactiveGridFormingControllerA) = value.TQf
"""Get [`ReactiveGridFormingControllerA`](@ref) `mq`."""
get_mq(value::ReactiveGridFormingControllerA) = value.mq
"""Get [`ReactiveGridFormingControllerA`](@ref) `Q_lim`."""
get_Q_lim(value::ReactiveGridFormingControllerA) = value.Q_lim
"""Get [`ReactiveGridFormingControllerA`](@ref) `kpqmax`."""
get_kpqmax(value::ReactiveGridFormingControllerA) = value.kpqmax
"""Get [`ReactiveGridFormingControllerA`](@ref) `kiqmax`."""
get_kiqmax(value::ReactiveGridFormingControllerA) = value.kiqmax
"""Get [`ReactiveGridFormingControllerA`](@ref) `QVFlag`."""
get_QVFlag(value::ReactiveGridFormingControllerA) = value.QVFlag
"""Get [`ReactiveGridFormingControllerA`](@ref) `V_ref`."""
get_V_ref(value::ReactiveGridFormingControllerA) = value.V_ref
"""Get [`ReactiveGridFormingControllerA`](@ref) `Q_ref`."""
get_Q_ref(value::ReactiveGridFormingControllerA) = value.Q_ref
"""Get [`ReactiveGridFormingControllerA`](@ref) `ext`."""
get_ext(value::ReactiveGridFormingControllerA) = value.ext
"""Get [`ReactiveGridFormingControllerA`](@ref) `states`."""
get_states(value::ReactiveGridFormingControllerA) = value.states
"""Get [`ReactiveGridFormingControllerA`](@ref) `n_states`."""
get_n_states(value::ReactiveGridFormingControllerA) = value.n_states

"""Set [`ReactiveGridFormingControllerA`](@ref) `TQf`."""
set_TQf!(value::ReactiveGridFormingControllerA, val) = value.TQf = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `mq`."""
set_mq!(value::ReactiveGridFormingControllerA, val) = value.mq = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `Q_lim`."""
set_Q_lim!(value::ReactiveGridFormingControllerA, val) = value.Q_lim = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `kpqmax`."""
set_kpqmax!(value::ReactiveGridFormingControllerA, val) = value.kpqmax = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `kiqmax`."""
set_kiqmax!(value::ReactiveGridFormingControllerA, val) = value.kiqmax = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `QVFlag`."""
set_QVFlag!(value::ReactiveGridFormingControllerA, val) = value.QVFlag = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `V_ref`."""
set_V_ref!(value::ReactiveGridFormingControllerA, val) = value.V_ref = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `Q_ref`."""
set_Q_ref!(value::ReactiveGridFormingControllerA, val) = value.Q_ref = val
"""Set [`ReactiveGridFormingControllerA`](@ref) `ext`."""
set_ext!(value::ReactiveGridFormingControllerA, val) = value.ext = val



function from_openapi(po::PD.ReactiveGridFormingControllerA, refs::OpenAPIRefs)
    return ReactiveGridFormingControllerA(;
        TQf = _wire_required(po.tqf, "ReactiveGridFormingControllerA", "TQf"),
        mq = _wire_required(po.mq, "ReactiveGridFormingControllerA", "mq"),
        Q_lim = _or_default(po.q_lim, nothing),
        kpqmax = _wire_required(po.kpqmax, "ReactiveGridFormingControllerA", "kpqmax"),
        kiqmax = _wire_required(po.kiqmax, "ReactiveGridFormingControllerA", "kiqmax"),
        QVFlag = _wire_required(po.qvflag, "ReactiveGridFormingControllerA", "QVFlag"),
        V_ref = _or_default(po.v_ref, 1.0),
        Q_ref = _or_default(po.q_ref, 0.0),
    )
end

function to_openapi(value::ReactiveGridFormingControllerA, refs::OpenAPIRefs)
    return PD.ReactiveGridFormingControllerA(;
        id = component_id(refs, value),
        tqf = get_TQf(value),
        mq = get_mq(value),
        q_lim = _minmax_po(get_Q_lim(value)),
        kpqmax = get_kpqmax(value),
        kiqmax = get_kiqmax(value),
        qvflag = get_QVFlag(value),
        v_ref = get_V_ref(value),
        q_ref = get_Q_ref(value),
    )
end
