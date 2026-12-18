
function sanitize_component!(line::Line, sys::System)
    sanitize_angle_limits!(line)
    return
end

function validate_component_with_system(line::Line, sys::System)
    is_valid = true
    if !check_endpoint_voltages(line)
        is_valid = false
    elseif !correct_rate_limits!(line)
        is_valid = false
    end
    return is_valid
end

function sanitize_angle_limits!(line::Line)
    max_limit = pi / 2
    min_limit = -pi / 2

    orderedlimits(line.angle_limits, "Angles")

    if (line.angle_limits.max / max_limit > 3) ||
       (-1 * line.angle_limits.min / max_limit > 3)
        @warn "The angle limits provided is larger than 3π/2 radians.\n " *
              "PowerSystems inferred the data provided in degrees and will transform it to radians" _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG

        if line.angle_limits.max / max_limit >= 0.99
            line.angle_limits = (
                min = line.angle_limits.min,
                max = min(line.angle_limits.max * (π / 180), max_limit),
            )
        else
            line.angle_limits =
                (min = line.angle_limits.min, max = min(line.angle_limits.max, max_limit))
        end

        if (-1 * line.angle_limits.min / max_limit > 0.99)
            line.angle_limits = (
                min = max(line.angle_limits.min * (π / 180), min_limit),
                max = line.angle_limits.max,
            )
        else
            line.angle_limits =
                (min = max(line.angle_limits.min, min_limit), max = line.angle_limits.max)
        end
    else
        if line.angle_limits.max >= max_limit && line.angle_limits.min <= min_limit
            line.angle_limits = (min = min_limit, max = max_limit)
        elseif line.angle_limits.max >= max_limit && line.angle_limits.min >= min_limit
            line.angle_limits = (min = line.angle_limits.min, max = max_limit)
        elseif line.angle_limits.max <= max_limit && line.angle_limits.min <= min_limit
            line.angle_limits = (min = min_limit, max = line.angle_limits.max)
        elseif line.angle_limits.max == 0.0 && line.angle_limits.min == 0.0
            line.angle_limits = (min = min_limit, max = max_limit)
        end
    end
    return
end

# Building Synthetic Power Transmission Networks of Many Voltage Levels, Spanning Multiple Areas
# https://scholarspace.manoa.hawaii.edu/server/api/core/bitstreams/47b28d1e-7019-415f-9a88-e1ed37556342/content
# https://www.mdpi.com/1996-1073/10/8/1233/htm
const MVA_LIMITS_LINES = Dict(
    69.0 => (min = 12.0, max = 115.0),
    115.0 => (min = 92.0, max = 255.0),
    138.0 => (min = 141.0, max = 344.0),
    161.0 => (min = 176.0, max = 410.0),
    230.0 => (min = 327.0, max = 797.0),
    345.0 => (min = 897.0, max = 1494.0),
    500.0 => (min = 1732.0, max = 3464.0))

# Building Synthetic Power Transmission Networks of Many Voltage Levels, Spanning Multiple Areas
# https://scholarspace.manoa.hawaii.edu/server/api/core/bitstreams/47b28d1e-7019-415f-9a88-e1ed37556342/content
# https://www.mdpi.com/1996-1073/10/8/1233/htm
const MVA_LIMITS_TRANSFORMERS = Dict(
    69.0 => (min = 7.0, max = 115.0),
    115.0 => (min = 17.0, max = 140.0),
    138.0 => (min = 15.0, max = 239.0),
    161.0 => (min = 30.0, max = 276.0),
    230.0 => (min = 50.0, max = 470.0),
    345.0 => (min = 160.0, max = 702.0),
    500.0 => (min = 150.0, max = 1383.0),
    765.0 => (min = 2200.0, max = 6900.0), # This value is 3x the SIL value from https://neos-guide.org/wp-content/uploads/2022/04/line_flow_approximation.pdf
)

function check_rating_values(line::Line)
    arc = get_arc(line)
    vrated = get_base_voltage(get_to(arc))
    voltage_levels = collect(keys(MVA_LIMITS_LINES))
    closestV_ix = findmin(abs.(voltage_levels .- vrated))
    closest_v_level = voltage_levels[closestV_ix[2]]
    closest_rate_range = MVA_LIMITS_LINES[closest_v_level]
    component_base_power = _get_base_power(line)

    for field in (:rating, :rating_b, :rating_c)
        rating_value = getfield(line, field)
        if isnothing(rating_value)
            @assert field ∈ (:rating_b, :rating_c)
            continue
        end
        rating_mva = rating_value * component_base_power
        if rating_mva >= 2.0 * closest_rate_range.max
            @warn "$(field) $(round(rating_mva; digits=2)) MVA for $(get_name(line)) is 2x larger than the max expected rating $(closest_rate_range.max) MVA for Line at a $(closest_v_level) kV Voltage level." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        elseif rating_mva >= closest_rate_range.max || rating_mva <= closest_rate_range.min
            @info "$(field) $(round(rating_mva; digits=2)) MVA for $(get_name(line)) is outside the expected range $(closest_rate_range) MVA for Line at a $(closest_v_level) kV Voltage level." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        end
    end

    return true
end

"""
Calculates the line rating based on the formula for the maximum transfer limit over an impedance
"""
function line_rating_calculation(l::Line)
    theta_max = max(abs(l.angle_limits.min), abs(l.angle_limits.max))

    g = l.r / (l.r^2 + l.x^2)
    b = -l.x / (l.r^2 + l.x^2)
    y_mag = sqrt(g^2 + b^2)

    from_voltage_limits = get_voltage_limits(get_arc(l).from, u"CU")
    to_voltage_limits = get_voltage_limits(get_arc(l).to, u"CU")

    fr_vmin = isnothing(from_voltage_limits) ? 0.9 : from_voltage_limits.min
    to_vmin = isnothing(to_voltage_limits) ? 0.9 : to_voltage_limits.min

    c_max = sqrt(fr_vmin^2 + to_vmin^2 - 2 * fr_vmin * to_vmin * cos(theta_max))
    new_rate = y_mag * max(fr_vmin, to_vmin) * c_max

    return new_rate
end

function correct_rate_limits!(branch::Line)
    theoretical_line_rate_pu = line_rating_calculation(branch)
    for field in [:rating, :rating_b, :rating_c]
        rating_value = getfield(branch, field)
        if isnothing(rating_value)
            @assert field ∈ [:rating_b, :rating_c]
            continue
        end
        if rating_value < 0.0
            @error "PowerSystems does not support negative line rates for \
                    $(summary(branch)) $(field): $(rating_value)." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
            return false
        end
        if rating_value == INFINITE_BOUND
            @warn "Data for branch $(summary(branch)) $(field) is set to INFINITE_BOUND. \
                PowerSystems will set a rate from line parameters to $(theoretical_line_rate_pu)" _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
            setfield!(branch, field, theoretical_line_rate_pu)
        end
    end

    return check_rating_values(branch)
end

function validate_component_with_system(switch::DiscreteControlledACBranch, ::System)
    for field in (:rating, :rating_b, :rating_c)
        rating_value = getfield(switch, field)
        if isnothing(rating_value) || !iszero(rating_value)
            continue
        end
        hint = if field === :rating
            "for an unrated switch use a large value such as INFINITE_BOUND"
        else
            "leave $(field) as nothing when it is not specified"
        end
        @warn "$(summary(switch)) has $(field) = 0. A zero rating is treated as a real \
            limit that forces the flow to 0; $(hint)." maxlog = PS_MAX_LOG
    end
    return true
end

function check_endpoint_voltages(line::Line)
    is_valid = true
    arc = get_arc(line)
    from_voltage = get_base_voltage(get_from(arc))
    to_voltage = get_base_voltage(get_to(arc))
    percent_difference = abs(from_voltage - to_voltage) / ((from_voltage + to_voltage) / 2)
    if percent_difference > BRANCH_BUS_VOLTAGE_DIFFERENCE_TOL
        is_valid = false
        @error "Voltage endpoints of $(get_name(line)) have more than $(BRANCH_BUS_VOLTAGE_DIFFERENCE_TOL*100)% difference, cannot create Line. /
        Check if the data corresponds to transformer data."
    end

    return is_valid
end

const TYPICAL_XFRM_REACTANCE = (min = 0.05, max = 0.2) # per-unit

# `valid_range`s for `tap`/`alpha`/`base_voltage`. These fields live on
# `TransformerCircuit`, which is not a `Component` added to the system's `Components`
# container, so IS's generic `validate_fields` (which only recurses into
# `Union{Nothing, InfrastructureSystemsType}`-typed fields, not sub-structs stored
# directly) never reaches them. They are validated here, on the
# `validate_component_with_system` path for the owning transformer(s).
const CIRCUIT_TAP_LIMITS = (min = 0.0, max = 2.0)
const CIRCUIT_ANGLE_LIMITS = (min = -1.571, max = 1.571)

function check_circuit_values(circuit::TransformerCircuit, xfrm_name::AbstractString)
    is_valid = true

    tap = get_tap(circuit)
    if tap < CIRCUIT_TAP_LIMITS.min || tap > CIRCUIT_TAP_LIMITS.max
        @error "Circuit tap $(tap) for transformer $(xfrm_name) is outside the valid range $(CIRCUIT_TAP_LIMITS)." _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        is_valid = false
    end

    alpha = get_alpha(circuit)
    if alpha < CIRCUIT_ANGLE_LIMITS.min || alpha > CIRCUIT_ANGLE_LIMITS.max
        @warn "Circuit phase shift alpha $(alpha) (radians) for transformer $(xfrm_name) is outside the typical range $(CIRCUIT_ANGLE_LIMITS)." _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
    end

    for (field, base_voltage) in (
        (:base_voltage_primary, get_base_voltage_primary(circuit)),
        (:base_voltage_secondary, get_base_voltage_secondary(circuit)),
    )
        if base_voltage !== nothing && base_voltage <= 0
            @error "Circuit $(field) $(base_voltage) for transformer $(xfrm_name) must be positive." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
            is_valid = false
        end
    end

    if !_check_mode_fields(
        "Circuit of transformer $(xfrm_name)", circuit, :control_objective,
        CONTROL_OBJECTIVE_BAND_FIELDS,
    )
        is_valid = false
    end

    if get_number_of_tap_positions(circuit) < 0
        @error "Circuit number_of_tap_positions $(get_number_of_tap_positions(circuit)) for transformer $(xfrm_name) must be non-negative." _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        is_valid = false
    end

    return is_valid
end

# ── Mode-selected fields ─────────────────────────────────────────────────────────
# A discriminator enum names which `Union{Nothing, T}` fields carry a value. One table per
# enum, exhaustive at load time; the checks derive from the tables. The selected field
# missing is an error, an unselected field populated is a warning, so a genuinely dual case
# stays representable.

function _mode_fields(::Type{E}, pairs::Pair...) where {E}
    table = Dict{E, Tuple{Vararg{Symbol}}}(pairs...)
    Set(keys(table)) == Set(instances(E)) || error("mode table for $E is not exhaustive")
    return table
end
_all_fields(table) = unique(Iterators.flatten(values(table)))

const LCC_SETPOINT_FIELDS = _mode_fields(
    LCCControlMode.Value,
    LCCControlMode.BLOCKED => (),
    LCCControlMode.POWER => (:power_transfer_setpoint,),
    LCCControlMode.CURRENT => (:current_transfer_setpoint,),
)
const VSC_DC_SETPOINT_FIELDS = _mode_fields(
    VSCDCControlModes.Value,
    VSCDCControlModes.UNDEFINED => (),
    VSCDCControlModes.DC_POWER => (:dc_power_setpoint,),
    VSCDCControlModes.DC_VOLTAGE => (:dc_voltage_setpoint,),
    VSCDCControlModes.DC_VOLTAGE_DROOP => (:dc_voltage_setpoint,),
)
# The DC voltage target of a converter is the `voltage_setpoint` of its `dc_bus`.
const CONVERTER_DC_SETPOINT_FIELDS = _mode_fields(
    VSCDCControlModes.Value,
    VSCDCControlModes.UNDEFINED => (),
    VSCDCControlModes.DC_POWER => (:dc_power_setpoint,),
    VSCDCControlModes.DC_VOLTAGE => (),
    VSCDCControlModes.DC_VOLTAGE_DROOP => (),
)
const VSC_AC_SETPOINT_FIELDS = _mode_fields(
    VSCACControlModes.Value,
    VSCACControlModes.UNDEFINED => (),
    VSCACControlModes.AC_REACTIVE_POWER => (:reactive_power_setpoint,),
    VSCACControlModes.AC_POWER_FACTOR => (:power_factor_setpoint,),
    VSCACControlModes.AC_VOLTAGE => (),
)
const SWITCHED_ADMITTANCE_BAND_FIELDS = _mode_fields(
    SwitchedAdmittanceControlMode.Value,
    SwitchedAdmittanceControlMode.UNDEFINED => (),
    SwitchedAdmittanceControlMode.FIXED => (),
    SwitchedAdmittanceControlMode.DISCRETE_VOLTAGE => (:voltage_limits,),
    SwitchedAdmittanceControlMode.CONTINUOUS_VOLTAGE => (:voltage_limits,),
    SwitchedAdmittanceControlMode.DISCRETE_REACTIVE_PLANT =>
        (:reactive_power_range_limits,),
    SwitchedAdmittanceControlMode.DISCRETE_REACTIVE_VSC =>
        (:reactive_power_range_limits,),
    SwitchedAdmittanceControlMode.DISCRETE_ADMITTANCE_REMOTE =>
        (:reactive_power_range_limits,),
    SwitchedAdmittanceControlMode.DISCRETE_REACTIVE_FACTS =>
        (:reactive_power_range_limits,),
)
const SYNCHRONOUS_CONDENSER_BAND_FIELDS = _mode_fields(
    SynchronousCondenserControlMode.Value,
    SynchronousCondenserControlMode.UNDEFINED => (),
    SynchronousCondenserControlMode.FIXED => (),
    SynchronousCondenserControlMode.VOLTAGE => (),
    SynchronousCondenserControlMode.REACTIVE_PLANT => (:reactive_power_range_limits,),
    SynchronousCondenserControlMode.REACTIVE_VSC => (:reactive_power_range_limits,),
    SynchronousCondenserControlMode.REACTIVE_FACTS => (:reactive_power_range_limits,),
)
const IMPEDANCE_CORRECTION_CURVE_FIELDS = _mode_fields(
    ImpedanceCorrectionTransformerControlMode.Value,
    ImpedanceCorrectionTransformerControlMode.TAP_RATIO =>
        (:tap_ratio_correction_curve,),
    ImpedanceCorrectionTransformerControlMode.PHASE_SHIFT_ANGLE =>
        (:phase_angle_correction_curve,),
)
"""Objective → `(actuator, target)` bands of a [`TransformerCircuit`](@ref), plus `regulated_bus` for the voltage objectives; `()` for `UNDEFINED`."""
const CONTROL_OBJECTIVE_BAND_FIELDS = _mode_fields(
    TransformerControlObjective.Value,
    TransformerControlObjective.UNDEFINED => (),
    TransformerControlObjective.FIXED =>
        (:tap_ratio_limits, :controlled_voltage_limits),
    TransformerControlObjective.VOLTAGE =>
        (:tap_ratio_limits, :controlled_voltage_limits, :regulated_bus),
    TransformerControlObjective.VOLTAGE_DISABLED =>
        (:tap_ratio_limits, :controlled_voltage_limits, :regulated_bus),
    TransformerControlObjective.REACTIVE_POWER_FLOW =>
        (:tap_ratio_limits, :controlled_reactive_power_flow_limits),
    TransformerControlObjective.REACTIVE_POWER_FLOW_DISABLED =>
        (:tap_ratio_limits, :controlled_reactive_power_flow_limits),
    TransformerControlObjective.CONTROL_OF_DC_LINE =>
        (:tap_ratio_limits, :controlled_active_power_flow_limits),
    TransformerControlObjective.CONTROL_OF_DC_LINE_DISABLED =>
        (:tap_ratio_limits, :controlled_active_power_flow_limits),
    TransformerControlObjective.ACTIVE_POWER_FLOW =>
        (:phase_angle_limits, :controlled_active_power_flow_limits),
    TransformerControlObjective.ACTIVE_POWER_FLOW_DISABLED =>
        (:phase_angle_limits, :controlled_active_power_flow_limits),
    TransformerControlObjective.ASYMMETRIC_ACTIVE_POWER_FLOW =>
        (:phase_angle_limits, :controlled_active_power_flow_limits),
    TransformerControlObjective.ASYMMETRIC_ACTIVE_POWER_FLOW_DISABLED =>
        (:phase_angle_limits, :controlled_active_power_flow_limits),
)

"""
Problems with `comp`'s fields for the mode held in `mode_field`, as `(errors, warnings)`
message lists. `suffix` selects a converter terminal (`"_from"`/`"_to"`). An inverted
`MinMax` band is an error as well.
"""
function _mode_field_problems(
    owner::AbstractString,
    comp,
    mode_field::Symbol,
    table;
    suffix = "",
)
    mode = getfield(comp, Symbol(mode_field, suffix))
    required = table[mode]
    errors = String[]
    warnings = String[]
    for f in _all_fields(table)
        v = getfield(comp, Symbol(f, suffix))
        if f in required && isnothing(v)
            push!(
                errors,
                "$owner: $mode_field$suffix = $mode requires $f$suffix, which is nothing.",
            )
        elseif !(f in required) && !isnothing(v)
            push!(
                warnings,
                "$owner: $f$suffix is populated but $mode_field$suffix = $mode does not use it.",
            )
        end
        if v isa MinMax && v.min > v.max
            push!(errors, "$owner: $f$suffix.min $(v.min) exceeds max $(v.max).")
        end
    end
    return errors, warnings
end

"""Log what `_mode_field_problems` finds; `false` when any of it is an error."""
function _check_mode_fields(
    owner::AbstractString,
    comp,
    mode_field::Symbol,
    table;
    suffix = "",
)
    errors, warnings = _mode_field_problems(owner, comp, mode_field, table; suffix)
    for msg in warnings
        @warn msg _group = IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
    end
    for msg in errors
        @error msg _group = IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
    end
    return isempty(errors)
end

validate_component_with_system(lcc::TwoTerminalLCCLine, ::System) = _check_mode_fields(
    "TwoTerminalLCCLine $(get_name(lcc))", lcc, :control_mode, LCC_SETPOINT_FIELDS,
)

function _check_converter_terminal(
    owner::AbstractString,
    comp,
    suffix::AbstractString,
    dc_table = VSC_DC_SETPOINT_FIELDS,
)
    dc_ok = _check_mode_fields(owner, comp, :dc_control, dc_table; suffix)
    ac_ok = _check_mode_fields(owner, comp, :ac_control, VSC_AC_SETPOINT_FIELDS; suffix)
    return dc_ok && ac_ok
end

_regulated_bus(own_bus::ACBus, ::Nothing) = own_bus
_regulated_bus(::ACBus, remote_bus::ACBus) = remote_bus

function _check_regulated_voltage_setpoint(
    owner::AbstractString,
    mode_field::AbstractString,
    mode,
    own_bus::ACBus,
    remote_bus,
)
    regulated_bus = _regulated_bus(own_bus, remote_bus)
    if isnothing(get_voltage_setpoint(regulated_bus))
        @error "$owner: $mode_field = $mode requires voltage_setpoint of regulated bus $(get_name(regulated_bus)), which is nothing." _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        return false
    end
    return true
end

function validate_component_with_system(vsc::TwoTerminalVSCLine, ::System)
    owner = "TwoTerminalVSCLine $(get_name(vsc))"
    from_ok = _check_converter_terminal(owner, vsc, "_from")
    to_ok = _check_converter_terminal(owner, vsc, "_to")
    arc = get_arc(vsc)
    if get_ac_control_from(vsc) == VSCACControlModes.AC_VOLTAGE
        from_ok &= _check_regulated_voltage_setpoint(
            owner, "ac_control_from", VSCACControlModes.AC_VOLTAGE,
            get_from(arc), get_remote_regulated_bus_from(vsc),
        )
    end
    if get_ac_control_to(vsc) == VSCACControlModes.AC_VOLTAGE
        to_ok &= _check_regulated_voltage_setpoint(
            owner, "ac_control_to", VSCACControlModes.AC_VOLTAGE,
            get_to(arc), get_remote_regulated_bus_to(vsc),
        )
    end
    return from_ok && to_ok
end

# A DC line has one voltage base: its impedances and flows convert on it at both ends.
_same_base_voltage(from_kv::Real, to_kv::Real) = isapprox(from_kv, to_kv)
_same_base_voltage(from_kv, to_kv) = from_kv === to_kv

function validate_component_with_system(line::TModelHVDCLine, ::System)
    arc = get_arc(line)
    from_kv = get_base_voltage(get_from(arc))
    to_kv = get_base_voltage(get_to(arc))
    _same_base_voltage(from_kv, to_kv) && return true
    @error "TModelHVDCLine $(get_name(line)) connects DC buses with different base " *
           "voltages ($(from_kv) kV and $(to_kv) kV); both ends of a DC line must " *
           "share one base voltage." _group = IS.LOG_GROUP_PARSING
    return false
end

const CONVERTER_DC_TARGET_MODES =
    (VSCDCControlModes.DC_VOLTAGE, VSCDCControlModes.DC_VOLTAGE_DROOP)

function validate_component_with_system(conv::InterconnectingConverter, ::System)
    owner = "InterconnectingConverter $(get_name(conv))"
    is_valid = _check_converter_terminal(owner, conv, "", CONVERTER_DC_SETPOINT_FIELDS)
    mode = get_dc_control(conv)
    dc_bus = get_dc_bus(conv)
    if mode in CONVERTER_DC_TARGET_MODES && isnothing(get_voltage_setpoint(dc_bus, u"CU"))
        @error "$owner: dc_control = $mode requires voltage_setpoint of dc_bus $(get_name(dc_bus)), which is nothing." _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        is_valid = false
    end
    if get_ac_control(conv) == VSCACControlModes.AC_VOLTAGE
        is_valid &= _check_regulated_voltage_setpoint(
            owner, "ac_control", VSCACControlModes.AC_VOLTAGE,
            get_bus(conv), get_remote_regulated_bus(conv),
        )
    end
    return is_valid
end

function validate_component_with_system(cond::SynchronousCondenser, ::System)
    owner = "SynchronousCondenser $(get_name(cond))"
    is_valid = _check_mode_fields(
        owner, cond, :control_mode, SYNCHRONOUS_CONDENSER_BAND_FIELDS,
    )
    if get_control_mode(cond) == SynchronousCondenserControlMode.FIXED &&
       isnothing(get_reactive_power_setpoint(cond, u"CU"))
        @error "$owner: control_mode = FIXED requires reactive_power_setpoint, which is nothing." _group =
            IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        is_valid = false
    end
    if get_control_mode(cond) == SynchronousCondenserControlMode.VOLTAGE
        is_valid &= _check_regulated_voltage_setpoint(
            owner, "control_mode", SynchronousCondenserControlMode.VOLTAGE,
            get_bus(cond), get_remote_regulated_bus(cond),
        )
    end
    return is_valid
end

validate_component_with_system(shunt::SwitchedAdmittance, ::System) = _check_mode_fields(
    "SwitchedAdmittance $(get_name(shunt))", shunt, :control_mode,
    SWITCHED_ADMITTANCE_BAND_FIELDS,
)

function validate_component_with_system(
    xfrm::TwoWindingTransformer,
    sys::System,
)
    is_valid_reactance = check_transformer_reactance(xfrm)
    is_valid_rating = check_rating_values(xfrm)
    is_valid_circuit = check_circuit_values(get_circuit(xfrm), get_name(xfrm))
    return is_valid_reactance && is_valid_rating && is_valid_circuit
end

const _PAIRWISE_IMPEDANCE_FIELDS = (
    :r_12, :x_12, :r_23, :x_23, :r_31, :x_31,
    :base_power_12, :base_power_23, :base_power_31,
)

# The pairwise block is carried verbatim from source data or absent entirely; a partial block
# has no defined conversion (impedances without their base) and is always a data error.
function check_pairwise_impedance_block(xfrm::ThreeWindingTransformer)
    missing_fields = [f for f in _PAIRWISE_IMPEDANCE_FIELDS if isnothing(getfield(xfrm, f))]
    isempty(missing_fields) && return true
    length(missing_fields) == length(_PAIRWISE_IMPEDANCE_FIELDS) && return true
    @error "ThreeWindingTransformer $(get_name(xfrm)) has a partial pairwise impedance " *
           "block; missing $(missing_fields). Set all of " *
           "$(collect(_PAIRWISE_IMPEDANCE_FIELDS)) or none." _group =
        IS.LOG_GROUP_PARSING
    return false
end

function validate_component_with_system(
    xfrm::ThreeWindingTransformer,
    sys::System,
)
    is_valid = check_pairwise_impedance_block(xfrm)
    for circuit in get_circuits(xfrm)
        if !check_circuit_values(circuit, get_name(xfrm))
            is_valid = false
        end
    end
    return is_valid
end

function check_rating_values(xfrm::TwoWindingTransformer)
    arc = get_arc(xfrm)
    v_from = get_base_voltage(get_from(arc))
    v_to = get_base_voltage(get_to(arc))
    vrated = maximum([v_from, v_to])
    voltage_levels = collect(keys(MVA_LIMITS_TRANSFORMERS))
    closestV_ix = findmin(abs.(voltage_levels .- vrated))
    closest_v_level = voltage_levels[closestV_ix[2]]
    closest_rate_range = MVA_LIMITS_TRANSFORMERS[closest_v_level]
    component_base_power = _get_base_power(xfrm)
    # The rate is in device pu; rating fields are stored on the circuit.
    circuit = get_circuit(xfrm)
    for field in [:rating, :rating_b, :rating_c]
        rating_value = getfield(circuit, field)
        if isnothing(rating_value)
            @assert field ∈ [:rating_b, :rating_c]
            continue
        end
        if rating_value < 0.0
            @error "PowerSystems does not support negative transformer rates for \
                    $(summary(xfrm)) $(field): $(rating_value)." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
            return false
        end
        if (rating_value * component_base_power >= 2.0 * closest_rate_range.max)
            @warn "$(field) $(round(rating_value*component_base_power; digits=2)) MVA for $(get_name(xfrm)) is 2x larger than the max expected rating $(closest_rate_range.max) MVA for Transformer at a $(closest_v_level) kV Voltage level." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        elseif (rating_value * component_base_power >= closest_rate_range.max) ||
               (rating_value * component_base_power <= closest_rate_range.min)
            @info "$(field) $(round(rating_value*component_base_power; digits=2)) MVA for $(get_name(xfrm)) is outside the expected range $(closest_rate_range) MVA for Transformer at a $(closest_v_level) kV Voltage level." _group =
                IS.LOG_GROUP_PARSING maxlog = PS_MAX_LOG
        end
    end
    return true
end

function check_transformer_reactance(
    xfrm::TwoWindingTransformer,
)
    x_pu = get_x(get_circuit(xfrm), u"CU")
    if x_pu < TYPICAL_XFRM_REACTANCE.min
        @warn "Transformer $(get_name(xfrm)) per-unit reactance $(x_pu) is lower than the typical range $(TYPICAL_XFRM_REACTANCE). \
            Check if the reactance source data is correct." _group = IS.LOG_GROUP_PARSING maxlog =
            PS_MAX_LOG
    end
    if x_pu > TYPICAL_XFRM_REACTANCE.max
        @warn "Transformer $(get_name(xfrm)) per-unit reactance $(x_pu) is higher than the typical range $(TYPICAL_XFRM_REACTANCE). \
            Check if the reactance source data is correct." _group = IS.LOG_GROUP_PARSING maxlog =
            PS_MAX_LOG
    end
    return true
end
