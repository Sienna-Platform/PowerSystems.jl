#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct RenewableNonDispatch <: RenewableGen
        name::String
        available::Bool
        bus::ACBus
        active_power_setpoint::Union{Nothing, Float64}
        reactive_power_setpoint::Union{Nothing, Float64}
        rating::Float64
        prime_mover_type::PrimeMovers.Value
        power_factor_setpoint::Union{Nothing, Float64}
        base_power::Float64
        services::Vector{Service}
        dynamic_injector::Union{Nothing, DynamicInjection}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A non-dispatchable (i.e., non-curtailable or must-take) renewable generator.

Its output is equal to its [`max_active_power` time series](@ref ts_data) by default. Example use: an aggregation of behind-the-meter distributed energy resources like rooftop solar. For curtailable or downward dispatachable generation, see [`RenewableDispatch`](@ref).

Renewable generators do not have a `max_active_power` parameter, which is instead calculated when calling [`get_max_active_power()`](@ref get_max_active_power(d::T) where {T <: RenewableGen})

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `bus::ACBus`: Bus that this component is connected to
- `active_power_setpoint::Union{Nothing, Float64}`: Active power dispatch setpoint. `nothing` when the source gives no setpoint. In MW for power flow and production cost modeling alike; it is an input, not a solved value
- `reactive_power_setpoint::Union{Nothing, Float64}`: Reactive power setpoint of the device. `nothing` when the source gives no setpoint. It is an input, not a solved value
- `rating::Float64`: Maximum AC side output power rating of the unit. Stored in per unit of the device and not to be confused with base_power, validation range: `(0, nothing)`
- `prime_mover_type::PrimeMovers.Value`: Prime mover technology according to EIA 923. Options are listed [here](@ref pm_list)
- `power_factor_setpoint::Union{Nothing, Float64}`: Power factor setpoint of the unit, in [0, 1]. `nothing` when the source gives no setpoint, validation range: `(0, 1)`
- `base_power::Float64`: Base power of the unit (MVA) for [per unitization](@ref per_unit), validation range: `(0.0001, nothing)`
- `services::Vector{Service}`: (default: `Device[]`) Services that this device contributes to
- `dynamic_injector::Union{Nothing, DynamicInjection}`: (default: `nothing`) corresponding dynamic injection device
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct RenewableNonDispatch <: RenewableGen
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations"
    available::Bool
    "Bus that this component is connected to"
    bus::ACBus
    "Active power dispatch setpoint. `nothing` when the source gives no setpoint. In MW for power flow and production cost modeling alike; it is an input, not a solved value"
    active_power_setpoint::Union{Nothing, Float64}
    "Reactive power setpoint of the device. `nothing` when the source gives no setpoint. It is an input, not a solved value"
    reactive_power_setpoint::Union{Nothing, Float64}
    "Maximum AC side output power rating of the unit. Stored in per unit of the device and not to be confused with base_power"
    rating::Float64
    "Prime mover technology according to EIA 923. Options are listed [here](@ref pm_list)"
    prime_mover_type::PrimeMovers.Value
    "Power factor setpoint of the unit, in [0, 1]. `nothing` when the source gives no setpoint"
    power_factor_setpoint::Union{Nothing, Float64}
    "Base power of the unit (MVA) for [per unitization](@ref per_unit)"
    base_power::Float64
    "Services that this device contributes to"
    services::Vector{Service}
    "corresponding dynamic injection device"
    dynamic_injector::Union{Nothing, DynamicInjection}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function RenewableNonDispatch(name, available, bus, active_power_setpoint, reactive_power_setpoint, rating, prime_mover_type, power_factor_setpoint, base_power, services=Device[], dynamic_injector=nothing, ext=Dict{String, Any}(), )
    RenewableNonDispatch(name, available, bus, active_power_setpoint, reactive_power_setpoint, rating, prime_mover_type, power_factor_setpoint, base_power, services, dynamic_injector, ext, InfrastructureSystemsInternal(), )
end

function RenewableNonDispatch(; name, available, bus, active_power_setpoint, reactive_power_setpoint, rating, prime_mover_type, power_factor_setpoint, base_power, services=Device[], dynamic_injector=nothing, ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = RenewableNonDispatch(name, available, bus, _placeholder(active_power_setpoint), _placeholder(reactive_power_setpoint), _placeholder(rating), prime_mover_type, power_factor_setpoint, base_power, services, dynamic_injector, ext, internal, )
    set_active_power_setpoint!(value, _tag(active_power_setpoint, input_basis, Val(:mw)))
    set_reactive_power_setpoint!(value, _tag(reactive_power_setpoint, input_basis, Val(:mvar)))
    set_rating!(value, _tag(rating, input_basis, Val(:mva)))
    return value
end
_takes_input_basis(::Type{<:RenewableNonDispatch}) = true

# Constructor for demo purposes; non-functional.
function RenewableNonDispatch(::Nothing)
    RenewableNonDispatch(;
        name="init",
        available=false,
        bus=ACBus(nothing),
        active_power_setpoint=nothing,
        reactive_power_setpoint=nothing,
        rating=0.0,
        prime_mover_type=PrimeMovers.OT,
        power_factor_setpoint=nothing,
        base_power=100.0,
        services=Device[],
        dynamic_injector=nothing,
        ext=Dict{String, Any}(),
        input_basis=u"CU",
    )
end

"""Get [`RenewableNonDispatch`](@ref) `name`."""
get_name(value::RenewableNonDispatch) = value.name
"""Get [`RenewableNonDispatch`](@ref) `available`."""
get_available(value::RenewableNonDispatch) = value.available
"""Get [`RenewableNonDispatch`](@ref) `bus`."""
get_bus(value::RenewableNonDispatch) = value.bus
"""Get [`RenewableNonDispatch`](@ref) `active_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_setpoint_unitful`](@ref)."""
get_active_power_setpoint(value::RenewableNonDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_setpoint), Val(:mw), units))
"""Get [`RenewableNonDispatch`](@ref) `active_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_setpoint`](@ref)."""
get_active_power_setpoint_unitful(value::RenewableNonDispatch, units) = get_value(value, Val(:active_power_setpoint), Val(:mw), units)
get_active_power_setpoint(value::RenewableNonDispatch) = _units_arg_required(get_active_power_setpoint, value, :active_power_setpoint, Val(:mw))
get_active_power_setpoint_unitful(value::RenewableNonDispatch) = _units_arg_required(get_active_power_setpoint_unitful, value, :active_power_setpoint, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint), ::Type{RenewableNonDispatch}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint_unitful), ::Type{RenewableNonDispatch}) = u"SU"
"""Get [`RenewableNonDispatch`](@ref) `reactive_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_setpoint_unitful`](@ref)."""
get_reactive_power_setpoint(value::RenewableNonDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units))
"""Get [`RenewableNonDispatch`](@ref) `reactive_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_setpoint`](@ref)."""
get_reactive_power_setpoint_unitful(value::RenewableNonDispatch, units) = get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units)
get_reactive_power_setpoint(value::RenewableNonDispatch) = _units_arg_required(get_reactive_power_setpoint, value, :reactive_power_setpoint, Val(:mvar))
get_reactive_power_setpoint_unitful(value::RenewableNonDispatch) = _units_arg_required(get_reactive_power_setpoint_unitful, value, :reactive_power_setpoint, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint), ::Type{RenewableNonDispatch}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint_unitful), ::Type{RenewableNonDispatch}) = u"SU"
"""Get [`RenewableNonDispatch`](@ref) `rating` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_rating_unitful`](@ref)."""
get_rating(value::RenewableNonDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:rating), Val(:mva), units))
"""Get [`RenewableNonDispatch`](@ref) `rating` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_rating`](@ref)."""
get_rating_unitful(value::RenewableNonDispatch, units) = get_value(value, Val(:rating), Val(:mva), units)
get_rating(value::RenewableNonDispatch) = _units_arg_required(get_rating, value, :rating, Val(:mva))
get_rating_unitful(value::RenewableNonDispatch) = _units_arg_required(get_rating_unitful, value, :rating, Val(:mva))
InfrastructureSystems.display_units_arg(::typeof(get_rating), ::Type{RenewableNonDispatch}) = u"CU"
InfrastructureSystems.display_units_arg(::typeof(get_rating_unitful), ::Type{RenewableNonDispatch}) = u"CU"
"""Get [`RenewableNonDispatch`](@ref) `prime_mover_type`."""
get_prime_mover_type(value::RenewableNonDispatch) = value.prime_mover_type
"""Get [`RenewableNonDispatch`](@ref) `power_factor_setpoint`."""
get_power_factor_setpoint(value::RenewableNonDispatch) = value.power_factor_setpoint

_get_base_power(value::RenewableNonDispatch) = value.base_power
"""Get [`RenewableNonDispatch`](@ref) `services`."""
get_services(value::RenewableNonDispatch) = value.services
"""Get [`RenewableNonDispatch`](@ref) `dynamic_injector`."""
get_dynamic_injector(value::RenewableNonDispatch) = value.dynamic_injector
"""Get [`RenewableNonDispatch`](@ref) `ext`."""
get_ext(value::RenewableNonDispatch) = value.ext
"""Get [`RenewableNonDispatch`](@ref) `internal`."""
get_internal(value::RenewableNonDispatch) = value.internal

"""Set [`RenewableNonDispatch`](@ref) `available`."""
set_available!(value::RenewableNonDispatch, val) = value.available = val
"""Set [`RenewableNonDispatch`](@ref) `bus`."""
set_bus!(value::RenewableNonDispatch, val) = value.bus = val
"""Set [`RenewableNonDispatch`](@ref) `active_power_setpoint`."""
set_active_power_setpoint!(value::RenewableNonDispatch, val) = value.active_power_setpoint = set_value(value, Val(:active_power_setpoint), val, Val(:mw))
set_active_power_setpoint!(value::RenewableNonDispatch, val::_UntaggedNumber) = _units_tag_required(set_active_power_setpoint!, value, :active_power_setpoint, Val(:mw), val)
"""Set [`RenewableNonDispatch`](@ref) `reactive_power_setpoint`."""
set_reactive_power_setpoint!(value::RenewableNonDispatch, val) = value.reactive_power_setpoint = set_value(value, Val(:reactive_power_setpoint), val, Val(:mvar))
set_reactive_power_setpoint!(value::RenewableNonDispatch, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_setpoint!, value, :reactive_power_setpoint, Val(:mvar), val)
"""Set [`RenewableNonDispatch`](@ref) `rating`."""
set_rating!(value::RenewableNonDispatch, val) = value.rating = set_value(value, Val(:rating), val, Val(:mva))
set_rating!(value::RenewableNonDispatch, val::_UntaggedNumber) = _units_tag_required(set_rating!, value, :rating, Val(:mva), val)
"""Set [`RenewableNonDispatch`](@ref) `prime_mover_type`."""
set_prime_mover_type!(value::RenewableNonDispatch, val) = value.prime_mover_type = val
"""Set [`RenewableNonDispatch`](@ref) `power_factor_setpoint`."""
set_power_factor_setpoint!(value::RenewableNonDispatch, val) = value.power_factor_setpoint = val
"""Set [`RenewableNonDispatch`](@ref) `services`."""
set_services!(value::RenewableNonDispatch, val) = value.services = val
"""Set [`RenewableNonDispatch`](@ref) `ext`."""
set_ext!(value::RenewableNonDispatch, val) = value.ext = val


function from_openapi(po::PO.RenewableNonDispatch, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return RenewableNonDispatch(;
        name = po.name,
        available = po.available,
        bus = resolve_ref(refs, po.bus, ACBus),
        active_power_setpoint = _or_default(po.active_power_setpoint, nothing),
        reactive_power_setpoint = _or_default(po.reactive_power_setpoint, nothing),
        rating = po.rating,
        prime_mover_type = PrimeMovers.Value(po.prime_mover_type.value),
        power_factor_setpoint = _or_default(po.power_factor_setpoint, nothing),
        base_power = po.base_power,
        input_basis = u"CU",
    )
end

function from_openapi(po::PO.RenewableNonDispatch, refs::OpenAPIRefs, ::NaturalUnit)
    return RenewableNonDispatch(;
        name = po.name,
        available = po.available,
        bus = resolve_ref(refs, po.bus, ACBus),
        active_power_setpoint = _or_default(po.active_power_setpoint, nothing, (/), po.base_power),
        reactive_power_setpoint = _or_default(po.reactive_power_setpoint, nothing, (/), po.base_power),
        rating = po.rating / po.base_power,
        prime_mover_type = PrimeMovers.Value(po.prime_mover_type.value),
        power_factor_setpoint = _or_default(po.power_factor_setpoint, nothing),
        base_power = po.base_power,
        input_basis = u"CU",
    )
end

function from_openapi(po::PO.RenewableNonDispatch, refs::OpenAPIRefs)
    return from_openapi(po, refs, _power_units_marker("RenewableNonDispatch", po.id, po.power_units))
end

function to_openapi(value::RenewableNonDispatch, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return PO.RenewableNonDispatch(;
        id = component_id(refs, value),
        name = get_name(value),
        available = get_available(value),
        bus = component_id(refs, get_bus(value)),
        active_power_setpoint = get_active_power_setpoint(value, u"CU"),
        reactive_power_setpoint = get_reactive_power_setpoint(value, u"CU"),
        rating = get_rating(value, u"CU"),
        prime_mover_type = PO.PrimeMovers(string(get_prime_mover_type(value))),
        power_factor_setpoint = get_power_factor_setpoint(value),
        base_power = _get_base_power(value),
        power_units = _power_units_string(CU),
    )
end

function to_openapi(value::RenewableNonDispatch, refs::OpenAPIRefs, ::NaturalUnit)
    return PO.RenewableNonDispatch(;
        id = component_id(refs, value),
        name = get_name(value),
        available = get_available(value),
        bus = component_id(refs, get_bus(value)),
        active_power_setpoint = _scale_nullable_po(get_active_power_setpoint(value, u"CU"), _get_base_power(value)),
        reactive_power_setpoint = _scale_nullable_po(get_reactive_power_setpoint(value, u"CU"), _get_base_power(value)),
        rating = get_rating(value, u"CU") * _get_base_power(value),
        prime_mover_type = PO.PrimeMovers(string(get_prime_mover_type(value))),
        power_factor_setpoint = get_power_factor_setpoint(value),
        base_power = _get_base_power(value),
        power_units = _power_units_string(NU),
    )
end
