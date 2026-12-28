#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct HYGOV4 <: TurbineGovernorDynamics
        R_perm::Float64
        R_temp::Float64
        Tr::Float64
        Tg::Float64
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

WECC hydro governor and turbine HYGOV4 of PSLF, with a permanent and a temporary droop.

# Arguments
- `R_perm::Float64`: Permanent droop (pu)
- `R_temp::Float64`: Temporary droop (pu)
- `Tr::Float64`: Time constant of the temporary droop, above zero (s), validation range: `(0, nothing)`
- `Tg::Float64`: Gate servo integral time constant, above zero (s), validation range: `(0, nothing)`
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
	x_temp: Temporary droop
- `n_states::Int`: (**Do not modify.**) HYGOV4 has 4 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) HYGOV4 has 4 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct HYGOV4 <: TurbineGovernorDynamics
    "Permanent droop (pu)"
    R_perm::Float64
    "Temporary droop (pu)"
    R_temp::Float64
    "Time constant of the temporary droop, above zero (s)"
    Tr::Float64
    "Gate servo integral time constant, above zero (s)"
    Tg::Float64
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
	x_temp: Temporary droop"
    states::Vector{Symbol}
    "(**Do not modify.**) HYGOV4 has 4 states"
    n_states::Int
    "(**Do not modify.**) HYGOV4 has 4 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function HYGOV4(R_perm, R_temp, Tr, Tg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0=1.0, gate_curve=Vector{IS.XY_COORDS}(), T_rate=0.0, db=0.0, P_ref=1.0, ext=Dict{String, Any}(), )
    HYGOV4(R_perm, R_temp, Tr, Tg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0, gate_curve, T_rate, db, P_ref, ext, [:x_servo, :x_gate, :x_flow, :x_temp], 4, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function HYGOV4(; R_perm, R_temp, Tr, Tg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0=1.0, gate_curve=Vector{IS.XY_COORDS}(), T_rate=0.0, db=0.0, P_ref=1.0, ext=Dict{String, Any}(), states=[:x_servo, :x_gate, :x_flow, :x_temp], n_states=4, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    HYGOV4(R_perm, R_temp, Tr, Tg, Tp, V_lim, G_lim, Tw, At, q_nl, D_turb, h0, gate_curve, T_rate, db, P_ref, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function HYGOV4(::Nothing)
    HYGOV4(;
        R_perm=0,
        R_temp=0,
        Tr=0,
        Tg=0,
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

"""Get [`HYGOV4`](@ref) `R_perm`."""
get_R_perm(value::HYGOV4) = value.R_perm
"""Get [`HYGOV4`](@ref) `R_temp`."""
get_R_temp(value::HYGOV4) = value.R_temp
"""Get [`HYGOV4`](@ref) `Tr`."""
get_Tr(value::HYGOV4) = value.Tr
"""Get [`HYGOV4`](@ref) `Tg`."""
get_Tg(value::HYGOV4) = value.Tg
"""Get [`HYGOV4`](@ref) `Tp`."""
get_Tp(value::HYGOV4) = value.Tp
"""Get [`HYGOV4`](@ref) `V_lim`."""
get_V_lim(value::HYGOV4) = value.V_lim
"""Get [`HYGOV4`](@ref) `G_lim`."""
get_G_lim(value::HYGOV4) = value.G_lim
"""Get [`HYGOV4`](@ref) `Tw`."""
get_Tw(value::HYGOV4) = value.Tw
"""Get [`HYGOV4`](@ref) `At`."""
get_At(value::HYGOV4) = value.At
"""Get [`HYGOV4`](@ref) `q_nl`."""
get_q_nl(value::HYGOV4) = value.q_nl
"""Get [`HYGOV4`](@ref) `D_turb`."""
get_D_turb(value::HYGOV4) = value.D_turb
"""Get [`HYGOV4`](@ref) `h0`."""
get_h0(value::HYGOV4) = value.h0
"""Get [`HYGOV4`](@ref) `gate_curve`."""
get_gate_curve(value::HYGOV4) = value.gate_curve
"""Get [`HYGOV4`](@ref) `T_rate`."""
get_T_rate(value::HYGOV4) = value.T_rate
"""Get [`HYGOV4`](@ref) `db`."""
get_db(value::HYGOV4) = value.db
"""Get [`HYGOV4`](@ref) `P_ref`."""
get_P_ref(value::HYGOV4) = value.P_ref
"""Get [`HYGOV4`](@ref) `ext`."""
get_ext(value::HYGOV4) = value.ext
"""Get [`HYGOV4`](@ref) `states`."""
get_states(value::HYGOV4) = value.states
"""Get [`HYGOV4`](@ref) `n_states`."""
get_n_states(value::HYGOV4) = value.n_states
"""Get [`HYGOV4`](@ref) `states_types`."""
get_states_types(value::HYGOV4) = value.states_types
"""Get [`HYGOV4`](@ref) `internal`."""
get_internal(value::HYGOV4) = value.internal

"""Set [`HYGOV4`](@ref) `R_perm`."""
set_R_perm!(value::HYGOV4, val) = value.R_perm = val
"""Set [`HYGOV4`](@ref) `R_temp`."""
set_R_temp!(value::HYGOV4, val) = value.R_temp = val
"""Set [`HYGOV4`](@ref) `Tr`."""
set_Tr!(value::HYGOV4, val) = value.Tr = val
"""Set [`HYGOV4`](@ref) `Tg`."""
set_Tg!(value::HYGOV4, val) = value.Tg = val
"""Set [`HYGOV4`](@ref) `Tp`."""
set_Tp!(value::HYGOV4, val) = value.Tp = val
"""Set [`HYGOV4`](@ref) `V_lim`."""
set_V_lim!(value::HYGOV4, val) = value.V_lim = val
"""Set [`HYGOV4`](@ref) `G_lim`."""
set_G_lim!(value::HYGOV4, val) = value.G_lim = val
"""Set [`HYGOV4`](@ref) `Tw`."""
set_Tw!(value::HYGOV4, val) = value.Tw = val
"""Set [`HYGOV4`](@ref) `At`."""
set_At!(value::HYGOV4, val) = value.At = val
"""Set [`HYGOV4`](@ref) `q_nl`."""
set_q_nl!(value::HYGOV4, val) = value.q_nl = val
"""Set [`HYGOV4`](@ref) `D_turb`."""
set_D_turb!(value::HYGOV4, val) = value.D_turb = val
"""Set [`HYGOV4`](@ref) `h0`."""
set_h0!(value::HYGOV4, val) = value.h0 = val
"""Set [`HYGOV4`](@ref) `gate_curve`."""
set_gate_curve!(value::HYGOV4, val) = value.gate_curve = val
"""Set [`HYGOV4`](@ref) `T_rate`."""
set_T_rate!(value::HYGOV4, val) = value.T_rate = val
"""Set [`HYGOV4`](@ref) `db`."""
set_db!(value::HYGOV4, val) = value.db = val
"""Set [`HYGOV4`](@ref) `P_ref`."""
set_P_ref!(value::HYGOV4, val) = value.P_ref = val
"""Set [`HYGOV4`](@ref) `ext`."""
set_ext!(value::HYGOV4, val) = value.ext = val
"""Set [`HYGOV4`](@ref) `states_types`."""
set_states_types!(value::HYGOV4, val) = value.states_types = val



function from_openapi(po::PD.HYGOV4, refs::OpenAPIRefs)
    return HYGOV4(;
        R_perm = _wire_required(po.r_perm, "HYGOV4", "R_perm"),
        R_temp = _wire_required(po.r_temp, "HYGOV4", "R_temp"),
        Tr = _wire_required(po.tr, "HYGOV4", "Tr"),
        Tg = _wire_required(po.tg, "HYGOV4", "Tg"),
        Tp = _wire_required(po.tp, "HYGOV4", "Tp"),
        V_lim = _or_default(po.v_lim, nothing),
        G_lim = _or_default(po.g_lim, nothing),
        Tw = _wire_required(po.tw, "HYGOV4", "Tw"),
        At = _wire_required(po.at, "HYGOV4", "At"),
        q_nl = _wire_required(po.q_nl, "HYGOV4", "q_nl"),
        D_turb = _wire_required(po.d_turb, "HYGOV4", "D_turb"),
        h0 = _or_default(po.h0, 1.0),
        gate_curve = _wire_to_psy(Vector{IS.XY_COORDS}, po.gate_curve, Vector{IS.XY_COORDS}()),
        T_rate = _or_default(po.t_rate, 0.0),
        db = _or_default(po.db, 0.0),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::HYGOV4, refs::OpenAPIRefs)
    return PD.HYGOV4(;
        id = component_id(refs, value),
        r_perm = get_R_perm(value),
        r_temp = get_R_temp(value),
        tr = get_Tr(value),
        tg = get_Tg(value),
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
