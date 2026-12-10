function validate_component(turbine::HydroTurbine)
    return _is_positive_efficiency(turbine, "efficiency", get_efficiency(turbine))
end

function validate_component(turbine::HydroPumpTurbine)
    efficiency = get_efficiency(turbine)
    # `&`, not `&&`: report both modes in one pass.
    return _is_positive_efficiency(turbine, "turbine efficiency", efficiency.turbine) &
           _is_positive_efficiency(turbine, "pump efficiency", efficiency.pump)
end

function _is_positive_efficiency(turbine::HydroUnit, label::String, value::Float64)
    if value > 0.0
        return true
    end
    @error "$(summary(turbine)) has a $label of $value. It must be greater than 0.0."
    return false
end
