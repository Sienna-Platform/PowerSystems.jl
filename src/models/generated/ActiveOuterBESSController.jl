#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ActiveOuterBESSController <: ActivePowerControl
        FL_P::Int
        T_rf::Float64
        K_osc::Float64
        K_w::Float64
        T_w::Float64
        T_l1::Float64
        T_l2::Float64
        T_lg1::Float64
        T_lg2::Float64
        K_d::Float64
        db_p::Float64
        K_pf::Float64
        K_if::Float64
        K_wd::Float64
        P_lim::MinMax
        dP_lim::MinMax
        P_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Active power control of a battery plant: constant power, damping of oscillations, frequency regulation, or the last two together. Calero et al., DOI 10.1109/TSG.2020.3016298, Figure 3. <https://doi.org/10.1109/TSG.2020.3016298>

# Arguments
- `FL_P::Int`: 0: constant power, 1: damping of oscillations, 2: frequency regulation, 3: both, validation range: `(0, 3)`
- `T_rf::Float64`: Time constant of the frequency measurement (s), validation range: `(0, nothing)`
- `K_osc::Float64`: Gain of the damping branch (pu)
- `K_w::Float64`: Gain of the washout, validation range: `(0, nothing)`
- `T_w::Float64`: Time constant of the washout (s), validation range: `(0, nothing)`
- `T_l1::Float64`: Lead time constant of the first lead-lag, not used if `T_l2` is zero (s), validation range: `(0, nothing)`
- `T_l2::Float64`: Lag time constant of the first lead-lag (s), validation range: `(0, nothing)`
- `T_lg1::Float64`: Lead time constant of the second lead-lag, not used if `T_lg2` is zero (s), validation range: `(0, nothing)`
- `T_lg2::Float64`: Lag time constant of the second lead-lag (s), validation range: `(0, nothing)`
- `K_d::Float64`: Droop gain, power for each pu of frequency. Zero selects the PI control (pu), validation range: `(0, nothing)`
- `db_p::Float64`: Dead band of the droop, on each side of zero (pu), validation range: `(0, nothing)`
- `K_pf::Float64`: Proportional gain of the PI control (pu), validation range: `(0, nothing)`
- `K_if::Float64`: Integral gain of the PI control (pu/s), validation range: `(0, nothing)`
- `K_wd::Float64`: Anti-windup gain of the PI control (1/s), validation range: `(0, nothing)`
- `P_lim::MinMax`: Limits `(P_min, P_max)` of each branch and of the reference. They must contain zero (pu)
- `dP_lim::MinMax`: Ramp limits `(dP_min, dP_max)` of the reference, without effect on the damping branch. They must contain zero. `(-99, 99)` means no limit (pu/s)
- `P_ref::Float64`: (default: `1.0`) Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ActiveOuterBESSController depend on `FL_P`, `K_d` and `dP_lim`
- `n_states::Int`: (**Do not modify.**) The number of states of the ActiveOuterBESSController depends on `FL_P`, `K_d` and `dP_lim`
"""
mutable struct ActiveOuterBESSController <: ActivePowerControl
    "0: constant power, 1: damping of oscillations, 2: frequency regulation, 3: both"
    FL_P::Int
    "Time constant of the frequency measurement (s)"
    T_rf::Float64
    "Gain of the damping branch (pu)"
    K_osc::Float64
    "Gain of the washout"
    K_w::Float64
    "Time constant of the washout (s)"
    T_w::Float64
    "Lead time constant of the first lead-lag, not used if `T_l2` is zero (s)"
    T_l1::Float64
    "Lag time constant of the first lead-lag (s)"
    T_l2::Float64
    "Lead time constant of the second lead-lag, not used if `T_lg2` is zero (s)"
    T_lg1::Float64
    "Lag time constant of the second lead-lag (s)"
    T_lg2::Float64
    "Droop gain, power for each pu of frequency. Zero selects the PI control (pu)"
    K_d::Float64
    "Dead band of the droop, on each side of zero (pu)"
    db_p::Float64
    "Proportional gain of the PI control (pu)"
    K_pf::Float64
    "Integral gain of the PI control (pu/s)"
    K_if::Float64
    "Anti-windup gain of the PI control (1/s)"
    K_wd::Float64
    "Limits `(P_min, P_max)` of each branch and of the reference. They must contain zero (pu)"
    P_lim::MinMax
    "Ramp limits `(dP_min, dP_max)` of the reference, without effect on the damping branch. They must contain zero. `(-99, 99)` means no limit (pu/s)"
    dP_lim::MinMax
    "Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    P_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ActiveOuterBESSController depend on `FL_P`, `K_d` and `dP_lim`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the ActiveOuterBESSController depends on `FL_P`, `K_d` and `dP_lim`"
    n_states::Int
end

function ActiveOuterBESSController(FL_P, T_rf, K_osc, K_w, T_w, T_l1, T_l2, T_lg1, T_lg2, K_d, db_p, K_pf, K_if, K_wd, P_lim, dP_lim, P_ref=1.0, ext=Dict{String, Any}(), )
    ActiveOuterBESSController(FL_P, T_rf, K_osc, K_w, T_w, T_l1, T_l2, T_lg1, T_lg2, K_d, db_p, K_pf, K_if, K_wd, P_lim, dP_lim, P_ref, ext, PowerSystems.get_activeBESS_states(FL_P, K_d, dP_lim)[1], PowerSystems.get_activeBESS_states(FL_P, K_d, dP_lim)[2], )
end

function ActiveOuterBESSController(; FL_P, T_rf, K_osc, K_w, T_w, T_l1, T_l2, T_lg1, T_lg2, K_d, db_p, K_pf, K_if, K_wd, P_lim, dP_lim, P_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_activeBESS_states(FL_P, K_d, dP_lim)[1], n_states=PowerSystems.get_activeBESS_states(FL_P, K_d, dP_lim)[2], )
    ActiveOuterBESSController(FL_P, T_rf, K_osc, K_w, T_w, T_l1, T_l2, T_lg1, T_lg2, K_d, db_p, K_pf, K_if, K_wd, P_lim, dP_lim, P_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ActiveOuterBESSController(::Nothing)
    ActiveOuterBESSController(;
        FL_P=0,
        T_rf=0,
        K_osc=0,
        K_w=0,
        T_w=0,
        T_l1=0,
        T_l2=0,
        T_lg1=0,
        T_lg2=0,
        K_d=0,
        db_p=0,
        K_pf=0,
        K_if=0,
        K_wd=0,
        P_lim=(min=0.0, max=0.0),
        dP_lim=(min=0.0, max=0.0),
        P_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ActiveOuterBESSController`](@ref) `FL_P`."""
get_FL_P(value::ActiveOuterBESSController) = value.FL_P
"""Get [`ActiveOuterBESSController`](@ref) `T_rf`."""
get_T_rf(value::ActiveOuterBESSController) = value.T_rf
"""Get [`ActiveOuterBESSController`](@ref) `K_osc`."""
get_K_osc(value::ActiveOuterBESSController) = value.K_osc
"""Get [`ActiveOuterBESSController`](@ref) `K_w`."""
get_K_w(value::ActiveOuterBESSController) = value.K_w
"""Get [`ActiveOuterBESSController`](@ref) `T_w`."""
get_T_w(value::ActiveOuterBESSController) = value.T_w
"""Get [`ActiveOuterBESSController`](@ref) `T_l1`."""
get_T_l1(value::ActiveOuterBESSController) = value.T_l1
"""Get [`ActiveOuterBESSController`](@ref) `T_l2`."""
get_T_l2(value::ActiveOuterBESSController) = value.T_l2
"""Get [`ActiveOuterBESSController`](@ref) `T_lg1`."""
get_T_lg1(value::ActiveOuterBESSController) = value.T_lg1
"""Get [`ActiveOuterBESSController`](@ref) `T_lg2`."""
get_T_lg2(value::ActiveOuterBESSController) = value.T_lg2
"""Get [`ActiveOuterBESSController`](@ref) `K_d`."""
get_K_d(value::ActiveOuterBESSController) = value.K_d
"""Get [`ActiveOuterBESSController`](@ref) `db_p`."""
get_db_p(value::ActiveOuterBESSController) = value.db_p
"""Get [`ActiveOuterBESSController`](@ref) `K_pf`."""
get_K_pf(value::ActiveOuterBESSController) = value.K_pf
"""Get [`ActiveOuterBESSController`](@ref) `K_if`."""
get_K_if(value::ActiveOuterBESSController) = value.K_if
"""Get [`ActiveOuterBESSController`](@ref) `K_wd`."""
get_K_wd(value::ActiveOuterBESSController) = value.K_wd
"""Get [`ActiveOuterBESSController`](@ref) `P_lim`."""
get_P_lim(value::ActiveOuterBESSController) = value.P_lim
"""Get [`ActiveOuterBESSController`](@ref) `dP_lim`."""
get_dP_lim(value::ActiveOuterBESSController) = value.dP_lim
"""Get [`ActiveOuterBESSController`](@ref) `P_ref`."""
get_P_ref(value::ActiveOuterBESSController) = value.P_ref
"""Get [`ActiveOuterBESSController`](@ref) `ext`."""
get_ext(value::ActiveOuterBESSController) = value.ext
"""Get [`ActiveOuterBESSController`](@ref) `states`."""
get_states(value::ActiveOuterBESSController) = value.states
"""Get [`ActiveOuterBESSController`](@ref) `n_states`."""
get_n_states(value::ActiveOuterBESSController) = value.n_states

"""Set [`ActiveOuterBESSController`](@ref) `T_rf`."""
set_T_rf!(value::ActiveOuterBESSController, val) = value.T_rf = val
"""Set [`ActiveOuterBESSController`](@ref) `K_osc`."""
set_K_osc!(value::ActiveOuterBESSController, val) = value.K_osc = val
"""Set [`ActiveOuterBESSController`](@ref) `K_w`."""
set_K_w!(value::ActiveOuterBESSController, val) = value.K_w = val
"""Set [`ActiveOuterBESSController`](@ref) `T_w`."""
set_T_w!(value::ActiveOuterBESSController, val) = value.T_w = val
"""Set [`ActiveOuterBESSController`](@ref) `T_l1`."""
set_T_l1!(value::ActiveOuterBESSController, val) = value.T_l1 = val
"""Set [`ActiveOuterBESSController`](@ref) `T_l2`."""
set_T_l2!(value::ActiveOuterBESSController, val) = value.T_l2 = val
"""Set [`ActiveOuterBESSController`](@ref) `T_lg1`."""
set_T_lg1!(value::ActiveOuterBESSController, val) = value.T_lg1 = val
"""Set [`ActiveOuterBESSController`](@ref) `T_lg2`."""
set_T_lg2!(value::ActiveOuterBESSController, val) = value.T_lg2 = val
"""Set [`ActiveOuterBESSController`](@ref) `db_p`."""
set_db_p!(value::ActiveOuterBESSController, val) = value.db_p = val
"""Set [`ActiveOuterBESSController`](@ref) `K_pf`."""
set_K_pf!(value::ActiveOuterBESSController, val) = value.K_pf = val
"""Set [`ActiveOuterBESSController`](@ref) `K_if`."""
set_K_if!(value::ActiveOuterBESSController, val) = value.K_if = val
"""Set [`ActiveOuterBESSController`](@ref) `K_wd`."""
set_K_wd!(value::ActiveOuterBESSController, val) = value.K_wd = val
"""Set [`ActiveOuterBESSController`](@ref) `P_lim`."""
set_P_lim!(value::ActiveOuterBESSController, val) = value.P_lim = val
"""Set [`ActiveOuterBESSController`](@ref) `P_ref`."""
set_P_ref!(value::ActiveOuterBESSController, val) = value.P_ref = val
"""Set [`ActiveOuterBESSController`](@ref) `ext`."""
set_ext!(value::ActiveOuterBESSController, val) = value.ext = val



function from_openapi(po::PD.ActiveOuterBESSController, refs::OpenAPIRefs)
    return ActiveOuterBESSController(;
        FL_P = _wire_required(po.fl_p, "ActiveOuterBESSController", "FL_P"),
        T_rf = _wire_required(po.t_rf, "ActiveOuterBESSController", "T_rf"),
        K_osc = _wire_required(po.k_osc, "ActiveOuterBESSController", "K_osc"),
        K_w = _wire_required(po.k_w, "ActiveOuterBESSController", "K_w"),
        T_w = _wire_required(po.t_w, "ActiveOuterBESSController", "T_w"),
        T_l1 = _wire_required(po.t_l1, "ActiveOuterBESSController", "T_l1"),
        T_l2 = _wire_required(po.t_l2, "ActiveOuterBESSController", "T_l2"),
        T_lg1 = _wire_required(po.t_lg1, "ActiveOuterBESSController", "T_lg1"),
        T_lg2 = _wire_required(po.t_lg2, "ActiveOuterBESSController", "T_lg2"),
        K_d = _wire_required(po.k_d, "ActiveOuterBESSController", "K_d"),
        db_p = _wire_required(po.db_p, "ActiveOuterBESSController", "db_p"),
        K_pf = _wire_required(po.k_pf, "ActiveOuterBESSController", "K_pf"),
        K_if = _wire_required(po.k_if, "ActiveOuterBESSController", "K_if"),
        K_wd = _wire_required(po.k_wd, "ActiveOuterBESSController", "K_wd"),
        P_lim = _or_default(po.p_lim, nothing),
        dP_lim = _or_default(po.dp_lim, nothing),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::ActiveOuterBESSController, refs::OpenAPIRefs)
    return PD.ActiveOuterBESSController(;
        id = component_id(refs, value),
        fl_p = get_FL_P(value),
        t_rf = get_T_rf(value),
        k_osc = get_K_osc(value),
        k_w = get_K_w(value),
        t_w = get_T_w(value),
        t_l1 = get_T_l1(value),
        t_l2 = get_T_l2(value),
        t_lg1 = get_T_lg1(value),
        t_lg2 = get_T_lg2(value),
        k_d = get_K_d(value),
        db_p = get_db_p(value),
        k_pf = get_K_pf(value),
        k_if = get_K_if(value),
        k_wd = get_K_wd(value),
        p_lim = _minmax_po(get_P_lim(value)),
        dp_lim = _minmax_po(get_dP_lim(value)),
        p_ref = get_P_ref(value),
    )
end
