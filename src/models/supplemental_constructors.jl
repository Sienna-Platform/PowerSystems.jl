"""Accepts angle_limits as a Float64."""
function Line(
    name,
    available::Bool,
    arc::Arc,
    r,
    x,
    b,
    rating,
    angle_limits::Float64,
)
    return Line(
        name,
        available,
        arc::Arc,
        r,
        x,
        b,
        rating,
        (min = -angle_limits, max = angle_limits),
    )
end

"""Allows construction with bus type specified as a string for legacy code."""
function ACBus(
    number,
    name,
    available,
    bustype::String,
    voltage_limits,
    base_voltage,
    area,
    load_zone;
    ext = Dict{String, Any}(),
)
    return ACBus(
        number,
        name,
        available,
        get_enum_value(ACBusTypes.Value, bustype),
        voltage_limits,
        base_voltage,
        area,
        load_zone,
        nothing,
        ext,
        InfrastructureSystemsInternal(),
    )
end
