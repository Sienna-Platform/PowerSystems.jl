"""
An operational policy is a non-physical component that states a rule the operation
must obey. It mostly adds constraints over decision variables that other models
create. It owns its member components. [`TransmissionInterface`](@ref) and
[`MutuallyExclusiveUnits`](@ref) are the subtypes.
"""
abstract type OperationalPolicy <: Component end

"""
All PowerSystems [OperationalPolicy](@ref) types support time series. This can be
overridden for custom types that do not support time series.
"""
supports_time_series(::OperationalPolicy) = true

"""
Return the member components of `policy`. Each concrete
[`OperationalPolicy`](@ref) defines a method.
"""
function get_members end

"""
Return `true` if `component` is a member of `policy`. Members are compared by component id.
"""
has_member(policy::OperationalPolicy, component::Component) =
    any(m -> IS.get_id(m) == IS.get_id(component), get_members(policy))
