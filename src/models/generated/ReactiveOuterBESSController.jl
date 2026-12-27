#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ReactiveOuterBESSController <: ReactivePowerControl
        FL_Q::Int
        T_p::Float64
        T_rv::Float64
        db_q::Float64
        Kp_vr::Float64
        Ki_vr::Float64
        Q_lim::MinMax
        QP_ratio::Float64
        Q_ref::Float64
        V_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Reactive power control of a battery plant: constant reactive power, constant power factor or voltage regulation. Calero et al., DOI 10.1109/TSG.2020.3016298, Figure 4. <https://doi.org/10.1109/TSG.2020.3016298>

# Arguments
- `FL_Q::Int`: 0: constant reactive power, 1: constant power factor, 2: voltage regulation, validation range: `(0, 2)`
- `T_p::Float64`: Time constant of the active power measurement (s), validation range: `(0, nothing)`
- `T_rv::Float64`: Time constant of the voltage measurement (s), validation range: `(0, nothing)`
- `db_q::Float64`: Dead band of the voltage error, on each side of zero (pu), validation range: `(0, nothing)`
- `Kp_vr::Float64`: Proportional gain of the voltage control (pu), validation range: `(0, nothing)`
- `Ki_vr::Float64`: Integral gain of the voltage control (pu/s), validation range: `(0, nothing)`
- `Q_lim::MinMax`: Limits `(Q_min, Q_max)` of the reference (pu)
- `QP_ratio::Float64`: (default: `0.0`) Reactive power for each pu of active power with `FL_Q` = 1, set by the initialization of PowerSimulationsDynamics.jl
- `Q_ref::Float64`: (default: `1.0`) Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `V_ref::Float64`: (default: `1.0`) Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ReactiveOuterBESSController depend on `FL_Q`
- `n_states::Int`: (**Do not modify.**) The number of states of the ReactiveOuterBESSController depends on `FL_Q`
"""
mutable struct ReactiveOuterBESSController <: ReactivePowerControl
    "0: constant reactive power, 1: constant power factor, 2: voltage regulation"
    FL_Q::Int
    "Time constant of the active power measurement (s)"
    T_p::Float64
    "Time constant of the voltage measurement (s)"
    T_rv::Float64
    "Dead band of the voltage error, on each side of zero (pu)"
    db_q::Float64
    "Proportional gain of the voltage control (pu)"
    Kp_vr::Float64
    "Integral gain of the voltage control (pu/s)"
    Ki_vr::Float64
    "Limits `(Q_min, Q_max)` of the reference (pu)"
    Q_lim::MinMax
    "Reactive power for each pu of active power with `FL_Q` = 1, set by the initialization of PowerSimulationsDynamics.jl"
    QP_ratio::Float64
    "Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    Q_ref::Float64
    "Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    V_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ReactiveOuterBESSController depend on `FL_Q`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the ReactiveOuterBESSController depends on `FL_Q`"
    n_states::Int
end

function ReactiveOuterBESSController(FL_Q, T_p, T_rv, db_q, Kp_vr, Ki_vr, Q_lim, QP_ratio=0.0, Q_ref=1.0, V_ref=1.0, ext=Dict{String, Any}(), )
    ReactiveOuterBESSController(FL_Q, T_p, T_rv, db_q, Kp_vr, Ki_vr, Q_lim, QP_ratio, Q_ref, V_ref, ext, PowerSystems.get_reactiveBESS_states(FL_Q)[1], PowerSystems.get_reactiveBESS_states(FL_Q)[2], )
end

function ReactiveOuterBESSController(; FL_Q, T_p, T_rv, db_q, Kp_vr, Ki_vr, Q_lim, QP_ratio=0.0, Q_ref=1.0, V_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_reactiveBESS_states(FL_Q)[1], n_states=PowerSystems.get_reactiveBESS_states(FL_Q)[2], )
    ReactiveOuterBESSController(FL_Q, T_p, T_rv, db_q, Kp_vr, Ki_vr, Q_lim, QP_ratio, Q_ref, V_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ReactiveOuterBESSController(::Nothing)
    ReactiveOuterBESSController(;
        FL_Q=0,
        T_p=0,
        T_rv=0,
        db_q=0,
        Kp_vr=0,
        Ki_vr=0,
        Q_lim=(min=0.0, max=0.0),
        QP_ratio=0,
        Q_ref=0,
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ReactiveOuterBESSController`](@ref) `FL_Q`."""
get_FL_Q(value::ReactiveOuterBESSController) = value.FL_Q
"""Get [`ReactiveOuterBESSController`](@ref) `T_p`."""
get_T_p(value::ReactiveOuterBESSController) = value.T_p
"""Get [`ReactiveOuterBESSController`](@ref) `T_rv`."""
get_T_rv(value::ReactiveOuterBESSController) = value.T_rv
"""Get [`ReactiveOuterBESSController`](@ref) `db_q`."""
get_db_q(value::ReactiveOuterBESSController) = value.db_q
"""Get [`ReactiveOuterBESSController`](@ref) `Kp_vr`."""
get_Kp_vr(value::ReactiveOuterBESSController) = value.Kp_vr
"""Get [`ReactiveOuterBESSController`](@ref) `Ki_vr`."""
get_Ki_vr(value::ReactiveOuterBESSController) = value.Ki_vr
"""Get [`ReactiveOuterBESSController`](@ref) `Q_lim`."""
get_Q_lim(value::ReactiveOuterBESSController) = value.Q_lim
"""Get [`ReactiveOuterBESSController`](@ref) `QP_ratio`."""
get_QP_ratio(value::ReactiveOuterBESSController) = value.QP_ratio
"""Get [`ReactiveOuterBESSController`](@ref) `Q_ref`."""
get_Q_ref(value::ReactiveOuterBESSController) = value.Q_ref
"""Get [`ReactiveOuterBESSController`](@ref) `V_ref`."""
get_V_ref(value::ReactiveOuterBESSController) = value.V_ref
"""Get [`ReactiveOuterBESSController`](@ref) `ext`."""
get_ext(value::ReactiveOuterBESSController) = value.ext
"""Get [`ReactiveOuterBESSController`](@ref) `states`."""
get_states(value::ReactiveOuterBESSController) = value.states
"""Get [`ReactiveOuterBESSController`](@ref) `n_states`."""
get_n_states(value::ReactiveOuterBESSController) = value.n_states

"""Set [`ReactiveOuterBESSController`](@ref) `T_p`."""
set_T_p!(value::ReactiveOuterBESSController, val) = value.T_p = val
"""Set [`ReactiveOuterBESSController`](@ref) `T_rv`."""
set_T_rv!(value::ReactiveOuterBESSController, val) = value.T_rv = val
"""Set [`ReactiveOuterBESSController`](@ref) `db_q`."""
set_db_q!(value::ReactiveOuterBESSController, val) = value.db_q = val
"""Set [`ReactiveOuterBESSController`](@ref) `Kp_vr`."""
set_Kp_vr!(value::ReactiveOuterBESSController, val) = value.Kp_vr = val
"""Set [`ReactiveOuterBESSController`](@ref) `Ki_vr`."""
set_Ki_vr!(value::ReactiveOuterBESSController, val) = value.Ki_vr = val
"""Set [`ReactiveOuterBESSController`](@ref) `Q_lim`."""
set_Q_lim!(value::ReactiveOuterBESSController, val) = value.Q_lim = val
"""Set [`ReactiveOuterBESSController`](@ref) `QP_ratio`."""
set_QP_ratio!(value::ReactiveOuterBESSController, val) = value.QP_ratio = val
"""Set [`ReactiveOuterBESSController`](@ref) `Q_ref`."""
set_Q_ref!(value::ReactiveOuterBESSController, val) = value.Q_ref = val
"""Set [`ReactiveOuterBESSController`](@ref) `V_ref`."""
set_V_ref!(value::ReactiveOuterBESSController, val) = value.V_ref = val
"""Set [`ReactiveOuterBESSController`](@ref) `ext`."""
set_ext!(value::ReactiveOuterBESSController, val) = value.ext = val



function from_openapi(po::PD.ReactiveOuterBESSController, refs::OpenAPIRefs)
    return ReactiveOuterBESSController(;
        FL_Q = _wire_required(po.fl_q, "ReactiveOuterBESSController", "FL_Q"),
        T_p = _wire_required(po.t_p, "ReactiveOuterBESSController", "T_p"),
        T_rv = _wire_required(po.t_rv, "ReactiveOuterBESSController", "T_rv"),
        db_q = _wire_required(po.db_q, "ReactiveOuterBESSController", "db_q"),
        Kp_vr = _wire_required(po.kp_vr, "ReactiveOuterBESSController", "Kp_vr"),
        Ki_vr = _wire_required(po.ki_vr, "ReactiveOuterBESSController", "Ki_vr"),
        Q_lim = _or_default(po.q_lim, nothing),
        QP_ratio = _or_default(po.qp_ratio, 0.0),
        Q_ref = _or_default(po.q_ref, 1.0),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::ReactiveOuterBESSController, refs::OpenAPIRefs)
    return PD.ReactiveOuterBESSController(;
        id = component_id(refs, value),
        fl_q = get_FL_Q(value),
        t_p = get_T_p(value),
        t_rv = get_T_rv(value),
        db_q = get_db_q(value),
        kp_vr = get_Kp_vr(value),
        ki_vr = get_Ki_vr(value),
        q_lim = _minmax_po(get_Q_lim(value)),
        qp_ratio = get_QP_ratio(value),
        q_ref = get_Q_ref(value),
        v_ref = get_V_ref(value),
    )
end
