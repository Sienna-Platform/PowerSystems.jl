#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct SynchronousCondenser <: StaticInjection
        name::String
        available::Bool
        bus::ACBus
        reactive_power_setpoint::Union{Nothing, Float64}
        rating::Float64
        reactive_power_limits::Union{Nothing, MinMax}
        base_power::Float64
        active_power_losses::Float64
        remote_regulated_bus::Union{Nothing, ACBus}
        control_mode::SynchronousCondenserControlMode.Value
        reactive_power_range_limits::Union{Nothing, MinMax}
        services::Vector{Service}
        dynamic_injector::Union{Nothing, DynamicInjection}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A Synchronous Machine connected to the system to provide inertia or reactive power support

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `bus::ACBus`: Bus that this component is connected to
- `reactive_power_setpoint::Union{Nothing, Float64}`: Reactive power injection held when `control_mode` is `FIXED`, where it must not be `nothing`. `nothing` when the source gives no setpoint. It is an input, not a solved value, validation range: `reactive_power_limits`
- `rating::Float64`: Maximum AC side output power rating of the unit. Stored in per unit of the device and not to be confused with base_power, validation range: `(0, nothing)`
- `reactive_power_limits::Union{Nothing, MinMax}`: Minimum and maximum reactive power limits. Set to `Nothing` if not applicable
- `base_power::Float64`: Base power of the unit (MVA) for [per unitization](@ref per_unit), validation range: `(0.0001, nothing)`
- `active_power_losses::Float64`: (default: `0.0`) Active Power Loss incurred by having the unit online., validation range: `(0, nothing)`
- `remote_regulated_bus::Union{Nothing, ACBus}`: (default: `nothing`) Bus whose voltage this device regulates, to the `voltage_setpoint` of that bus. `nothing` regulates the bus of this device. The bus must not be the same as `bus`.
- `control_mode::SynchronousCondenserControlMode.Value`: (default: `SynchronousCondenserControlMode.UNDEFINED`) Control mode of the condenser; see [`SynchronousCondenserControlMode`](@ref). `FIXED` uses `reactive_power_setpoint`, `VOLTAGE` uses the `voltage_setpoint` of the regulated bus, and the reactive modes use `reactive_power_range_limits`; `UNDEFINED` uses none of them.
- `reactive_power_range_limits::Union{Nothing, MinMax}`: (default: `nothing`) Regulated reactive-power band as a fraction of the regulated device's reactive power range, the plant, converter or FACTS device at the regulated bus; `nothing` unless `control_mode` is one of the `REACTIVE_*` modes.
- `services::Vector{Service}`: (default: `Device[]`) Services that this device contributes to
- `dynamic_injector::Union{Nothing, DynamicInjection}`: (default: `nothing`) corresponding dynamic injection device
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct SynchronousCondenser <: StaticInjection
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations"
    available::Bool
    "Bus that this component is connected to"
    bus::ACBus
    "Reactive power injection held when `control_mode` is `FIXED`, where it must not be `nothing`. `nothing` when the source gives no setpoint. It is an input, not a solved value"
    reactive_power_setpoint::Union{Nothing, Float64}
    "Maximum AC side output power rating of the unit. Stored in per unit of the device and not to be confused with base_power"
    rating::Float64
    "Minimum and maximum reactive power limits. Set to `Nothing` if not applicable"
    reactive_power_limits::Union{Nothing, MinMax}
    "Base power of the unit (MVA) for [per unitization](@ref per_unit)"
    base_power::Float64
    "Active Power Loss incurred by having the unit online."
    active_power_losses::Float64
    "Bus whose voltage this device regulates, to the `voltage_setpoint` of that bus. `nothing` regulates the bus of this device. The bus must not be the same as `bus`."
    remote_regulated_bus::Union{Nothing, ACBus}
    "Control mode of the condenser; see [`SynchronousCondenserControlMode`](@ref). `FIXED` uses `reactive_power_setpoint`, `VOLTAGE` uses the `voltage_setpoint` of the regulated bus, and the reactive modes use `reactive_power_range_limits`; `UNDEFINED` uses none of them."
    control_mode::SynchronousCondenserControlMode.Value
    "Regulated reactive-power band as a fraction of the regulated device's reactive power range, the plant, converter or FACTS device at the regulated bus; `nothing` unless `control_mode` is one of the `REACTIVE_*` modes."
    reactive_power_range_limits::Union{Nothing, MinMax}
    "Services that this device contributes to"
    services::Vector{Service}
    "corresponding dynamic injection device"
    dynamic_injector::Union{Nothing, DynamicInjection}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function SynchronousCondenser(name, available, bus, reactive_power_setpoint, rating, reactive_power_limits, base_power, active_power_losses=0.0, remote_regulated_bus=nothing, control_mode=SynchronousCondenserControlMode.UNDEFINED, reactive_power_range_limits=nothing, services=Device[], dynamic_injector=nothing, ext=Dict{String, Any}(), )
    SynchronousCondenser(name, available, bus, reactive_power_setpoint, rating, reactive_power_limits, base_power, active_power_losses, remote_regulated_bus, control_mode, reactive_power_range_limits, services, dynamic_injector, ext, InfrastructureSystemsInternal(), )
end

function SynchronousCondenser(; name, available, bus, reactive_power_setpoint, rating, reactive_power_limits, base_power, active_power_losses=0.0, remote_regulated_bus=nothing, control_mode=SynchronousCondenserControlMode.UNDEFINED, reactive_power_range_limits=nothing, services=Device[], dynamic_injector=nothing, ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = SynchronousCondenser(name, available, bus, _placeholder(reactive_power_setpoint), _placeholder(rating), _placeholder(reactive_power_limits), base_power, _placeholder(active_power_losses), remote_regulated_bus, control_mode, reactive_power_range_limits, services, dynamic_injector, ext, internal, )
    set_reactive_power_setpoint!(value, _tag(reactive_power_setpoint, input_basis, Val(:mvar)))
    set_rating!(value, _tag(rating, input_basis, Val(:mva)))
    set_reactive_power_limits!(value, _tag(reactive_power_limits, input_basis, Val(:mvar)))
    set_active_power_losses!(value, _tag(active_power_losses, input_basis, Val(:mw)))
    return value
end
_takes_input_basis(::Type{<:SynchronousCondenser}) = true

# Constructor for demo purposes; non-functional.
function SynchronousCondenser(::Nothing)
    SynchronousCondenser(;
        name="init",
        available=false,
        bus=ACBus(nothing),
        reactive_power_setpoint=nothing,
        rating=0.0,
        reactive_power_limits=nothing,
        base_power=100.0,
        active_power_losses=0.0,
        remote_regulated_bus=nothing,
        control_mode=SynchronousCondenserControlMode.UNDEFINED,
        reactive_power_range_limits=nothing,
        services=Device[],
        dynamic_injector=nothing,
        ext=Dict{String, Any}(),
        input_basis=u"CU",
    )
end

"""Get [`SynchronousCondenser`](@ref) `name`."""
get_name(value::SynchronousCondenser) = value.name
"""Get [`SynchronousCondenser`](@ref) `available`."""
get_available(value::SynchronousCondenser) = value.available
"""Get [`SynchronousCondenser`](@ref) `bus`."""
get_bus(value::SynchronousCondenser) = value.bus
"""Get [`SynchronousCondenser`](@ref) `reactive_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_setpoint_unitful`](@ref)."""
get_reactive_power_setpoint(value::SynchronousCondenser, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units))
"""Get [`SynchronousCondenser`](@ref) `reactive_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_setpoint`](@ref)."""
get_reactive_power_setpoint_unitful(value::SynchronousCondenser, units) = get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units)
get_reactive_power_setpoint(value::SynchronousCondenser) = _units_arg_required(get_reactive_power_setpoint, value, :reactive_power_setpoint, Val(:mvar))
get_reactive_power_setpoint_unitful(value::SynchronousCondenser) = _units_arg_required(get_reactive_power_setpoint_unitful, value, :reactive_power_setpoint, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint), ::Type{SynchronousCondenser}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint_unitful), ::Type{SynchronousCondenser}) = u"SU"
"""Get [`SynchronousCondenser`](@ref) `rating` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_rating_unitful`](@ref)."""
get_rating(value::SynchronousCondenser, units) = InfrastructureSystems._strip_units(get_value(value, Val(:rating), Val(:mva), units))
"""Get [`SynchronousCondenser`](@ref) `rating` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_rating`](@ref)."""
get_rating_unitful(value::SynchronousCondenser, units) = get_value(value, Val(:rating), Val(:mva), units)
get_rating(value::SynchronousCondenser) = _units_arg_required(get_rating, value, :rating, Val(:mva))
get_rating_unitful(value::SynchronousCondenser) = _units_arg_required(get_rating_unitful, value, :rating, Val(:mva))
InfrastructureSystems.display_units_arg(::typeof(get_rating), ::Type{SynchronousCondenser}) = u"CU"
InfrastructureSystems.display_units_arg(::typeof(get_rating_unitful), ::Type{SynchronousCondenser}) = u"CU"
"""Get [`SynchronousCondenser`](@ref) `reactive_power_limits` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_limits_unitful`](@ref)."""
get_reactive_power_limits(value::SynchronousCondenser, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_limits), Val(:mvar), units))
"""Get [`SynchronousCondenser`](@ref) `reactive_power_limits` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_limits`](@ref)."""
get_reactive_power_limits_unitful(value::SynchronousCondenser, units) = get_value(value, Val(:reactive_power_limits), Val(:mvar), units)
get_reactive_power_limits(value::SynchronousCondenser) = _units_arg_required(get_reactive_power_limits, value, :reactive_power_limits, Val(:mvar))
get_reactive_power_limits_unitful(value::SynchronousCondenser) = _units_arg_required(get_reactive_power_limits_unitful, value, :reactive_power_limits, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits), ::Type{SynchronousCondenser}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_unitful), ::Type{SynchronousCondenser}) = u"SU"

_get_base_power(value::SynchronousCondenser) = value.base_power
"""Get [`SynchronousCondenser`](@ref) `active_power_losses` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_losses_unitful`](@ref)."""
get_active_power_losses(value::SynchronousCondenser, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_losses), Val(:mw), units))
"""Get [`SynchronousCondenser`](@ref) `active_power_losses` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_losses`](@ref)."""
get_active_power_losses_unitful(value::SynchronousCondenser, units) = get_value(value, Val(:active_power_losses), Val(:mw), units)
get_active_power_losses(value::SynchronousCondenser) = _units_arg_required(get_active_power_losses, value, :active_power_losses, Val(:mw))
get_active_power_losses_unitful(value::SynchronousCondenser) = _units_arg_required(get_active_power_losses_unitful, value, :active_power_losses, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_losses), ::Type{SynchronousCondenser}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_losses_unitful), ::Type{SynchronousCondenser}) = u"SU"
"""Get [`SynchronousCondenser`](@ref) `remote_regulated_bus`."""
get_remote_regulated_bus(value::SynchronousCondenser) = value.remote_regulated_bus
"""Get [`SynchronousCondenser`](@ref) `control_mode`."""
get_control_mode(value::SynchronousCondenser) = value.control_mode
"""Get [`SynchronousCondenser`](@ref) `reactive_power_range_limits`."""
get_reactive_power_range_limits(value::SynchronousCondenser) = value.reactive_power_range_limits
"""Get [`SynchronousCondenser`](@ref) `services`."""
get_services(value::SynchronousCondenser) = value.services
"""Get [`SynchronousCondenser`](@ref) `dynamic_injector`."""
get_dynamic_injector(value::SynchronousCondenser) = value.dynamic_injector
"""Get [`SynchronousCondenser`](@ref) `ext`."""
get_ext(value::SynchronousCondenser) = value.ext
"""Get [`SynchronousCondenser`](@ref) `internal`."""
get_internal(value::SynchronousCondenser) = value.internal

"""Set [`SynchronousCondenser`](@ref) `available`."""
set_available!(value::SynchronousCondenser, val) = value.available = val
"""Set [`SynchronousCondenser`](@ref) `bus`."""
set_bus!(value::SynchronousCondenser, val) = value.bus = val
"""Set [`SynchronousCondenser`](@ref) `reactive_power_setpoint`."""
set_reactive_power_setpoint!(value::SynchronousCondenser, val) = value.reactive_power_setpoint = set_value(value, Val(:reactive_power_setpoint), val, Val(:mvar))
set_reactive_power_setpoint!(value::SynchronousCondenser, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_setpoint!, value, :reactive_power_setpoint, Val(:mvar), val)
"""Set [`SynchronousCondenser`](@ref) `rating`."""
set_rating!(value::SynchronousCondenser, val) = value.rating = set_value(value, Val(:rating), val, Val(:mva))
set_rating!(value::SynchronousCondenser, val::_UntaggedNumber) = _units_tag_required(set_rating!, value, :rating, Val(:mva), val)
"""Set [`SynchronousCondenser`](@ref) `reactive_power_limits`."""
set_reactive_power_limits!(value::SynchronousCondenser, val) = value.reactive_power_limits = set_value(value, Val(:reactive_power_limits), val, Val(:mvar))
set_reactive_power_limits!(value::SynchronousCondenser, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_limits!, value, :reactive_power_limits, Val(:mvar), val)
set_reactive_power_limits!(value::SynchronousCondenser, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_reactive_power_limits!, value, :reactive_power_limits, Val(:mvar), val)
"""Set [`SynchronousCondenser`](@ref) `active_power_losses`."""
set_active_power_losses!(value::SynchronousCondenser, val) = value.active_power_losses = set_value(value, Val(:active_power_losses), val, Val(:mw))
set_active_power_losses!(value::SynchronousCondenser, val::_UntaggedNumber) = _units_tag_required(set_active_power_losses!, value, :active_power_losses, Val(:mw), val)
"""Set [`SynchronousCondenser`](@ref) `remote_regulated_bus`."""
set_remote_regulated_bus!(value::SynchronousCondenser, val) = value.remote_regulated_bus = val
"""Set [`SynchronousCondenser`](@ref) `control_mode`."""
set_control_mode!(value::SynchronousCondenser, val) = value.control_mode = val
"""Set [`SynchronousCondenser`](@ref) `reactive_power_range_limits`."""
set_reactive_power_range_limits!(value::SynchronousCondenser, val) = value.reactive_power_range_limits = val
"""Set [`SynchronousCondenser`](@ref) `services`."""
set_services!(value::SynchronousCondenser, val) = value.services = val
"""Set [`SynchronousCondenser`](@ref) `ext`."""
set_ext!(value::SynchronousCondenser, val) = value.ext = val


function from_openapi(po::PO.SynchronousCondenser, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return SynchronousCondenser(;
        name = po.name,
        available = po.available,
        bus = resolve_ref(refs, po.bus, ACBus),
        reactive_power_setpoint = _or_default(po.reactive_power_setpoint, nothing),
        rating = po.rating,
        reactive_power_limits = _or_default(po.reactive_power_limits, nothing),
        base_power = po.base_power,
        active_power_losses = _or_default(po.active_power_losses, 0.0),
        remote_regulated_bus = resolve_ref(refs, po.remote_regulated_bus, ACBus),
        control_mode = _or_default(po.control_mode, SynchronousCondenserControlMode.UNDEFINED),
        reactive_power_range_limits = _or_default(po.reactive_power_range_limits, nothing),
        input_basis = u"CU",
    )
end

function from_openapi(po::PO.SynchronousCondenser, refs::OpenAPIRefs, ::NaturalUnit)
    return SynchronousCondenser(;
        name = po.name,
        available = po.available,
        bus = resolve_ref(refs, po.bus, ACBus),
        reactive_power_setpoint = _or_default(po.reactive_power_setpoint, nothing, (/), po.base_power),
        rating = po.rating / po.base_power,
        reactive_power_limits = _or_default(po.reactive_power_limits, nothing, (/), po.base_power),
        base_power = po.base_power,
        active_power_losses = _or_default(po.active_power_losses, 0.0, (/), po.base_power),
        remote_regulated_bus = resolve_ref(refs, po.remote_regulated_bus, ACBus),
        control_mode = _or_default(po.control_mode, SynchronousCondenserControlMode.UNDEFINED),
        reactive_power_range_limits = _or_default(po.reactive_power_range_limits, nothing),
        input_basis = u"CU",
    )
end

function from_openapi(po::PO.SynchronousCondenser, refs::OpenAPIRefs)
    return from_openapi(po, refs, _power_units_marker("SynchronousCondenser", po.id, po.power_units))
end

function to_openapi(value::SynchronousCondenser, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return PO.SynchronousCondenser(;
        id = component_id(refs, value),
        name = get_name(value),
        available = get_available(value),
        bus = component_id(refs, get_bus(value)),
        reactive_power_setpoint = get_reactive_power_setpoint(value, u"CU"),
        rating = get_rating(value, u"CU"),
        reactive_power_limits = _minmax_po_optional(get_reactive_power_limits(value, u"CU")),
        base_power = _get_base_power(value),
        active_power_losses = get_active_power_losses(value, u"CU"),
        remote_regulated_bus = _component_id_optional(refs, get_remote_regulated_bus(value)),
        control_mode = PO.SynchronousCondenserControlMode(string(get_control_mode(value))),
        reactive_power_range_limits = _minmax_po_optional(get_reactive_power_range_limits(value)),
        power_units = _power_units_string(CU),
    )
end

function to_openapi(value::SynchronousCondenser, refs::OpenAPIRefs, ::NaturalUnit)
    return PO.SynchronousCondenser(;
        id = component_id(refs, value),
        name = get_name(value),
        available = get_available(value),
        bus = component_id(refs, get_bus(value)),
        reactive_power_setpoint = _scale_nullable_po(get_reactive_power_setpoint(value, u"CU"), _get_base_power(value)),
        rating = get_rating(value, u"CU") * _get_base_power(value),
        reactive_power_limits = _minmax_po_scaled_optional(get_reactive_power_limits(value, u"CU"), _get_base_power(value)),
        base_power = _get_base_power(value),
        active_power_losses = get_active_power_losses(value, u"CU") * _get_base_power(value),
        remote_regulated_bus = _component_id_optional(refs, get_remote_regulated_bus(value)),
        control_mode = PO.SynchronousCondenserControlMode(string(get_control_mode(value))),
        reactive_power_range_limits = _minmax_po_optional(get_reactive_power_range_limits(value)),
        power_units = _power_units_string(NU),
    )
end
