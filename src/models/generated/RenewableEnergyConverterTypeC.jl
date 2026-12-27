#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct RenewableEnergyConverterTypeC <: Converter
        T_fltr::Float64
        Rrpwr::Float64
        Rate_Flag::Bool
        Iqr_lims::MinMax
        K_ip::Float64
        K_ii::Float64
        I_max::Float64
        PQ_Flag::Bool
        T_e::Float64
        K_ppll::Float64
        K_ipll::Float64
        w_lim::MinMax
        V_frz::Float64
        Q_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Generic converter of a grid-following inverter in a weak grid (REGC_C): a voltage source behind an impedance, with a phase-locked loop and inner current loops. WECC memo RES Modeling Updates, Rev27b, February 2023, Figure 2. <https://www.wecc.org/sites/default/files/documents/meeting/2024/Memo_RES_Modeling_Updates_021623_Rev27b.pdf>

# Arguments
- `T_fltr::Float64`: Time constant of the voltage measurement (s), validation range: `(0, nothing)`
- `Rrpwr::Float64`: Rate limit of the recovery of the active current or power. 99 or more means no limit (pu/s), validation range: `(0, nothing)`
- `Rate_Flag::Bool`: `true`: `Rrpwr` limits the active power. `false`: it limits the active current
- `Iqr_lims::MinMax`: Rate limits `(Iqr_min, Iqr_max)` of the reactive current. The upper one acts if the reactive power at the start is above zero, the lower one if it is below zero, and none at zero. `(-99, 99)` or wider means no limit (pu/s)
- `K_ip::Float64`: Proportional gain of the current loops (pu), validation range: `(0, nothing)`
- `K_ii::Float64`: Integral gain of the current loops (pu/s), validation range: `(0, nothing)`
- `I_max::Float64`: Current limit (pu), validation range: `(0, nothing)`
- `PQ_Flag::Bool`: Priority in the current limit at the network. `true`: active current, `false`: reactive current
- `T_e::Float64`: Time constant of the converter (s), validation range: `(0, nothing)`
- `K_ppll::Float64`: Proportional gain of the phase-locked loop (rad/s/pu), validation range: `(0, nothing)`
- `K_ipll::Float64`: Integral gain of the phase-locked loop (rad/s^2/pu), validation range: `(0, nothing)`
- `w_lim::MinMax`: Limits `(w_min, w_max)` of the speed deviation of the phase-locked loop (rad/s)
- `V_frz::Float64`: Voltage below which the integrator of the phase-locked loop stops (pu), validation range: `(0, nothing)`
- `Q_ref::Float64`: (default: `1.0`) Reactive power at the start, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the RenewableEnergyConverterTypeC depend on `Rrpwr` and `Iqr_lims`
- `n_states::Int`: (**Do not modify.**) The number of states of the RenewableEnergyConverterTypeC depends on `Rrpwr` and `Iqr_lims`
"""
mutable struct RenewableEnergyConverterTypeC <: Converter
    "Time constant of the voltage measurement (s)"
    T_fltr::Float64
    "Rate limit of the recovery of the active current or power. 99 or more means no limit (pu/s)"
    Rrpwr::Float64
    "`true`: `Rrpwr` limits the active power. `false`: it limits the active current"
    Rate_Flag::Bool
    "Rate limits `(Iqr_min, Iqr_max)` of the reactive current. The upper one acts if the reactive power at the start is above zero, the lower one if it is below zero, and none at zero. `(-99, 99)` or wider means no limit (pu/s)"
    Iqr_lims::MinMax
    "Proportional gain of the current loops (pu)"
    K_ip::Float64
    "Integral gain of the current loops (pu/s)"
    K_ii::Float64
    "Current limit (pu)"
    I_max::Float64
    "Priority in the current limit at the network. `true`: active current, `false`: reactive current"
    PQ_Flag::Bool
    "Time constant of the converter (s)"
    T_e::Float64
    "Proportional gain of the phase-locked loop (rad/s/pu)"
    K_ppll::Float64
    "Integral gain of the phase-locked loop (rad/s^2/pu)"
    K_ipll::Float64
    "Limits `(w_min, w_max)` of the speed deviation of the phase-locked loop (rad/s)"
    w_lim::MinMax
    "Voltage below which the integrator of the phase-locked loop stops (pu)"
    V_frz::Float64
    "Reactive power at the start, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    Q_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the RenewableEnergyConverterTypeC depend on `Rrpwr` and `Iqr_lims`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the RenewableEnergyConverterTypeC depends on `Rrpwr` and `Iqr_lims`"
    n_states::Int
end

function RenewableEnergyConverterTypeC(T_fltr, Rrpwr, Rate_Flag, Iqr_lims, K_ip, K_ii, I_max, PQ_Flag, T_e, K_ppll, K_ipll, w_lim, V_frz, Q_ref=1.0, ext=Dict{String, Any}(), )
    RenewableEnergyConverterTypeC(T_fltr, Rrpwr, Rate_Flag, Iqr_lims, K_ip, K_ii, I_max, PQ_Flag, T_e, K_ppll, K_ipll, w_lim, V_frz, Q_ref, ext, PowerSystems.get_RenewableEnergyConverterTypeC_states(Rrpwr, Iqr_lims)[1], PowerSystems.get_RenewableEnergyConverterTypeC_states(Rrpwr, Iqr_lims)[2], )
end

function RenewableEnergyConverterTypeC(; T_fltr, Rrpwr, Rate_Flag, Iqr_lims, K_ip, K_ii, I_max, PQ_Flag, T_e, K_ppll, K_ipll, w_lim, V_frz, Q_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_RenewableEnergyConverterTypeC_states(Rrpwr, Iqr_lims)[1], n_states=PowerSystems.get_RenewableEnergyConverterTypeC_states(Rrpwr, Iqr_lims)[2], )
    RenewableEnergyConverterTypeC(T_fltr, Rrpwr, Rate_Flag, Iqr_lims, K_ip, K_ii, I_max, PQ_Flag, T_e, K_ppll, K_ipll, w_lim, V_frz, Q_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function RenewableEnergyConverterTypeC(::Nothing)
    RenewableEnergyConverterTypeC(;
        T_fltr=0,
        Rrpwr=0,
        Rate_Flag=false,
        Iqr_lims=(min=0.0, max=0.0),
        K_ip=0,
        K_ii=0,
        I_max=0,
        PQ_Flag=false,
        T_e=0,
        K_ppll=0,
        K_ipll=0,
        w_lim=(min=0.0, max=0.0),
        V_frz=0,
        Q_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`RenewableEnergyConverterTypeC`](@ref) `T_fltr`."""
get_T_fltr(value::RenewableEnergyConverterTypeC) = value.T_fltr
"""Get [`RenewableEnergyConverterTypeC`](@ref) `Rrpwr`."""
get_Rrpwr(value::RenewableEnergyConverterTypeC) = value.Rrpwr
"""Get [`RenewableEnergyConverterTypeC`](@ref) `Rate_Flag`."""
get_Rate_Flag(value::RenewableEnergyConverterTypeC) = value.Rate_Flag
"""Get [`RenewableEnergyConverterTypeC`](@ref) `Iqr_lims`."""
get_Iqr_lims(value::RenewableEnergyConverterTypeC) = value.Iqr_lims
"""Get [`RenewableEnergyConverterTypeC`](@ref) `K_ip`."""
get_K_ip(value::RenewableEnergyConverterTypeC) = value.K_ip
"""Get [`RenewableEnergyConverterTypeC`](@ref) `K_ii`."""
get_K_ii(value::RenewableEnergyConverterTypeC) = value.K_ii
"""Get [`RenewableEnergyConverterTypeC`](@ref) `I_max`."""
get_I_max(value::RenewableEnergyConverterTypeC) = value.I_max
"""Get [`RenewableEnergyConverterTypeC`](@ref) `PQ_Flag`."""
get_PQ_Flag(value::RenewableEnergyConverterTypeC) = value.PQ_Flag
"""Get [`RenewableEnergyConverterTypeC`](@ref) `T_e`."""
get_T_e(value::RenewableEnergyConverterTypeC) = value.T_e
"""Get [`RenewableEnergyConverterTypeC`](@ref) `K_ppll`."""
get_K_ppll(value::RenewableEnergyConverterTypeC) = value.K_ppll
"""Get [`RenewableEnergyConverterTypeC`](@ref) `K_ipll`."""
get_K_ipll(value::RenewableEnergyConverterTypeC) = value.K_ipll
"""Get [`RenewableEnergyConverterTypeC`](@ref) `w_lim`."""
get_w_lim(value::RenewableEnergyConverterTypeC) = value.w_lim
"""Get [`RenewableEnergyConverterTypeC`](@ref) `V_frz`."""
get_V_frz(value::RenewableEnergyConverterTypeC) = value.V_frz
"""Get [`RenewableEnergyConverterTypeC`](@ref) `Q_ref`."""
get_Q_ref(value::RenewableEnergyConverterTypeC) = value.Q_ref
"""Get [`RenewableEnergyConverterTypeC`](@ref) `ext`."""
get_ext(value::RenewableEnergyConverterTypeC) = value.ext
"""Get [`RenewableEnergyConverterTypeC`](@ref) `states`."""
get_states(value::RenewableEnergyConverterTypeC) = value.states
"""Get [`RenewableEnergyConverterTypeC`](@ref) `n_states`."""
get_n_states(value::RenewableEnergyConverterTypeC) = value.n_states

"""Set [`RenewableEnergyConverterTypeC`](@ref) `T_fltr`."""
set_T_fltr!(value::RenewableEnergyConverterTypeC, val) = value.T_fltr = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `Rate_Flag`."""
set_Rate_Flag!(value::RenewableEnergyConverterTypeC, val) = value.Rate_Flag = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `K_ip`."""
set_K_ip!(value::RenewableEnergyConverterTypeC, val) = value.K_ip = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `K_ii`."""
set_K_ii!(value::RenewableEnergyConverterTypeC, val) = value.K_ii = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `I_max`."""
set_I_max!(value::RenewableEnergyConverterTypeC, val) = value.I_max = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `PQ_Flag`."""
set_PQ_Flag!(value::RenewableEnergyConverterTypeC, val) = value.PQ_Flag = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `T_e`."""
set_T_e!(value::RenewableEnergyConverterTypeC, val) = value.T_e = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `K_ppll`."""
set_K_ppll!(value::RenewableEnergyConverterTypeC, val) = value.K_ppll = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `K_ipll`."""
set_K_ipll!(value::RenewableEnergyConverterTypeC, val) = value.K_ipll = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `w_lim`."""
set_w_lim!(value::RenewableEnergyConverterTypeC, val) = value.w_lim = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `V_frz`."""
set_V_frz!(value::RenewableEnergyConverterTypeC, val) = value.V_frz = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `Q_ref`."""
set_Q_ref!(value::RenewableEnergyConverterTypeC, val) = value.Q_ref = val
"""Set [`RenewableEnergyConverterTypeC`](@ref) `ext`."""
set_ext!(value::RenewableEnergyConverterTypeC, val) = value.ext = val



function from_openapi(po::PD.RenewableEnergyConverterTypeC, refs::OpenAPIRefs)
    return RenewableEnergyConverterTypeC(;
        T_fltr = _wire_required(po.t_fltr, "RenewableEnergyConverterTypeC", "T_fltr"),
        Rrpwr = _wire_required(po.rrpwr, "RenewableEnergyConverterTypeC", "Rrpwr"),
        Rate_Flag = _wire_required(po.rate_flag, "RenewableEnergyConverterTypeC", "Rate_Flag"),
        Iqr_lims = _or_default(po.iqr_lims, nothing),
        K_ip = _wire_required(po.k_ip, "RenewableEnergyConverterTypeC", "K_ip"),
        K_ii = _wire_required(po.k_ii, "RenewableEnergyConverterTypeC", "K_ii"),
        I_max = _wire_required(po.i_max, "RenewableEnergyConverterTypeC", "I_max"),
        PQ_Flag = _wire_required(po.pq_flag, "RenewableEnergyConverterTypeC", "PQ_Flag"),
        T_e = _wire_required(po.t_e, "RenewableEnergyConverterTypeC", "T_e"),
        K_ppll = _wire_required(po.k_ppll, "RenewableEnergyConverterTypeC", "K_ppll"),
        K_ipll = _wire_required(po.k_ipll, "RenewableEnergyConverterTypeC", "K_ipll"),
        w_lim = _or_default(po.w_lim, nothing),
        V_frz = _wire_required(po.v_frz, "RenewableEnergyConverterTypeC", "V_frz"),
        Q_ref = _or_default(po.q_ref, 1.0),
    )
end

function to_openapi(value::RenewableEnergyConverterTypeC, refs::OpenAPIRefs)
    return PD.RenewableEnergyConverterTypeC(;
        id = component_id(refs, value),
        t_fltr = get_T_fltr(value),
        rrpwr = get_Rrpwr(value),
        rate_flag = get_Rate_Flag(value),
        iqr_lims = _minmax_po(get_Iqr_lims(value)),
        k_ip = get_K_ip(value),
        k_ii = get_K_ii(value),
        i_max = get_I_max(value),
        pq_flag = get_PQ_Flag(value),
        t_e = get_T_e(value),
        k_ppll = get_K_ppll(value),
        k_ipll = get_K_ipll(value),
        w_lim = _minmax_po(get_w_lim(value)),
        v_frz = get_V_frz(value),
        q_ref = get_Q_ref(value),
    )
end
