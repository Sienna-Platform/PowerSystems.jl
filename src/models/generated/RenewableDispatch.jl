#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct RenewableDispatch <: RenewableGen
        name::String
        available::Bool
        bus::ACBus
        active_power_setpoint::Union{Nothing, Float64}
        reactive_power_setpoint::Union{Nothing, Float64}
        rating::Float64
        prime_mover_type::PrimeMovers.Value
        reactive_power_limits::Union{Nothing, MinMax}
        power_factor_setpoint::Union{Nothing, Float64}
        operation_cost::OperationalCost
        base_power::Float64
        remote_regulated_bus::Union{Nothing, ACBus}
        services::Vector{Service}
        dynamic_injector::Union{Nothing, DynamicInjection}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A renewable (e.g., wind or solar) generator whose output can be curtailed to satisfy power system constraints.

These generators can also participate in reserves markets, including upwards reserves by proactively curtailing some available power (based on its [`max_active_power` time series](@ref ts_data)). Example uses include: a utility-scale wind or solar generator whose PPA allows curtailment. For non-curtailable or must-take renewables, see [`RenewableNonDispatch`](@ref).

Renewable generators do not have a `max_active_power` parameter, which is instead calculated when calling [`get_max_active_power()`](@ref get_max_active_power(d::T) where {T <: RenewableGen})

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `bus::ACBus`: Bus that this component is connected to
- `active_power_setpoint::Union{Nothing, Float64}`: Active power dispatch setpoint. `nothing` when the source gives no setpoint. In MW for power flow and production cost modeling alike; it is an input, not a solved value
- `reactive_power_setpoint::Union{Nothing, Float64}`: Reactive power setpoint of the device. `nothing` when the source gives no setpoint. It is an input, not a solved value
- `rating::Float64`: Maximum AC side output power rating of the unit. Stored in per unit of the device and not to be confused with base_power, validation range: `(0, nothing)`
- `prime_mover_type::PrimeMovers.Value`: Prime mover technology according to EIA 923. Options are listed [here](@ref pm_list)
- `reactive_power_limits::Union{Nothing, MinMax}`: Minimum and maximum reactive power limits, used in some production cost model simulations and in power flow if the unit is connected to a [`PV`](@ref acbustypes_list) bus. Set to `nothing` if not applicable
- `power_factor_setpoint::Union{Nothing, Float64}`: Power factor setpoint of the unit, in [0, 1]. `nothing` when the source gives no setpoint, validation range: `(0, 1)`
- `operation_cost::OperationalCost`: [`OperationalCost`](@ref) of generation
- `base_power::Float64`: Base power of the unit (MVA) for [per unitization](@ref per_unit), validation range: `(0.0001, nothing)`
- `remote_regulated_bus::Union{Nothing, ACBus}`: (default: `nothing`) Bus whose voltage this device regulates, to the `voltage_setpoint` of that bus. `nothing` regulates the bus of this device. The bus must not be the same as `bus`.
- `services::Vector{Service}`: (default: `Device[]`) Services that this device contributes to
- `dynamic_injector::Union{Nothing, DynamicInjection}`: (default: `nothing`) corresponding dynamic injection device
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct RenewableDispatch <: RenewableGen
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
    "Minimum and maximum reactive power limits, used in some production cost model simulations and in power flow if the unit is connected to a [`PV`](@ref acbustypes_list) bus. Set to `nothing` if not applicable"
    reactive_power_limits::Union{Nothing, MinMax}
    "Power factor setpoint of the unit, in [0, 1]. `nothing` when the source gives no setpoint"
    power_factor_setpoint::Union{Nothing, Float64}
    "[`OperationalCost`](@ref) of generation"
    operation_cost::OperationalCost
    "Base power of the unit (MVA) for [per unitization](@ref per_unit)"
    base_power::Float64
    "Bus whose voltage this device regulates, to the `voltage_setpoint` of that bus. `nothing` regulates the bus of this device. The bus must not be the same as `bus`."
    remote_regulated_bus::Union{Nothing, ACBus}
    "Services that this device contributes to"
    services::Vector{Service}
    "corresponding dynamic injection device"
    dynamic_injector::Union{Nothing, DynamicInjection}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function RenewableDispatch(name, available, bus, active_power_setpoint, reactive_power_setpoint, rating, prime_mover_type, reactive_power_limits, power_factor_setpoint, operation_cost, base_power, remote_regulated_bus=nothing, services=Device[], dynamic_injector=nothing, ext=Dict{String, Any}(), )
    RenewableDispatch(name, available, bus, active_power_setpoint, reactive_power_setpoint, rating, prime_mover_type, reactive_power_limits, power_factor_setpoint, operation_cost, base_power, remote_regulated_bus, services, dynamic_injector, ext, InfrastructureSystemsInternal(), )
end

function RenewableDispatch(; name, available, bus, active_power_setpoint, reactive_power_setpoint, rating, prime_mover_type, reactive_power_limits, power_factor_setpoint, operation_cost, base_power, remote_regulated_bus=nothing, services=Device[], dynamic_injector=nothing, ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = RenewableDispatch(name, available, bus, _placeholder(active_power_setpoint), _placeholder(reactive_power_setpoint), _placeholder(rating), prime_mover_type, _placeholder(reactive_power_limits), power_factor_setpoint, operation_cost, base_power, remote_regulated_bus, services, dynamic_injector, ext, internal, )
    set_active_power_setpoint!(value, _tag(active_power_setpoint, input_basis, Val(:mw)))
    set_reactive_power_setpoint!(value, _tag(reactive_power_setpoint, input_basis, Val(:mvar)))
    set_rating!(value, _tag(rating, input_basis, Val(:mva)))
    set_reactive_power_limits!(value, _tag(reactive_power_limits, input_basis, Val(:mvar)))
    return value
end
_takes_input_basis(::Type{<:RenewableDispatch}) = true

# Constructor for demo purposes; non-functional.
function RenewableDispatch(::Nothing)
    RenewableDispatch(;
        name="init",
        available=false,
        bus=ACBus(nothing),
        active_power_setpoint=nothing,
        reactive_power_setpoint=nothing,
        rating=0.0,
        prime_mover_type=PrimeMovers.OT,
        reactive_power_limits=nothing,
        power_factor_setpoint=nothing,
        operation_cost=RenewableGenerationCost(nothing),
        base_power=100.0,
        remote_regulated_bus=nothing,
        services=Device[],
        dynamic_injector=nothing,
        ext=Dict{String, Any}(),
        input_basis=u"CU",
    )
end

"""Get [`RenewableDispatch`](@ref) `name`."""
get_name(value::RenewableDispatch) = value.name
"""Get [`RenewableDispatch`](@ref) `available`."""
get_available(value::RenewableDispatch) = value.available
"""Get [`RenewableDispatch`](@ref) `bus`."""
get_bus(value::RenewableDispatch) = value.bus
"""Get [`RenewableDispatch`](@ref) `active_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_setpoint_unitful`](@ref)."""
get_active_power_setpoint(value::RenewableDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_setpoint), Val(:mw), units))
"""Get [`RenewableDispatch`](@ref) `active_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_setpoint`](@ref)."""
get_active_power_setpoint_unitful(value::RenewableDispatch, units) = get_value(value, Val(:active_power_setpoint), Val(:mw), units)
get_active_power_setpoint(value::RenewableDispatch) = _units_arg_required(get_active_power_setpoint, value, :active_power_setpoint, Val(:mw))
get_active_power_setpoint_unitful(value::RenewableDispatch) = _units_arg_required(get_active_power_setpoint_unitful, value, :active_power_setpoint, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint), ::Type{RenewableDispatch}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint_unitful), ::Type{RenewableDispatch}) = u"SU"
"""Get [`RenewableDispatch`](@ref) `reactive_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_setpoint_unitful`](@ref)."""
get_reactive_power_setpoint(value::RenewableDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units))
"""Get [`RenewableDispatch`](@ref) `reactive_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_setpoint`](@ref)."""
get_reactive_power_setpoint_unitful(value::RenewableDispatch, units) = get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units)
get_reactive_power_setpoint(value::RenewableDispatch) = _units_arg_required(get_reactive_power_setpoint, value, :reactive_power_setpoint, Val(:mvar))
get_reactive_power_setpoint_unitful(value::RenewableDispatch) = _units_arg_required(get_reactive_power_setpoint_unitful, value, :reactive_power_setpoint, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint), ::Type{RenewableDispatch}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint_unitful), ::Type{RenewableDispatch}) = u"SU"
"""Get [`RenewableDispatch`](@ref) `rating` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_rating_unitful`](@ref)."""
get_rating(value::RenewableDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:rating), Val(:mva), units))
"""Get [`RenewableDispatch`](@ref) `rating` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_rating`](@ref)."""
get_rating_unitful(value::RenewableDispatch, units) = get_value(value, Val(:rating), Val(:mva), units)
get_rating(value::RenewableDispatch) = _units_arg_required(get_rating, value, :rating, Val(:mva))
get_rating_unitful(value::RenewableDispatch) = _units_arg_required(get_rating_unitful, value, :rating, Val(:mva))
InfrastructureSystems.display_units_arg(::typeof(get_rating), ::Type{RenewableDispatch}) = u"CU"
InfrastructureSystems.display_units_arg(::typeof(get_rating_unitful), ::Type{RenewableDispatch}) = u"CU"
"""Get [`RenewableDispatch`](@ref) `prime_mover_type`."""
get_prime_mover_type(value::RenewableDispatch) = value.prime_mover_type
"""Get [`RenewableDispatch`](@ref) `reactive_power_limits` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_limits_unitful`](@ref)."""
get_reactive_power_limits(value::RenewableDispatch, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_limits), Val(:mvar), units))
"""Get [`RenewableDispatch`](@ref) `reactive_power_limits` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_limits`](@ref)."""
get_reactive_power_limits_unitful(value::RenewableDispatch, units) = get_value(value, Val(:reactive_power_limits), Val(:mvar), units)
get_reactive_power_limits(value::RenewableDispatch) = _units_arg_required(get_reactive_power_limits, value, :reactive_power_limits, Val(:mvar))
get_reactive_power_limits_unitful(value::RenewableDispatch) = _units_arg_required(get_reactive_power_limits_unitful, value, :reactive_power_limits, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits), ::Type{RenewableDispatch}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_unitful), ::Type{RenewableDispatch}) = u"SU"
"""Get [`RenewableDispatch`](@ref) `power_factor_setpoint`."""
get_power_factor_setpoint(value::RenewableDispatch) = value.power_factor_setpoint
"""Get [`RenewableDispatch`](@ref) `operation_cost`."""
get_operation_cost(value::RenewableDispatch) = value.operation_cost

_get_base_power(value::RenewableDispatch) = value.base_power
"""Get [`RenewableDispatch`](@ref) `remote_regulated_bus`."""
get_remote_regulated_bus(value::RenewableDispatch) = value.remote_regulated_bus
"""Get [`RenewableDispatch`](@ref) `services`."""
get_services(value::RenewableDispatch) = value.services
"""Get [`RenewableDispatch`](@ref) `dynamic_injector`."""
get_dynamic_injector(value::RenewableDispatch) = value.dynamic_injector
"""Get [`RenewableDispatch`](@ref) `ext`."""
get_ext(value::RenewableDispatch) = value.ext
"""Get [`RenewableDispatch`](@ref) `internal`."""
get_internal(value::RenewableDispatch) = value.internal

"""Set [`RenewableDispatch`](@ref) `available`."""
set_available!(value::RenewableDispatch, val) = value.available = val
"""Set [`RenewableDispatch`](@ref) `bus`."""
set_bus!(value::RenewableDispatch, val) = value.bus = val
"""Set [`RenewableDispatch`](@ref) `active_power_setpoint`."""
set_active_power_setpoint!(value::RenewableDispatch, val) = value.active_power_setpoint = set_value(value, Val(:active_power_setpoint), val, Val(:mw))
set_active_power_setpoint!(value::RenewableDispatch, val::_UntaggedNumber) = _units_tag_required(set_active_power_setpoint!, value, :active_power_setpoint, Val(:mw), val)
"""Set [`RenewableDispatch`](@ref) `reactive_power_setpoint`."""
set_reactive_power_setpoint!(value::RenewableDispatch, val) = value.reactive_power_setpoint = set_value(value, Val(:reactive_power_setpoint), val, Val(:mvar))
set_reactive_power_setpoint!(value::RenewableDispatch, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_setpoint!, value, :reactive_power_setpoint, Val(:mvar), val)
"""Set [`RenewableDispatch`](@ref) `rating`."""
set_rating!(value::RenewableDispatch, val) = value.rating = set_value(value, Val(:rating), val, Val(:mva))
set_rating!(value::RenewableDispatch, val::_UntaggedNumber) = _units_tag_required(set_rating!, value, :rating, Val(:mva), val)
"""Set [`RenewableDispatch`](@ref) `prime_mover_type`."""
set_prime_mover_type!(value::RenewableDispatch, val) = value.prime_mover_type = val
"""Set [`RenewableDispatch`](@ref) `reactive_power_limits`."""
set_reactive_power_limits!(value::RenewableDispatch, val) = value.reactive_power_limits = set_value(value, Val(:reactive_power_limits), val, Val(:mvar))
set_reactive_power_limits!(value::RenewableDispatch, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_limits!, value, :reactive_power_limits, Val(:mvar), val)
set_reactive_power_limits!(value::RenewableDispatch, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_reactive_power_limits!, value, :reactive_power_limits, Val(:mvar), val)
"""Set [`RenewableDispatch`](@ref) `power_factor_setpoint`."""
set_power_factor_setpoint!(value::RenewableDispatch, val) = value.power_factor_setpoint = val
"""Set [`RenewableDispatch`](@ref) `operation_cost`."""
set_operation_cost!(value::RenewableDispatch, val) = value.operation_cost = val
"""Set [`RenewableDispatch`](@ref) `remote_regulated_bus`."""
set_remote_regulated_bus!(value::RenewableDispatch, val) = value.remote_regulated_bus = val
"""Set [`RenewableDispatch`](@ref) `services`."""
set_services!(value::RenewableDispatch, val) = value.services = val
"""Set [`RenewableDispatch`](@ref) `ext`."""
set_ext!(value::RenewableDispatch, val) = value.ext = val


function from_openapi(po::PO.RenewableDispatch, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return RenewableDispatch(;
        name = po.name,
        available = po.available,
        bus = resolve_ref(refs, po.bus, ACBus),
        active_power_setpoint = _or_default(po.active_power_setpoint, nothing),
        reactive_power_setpoint = _or_default(po.reactive_power_setpoint, nothing),
        rating = po.rating,
        prime_mover_type = PrimeMovers.Value(po.prime_mover_type.value),
        reactive_power_limits = _or_default(po.reactive_power_limits, nothing),
        power_factor_setpoint = _or_default(po.power_factor_setpoint, nothing),
        operation_cost = convert_cost(po.operation_cost.value)::OperationalCost,
        base_power = po.base_power,
        remote_regulated_bus = resolve_ref(refs, po.remote_regulated_bus, ACBus),
        input_basis = u"CU",
    )
end

function from_openapi(po::PO.RenewableDispatch, refs::OpenAPIRefs, ::NaturalUnit)
    return RenewableDispatch(;
        name = po.name,
        available = po.available,
        bus = resolve_ref(refs, po.bus, ACBus),
        active_power_setpoint = _or_default(po.active_power_setpoint, nothing, (/), po.base_power),
        reactive_power_setpoint = _or_default(po.reactive_power_setpoint, nothing, (/), po.base_power),
        rating = po.rating / po.base_power,
        prime_mover_type = PrimeMovers.Value(po.prime_mover_type.value),
        reactive_power_limits = _or_default(po.reactive_power_limits, nothing, (/), po.base_power),
        power_factor_setpoint = _or_default(po.power_factor_setpoint, nothing),
        operation_cost = convert_cost(po.operation_cost.value)::OperationalCost,
        base_power = po.base_power,
        remote_regulated_bus = resolve_ref(refs, po.remote_regulated_bus, ACBus),
        input_basis = u"CU",
    )
end

function from_openapi(po::PO.RenewableDispatch, refs::OpenAPIRefs)
    return from_openapi(po, refs, _power_units_marker("RenewableDispatch", po.id, po.power_units))
end

function to_openapi(value::RenewableDispatch, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return PO.RenewableDispatch(;
        id = component_id(refs, value),
        name = get_name(value),
        available = get_available(value),
        bus = component_id(refs, get_bus(value)),
        active_power_setpoint = get_active_power_setpoint(value, u"CU"),
        reactive_power_setpoint = get_reactive_power_setpoint(value, u"CU"),
        rating = get_rating(value, u"CU"),
        prime_mover_type = PO.PrimeMovers(string(get_prime_mover_type(value))),
        reactive_power_limits = _minmax_po_optional(get_reactive_power_limits(value, u"CU")),
        power_factor_setpoint = get_power_factor_setpoint(value),
        operation_cost = PO.RenewableDispatchOperationCost(convert_cost_to_openapi(get_operation_cost(value))),
        base_power = _get_base_power(value),
        remote_regulated_bus = _component_id_optional(refs, get_remote_regulated_bus(value)),
        power_units = _power_units_string(CU),
    )
end

function to_openapi(value::RenewableDispatch, refs::OpenAPIRefs, ::NaturalUnit)
    return PO.RenewableDispatch(;
        id = component_id(refs, value),
        name = get_name(value),
        available = get_available(value),
        bus = component_id(refs, get_bus(value)),
        active_power_setpoint = _scale_nullable_po(get_active_power_setpoint(value, u"CU"), _get_base_power(value)),
        reactive_power_setpoint = _scale_nullable_po(get_reactive_power_setpoint(value, u"CU"), _get_base_power(value)),
        rating = get_rating(value, u"CU") * _get_base_power(value),
        prime_mover_type = PO.PrimeMovers(string(get_prime_mover_type(value))),
        reactive_power_limits = _minmax_po_scaled_optional(get_reactive_power_limits(value, u"CU"), _get_base_power(value)),
        power_factor_setpoint = get_power_factor_setpoint(value),
        operation_cost = PO.RenewableDispatchOperationCost(convert_cost_to_openapi(get_operation_cost(value))),
        base_power = _get_base_power(value),
        remote_regulated_bus = _component_id_optional(refs, get_remote_regulated_bus(value)),
        power_units = _power_units_string(NU),
    )
end
