"""
Attribute to represent a set of units of which at most one can be on at a time, such as the
configurations of one combined cycle plant.

The members are the units that the attribute is attached to: thermal units and
[`LogicalGenerationUnit`](@ref)s. A unit can be in several sets.

# Arguments
- `name::String`: Name of the set
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct MutuallyExclusiveUnits <: SupplementalAttribute
    name::String
    internal::InfrastructureSystemsInternal
end

"""
    MutuallyExclusiveUnits(; name, internal)

Construct a [`MutuallyExclusiveUnits`](@ref).

# Arguments
- `name::String`: Name of the set
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function MutuallyExclusiveUnits(;
    name::String,
    internal::InfrastructureSystemsInternal = InfrastructureSystemsInternal(),
)
    return MutuallyExclusiveUnits(name, internal)
end

"""Get [`MutuallyExclusiveUnits`](@ref) `name`."""
get_name(value::MutuallyExclusiveUnits) = value.name
"""Get [`MutuallyExclusiveUnits`](@ref) `internal`."""
get_internal(value::MutuallyExclusiveUnits) = value.internal

"""
    add_supplemental_attribute!(sys::System, component::Component, attribute::MutuallyExclusiveUnits)

Add a thermal unit or a [`LogicalGenerationUnit`](@ref) to a
[`MutuallyExclusiveUnits`](@ref) set.

# Arguments
- `sys::System`: The system containing the component
- `component::Component`: The thermal unit or logical generation unit to add
- `attribute::MutuallyExclusiveUnits`: The set

# Throws
- `ArgumentError`: If the component is of another type
"""
function add_supplemental_attribute!(
    sys::System,
    component::Component,
    attribute::MutuallyExclusiveUnits,
)
    _check_attachable(sys, component, attribute, nothing)
    return IS.add_supplemental_attribute!(sys.data, component, attribute)
end

_check_attachable(
    ::System,
    ::Union{ThermalGen, LogicalGenerationUnit},
    ::MutuallyExclusiveUnits,
    ::Any,
) = nothing

function _check_attachable(
    ::System,
    component::Component,
    ::MutuallyExclusiveUnits,
    ::Any,
)
    throw(
        IS.ArgumentError(
            "$(nameof(typeof(component))) $(get_name(component)) is not supported in MutuallyExclusiveUnits. Members are thermal units and logical generation units.",
        ),
    )
end

# Both OpenAPI directions are hand-written: the type has no descriptor entry.

from_openapi(po::PO.MutuallyExclusiveUnits, ::OpenAPIRefs) =
    MutuallyExclusiveUnits(; name = po.name)

to_openapi(attr::MutuallyExclusiveUnits, refs::OpenAPIRefs) =
    PO.MutuallyExclusiveUnits(; id = component_id(refs, attr), name = get_name(attr))
