#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct GridFormingVoltageControllerB <: InnerControl
        PQFlag::Bool
        ESFlag::Bool
        kpv::Float64
        kiv::Float64
        ImaxSS::Float64
        kf::Float64
        kI::Float64
        Ke::Float64
        TVf::Float64
        TIf::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Inner control of a grid-forming inverter with virtual synchronous machine control (WECC model REGFM_B1, UNIFI-2024-6-1, Figures 3, 5 and 6): a control of the terminal voltage that sets the magnitude of the internal voltage, with limits of the active and reactive current in steady state. <https://www.osti.gov/servlets/purl/2376832>

# Arguments
- `PQFlag::Bool`: Priority in the steady-state current limit. `true`: active current. `false`: reactive current
- `ESFlag::Bool`: `true`: energy storage, which can take active power from the network
- `kpv::Float64`: Proportional gain of the voltage controller (pu), validation range: `(0, nothing)`
- `kiv::Float64`: Integral gain of the voltage controller, above zero (pu/s), validation range: `(0, nothing)`
- `ImaxSS::Float64`: Current limit in steady state. Zero or less means one divided by the reactance `lf` of the filter (pu)
- `kf::Float64`: Part of `ImaxSS` for the current with priority. Zero means 1, validation range: `(0, 1)`
- `kI::Float64`: Integral gain of the active current limit, above zero (pu/s), validation range: `(0, nothing)`
- `Ke::Float64`: Factor of the limit of negative active current, validation range: `(0, 1)`
- `TVf::Float64`: Time constant of the voltage measurement filter. The simulation uses at least 0.001 s (s), validation range: `(0, nothing)`
- `TIf::Float64`: Time constant of the current measurement filter. The simulation uses at least 0.001 s (s), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the GridFormingVoltageControllerB are:
	Vt_filt: Measured terminal voltage,
	x_E: Integrator of the voltage controller,
	Id_filt: Measured active current,
	Iq_filt: Measured reactive current,
	δ_max: Upper limit of the angle ahead of the frequency estimator,
	δ_min: Lower limit of the angle ahead of the frequency estimator
- `n_states::Int`: (**Do not modify.**) GridFormingVoltageControllerB has six states
"""
mutable struct GridFormingVoltageControllerB <: InnerControl
    "Priority in the steady-state current limit. `true`: active current. `false`: reactive current"
    PQFlag::Bool
    "`true`: energy storage, which can take active power from the network"
    ESFlag::Bool
    "Proportional gain of the voltage controller (pu)"
    kpv::Float64
    "Integral gain of the voltage controller, above zero (pu/s)"
    kiv::Float64
    "Current limit in steady state. Zero or less means one divided by the reactance `lf` of the filter (pu)"
    ImaxSS::Float64
    "Part of `ImaxSS` for the current with priority. Zero means 1"
    kf::Float64
    "Integral gain of the active current limit, above zero (pu/s)"
    kI::Float64
    "Factor of the limit of negative active current"
    Ke::Float64
    "Time constant of the voltage measurement filter. The simulation uses at least 0.001 s (s)"
    TVf::Float64
    "Time constant of the current measurement filter. The simulation uses at least 0.001 s (s)"
    TIf::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the GridFormingVoltageControllerB are:
	Vt_filt: Measured terminal voltage,
	x_E: Integrator of the voltage controller,
	Id_filt: Measured active current,
	Iq_filt: Measured reactive current,
	δ_max: Upper limit of the angle ahead of the frequency estimator,
	δ_min: Lower limit of the angle ahead of the frequency estimator"
    states::Vector{Symbol}
    "(**Do not modify.**) GridFormingVoltageControllerB has six states"
    n_states::Int
end

function GridFormingVoltageControllerB(PQFlag, ESFlag, kpv, kiv, ImaxSS, kf, kI, Ke, TVf, TIf, ext=Dict{String, Any}(), )
    GridFormingVoltageControllerB(PQFlag, ESFlag, kpv, kiv, ImaxSS, kf, kI, Ke, TVf, TIf, ext, [:Vt_filt, :x_E, :Id_filt, :Iq_filt, :δ_max, :δ_min], 6, )
end

function GridFormingVoltageControllerB(; PQFlag, ESFlag, kpv, kiv, ImaxSS, kf, kI, Ke, TVf, TIf, ext=Dict{String, Any}(), states=[:Vt_filt, :x_E, :Id_filt, :Iq_filt, :δ_max, :δ_min], n_states=6, )
    GridFormingVoltageControllerB(PQFlag, ESFlag, kpv, kiv, ImaxSS, kf, kI, Ke, TVf, TIf, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function GridFormingVoltageControllerB(::Nothing)
    GridFormingVoltageControllerB(;
        PQFlag=false,
        ESFlag=false,
        kpv=0,
        kiv=0,
        ImaxSS=0,
        kf=0,
        kI=0,
        Ke=0,
        TVf=0,
        TIf=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`GridFormingVoltageControllerB`](@ref) `PQFlag`."""
get_PQFlag(value::GridFormingVoltageControllerB) = value.PQFlag
"""Get [`GridFormingVoltageControllerB`](@ref) `ESFlag`."""
get_ESFlag(value::GridFormingVoltageControllerB) = value.ESFlag
"""Get [`GridFormingVoltageControllerB`](@ref) `kpv`."""
get_kpv(value::GridFormingVoltageControllerB) = value.kpv
"""Get [`GridFormingVoltageControllerB`](@ref) `kiv`."""
get_kiv(value::GridFormingVoltageControllerB) = value.kiv
"""Get [`GridFormingVoltageControllerB`](@ref) `ImaxSS`."""
get_ImaxSS(value::GridFormingVoltageControllerB) = value.ImaxSS
"""Get [`GridFormingVoltageControllerB`](@ref) `kf`."""
get_kf(value::GridFormingVoltageControllerB) = value.kf
"""Get [`GridFormingVoltageControllerB`](@ref) `kI`."""
get_kI(value::GridFormingVoltageControllerB) = value.kI
"""Get [`GridFormingVoltageControllerB`](@ref) `Ke`."""
get_Ke(value::GridFormingVoltageControllerB) = value.Ke
"""Get [`GridFormingVoltageControllerB`](@ref) `TVf`."""
get_TVf(value::GridFormingVoltageControllerB) = value.TVf
"""Get [`GridFormingVoltageControllerB`](@ref) `TIf`."""
get_TIf(value::GridFormingVoltageControllerB) = value.TIf
"""Get [`GridFormingVoltageControllerB`](@ref) `ext`."""
get_ext(value::GridFormingVoltageControllerB) = value.ext
"""Get [`GridFormingVoltageControllerB`](@ref) `states`."""
get_states(value::GridFormingVoltageControllerB) = value.states
"""Get [`GridFormingVoltageControllerB`](@ref) `n_states`."""
get_n_states(value::GridFormingVoltageControllerB) = value.n_states

"""Set [`GridFormingVoltageControllerB`](@ref) `PQFlag`."""
set_PQFlag!(value::GridFormingVoltageControllerB, val) = value.PQFlag = val
"""Set [`GridFormingVoltageControllerB`](@ref) `ESFlag`."""
set_ESFlag!(value::GridFormingVoltageControllerB, val) = value.ESFlag = val
"""Set [`GridFormingVoltageControllerB`](@ref) `kpv`."""
set_kpv!(value::GridFormingVoltageControllerB, val) = value.kpv = val
"""Set [`GridFormingVoltageControllerB`](@ref) `kiv`."""
set_kiv!(value::GridFormingVoltageControllerB, val) = value.kiv = val
"""Set [`GridFormingVoltageControllerB`](@ref) `ImaxSS`."""
set_ImaxSS!(value::GridFormingVoltageControllerB, val) = value.ImaxSS = val
"""Set [`GridFormingVoltageControllerB`](@ref) `kf`."""
set_kf!(value::GridFormingVoltageControllerB, val) = value.kf = val
"""Set [`GridFormingVoltageControllerB`](@ref) `kI`."""
set_kI!(value::GridFormingVoltageControllerB, val) = value.kI = val
"""Set [`GridFormingVoltageControllerB`](@ref) `Ke`."""
set_Ke!(value::GridFormingVoltageControllerB, val) = value.Ke = val
"""Set [`GridFormingVoltageControllerB`](@ref) `TVf`."""
set_TVf!(value::GridFormingVoltageControllerB, val) = value.TVf = val
"""Set [`GridFormingVoltageControllerB`](@ref) `TIf`."""
set_TIf!(value::GridFormingVoltageControllerB, val) = value.TIf = val
"""Set [`GridFormingVoltageControllerB`](@ref) `ext`."""
set_ext!(value::GridFormingVoltageControllerB, val) = value.ext = val



function from_openapi(po::PD.GridFormingVoltageControllerB, refs::OpenAPIRefs)
    return GridFormingVoltageControllerB(;
        PQFlag = _wire_required(po.pqflag, "GridFormingVoltageControllerB", "PQFlag"),
        ESFlag = _wire_required(po.esflag, "GridFormingVoltageControllerB", "ESFlag"),
        kpv = _wire_required(po.kpv, "GridFormingVoltageControllerB", "kpv"),
        kiv = _wire_required(po.kiv, "GridFormingVoltageControllerB", "kiv"),
        ImaxSS = _wire_required(po.imaxss, "GridFormingVoltageControllerB", "ImaxSS"),
        kf = _wire_required(po.kf, "GridFormingVoltageControllerB", "kf"),
        kI = _wire_required(po.ki, "GridFormingVoltageControllerB", "kI"),
        Ke = _wire_required(po.ke, "GridFormingVoltageControllerB", "Ke"),
        TVf = _wire_required(po.tvf, "GridFormingVoltageControllerB", "TVf"),
        TIf = _wire_required(po.tif, "GridFormingVoltageControllerB", "TIf"),
    )
end

function to_openapi(value::GridFormingVoltageControllerB, refs::OpenAPIRefs)
    return PD.GridFormingVoltageControllerB(;
        id = component_id(refs, value),
        pqflag = get_PQFlag(value),
        esflag = get_ESFlag(value),
        kpv = get_kpv(value),
        kiv = get_kiv(value),
        imaxss = get_ImaxSS(value),
        kf = get_kf(value),
        ki = get_kI(value),
        ke = get_Ke(value),
        tvf = get_TVf(value),
        tif = get_TIf(value),
    )
end
