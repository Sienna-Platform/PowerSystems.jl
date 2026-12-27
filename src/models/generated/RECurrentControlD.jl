#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct RECurrentControlD <: InnerControl
        Q_Flag::Bool
        PQ_Flag::Bool
        VC_Flag::Bool
        Vdip_lim::MinMax
        T_rv::Float64
        dbd_pnts::Tuple{Float64, Float64}
        K_qv::Float64
        Iqinj_lim::MinMax
        V_ref0::Float64
        K_vp::Float64
        K_vi::Float64
        T_r1::Float64
        T_iq::Float64
        I_max::Float64
        Ke::Float64
        R_c::Float64
        X_c::Float64
        K_c::Float64
        VDL_q::Vector{IS.XY_COORDS}
        VDL_p::Vector{IS.XY_COORDS}
        Iq_frz::Float64
        T_hld::Float64
        T_hld2::Float64
        V_blk_lim::MinMax
        T_blk::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Current control of the WECC generic electrical control REEC_D for wind, solar and battery units: the voltage dip logic, the control of the voltage and the current limits. WECC memo RES Modeling Updates, Rev27b, February 2023, Figure 3. <https://www.wecc.org/sites/default/files/documents/meeting/2024/Memo_RES_Modeling_Updates_021623_Rev27b.pdf>

# Arguments
- `Q_Flag::Bool`: `true`: PI control of the voltage. `false`: reactive power divided by voltage
- `PQ_Flag::Bool`: Priority in the current limit. `true`: active current, `false`: reactive current
- `VC_Flag::Bool`: `true`: line drop compensation. `false`: reactive droop
- `Vdip_lim::MinMax`: Voltages `(Vdip, Vup)` that start the voltage dip logic. `(-1, 2)` disables it (pu)
- `T_rv::Float64`: Time constant of the voltage measurement (s), validation range: `(0, nothing)`
- `dbd_pnts::Tuple{Float64, Float64}`: Dead band `(dbd1, dbd2)` of the reactive injection (pu)
- `K_qv::Float64`: Gain of the reactive injection (pu), validation range: `(0, nothing)`
- `Iqinj_lim::MinMax`: Limits `(Iql1, Iqh1)` of the reactive injection (pu)
- `V_ref0::Float64`: Voltage reference of the injection. Zero means the voltage at the start (pu), validation range: `(0, nothing)`
- `K_vp::Float64`: Proportional gain of the voltage control (pu), validation range: `(0, nothing)`
- `K_vi::Float64`: Integral gain of the voltage control (pu/s), validation range: `(0, nothing)`
- `T_r1::Float64`: Time constant of the compensated voltage (s), validation range: `(0, nothing)`
- `T_iq::Float64`: Time constant of the reactive current with `Q_Flag = false` (s), validation range: `(0, nothing)`
- `I_max::Float64`: Current limit (pu), validation range: `(0, nothing)`
- `Ke::Float64`: Lowest active current as a part of the highest one: 0 for a generator, up to 1 for a battery, validation range: `(0, 1)`
- `R_c::Float64`: Resistance of the line drop compensation (pu), validation range: `(0, nothing)`
- `X_c::Float64`: Reactance of the line drop compensation (pu), validation range: `(0, nothing)`
- `K_c::Float64`: Gain of the reactive droop (pu), validation range: `(0, nothing)`
- `VDL_q::Vector{IS.XY_COORDS}`: Limit of the reactive current by voltage, as points `(x = V, y = I)`. Empty means no limit (pu)
- `VDL_p::Vector{IS.XY_COORDS}`: Limit of the active current by voltage, as points `(x = V, y = I)`. Empty means no limit (pu)
- `Iq_frz::Float64`: (default: `0.0`) Reactive current of the hold with a negative `T_hld` (pu)
- `T_hld::Float64`: (default: `0.0`) Time of the hold of the reactive current after a voltage dip. Positive: its last value, negative: `Iq_frz`, zero: no hold (s)
- `T_hld2::Float64`: (default: `0.0`) Time of the hold of the active current and its limit after a voltage dip (s), validation range: `(0, nothing)`
- `V_blk_lim::MinMax`: (default: `(min=-1.0, max=2.0)`) Voltages `(vblkl, vblkh)` that block the converter. `(-1, 2)` disables it (pu)
- `T_blk::Float64`: (default: `0.0`) Delay from the return of the voltage to the end of the block (s), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the RECurrentControlD depend on `Q_Flag`
- `n_states::Int`: (**Do not modify.**) The number of states of the RECurrentControlD depends on `Q_Flag`
"""
mutable struct RECurrentControlD <: InnerControl
    "`true`: PI control of the voltage. `false`: reactive power divided by voltage"
    Q_Flag::Bool
    "Priority in the current limit. `true`: active current, `false`: reactive current"
    PQ_Flag::Bool
    "`true`: line drop compensation. `false`: reactive droop"
    VC_Flag::Bool
    "Voltages `(Vdip, Vup)` that start the voltage dip logic. `(-1, 2)` disables it (pu)"
    Vdip_lim::MinMax
    "Time constant of the voltage measurement (s)"
    T_rv::Float64
    "Dead band `(dbd1, dbd2)` of the reactive injection (pu)"
    dbd_pnts::Tuple{Float64, Float64}
    "Gain of the reactive injection (pu)"
    K_qv::Float64
    "Limits `(Iql1, Iqh1)` of the reactive injection (pu)"
    Iqinj_lim::MinMax
    "Voltage reference of the injection. Zero means the voltage at the start (pu)"
    V_ref0::Float64
    "Proportional gain of the voltage control (pu)"
    K_vp::Float64
    "Integral gain of the voltage control (pu/s)"
    K_vi::Float64
    "Time constant of the compensated voltage (s)"
    T_r1::Float64
    "Time constant of the reactive current with `Q_Flag = false` (s)"
    T_iq::Float64
    "Current limit (pu)"
    I_max::Float64
    "Lowest active current as a part of the highest one: 0 for a generator, up to 1 for a battery"
    Ke::Float64
    "Resistance of the line drop compensation (pu)"
    R_c::Float64
    "Reactance of the line drop compensation (pu)"
    X_c::Float64
    "Gain of the reactive droop (pu)"
    K_c::Float64
    "Limit of the reactive current by voltage, as points `(x = V, y = I)`. Empty means no limit (pu)"
    VDL_q::Vector{IS.XY_COORDS}
    "Limit of the active current by voltage, as points `(x = V, y = I)`. Empty means no limit (pu)"
    VDL_p::Vector{IS.XY_COORDS}
    "Reactive current of the hold with a negative `T_hld` (pu)"
    Iq_frz::Float64
    "Time of the hold of the reactive current after a voltage dip. Positive: its last value, negative: `Iq_frz`, zero: no hold (s)"
    T_hld::Float64
    "Time of the hold of the active current and its limit after a voltage dip (s)"
    T_hld2::Float64
    "Voltages `(vblkl, vblkh)` that block the converter. `(-1, 2)` disables it (pu)"
    V_blk_lim::MinMax
    "Delay from the return of the voltage to the end of the block (s)"
    T_blk::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the RECurrentControlD depend on `Q_Flag`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the RECurrentControlD depends on `Q_Flag`"
    n_states::Int
end

function RECurrentControlD(Q_Flag, PQ_Flag, VC_Flag, Vdip_lim, T_rv, dbd_pnts, K_qv, Iqinj_lim, V_ref0, K_vp, K_vi, T_r1, T_iq, I_max, Ke, R_c, X_c, K_c, VDL_q, VDL_p, Iq_frz=0.0, T_hld=0.0, T_hld2=0.0, V_blk_lim=(min=-1.0, max=2.0), T_blk=0.0, ext=Dict{String, Any}(), )
    RECurrentControlD(Q_Flag, PQ_Flag, VC_Flag, Vdip_lim, T_rv, dbd_pnts, K_qv, Iqinj_lim, V_ref0, K_vp, K_vi, T_r1, T_iq, I_max, Ke, R_c, X_c, K_c, VDL_q, VDL_p, Iq_frz, T_hld, T_hld2, V_blk_lim, T_blk, ext, PowerSystems.get_RECurrentControlD_states(Q_Flag)[1], PowerSystems.get_RECurrentControlD_states(Q_Flag)[2], )
end

function RECurrentControlD(; Q_Flag, PQ_Flag, VC_Flag, Vdip_lim, T_rv, dbd_pnts, K_qv, Iqinj_lim, V_ref0, K_vp, K_vi, T_r1, T_iq, I_max, Ke, R_c, X_c, K_c, VDL_q, VDL_p, Iq_frz=0.0, T_hld=0.0, T_hld2=0.0, V_blk_lim=(min=-1.0, max=2.0), T_blk=0.0, ext=Dict{String, Any}(), states=PowerSystems.get_RECurrentControlD_states(Q_Flag)[1], n_states=PowerSystems.get_RECurrentControlD_states(Q_Flag)[2], )
    RECurrentControlD(Q_Flag, PQ_Flag, VC_Flag, Vdip_lim, T_rv, dbd_pnts, K_qv, Iqinj_lim, V_ref0, K_vp, K_vi, T_r1, T_iq, I_max, Ke, R_c, X_c, K_c, VDL_q, VDL_p, Iq_frz, T_hld, T_hld2, V_blk_lim, T_blk, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function RECurrentControlD(::Nothing)
    RECurrentControlD(;
        Q_Flag=false,
        PQ_Flag=false,
        VC_Flag=false,
        Vdip_lim=(min=0.0, max=0.0),
        T_rv=0,
        dbd_pnts=(0.0, 0.0),
        K_qv=0,
        Iqinj_lim=(min=0.0, max=0.0),
        V_ref0=0,
        K_vp=0,
        K_vi=0,
        T_r1=0,
        T_iq=0,
        I_max=0,
        Ke=0,
        R_c=0,
        X_c=0,
        K_c=0,
        VDL_q=Vector{IS.XY_COORDS}(),
        VDL_p=Vector{IS.XY_COORDS}(),
        Iq_frz=0,
        T_hld=0,
        T_hld2=0,
        V_blk_lim=(min=0.0, max=0.0),
        T_blk=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`RECurrentControlD`](@ref) `Q_Flag`."""
get_Q_Flag(value::RECurrentControlD) = value.Q_Flag
"""Get [`RECurrentControlD`](@ref) `PQ_Flag`."""
get_PQ_Flag(value::RECurrentControlD) = value.PQ_Flag
"""Get [`RECurrentControlD`](@ref) `VC_Flag`."""
get_VC_Flag(value::RECurrentControlD) = value.VC_Flag
"""Get [`RECurrentControlD`](@ref) `Vdip_lim`."""
get_Vdip_lim(value::RECurrentControlD) = value.Vdip_lim
"""Get [`RECurrentControlD`](@ref) `T_rv`."""
get_T_rv(value::RECurrentControlD) = value.T_rv
"""Get [`RECurrentControlD`](@ref) `dbd_pnts`."""
get_dbd_pnts(value::RECurrentControlD) = value.dbd_pnts
"""Get [`RECurrentControlD`](@ref) `K_qv`."""
get_K_qv(value::RECurrentControlD) = value.K_qv
"""Get [`RECurrentControlD`](@ref) `Iqinj_lim`."""
get_Iqinj_lim(value::RECurrentControlD) = value.Iqinj_lim
"""Get [`RECurrentControlD`](@ref) `V_ref0`."""
get_V_ref0(value::RECurrentControlD) = value.V_ref0
"""Get [`RECurrentControlD`](@ref) `K_vp`."""
get_K_vp(value::RECurrentControlD) = value.K_vp
"""Get [`RECurrentControlD`](@ref) `K_vi`."""
get_K_vi(value::RECurrentControlD) = value.K_vi
"""Get [`RECurrentControlD`](@ref) `T_r1`."""
get_T_r1(value::RECurrentControlD) = value.T_r1
"""Get [`RECurrentControlD`](@ref) `T_iq`."""
get_T_iq(value::RECurrentControlD) = value.T_iq
"""Get [`RECurrentControlD`](@ref) `I_max`."""
get_I_max(value::RECurrentControlD) = value.I_max
"""Get [`RECurrentControlD`](@ref) `Ke`."""
get_Ke(value::RECurrentControlD) = value.Ke
"""Get [`RECurrentControlD`](@ref) `R_c`."""
get_R_c(value::RECurrentControlD) = value.R_c
"""Get [`RECurrentControlD`](@ref) `X_c`."""
get_X_c(value::RECurrentControlD) = value.X_c
"""Get [`RECurrentControlD`](@ref) `K_c`."""
get_K_c(value::RECurrentControlD) = value.K_c
"""Get [`RECurrentControlD`](@ref) `VDL_q`."""
get_VDL_q(value::RECurrentControlD) = value.VDL_q
"""Get [`RECurrentControlD`](@ref) `VDL_p`."""
get_VDL_p(value::RECurrentControlD) = value.VDL_p
"""Get [`RECurrentControlD`](@ref) `Iq_frz`."""
get_Iq_frz(value::RECurrentControlD) = value.Iq_frz
"""Get [`RECurrentControlD`](@ref) `T_hld`."""
get_T_hld(value::RECurrentControlD) = value.T_hld
"""Get [`RECurrentControlD`](@ref) `T_hld2`."""
get_T_hld2(value::RECurrentControlD) = value.T_hld2
"""Get [`RECurrentControlD`](@ref) `V_blk_lim`."""
get_V_blk_lim(value::RECurrentControlD) = value.V_blk_lim
"""Get [`RECurrentControlD`](@ref) `T_blk`."""
get_T_blk(value::RECurrentControlD) = value.T_blk
"""Get [`RECurrentControlD`](@ref) `ext`."""
get_ext(value::RECurrentControlD) = value.ext
"""Get [`RECurrentControlD`](@ref) `states`."""
get_states(value::RECurrentControlD) = value.states
"""Get [`RECurrentControlD`](@ref) `n_states`."""
get_n_states(value::RECurrentControlD) = value.n_states

"""Set [`RECurrentControlD`](@ref) `PQ_Flag`."""
set_PQ_Flag!(value::RECurrentControlD, val) = value.PQ_Flag = val
"""Set [`RECurrentControlD`](@ref) `VC_Flag`."""
set_VC_Flag!(value::RECurrentControlD, val) = value.VC_Flag = val
"""Set [`RECurrentControlD`](@ref) `Vdip_lim`."""
set_Vdip_lim!(value::RECurrentControlD, val) = value.Vdip_lim = val
"""Set [`RECurrentControlD`](@ref) `T_rv`."""
set_T_rv!(value::RECurrentControlD, val) = value.T_rv = val
"""Set [`RECurrentControlD`](@ref) `dbd_pnts`."""
set_dbd_pnts!(value::RECurrentControlD, val) = value.dbd_pnts = val
"""Set [`RECurrentControlD`](@ref) `K_qv`."""
set_K_qv!(value::RECurrentControlD, val) = value.K_qv = val
"""Set [`RECurrentControlD`](@ref) `Iqinj_lim`."""
set_Iqinj_lim!(value::RECurrentControlD, val) = value.Iqinj_lim = val
"""Set [`RECurrentControlD`](@ref) `V_ref0`."""
set_V_ref0!(value::RECurrentControlD, val) = value.V_ref0 = val
"""Set [`RECurrentControlD`](@ref) `K_vp`."""
set_K_vp!(value::RECurrentControlD, val) = value.K_vp = val
"""Set [`RECurrentControlD`](@ref) `K_vi`."""
set_K_vi!(value::RECurrentControlD, val) = value.K_vi = val
"""Set [`RECurrentControlD`](@ref) `T_r1`."""
set_T_r1!(value::RECurrentControlD, val) = value.T_r1 = val
"""Set [`RECurrentControlD`](@ref) `T_iq`."""
set_T_iq!(value::RECurrentControlD, val) = value.T_iq = val
"""Set [`RECurrentControlD`](@ref) `I_max`."""
set_I_max!(value::RECurrentControlD, val) = value.I_max = val
"""Set [`RECurrentControlD`](@ref) `Ke`."""
set_Ke!(value::RECurrentControlD, val) = value.Ke = val
"""Set [`RECurrentControlD`](@ref) `R_c`."""
set_R_c!(value::RECurrentControlD, val) = value.R_c = val
"""Set [`RECurrentControlD`](@ref) `X_c`."""
set_X_c!(value::RECurrentControlD, val) = value.X_c = val
"""Set [`RECurrentControlD`](@ref) `K_c`."""
set_K_c!(value::RECurrentControlD, val) = value.K_c = val
"""Set [`RECurrentControlD`](@ref) `VDL_q`."""
set_VDL_q!(value::RECurrentControlD, val) = value.VDL_q = val
"""Set [`RECurrentControlD`](@ref) `VDL_p`."""
set_VDL_p!(value::RECurrentControlD, val) = value.VDL_p = val
"""Set [`RECurrentControlD`](@ref) `Iq_frz`."""
set_Iq_frz!(value::RECurrentControlD, val) = value.Iq_frz = val
"""Set [`RECurrentControlD`](@ref) `T_hld`."""
set_T_hld!(value::RECurrentControlD, val) = value.T_hld = val
"""Set [`RECurrentControlD`](@ref) `T_hld2`."""
set_T_hld2!(value::RECurrentControlD, val) = value.T_hld2 = val
"""Set [`RECurrentControlD`](@ref) `V_blk_lim`."""
set_V_blk_lim!(value::RECurrentControlD, val) = value.V_blk_lim = val
"""Set [`RECurrentControlD`](@ref) `T_blk`."""
set_T_blk!(value::RECurrentControlD, val) = value.T_blk = val
"""Set [`RECurrentControlD`](@ref) `ext`."""
set_ext!(value::RECurrentControlD, val) = value.ext = val



function from_openapi(po::PD.RECurrentControlD, refs::OpenAPIRefs)
    return RECurrentControlD(;
        Q_Flag = _wire_required(po.q_flag, "RECurrentControlD", "Q_Flag"),
        PQ_Flag = _wire_required(po.pq_flag, "RECurrentControlD", "PQ_Flag"),
        VC_Flag = _wire_required(po.vc_flag, "RECurrentControlD", "VC_Flag"),
        Vdip_lim = _or_default(po.vdip_lim, nothing),
        T_rv = _wire_required(po.t_rv, "RECurrentControlD", "T_rv"),
        dbd_pnts = _wire_to_psy(Tuple{Float64, Float64}, po.dbd_pnts),
        K_qv = _wire_required(po.k_qv, "RECurrentControlD", "K_qv"),
        Iqinj_lim = _or_default(po.iqinj_lim, nothing),
        V_ref0 = _wire_required(po.v_ref0, "RECurrentControlD", "V_ref0"),
        K_vp = _wire_required(po.k_vp, "RECurrentControlD", "K_vp"),
        K_vi = _wire_required(po.k_vi, "RECurrentControlD", "K_vi"),
        T_r1 = _wire_required(po.t_r1, "RECurrentControlD", "T_r1"),
        T_iq = _wire_required(po.t_iq, "RECurrentControlD", "T_iq"),
        I_max = _wire_required(po.i_max, "RECurrentControlD", "I_max"),
        Ke = _wire_required(po.ke, "RECurrentControlD", "Ke"),
        R_c = _wire_required(po.r_c, "RECurrentControlD", "R_c"),
        X_c = _wire_required(po.x_c, "RECurrentControlD", "X_c"),
        K_c = _wire_required(po.k_c, "RECurrentControlD", "K_c"),
        VDL_q = _wire_to_psy(Vector{IS.XY_COORDS}, po.vdl_q),
        VDL_p = _wire_to_psy(Vector{IS.XY_COORDS}, po.vdl_p),
        Iq_frz = _or_default(po.iq_frz, 0.0),
        T_hld = _or_default(po.t_hld, 0.0),
        T_hld2 = _or_default(po.t_hld2, 0.0),
        V_blk_lim = _or_default(po.v_blk_lim, (min=-1.0, max=2.0)),
        T_blk = _or_default(po.t_blk, 0.0),
    )
end

function to_openapi(value::RECurrentControlD, refs::OpenAPIRefs)
    return PD.RECurrentControlD(;
        id = component_id(refs, value),
        q_flag = get_Q_Flag(value),
        pq_flag = get_PQ_Flag(value),
        vc_flag = get_VC_Flag(value),
        vdip_lim = _minmax_po(get_Vdip_lim(value)),
        t_rv = get_T_rv(value),
        dbd_pnts = _psy_to_wire(PC.DbdPnts, get_dbd_pnts(value)),
        k_qv = get_K_qv(value),
        iqinj_lim = _minmax_po(get_Iqinj_lim(value)),
        v_ref0 = get_V_ref0(value),
        k_vp = get_K_vp(value),
        k_vi = get_K_vi(value),
        t_r1 = get_T_r1(value),
        t_iq = get_T_iq(value),
        i_max = get_I_max(value),
        ke = get_Ke(value),
        r_c = get_R_c(value),
        x_c = get_X_c(value),
        k_c = get_K_c(value),
        vdl_q = _psy_to_wire(get_VDL_q(value)),
        vdl_p = _psy_to_wire(get_VDL_p(value)),
        iq_frz = get_Iq_frz(value),
        t_hld = get_T_hld(value),
        t_hld2 = get_T_hld2(value),
        v_blk_lim = _minmax_po(get_V_blk_lim(value)),
        t_blk = get_T_blk(value),
    )
end
