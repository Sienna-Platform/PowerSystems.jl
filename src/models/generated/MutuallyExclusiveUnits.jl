#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct MutuallyExclusiveUnits <: OperationalPolicy
        name::String
        available::Bool
        units::Vector{StaticInjection}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A set of units of which at most one can be on at a time, such as the configurations of one combined cycle plant. The members are [`ThermalGen`](@ref) units and [`LogicalGenerationUnits`](@ref LogicalGenerationUnit). A unit can be in several sets

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `units::Vector{StaticInjection}`: Units in the set. The policy owns this list
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct MutuallyExclusiveUnits <: OperationalPolicy
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations"
    available::Bool
    "Units in the set. The policy owns this list"
    units::Vector{StaticInjection}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function MutuallyExclusiveUnits(name, available, units, ext=Dict{String, Any}(), )
    MutuallyExclusiveUnits(name, available, units, ext, InfrastructureSystemsInternal(), )
end

function MutuallyExclusiveUnits(; name, available, units, ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), )
    MutuallyExclusiveUnits(name, available, units, ext, internal, )
end

# Constructor for demo purposes; non-functional.
function MutuallyExclusiveUnits(::Nothing)
    MutuallyExclusiveUnits(;
        name="init",
        available=false,
        units=StaticInjection[],
        ext=Dict{String, Any}(),
    )
end

"""Get [`MutuallyExclusiveUnits`](@ref) `name`."""
get_name(value::MutuallyExclusiveUnits) = value.name
"""Get [`MutuallyExclusiveUnits`](@ref) `available`."""
get_available(value::MutuallyExclusiveUnits) = value.available
"""Get [`MutuallyExclusiveUnits`](@ref) `units`."""
get_units(value::MutuallyExclusiveUnits) = value.units
"""Get [`MutuallyExclusiveUnits`](@ref) `ext`."""
get_ext(value::MutuallyExclusiveUnits) = value.ext
"""Get [`MutuallyExclusiveUnits`](@ref) `internal`."""
get_internal(value::MutuallyExclusiveUnits) = value.internal

"""Set [`MutuallyExclusiveUnits`](@ref) `available`."""
set_available!(value::MutuallyExclusiveUnits, val) = value.available = val
"""Set [`MutuallyExclusiveUnits`](@ref) `units`."""
set_units!(value::MutuallyExclusiveUnits, val) = value.units = val
"""Set [`MutuallyExclusiveUnits`](@ref) `ext`."""
set_ext!(value::MutuallyExclusiveUnits, val) = value.ext = val
