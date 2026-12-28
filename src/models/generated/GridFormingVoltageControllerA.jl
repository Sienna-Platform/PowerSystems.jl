#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct GridFormingVoltageControllerA <: InnerControl
        TVf::Float64
        kpv::Float64
        kiv::Float64
        E_lim::MinMax
        VFlag::Bool
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Inner control of a grid-forming inverter with droop (WECC model REGFM_A1, PNNL-35110, Figure 3 (b)): it sets the magnitude of the internal voltage, from a control of the terminal voltage or directly from the voltage reference. <https://www.osti.gov/servlets/purl/2229442>

# Arguments
- `TVf::Float64`: Time constant of the voltage measurement filter (s), validation range: `(0, nothing)`
- `kpv::Float64`: Proportional gain of the voltage controller (pu), validation range: `(0, nothing)`
- `kiv::Float64`: Integral gain of the voltage controller, above zero (pu/s), validation range: `(0, nothing)`
- `E_lim::MinMax`: Limits of the internal voltage `(Emin, Emax)` (pu)
- `VFlag::Bool`: `true`: control the terminal voltage. `false`: the droop sets the internal voltage
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the GridFormingVoltageControllerA depend on `VFlag`
- `n_states::Int`: (**Do not modify.**) The number of states of the GridFormingVoltageControllerA depends on `VFlag`
"""
mutable struct GridFormingVoltageControllerA <: InnerControl
    "Time constant of the voltage measurement filter (s)"
    TVf::Float64
    "Proportional gain of the voltage controller (pu)"
    kpv::Float64
    "Integral gain of the voltage controller, above zero (pu/s)"
    kiv::Float64
    "Limits of the internal voltage `(Emin, Emax)` (pu)"
    E_lim::MinMax
    "`true`: control the terminal voltage. `false`: the droop sets the internal voltage"
    VFlag::Bool
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the GridFormingVoltageControllerA depend on `VFlag`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of the GridFormingVoltageControllerA depends on `VFlag`"
    n_states::Int
end

function GridFormingVoltageControllerA(TVf, kpv, kiv, E_lim, VFlag, ext=Dict{String, Any}(), )
    GridFormingVoltageControllerA(TVf, kpv, kiv, E_lim, VFlag, ext, PowerSystems.get_GridFormingVoltageControllerA_states(VFlag)[1], PowerSystems.get_GridFormingVoltageControllerA_states(VFlag)[2], )
end

function GridFormingVoltageControllerA(; TVf, kpv, kiv, E_lim, VFlag, ext=Dict{String, Any}(), states=PowerSystems.get_GridFormingVoltageControllerA_states(VFlag)[1], n_states=PowerSystems.get_GridFormingVoltageControllerA_states(VFlag)[2], )
    GridFormingVoltageControllerA(TVf, kpv, kiv, E_lim, VFlag, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function GridFormingVoltageControllerA(::Nothing)
    GridFormingVoltageControllerA(;
        TVf=0,
        kpv=0,
        kiv=0,
        E_lim=(min=0.0, max=0.0),
        VFlag=false,
        ext=Dict{String, Any}(),
    )
end

"""Get [`GridFormingVoltageControllerA`](@ref) `TVf`."""
get_TVf(value::GridFormingVoltageControllerA) = value.TVf
"""Get [`GridFormingVoltageControllerA`](@ref) `kpv`."""
get_kpv(value::GridFormingVoltageControllerA) = value.kpv
"""Get [`GridFormingVoltageControllerA`](@ref) `kiv`."""
get_kiv(value::GridFormingVoltageControllerA) = value.kiv
"""Get [`GridFormingVoltageControllerA`](@ref) `E_lim`."""
get_E_lim(value::GridFormingVoltageControllerA) = value.E_lim
"""Get [`GridFormingVoltageControllerA`](@ref) `VFlag`."""
get_VFlag(value::GridFormingVoltageControllerA) = value.VFlag
"""Get [`GridFormingVoltageControllerA`](@ref) `ext`."""
get_ext(value::GridFormingVoltageControllerA) = value.ext
"""Get [`GridFormingVoltageControllerA`](@ref) `states`."""
get_states(value::GridFormingVoltageControllerA) = value.states
"""Get [`GridFormingVoltageControllerA`](@ref) `n_states`."""
get_n_states(value::GridFormingVoltageControllerA) = value.n_states

"""Set [`GridFormingVoltageControllerA`](@ref) `TVf`."""
set_TVf!(value::GridFormingVoltageControllerA, val) = value.TVf = val
"""Set [`GridFormingVoltageControllerA`](@ref) `kpv`."""
set_kpv!(value::GridFormingVoltageControllerA, val) = value.kpv = val
"""Set [`GridFormingVoltageControllerA`](@ref) `kiv`."""
set_kiv!(value::GridFormingVoltageControllerA, val) = value.kiv = val
"""Set [`GridFormingVoltageControllerA`](@ref) `E_lim`."""
set_E_lim!(value::GridFormingVoltageControllerA, val) = value.E_lim = val
"""Set [`GridFormingVoltageControllerA`](@ref) `ext`."""
set_ext!(value::GridFormingVoltageControllerA, val) = value.ext = val



function from_openapi(po::PD.GridFormingVoltageControllerA, refs::OpenAPIRefs)
    return GridFormingVoltageControllerA(;
        TVf = _wire_required(po.tvf, "GridFormingVoltageControllerA", "TVf"),
        kpv = _wire_required(po.kpv, "GridFormingVoltageControllerA", "kpv"),
        kiv = _wire_required(po.kiv, "GridFormingVoltageControllerA", "kiv"),
        E_lim = _or_default(po.e_lim, nothing),
        VFlag = _wire_required(po.vflag, "GridFormingVoltageControllerA", "VFlag"),
    )
end

function to_openapi(value::GridFormingVoltageControllerA, refs::OpenAPIRefs)
    return PD.GridFormingVoltageControllerA(;
        id = component_id(refs, value),
        tvf = get_TVf(value),
        kpv = get_kpv(value),
        kiv = get_kiv(value),
        e_lim = _minmax_po(get_E_lim(value)),
        vflag = get_VFlag(value),
    )
end
