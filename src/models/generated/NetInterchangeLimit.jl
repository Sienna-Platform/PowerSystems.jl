#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct NetInterchangeLimit <: OperationalPolicy
        name::String
        available::Bool
        active_power_flow_limits::MinMax
        areas::Vector{Area}
        base_power::Float64
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A limit on the net active power interchange of a group of [`Areas`](@ref Area): the total export of the group minus its total import. An exchange between two areas of the group does not count

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `active_power_flow_limits::MinMax`: Minimum and maximum net active power export of the group (MW). Positive means the group exports power, so an import limit is a negative minimum. Use `min = -Inf` or `max = Inf` for no limit on that side
- `areas::Vector{Area}`: Areas in the group. The policy owns this list
- `base_power::Float64`: (default: `100.0`) System base power for per-unitization of this component's per-unit fields, recorded per component in lieu of a system-level table (MVA), validation range: `(0.0001, nothing)`
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct NetInterchangeLimit <: OperationalPolicy
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations"
    available::Bool
    "Minimum and maximum net active power export of the group (MW). Positive means the group exports power, so an import limit is a negative minimum. Use `min = -Inf` or `max = Inf` for no limit on that side"
    active_power_flow_limits::MinMax
    "Areas in the group. The policy owns this list"
    areas::Vector{Area}
    "System base power for per-unitization of this component's per-unit fields, recorded per component in lieu of a system-level table (MVA)"
    base_power::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function NetInterchangeLimit(name, available, active_power_flow_limits, areas, base_power=100.0, ext=Dict{String, Any}(), )
    NetInterchangeLimit(name, available, active_power_flow_limits, areas, base_power, ext, InfrastructureSystemsInternal(), )
end

function NetInterchangeLimit(; name, available, active_power_flow_limits, areas, base_power=100.0, ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = NetInterchangeLimit(name, available, _placeholder(active_power_flow_limits), areas, base_power, ext, internal, )
    set_active_power_flow_limits!(value, _tag(active_power_flow_limits, input_basis, Val(:mw)))
    return value
end
_takes_input_basis(::Type{<:NetInterchangeLimit}) = true

# Constructor for demo purposes; non-functional.
function NetInterchangeLimit(::Nothing)
    NetInterchangeLimit(;
        name="init",
        available=false,
        active_power_flow_limits=(min=0.0, max=0.0),
        areas=Area[],
        base_power=100.0,
        ext=Dict{String, Any}(),
        input_basis=u"CU",
    )
end

"""Get [`NetInterchangeLimit`](@ref) `name`."""
get_name(value::NetInterchangeLimit) = value.name
"""Get [`NetInterchangeLimit`](@ref) `available`."""
get_available(value::NetInterchangeLimit) = value.available
"""Get [`NetInterchangeLimit`](@ref) `active_power_flow_limits` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_flow_limits_unitful`](@ref)."""
get_active_power_flow_limits(value::NetInterchangeLimit, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_flow_limits), Val(:mw), units))
"""Get [`NetInterchangeLimit`](@ref) `active_power_flow_limits` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_flow_limits`](@ref)."""
get_active_power_flow_limits_unitful(value::NetInterchangeLimit, units) = get_value(value, Val(:active_power_flow_limits), Val(:mw), units)
get_active_power_flow_limits(value::NetInterchangeLimit) = _units_arg_required(get_active_power_flow_limits, value, :active_power_flow_limits, Val(:mw))
get_active_power_flow_limits_unitful(value::NetInterchangeLimit) = _units_arg_required(get_active_power_flow_limits_unitful, value, :active_power_flow_limits, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_flow_limits), ::Type{NetInterchangeLimit}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_flow_limits_unitful), ::Type{NetInterchangeLimit}) = u"SU"
"""Get [`NetInterchangeLimit`](@ref) `areas`."""
get_areas(value::NetInterchangeLimit) = value.areas

_get_base_power(value::NetInterchangeLimit) = value.base_power
"""Get [`NetInterchangeLimit`](@ref) `ext`."""
get_ext(value::NetInterchangeLimit) = value.ext
"""Get [`NetInterchangeLimit`](@ref) `internal`."""
get_internal(value::NetInterchangeLimit) = value.internal

"""Set [`NetInterchangeLimit`](@ref) `available`."""
set_available!(value::NetInterchangeLimit, val) = value.available = val
"""Set [`NetInterchangeLimit`](@ref) `active_power_flow_limits`."""
set_active_power_flow_limits!(value::NetInterchangeLimit, val) = value.active_power_flow_limits = set_value(value, Val(:active_power_flow_limits), val, Val(:mw))
set_active_power_flow_limits!(value::NetInterchangeLimit, val::_UntaggedNumber) = _units_tag_required(set_active_power_flow_limits!, value, :active_power_flow_limits, Val(:mw), val)
set_active_power_flow_limits!(value::NetInterchangeLimit, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_active_power_flow_limits!, value, :active_power_flow_limits, Val(:mw), val)
"""Set [`NetInterchangeLimit`](@ref) `areas`."""
set_areas!(value::NetInterchangeLimit, val) = value.areas = val
"""Set [`NetInterchangeLimit`](@ref) `ext`."""
set_ext!(value::NetInterchangeLimit, val) = value.ext = val
