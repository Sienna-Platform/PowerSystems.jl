#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct GridFormingConverter <: Converter
        ImaxF::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Converter of a grid-forming inverter: a voltage source behind the impedance of its `RLFilter`, with a transient limit of the current (WECC models REGFM_A1, PNNL-35110, and REGFM_B1, UNIFI-2024-6-1). Positive sequence only. <https://www.osti.gov/servlets/purl/2229442>

# Arguments
- `ImaxF::Float64`: Maximum transient output current. Zero means no limit (pu), validation range: `(0, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) GridFormingConverter has no [states](@ref S)
- `n_states::Int`: (**Do not modify.**) GridFormingConverter has no states
"""
mutable struct GridFormingConverter <: Converter
    "Maximum transient output current. Zero means no limit (pu)"
    ImaxF::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) GridFormingConverter has no [states](@ref S)"
    states::Vector{Symbol}
    "(**Do not modify.**) GridFormingConverter has no states"
    n_states::Int
end

function GridFormingConverter(ImaxF, ext=Dict{String, Any}(), )
    GridFormingConverter(ImaxF, ext, Vector{Symbol}(), 0, )
end

function GridFormingConverter(; ImaxF, ext=Dict{String, Any}(), states=Vector{Symbol}(), n_states=0, )
    GridFormingConverter(ImaxF, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function GridFormingConverter(::Nothing)
    GridFormingConverter(;
        ImaxF=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`GridFormingConverter`](@ref) `ImaxF`."""
get_ImaxF(value::GridFormingConverter) = value.ImaxF
"""Get [`GridFormingConverter`](@ref) `ext`."""
get_ext(value::GridFormingConverter) = value.ext
"""Get [`GridFormingConverter`](@ref) `states`."""
get_states(value::GridFormingConverter) = value.states
"""Get [`GridFormingConverter`](@ref) `n_states`."""
get_n_states(value::GridFormingConverter) = value.n_states

"""Set [`GridFormingConverter`](@ref) `ImaxF`."""
set_ImaxF!(value::GridFormingConverter, val) = value.ImaxF = val
"""Set [`GridFormingConverter`](@ref) `ext`."""
set_ext!(value::GridFormingConverter, val) = value.ext = val



function from_openapi(po::PD.GridFormingConverter, refs::OpenAPIRefs)
    return GridFormingConverter(;
        ImaxF = _wire_required(po.imaxf, "GridFormingConverter", "ImaxF"),
    )
end

function to_openapi(value::GridFormingConverter, refs::OpenAPIRefs)
    return PD.GridFormingConverter(;
        id = component_id(refs, value),
        imaxf = get_ImaxF(value),
    )
end
