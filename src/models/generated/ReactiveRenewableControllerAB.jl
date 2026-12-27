#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ReactiveRenewableControllerAB <: ReactivePowerControl
        PF_Flag::Bool
        V_Flag::Bool
        T_p::Float64
        Q_lim_inner::MinMax
        V_lim::MinMax
        K_qp::Float64
        K_qi::Float64
        Plant_Flag::Bool
        bus_control::Int
        from_branch_control::Int
        to_branch_control::Int
        branch_id_control::String
        VC_Flag::Bool
        Ref_Flag::Bool
        T_fltr::Float64
        K_p::Float64
        K_i::Float64
        T_ft::Float64
        T_fv::Float64
        V_frz::Float64
        R_c::Float64
        X_c::Float64
        K_c::Float64
        e_lim::MinMax
        dbd_pnts::Tuple{Float64, Float64}
        Q_lim::MinMax
        Q_ref::Float64
        V_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Parameters of Reactive Power Controller including REPCA1 and REECB1

# Arguments
- `PF_Flag::Bool`: Flag for Power Factor Control for Outer Control of REECB1. `false`: Q-control, `true`: Power Factor Control
- `V_Flag::Bool`: Flag for Voltage Control for Outer Control of REECB1. `false`: Voltage Control, `true`: Q-Control
- `T_p::Float64`: Active power lag time constant in REECB (s). Used only when PF_Flag = 1, validation range: `(0, nothing)`
- `Q_lim_inner::MinMax`: Upper/Lower limit on reactive power input in REECB `(Q_min_inner, Q_max_inner)`. Only used when V_Flag = 1
- `V_lim::MinMax`: Upper/Lower limit on reactive power PI controller in REECB `(V_min, V_max)`. Only used when V_Flag = 1
- `K_qp::Float64`: Reactive power regulator proportional gain (used when V_Flag = 1), validation range: `(0, nothing)`
- `K_qi::Float64`: Reactive power regulator integral gain (used when V_Flag = 1), validation range: `(0, nothing)`
- `Plant_Flag::Bool`: (default: `true`) `true`: use the plant control REPC_A. `false`: the reference goes straight to the electrical control. Both outer controls need the same value
- `bus_control::Int`: (default: `0`) ACBus identification [`number`](@ref ACBus) for voltage control. `0` identifies the local bus connected to this component, validation range: `(0, nothing)`
- `from_branch_control::Int`: (default: `0`) Monitored branch FROM bus identification number for line drop compensation (if 0 generator power will be used), validation range: `(0, nothing)`
- `to_branch_control::Int`: (default: `0`) Monitored branch TO bus identification number for line drop compensation (if 0 generator power will be used), validation range: `(0, nothing)`
- `branch_id_control::String`: (default: `"0"`) Circuit of the branch that the plant control measures
- `VC_Flag::Bool`: (default: `false`) Voltage Compensator Flag for REPCA1
- `Ref_Flag::Bool`: (default: `false`) Flag for Reactive Power Control for REPCA1. `false`: Q-control, `true`: V-control
- `T_fltr::Float64`: (default: `0.02`) Voltage or Q-power of REPCA Filter Time Constant, validation range: `(0, nothing)`
- `K_p::Float64`: (default: `0.0`) Reactive power PI control proportional gain, validation range: `(0, nothing)`
- `K_i::Float64`: (default: `0.0`) Reactive power PI control integral gain, validation range: `(0, nothing)`
- `T_ft::Float64`: (default: `0.0`) Reactive power lead time constant (s), validation range: `(0, nothing)`
- `T_fv::Float64`: (default: `0.05`) Reactive power lag time constant (s), validation range: `(0, nothing)`
- `V_frz::Float64`: (default: `0.0`) Voltage below which state ξq_oc (integrator state) is freeze, validation range: `(0, nothing)`
- `R_c::Float64`: (default: `0.0`) Line drop compensation resistance (used when VC_Flag = 1), validation range: `(0, nothing)`
- `X_c::Float64`: (default: `0.0`) Line drop compensation reactance (used when VC_Flag = 1), validation range: `(0, nothing)`
- `K_c::Float64`: (default: `0.0`) Reactive current compensation gain (pu) (used when VC_Flag = 0), validation range: `(0, nothing)`
- `e_lim::MinMax`: (default: `(min=-99.0, max=99.0)`) Upper/Lower limit on Voltage or Q-power deadband output `(e_min, e_max)`
- `dbd_pnts::Tuple{Float64, Float64}`: (default: `(0.0, 0.0)`) Voltage or Q-power error dead band thresholds `(dbd1, dbd2)`
- `Q_lim::MinMax`: (default: `(min=-99.0, max=99.0)`) Upper/Lower limit on reactive power V/Q control in REPCA `(Q_min, Q_max)`
- `Q_ref::Float64`: (default: `1.0`) Reference Reactive Power Set-point (pu)
- `V_ref::Float64`: (default: `1.0`) Reference Voltage Set-point (pu), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ReactiveRenewableControllerAB model depends on the Flag
- `n_states::Int`: (**Do not modify.**) The states of the ReactiveRenewableControllerAB model depends on the Flag
"""
mutable struct ReactiveRenewableControllerAB <: ReactivePowerControl
    "Flag for Power Factor Control for Outer Control of REECB1. `false`: Q-control, `true`: Power Factor Control"
    PF_Flag::Bool
    "Flag for Voltage Control for Outer Control of REECB1. `false`: Voltage Control, `true`: Q-Control"
    V_Flag::Bool
    "Active power lag time constant in REECB (s). Used only when PF_Flag = 1"
    T_p::Float64
    "Upper/Lower limit on reactive power input in REECB `(Q_min_inner, Q_max_inner)`. Only used when V_Flag = 1"
    Q_lim_inner::MinMax
    "Upper/Lower limit on reactive power PI controller in REECB `(V_min, V_max)`. Only used when V_Flag = 1"
    V_lim::MinMax
    "Reactive power regulator proportional gain (used when V_Flag = 1)"
    K_qp::Float64
    "Reactive power regulator integral gain (used when V_Flag = 1)"
    K_qi::Float64
    "`true`: use the plant control REPC_A. `false`: the reference goes straight to the electrical control. Both outer controls need the same value"
    Plant_Flag::Bool
    "ACBus identification [`number`](@ref ACBus) for voltage control. `0` identifies the local bus connected to this component"
    bus_control::Int
    "Monitored branch FROM bus identification number for line drop compensation (if 0 generator power will be used)"
    from_branch_control::Int
    "Monitored branch TO bus identification number for line drop compensation (if 0 generator power will be used)"
    to_branch_control::Int
    "Circuit of the branch that the plant control measures"
    branch_id_control::String
    "Voltage Compensator Flag for REPCA1"
    VC_Flag::Bool
    "Flag for Reactive Power Control for REPCA1. `false`: Q-control, `true`: V-control"
    Ref_Flag::Bool
    "Voltage or Q-power of REPCA Filter Time Constant"
    T_fltr::Float64
    "Reactive power PI control proportional gain"
    K_p::Float64
    "Reactive power PI control integral gain"
    K_i::Float64
    "Reactive power lead time constant (s)"
    T_ft::Float64
    "Reactive power lag time constant (s)"
    T_fv::Float64
    "Voltage below which state ξq_oc (integrator state) is freeze"
    V_frz::Float64
    "Line drop compensation resistance (used when VC_Flag = 1)"
    R_c::Float64
    "Line drop compensation reactance (used when VC_Flag = 1)"
    X_c::Float64
    "Reactive current compensation gain (pu) (used when VC_Flag = 0)"
    K_c::Float64
    "Upper/Lower limit on Voltage or Q-power deadband output `(e_min, e_max)`"
    e_lim::MinMax
    "Voltage or Q-power error dead band thresholds `(dbd1, dbd2)`"
    dbd_pnts::Tuple{Float64, Float64}
    "Upper/Lower limit on reactive power V/Q control in REPCA `(Q_min, Q_max)`"
    Q_lim::MinMax
    "Reference Reactive Power Set-point (pu)"
    Q_ref::Float64
    "Reference Voltage Set-point (pu)"
    V_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ReactiveRenewableControllerAB model depends on the Flag"
    states::Vector{Symbol}
    "(**Do not modify.**) The states of the ReactiveRenewableControllerAB model depends on the Flag"
    n_states::Int
end

function ReactiveRenewableControllerAB(PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, K_qp, K_qi, Plant_Flag=true, bus_control=0, from_branch_control=0, to_branch_control=0, branch_id_control="0", VC_Flag=false, Ref_Flag=false, T_fltr=0.02, K_p=0.0, K_i=0.0, T_ft=0.0, T_fv=0.05, V_frz=0.0, R_c=0.0, X_c=0.0, K_c=0.0, e_lim=(min=-99.0, max=99.0), dbd_pnts=(0.0, 0.0), Q_lim=(min=-99.0, max=99.0), Q_ref=1.0, V_ref=1.0, ext=Dict{String, Any}(), )
    ReactiveRenewableControllerAB(PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, K_qp, K_qi, Plant_Flag, bus_control, from_branch_control, to_branch_control, branch_id_control, VC_Flag, Ref_Flag, T_fltr, K_p, K_i, T_ft, T_fv, V_frz, R_c, X_c, K_c, e_lim, dbd_pnts, Q_lim, Q_ref, V_ref, ext, PowerSystems.get_reactiveRETypeAB_states(Ref_Flag, PF_Flag, V_Flag, Plant_Flag)[1], PowerSystems.get_reactiveRETypeAB_states(Ref_Flag, PF_Flag, V_Flag, Plant_Flag)[2], )
end

function ReactiveRenewableControllerAB(; PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, K_qp, K_qi, Plant_Flag=true, bus_control=0, from_branch_control=0, to_branch_control=0, branch_id_control="0", VC_Flag=false, Ref_Flag=false, T_fltr=0.02, K_p=0.0, K_i=0.0, T_ft=0.0, T_fv=0.05, V_frz=0.0, R_c=0.0, X_c=0.0, K_c=0.0, e_lim=(min=-99.0, max=99.0), dbd_pnts=(0.0, 0.0), Q_lim=(min=-99.0, max=99.0), Q_ref=1.0, V_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_reactiveRETypeAB_states(Ref_Flag, PF_Flag, V_Flag, Plant_Flag)[1], n_states=PowerSystems.get_reactiveRETypeAB_states(Ref_Flag, PF_Flag, V_Flag, Plant_Flag)[2], )
    ReactiveRenewableControllerAB(PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, K_qp, K_qi, Plant_Flag, bus_control, from_branch_control, to_branch_control, branch_id_control, VC_Flag, Ref_Flag, T_fltr, K_p, K_i, T_ft, T_fv, V_frz, R_c, X_c, K_c, e_lim, dbd_pnts, Q_lim, Q_ref, V_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ReactiveRenewableControllerAB(::Nothing)
    ReactiveRenewableControllerAB(;
        PF_Flag=false,
        V_Flag=false,
        T_p=0,
        Q_lim_inner=(min=0.0, max=0.0),
        V_lim=(min=0.0, max=0.0),
        K_qp=0,
        K_qi=0,
        Plant_Flag=false,
        bus_control=0,
        from_branch_control=0,
        to_branch_control=0,
        branch_id_control="0",
        VC_Flag=false,
        Ref_Flag=false,
        T_fltr=0,
        K_p=0,
        K_i=0,
        T_ft=0,
        T_fv=0,
        V_frz=0,
        R_c=0,
        X_c=0,
        K_c=0,
        e_lim=(min=0.0, max=0.0),
        dbd_pnts=(0.0, 0.0),
        Q_lim=(min=0.0, max=0.0),
        Q_ref=0,
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ReactiveRenewableControllerAB`](@ref) `PF_Flag`."""
get_PF_Flag(value::ReactiveRenewableControllerAB) = value.PF_Flag
"""Get [`ReactiveRenewableControllerAB`](@ref) `V_Flag`."""
get_V_Flag(value::ReactiveRenewableControllerAB) = value.V_Flag
"""Get [`ReactiveRenewableControllerAB`](@ref) `T_p`."""
get_T_p(value::ReactiveRenewableControllerAB) = value.T_p
"""Get [`ReactiveRenewableControllerAB`](@ref) `Q_lim_inner`."""
get_Q_lim_inner(value::ReactiveRenewableControllerAB) = value.Q_lim_inner
"""Get [`ReactiveRenewableControllerAB`](@ref) `V_lim`."""
get_V_lim(value::ReactiveRenewableControllerAB) = value.V_lim
"""Get [`ReactiveRenewableControllerAB`](@ref) `K_qp`."""
get_K_qp(value::ReactiveRenewableControllerAB) = value.K_qp
"""Get [`ReactiveRenewableControllerAB`](@ref) `K_qi`."""
get_K_qi(value::ReactiveRenewableControllerAB) = value.K_qi
"""Get [`ReactiveRenewableControllerAB`](@ref) `Plant_Flag`."""
get_Plant_Flag(value::ReactiveRenewableControllerAB) = value.Plant_Flag
"""Get [`ReactiveRenewableControllerAB`](@ref) `bus_control`."""
get_bus_control(value::ReactiveRenewableControllerAB) = value.bus_control
"""Get [`ReactiveRenewableControllerAB`](@ref) `from_branch_control`."""
get_from_branch_control(value::ReactiveRenewableControllerAB) = value.from_branch_control
"""Get [`ReactiveRenewableControllerAB`](@ref) `to_branch_control`."""
get_to_branch_control(value::ReactiveRenewableControllerAB) = value.to_branch_control
"""Get [`ReactiveRenewableControllerAB`](@ref) `branch_id_control`."""
get_branch_id_control(value::ReactiveRenewableControllerAB) = value.branch_id_control
"""Get [`ReactiveRenewableControllerAB`](@ref) `VC_Flag`."""
get_VC_Flag(value::ReactiveRenewableControllerAB) = value.VC_Flag
"""Get [`ReactiveRenewableControllerAB`](@ref) `Ref_Flag`."""
get_Ref_Flag(value::ReactiveRenewableControllerAB) = value.Ref_Flag
"""Get [`ReactiveRenewableControllerAB`](@ref) `T_fltr`."""
get_T_fltr(value::ReactiveRenewableControllerAB) = value.T_fltr
"""Get [`ReactiveRenewableControllerAB`](@ref) `K_p`."""
get_K_p(value::ReactiveRenewableControllerAB) = value.K_p
"""Get [`ReactiveRenewableControllerAB`](@ref) `K_i`."""
get_K_i(value::ReactiveRenewableControllerAB) = value.K_i
"""Get [`ReactiveRenewableControllerAB`](@ref) `T_ft`."""
get_T_ft(value::ReactiveRenewableControllerAB) = value.T_ft
"""Get [`ReactiveRenewableControllerAB`](@ref) `T_fv`."""
get_T_fv(value::ReactiveRenewableControllerAB) = value.T_fv
"""Get [`ReactiveRenewableControllerAB`](@ref) `V_frz`."""
get_V_frz(value::ReactiveRenewableControllerAB) = value.V_frz
"""Get [`ReactiveRenewableControllerAB`](@ref) `R_c`."""
get_R_c(value::ReactiveRenewableControllerAB) = value.R_c
"""Get [`ReactiveRenewableControllerAB`](@ref) `X_c`."""
get_X_c(value::ReactiveRenewableControllerAB) = value.X_c
"""Get [`ReactiveRenewableControllerAB`](@ref) `K_c`."""
get_K_c(value::ReactiveRenewableControllerAB) = value.K_c
"""Get [`ReactiveRenewableControllerAB`](@ref) `e_lim`."""
get_e_lim(value::ReactiveRenewableControllerAB) = value.e_lim
"""Get [`ReactiveRenewableControllerAB`](@ref) `dbd_pnts`."""
get_dbd_pnts(value::ReactiveRenewableControllerAB) = value.dbd_pnts
"""Get [`ReactiveRenewableControllerAB`](@ref) `Q_lim`."""
get_Q_lim(value::ReactiveRenewableControllerAB) = value.Q_lim
"""Get [`ReactiveRenewableControllerAB`](@ref) `Q_ref`."""
get_Q_ref(value::ReactiveRenewableControllerAB) = value.Q_ref
"""Get [`ReactiveRenewableControllerAB`](@ref) `V_ref`."""
get_V_ref(value::ReactiveRenewableControllerAB) = value.V_ref
"""Get [`ReactiveRenewableControllerAB`](@ref) `ext`."""
get_ext(value::ReactiveRenewableControllerAB) = value.ext
"""Get [`ReactiveRenewableControllerAB`](@ref) `states`."""
get_states(value::ReactiveRenewableControllerAB) = value.states
"""Get [`ReactiveRenewableControllerAB`](@ref) `n_states`."""
get_n_states(value::ReactiveRenewableControllerAB) = value.n_states

"""Set [`ReactiveRenewableControllerAB`](@ref) `T_p`."""
set_T_p!(value::ReactiveRenewableControllerAB, val) = value.T_p = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `Q_lim_inner`."""
set_Q_lim_inner!(value::ReactiveRenewableControllerAB, val) = value.Q_lim_inner = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `V_lim`."""
set_V_lim!(value::ReactiveRenewableControllerAB, val) = value.V_lim = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `K_qp`."""
set_K_qp!(value::ReactiveRenewableControllerAB, val) = value.K_qp = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `K_qi`."""
set_K_qi!(value::ReactiveRenewableControllerAB, val) = value.K_qi = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `bus_control`."""
set_bus_control!(value::ReactiveRenewableControllerAB, val) = value.bus_control = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `from_branch_control`."""
set_from_branch_control!(value::ReactiveRenewableControllerAB, val) = value.from_branch_control = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `to_branch_control`."""
set_to_branch_control!(value::ReactiveRenewableControllerAB, val) = value.to_branch_control = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `branch_id_control`."""
set_branch_id_control!(value::ReactiveRenewableControllerAB, val) = value.branch_id_control = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `VC_Flag`."""
set_VC_Flag!(value::ReactiveRenewableControllerAB, val) = value.VC_Flag = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `T_fltr`."""
set_T_fltr!(value::ReactiveRenewableControllerAB, val) = value.T_fltr = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `K_p`."""
set_K_p!(value::ReactiveRenewableControllerAB, val) = value.K_p = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `K_i`."""
set_K_i!(value::ReactiveRenewableControllerAB, val) = value.K_i = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `T_ft`."""
set_T_ft!(value::ReactiveRenewableControllerAB, val) = value.T_ft = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `T_fv`."""
set_T_fv!(value::ReactiveRenewableControllerAB, val) = value.T_fv = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `V_frz`."""
set_V_frz!(value::ReactiveRenewableControllerAB, val) = value.V_frz = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `R_c`."""
set_R_c!(value::ReactiveRenewableControllerAB, val) = value.R_c = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `X_c`."""
set_X_c!(value::ReactiveRenewableControllerAB, val) = value.X_c = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `K_c`."""
set_K_c!(value::ReactiveRenewableControllerAB, val) = value.K_c = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `e_lim`."""
set_e_lim!(value::ReactiveRenewableControllerAB, val) = value.e_lim = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `dbd_pnts`."""
set_dbd_pnts!(value::ReactiveRenewableControllerAB, val) = value.dbd_pnts = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `Q_lim`."""
set_Q_lim!(value::ReactiveRenewableControllerAB, val) = value.Q_lim = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `Q_ref`."""
set_Q_ref!(value::ReactiveRenewableControllerAB, val) = value.Q_ref = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `V_ref`."""
set_V_ref!(value::ReactiveRenewableControllerAB, val) = value.V_ref = val
"""Set [`ReactiveRenewableControllerAB`](@ref) `ext`."""
set_ext!(value::ReactiveRenewableControllerAB, val) = value.ext = val



function from_openapi(po::PD.ReactiveRenewableControllerAB, refs::OpenAPIRefs)
    return ReactiveRenewableControllerAB(;
        PF_Flag = _wire_required(po.pf_flag, "ReactiveRenewableControllerAB", "PF_Flag"),
        V_Flag = _wire_required(po.v_flag, "ReactiveRenewableControllerAB", "V_Flag"),
        T_p = _wire_required(po.t_p, "ReactiveRenewableControllerAB", "T_p"),
        Q_lim_inner = _or_default(po.q_lim_inner, nothing),
        V_lim = _or_default(po.v_lim, nothing),
        K_qp = _wire_required(po.k_qp, "ReactiveRenewableControllerAB", "K_qp"),
        K_qi = _wire_required(po.k_qi, "ReactiveRenewableControllerAB", "K_qi"),
        Plant_Flag = _or_default(po.plant_flag, true),
        bus_control = _or_default(po.bus_control, 0),
        from_branch_control = _or_default(po.from_branch_control, 0),
        to_branch_control = _or_default(po.to_branch_control, 0),
        branch_id_control = _or_default(po.branch_id_control, "0"),
        VC_Flag = _or_default(po.vc_flag, false),
        Ref_Flag = _or_default(po.ref_flag, false),
        T_fltr = _or_default(po.t_fltr, 0.02),
        K_p = _or_default(po.k_p, 0.0),
        K_i = _or_default(po.k_i, 0.0),
        T_ft = _or_default(po.t_ft, 0.0),
        T_fv = _or_default(po.t_fv, 0.05),
        V_frz = _or_default(po.v_frz, 0.0),
        R_c = _or_default(po.r_c, 0.0),
        X_c = _or_default(po.x_c, 0.0),
        K_c = _or_default(po.k_c, 0.0),
        e_lim = _or_default(po.e_lim, (min=-99.0, max=99.0)),
        dbd_pnts = _wire_to_psy(Tuple{Float64, Float64}, po.dbd_pnts, (0.0, 0.0)),
        Q_lim = _or_default(po.q_lim, (min=-99.0, max=99.0)),
        Q_ref = _or_default(po.q_ref, 1.0),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::ReactiveRenewableControllerAB, refs::OpenAPIRefs)
    return PD.ReactiveRenewableControllerAB(;
        id = component_id(refs, value),
        pf_flag = get_PF_Flag(value),
        v_flag = get_V_Flag(value),
        t_p = get_T_p(value),
        q_lim_inner = _minmax_po(get_Q_lim_inner(value)),
        v_lim = _minmax_po(get_V_lim(value)),
        k_qp = get_K_qp(value),
        k_qi = get_K_qi(value),
        plant_flag = get_Plant_Flag(value),
        bus_control = get_bus_control(value),
        from_branch_control = get_from_branch_control(value),
        to_branch_control = get_to_branch_control(value),
        branch_id_control = get_branch_id_control(value),
        vc_flag = get_VC_Flag(value),
        ref_flag = get_Ref_Flag(value),
        t_fltr = get_T_fltr(value),
        k_p = get_K_p(value),
        k_i = get_K_i(value),
        t_ft = get_T_ft(value),
        t_fv = get_T_fv(value),
        v_frz = get_V_frz(value),
        r_c = get_R_c(value),
        x_c = get_X_c(value),
        k_c = get_K_c(value),
        e_lim = _minmax_po(get_e_lim(value)),
        dbd_pnts = _psy_to_wire(PC.DbdPnts, get_dbd_pnts(value)),
        q_lim = _minmax_po(get_Q_lim(value)),
        q_ref = get_Q_ref(value),
        v_ref = get_V_ref(value),
    )
end
