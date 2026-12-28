#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct HYG3 <: TurbineGovernorDynamics
        PID_Flag::Bool
        R_gate::Float64
        R_elec::Float64
        Tt::Float64
        Td::Float64
        K1::Float64
        K2::Float64
        Ki::Float64
        Tf::Float64
        Kg::Float64
        Tp::Float64
        V_lim::MinMax
        G_lim::MinMax
        Tw::Float64
        At::Float64
        q_nl::Float64
        D_turb::Float64
        h0::Float64
        gate_curve::Vector{IS.XY_COORDS}
        T_rate::Float64
        db::Float64
        P_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        internal::InfrastructureSystemsInternal
    end

WECC hydro governor and turbine HYG3, with a PID control or a double derivative control. HYG3 in PSS/E and PSLF.

# Arguments
- `PID_Flag::Bool`: `true`: PID control. `false`: double derivative control
- `R_gate::Float64`: Droop of the gate command (pu)
- `R_elec::Float64`: Droop of the electrical power (pu)
- `Tt::Float64`: Time constant of the electrical power (s), validation range: `(0, nothing)`
- `Td::Float64`: Time constant of the input (s), validation range: `(0, nothing)`
- `K1::Float64`: Derivative gain
- `K2::Float64`: Proportional gain of the PID control, or gain of the double derivative
- `Ki::Float64`: Integral gain
- `Tf::Float64`: Time constant of the derivatives, above zero (s), validation range: `(0, nothing)`
- `Kg::Float64`: Gate servo gain, validation range: `(0, nothing)`
- `Tp::Float64`: Gate servo time constant (s), validation range: `(0, nothing)`
- `V_lim::MinMax`: Rate limits of the gate `(closing, opening)`, in pu/s
- `G_lim::MinMax`: Position limits of the gate (pu)
- `Tw::Float64`: Water inertia time constant, above zero (s), validation range: `(0, nothing)`
- `At::Float64`: Turbine gain, above zero, validation range: `(0, nothing)`
- `q_nl::Float64`: No-load flow of the turbine at the nominal head
- `D_turb::Float64`: Turbine damping factor, validation range: `(0, nothing)`
- `h0::Float64`: (default: `1.0`) Nominal head of the turbine, above zero, validation range: `(0, nothing)`
- `gate_curve::Vector{IS.XY_COORDS}`: (default: `Vector{IS.XY_COORDS}()`) Power of the turbine by gate position, as increasing points `(x = gate, y = power)`. The points (0, 0) and (1, 1) are added if they are not there. Empty means a straight line
- `T_rate::Float64`: (default: `0.0`) Turbine rating. Zero means the base power of the generator (MW), validation range: `(0, nothing)`
- `db::Float64`: (default: `0.0`) Speed deviation without a response of the governor (pu), validation range: `(0, nothing)`
- `P_ref::Float64`: (default: `1.0`) Reference Power Set-point (pu), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the HYG3 depend on `PID_Flag`
- `n_states::Int`: (**Do not modify.**) The number of states of the HYG3 depends on `PID_Flag`
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct HYG3 <: TurbineGovernorDynamics
    "`true`: PID control. `false`: double derivative control"
    PID_Flag::Bool
    "Droop of the gate command (pu)"
    R_gate::Float64
    "Droop of the electrical power (pu)"
    R_elec::Float64
    "Time constant of the electrical power (s)"
    Tt::Float64
    "Time constant of the input (s)"
    Td::Float64
    "Derivative gain"
    K1::Float64
    "Proportional gain of the PID control, or gain of the double derivative"
    K2::Float64
    "Integral gain"
    Ki::Float64
    "Time constant of the derivatives, above zero (s)"
    Tf::Float64
    "Gate servo gain"
    Kg::Float64
    "Gate servo time constant (s)"
    Tp::Float64
    "Rate limits of the gate `(closing, opening)`, in pu/s"
    V_lim::MinMax
    "Position limits of the gate (pu)"
    G_lim::MinMax
    "Water inertia time constant, above zero (s)"
    Tw::Float64
    "Turbine gain, above zero"
    At::Float64
    "No-load flow of the turbine at the nominal head"
    q_nl::Float64
    "Turbine damping factor"
    D_turb::Float64
    "Nominal head of the turbine, above zero"
    h0::Float64
    "Power of the turbine by gate position, as increasing points `(x = gate, y = power)`. The points (0, 0) and (1, 1) are added if they are not there. Empty means a straight line"
    gate_curve::Vector{IS.XY_COORDS}
    "Turbine rating. Zero means the base power of the generator (MW)"
    T_rate::Float64
    "Speed deviation without a response of the governor (pu)"
    db::Float64
    "Reference Power Set-point (pu)"
    P_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the HYG3 depend on `PID_Flag`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the HYG3 depends on `PID_Flag`"
    n_states::Int
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function HYG3(PID_Flag, R_gate, R_elec, Tt, Td, K1, K2, Ki, Tf, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0=1.0, gate_curve=Vector{IS.XY_COORDS}(), T_rate=0.0, db=0.0, P_ref=1.0, ext=Dict{String, Any}(), )
    HYG3(PID_Flag, R_gate, R_elec, Tt, Td, K1, K2, Ki, Tf, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0, gate_curve, T_rate, db, P_ref, ext, PowerSystems.get_HYG3_states(PID_Flag)[1], PowerSystems.get_HYG3_states(PID_Flag)[2], InfrastructureSystemsInternal(), )
end

function HYG3(; PID_Flag, R_gate, R_elec, Tt, Td, K1, K2, Ki, Tf, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0=1.0, gate_curve=Vector{IS.XY_COORDS}(), T_rate=0.0, db=0.0, P_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_HYG3_states(PID_Flag)[1], n_states=PowerSystems.get_HYG3_states(PID_Flag)[2], internal=InfrastructureSystemsInternal(), )
    HYG3(PID_Flag, R_gate, R_elec, Tt, Td, K1, K2, Ki, Tf, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0, gate_curve, T_rate, db, P_ref, ext, states, n_states, internal, )
end

# Constructor for demo purposes; non-functional.
function HYG3(::Nothing)
    HYG3(;
        PID_Flag=false,
        R_gate=0,
        R_elec=0,
        Tt=0,
        Td=0,
        K1=0,
        K2=0,
        Ki=0,
        Tf=0,
        Kg=0,
        Tp=0,
        V_lim=(min=0.0, max=0.0),
        G_lim=(min=0.0, max=0.0),
        Tw=0,
        At=0,
        q_nl=0,
        D_turb=0,
        h0=0,
        gate_curve=Vector{IS.XY_COORDS}(),
        T_rate=0,
        db=0,
        P_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`HYG3`](@ref) `PID_Flag`."""
get_PID_Flag(value::HYG3) = value.PID_Flag
"""Get [`HYG3`](@ref) `R_gate`."""
get_R_gate(value::HYG3) = value.R_gate
"""Get [`HYG3`](@ref) `R_elec`."""
get_R_elec(value::HYG3) = value.R_elec
"""Get [`HYG3`](@ref) `Tt`."""
get_Tt(value::HYG3) = value.Tt
"""Get [`HYG3`](@ref) `Td`."""
get_Td(value::HYG3) = value.Td
"""Get [`HYG3`](@ref) `K1`."""
get_K1(value::HYG3) = value.K1
"""Get [`HYG3`](@ref) `K2`."""
get_K2(value::HYG3) = value.K2
"""Get [`HYG3`](@ref) `Ki`."""
get_Ki(value::HYG3) = value.Ki
"""Get [`HYG3`](@ref) `Tf`."""
get_Tf(value::HYG3) = value.Tf
"""Get [`HYG3`](@ref) `Kg`."""
get_Kg(value::HYG3) = value.Kg
"""Get [`HYG3`](@ref) `Tp`."""
get_Tp(value::HYG3) = value.Tp
"""Get [`HYG3`](@ref) `V_lim`."""
get_V_lim(value::HYG3) = value.V_lim
"""Get [`HYG3`](@ref) `G_lim`."""
get_G_lim(value::HYG3) = value.G_lim
"""Get [`HYG3`](@ref) `Tw`."""
get_Tw(value::HYG3) = value.Tw
"""Get [`HYG3`](@ref) `At`."""
get_At(value::HYG3) = value.At
"""Get [`HYG3`](@ref) `q_nl`."""
get_q_nl(value::HYG3) = value.q_nl
"""Get [`HYG3`](@ref) `D_turb`."""
get_D_turb(value::HYG3) = value.D_turb
"""Get [`HYG3`](@ref) `h0`."""
get_h0(value::HYG3) = value.h0
"""Get [`HYG3`](@ref) `gate_curve`."""
get_gate_curve(value::HYG3) = value.gate_curve
"""Get [`HYG3`](@ref) `T_rate`."""
get_T_rate(value::HYG3) = value.T_rate
"""Get [`HYG3`](@ref) `db`."""
get_db(value::HYG3) = value.db
"""Get [`HYG3`](@ref) `P_ref`."""
get_P_ref(value::HYG3) = value.P_ref
"""Get [`HYG3`](@ref) `ext`."""
get_ext(value::HYG3) = value.ext
"""Get [`HYG3`](@ref) `states`."""
get_states(value::HYG3) = value.states
"""Get [`HYG3`](@ref) `n_states`."""
get_n_states(value::HYG3) = value.n_states
"""Get [`HYG3`](@ref) `internal`."""
get_internal(value::HYG3) = value.internal

"""Set [`HYG3`](@ref) `R_gate`."""
set_R_gate!(value::HYG3, val) = value.R_gate = val
"""Set [`HYG3`](@ref) `R_elec`."""
set_R_elec!(value::HYG3, val) = value.R_elec = val
"""Set [`HYG3`](@ref) `Tt`."""
set_Tt!(value::HYG3, val) = value.Tt = val
"""Set [`HYG3`](@ref) `Td`."""
set_Td!(value::HYG3, val) = value.Td = val
"""Set [`HYG3`](@ref) `K1`."""
set_K1!(value::HYG3, val) = value.K1 = val
"""Set [`HYG3`](@ref) `K2`."""
set_K2!(value::HYG3, val) = value.K2 = val
"""Set [`HYG3`](@ref) `Ki`."""
set_Ki!(value::HYG3, val) = value.Ki = val
"""Set [`HYG3`](@ref) `Tf`."""
set_Tf!(value::HYG3, val) = value.Tf = val
"""Set [`HYG3`](@ref) `Kg`."""
set_Kg!(value::HYG3, val) = value.Kg = val
"""Set [`HYG3`](@ref) `Tp`."""
set_Tp!(value::HYG3, val) = value.Tp = val
"""Set [`HYG3`](@ref) `V_lim`."""
set_V_lim!(value::HYG3, val) = value.V_lim = val
"""Set [`HYG3`](@ref) `G_lim`."""
set_G_lim!(value::HYG3, val) = value.G_lim = val
"""Set [`HYG3`](@ref) `Tw`."""
set_Tw!(value::HYG3, val) = value.Tw = val
"""Set [`HYG3`](@ref) `At`."""
set_At!(value::HYG3, val) = value.At = val
"""Set [`HYG3`](@ref) `q_nl`."""
set_q_nl!(value::HYG3, val) = value.q_nl = val
"""Set [`HYG3`](@ref) `D_turb`."""
set_D_turb!(value::HYG3, val) = value.D_turb = val
"""Set [`HYG3`](@ref) `h0`."""
set_h0!(value::HYG3, val) = value.h0 = val
"""Set [`HYG3`](@ref) `gate_curve`."""
set_gate_curve!(value::HYG3, val) = value.gate_curve = val
"""Set [`HYG3`](@ref) `T_rate`."""
set_T_rate!(value::HYG3, val) = value.T_rate = val
"""Set [`HYG3`](@ref) `db`."""
set_db!(value::HYG3, val) = value.db = val
"""Set [`HYG3`](@ref) `P_ref`."""
set_P_ref!(value::HYG3, val) = value.P_ref = val
"""Set [`HYG3`](@ref) `ext`."""
set_ext!(value::HYG3, val) = value.ext = val



function from_openapi(po::PD.HYG3, refs::OpenAPIRefs)
    return HYG3(;
        PID_Flag = _wire_required(po.pid_flag, "HYG3", "PID_Flag"),
        R_gate = _wire_required(po.r_gate, "HYG3", "R_gate"),
        R_elec = _wire_required(po.r_elec, "HYG3", "R_elec"),
        Tt = _wire_required(po.tt, "HYG3", "Tt"),
        Td = _wire_required(po.td, "HYG3", "Td"),
        K1 = _wire_required(po.k1, "HYG3", "K1"),
        K2 = _wire_required(po.k2, "HYG3", "K2"),
        Ki = _wire_required(po.ki, "HYG3", "Ki"),
        Tf = _wire_required(po.tf, "HYG3", "Tf"),
        Kg = _wire_required(po.kg, "HYG3", "Kg"),
        Tp = _wire_required(po.tp, "HYG3", "Tp"),
        V_lim = _or_default(po.v_lim, nothing),
        G_lim = _or_default(po.g_lim, nothing),
        Tw = _wire_required(po.tw, "HYG3", "Tw"),
        At = _wire_required(po.at, "HYG3", "At"),
        q_nl = _wire_required(po.q_nl, "HYG3", "q_nl"),
        D_turb = _wire_required(po.d_turb, "HYG3", "D_turb"),
        h0 = _or_default(po.h0, 1.0),
        gate_curve = _wire_to_psy(Vector{IS.XY_COORDS}, po.gate_curve, Vector{IS.XY_COORDS}()),
        T_rate = _or_default(po.t_rate, 0.0),
        db = _or_default(po.db, 0.0),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::HYG3, refs::OpenAPIRefs)
    return PD.HYG3(;
        id = component_id(refs, value),
        pid_flag = get_PID_Flag(value),
        r_gate = get_R_gate(value),
        r_elec = get_R_elec(value),
        tt = get_Tt(value),
        td = get_Td(value),
        k1 = get_K1(value),
        k2 = get_K2(value),
        ki = get_Ki(value),
        tf = get_Tf(value),
        kg = get_Kg(value),
        tp = get_Tp(value),
        v_lim = _minmax_po(get_V_lim(value)),
        g_lim = _minmax_po(get_G_lim(value)),
        tw = get_Tw(value),
        at = get_At(value),
        q_nl = get_q_nl(value),
        d_turb = get_D_turb(value),
        h0 = get_h0(value),
        gate_curve = _psy_to_wire(get_gate_curve(value)),
        t_rate = get_T_rate(value),
        db = get_db(value),
        p_ref = get_P_ref(value),
    )
end
