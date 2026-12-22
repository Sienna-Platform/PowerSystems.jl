#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct TransmissionInterface <: OperationalPolicy
        name::String
        available::Bool
        active_power_flow_limits::MinMax
        branches::Vector{Branch}
        direction_mapping::Dict{Int, Int}
        base_power::Float64
        internal::InfrastructureSystemsInternal
    end

A collection of branches that make up an interface or corridor for the transfer of power, such as between different [`Areas`](@ref Area) or [`LoadZones`](@ref LoadZone).

The interface can be used to constrain the power flow across it

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `active_power_flow_limits::MinMax`: Minimum and maximum active power flow limits on the interface (MW)
- `branches::Vector{Branch}`: (default: `Branch[]`) Member branches of the interface. The interface owns this list
- `direction_mapping::Dict{Int, Int}`: (default: `Dict{Int, Int}()`) Direction of flow (1 or -1) of each member branch, keyed by the component id of the branch, relative to the flow of the interface. A member branch that is not in this dictionary counts as 1
- `base_power::Float64`: (default: `100.0`) System base power for per-unitization of this component's per-unit fields, recorded per component in lieu of a system-level table (MVA), validation range: `(0.0001, nothing)`
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct TransmissionInterface <: OperationalPolicy
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations"
    available::Bool
    "Minimum and maximum active power flow limits on the interface (MW)"
    active_power_flow_limits::MinMax
    "Member branches of the interface. The interface owns this list"
    branches::Vector{Branch}
    "Direction of flow (1 or -1) of each member branch, keyed by the component id of the branch, relative to the flow of the interface. A member branch that is not in this dictionary counts as 1"
    direction_mapping::Dict{Int, Int}
    "System base power for per-unitization of this component's per-unit fields, recorded per component in lieu of a system-level table (MVA)"
    base_power::Float64
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function TransmissionInterface(name, available, active_power_flow_limits, branches=Branch[], direction_mapping=Dict{Int, Int}(), base_power=100.0, )
    TransmissionInterface(name, available, active_power_flow_limits, branches, direction_mapping, base_power, InfrastructureSystemsInternal(), )
end

function TransmissionInterface(; name, available, active_power_flow_limits, branches=Branch[], direction_mapping=Dict{Int, Int}(), base_power=100.0, internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = TransmissionInterface(name, available, _placeholder(active_power_flow_limits), branches, direction_mapping, base_power, internal, )
    set_active_power_flow_limits!(value, _tag(active_power_flow_limits, input_basis, Val(:mw)))
    return value
end
_takes_input_basis(::Type{<:TransmissionInterface}) = true

# Constructor for demo purposes; non-functional.
function TransmissionInterface(::Nothing)
    TransmissionInterface(;
        name="init",
        available=false,
        active_power_flow_limits=(min=0.0, max=0.0),
        branches=Branch[],
        direction_mapping=Dict{Int, Int}(),
        base_power=100.0,
        input_basis=u"CU",
    )
end

"""Get [`TransmissionInterface`](@ref) `name`."""
get_name(value::TransmissionInterface) = value.name
"""Get [`TransmissionInterface`](@ref) `available`."""
get_available(value::TransmissionInterface) = value.available
"""Get [`TransmissionInterface`](@ref) `active_power_flow_limits` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_flow_limits_unitful`](@ref)."""
get_active_power_flow_limits(value::TransmissionInterface, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_flow_limits), Val(:mw), units))
"""Get [`TransmissionInterface`](@ref) `active_power_flow_limits` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_flow_limits`](@ref)."""
get_active_power_flow_limits_unitful(value::TransmissionInterface, units) = get_value(value, Val(:active_power_flow_limits), Val(:mw), units)
get_active_power_flow_limits(value::TransmissionInterface) = _units_arg_required(get_active_power_flow_limits, value, :active_power_flow_limits, Val(:mw))
get_active_power_flow_limits_unitful(value::TransmissionInterface) = _units_arg_required(get_active_power_flow_limits_unitful, value, :active_power_flow_limits, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_flow_limits), ::Type{TransmissionInterface}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_flow_limits_unitful), ::Type{TransmissionInterface}) = u"SU"
"""Get [`TransmissionInterface`](@ref) `branches`."""
get_branches(value::TransmissionInterface) = value.branches
"""Get [`TransmissionInterface`](@ref) `direction_mapping`."""
get_direction_mapping(value::TransmissionInterface) = value.direction_mapping

_get_base_power(value::TransmissionInterface) = value.base_power
"""Get [`TransmissionInterface`](@ref) `internal`."""
get_internal(value::TransmissionInterface) = value.internal

"""Set [`TransmissionInterface`](@ref) `available`."""
set_available!(value::TransmissionInterface, val) = value.available = val
"""Set [`TransmissionInterface`](@ref) `active_power_flow_limits`."""
set_active_power_flow_limits!(value::TransmissionInterface, val) = value.active_power_flow_limits = set_value(value, Val(:active_power_flow_limits), val, Val(:mw))
set_active_power_flow_limits!(value::TransmissionInterface, val::_UntaggedNumber) = _units_tag_required(set_active_power_flow_limits!, value, :active_power_flow_limits, Val(:mw), val)
set_active_power_flow_limits!(value::TransmissionInterface, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_active_power_flow_limits!, value, :active_power_flow_limits, Val(:mw), val)
"""Set [`TransmissionInterface`](@ref) `branches`."""
set_branches!(value::TransmissionInterface, val) = value.branches = val
"""Set [`TransmissionInterface`](@ref) `direction_mapping`."""
set_direction_mapping!(value::TransmissionInterface, val) = value.direction_mapping = val
