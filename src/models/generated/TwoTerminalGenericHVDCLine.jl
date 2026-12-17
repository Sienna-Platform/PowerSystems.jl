#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct TwoTerminalGenericHVDCLine <: TwoTerminalHVDC
        name::String
        available::Bool
        active_power_setpoint::Float64
        arc::Arc
        rating::Float64
        reactive_power_limits_from::MinMax
        reactive_power_limits_to::MinMax
        rating_from::Float64
        rating_to::Float64
        loss::Union{AnyLossCurve{LinearCurve}, AnyLossCurve{PiecewiseIncrementalCurve}}
        services::Vector{Service}
        base_power::Float64
        operational_flow_limit::Union{Nothing, OperationalFlowLimit}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A High Voltage DC line, which must be connected to an [`ACBus`](@ref) on each end.

This model is appropriate for operational simulations with a linearized DC power flow approximation with losses proportional to the power flow. For modeling a DC network, see [`TModelHVDCLine`](@ref)

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `active_power_setpoint::Float64`: Scheduled active power transfer from the `from` bus to the `to` bus in MW. It is an input; the solved flows and the loss are outputs
- `arc::Arc`: An [`Arc`](@ref) defining this line `from` a bus `to` another bus
- `rating::Float64`: Transfer rating of the DC line (MVA), independent of the converter ratings at each end, validation range: `(0, nothing)`
- `reactive_power_limits_from::MinMax`: Minimum and maximum reactive power limits to the FROM node (MVAR)
- `reactive_power_limits_to::MinMax`: Minimum and maximum reactive power limits to the TO node (MVAR)
- `rating_from::Float64`: (default: `1e8`) Converter rating in MVA in the `from` bus. The default is large enough that the converter imposes no limit beyond `rating`
- `rating_to::Float64`: (default: `1e8`) Converter rating in MVA in the `to` bus. The default is large enough that the converter imposes no limit beyond `rating`
- `loss::Union{AnyLossCurve{LinearCurve}, AnyLossCurve{PiecewiseIncrementalCurve}}`: (default: `LossCurve(LinearCurve(0.0), NaturalUnit())`) Loss model coefficients. It accepts a linear model with a constant loss (MW) and a proportional loss rate (MW of loss per MW of flow). It also accepts a Piecewise loss, with N segments to specify different proportional losses for different segments.
- `services::Vector{Service}`: (default: `Device[]`) Services that this device contributes to
- `base_power::Float64`: (default: `100.0`) System base power for per-unitization of this component's per-unit fields, recorded per component in lieu of a system-level table (MVA), validation range: `(0.0001, nothing)`
- `operational_flow_limit::Union{Nothing, OperationalFlowLimit}`: (default: `nothing`) Operator-set minimum and maximum flow (MW) in each direction, `from_to` and `to_from`, applied in addition to `rating`. `nothing` means no operational limit
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct TwoTerminalGenericHVDCLine <: TwoTerminalHVDC
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations"
    available::Bool
    "Scheduled active power transfer from the `from` bus to the `to` bus in MW. It is an input; the solved flows and the loss are outputs"
    active_power_setpoint::Float64
    "An [`Arc`](@ref) defining this line `from` a bus `to` another bus"
    arc::Arc
    "Transfer rating of the DC line (MVA), independent of the converter ratings at each end"
    rating::Float64
    "Minimum and maximum reactive power limits to the FROM node (MVAR)"
    reactive_power_limits_from::MinMax
    "Minimum and maximum reactive power limits to the TO node (MVAR)"
    reactive_power_limits_to::MinMax
    "Converter rating in MVA in the `from` bus. The default is large enough that the converter imposes no limit beyond `rating`"
    rating_from::Float64
    "Converter rating in MVA in the `to` bus. The default is large enough that the converter imposes no limit beyond `rating`"
    rating_to::Float64
    "Loss model coefficients. It accepts a linear model with a constant loss (MW) and a proportional loss rate (MW of loss per MW of flow). It also accepts a Piecewise loss, with N segments to specify different proportional losses for different segments."
    loss::Union{AnyLossCurve{LinearCurve}, AnyLossCurve{PiecewiseIncrementalCurve}}
    "Services that this device contributes to"
    services::Vector{Service}
    "System base power for per-unitization of this component's per-unit fields, recorded per component in lieu of a system-level table (MVA)"
    base_power::Float64
    "Operator-set minimum and maximum flow (MW) in each direction, `from_to` and `to_from`, applied in addition to `rating`. `nothing` means no operational limit"
    operational_flow_limit::Union{Nothing, OperationalFlowLimit}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function TwoTerminalGenericHVDCLine(name, available, active_power_setpoint, arc, rating, reactive_power_limits_from, reactive_power_limits_to, rating_from=1e8, rating_to=1e8, loss=LossCurve(LinearCurve(0.0), NaturalUnit()), services=Device[], base_power=100.0, operational_flow_limit=nothing, ext=Dict{String, Any}(), )
    TwoTerminalGenericHVDCLine(name, available, active_power_setpoint, arc, rating, reactive_power_limits_from, reactive_power_limits_to, rating_from, rating_to, loss, services, base_power, operational_flow_limit, ext, InfrastructureSystemsInternal(), )
end

function TwoTerminalGenericHVDCLine(; name, available, active_power_setpoint, arc, rating, reactive_power_limits_from, reactive_power_limits_to, rating_from=1e8, rating_to=1e8, loss=LossCurve(LinearCurve(0.0), NaturalUnit()), services=Device[], base_power=100.0, operational_flow_limit=nothing, ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = TwoTerminalGenericHVDCLine(name, available, _placeholder(active_power_setpoint), arc, _placeholder(rating), _placeholder(reactive_power_limits_from), _placeholder(reactive_power_limits_to), _placeholder(rating_from), _placeholder(rating_to), loss, services, base_power, _placeholder(operational_flow_limit), ext, internal, )
    set_active_power_setpoint!(value, _tag(active_power_setpoint, input_basis, Val(:mw)))
    set_rating!(value, _tag(rating, input_basis, Val(:mva)))
    set_reactive_power_limits_from!(value, _tag(reactive_power_limits_from, input_basis, Val(:mvar)))
    set_reactive_power_limits_to!(value, _tag(reactive_power_limits_to, input_basis, Val(:mvar)))
    set_rating_from!(value, _tag(rating_from, input_basis, Val(:mva)))
    set_rating_to!(value, _tag(rating_to, input_basis, Val(:mva)))
    set_operational_flow_limit!(value, _tag(operational_flow_limit, input_basis, Val(:mw)))
    return value
end
_takes_input_basis(::Type{<:TwoTerminalGenericHVDCLine}) = true

# Constructor for demo purposes; non-functional.
function TwoTerminalGenericHVDCLine(::Nothing)
    TwoTerminalGenericHVDCLine(;
        name="init",
        available=false,
        active_power_setpoint=0.0,
        arc=Arc(ACBus(nothing), ACBus(nothing)),
        rating=0.0,
        reactive_power_limits_from=(min=0.0, max=0.0),
        reactive_power_limits_to=(min=0.0, max=0.0),
        rating_from=0.0,
        rating_to=0.0,
        loss=LossCurve(LinearCurve(0.0), NaturalUnit()),
        services=Device[],
        base_power=100.0,
        operational_flow_limit=nothing,
        ext=Dict{String, Any}(),
        input_basis=u"CU",
    )
end

"""Get [`TwoTerminalGenericHVDCLine`](@ref) `name`."""
get_name(value::TwoTerminalGenericHVDCLine) = value.name
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `available`."""
get_available(value::TwoTerminalGenericHVDCLine) = value.available
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `active_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_setpoint_unitful`](@ref)."""
get_active_power_setpoint(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_setpoint), Val(:mw), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `active_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_setpoint`](@ref)."""
get_active_power_setpoint_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:active_power_setpoint), Val(:mw), units)
get_active_power_setpoint(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_active_power_setpoint, value, :active_power_setpoint, Val(:mw))
get_active_power_setpoint_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_active_power_setpoint_unitful, value, :active_power_setpoint, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `arc`."""
get_arc(value::TwoTerminalGenericHVDCLine) = value.arc
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `rating` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_rating_unitful`](@ref)."""
get_rating(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:rating), Val(:mva), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `rating` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_rating`](@ref)."""
get_rating_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:rating), Val(:mva), units)
get_rating(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_rating, value, :rating, Val(:mva))
get_rating_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_rating_unitful, value, :rating, Val(:mva))
InfrastructureSystems.display_units_arg(::typeof(get_rating), ::Type{TwoTerminalGenericHVDCLine}) = u"CU"
InfrastructureSystems.display_units_arg(::typeof(get_rating_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"CU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `reactive_power_limits_from` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_limits_from_unitful`](@ref)."""
get_reactive_power_limits_from(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_limits_from), Val(:mvar), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `reactive_power_limits_from` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_limits_from`](@ref)."""
get_reactive_power_limits_from_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:reactive_power_limits_from), Val(:mvar), units)
get_reactive_power_limits_from(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_reactive_power_limits_from, value, :reactive_power_limits_from, Val(:mvar))
get_reactive_power_limits_from_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_reactive_power_limits_from_unitful, value, :reactive_power_limits_from, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_from), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_from_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `reactive_power_limits_to` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_limits_to_unitful`](@ref)."""
get_reactive_power_limits_to(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_limits_to), Val(:mvar), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `reactive_power_limits_to` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_limits_to`](@ref)."""
get_reactive_power_limits_to_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:reactive_power_limits_to), Val(:mvar), units)
get_reactive_power_limits_to(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_reactive_power_limits_to, value, :reactive_power_limits_to, Val(:mvar))
get_reactive_power_limits_to_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_reactive_power_limits_to_unitful, value, :reactive_power_limits_to, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_to), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_to_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `rating_from` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_rating_from_unitful`](@ref)."""
get_rating_from(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:rating_from), Val(:mva), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `rating_from` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_rating_from`](@ref)."""
get_rating_from_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:rating_from), Val(:mva), units)
get_rating_from(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_rating_from, value, :rating_from, Val(:mva))
get_rating_from_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_rating_from_unitful, value, :rating_from, Val(:mva))
InfrastructureSystems.display_units_arg(::typeof(get_rating_from), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_rating_from_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `rating_to` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_rating_to_unitful`](@ref)."""
get_rating_to(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:rating_to), Val(:mva), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `rating_to` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_rating_to`](@ref)."""
get_rating_to_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:rating_to), Val(:mva), units)
get_rating_to(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_rating_to, value, :rating_to, Val(:mva))
get_rating_to_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_rating_to_unitful, value, :rating_to, Val(:mva))
InfrastructureSystems.display_units_arg(::typeof(get_rating_to), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_rating_to_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `loss`."""
get_loss(value::TwoTerminalGenericHVDCLine) = value.loss
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `services`."""
get_services(value::TwoTerminalGenericHVDCLine) = value.services

_get_base_power(value::TwoTerminalGenericHVDCLine) = value.base_power
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `operational_flow_limit` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_operational_flow_limit_unitful`](@ref)."""
get_operational_flow_limit(value::TwoTerminalGenericHVDCLine, units) = InfrastructureSystems._strip_units(get_value(value, Val(:operational_flow_limit), Val(:mw), units))
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `operational_flow_limit` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_operational_flow_limit`](@ref)."""
get_operational_flow_limit_unitful(value::TwoTerminalGenericHVDCLine, units) = get_value(value, Val(:operational_flow_limit), Val(:mw), units)
get_operational_flow_limit(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_operational_flow_limit, value, :operational_flow_limit, Val(:mw))
get_operational_flow_limit_unitful(value::TwoTerminalGenericHVDCLine) = _units_arg_required(get_operational_flow_limit_unitful, value, :operational_flow_limit, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_operational_flow_limit), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_operational_flow_limit_unitful), ::Type{TwoTerminalGenericHVDCLine}) = u"SU"
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `ext`."""
get_ext(value::TwoTerminalGenericHVDCLine) = value.ext
"""Get [`TwoTerminalGenericHVDCLine`](@ref) `internal`."""
get_internal(value::TwoTerminalGenericHVDCLine) = value.internal

"""Set [`TwoTerminalGenericHVDCLine`](@ref) `available`."""
set_available!(value::TwoTerminalGenericHVDCLine, val) = value.available = val
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `active_power_setpoint`."""
set_active_power_setpoint!(value::TwoTerminalGenericHVDCLine, val) = value.active_power_setpoint = set_value(value, Val(:active_power_setpoint), val, Val(:mw))
set_active_power_setpoint!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_active_power_setpoint!, value, :active_power_setpoint, Val(:mw), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `arc`."""
set_arc!(value::TwoTerminalGenericHVDCLine, val) = value.arc = val
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `rating`."""
set_rating!(value::TwoTerminalGenericHVDCLine, val) = value.rating = set_value(value, Val(:rating), val, Val(:mva))
set_rating!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_rating!, value, :rating, Val(:mva), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `reactive_power_limits_from`."""
set_reactive_power_limits_from!(value::TwoTerminalGenericHVDCLine, val) = value.reactive_power_limits_from = set_value(value, Val(:reactive_power_limits_from), val, Val(:mvar))
set_reactive_power_limits_from!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_limits_from!, value, :reactive_power_limits_from, Val(:mvar), val)
set_reactive_power_limits_from!(value::TwoTerminalGenericHVDCLine, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_reactive_power_limits_from!, value, :reactive_power_limits_from, Val(:mvar), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `reactive_power_limits_to`."""
set_reactive_power_limits_to!(value::TwoTerminalGenericHVDCLine, val) = value.reactive_power_limits_to = set_value(value, Val(:reactive_power_limits_to), val, Val(:mvar))
set_reactive_power_limits_to!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_limits_to!, value, :reactive_power_limits_to, Val(:mvar), val)
set_reactive_power_limits_to!(value::TwoTerminalGenericHVDCLine, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_reactive_power_limits_to!, value, :reactive_power_limits_to, Val(:mvar), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `rating_from`."""
set_rating_from!(value::TwoTerminalGenericHVDCLine, val) = value.rating_from = set_value(value, Val(:rating_from), val, Val(:mva))
set_rating_from!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_rating_from!, value, :rating_from, Val(:mva), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `rating_to`."""
set_rating_to!(value::TwoTerminalGenericHVDCLine, val) = value.rating_to = set_value(value, Val(:rating_to), val, Val(:mva))
set_rating_to!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_rating_to!, value, :rating_to, Val(:mva), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `loss`."""
set_loss!(value::TwoTerminalGenericHVDCLine, val) = value.loss = val
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `services`."""
set_services!(value::TwoTerminalGenericHVDCLine, val) = value.services = val
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `operational_flow_limit`."""
set_operational_flow_limit!(value::TwoTerminalGenericHVDCLine, val) = value.operational_flow_limit = set_value(value, Val(:operational_flow_limit), val, Val(:mw))
set_operational_flow_limit!(value::TwoTerminalGenericHVDCLine, val::_UntaggedNumber) = _units_tag_required(set_operational_flow_limit!, value, :operational_flow_limit, Val(:mw), val)
"""Set [`TwoTerminalGenericHVDCLine`](@ref) `ext`."""
set_ext!(value::TwoTerminalGenericHVDCLine, val) = value.ext = val
