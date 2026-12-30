#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct HYGOVR <: TurbineGovernorDynamics
        R::Float64
        Td::Float64
        Tt::Float64
        T1::Float64
        T2::Float64
        T3::Float64
        T4::Float64
        T5::Float64
        T6::Float64
        T7::Float64
        T8::Float64
        Ki::Float64
        P_lim::MinMax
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
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

WECC hydro governor and turbine HYGOVR, with four lead-lag blocks and an integral control. HYGOVR1 in PSS/E, and HYGOVR in PSLF.

# Arguments
- `R::Float64`: Droop of the electrical power, or of the gate command if `Tt` is zero (pu)
- `Td::Float64`: Time constant of the input (s), validation range: `(0, nothing)`
- `Tt::Float64`: Time constant of the electrical power (s), validation range: `(0, nothing)`
- `T1::Float64`: Lead time constant of block 1 (s), validation range: `(0, nothing)`
- `T2::Float64`: Lag time constant of block 1 (s), validation range: `(0, nothing)`
- `T3::Float64`: Lead time constant of block 2 (s), validation range: `(0, nothing)`
- `T4::Float64`: Lag time constant of block 2 (s), validation range: `(0, nothing)`
- `T5::Float64`: Lead time constant of block 3 (s), validation range: `(0, nothing)`
- `T6::Float64`: Lag time constant of block 3 (s), validation range: `(0, nothing)`
- `T7::Float64`: Lead time constant of block 4 (s), validation range: `(0, nothing)`
- `T8::Float64`: Lag time constant of block 4 (s), validation range: `(0, nothing)`
- `Ki::Float64`: Integral gain
- `P_lim::MinMax`: Limits of the gate command (pu)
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
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	x_servo: Gate servo,
	x_gate: Gate position,
	x_flow: Turbine flow,
	x_pe: Measured electrical power,
	x_in: Measured speed deviation,
	x_int: Gate command,
	x_ll1: First lead-lag block,
	x_ll2: Second lead-lag block,
	x_ll3: Third lead-lag block,
	x_ll4: Fourth lead-lag block
- `n_states::Int`: (**Do not modify.**) HYGOVR has 10 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) HYGOVR has 10 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct HYGOVR <: TurbineGovernorDynamics
    "Droop of the electrical power, or of the gate command if `Tt` is zero (pu)"
    R::Float64
    "Time constant of the input (s)"
    Td::Float64
    "Time constant of the electrical power (s)"
    Tt::Float64
    "Lead time constant of block 1 (s)"
    T1::Float64
    "Lag time constant of block 1 (s)"
    T2::Float64
    "Lead time constant of block 2 (s)"
    T3::Float64
    "Lag time constant of block 2 (s)"
    T4::Float64
    "Lead time constant of block 3 (s)"
    T5::Float64
    "Lag time constant of block 3 (s)"
    T6::Float64
    "Lead time constant of block 4 (s)"
    T7::Float64
    "Lag time constant of block 4 (s)"
    T8::Float64
    "Integral gain"
    Ki::Float64
    "Limits of the gate command (pu)"
    P_lim::MinMax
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
    "(**Do not modify.**) The [states](@ref S) are:
	x_servo: Gate servo,
	x_gate: Gate position,
	x_flow: Turbine flow,
	x_pe: Measured electrical power,
	x_in: Measured speed deviation,
	x_int: Gate command,
	x_ll1: First lead-lag block,
	x_ll2: Second lead-lag block,
	x_ll3: Third lead-lag block,
	x_ll4: Fourth lead-lag block"
    states::Vector{Symbol}
    "(**Do not modify.**) HYGOVR has 10 states"
    n_states::Int
    "(**Do not modify.**) HYGOVR has 10 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function HYGOVR(R, Td, Tt, T1, T2, T3, T4, T5, T6, T7, T8, Ki, P_lim, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0=1.0, gate_curve=Vector{IS.XY_COORDS}(), T_rate=0.0, db=0.0, P_ref=1.0, ext=Dict{String, Any}(), )
    HYGOVR(R, Td, Tt, T1, T2, T3, T4, T5, T6, T7, T8, Ki, P_lim, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0, gate_curve, T_rate, db, P_ref, ext, [:x_servo, :x_gate, :x_flow, :x_pe, :x_in, :x_int, :x_ll1, :x_ll2, :x_ll3, :x_ll4], 10, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function HYGOVR(; R, Td, Tt, T1, T2, T3, T4, T5, T6, T7, T8, Ki, P_lim, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0=1.0, gate_curve=Vector{IS.XY_COORDS}(), T_rate=0.0, db=0.0, P_ref=1.0, ext=Dict{String, Any}(), states=[:x_servo, :x_gate, :x_flow, :x_pe, :x_in, :x_int, :x_ll1, :x_ll2, :x_ll3, :x_ll4], n_states=10, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    HYGOVR(R, Td, Tt, T1, T2, T3, T4, T5, T6, T7, T8, Ki, P_lim, Kg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0, gate_curve, T_rate, db, P_ref, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function HYGOVR(::Nothing)
    HYGOVR(;
        R=0,
        Td=0,
        Tt=0,
        T1=0,
        T2=0,
        T3=0,
        T4=0,
        T5=0,
        T6=0,
        T7=0,
        T8=0,
        Ki=0,
        P_lim=(min=0.0, max=0.0),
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

"""Get [`HYGOVR`](@ref) `R`."""
get_R(value::HYGOVR) = value.R
"""Get [`HYGOVR`](@ref) `Td`."""
get_Td(value::HYGOVR) = value.Td
"""Get [`HYGOVR`](@ref) `Tt`."""
get_Tt(value::HYGOVR) = value.Tt
"""Get [`HYGOVR`](@ref) `T1`."""
get_T1(value::HYGOVR) = value.T1
"""Get [`HYGOVR`](@ref) `T2`."""
get_T2(value::HYGOVR) = value.T2
"""Get [`HYGOVR`](@ref) `T3`."""
get_T3(value::HYGOVR) = value.T3
"""Get [`HYGOVR`](@ref) `T4`."""
get_T4(value::HYGOVR) = value.T4
"""Get [`HYGOVR`](@ref) `T5`."""
get_T5(value::HYGOVR) = value.T5
"""Get [`HYGOVR`](@ref) `T6`."""
get_T6(value::HYGOVR) = value.T6
"""Get [`HYGOVR`](@ref) `T7`."""
get_T7(value::HYGOVR) = value.T7
"""Get [`HYGOVR`](@ref) `T8`."""
get_T8(value::HYGOVR) = value.T8
"""Get [`HYGOVR`](@ref) `Ki`."""
get_Ki(value::HYGOVR) = value.Ki
"""Get [`HYGOVR`](@ref) `P_lim`."""
get_P_lim(value::HYGOVR) = value.P_lim
"""Get [`HYGOVR`](@ref) `Kg`."""
get_Kg(value::HYGOVR) = value.Kg
"""Get [`HYGOVR`](@ref) `Tp`."""
get_Tp(value::HYGOVR) = value.Tp
"""Get [`HYGOVR`](@ref) `V_lim`."""
get_V_lim(value::HYGOVR) = value.V_lim
"""Get [`HYGOVR`](@ref) `G_lim`."""
get_G_lim(value::HYGOVR) = value.G_lim
"""Get [`HYGOVR`](@ref) `Tw`."""
get_Tw(value::HYGOVR) = value.Tw
"""Get [`HYGOVR`](@ref) `At`."""
get_At(value::HYGOVR) = value.At
"""Get [`HYGOVR`](@ref) `q_nl`."""
get_q_nl(value::HYGOVR) = value.q_nl
"""Get [`HYGOVR`](@ref) `D_turb`."""
get_D_turb(value::HYGOVR) = value.D_turb
"""Get [`HYGOVR`](@ref) `h0`."""
get_h0(value::HYGOVR) = value.h0
"""Get [`HYGOVR`](@ref) `gate_curve`."""
get_gate_curve(value::HYGOVR) = value.gate_curve
"""Get [`HYGOVR`](@ref) `T_rate`."""
get_T_rate(value::HYGOVR) = value.T_rate
"""Get [`HYGOVR`](@ref) `db`."""
get_db(value::HYGOVR) = value.db
"""Get [`HYGOVR`](@ref) `P_ref`."""
get_P_ref(value::HYGOVR) = value.P_ref
"""Get [`HYGOVR`](@ref) `ext`."""
get_ext(value::HYGOVR) = value.ext
"""Get [`HYGOVR`](@ref) `states`."""
get_states(value::HYGOVR) = value.states
"""Get [`HYGOVR`](@ref) `n_states`."""
get_n_states(value::HYGOVR) = value.n_states
"""Get [`HYGOVR`](@ref) `states_types`."""
get_states_types(value::HYGOVR) = value.states_types
"""Get [`HYGOVR`](@ref) `internal`."""
get_internal(value::HYGOVR) = value.internal

"""Set [`HYGOVR`](@ref) `R`."""
set_R!(value::HYGOVR, val) = value.R = val
"""Set [`HYGOVR`](@ref) `Td`."""
set_Td!(value::HYGOVR, val) = value.Td = val
"""Set [`HYGOVR`](@ref) `Tt`."""
set_Tt!(value::HYGOVR, val) = value.Tt = val
"""Set [`HYGOVR`](@ref) `T1`."""
set_T1!(value::HYGOVR, val) = value.T1 = val
"""Set [`HYGOVR`](@ref) `T2`."""
set_T2!(value::HYGOVR, val) = value.T2 = val
"""Set [`HYGOVR`](@ref) `T3`."""
set_T3!(value::HYGOVR, val) = value.T3 = val
"""Set [`HYGOVR`](@ref) `T4`."""
set_T4!(value::HYGOVR, val) = value.T4 = val
"""Set [`HYGOVR`](@ref) `T5`."""
set_T5!(value::HYGOVR, val) = value.T5 = val
"""Set [`HYGOVR`](@ref) `T6`."""
set_T6!(value::HYGOVR, val) = value.T6 = val
"""Set [`HYGOVR`](@ref) `T7`."""
set_T7!(value::HYGOVR, val) = value.T7 = val
"""Set [`HYGOVR`](@ref) `T8`."""
set_T8!(value::HYGOVR, val) = value.T8 = val
"""Set [`HYGOVR`](@ref) `Ki`."""
set_Ki!(value::HYGOVR, val) = value.Ki = val
"""Set [`HYGOVR`](@ref) `P_lim`."""
set_P_lim!(value::HYGOVR, val) = value.P_lim = val
"""Set [`HYGOVR`](@ref) `Kg`."""
set_Kg!(value::HYGOVR, val) = value.Kg = val
"""Set [`HYGOVR`](@ref) `Tp`."""
set_Tp!(value::HYGOVR, val) = value.Tp = val
"""Set [`HYGOVR`](@ref) `V_lim`."""
set_V_lim!(value::HYGOVR, val) = value.V_lim = val
"""Set [`HYGOVR`](@ref) `G_lim`."""
set_G_lim!(value::HYGOVR, val) = value.G_lim = val
"""Set [`HYGOVR`](@ref) `Tw`."""
set_Tw!(value::HYGOVR, val) = value.Tw = val
"""Set [`HYGOVR`](@ref) `At`."""
set_At!(value::HYGOVR, val) = value.At = val
"""Set [`HYGOVR`](@ref) `q_nl`."""
set_q_nl!(value::HYGOVR, val) = value.q_nl = val
"""Set [`HYGOVR`](@ref) `D_turb`."""
set_D_turb!(value::HYGOVR, val) = value.D_turb = val
"""Set [`HYGOVR`](@ref) `h0`."""
set_h0!(value::HYGOVR, val) = value.h0 = val
"""Set [`HYGOVR`](@ref) `gate_curve`."""
set_gate_curve!(value::HYGOVR, val) = value.gate_curve = val
"""Set [`HYGOVR`](@ref) `T_rate`."""
set_T_rate!(value::HYGOVR, val) = value.T_rate = val
"""Set [`HYGOVR`](@ref) `db`."""
set_db!(value::HYGOVR, val) = value.db = val
"""Set [`HYGOVR`](@ref) `P_ref`."""
set_P_ref!(value::HYGOVR, val) = value.P_ref = val
"""Set [`HYGOVR`](@ref) `ext`."""
set_ext!(value::HYGOVR, val) = value.ext = val
"""Set [`HYGOVR`](@ref) `states_types`."""
set_states_types!(value::HYGOVR, val) = value.states_types = val



function from_openapi(po::PD.HYGOVR, refs::OpenAPIRefs)
    return HYGOVR(;
        R = _wire_required(po.r, "HYGOVR", "R"),
        Td = _wire_required(po.td, "HYGOVR", "Td"),
        Tt = _wire_required(po.tt, "HYGOVR", "Tt"),
        T1 = _wire_required(po.t1, "HYGOVR", "T1"),
        T2 = _wire_required(po.t2, "HYGOVR", "T2"),
        T3 = _wire_required(po.t3, "HYGOVR", "T3"),
        T4 = _wire_required(po.t4, "HYGOVR", "T4"),
        T5 = _wire_required(po.t5, "HYGOVR", "T5"),
        T6 = _wire_required(po.t6, "HYGOVR", "T6"),
        T7 = _wire_required(po.t7, "HYGOVR", "T7"),
        T8 = _wire_required(po.t8, "HYGOVR", "T8"),
        Ki = _wire_required(po.ki, "HYGOVR", "Ki"),
        P_lim = _or_default(po.p_lim, nothing),
        Kg = _wire_required(po.kg, "HYGOVR", "Kg"),
        Tp = _wire_required(po.tp, "HYGOVR", "Tp"),
        V_lim = _or_default(po.v_lim, nothing),
        G_lim = _or_default(po.g_lim, nothing),
        Tw = _wire_required(po.tw, "HYGOVR", "Tw"),
        At = _wire_required(po.at, "HYGOVR", "At"),
        q_nl = _wire_required(po.q_nl, "HYGOVR", "q_nl"),
        D_turb = _wire_required(po.d_turb, "HYGOVR", "D_turb"),
        h0 = _or_default(po.h0, 1.0),
        gate_curve = _wire_to_psy(Vector{IS.XY_COORDS}, po.gate_curve, Vector{IS.XY_COORDS}()),
        T_rate = _or_default(po.t_rate, 0.0),
        db = _or_default(po.db, 0.0),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::HYGOVR, refs::OpenAPIRefs)
    return PD.HYGOVR(;
        id = component_id(refs, value),
        r = get_R(value),
        td = get_Td(value),
        tt = get_Tt(value),
        t1 = get_T1(value),
        t2 = get_T2(value),
        t3 = get_T3(value),
        t4 = get_T4(value),
        t5 = get_T5(value),
        t6 = get_T6(value),
        t7 = get_T7(value),
        t8 = get_T8(value),
        ki = get_Ki(value),
        p_lim = _minmax_po(get_P_lim(value)),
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
