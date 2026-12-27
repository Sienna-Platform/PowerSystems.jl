#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ReactiveRenewableControllerAD <: ReactivePowerControl
        PF_Flag::Bool
        V_Flag::Bool
        T_p::Float64
        Q_lim_inner::MinMax
        V_lim::MinMax
        V_ref1::Float64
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
        QP_ratio::Float64
        Q_ref::Float64
        V_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Reactive power part of the WECC generic electrical control REEC_D, with the plant control REPC_A. WECC memo RES Modeling Updates, Rev27b, February 2023, Figure 3. <https://www.wecc.org/sites/default/files/documents/meeting/2024/Memo_RES_Modeling_Updates_021623_Rev27b.pdf>

# Arguments
- `PF_Flag::Bool`: `true`: constant power factor. `false`: the reference of the outer control
- `V_Flag::Bool`: `true`: PI control of the reactive power. `false`: the reference is a voltage
- `T_p::Float64`: Time constant of the active power measurement (s), validation range: `(0, nothing)`
- `Q_lim_inner::MinMax`: Limits `(qvmin, qvmax)` of the reactive power or voltage reference (pu)
- `V_lim::MinMax`: Limits of the voltage reference (pu)
- `V_ref1::Float64`: Bias of the voltage reference, used only with `V_Flag = false` (pu)
- `K_qp::Float64`: Proportional gain of the reactive power control (pu), validation range: `(0, nothing)`
- `K_qi::Float64`: Integral gain of the reactive power control (pu/s), validation range: `(0, nothing)`
- `Plant_Flag::Bool`: (default: `true`) `true`: use the plant control REPC_A. `false`: the reference goes straight to the electrical control. Both outer controls need the same value
- `bus_control::Int`: (default: `0`) Bus that the plant control measures. `0` is the bus of the device, validation range: `(0, nothing)`
- `from_branch_control::Int`: (default: `0`) From bus of the branch that the plant control measures. `0` is the output of the device, validation range: `(0, nothing)`
- `to_branch_control::Int`: (default: `0`) To bus of the branch that the plant control measures. `0` is the output of the device, validation range: `(0, nothing)`
- `branch_id_control::String`: (default: `"0"`) Circuit of the branch that the plant control measures
- `VC_Flag::Bool`: (default: `false`) Voltage of the plant control. `true`: line drop compensation. `false`: reactive droop
- `Ref_Flag::Bool`: (default: `false`) `true`: the plant control holds the voltage. `false`: it holds the reactive power
- `T_fltr::Float64`: (default: `0.02`) Time constant of the measured voltage or reactive power (s)
- `K_p::Float64`: (default: `0.0`) Proportional gain of the reactive power or voltage control of the plant (pu), validation range: `(0, nothing)`
- `K_i::Float64`: (default: `0.0`) Integral gain of the reactive power or voltage control of the plant (pu/s), validation range: `(0, nothing)`
- `T_ft::Float64`: (default: `0.0`) Lead time constant of the reactive output of the plant control (s), validation range: `(0, nothing)`
- `T_fv::Float64`: (default: `0.05`) Lag time constant of the reactive output of the plant control (s)
- `V_frz::Float64`: (default: `0.0`) Voltage below which the integrator of the plant control stops (pu), validation range: `(0, nothing)`
- `R_c::Float64`: (default: `0.0`) Resistance of the line drop compensation of the plant control (pu), validation range: `(0, nothing)`
- `X_c::Float64`: (default: `0.0`) Reactance of the line drop compensation of the plant control (pu), validation range: `(0, nothing)`
- `K_c::Float64`: (default: `0.0`) Gain of the reactive droop of the plant control (pu), validation range: `(0, nothing)`
- `e_lim::MinMax`: (default: `(min=-99.0, max=99.0)`) Limits of the voltage or reactive power error (pu)
- `dbd_pnts::Tuple{Float64, Float64}`: (default: `(0.0, 0.0)`) Dead band `(dbd1, dbd2)` of the voltage or reactive power error (pu)
- `Q_lim::MinMax`: (default: `(min=-99.0, max=99.0)`) Limits of the reactive output of the plant control (pu)
- `QP_ratio::Float64`: (default: `0.0`) Reactive power for each pu of active power with `PF_Flag = true`, set by the initialization of PowerSimulationsDynamics.jl
- `Q_ref::Float64`: (default: `1.0`) Reference of the reactive power, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `V_ref::Float64`: (default: `1.0`) Reference of the voltage, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ReactiveRenewableControllerAD depend on its flags
- `n_states::Int`: (**Do not modify.**) The number of states of the ReactiveRenewableControllerAD depends on its flags
"""
mutable struct ReactiveRenewableControllerAD <: ReactivePowerControl
    "`true`: constant power factor. `false`: the reference of the outer control"
    PF_Flag::Bool
    "`true`: PI control of the reactive power. `false`: the reference is a voltage"
    V_Flag::Bool
    "Time constant of the active power measurement (s)"
    T_p::Float64
    "Limits `(qvmin, qvmax)` of the reactive power or voltage reference (pu)"
    Q_lim_inner::MinMax
    "Limits of the voltage reference (pu)"
    V_lim::MinMax
    "Bias of the voltage reference, used only with `V_Flag = false` (pu)"
    V_ref1::Float64
    "Proportional gain of the reactive power control (pu)"
    K_qp::Float64
    "Integral gain of the reactive power control (pu/s)"
    K_qi::Float64
    "`true`: use the plant control REPC_A. `false`: the reference goes straight to the electrical control. Both outer controls need the same value"
    Plant_Flag::Bool
    "Bus that the plant control measures. `0` is the bus of the device"
    bus_control::Int
    "From bus of the branch that the plant control measures. `0` is the output of the device"
    from_branch_control::Int
    "To bus of the branch that the plant control measures. `0` is the output of the device"
    to_branch_control::Int
    "Circuit of the branch that the plant control measures"
    branch_id_control::String
    "Voltage of the plant control. `true`: line drop compensation. `false`: reactive droop"
    VC_Flag::Bool
    "`true`: the plant control holds the voltage. `false`: it holds the reactive power"
    Ref_Flag::Bool
    "Time constant of the measured voltage or reactive power (s)"
    T_fltr::Float64
    "Proportional gain of the reactive power or voltage control of the plant (pu)"
    K_p::Float64
    "Integral gain of the reactive power or voltage control of the plant (pu/s)"
    K_i::Float64
    "Lead time constant of the reactive output of the plant control (s)"
    T_ft::Float64
    "Lag time constant of the reactive output of the plant control (s)"
    T_fv::Float64
    "Voltage below which the integrator of the plant control stops (pu)"
    V_frz::Float64
    "Resistance of the line drop compensation of the plant control (pu)"
    R_c::Float64
    "Reactance of the line drop compensation of the plant control (pu)"
    X_c::Float64
    "Gain of the reactive droop of the plant control (pu)"
    K_c::Float64
    "Limits of the voltage or reactive power error (pu)"
    e_lim::MinMax
    "Dead band `(dbd1, dbd2)` of the voltage or reactive power error (pu)"
    dbd_pnts::Tuple{Float64, Float64}
    "Limits of the reactive output of the plant control (pu)"
    Q_lim::MinMax
    "Reactive power for each pu of active power with `PF_Flag = true`, set by the initialization of PowerSimulationsDynamics.jl"
    QP_ratio::Float64
    "Reference of the reactive power, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    Q_ref::Float64
    "Reference of the voltage, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    V_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ReactiveRenewableControllerAD depend on its flags"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the ReactiveRenewableControllerAD depends on its flags"
    n_states::Int
end

function ReactiveRenewableControllerAD(PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, V_ref1, K_qp, K_qi, Plant_Flag=true, bus_control=0, from_branch_control=0, to_branch_control=0, branch_id_control="0", VC_Flag=false, Ref_Flag=false, T_fltr=0.02, K_p=0.0, K_i=0.0, T_ft=0.0, T_fv=0.05, V_frz=0.0, R_c=0.0, X_c=0.0, K_c=0.0, e_lim=(min=-99.0, max=99.0), dbd_pnts=(0.0, 0.0), Q_lim=(min=-99.0, max=99.0), QP_ratio=0.0, Q_ref=1.0, V_ref=1.0, ext=Dict{String, Any}(), )
    ReactiveRenewableControllerAD(PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, V_ref1, K_qp, K_qi, Plant_Flag, bus_control, from_branch_control, to_branch_control, branch_id_control, VC_Flag, Ref_Flag, T_fltr, K_p, K_i, T_ft, T_fv, V_frz, R_c, X_c, K_c, e_lim, dbd_pnts, Q_lim, QP_ratio, Q_ref, V_ref, ext, PowerSystems.get_reactiveRETypeAD_states(PF_Flag, V_Flag, Plant_Flag, Ref_Flag)[1], PowerSystems.get_reactiveRETypeAD_states(PF_Flag, V_Flag, Plant_Flag, Ref_Flag)[2], )
end

function ReactiveRenewableControllerAD(; PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, V_ref1, K_qp, K_qi, Plant_Flag=true, bus_control=0, from_branch_control=0, to_branch_control=0, branch_id_control="0", VC_Flag=false, Ref_Flag=false, T_fltr=0.02, K_p=0.0, K_i=0.0, T_ft=0.0, T_fv=0.05, V_frz=0.0, R_c=0.0, X_c=0.0, K_c=0.0, e_lim=(min=-99.0, max=99.0), dbd_pnts=(0.0, 0.0), Q_lim=(min=-99.0, max=99.0), QP_ratio=0.0, Q_ref=1.0, V_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_reactiveRETypeAD_states(PF_Flag, V_Flag, Plant_Flag, Ref_Flag)[1], n_states=PowerSystems.get_reactiveRETypeAD_states(PF_Flag, V_Flag, Plant_Flag, Ref_Flag)[2], )
    ReactiveRenewableControllerAD(PF_Flag, V_Flag, T_p, Q_lim_inner, V_lim, V_ref1, K_qp, K_qi, Plant_Flag, bus_control, from_branch_control, to_branch_control, branch_id_control, VC_Flag, Ref_Flag, T_fltr, K_p, K_i, T_ft, T_fv, V_frz, R_c, X_c, K_c, e_lim, dbd_pnts, Q_lim, QP_ratio, Q_ref, V_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ReactiveRenewableControllerAD(::Nothing)
    ReactiveRenewableControllerAD(;
        PF_Flag=false,
        V_Flag=false,
        T_p=0,
        Q_lim_inner=(min=0.0, max=0.0),
        V_lim=(min=0.0, max=0.0),
        V_ref1=0,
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
        QP_ratio=0,
        Q_ref=0,
        V_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ReactiveRenewableControllerAD`](@ref) `PF_Flag`."""
get_PF_Flag(value::ReactiveRenewableControllerAD) = value.PF_Flag
"""Get [`ReactiveRenewableControllerAD`](@ref) `V_Flag`."""
get_V_Flag(value::ReactiveRenewableControllerAD) = value.V_Flag
"""Get [`ReactiveRenewableControllerAD`](@ref) `T_p`."""
get_T_p(value::ReactiveRenewableControllerAD) = value.T_p
"""Get [`ReactiveRenewableControllerAD`](@ref) `Q_lim_inner`."""
get_Q_lim_inner(value::ReactiveRenewableControllerAD) = value.Q_lim_inner
"""Get [`ReactiveRenewableControllerAD`](@ref) `V_lim`."""
get_V_lim(value::ReactiveRenewableControllerAD) = value.V_lim
"""Get [`ReactiveRenewableControllerAD`](@ref) `V_ref1`."""
get_V_ref1(value::ReactiveRenewableControllerAD) = value.V_ref1
"""Get [`ReactiveRenewableControllerAD`](@ref) `K_qp`."""
get_K_qp(value::ReactiveRenewableControllerAD) = value.K_qp
"""Get [`ReactiveRenewableControllerAD`](@ref) `K_qi`."""
get_K_qi(value::ReactiveRenewableControllerAD) = value.K_qi
"""Get [`ReactiveRenewableControllerAD`](@ref) `Plant_Flag`."""
get_Plant_Flag(value::ReactiveRenewableControllerAD) = value.Plant_Flag
"""Get [`ReactiveRenewableControllerAD`](@ref) `bus_control`."""
get_bus_control(value::ReactiveRenewableControllerAD) = value.bus_control
"""Get [`ReactiveRenewableControllerAD`](@ref) `from_branch_control`."""
get_from_branch_control(value::ReactiveRenewableControllerAD) = value.from_branch_control
"""Get [`ReactiveRenewableControllerAD`](@ref) `to_branch_control`."""
get_to_branch_control(value::ReactiveRenewableControllerAD) = value.to_branch_control
"""Get [`ReactiveRenewableControllerAD`](@ref) `branch_id_control`."""
get_branch_id_control(value::ReactiveRenewableControllerAD) = value.branch_id_control
"""Get [`ReactiveRenewableControllerAD`](@ref) `VC_Flag`."""
get_VC_Flag(value::ReactiveRenewableControllerAD) = value.VC_Flag
"""Get [`ReactiveRenewableControllerAD`](@ref) `Ref_Flag`."""
get_Ref_Flag(value::ReactiveRenewableControllerAD) = value.Ref_Flag
"""Get [`ReactiveRenewableControllerAD`](@ref) `T_fltr`."""
get_T_fltr(value::ReactiveRenewableControllerAD) = value.T_fltr
"""Get [`ReactiveRenewableControllerAD`](@ref) `K_p`."""
get_K_p(value::ReactiveRenewableControllerAD) = value.K_p
"""Get [`ReactiveRenewableControllerAD`](@ref) `K_i`."""
get_K_i(value::ReactiveRenewableControllerAD) = value.K_i
"""Get [`ReactiveRenewableControllerAD`](@ref) `T_ft`."""
get_T_ft(value::ReactiveRenewableControllerAD) = value.T_ft
"""Get [`ReactiveRenewableControllerAD`](@ref) `T_fv`."""
get_T_fv(value::ReactiveRenewableControllerAD) = value.T_fv
"""Get [`ReactiveRenewableControllerAD`](@ref) `V_frz`."""
get_V_frz(value::ReactiveRenewableControllerAD) = value.V_frz
"""Get [`ReactiveRenewableControllerAD`](@ref) `R_c`."""
get_R_c(value::ReactiveRenewableControllerAD) = value.R_c
"""Get [`ReactiveRenewableControllerAD`](@ref) `X_c`."""
get_X_c(value::ReactiveRenewableControllerAD) = value.X_c
"""Get [`ReactiveRenewableControllerAD`](@ref) `K_c`."""
get_K_c(value::ReactiveRenewableControllerAD) = value.K_c
"""Get [`ReactiveRenewableControllerAD`](@ref) `e_lim`."""
get_e_lim(value::ReactiveRenewableControllerAD) = value.e_lim
"""Get [`ReactiveRenewableControllerAD`](@ref) `dbd_pnts`."""
get_dbd_pnts(value::ReactiveRenewableControllerAD) = value.dbd_pnts
"""Get [`ReactiveRenewableControllerAD`](@ref) `Q_lim`."""
get_Q_lim(value::ReactiveRenewableControllerAD) = value.Q_lim
"""Get [`ReactiveRenewableControllerAD`](@ref) `QP_ratio`."""
get_QP_ratio(value::ReactiveRenewableControllerAD) = value.QP_ratio
"""Get [`ReactiveRenewableControllerAD`](@ref) `Q_ref`."""
get_Q_ref(value::ReactiveRenewableControllerAD) = value.Q_ref
"""Get [`ReactiveRenewableControllerAD`](@ref) `V_ref`."""
get_V_ref(value::ReactiveRenewableControllerAD) = value.V_ref
"""Get [`ReactiveRenewableControllerAD`](@ref) `ext`."""
get_ext(value::ReactiveRenewableControllerAD) = value.ext
"""Get [`ReactiveRenewableControllerAD`](@ref) `states`."""
get_states(value::ReactiveRenewableControllerAD) = value.states
"""Get [`ReactiveRenewableControllerAD`](@ref) `n_states`."""
get_n_states(value::ReactiveRenewableControllerAD) = value.n_states

"""Set [`ReactiveRenewableControllerAD`](@ref) `T_p`."""
set_T_p!(value::ReactiveRenewableControllerAD, val) = value.T_p = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `Q_lim_inner`."""
set_Q_lim_inner!(value::ReactiveRenewableControllerAD, val) = value.Q_lim_inner = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `V_lim`."""
set_V_lim!(value::ReactiveRenewableControllerAD, val) = value.V_lim = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `V_ref1`."""
set_V_ref1!(value::ReactiveRenewableControllerAD, val) = value.V_ref1 = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `K_qp`."""
set_K_qp!(value::ReactiveRenewableControllerAD, val) = value.K_qp = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `K_qi`."""
set_K_qi!(value::ReactiveRenewableControllerAD, val) = value.K_qi = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `bus_control`."""
set_bus_control!(value::ReactiveRenewableControllerAD, val) = value.bus_control = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `from_branch_control`."""
set_from_branch_control!(value::ReactiveRenewableControllerAD, val) = value.from_branch_control = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `to_branch_control`."""
set_to_branch_control!(value::ReactiveRenewableControllerAD, val) = value.to_branch_control = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `branch_id_control`."""
set_branch_id_control!(value::ReactiveRenewableControllerAD, val) = value.branch_id_control = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `VC_Flag`."""
set_VC_Flag!(value::ReactiveRenewableControllerAD, val) = value.VC_Flag = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `T_fltr`."""
set_T_fltr!(value::ReactiveRenewableControllerAD, val) = value.T_fltr = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `K_p`."""
set_K_p!(value::ReactiveRenewableControllerAD, val) = value.K_p = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `K_i`."""
set_K_i!(value::ReactiveRenewableControllerAD, val) = value.K_i = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `T_ft`."""
set_T_ft!(value::ReactiveRenewableControllerAD, val) = value.T_ft = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `T_fv`."""
set_T_fv!(value::ReactiveRenewableControllerAD, val) = value.T_fv = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `V_frz`."""
set_V_frz!(value::ReactiveRenewableControllerAD, val) = value.V_frz = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `R_c`."""
set_R_c!(value::ReactiveRenewableControllerAD, val) = value.R_c = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `X_c`."""
set_X_c!(value::ReactiveRenewableControllerAD, val) = value.X_c = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `K_c`."""
set_K_c!(value::ReactiveRenewableControllerAD, val) = value.K_c = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `e_lim`."""
set_e_lim!(value::ReactiveRenewableControllerAD, val) = value.e_lim = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `dbd_pnts`."""
set_dbd_pnts!(value::ReactiveRenewableControllerAD, val) = value.dbd_pnts = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `Q_lim`."""
set_Q_lim!(value::ReactiveRenewableControllerAD, val) = value.Q_lim = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `QP_ratio`."""
set_QP_ratio!(value::ReactiveRenewableControllerAD, val) = value.QP_ratio = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `Q_ref`."""
set_Q_ref!(value::ReactiveRenewableControllerAD, val) = value.Q_ref = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `V_ref`."""
set_V_ref!(value::ReactiveRenewableControllerAD, val) = value.V_ref = val
"""Set [`ReactiveRenewableControllerAD`](@ref) `ext`."""
set_ext!(value::ReactiveRenewableControllerAD, val) = value.ext = val



function from_openapi(po::PD.ReactiveRenewableControllerAD, refs::OpenAPIRefs)
    return ReactiveRenewableControllerAD(;
        PF_Flag = _wire_required(po.pf_flag, "ReactiveRenewableControllerAD", "PF_Flag"),
        V_Flag = _wire_required(po.v_flag, "ReactiveRenewableControllerAD", "V_Flag"),
        T_p = _wire_required(po.t_p, "ReactiveRenewableControllerAD", "T_p"),
        Q_lim_inner = _or_default(po.q_lim_inner, nothing),
        V_lim = _or_default(po.v_lim, nothing),
        V_ref1 = _wire_required(po.v_ref1, "ReactiveRenewableControllerAD", "V_ref1"),
        K_qp = _wire_required(po.k_qp, "ReactiveRenewableControllerAD", "K_qp"),
        K_qi = _wire_required(po.k_qi, "ReactiveRenewableControllerAD", "K_qi"),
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
        QP_ratio = _or_default(po.qp_ratio, 0.0),
        Q_ref = _or_default(po.q_ref, 1.0),
        V_ref = _or_default(po.v_ref, 1.0),
    )
end

function to_openapi(value::ReactiveRenewableControllerAD, refs::OpenAPIRefs)
    return PD.ReactiveRenewableControllerAD(;
        id = component_id(refs, value),
        pf_flag = get_PF_Flag(value),
        v_flag = get_V_Flag(value),
        t_p = get_T_p(value),
        q_lim_inner = _minmax_po(get_Q_lim_inner(value)),
        v_lim = _minmax_po(get_V_lim(value)),
        v_ref1 = get_V_ref1(value),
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
        qp_ratio = get_QP_ratio(value),
        q_ref = get_Q_ref(value),
        v_ref = get_V_ref(value),
    )
end
