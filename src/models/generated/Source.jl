#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct Source <: StaticInjection
        name::String
        available::Bool
        bus::ACBus
        active_power_setpoint::Union{Nothing, Float64}
        reactive_power_setpoint::Union{Nothing, Float64}
        active_power_limits::MinMax
        reactive_power_limits::Union{Nothing, MinMax}
        R_th::Float64
        X_th::Float64
        internal_voltage::Float64
        internal_angle::Float64
        base_power::Float64
        base_voltage::Union{Nothing, Float64}
        operation_cost::OperationalCost
        remote_regulated_bus::Union{Nothing, ACBus}
        dynamic_injector::Union{Nothing, DynamicInjection}
        services::Vector{Service}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

An infinite bus with a constant voltage output.

Commonly used in dynamics simulations to represent a very large machine on a single bus or for the representation of import/exports in operational simulations

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `available::Bool`: Indicator of whether the component is connected and online (`true`) or disconnected, offline, or down (`false`). Unavailable components are excluded during simulations
- `bus::ACBus`: Bus that this component is connected to
- `active_power_setpoint::Union{Nothing, Float64}`: Active power dispatch setpoint. `nothing` when the source gives no setpoint. In MW for power flow and production cost modeling alike; it is an input, not a solved value
- `reactive_power_setpoint::Union{Nothing, Float64}`: Reactive power setpoint of the device. `nothing` when the source gives no setpoint. It is an input, not a solved value
- `active_power_limits::MinMax`: (default: `(min=0.0, max=0.0)`) Minimum and maximum stable active power levels (MW)
- `reactive_power_limits::Union{Nothing, MinMax}`: (default: `(min=0.0, max=0.0)`) Minimum and maximum reactive power limits. Set to `Nothing` if not applicable
- `R_th::Float64`: (default: `0.0`) Source Thevenin resistance in pu (component base on `base_power`, referenced to `base_voltage`). [See here:](https://en.wikipedia.org/wiki/Thevenins_theorem), validation range: `(0, nothing)`
- `X_th::Float64`: (default: `0.0`) Source Thevenin reactance in pu (component base on `base_power`, referenced to `base_voltage`). [See here:](https://en.wikipedia.org/wiki/Thevenins_theorem), validation range: `(0, nothing)`
- `internal_voltage::Float64`: (default: `1.0`) Internal Voltage (pu), validation range: `(0, nothing)`
- `internal_angle::Float64`: (default: `0.0`) Internal Angle
- `base_power::Float64`: (default: `100.0`) Base Power in MVA
- `base_voltage::Union{Nothing, Float64}`: (default: `nothing`) the base voltage in kV, validation range: `(0, nothing)`
- `operation_cost::OperationalCost`: (default: `ImportExportCost(nothing)`) [`ImportExportCost`](@ref) of the source.
- `remote_regulated_bus::Union{Nothing, ACBus}`: (default: `nothing`) Bus whose voltage this device regulates, to the `voltage_setpoint` of that bus. `nothing` regulates the bus of this device. The bus must not be the same as `bus`.
- `dynamic_injector::Union{Nothing, DynamicInjection}`: (default: `nothing`) corresponding dynamic injection device
- `services::Vector{Service}`: (default: `Device[]`) Services that this device contributes to
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
- `input_basis`: (keyword constructor only, required) `u"CU"` or `u"NU"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
"""
mutable struct Source <: StaticInjection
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
    "Minimum and maximum stable active power levels (MW)"
    active_power_limits::MinMax
    "Minimum and maximum reactive power limits. Set to `Nothing` if not applicable"
    reactive_power_limits::Union{Nothing, MinMax}
    "Source Thevenin resistance in pu (component base on `base_power`, referenced to `base_voltage`). [See here:](https://en.wikipedia.org/wiki/Thevenins_theorem)"
    R_th::Float64
    "Source Thevenin reactance in pu (component base on `base_power`, referenced to `base_voltage`). [See here:](https://en.wikipedia.org/wiki/Thevenins_theorem)"
    X_th::Float64
    "Internal Voltage (pu)"
    internal_voltage::Float64
    "Internal Angle"
    internal_angle::Float64
    "Base Power in MVA"
    base_power::Float64
    "the base voltage in kV"
    base_voltage::Union{Nothing, Float64}
    "[`ImportExportCost`](@ref) of the source."
    operation_cost::OperationalCost
    "Bus whose voltage this device regulates, to the `voltage_setpoint` of that bus. `nothing` regulates the bus of this device. The bus must not be the same as `bus`."
    remote_regulated_bus::Union{Nothing, ACBus}
    "corresponding dynamic injection device"
    dynamic_injector::Union{Nothing, DynamicInjection}
    "Services that this device contributes to"
    services::Vector{Service}
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function Source(name, available, bus, active_power_setpoint, reactive_power_setpoint, active_power_limits=(min=0.0, max=0.0), reactive_power_limits=(min=0.0, max=0.0), R_th=0.0, X_th=0.0, internal_voltage=1.0, internal_angle=0.0, base_power=100.0, base_voltage=nothing, operation_cost=ImportExportCost(nothing), remote_regulated_bus=nothing, dynamic_injector=nothing, services=Device[], ext=Dict{String, Any}(), )
    Source(name, available, bus, active_power_setpoint, reactive_power_setpoint, active_power_limits, reactive_power_limits, R_th, X_th, internal_voltage, internal_angle, base_power, base_voltage, operation_cost, remote_regulated_bus, dynamic_injector, services, ext, InfrastructureSystemsInternal(), )
end

function Source(; name, available, bus, active_power_setpoint, reactive_power_setpoint, active_power_limits=(min=0.0, max=0.0), reactive_power_limits=(min=0.0, max=0.0), R_th=0.0, X_th=0.0, internal_voltage=1.0, internal_angle=0.0, base_power=100.0, base_voltage=nothing, operation_cost=ImportExportCost(nothing), remote_regulated_bus=nothing, dynamic_injector=nothing, services=Device[], ext=Dict{String, Any}(), internal=InfrastructureSystemsInternal(), input_basis::Unitful.Units, )
    value = Source(name, available, bus, _placeholder(active_power_setpoint), _placeholder(reactive_power_setpoint), _placeholder(active_power_limits), _placeholder(reactive_power_limits), _placeholder(R_th), _placeholder(X_th), _placeholder(internal_voltage), internal_angle, base_power, base_voltage, operation_cost, remote_regulated_bus, dynamic_injector, services, ext, internal, )
    set_active_power_setpoint!(value, _tag(active_power_setpoint, input_basis, Val(:mw)))
    set_reactive_power_setpoint!(value, _tag(reactive_power_setpoint, input_basis, Val(:mvar)))
    set_active_power_limits!(value, _tag(active_power_limits, input_basis, Val(:mw)))
    set_reactive_power_limits!(value, _tag(reactive_power_limits, input_basis, Val(:mvar)))
    set_R_th!(value, _tag(R_th, input_basis, Val(:ohm)))
    set_X_th!(value, _tag(X_th, input_basis, Val(:ohm)))
    set_internal_voltage!(value, _tag(internal_voltage, input_basis, Val(:kv)))
    return value
end
_takes_input_basis(::Type{<:Source}) = true

# Constructor for demo purposes; non-functional.
function Source(::Nothing)
    Source(;
        name="init",
        available=false,
        bus=ACBus(nothing),
        active_power_setpoint=nothing,
        reactive_power_setpoint=nothing,
        active_power_limits=(min=0.0, max=0.0),
        reactive_power_limits=nothing,
        R_th=0,
        X_th=0,
        internal_voltage=0,
        internal_angle=0,
        base_power=0,
        base_voltage=nothing,
        operation_cost=ImportExportCost(nothing),
        remote_regulated_bus=nothing,
        dynamic_injector=nothing,
        services=Device[],
        ext=Dict{String, Any}(),
        input_basis=u"CU",
    )
end

"""Get [`Source`](@ref) `name`."""
get_name(value::Source) = value.name
"""Get [`Source`](@ref) `available`."""
get_available(value::Source) = value.available
"""Get [`Source`](@ref) `bus`."""
get_bus(value::Source) = value.bus
"""Get [`Source`](@ref) `active_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_setpoint_unitful`](@ref)."""
get_active_power_setpoint(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_setpoint), Val(:mw), units))
"""Get [`Source`](@ref) `active_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_setpoint`](@ref)."""
get_active_power_setpoint_unitful(value::Source, units) = get_value(value, Val(:active_power_setpoint), Val(:mw), units)
get_active_power_setpoint(value::Source) = _units_arg_required(get_active_power_setpoint, value, :active_power_setpoint, Val(:mw))
get_active_power_setpoint_unitful(value::Source) = _units_arg_required(get_active_power_setpoint_unitful, value, :active_power_setpoint, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_setpoint_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `reactive_power_setpoint` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_setpoint_unitful`](@ref)."""
get_reactive_power_setpoint(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units))
"""Get [`Source`](@ref) `reactive_power_setpoint` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_setpoint`](@ref)."""
get_reactive_power_setpoint_unitful(value::Source, units) = get_value(value, Val(:reactive_power_setpoint), Val(:mvar), units)
get_reactive_power_setpoint(value::Source) = _units_arg_required(get_reactive_power_setpoint, value, :reactive_power_setpoint, Val(:mvar))
get_reactive_power_setpoint_unitful(value::Source) = _units_arg_required(get_reactive_power_setpoint_unitful, value, :reactive_power_setpoint, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_setpoint_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `active_power_limits` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_active_power_limits_unitful`](@ref)."""
get_active_power_limits(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:active_power_limits), Val(:mw), units))
"""Get [`Source`](@ref) `active_power_limits` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_active_power_limits`](@ref)."""
get_active_power_limits_unitful(value::Source, units) = get_value(value, Val(:active_power_limits), Val(:mw), units)
get_active_power_limits(value::Source) = _units_arg_required(get_active_power_limits, value, :active_power_limits, Val(:mw))
get_active_power_limits_unitful(value::Source) = _units_arg_required(get_active_power_limits_unitful, value, :active_power_limits, Val(:mw))
InfrastructureSystems.display_units_arg(::typeof(get_active_power_limits), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_active_power_limits_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `reactive_power_limits` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_reactive_power_limits_unitful`](@ref)."""
get_reactive_power_limits(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:reactive_power_limits), Val(:mvar), units))
"""Get [`Source`](@ref) `reactive_power_limits` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_reactive_power_limits`](@ref)."""
get_reactive_power_limits_unitful(value::Source, units) = get_value(value, Val(:reactive_power_limits), Val(:mvar), units)
get_reactive_power_limits(value::Source) = _units_arg_required(get_reactive_power_limits, value, :reactive_power_limits, Val(:mvar))
get_reactive_power_limits_unitful(value::Source) = _units_arg_required(get_reactive_power_limits_unitful, value, :reactive_power_limits, Val(:mvar))
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_reactive_power_limits_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `R_th` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_R_th_unitful`](@ref)."""
get_R_th(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:R_th), Val(:ohm), units))
"""Get [`Source`](@ref) `R_th` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_R_th`](@ref)."""
get_R_th_unitful(value::Source, units) = get_value(value, Val(:R_th), Val(:ohm), units)
get_R_th(value::Source) = _units_arg_required(get_R_th, value, :R_th, Val(:ohm))
get_R_th_unitful(value::Source) = _units_arg_required(get_R_th_unitful, value, :R_th, Val(:ohm))
InfrastructureSystems.display_units_arg(::typeof(get_R_th), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_R_th_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `X_th` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_X_th_unitful`](@ref)."""
get_X_th(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:X_th), Val(:ohm), units))
"""Get [`Source`](@ref) `X_th` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_X_th`](@ref)."""
get_X_th_unitful(value::Source, units) = get_value(value, Val(:X_th), Val(:ohm), units)
get_X_th(value::Source) = _units_arg_required(get_X_th, value, :X_th, Val(:ohm))
get_X_th_unitful(value::Source) = _units_arg_required(get_X_th_unitful, value, :X_th, Val(:ohm))
InfrastructureSystems.display_units_arg(::typeof(get_X_th), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_X_th_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `internal_voltage` as a bare number in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"NU"`, `u"MW"`). For the unit-bearing value see [`get_internal_voltage_unitful`](@ref)."""
get_internal_voltage(value::Source, units) = InfrastructureSystems._strip_units(get_value(value, Val(:internal_voltage), Val(:kv), units))
"""Get [`Source`](@ref) `internal_voltage` as a unit-bearing quantity in the requested `units` (e.g. `u"SU"`, `u"CU"`, `u"MW"`). For a bare number see [`get_internal_voltage`](@ref)."""
get_internal_voltage_unitful(value::Source, units) = get_value(value, Val(:internal_voltage), Val(:kv), units)
get_internal_voltage(value::Source) = _units_arg_required(get_internal_voltage, value, :internal_voltage, Val(:kv))
get_internal_voltage_unitful(value::Source) = _units_arg_required(get_internal_voltage_unitful, value, :internal_voltage, Val(:kv))
InfrastructureSystems.display_units_arg(::typeof(get_internal_voltage), ::Type{Source}) = u"SU"
InfrastructureSystems.display_units_arg(::typeof(get_internal_voltage_unitful), ::Type{Source}) = u"SU"
"""Get [`Source`](@ref) `internal_angle`."""
get_internal_angle(value::Source) = value.internal_angle

_get_base_power(value::Source) = value.base_power
"""Get [`Source`](@ref) `base_voltage`."""
get_base_voltage(value::Source) = value.base_voltage
"""Get [`Source`](@ref) `operation_cost`."""
get_operation_cost(value::Source) = value.operation_cost
"""Get [`Source`](@ref) `remote_regulated_bus`."""
get_remote_regulated_bus(value::Source) = value.remote_regulated_bus
"""Get [`Source`](@ref) `dynamic_injector`."""
get_dynamic_injector(value::Source) = value.dynamic_injector
"""Get [`Source`](@ref) `services`."""
get_services(value::Source) = value.services
"""Get [`Source`](@ref) `ext`."""
get_ext(value::Source) = value.ext
"""Get [`Source`](@ref) `internal`."""
get_internal(value::Source) = value.internal

"""Set [`Source`](@ref) `available`."""
set_available!(value::Source, val) = value.available = val
"""Set [`Source`](@ref) `bus`."""
set_bus!(value::Source, val) = value.bus = val
"""Set [`Source`](@ref) `active_power_setpoint`."""
set_active_power_setpoint!(value::Source, val) = value.active_power_setpoint = set_value(value, Val(:active_power_setpoint), val, Val(:mw))
set_active_power_setpoint!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_active_power_setpoint!, value, :active_power_setpoint, Val(:mw), val)
"""Set [`Source`](@ref) `reactive_power_setpoint`."""
set_reactive_power_setpoint!(value::Source, val) = value.reactive_power_setpoint = set_value(value, Val(:reactive_power_setpoint), val, Val(:mvar))
set_reactive_power_setpoint!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_setpoint!, value, :reactive_power_setpoint, Val(:mvar), val)
"""Set [`Source`](@ref) `active_power_limits`."""
set_active_power_limits!(value::Source, val) = value.active_power_limits = set_value(value, Val(:active_power_limits), val, Val(:mw))
set_active_power_limits!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_active_power_limits!, value, :active_power_limits, Val(:mw), val)
set_active_power_limits!(value::Source, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_active_power_limits!, value, :active_power_limits, Val(:mw), val)
"""Set [`Source`](@ref) `reactive_power_limits`."""
set_reactive_power_limits!(value::Source, val) = value.reactive_power_limits = set_value(value, Val(:reactive_power_limits), val, Val(:mvar))
set_reactive_power_limits!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_reactive_power_limits!, value, :reactive_power_limits, Val(:mvar), val)
set_reactive_power_limits!(value::Source, val::NamedTuple{(:min, :max), <:Tuple{Vararg{_UntaggedNumber}}}) = _units_tag_required(set_reactive_power_limits!, value, :reactive_power_limits, Val(:mvar), val)
"""Set [`Source`](@ref) `R_th`."""
set_R_th!(value::Source, val) = value.R_th = set_value(value, Val(:R_th), val, Val(:ohm))
set_R_th!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_R_th!, value, :R_th, Val(:ohm), val)
"""Set [`Source`](@ref) `X_th`."""
set_X_th!(value::Source, val) = value.X_th = set_value(value, Val(:X_th), val, Val(:ohm))
set_X_th!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_X_th!, value, :X_th, Val(:ohm), val)
"""Set [`Source`](@ref) `internal_voltage`."""
set_internal_voltage!(value::Source, val) = value.internal_voltage = set_value(value, Val(:internal_voltage), val, Val(:kv))
set_internal_voltage!(value::Source, val::_UntaggedNumber) = _units_tag_required(set_internal_voltage!, value, :internal_voltage, Val(:kv), val)
"""Set [`Source`](@ref) `internal_angle`."""
set_internal_angle!(value::Source, val) = value.internal_angle = val
"""Set [`Source`](@ref) `operation_cost`."""
set_operation_cost!(value::Source, val) = value.operation_cost = val
"""Set [`Source`](@ref) `remote_regulated_bus`."""
set_remote_regulated_bus!(value::Source, val) = value.remote_regulated_bus = val
"""Set [`Source`](@ref) `services`."""
set_services!(value::Source, val) = value.services = val
"""Set [`Source`](@ref) `ext`."""
set_ext!(value::Source, val) = value.ext = val
