#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct GGOV3 <: TurbineGovernorDynamics
        Rselect::Int
        fuel_flag::Int
        R::Float64
        Tpelec::Float64
        speed_error_signal::MinMax
        Kp_gov::Float64
        Ki_gov::Float64
        Kd_gov::Float64
        Td_gov::Float64
        valve_position_limits::MinMax
        T_act::Float64
        K_turb::Float64
        Wf_nl::Float64
        Tb::Float64
        Tc::Float64
        T_eng::Float64
        Tf_load::Float64
        Kp_load::Float64
        Ki_load::Float64
        Ld_ref::Float64
        Dm::Float64
        R_open::Float64
        R_close::Float64
        Ki_mw::Float64
        A_set::Float64
        Ka::Float64
        Ta::Float64
        T_rate::Float64
        db::Float64
        Tsa::Float64
        Tsb::Float64
        R_lim::UpDown
        speed_lim::MinMax
        speed_band::MinMax
        band_gain::Float64
        Tcd::Float64
        Tbd::Float64
        P_mw_set::Float64
        P_ref::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        states_types::Vector{StateTypes.Value}
        internal::InfrastructureSystemsInternal
    end

GE general governor and turbine model GGOV3 of PSLF. It is the [`GeneralGovModel`](@ref) (GGOV1) with a filter of the speed deviation and a lead-lag of the fuel system.

# Arguments
- `Rselect::Int`: Feedback signal for governor droop, validation range: `(-2, 1)`
- `fuel_flag::Int`: Flag Switch for fuel source characteristic, validation range: `(0, 1)`
- `R::Float64`: Speed droop parameter, validation range: `(0.0001, nothing)`
- `Tpelec::Float64`: Electrical power transducer time constant, seconds, validation range: `(0.0001, nothing)`
- `speed_error_signal::MinMax`: Speed error signal limits
- `Kp_gov::Float64`: Governor proportional gain, validation range: `(0, nothing)`
- `Ki_gov::Float64`: Governor integral gain, validation range: `(0, nothing)`
- `Kd_gov::Float64`: Governor derivative gain, validation range: `(0, nothing)`
- `Td_gov::Float64`: Governor derivative time constant, validation range: `(0, nothing)`
- `valve_position_limits::MinMax`: Valve position limits
- `T_act::Float64`: Actuator time constant, validation range: `(0, nothing)`
- `K_turb::Float64`: Turbine gain, validation range: `(0, nothing)`
- `Wf_nl::Float64`: No load fuel flow, pu, validation range: `(0, nothing)`
- `Tb::Float64`: Turbine lag time constant, sec, validation range: `(0, nothing)`
- `Tc::Float64`: Turbine lead time constant, sec, validation range: `(0, nothing)`
- `T_eng::Float64`: Transport lag time constant for diesel engine, sec, validation range: `(0, nothing)`
- `Tf_load::Float64`: Load limiter time constant, validation range: `(0, nothing)`
- `Kp_load::Float64`: Load limiter proportional gain for PI controller, validation range: `(0, nothing)`
- `Ki_load::Float64`: Load integral gain for PI controller, validation range: `(0, nothing)`
- `Ld_ref::Float64`: Load limiter integral gain for PI controller, validation range: `(0, nothing)`
- `Dm::Float64`: Mechanical damping coefficient, pu
- `R_open::Float64`: Maximum valve opening rate, pu/sec, validation range: `(0, nothing)`
- `R_close::Float64`: Maximum valve closing rate, pu/sec, validation range: `(nothing, 0)`
- `Ki_mw::Float64`: Power controller (reset) gain, validation range: `(0, nothing)`
- `A_set::Float64`: Acceleration limiter setpoint, pu/sec, validation range: `(0, nothing)`
- `Ka::Float64`: Acceleration limiter gain, validation range: `(0, nothing)`
- `Ta::Float64`: Acceleration limiter time constant , validation range: `(0.0001, nothing)`
- `T_rate::Float64`: Turbine rating, validation range: `(0, nothing)`
- `db::Float64`: Speed governor deadband, validation range: `(0, nothing)`
- `Tsa::Float64`: Temperature detection lead time constant, validation range: `(0, nothing)`
- `Tsb::Float64`: Temperature detection lag time constant, validation range: `(0, nothing)`
- `R_lim::UpDown`: Maximum rate of load increase
- `speed_lim::MinMax`: (default: `(min=0.0, max=0.0)`) Limits of the speed deviation that the governor sees. Zeros mean no limits (pu)
- `speed_band::MinMax`: (default: `(min=0.0, max=0.0)`) Band of the speed deviation where the governor sees `band_gain` times the deviation (pu)
- `band_gain::Float64`: (default: `0.0`) Slope of the speed deviation in `speed_band`. Outside, the slope is one
- `Tcd::Float64`: (default: `0.0`) Lead time constant of the fuel system (s), validation range: `(0, nothing)`
- `Tbd::Float64`: (default: `0.0`) Lag time constant of the fuel system (s), validation range: `(0, nothing)`
- `P_mw_set::Float64`: (default: `0.0`) Set-point of the supervisory load control, on the turbine rating (pu), validation range: `(0, nothing)`
- `P_ref::Float64`: (default: `1.0`) Reference Power Set-point (pu), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) are:
	Pe: Machine Electrical Power Measurement,
	x_g1: Governor differential control,
	x_g2: Governor integral control,
	x_g3: Turbine actuator,
	x_g4: Turbine Lead-Lag,
	x_g5: Turbine load limiter measurement,
	x_g6: Turbine Load Limiter Integral Control,
	x_g7: Supervisory Load Control,
	x_g8: Acceleration Control,
	x_g9: Temperature Detection Lead-Lag,
	x_g10: Fuel signal of the Acceleration Control,
	x_g11: Fuel system Lead-Lag
- `n_states::Int`: (**Do not modify.**) GGOV3 has 12 states
- `states_types::Vector{StateTypes.Value}`: (**Do not modify.**) GGOV3 has 12 [states](@ref S)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct GGOV3 <: TurbineGovernorDynamics
    "Feedback signal for governor droop"
    Rselect::Int
    "Flag Switch for fuel source characteristic"
    fuel_flag::Int
    "Speed droop parameter"
    R::Float64
    "Electrical power transducer time constant, seconds"
    Tpelec::Float64
    "Speed error signal limits"
    speed_error_signal::MinMax
    "Governor proportional gain"
    Kp_gov::Float64
    "Governor integral gain"
    Ki_gov::Float64
    "Governor derivative gain"
    Kd_gov::Float64
    "Governor derivative time constant"
    Td_gov::Float64
    "Valve position limits"
    valve_position_limits::MinMax
    "Actuator time constant"
    T_act::Float64
    "Turbine gain"
    K_turb::Float64
    "No load fuel flow, pu"
    Wf_nl::Float64
    "Turbine lag time constant, sec"
    Tb::Float64
    "Turbine lead time constant, sec"
    Tc::Float64
    "Transport lag time constant for diesel engine, sec"
    T_eng::Float64
    "Load limiter time constant"
    Tf_load::Float64
    "Load limiter proportional gain for PI controller"
    Kp_load::Float64
    "Load integral gain for PI controller"
    Ki_load::Float64
    "Load limiter integral gain for PI controller"
    Ld_ref::Float64
    "Mechanical damping coefficient, pu"
    Dm::Float64
    "Maximum valve opening rate, pu/sec"
    R_open::Float64
    "Maximum valve closing rate, pu/sec"
    R_close::Float64
    "Power controller (reset) gain"
    Ki_mw::Float64
    "Acceleration limiter setpoint, pu/sec"
    A_set::Float64
    "Acceleration limiter gain"
    Ka::Float64
    "Acceleration limiter time constant "
    Ta::Float64
    "Turbine rating"
    T_rate::Float64
    "Speed governor deadband"
    db::Float64
    "Temperature detection lead time constant"
    Tsa::Float64
    "Temperature detection lag time constant"
    Tsb::Float64
    "Maximum rate of load increase"
    R_lim::UpDown
    "Limits of the speed deviation that the governor sees. Zeros mean no limits (pu)"
    speed_lim::MinMax
    "Band of the speed deviation where the governor sees `band_gain` times the deviation (pu)"
    speed_band::MinMax
    "Slope of the speed deviation in `speed_band`. Outside, the slope is one"
    band_gain::Float64
    "Lead time constant of the fuel system (s)"
    Tcd::Float64
    "Lag time constant of the fuel system (s)"
    Tbd::Float64
    "Set-point of the supervisory load control, on the turbine rating (pu)"
    P_mw_set::Float64
    "Reference Power Set-point (pu)"
    P_ref::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) are:
	Pe: Machine Electrical Power Measurement,
	x_g1: Governor differential control,
	x_g2: Governor integral control,
	x_g3: Turbine actuator,
	x_g4: Turbine Lead-Lag,
	x_g5: Turbine load limiter measurement,
	x_g6: Turbine Load Limiter Integral Control,
	x_g7: Supervisory Load Control,
	x_g8: Acceleration Control,
	x_g9: Temperature Detection Lead-Lag,
	x_g10: Fuel signal of the Acceleration Control,
	x_g11: Fuel system Lead-Lag"
    states::Vector{Symbol}
    "(**Do not modify.**) GGOV3 has 12 states"
    n_states::Int
    "(**Do not modify.**) GGOV3 has 12 [states](@ref S)"
    states_types::Vector{StateTypes.Value}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function GGOV3(Rselect, fuel_flag, R, Tpelec, speed_error_signal, Kp_gov, Ki_gov, Kd_gov, Td_gov, valve_position_limits, T_act, K_turb, Wf_nl, Tb, Tc, T_eng, Tf_load, Kp_load, Ki_load, Ld_ref, Dm, R_open, R_close, Ki_mw, A_set, Ka, Ta, T_rate, db, Tsa, Tsb, R_lim, speed_lim=(min=0.0, max=0.0), speed_band=(min=0.0, max=0.0), band_gain=0.0, Tcd=0.0, Tbd=0.0, P_mw_set=0.0, P_ref=1.0, ext=Dict{String, Any}(), )
    GGOV3(Rselect, fuel_flag, R, Tpelec, speed_error_signal, Kp_gov, Ki_gov, Kd_gov, Td_gov, valve_position_limits, T_act, K_turb, Wf_nl, Tb, Tc, T_eng, Tf_load, Kp_load, Ki_load, Ld_ref, Dm, R_open, R_close, Ki_mw, A_set, Ka, Ta, T_rate, db, Tsa, Tsb, R_lim, speed_lim, speed_band, band_gain, Tcd, Tbd, P_mw_set, P_ref, ext, [:Pe, :x_g1, :x_g2, :x_g3, :x_g4, :x_g5, :x_g6, :x_g7, :x_g8, :x_g9, :x_g10, :x_g11], 12, [StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], InfrastructureSystemsInternal(), )
end

function GGOV3(; Rselect, fuel_flag, R, Tpelec, speed_error_signal, Kp_gov, Ki_gov, Kd_gov, Td_gov, valve_position_limits, T_act, K_turb, Wf_nl, Tb, Tc, T_eng, Tf_load, Kp_load, Ki_load, Ld_ref, Dm, R_open, R_close, Ki_mw, A_set, Ka, Ta, T_rate, db, Tsa, Tsb, R_lim, speed_lim=(min=0.0, max=0.0), speed_band=(min=0.0, max=0.0), band_gain=0.0, Tcd=0.0, Tbd=0.0, P_mw_set=0.0, P_ref=1.0, ext=Dict{String, Any}(), states=[:Pe, :x_g1, :x_g2, :x_g3, :x_g4, :x_g5, :x_g6, :x_g7, :x_g8, :x_g9, :x_g10, :x_g11], n_states=12, states_types=[StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid, StateTypes.Hybrid], internal=InfrastructureSystemsInternal(), )
    GGOV3(Rselect, fuel_flag, R, Tpelec, speed_error_signal, Kp_gov, Ki_gov, Kd_gov, Td_gov, valve_position_limits, T_act, K_turb, Wf_nl, Tb, Tc, T_eng, Tf_load, Kp_load, Ki_load, Ld_ref, Dm, R_open, R_close, Ki_mw, A_set, Ka, Ta, T_rate, db, Tsa, Tsb, R_lim, speed_lim, speed_band, band_gain, Tcd, Tbd, P_mw_set, P_ref, ext, states, n_states, states_types, internal, )
end

# Constructor for demo purposes; non-functional.
function GGOV3(::Nothing)
    GGOV3(;
        Rselect=1,
        fuel_flag=0,
        R=0,
        Tpelec=0,
        speed_error_signal=(min=0.0, max=0.0),
        Kp_gov=0,
        Ki_gov=0,
        Kd_gov=0,
        Td_gov=0,
        valve_position_limits=(min=0.0, max=0.0),
        T_act=0,
        K_turb=0,
        Wf_nl=0,
        Tb=0,
        Tc=0,
        T_eng=0,
        Tf_load=0,
        Kp_load=0,
        Ki_load=0,
        Ld_ref=0,
        Dm=0,
        R_open=0,
        R_close=0,
        Ki_mw=0,
        A_set=0,
        Ka=0,
        Ta=0,
        T_rate=0,
        db=0,
        Tsa=0,
        Tsb=0,
        R_lim=(up = 0.0, down = 0.0),
        speed_lim=(min=0.0, max=0.0),
        speed_band=(min=0.0, max=0.0),
        band_gain=0,
        Tcd=0,
        Tbd=0,
        P_mw_set=0,
        P_ref=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`GGOV3`](@ref) `Rselect`."""
get_Rselect(value::GGOV3) = value.Rselect
"""Get [`GGOV3`](@ref) `fuel_flag`."""
get_fuel_flag(value::GGOV3) = value.fuel_flag
"""Get [`GGOV3`](@ref) `R`."""
get_R(value::GGOV3) = value.R
"""Get [`GGOV3`](@ref) `Tpelec`."""
get_Tpelec(value::GGOV3) = value.Tpelec
"""Get [`GGOV3`](@ref) `speed_error_signal`."""
get_speed_error_signal(value::GGOV3) = value.speed_error_signal
"""Get [`GGOV3`](@ref) `Kp_gov`."""
get_Kp_gov(value::GGOV3) = value.Kp_gov
"""Get [`GGOV3`](@ref) `Ki_gov`."""
get_Ki_gov(value::GGOV3) = value.Ki_gov
"""Get [`GGOV3`](@ref) `Kd_gov`."""
get_Kd_gov(value::GGOV3) = value.Kd_gov
"""Get [`GGOV3`](@ref) `Td_gov`."""
get_Td_gov(value::GGOV3) = value.Td_gov
"""Get [`GGOV3`](@ref) `valve_position_limits`."""
get_valve_position_limits(value::GGOV3) = value.valve_position_limits
"""Get [`GGOV3`](@ref) `T_act`."""
get_T_act(value::GGOV3) = value.T_act
"""Get [`GGOV3`](@ref) `K_turb`."""
get_K_turb(value::GGOV3) = value.K_turb
"""Get [`GGOV3`](@ref) `Wf_nl`."""
get_Wf_nl(value::GGOV3) = value.Wf_nl
"""Get [`GGOV3`](@ref) `Tb`."""
get_Tb(value::GGOV3) = value.Tb
"""Get [`GGOV3`](@ref) `Tc`."""
get_Tc(value::GGOV3) = value.Tc
"""Get [`GGOV3`](@ref) `T_eng`."""
get_T_eng(value::GGOV3) = value.T_eng
"""Get [`GGOV3`](@ref) `Tf_load`."""
get_Tf_load(value::GGOV3) = value.Tf_load
"""Get [`GGOV3`](@ref) `Kp_load`."""
get_Kp_load(value::GGOV3) = value.Kp_load
"""Get [`GGOV3`](@ref) `Ki_load`."""
get_Ki_load(value::GGOV3) = value.Ki_load
"""Get [`GGOV3`](@ref) `Ld_ref`."""
get_Ld_ref(value::GGOV3) = value.Ld_ref
"""Get [`GGOV3`](@ref) `Dm`."""
get_Dm(value::GGOV3) = value.Dm
"""Get [`GGOV3`](@ref) `R_open`."""
get_R_open(value::GGOV3) = value.R_open
"""Get [`GGOV3`](@ref) `R_close`."""
get_R_close(value::GGOV3) = value.R_close
"""Get [`GGOV3`](@ref) `Ki_mw`."""
get_Ki_mw(value::GGOV3) = value.Ki_mw
"""Get [`GGOV3`](@ref) `A_set`."""
get_A_set(value::GGOV3) = value.A_set
"""Get [`GGOV3`](@ref) `Ka`."""
get_Ka(value::GGOV3) = value.Ka
"""Get [`GGOV3`](@ref) `Ta`."""
get_Ta(value::GGOV3) = value.Ta
"""Get [`GGOV3`](@ref) `T_rate`."""
get_T_rate(value::GGOV3) = value.T_rate
"""Get [`GGOV3`](@ref) `db`."""
get_db(value::GGOV3) = value.db
"""Get [`GGOV3`](@ref) `Tsa`."""
get_Tsa(value::GGOV3) = value.Tsa
"""Get [`GGOV3`](@ref) `Tsb`."""
get_Tsb(value::GGOV3) = value.Tsb
"""Get [`GGOV3`](@ref) `R_lim`."""
get_R_lim(value::GGOV3) = value.R_lim
"""Get [`GGOV3`](@ref) `speed_lim`."""
get_speed_lim(value::GGOV3) = value.speed_lim
"""Get [`GGOV3`](@ref) `speed_band`."""
get_speed_band(value::GGOV3) = value.speed_band
"""Get [`GGOV3`](@ref) `band_gain`."""
get_band_gain(value::GGOV3) = value.band_gain
"""Get [`GGOV3`](@ref) `Tcd`."""
get_Tcd(value::GGOV3) = value.Tcd
"""Get [`GGOV3`](@ref) `Tbd`."""
get_Tbd(value::GGOV3) = value.Tbd
"""Get [`GGOV3`](@ref) `P_mw_set`."""
get_P_mw_set(value::GGOV3) = value.P_mw_set
"""Get [`GGOV3`](@ref) `P_ref`."""
get_P_ref(value::GGOV3) = value.P_ref
"""Get [`GGOV3`](@ref) `ext`."""
get_ext(value::GGOV3) = value.ext
"""Get [`GGOV3`](@ref) `states`."""
get_states(value::GGOV3) = value.states
"""Get [`GGOV3`](@ref) `n_states`."""
get_n_states(value::GGOV3) = value.n_states
"""Get [`GGOV3`](@ref) `states_types`."""
get_states_types(value::GGOV3) = value.states_types
"""Get [`GGOV3`](@ref) `internal`."""
get_internal(value::GGOV3) = value.internal

"""Set [`GGOV3`](@ref) `Rselect`."""
set_Rselect!(value::GGOV3, val) = value.Rselect = val
"""Set [`GGOV3`](@ref) `fuel_flag`."""
set_fuel_flag!(value::GGOV3, val) = value.fuel_flag = val
"""Set [`GGOV3`](@ref) `R`."""
set_R!(value::GGOV3, val) = value.R = val
"""Set [`GGOV3`](@ref) `Tpelec`."""
set_Tpelec!(value::GGOV3, val) = value.Tpelec = val
"""Set [`GGOV3`](@ref) `speed_error_signal`."""
set_speed_error_signal!(value::GGOV3, val) = value.speed_error_signal = val
"""Set [`GGOV3`](@ref) `Kp_gov`."""
set_Kp_gov!(value::GGOV3, val) = value.Kp_gov = val
"""Set [`GGOV3`](@ref) `Ki_gov`."""
set_Ki_gov!(value::GGOV3, val) = value.Ki_gov = val
"""Set [`GGOV3`](@ref) `Kd_gov`."""
set_Kd_gov!(value::GGOV3, val) = value.Kd_gov = val
"""Set [`GGOV3`](@ref) `Td_gov`."""
set_Td_gov!(value::GGOV3, val) = value.Td_gov = val
"""Set [`GGOV3`](@ref) `valve_position_limits`."""
set_valve_position_limits!(value::GGOV3, val) = value.valve_position_limits = val
"""Set [`GGOV3`](@ref) `T_act`."""
set_T_act!(value::GGOV3, val) = value.T_act = val
"""Set [`GGOV3`](@ref) `K_turb`."""
set_K_turb!(value::GGOV3, val) = value.K_turb = val
"""Set [`GGOV3`](@ref) `Wf_nl`."""
set_Wf_nl!(value::GGOV3, val) = value.Wf_nl = val
"""Set [`GGOV3`](@ref) `Tb`."""
set_Tb!(value::GGOV3, val) = value.Tb = val
"""Set [`GGOV3`](@ref) `Tc`."""
set_Tc!(value::GGOV3, val) = value.Tc = val
"""Set [`GGOV3`](@ref) `T_eng`."""
set_T_eng!(value::GGOV3, val) = value.T_eng = val
"""Set [`GGOV3`](@ref) `Tf_load`."""
set_Tf_load!(value::GGOV3, val) = value.Tf_load = val
"""Set [`GGOV3`](@ref) `Kp_load`."""
set_Kp_load!(value::GGOV3, val) = value.Kp_load = val
"""Set [`GGOV3`](@ref) `Ki_load`."""
set_Ki_load!(value::GGOV3, val) = value.Ki_load = val
"""Set [`GGOV3`](@ref) `Ld_ref`."""
set_Ld_ref!(value::GGOV3, val) = value.Ld_ref = val
"""Set [`GGOV3`](@ref) `Dm`."""
set_Dm!(value::GGOV3, val) = value.Dm = val
"""Set [`GGOV3`](@ref) `R_open`."""
set_R_open!(value::GGOV3, val) = value.R_open = val
"""Set [`GGOV3`](@ref) `R_close`."""
set_R_close!(value::GGOV3, val) = value.R_close = val
"""Set [`GGOV3`](@ref) `Ki_mw`."""
set_Ki_mw!(value::GGOV3, val) = value.Ki_mw = val
"""Set [`GGOV3`](@ref) `A_set`."""
set_A_set!(value::GGOV3, val) = value.A_set = val
"""Set [`GGOV3`](@ref) `Ka`."""
set_Ka!(value::GGOV3, val) = value.Ka = val
"""Set [`GGOV3`](@ref) `Ta`."""
set_Ta!(value::GGOV3, val) = value.Ta = val
"""Set [`GGOV3`](@ref) `T_rate`."""
set_T_rate!(value::GGOV3, val) = value.T_rate = val
"""Set [`GGOV3`](@ref) `db`."""
set_db!(value::GGOV3, val) = value.db = val
"""Set [`GGOV3`](@ref) `Tsa`."""
set_Tsa!(value::GGOV3, val) = value.Tsa = val
"""Set [`GGOV3`](@ref) `Tsb`."""
set_Tsb!(value::GGOV3, val) = value.Tsb = val
"""Set [`GGOV3`](@ref) `R_lim`."""
set_R_lim!(value::GGOV3, val) = value.R_lim = val
"""Set [`GGOV3`](@ref) `speed_lim`."""
set_speed_lim!(value::GGOV3, val) = value.speed_lim = val
"""Set [`GGOV3`](@ref) `speed_band`."""
set_speed_band!(value::GGOV3, val) = value.speed_band = val
"""Set [`GGOV3`](@ref) `band_gain`."""
set_band_gain!(value::GGOV3, val) = value.band_gain = val
"""Set [`GGOV3`](@ref) `Tcd`."""
set_Tcd!(value::GGOV3, val) = value.Tcd = val
"""Set [`GGOV3`](@ref) `Tbd`."""
set_Tbd!(value::GGOV3, val) = value.Tbd = val
"""Set [`GGOV3`](@ref) `P_mw_set`."""
set_P_mw_set!(value::GGOV3, val) = value.P_mw_set = val
"""Set [`GGOV3`](@ref) `P_ref`."""
set_P_ref!(value::GGOV3, val) = value.P_ref = val
"""Set [`GGOV3`](@ref) `ext`."""
set_ext!(value::GGOV3, val) = value.ext = val
"""Set [`GGOV3`](@ref) `states_types`."""
set_states_types!(value::GGOV3, val) = value.states_types = val



function from_openapi(po::PD.GGOV3, refs::OpenAPIRefs)
    return GGOV3(;
        Rselect = _wire_required(po.rselect, "GGOV3", "Rselect"),
        fuel_flag = _wire_required(po.fuel_flag, "GGOV3", "fuel_flag"),
        R = _wire_required(po.r, "GGOV3", "R"),
        Tpelec = _wire_required(po.tpelec, "GGOV3", "Tpelec"),
        speed_error_signal = _or_default(po.speed_error_signal, nothing),
        Kp_gov = _wire_required(po.kp_gov, "GGOV3", "Kp_gov"),
        Ki_gov = _wire_required(po.ki_gov, "GGOV3", "Ki_gov"),
        Kd_gov = _wire_required(po.kd_gov, "GGOV3", "Kd_gov"),
        Td_gov = _wire_required(po.td_gov, "GGOV3", "Td_gov"),
        valve_position_limits = _or_default(po.valve_position_limits, nothing),
        T_act = _wire_required(po.t_act, "GGOV3", "T_act"),
        K_turb = _wire_required(po.k_turb, "GGOV3", "K_turb"),
        Wf_nl = _wire_required(po.wf_nl, "GGOV3", "Wf_nl"),
        Tb = _wire_required(po.tb, "GGOV3", "Tb"),
        Tc = _wire_required(po.tc, "GGOV3", "Tc"),
        T_eng = _wire_required(po.t_eng, "GGOV3", "T_eng"),
        Tf_load = _wire_required(po.tf_load, "GGOV3", "Tf_load"),
        Kp_load = _wire_required(po.kp_load, "GGOV3", "Kp_load"),
        Ki_load = _wire_required(po.ki_load, "GGOV3", "Ki_load"),
        Ld_ref = _wire_required(po.ld_ref, "GGOV3", "Ld_ref"),
        Dm = _wire_required(po.dm, "GGOV3", "Dm"),
        R_open = _wire_required(po.r_open, "GGOV3", "R_open"),
        R_close = _wire_required(po.r_close, "GGOV3", "R_close"),
        Ki_mw = _wire_required(po.ki_mw, "GGOV3", "Ki_mw"),
        A_set = _wire_required(po.a_set, "GGOV3", "A_set"),
        Ka = _wire_required(po.ka, "GGOV3", "Ka"),
        Ta = _wire_required(po.ta, "GGOV3", "Ta"),
        T_rate = _wire_required(po.t_rate, "GGOV3", "T_rate"),
        db = _wire_required(po.db, "GGOV3", "db"),
        Tsa = _wire_required(po.tsa, "GGOV3", "Tsa"),
        Tsb = _wire_required(po.tsb, "GGOV3", "Tsb"),
        R_lim = _or_default(po.r_lim, nothing),
        speed_lim = _or_default(po.speed_lim, (min=0.0, max=0.0)),
        speed_band = _or_default(po.speed_band, (min=0.0, max=0.0)),
        band_gain = _or_default(po.band_gain, 0.0),
        Tcd = _or_default(po.tcd, 0.0),
        Tbd = _or_default(po.tbd, 0.0),
        P_mw_set = _or_default(po.p_mw_set, 0.0),
        P_ref = _or_default(po.p_ref, 1.0),
    )
end

function to_openapi(value::GGOV3, refs::OpenAPIRefs)
    return PD.GGOV3(;
        id = component_id(refs, value),
        rselect = get_Rselect(value),
        fuel_flag = get_fuel_flag(value),
        r = get_R(value),
        tpelec = get_Tpelec(value),
        speed_error_signal = _minmax_po(get_speed_error_signal(value)),
        kp_gov = get_Kp_gov(value),
        ki_gov = get_Ki_gov(value),
        kd_gov = get_Kd_gov(value),
        td_gov = get_Td_gov(value),
        valve_position_limits = _minmax_po(get_valve_position_limits(value)),
        t_act = get_T_act(value),
        k_turb = get_K_turb(value),
        wf_nl = get_Wf_nl(value),
        tb = get_Tb(value),
        tc = get_Tc(value),
        t_eng = get_T_eng(value),
        tf_load = get_Tf_load(value),
        kp_load = get_Kp_load(value),
        ki_load = get_Ki_load(value),
        ld_ref = get_Ld_ref(value),
        dm = get_Dm(value),
        r_open = get_R_open(value),
        r_close = get_R_close(value),
        ki_mw = get_Ki_mw(value),
        a_set = get_A_set(value),
        ka = get_Ka(value),
        ta = get_Ta(value),
        t_rate = get_T_rate(value),
        db = get_db(value),
        tsa = get_Tsa(value),
        tsb = get_Tsb(value),
        r_lim = _updown_po(get_R_lim(value)),
        speed_lim = _minmax_po(get_speed_lim(value)),
        speed_band = _minmax_po(get_speed_band(value)),
        band_gain = get_band_gain(value),
        tcd = get_Tcd(value),
        tbd = get_Tbd(value),
        p_mw_set = get_P_mw_set(value),
        p_ref = get_P_ref(value),
    )
end
