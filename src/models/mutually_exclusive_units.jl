"""
    get_members(set::MutuallyExclusiveUnits)

Return the units of the set.
"""
get_members(set::MutuallyExclusiveUnits) = get_units(set)

supports_time_series(::MutuallyExclusiveUnits) = false

_check_exclusive_unit(
    ::MutuallyExclusiveUnits,
    ::Union{ThermalGen, LogicalGenerationUnit},
) = nothing
function _check_exclusive_unit(set::MutuallyExclusiveUnits, component::StaticInjection)
    throw(
        ArgumentError(
            "MutuallyExclusiveUnits $(get_name(set)) cannot hold $(summary(component)). Its members are ThermalGen units and LogicalGenerationUnits.",
        ),
    )
end
