"""
Supertype for outage contingencies representing planned or unplanned equipment outages.

Concrete subtypes include [`GeometricDistributionForcedOutage`](@ref),
[`PlannedOutage`](@ref), and [`FixedForcedOutage`](@ref).

# Interface for custom subtypes

Subtypes are expected to provide the following fields, or override the matching
accessors via multiple dispatch:

- `monitored_components::Set{Int}` (`UnplannedOutage` subtypes only) — ids of devices whose
  post-contingency state should be modeled. The default
  [`get_monitored_components`](@ref) reads `value.monitored_components`; override
  it if your subtype does not carry the field directly.
- `identifier::Union{Nothing, String}` - optional user-supplied identifier (a name or a
  block id). The default [`get_identifier`](@ref) reads `value.identifier`.
- `internal::InfrastructureSystemsInternal` — accessed via `get_internal`.

The default [`supports_time_series`](@ref) returns `true`; override for custom
outage types that do not support time series.
"""
abstract type Outage <: Contingency end

"""
Supertype for [`Outage`](@ref) contingencies that carry `monitored_components`:
[`GeometricDistributionForcedOutage`](@ref) and [`FixedForcedOutage`](@ref).
"""
abstract type UnplannedOutage <: Outage end

"""
All PowerSystems [Outage](@ref) types support time series. This can be overridden for custom
outage types that do not support time series.
"""
supports_time_series(::Outage) = true

"""Get `internal`."""
get_internal(x::Outage) = x.internal

# Public API for monitored_components accepts integer ids or Devices interchangeably.
# During JSON deserialization an id arrives as a plain integer.
_as_id(id::Integer) = Int(id)
_as_id(device::Device) = IS.get_id(device)
_as_id(interchange::AreaInterchange) = _throw_monitored_interchange(interchange)

function _throw_monitored_interchange(interchange::AreaInterchange)
    throw(
        ArgumentError(
            "An outage cannot monitor $(summary(interchange)). An interchange is not a physical device.",
        ),
    )
end

"""
Get the set of [`Device`](@ref) ids whose post-contingency state should be modeled
when this outage occurs. PowerSystems does not assign meaning to an empty set;
downstream consumers (e.g., PowerSimulations) decide whether empty means "monitor
nothing" or "monitor everything".
"""
get_monitored_components(value::UnplannedOutage) = value.monitored_components

"""
Get the optional user-supplied identifier of an [`UnplannedOutage`](@ref), such as a name or a
block id. Returns `nothing` when none was set.
"""
get_identifier(value::Outage) = value.identifier

"""
Replace the monitored-components set for an [`UnplannedOutage`](@ref) with the contents
of `items`. Accepts any iterable whose elements are `Int` ids or
[`Device`](@ref) (e.g., a `Vector`, a generator, or the iterator returned by
[`get_components`](@ref)). Devices are converted to their ids internally.
Pass an empty iterable (or call [`clear_monitored_components!`](@ref)) to
clear the set.
"""
function set_monitored_components!(value::UnplannedOutage, items)
    # Convert first: a rejected item must not change the outage.
    ids = Set{Int}(_as_id(x) for x in items)
    empty!(value.monitored_components)
    union!(value.monitored_components, ids)
    return value.monitored_components
end

"""
Empty the monitored-components set of an [`UnplannedOutage`](@ref). Returns the (now empty)
underlying set.
"""
function clear_monitored_components!(value::UnplannedOutage)
    empty!(value.monitored_components)
    return value.monitored_components
end

"""
Add an `Int` id or [`Device`](@ref) to the monitored-components set of
an [`Outage`](@ref). Adding an existing id is a no-op.
"""
function add_monitored_component!(value::UnplannedOutage, x::Union{Int, Device})
    push!(value.monitored_components, _as_id(x))
    return value.monitored_components
end

"""
Add every element of `items` (each an `Int` id or [`Device`](@ref)) to
the monitored-components set of an [`UnplannedOutage`](@ref). Accepts any iterable, including
the iterator returned by [`get_components`](@ref). Adding an existing id is a no-op.
"""
function add_monitored_components!(value::UnplannedOutage, items)
    union!(value.monitored_components, Set{Int}(_as_id(x) for x in items))
    return value.monitored_components
end

"""
Remove an `Int` id or [`Device`](@ref) from the monitored-components set
of an [`UnplannedOutage`](@ref). No-op when the entry is not present.
"""
function remove_monitored_component!(value::UnplannedOutage, x::Union{Int, Device})
    delete!(value.monitored_components, _as_id(x))
    return
end

remove_monitored_component!(value::UnplannedOutage, interchange::AreaInterchange) =
    remove_monitored_component!(value, IS.get_id(interchange))

"""
Remove every element of `items` (each an `Int` id or [`Device`](@ref)) from
the monitored-components set of an [`UnplannedOutage`](@ref). Accepts any iterable.
"""
function remove_monitored_components!(value::UnplannedOutage, items)
    for x in items
        remove_monitored_component!(value, x)
    end
    return
end

"""
Attribute that contains information regarding forced outages where the transition probabilities
are modeled with geometric distributions. The outage probabilities and recovery probabilities can be modeled as time
series.

# Arguments
- `mean_time_to_recovery::Float64`: Time elapsed to recovery after a failure, in minutes.
- `outage_transition_probability::Float64`: Characterizes the probability of failure (1 - p) in the geometric distribution.
- `monitored_components::Set{Int}`: ids of devices whose post-contingency state should be modeled when this outage occurs. Empty by default; semantics of an empty set are decided by the downstream consumer.
- `identifier::Union{Nothing, String}`: Optional user-supplied identifier for the outage, such as a name or a block id. `nothing` when not set.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct GeometricDistributionForcedOutage <: UnplannedOutage
    mean_time_to_recovery::Float64
    outage_transition_probability::Float64
    monitored_components::Set{Int}
    identifier::Union{Nothing, String}
    internal::InfrastructureSystemsInternal
end

"""
    GeometricDistributionForcedOutage(; mean_time_to_recovery, outage_transition_probability, monitored_components, identifier, internal)

Construct a [`GeometricDistributionForcedOutage`](@ref).

# Arguments
- `mean_time_to_recovery::Float64`: (default: `0.0`) Time elapsed to recovery after a failure, in minutes.
- `outage_transition_probability::Float64`: (default: `0.0`) Characterizes the probability of failure (1 - p) in the geometric distribution.
- `monitored_components`: (default: `Int[]`) Any iterable of `Int` ids or [`Device`](@ref). Devices are converted to their ids internally; duplicates are collapsed.
- `identifier::Union{Nothing, String}`: (default: `nothing`) Optional user-supplied identifier for the outage, such as a name or a block id.
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function GeometricDistributionForcedOutage(;
    mean_time_to_recovery = 0.0,
    outage_transition_probability = 0.0,
    monitored_components = Int[],
    identifier = nothing,
    internal = InfrastructureSystemsInternal(),
)
    return GeometricDistributionForcedOutage(
        mean_time_to_recovery,
        outage_transition_probability,
        Set{Int}(_as_id(x) for x in monitored_components),
        identifier,
        internal,
    )
end

"""Get [`GeometricDistributionForcedOutage`](@ref) `time_to_recovery`."""
get_mean_time_to_recovery(value::GeometricDistributionForcedOutage) =
    value.mean_time_to_recovery
"""Get [`GeometricDistributionForcedOutage`](@ref) `outage_transition_probability`."""
get_outage_transition_probability(value::GeometricDistributionForcedOutage) =
    value.outage_transition_probability

"""
Attribute that contains information regarding planned outages. A planned outage is not a
contingency, so it has no monitored components.

# Arguments
- `outage_schedule::String`: String name of the time series used for the scheduled outages
- `identifier::Union{Nothing, String}`: Optional user-supplied identifier for the outage, such as a name or a block id. `nothing` when not set.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct PlannedOutage <: Outage
    outage_schedule::String
    identifier::Union{Nothing, String}
    internal::InfrastructureSystemsInternal
end

"""
    PlannedOutage(; outage_schedule, identifier, internal)

Construct a [`PlannedOutage`](@ref).

# Arguments
- `outage_schedule::String`: String name of the time series used for the scheduled outages
- `identifier::Union{Nothing, String}`: (default: `nothing`) Optional user-supplied identifier for the outage, such as a name or a block id.
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function PlannedOutage(;
    outage_schedule,
    identifier = nothing,
    internal = InfrastructureSystemsInternal(),
)
    return PlannedOutage(outage_schedule, identifier, internal)
end

"""Get [`PlannedOutage`](@ref) `outage_schedule`."""
get_outage_schedule(value::PlannedOutage) = value.outage_schedule

"""
Attribute that contains the representation of the status of the component forced outage.
The time series data for fixed outages can be obtained from the simulation of a stochastic process or historical information.

# Arguments
- `outage_status::Float64`: The forced outage status in the model. 1 represents outaged and 0 represents available.
- `monitored_components::Set{Int}`: ids of devices whose post-contingency state should be modeled when this outage occurs. Empty by default; semantics of an empty set are decided by the downstream consumer.
- `identifier::Union{Nothing, String}`: Optional user-supplied identifier for the outage, such as a name or a block id. `nothing` when not set.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct FixedForcedOutage <: UnplannedOutage
    outage_status::Float64
    monitored_components::Set{Int}
    identifier::Union{Nothing, String}
    internal::InfrastructureSystemsInternal
end

"""
    FixedForcedOutage(; outage_status, monitored_components, identifier, internal)

Construct a [`FixedForcedOutage`](@ref).

# Arguments
- `outage_status::Float64`: The forced outage status in the model. 1 represents outaged and 0 represents available.
- `monitored_components`: (default: `Int[]`) Any iterable of `Int` ids or [`Device`](@ref). Devices are converted to their ids internally; duplicates are collapsed.
- `identifier::Union{Nothing, String}`: (default: `nothing`) Optional user-supplied identifier for the outage, such as a name or a block id.
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function FixedForcedOutage(;
    outage_status,
    monitored_components = Int[],
    identifier = nothing,
    internal = InfrastructureSystemsInternal(),
)
    return FixedForcedOutage(
        outage_status,
        Set{Int}(_as_id(x) for x in monitored_components),
        identifier,
        internal,
    )
end

"""Get [`FixedForcedOutage`](@ref) `outage_status`."""
get_outage_status(value::FixedForcedOutage) = value.outage_status
