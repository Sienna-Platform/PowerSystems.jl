#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct ActiveRenewableControllerAD <: ActivePowerControl
        P_Flag::Bool
        dP_lim::MinMax
        P_lim_inner::MinMax
        T_pord::Float64
        Plant_Flag::Bool
        bus_control::Int
        from_branch_control::Int
        to_branch_control::Int
        branch_id_control::String
        Freq_Flag::Bool
        K_pg::Float64
        K_ig::Float64
        T_p::Float64
        fdbd_pnts::Tuple{Float64, Float64}
        fe_lim::MinMax
        P_lim::MinMax
        T_g::Float64
        D_dn::Float64
        D_up::Float64
        T_freq::Float64
        P_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Active power part of the WECC generic electrical control REEC_D, with the plant control REPC_A. WECC memo RES Modeling Updates, Rev27b, February 2023, Figure 3. <https://www.wecc.org/sites/default/files/documents/meeting/2024/Memo_RES_Modeling_Updates_021623_Rev27b.pdf>

# Arguments
- `P_Flag::Bool`: `true`: multiply the active power by the turbine speed
- `dP_lim::MinMax`: Rate limits of the active power reference. `(-99, 99)` or wider means no limit (pu/s)
- `P_lim_inner::MinMax`: Limits of the power order. A battery has a negative minimum (pu)
- `T_pord::Float64`: Time constant of the power order (s), validation range: `(0, nothing)`
- `Plant_Flag::Bool`: (default: `true`) `true`: use the plant control REPC_A. `false`: the reference goes straight to the electrical control. Both outer controls need the same value
- `bus_control::Int`: (default: `0`) Bus that the plant control measures. `0` is the bus of the device, validation range: `(0, nothing)`
- `from_branch_control::Int`: (default: `0`) From bus of the branch that the plant control measures. `0` is the output of the device, validation range: `(0, nothing)`
- `to_branch_control::Int`: (default: `0`) To bus of the branch that the plant control measures. `0` is the output of the device, validation range: `(0, nothing)`
- `branch_id_control::String`: (default: `"0"`) Circuit of the branch that the plant control measures
- `Freq_Flag::Bool`: (default: `false`) `true`: the plant control sets the active power. `false`: `P_ref` goes straight to the electrical control
- `K_pg::Float64`: (default: `0.0`) Proportional gain of the active power control of the plant (pu), validation range: `(0, nothing)`
- `K_ig::Float64`: (default: `0.0`) Integral gain of the active power control of the plant (pu/s), validation range: `(0, nothing)`
- `T_p::Float64`: (default: `0.02`) Time constant of the active power that the plant control measures (s)
- `fdbd_pnts::Tuple{Float64, Float64}`: (default: `(0.0, 0.0)`) Dead band `(fdbd1, fdbd2)` of the frequency error (pu)
- `fe_lim::MinMax`: (default: `(min=-99.0, max=99.0)`) Limits of the active power error (pu)
- `P_lim::MinMax`: (default: `(min=-99.0, max=99.0)`) Limits of the active power output of the plant control (pu)
- `T_g::Float64`: (default: `0.1`) Time constant of the active power output of the plant control (s)
- `D_dn::Float64`: (default: `0.0`) Droop above the nominal frequency (pu), validation range: `(0, nothing)`
- `D_up::Float64`: (default: `0.0`) Droop below the nominal frequency (pu), validation range: `(0, nothing)`
- `T_freq::Float64`: (default: `0.02`) Time constant of the measurement of the bus frequency (s), validation range: `(0, nothing)`
- `P_ref::Float64`: (default: `1.0`) Reference of the active power, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the ActiveRenewableControllerAD depend on `dP_lim`, `Plant_Flag` and `Freq_Flag`
- `n_states::Int`: (**Do not modify.**) The number of states of the ActiveRenewableControllerAD depends on `dP_lim`, `Plant_Flag` and `Freq_Flag`
"""
mutable struct ActiveRenewableControllerAD <: ActivePowerControl
    "`true`: multiply the active power by the turbine speed"
    P_Flag::Bool
    "Rate limits of the active power reference. `(-99, 99)` or wider means no limit (pu/s)"
    dP_lim::MinMax
    "Limits of the power order. A battery has a negative minimum (pu)"
    P_lim_inner::MinMax
    "Time constant of the power order (s)"
    T_pord::Float64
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
    "`true`: the plant control sets the active power. `false`: `P_ref` goes straight to the electrical control"
    Freq_Flag::Bool
    "Proportional gain of the active power control of the plant (pu)"
    K_pg::Float64
    "Integral gain of the active power control of the plant (pu/s)"
    K_ig::Float64
    "Time constant of the active power that the plant control measures (s)"
    T_p::Float64
    "Dead band `(fdbd1, fdbd2)` of the frequency error (pu)"
    fdbd_pnts::Tuple{Float64, Float64}
    "Limits of the active power error (pu)"
    fe_lim::MinMax
    "Limits of the active power output of the plant control (pu)"
    P_lim::MinMax
    "Time constant of the active power output of the plant control (s)"
    T_g::Float64
    "Droop above the nominal frequency (pu)"
    D_dn::Float64
    "Droop below the nominal frequency (pu)"
    D_up::Float64
    "Time constant of the measurement of the bus frequency (s)"
    T_freq::Float64
    "Reference of the active power, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    P_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the ActiveRenewableControllerAD depend on `dP_lim`, `Plant_Flag` and `Freq_Flag`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the ActiveRenewableControllerAD depends on `dP_lim`, `Plant_Flag` and `Freq_Flag`"
    n_states::Int
end

function ActiveRenewableControllerAD(P_Flag, dP_lim, P_lim_inner, T_pord, Plant_Flag=true, bus_control=0, from_branch_control=0, to_branch_control=0, branch_id_control="0", Freq_Flag=false, K_pg=0.0, K_ig=0.0, T_p=0.02, fdbd_pnts=(0.0, 0.0), fe_lim=(min=-99.0, max=99.0), P_lim=(min=-99.0, max=99.0), T_g=0.1, D_dn=0.0, D_up=0.0, T_freq=0.02, P_ref=1.0, ext=Dict{String, Any}(), )
    ActiveRenewableControllerAD(P_Flag, dP_lim, P_lim_inner, T_pord, Plant_Flag, bus_control, from_branch_control, to_branch_control, branch_id_control, Freq_Flag, K_pg, K_ig, T_p, fdbd_pnts, fe_lim, P_lim, T_g, D_dn, D_up, T_freq, P_ref, ext, PowerSystems.get_activeRETypeAD_states(dP_lim, Plant_Flag, Freq_Flag)[1], PowerSystems.get_activeRETypeAD_states(dP_lim, Plant_Flag, Freq_Flag)[2], )
end

function ActiveRenewableControllerAD(; P_Flag, dP_lim, P_lim_inner, T_pord, Plant_Flag=true, bus_control=0, from_branch_control=0, to_branch_control=0, branch_id_control="0", Freq_Flag=false, K_pg=0.0, K_ig=0.0, T_p=0.02, fdbd_pnts=(0.0, 0.0), fe_lim=(min=-99.0, max=99.0), P_lim=(min=-99.0, max=99.0), T_g=0.1, D_dn=0.0, D_up=0.0, T_freq=0.02, P_ref=1.0, ext=Dict{String, Any}(), states=PowerSystems.get_activeRETypeAD_states(dP_lim, Plant_Flag, Freq_Flag)[1], n_states=PowerSystems.get_activeRETypeAD_states(dP_lim, Plant_Flag, Freq_Flag)[2], )
    ActiveRenewableControllerAD(P_Flag, dP_lim, P_lim_inner, T_pord, Plant_Flag, bus_control, from_branch_control, to_branch_control, branch_id_control, Freq_Flag, K_pg, K_ig, T_p, fdbd_pnts, fe_lim, P_lim, T_g, D_dn, D_up, T_freq, P_ref, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function ActiveRenewableControllerAD(::Nothing)
    ActiveRenewableControllerAD(;
        P_Flag=false,
        dP_lim=(min=0.0, max=0.0),
        P_lim_inner=(min=0.0, max=0.0),
        T_pord=0,
        Plant_Flag=false,
        bus_control=0,
        from_branch_control=0,
        to_branch_control=0,
        branch_id_control="0",
        Freq_Flag=false,
        K_pg=0,
        K_ig=0,
        T_p=0,
        fdbd_pnts=(0.0, 0.0),
        fe_lim=(min=0.0, max=0.0),
        P_lim=(min=0.0, max=0.0),
        T_g=0,
        D_dn=0,
        D_up=0,
        T_freq=0,
        P_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`ActiveRenewableControllerAD`](@ref) `P_Flag`."""
get_P_Flag(value::ActiveRenewableControllerAD) = value.P_Flag
"""Get [`ActiveRenewableControllerAD`](@ref) `dP_lim`."""
get_dP_lim(value::ActiveRenewableControllerAD) = value.dP_lim
"""Get [`ActiveRenewableControllerAD`](@ref) `P_lim_inner`."""
get_P_lim_inner(value::ActiveRenewableControllerAD) = value.P_lim_inner
"""Get [`ActiveRenewableControllerAD`](@ref) `T_pord`."""
get_T_pord(value::ActiveRenewableControllerAD) = value.T_pord
"""Get [`ActiveRenewableControllerAD`](@ref) `Plant_Flag`."""
get_Plant_Flag(value::ActiveRenewableControllerAD) = value.Plant_Flag
"""Get [`ActiveRenewableControllerAD`](@ref) `bus_control`."""
get_bus_control(value::ActiveRenewableControllerAD) = value.bus_control
"""Get [`ActiveRenewableControllerAD`](@ref) `from_branch_control`."""
get_from_branch_control(value::ActiveRenewableControllerAD) = value.from_branch_control
"""Get [`ActiveRenewableControllerAD`](@ref) `to_branch_control`."""
get_to_branch_control(value::ActiveRenewableControllerAD) = value.to_branch_control
"""Get [`ActiveRenewableControllerAD`](@ref) `branch_id_control`."""
get_branch_id_control(value::ActiveRenewableControllerAD) = value.branch_id_control
"""Get [`ActiveRenewableControllerAD`](@ref) `Freq_Flag`."""
get_Freq_Flag(value::ActiveRenewableControllerAD) = value.Freq_Flag
"""Get [`ActiveRenewableControllerAD`](@ref) `K_pg`."""
get_K_pg(value::ActiveRenewableControllerAD) = value.K_pg
"""Get [`ActiveRenewableControllerAD`](@ref) `K_ig`."""
get_K_ig(value::ActiveRenewableControllerAD) = value.K_ig
"""Get [`ActiveRenewableControllerAD`](@ref) `T_p`."""
get_T_p(value::ActiveRenewableControllerAD) = value.T_p
"""Get [`ActiveRenewableControllerAD`](@ref) `fdbd_pnts`."""
get_fdbd_pnts(value::ActiveRenewableControllerAD) = value.fdbd_pnts
"""Get [`ActiveRenewableControllerAD`](@ref) `fe_lim`."""
get_fe_lim(value::ActiveRenewableControllerAD) = value.fe_lim
"""Get [`ActiveRenewableControllerAD`](@ref) `P_lim`."""
get_P_lim(value::ActiveRenewableControllerAD) = value.P_lim
"""Get [`ActiveRenewableControllerAD`](@ref) `T_g`."""
get_T_g(value::ActiveRenewableControllerAD) = value.T_g
"""Get [`ActiveRenewableControllerAD`](@ref) `D_dn`."""
get_D_dn(value::ActiveRenewableControllerAD) = value.D_dn
"""Get [`ActiveRenewableControllerAD`](@ref) `D_up`."""
get_D_up(value::ActiveRenewableControllerAD) = value.D_up
"""Get [`ActiveRenewableControllerAD`](@ref) `T_freq`."""
get_T_freq(value::ActiveRenewableControllerAD) = value.T_freq
"""Get [`ActiveRenewableControllerAD`](@ref) `P_ref`."""
get_P_ref(value::ActiveRenewableControllerAD) = value.P_ref
"""Get [`ActiveRenewableControllerAD`](@ref) `ext`."""
get_ext(value::ActiveRenewableControllerAD) = value.ext
"""Get [`ActiveRenewableControllerAD`](@ref) `states`."""
get_states(value::ActiveRenewableControllerAD) = value.states
"""Get [`ActiveRenewableControllerAD`](@ref) `n_states`."""
get_n_states(value::ActiveRenewableControllerAD) = value.n_states

"""Set [`ActiveRenewableControllerAD`](@ref) `P_Flag`."""
set_P_Flag!(value::ActiveRenewableControllerAD, val) = value.P_Flag = val
"""Set [`ActiveRenewableControllerAD`](@ref) `P_lim_inner`."""
set_P_lim_inner!(value::ActiveRenewableControllerAD, val) = value.P_lim_inner = val
"""Set [`ActiveRenewableControllerAD`](@ref) `T_pord`."""
set_T_pord!(value::ActiveRenewableControllerAD, val) = value.T_pord = val
"""Set [`ActiveRenewableControllerAD`](@ref) `bus_control`."""
set_bus_control!(value::ActiveRenewableControllerAD, val) = value.bus_control = val
"""Set [`ActiveRenewableControllerAD`](@ref) `from_branch_control`."""
set_from_branch_control!(value::ActiveRenewableControllerAD, val) = value.from_branch_control = val
"""Set [`ActiveRenewableControllerAD`](@ref) `to_branch_control`."""
set_to_branch_control!(value::ActiveRenewableControllerAD, val) = value.to_branch_control = val
"""Set [`ActiveRenewableControllerAD`](@ref) `branch_id_control`."""
set_branch_id_control!(value::ActiveRenewableControllerAD, val) = value.branch_id_control = val
"""Set [`ActiveRenewableControllerAD`](@ref) `K_pg`."""
set_K_pg!(value::ActiveRenewableControllerAD, val) = value.K_pg = val
"""Set [`ActiveRenewableControllerAD`](@ref) `K_ig`."""
set_K_ig!(value::ActiveRenewableControllerAD, val) = value.K_ig = val
"""Set [`ActiveRenewableControllerAD`](@ref) `T_p`."""
set_T_p!(value::ActiveRenewableControllerAD, val) = value.T_p = val
"""Set [`ActiveRenewableControllerAD`](@ref) `fdbd_pnts`."""
set_fdbd_pnts!(value::ActiveRenewableControllerAD, val) = value.fdbd_pnts = val
"""Set [`ActiveRenewableControllerAD`](@ref) `fe_lim`."""
set_fe_lim!(value::ActiveRenewableControllerAD, val) = value.fe_lim = val
"""Set [`ActiveRenewableControllerAD`](@ref) `P_lim`."""
set_P_lim!(value::ActiveRenewableControllerAD, val) = value.P_lim = val
"""Set [`ActiveRenewableControllerAD`](@ref) `T_g`."""
set_T_g!(value::ActiveRenewableControllerAD, val) = value.T_g = val
"""Set [`ActiveRenewableControllerAD`](@ref) `D_dn`."""
set_D_dn!(value::ActiveRenewableControllerAD, val) = value.D_dn = val
"""Set [`ActiveRenewableControllerAD`](@ref) `D_up`."""
set_D_up!(value::ActiveRenewableControllerAD, val) = value.D_up = val
"""Set [`ActiveRenewableControllerAD`](@ref) `T_freq`."""
set_T_freq!(value::ActiveRenewableControllerAD, val) = value.T_freq = val
"""Set [`ActiveRenewableControllerAD`](@ref) `P_ref`."""
set_P_ref!(value::ActiveRenewableControllerAD, val) = value.P_ref = val
"""Set [`ActiveRenewableControllerAD`](@ref) `ext`."""
set_ext!(value::ActiveRenewableControllerAD, val) = value.ext = val



function from_openapi(po::PD.ActiveRenewableControllerAD, refs::OpenAPIRefs)
    return ActiveRenewableControllerAD(;
        P_Flag = _wire_required(po.p_flag, "ActiveRenewableControllerAD", "P_Flag"),
        dP_lim = _or_default(po.dp_lim, nothing),
        P_lim_inner = _or_default(po.p_lim_inner, nothing),
        T_pord = _wire_required(po.t_pord, "ActiveRenewableControllerAD", "T_pord"),
        Plant_Flag = _or_default(po.plant_flag, true),
        bus_control = _or_default(po.bus_control, 0),
        from_branch_control = _or_default(po.from_branch_control, 0),
        to_branch_control = _or_default(po.to_branch_control, 0),
        branch_id_control = _or_default(po.branch_id_control, "0"),
        Freq_Flag = _or_default(po.freq_flag, false),
        K_pg = _or_default(po.k_pg, 0.0),
        K_ig = _or_default(po.k_ig, 0.0),
        T_p = _or_default(po.t_p, 0.02),
        fdbd_pnts = _wire_to_psy(Tuple{Float64, Float64}, po.fdbd_pnts, (0.0, 0.0)),
        fe_lim = _or_default(po.fe_lim, (min=-99.0, max=99.0)),
        P_lim = _or_default(po.p_lim, (min=-99.0, max=99.0)),
        T_g = _or_default(po.t_g, 0.1),
        D_dn = _or_default(po.d_dn, 0.0),
        D_up = _or_default(po.d_up, 0.0),
        T_freq = _or_default(po.t_freq, 0.02),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::ActiveRenewableControllerAD, refs::OpenAPIRefs)
    return PD.ActiveRenewableControllerAD(;
        id = component_id(refs, value),
        p_flag = get_P_Flag(value),
        dp_lim = _minmax_po(get_dP_lim(value)),
        p_lim_inner = _minmax_po(get_P_lim_inner(value)),
        t_pord = get_T_pord(value),
        plant_flag = get_Plant_Flag(value),
        bus_control = get_bus_control(value),
        from_branch_control = get_from_branch_control(value),
        to_branch_control = get_to_branch_control(value),
        branch_id_control = get_branch_id_control(value),
        freq_flag = get_Freq_Flag(value),
        k_pg = get_K_pg(value),
        k_ig = get_K_ig(value),
        t_p = get_T_p(value),
        fdbd_pnts = _psy_to_wire(PC.FdbdPnts, get_fdbd_pnts(value)),
        fe_lim = _minmax_po(get_fe_lim(value)),
        p_lim = _minmax_po(get_P_lim(value)),
        t_g = get_T_g(value),
        d_dn = get_D_dn(value),
        d_up = get_D_up(value),
        t_freq = get_T_freq(value),
        p_ref = get_P_ref(value),
    )
end
