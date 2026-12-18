"""
Supertype for power plant supplemental attributes that group generating units.

Concrete subtypes include [`ThermalPowerPlant`](@ref), [`HydroPowerPlant`](@ref),
[`RenewablePowerPlant`](@ref), [`HybridPowerPlant`](@ref), [`CombinedCycleBlock`](@ref), and
[`CombinedCycleFractional`](@ref).
"""
abstract type PowerPlant <: SupplementalAttribute end

"""Get `internal`."""
get_internal(x::PowerPlant) = x.internal

# Every `PowerPlant` stores membership as one forward map, group number -> member ids.
# The reverse direction is derived on demand by the helpers below rather than stored: a
# second stored map is state a caller can contradict, and nothing validated the two against
# each other. The document and SiennaGridDB carry the same relation as association rows
# (`group_index`, plus `role` for a CombinedCycleBlock), never as either map.

"""Group numbers `id` belongs to in `group_map`, ascending. Empty means it is not a
member — a concrete value, so callers never dispatch on `nothing`."""
function _group_indices(group_map::AbstractDict, id::Int)
    return sort!([index for (index, ids) in group_map if id in ids])
end

"""Whether `id` appears anywhere in `group_map`."""
function _in_group_map(group_map::AbstractDict, id::Int)
    return any(ids -> id in ids, values(group_map))
end

"""Derive id -> group number from a forward map in which each member holds exactly one
group (shaft, penstock, PCC, exclusion group)."""
function _reverse_group_map(group_map::AbstractDict)
    return Dict{Int, Int}(
        id => index for (index, ids) in group_map for id in ids
    )
end

"""Derive id -> group numbers from a forward map in which a member may hold several
groups (a CT or CA can feed more than one HRSG)."""
function _reverse_multi_group_map(group_map::AbstractDict)
    reverse_map = Dict{Int, Vector{Int}}()
    for (index, ids) in group_map, id in ids
        push!(get!(reverse_map, id, Int[]), index)
    end
    foreach(sort!, values(reverse_map))
    return reverse_map
end

"""Drop `id` from each listed group of `group_map`, deleting groups left empty."""
function _drop_from_group_map!(group_map::AbstractDict, id::Int, indices)
    for index in indices
        filter!(x -> x != id, group_map[index])
        if isempty(group_map[index])
            delete!(group_map, index)
        end
    end
    return
end

"""Append `id` to `group_map[index]`, creating the group if it is new."""
function _push_to_group_map!(group_map::AbstractDict, id::Int, index::Int)
    push!(get!(group_map, index, Int[]), id)
    return
end

"""
Attribute to represent [`ThermalGen`](@ref) power plants with synchronous generation.
For Combined Cycle plants consider using [`CombinedCycleBlock`](@ref).

The shaft map field is used to represent shared shafts between units.

# Arguments
- `name::String`: Name of the power plant
- `shaft_map::Dict{Int, Vector{Int}}`: Mapping of shaft numbers to unit ids (multiple units can share a shaft)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct ThermalPowerPlant <: PowerPlant
    name::String
    shaft_map::Dict{Int, Vector{Int}}
    internal::InfrastructureSystemsInternal
end

# Deserialization variant: converts string-keyed dicts from JSON
function ThermalPowerPlant(
    name::String,
    shaft_map::Dict{String, <:Any},
    internal::InfrastructureSystemsInternal,
)
    return ThermalPowerPlant(
        name,
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in shaft_map
        ),
        internal,
    )
end

"""
    ThermalPowerPlant(; name, shaft_map, internal)

Construct a [`ThermalPowerPlant`](@ref).

# Arguments
- `name::String`: Name of the power plant
- `shaft_map::Dict{Int, Vector{Int}}`: (default: empty dict) Mapping of shaft numbers to unit ids
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function ThermalPowerPlant(;
    name::String,
    shaft_map::AbstractDict = Dict{Int, Vector{Int}}(),
    internal::InfrastructureSystemsInternal = InfrastructureSystemsInternal(),
)
    return ThermalPowerPlant(name, shaft_map, internal)
end

"""Get [`ThermalPowerPlant`](@ref) `name`."""
get_name(value::ThermalPowerPlant) = value.name
"""Get [`ThermalPowerPlant`](@ref) `shaft_map`."""
get_shaft_map(value::ThermalPowerPlant) = value.shaft_map
"""Unit id -> shaft number, derived from `shaft_map`."""
get_reverse_shaft_map(value::ThermalPowerPlant) = _reverse_group_map(value.shaft_map)

"""
Duct firing of one steam turbine (CA) of a [`CombinedCycleBlock`](@ref): the extra output the
turbine makes from fuel burned in the duct burners of the HRSGs that feed it, and that fuel's
cost. It is a model representation of how duct fuel reaches the steam turbine, not of how the
HRSGs physically receive the burner heat.

# Arguments
- `active_power_limits::MinMax`: Minimum and maximum extra output of the steam turbine from
  duct firing, in MW. Only MW is accepted.
- `energy_input_curve::EnergyInputCurve`: Duct fuel against the extra output, on natural
  units (MW), with the fuel price. Its `energy_input_type` must be `FUEL`.
"""
struct DuctFiring{T <: EnergyInputCurve}
    active_power_limits::MinMax
    energy_input_curve::T

    function DuctFiring(
        active_power_limits::MinMax,
        energy_input_curve::T,
    ) where {T <: EnergyInputCurve}
        limits = active_power_limits
        if !(
            isfinite(limits.min) && isfinite(limits.max) && 0.0 <= limits.min <= limits.max
        )
            throw(
                ArgumentError(
                    "DuctFiring active_power_limits must be finite with 0 <= min <= max, in MW; got $limits",
                ),
            )
        end
        if get_energy_input_type(energy_input_curve) != EnergyInputType.FUEL
            throw(
                ArgumentError(
                    "DuctFiring energy_input_curve must take FUEL; got $(get_energy_input_type(energy_input_curve))",
                ),
            )
        end
        _check_duct_firing_power_units(energy_input_curve)
        return new{T}(active_power_limits, energy_input_curve)
    end
end

_check_duct_firing_power_units(::EnergyInputCurve{<:ValueCurve, IS.NaturalUnit}) = nothing
_check_duct_firing_power_units(curve::EnergyInputCurve) = throw(
    ArgumentError(
        "DuctFiring energy_input_curve must be on natural units (MW); got power units $(get_power_units(curve))",
    ),
)

"""
    DuctFiring(; active_power_limits, energy_input_curve)

Construct a [`DuctFiring`](@ref). `active_power_limits` is in MW.
"""
function DuctFiring(; active_power_limits, energy_input_curve)
    return DuctFiring(active_power_limits, energy_input_curve)
end

"""Get [`DuctFiring`](@ref) `active_power_limits`, in MW."""
get_active_power_limits(value::DuctFiring) = value.active_power_limits
"""Get [`DuctFiring`](@ref) `energy_input_curve`."""
get_energy_input_curve(value::DuctFiring) = value.energy_input_curve

function _check_hrsg_heat_loss(name, curve::HeatLossCurve{LinearCurve, NaturalUnit})
    fd = get_function_data(curve)
    terms = (get_proportional_term(fd), get_constant_term(fd))
    if !all(t -> isfinite(t) && t >= 0.0, terms)
        throw(
            ArgumentError(
                "CombinedCycleBlock $name: hrsg_heat_loss terms must be finite and not negative; got $(get_value_curve(curve))",
            ),
        )
    end
    return
end

function _check_hrsg_heat_loss(name, curve)
    throw(
        ArgumentError(
            "CombinedCycleBlock $name: hrsg_heat_loss must be a HeatLossCurve with a linear input-output curve on natural units (MW); got $(typeof(curve))",
        ),
    )
end

# A CT exhausts into one HRSG; listing it under two would count its exhaust twice.
function _check_one_hrsg_per_ct(name, hrsg_ct_map)
    hrsgs_of = Dict{Int, Vector{Int}}()
    for (hrsg, ids) in hrsg_ct_map, id in ids
        push!(get!(() -> Int[], hrsgs_of, id), hrsg)
    end
    for (id, hrsgs) in hrsgs_of
        if length(hrsgs) > 1
            throw(
                ArgumentError(
                    "CombinedCycleBlock $name: CT unit id $id is mapped to HRSGs " *
                    "$(sort(hrsgs)); each CT feeds a single HRSG",
                ),
            )
        end
    end
    return
end

"""
Attribute to represent combined cycle generation by block configuration that shares heat recovery converstions.
For aggregate representations consider using [`CombinedCycleFractional`](@ref).

# Arguments
- `name::String`: Name of the combined cycle block
- `configuration::CombinedCycleConfiguration.Value`: Configuration type of the combined cycle
- `heat_recovery_to_steam_factor::Float64`: Factor for heat recovery to steam conversion
- `hrsg_heat_loss::HeatLossCurve`: Heat each HRSG of the block loses per hour, taken from the
  recovered heat, as a function of the output of each committed CT that feeds it. It is a
  linear input-output curve on natural units (MW) with finite, non-negative terms. The constant
  term is the loss per committed CT. The proportional term is the loss per MW of its output.
- `hrsg_ct_map::Dict{Int, Vector{Int}}`: Mapping of HRSG numbers to CT unit ids (CTs as HRSG inputs).
  Each CT exhausts into a single HRSG, so a CT id appears under one HRSG number only.
- `hrsg_ca_map::Dict{Int, Vector{Int}}`: Mapping of HRSG numbers to CA unit ids (CAs as HRSG outputs).
  A CA can receive steam from several HRSGs.
- `duct_firing::Dict{Int, DuctFiring}`: Steam turbine (CA) unit id to its [`DuctFiring`](@ref).
  Empty means no duct firing.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct CombinedCycleBlock <: PowerPlant
    name::String
    configuration::CombinedCycleConfiguration.Value
    heat_recovery_to_steam_factor::Float64
    hrsg_heat_loss::HeatLossCurve{LinearCurve, NaturalUnit}
    hrsg_ct_map::Dict{Int, Vector{Int}}
    hrsg_ca_map::Dict{Int, Vector{Int}}
    duct_firing::Dict{Int, DuctFiring}
    internal::InfrastructureSystemsInternal

    function CombinedCycleBlock(
        name,
        configuration,
        heat_recovery_to_steam_factor,
        hrsg_heat_loss,
        hrsg_ct_map,
        hrsg_ca_map,
        duct_firing,
        internal,
    )
        _check_hrsg_heat_loss(name, hrsg_heat_loss)
        _check_one_hrsg_per_ct(name, hrsg_ct_map)
        return new(
            name,
            configuration,
            heat_recovery_to_steam_factor,
            hrsg_heat_loss,
            hrsg_ct_map,
            hrsg_ca_map,
            duct_firing,
            internal,
        )
    end
end

# Deserialization variant: converts string-keyed dicts from JSON
function CombinedCycleBlock(
    name::String,
    configuration::CombinedCycleConfiguration.Value,
    heat_recovery_to_steam_factor::Float64,
    hrsg_heat_loss::HeatLossCurve,
    hrsg_ct_map::Dict{String, <:Any},
    hrsg_ca_map::Dict{String, <:Any},
    duct_firing::Dict{Int, DuctFiring},
    internal::InfrastructureSystemsInternal,
)
    return CombinedCycleBlock(
        name,
        configuration,
        heat_recovery_to_steam_factor,
        hrsg_heat_loss,
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in hrsg_ct_map
        ),
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in hrsg_ca_map
        ),
        duct_firing,
        internal,
    )
end

# Deserialization variant: configuration is also serialized as a string
function CombinedCycleBlock(
    name::String,
    configuration::String,
    heat_recovery_to_steam_factor::Float64,
    hrsg_heat_loss::HeatLossCurve,
    hrsg_ct_map::Dict{String, <:Any},
    hrsg_ca_map::Dict{String, <:Any},
    duct_firing::Dict{Int, DuctFiring},
    internal::InfrastructureSystemsInternal,
)
    return CombinedCycleBlock(
        name,
        IS.deserialize(CombinedCycleConfiguration, configuration),
        heat_recovery_to_steam_factor,
        hrsg_heat_loss,
        hrsg_ct_map,
        hrsg_ca_map,
        duct_firing,
        internal,
    )
end

"""
    CombinedCycleBlock(; name, configuration, heat_recovery_to_steam_factor, hrsg_heat_loss, hrsg_ct_map, hrsg_ca_map, duct_firing, internal)

Construct a [`CombinedCycleBlock`](@ref).

# Arguments
- `name::String`: Name of the combined cycle block
- `configuration::CombinedCycleConfiguration.Value`: Configuration type of the combined cycle
- `heat_recovery_to_steam_factor::Float64`: (default: `0.0`) Factor for heat recovery to steam conversion
- `hrsg_heat_loss::HeatLossCurve`: (default: zero loss in MMBtu) Heat each HRSG loses per hour as a function of the output of each committed CT that feeds it
- `hrsg_ct_map::AbstractDict`: (default: empty dict) Mapping of HRSG numbers to CT unit ids (CTs as HRSG inputs)
- `hrsg_ca_map::AbstractDict`: (default: empty dict) Mapping of HRSG numbers to CA unit ids (CAs as HRSG outputs)
- `duct_firing::AbstractDict`: (default: empty dict) Steam turbine (CA) unit id to its [`DuctFiring`](@ref)
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function CombinedCycleBlock(;
    name,
    configuration,
    heat_recovery_to_steam_factor = 0.0,
    hrsg_heat_loss = HeatLossCurve(LinearCurve(0.0, 0.0), NaturalUnit(), MMBtu),
    hrsg_ct_map::AbstractDict = Dict{Int, Vector{Int}}(),
    hrsg_ca_map::AbstractDict = Dict{Int, Vector{Int}}(),
    duct_firing::AbstractDict = Dict{Int, DuctFiring}(),
    internal = InfrastructureSystemsInternal(),
)
    return CombinedCycleBlock(
        name,
        configuration,
        heat_recovery_to_steam_factor,
        hrsg_heat_loss,
        hrsg_ct_map,
        hrsg_ca_map,
        duct_firing,
        internal,
    )
end

"""Get [`CombinedCycleBlock`](@ref) `name`."""
get_name(value::CombinedCycleBlock) = value.name
"""Get [`CombinedCycleBlock`](@ref) `configuration`."""
get_configuration(value::CombinedCycleBlock) = value.configuration
"""Get [`CombinedCycleBlock`](@ref) `heat_recovery_to_steam_factor`."""
get_heat_recovery_to_steam_factor(value::CombinedCycleBlock) =
    value.heat_recovery_to_steam_factor
"""Get [`CombinedCycleBlock`](@ref) `hrsg_heat_loss`."""
get_hrsg_heat_loss(value::CombinedCycleBlock) = value.hrsg_heat_loss
"""Get [`CombinedCycleBlock`](@ref) `hrsg_ct_map`."""
get_hrsg_ct_map(value::CombinedCycleBlock) = value.hrsg_ct_map
"""Get [`CombinedCycleBlock`](@ref) `hrsg_ca_map`."""
get_hrsg_ca_map(value::CombinedCycleBlock) = value.hrsg_ca_map
"""Get [`CombinedCycleBlock`](@ref) `duct_firing`: steam turbine (CA) unit id to its
[`DuctFiring`](@ref)."""
get_duct_firing(value::CombinedCycleBlock) = value.duct_firing

"""Whether steam turbine `ca` has a [`DuctFiring`](@ref) in `block`."""
has_duct_firing(block::CombinedCycleBlock, ca::ThermalGen) =
    haskey(block.duct_firing, IS.get_id(ca))

"""Throw an `ArgumentError` unless the unit `id` is a steam turbine (CA) of `block`."""
function _check_duct_firing_unit(
    block::CombinedCycleBlock,
    id::Int,
    context::AbstractString,
)
    if !_in_group_map(get_hrsg_ca_map(block), id)
        throw(
            ArgumentError(
                "$context: duct firing of block $(get_name(block)) names unit id $id, " *
                "which is not a steam turbine (CA) of the block",
            ),
        )
    end
    return
end

"""
The [`DuctFiring`](@ref) of steam turbine `ca` in `block`. Throws when it has none; check
with [`has_duct_firing`](@ref).
"""
function get_duct_firing(block::CombinedCycleBlock, ca::ThermalGen)
    id = IS.get_id(ca)
    if !haskey(block.duct_firing, id)
        throw(
            ArgumentError(
                "Steam turbine $(get_name(ca)) has no duct firing in block $(get_name(block))",
            ),
        )
    end
    return block.duct_firing[id]
end

"""
$(TYPEDSIGNATURES)

Set the [`DuctFiring`](@ref) of steam turbine `ca`, replacing any it had. `ca` must already be
a steam turbine (CA) of `block`; add it with `add_supplemental_attribute!` first.
"""
function set_duct_firing!(block::CombinedCycleBlock, ca::ThermalGen, duct::DuctFiring)
    id = IS.get_id(ca)
    _check_duct_firing_unit(block, id, "set_duct_firing!")
    block.duct_firing[id] = duct
    return
end

"""CT unit id -> HRSG numbers, derived from `hrsg_ct_map`. Each CT feeds a single HRSG."""
get_ct_hrsg_map(value::CombinedCycleBlock) = _reverse_multi_group_map(value.hrsg_ct_map)
"""CA unit id -> HRSG numbers, derived from `hrsg_ca_map`. A CA can receive from several
HRSGs."""
get_ca_hrsg_map(value::CombinedCycleBlock) = _reverse_multi_group_map(value.hrsg_ca_map)

"""
Attribute to represent combined cycle generation when each unit represents a specific configuration and aggregate heat rate.
For block-level representations consider using [`CombinedCycleBlock`](@ref).

# Arguments
- `name::String`: Name of the combined cycle fractional plant
- `configuration::CombinedCycleConfiguration.Value`: Configuration type of the combined cycle
- `operation_exclusion_map::Dict{Int, Vector{Int}}`: Mapping of operation exclusion group numbers to unit ids (only units in the same group can operate simultaneously)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct CombinedCycleFractional <: PowerPlant
    name::String
    configuration::CombinedCycleConfiguration.Value
    operation_exclusion_map::Dict{Int, Vector{Int}}
    internal::InfrastructureSystemsInternal
end

# Deserialization variant: converts string-keyed dicts from JSON
function CombinedCycleFractional(
    name::String,
    configuration::CombinedCycleConfiguration.Value,
    operation_exclusion_map::Dict{String, <:Any},
    internal::InfrastructureSystemsInternal,
)
    return CombinedCycleFractional(
        name,
        configuration,
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in operation_exclusion_map
        ),
        internal,
    )
end

# Deserialization variant: configuration is also serialized as a string
function CombinedCycleFractional(
    name::String,
    configuration::String,
    operation_exclusion_map::Dict{String, <:Any},
    internal::InfrastructureSystemsInternal,
)
    return CombinedCycleFractional(
        name,
        IS.deserialize(CombinedCycleConfiguration, configuration),
        operation_exclusion_map,
        internal,
    )
end

"""
    CombinedCycleFractional(; name, configuration, operation_exclusion_map, internal)

Construct a [`CombinedCycleFractional`](@ref).

# Arguments
- `name::String`: Name of the combined cycle fractional plant
- `configuration::CombinedCycleConfiguration.Value`: Configuration type of the combined cycle
- `operation_exclusion_map::AbstractDict`: (default: empty dict) Mapping of operation exclusion group numbers to unit ids
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function CombinedCycleFractional(;
    name,
    configuration,
    operation_exclusion_map::AbstractDict = Dict{Int, Vector{Int}}(),
    internal = InfrastructureSystemsInternal(),
)
    return CombinedCycleFractional(
        name,
        configuration,
        operation_exclusion_map,
        internal,
    )
end

"""Get [`CombinedCycleFractional`](@ref) `name`."""
get_name(value::CombinedCycleFractional) = value.name
"""Get [`CombinedCycleFractional`](@ref) `configuration`."""
get_configuration(value::CombinedCycleFractional) = value.configuration
"""Get [`CombinedCycleFractional`](@ref) `operation_exclusion_map`."""
get_operation_exclusion_map(value::CombinedCycleFractional) =
    value.operation_exclusion_map
"""Unit id -> exclusion group number, derived from `operation_exclusion_map`."""
get_inverse_operation_exclusion_map(value::CombinedCycleFractional) =
    _reverse_group_map(value.operation_exclusion_map)

"""
Attribute to represent hydro power plants with shared penstocks.

# Arguments
- `name::String`: Name of the hydro power plant
- `penstock_map::Dict{Int, Vector{Int}}`: Mapping of penstock numbers to unit ids (multiple units can share a penstock)
- `unit_group_map::Dict{Int, Vector{Int}}`: Mapping of unit group numbers to unit ids. A unit group is a set of identical units that share their reservoirs. The order of a group's unit ids is the commitment priority, used only when the formulation enforces a commitment order.
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct HydroPowerPlant <: PowerPlant
    name::String
    penstock_map::Dict{Int, Vector{Int}}
    unit_group_map::Dict{Int, Vector{Int}}
    internal::InfrastructureSystemsInternal
end

# Deserialization variant: converts string-keyed dicts from JSON
function HydroPowerPlant(
    name::String,
    penstock_map::Dict{String, <:Any},
    unit_group_map::Dict{String, <:Any},
    internal::InfrastructureSystemsInternal,
)
    return HydroPowerPlant(
        name,
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in penstock_map
        ),
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in unit_group_map
        ),
        internal,
    )
end

"""
    HydroPowerPlant(; name, penstock_map, unit_group_map, internal)

Construct a [`HydroPowerPlant`](@ref).

# Arguments
- `name::String`: Name of the hydro power plant
- `penstock_map::Dict{Int, Vector{Int}}`: (default: empty dict) Mapping of penstock numbers to unit ids
- `unit_group_map::Dict{Int, Vector{Int}}`: (default: empty dict) Mapping of unit group numbers to unit ids. A unit group is a set of identical units that share their reservoirs. The order of a group's unit ids is the commitment priority, used only when the formulation enforces a commitment order.
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function HydroPowerPlant(;
    name::String,
    penstock_map::AbstractDict = Dict{Int, Vector{Int}}(),
    unit_group_map::AbstractDict = Dict{Int, Vector{Int}}(),
    internal::InfrastructureSystemsInternal = InfrastructureSystemsInternal(),
)
    return HydroPowerPlant(name, penstock_map, unit_group_map, internal)
end

"""Get [`HydroPowerPlant`](@ref) `name`."""
get_name(value::HydroPowerPlant) = value.name
"""Get [`HydroPowerPlant`](@ref) `penstock_map`."""
get_penstock_map(value::HydroPowerPlant) = value.penstock_map
"""Get [`HydroPowerPlant`](@ref) `unit_group_map`."""
get_unit_group_map(value::HydroPowerPlant) = value.unit_group_map
"""Unit id -> penstock number, derived from `penstock_map`."""
get_reverse_penstock_map(value::HydroPowerPlant) = _reverse_group_map(value.penstock_map)
"""Unit id -> unit group number, derived from `unit_group_map`."""
get_reverse_unit_group_map(value::HydroPowerPlant) =
    _reverse_group_map(value.unit_group_map)

"""
Attribute to represent renewable power plants.

# Arguments
- `name::String`: Name of the renewable power plant
- `pcc_map::Dict{Int, Vector{Int}}`: Mapping of PCC numbers to unit ids (multiple units can share a PCC)
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct RenewablePowerPlant <: PowerPlant
    name::String
    pcc_map::Dict{Int, Vector{Int}}
    internal::InfrastructureSystemsInternal
end

# Deserialization variant: converts string-keyed dicts from JSON
function RenewablePowerPlant(
    name::String,
    pcc_map::Dict{String, <:Any},
    internal::InfrastructureSystemsInternal,
)
    return RenewablePowerPlant(
        name,
        Dict{Int, Vector{Int}}(
            parse(Int, k) => Int.(v) for (k, v) in pcc_map
        ),
        internal,
    )
end

"""
    RenewablePowerPlant(; name, pcc_map, internal)

Construct a [`RenewablePowerPlant`](@ref). This supports multiple point of common coupling (PCC) connections.

# Arguments
- `name::String`: Name of the renewable power plant
- `pcc_map::Dict{Int, Vector{Int}}`: (default: empty dict) Mapping of PCC numbers to unit ids
- `internal::InfrastructureSystemsInternal`: (default: `InfrastructureSystemsInternal()`) (**Do not modify.**) PowerSystems internal reference
"""
function RenewablePowerPlant(;
    name::String,
    pcc_map::AbstractDict = Dict{Int, Vector{Int}}(),
    internal::InfrastructureSystemsInternal = InfrastructureSystemsInternal(),
)
    return RenewablePowerPlant(name, pcc_map, internal)
end

"""Get [`RenewablePowerPlant`](@ref) `name`."""
get_name(value::RenewablePowerPlant) = value.name
"""Get [`RenewablePowerPlant`](@ref) `pcc_map`."""
get_pcc_map(value::RenewablePowerPlant) = value.pcc_map
"""Unit id -> PCC number, derived from `pcc_map`."""
get_reverse_pcc_map(value::RenewablePowerPlant) = _reverse_group_map(value.pcc_map)

"""
Attribute to represent a hybrid power plant: thermal units, loads, storage, and renewable units
behind one grid interconnection. The plant has one point of common coupling (PCC), at `bus`.
The members are components of the [`System`](@ref) on their own buses. Attach each member with
[`add_supplemental_attribute!`](@ref). The interconnection fields are in natural units: MVA, MW,
and MVAR.

# Arguments
- `name::String`: Name of the hybrid power plant
- `bus::ACBus`: Bus at the point of interconnection of the plant with the grid
- `operation_cost::Union{Nothing, MarketBidCost}`: Cost of the plant when it bids as one
  resource at `bus`. `nothing` when each member bids on its own
- `interconnection_rating::Union{Nothing, Float64}`: Maximum rating of the interconnection in MVA
- `input_active_power_limits::Union{Nothing, MinMax}`: Minimum and maximum active power that the
  plant takes from the grid, in MW
- `output_active_power_limits::Union{Nothing, MinMax}`: Minimum and maximum active power that the
  plant gives to the grid, in MW
- `reactive_power_limits::Union{Nothing, MinMax}`: Minimum and maximum reactive power at the
  interconnection, in MVAR
- `interconnection_efficiency::Union{Nothing, NamedTuple{(:in, :out), Tuple{Float64, Float64}}}`:
  Efficiency [0, 1] of the active power that flows in to and out of the plant at `bus`
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems internal reference
"""
struct HybridPowerPlant <: PowerPlant
    name::String
    bus::ACBus
    operation_cost::Union{Nothing, MarketBidCost}
    interconnection_rating::Union{Nothing, Float64}
    input_active_power_limits::Union{Nothing, MinMax}
    output_active_power_limits::Union{Nothing, MinMax}
    reactive_power_limits::Union{Nothing, MinMax}
    interconnection_efficiency::Union{
        Nothing,
        NamedTuple{(:in, :out), Tuple{Float64, Float64}},
    }
    internal::InfrastructureSystemsInternal
end

"""
    HybridPowerPlant(; name, bus, operation_cost, interconnection_rating, input_active_power_limits, output_active_power_limits, reactive_power_limits, interconnection_efficiency, internal)

Construct a [`HybridPowerPlant`](@ref). `name` and `bus` are required. The other fields default
to `nothing` and a new internal reference. The members are the components that have the plant
as a supplemental attribute. Use [`get_associated_components`](@ref) to read them.
"""
function HybridPowerPlant(;
    name::String,
    bus::ACBus,
    operation_cost = nothing,
    interconnection_rating = nothing,
    input_active_power_limits = nothing,
    output_active_power_limits = nothing,
    reactive_power_limits = nothing,
    interconnection_efficiency = nothing,
    internal::InfrastructureSystemsInternal = InfrastructureSystemsInternal(),
)
    return HybridPowerPlant(
        name,
        bus,
        operation_cost,
        interconnection_rating,
        input_active_power_limits,
        output_active_power_limits,
        reactive_power_limits,
        interconnection_efficiency,
        internal,
    )
end

"""Get [`HybridPowerPlant`](@ref) `name`."""
get_name(value::HybridPowerPlant) = value.name
"""Get [`HybridPowerPlant`](@ref) `bus`."""
get_bus(value::HybridPowerPlant) = value.bus
"""Get [`HybridPowerPlant`](@ref) `operation_cost`."""
get_operation_cost(value::HybridPowerPlant) = value.operation_cost
"""Get [`HybridPowerPlant`](@ref) `interconnection_rating` (MVA)."""
get_interconnection_rating(value::HybridPowerPlant) = value.interconnection_rating
"""Get [`HybridPowerPlant`](@ref) `input_active_power_limits` (MW)."""
get_input_active_power_limits(value::HybridPowerPlant) = value.input_active_power_limits
"""Get [`HybridPowerPlant`](@ref) `output_active_power_limits` (MW)."""
get_output_active_power_limits(value::HybridPowerPlant) = value.output_active_power_limits
"""Get [`HybridPowerPlant`](@ref) `reactive_power_limits` (MVAR)."""
get_reactive_power_limits(value::HybridPowerPlant) = value.reactive_power_limits
"""Get [`HybridPowerPlant`](@ref) `interconnection_efficiency`."""
get_interconnection_efficiency(value::HybridPowerPlant) = value.interconnection_efficiency

# Every plant type below groups its members the same way and differs only in which map
# holds the grouping, what its numbers are called, and which components can be members.
# Those three are stated once per type here; the query/attach/detach bodies are written
# once against them, in the same shape `_push_group_index!` already dispatches.
_group_map(plant::ThermalPowerPlant) = plant.shaft_map
_group_map(plant::HydroPowerPlant) = plant.penstock_map
_group_map(plant::RenewablePowerPlant) = plant.pcc_map
_group_map(plant::CombinedCycleFractional) = plant.operation_exclusion_map

_group_label(::ThermalPowerPlant) = "Shaft number"
_group_label(::HydroPowerPlant) = "Penstock number"
_group_label(::RenewablePowerPlant) = "PCC number"
_group_label(::CombinedCycleFractional) = "Exclusion group"

_group_members(sys::System, plant::ThermalPowerPlant) =
    get_associated_components(sys, plant; component_type = ThermalGen)
_group_members(sys::System, plant::HydroPowerPlant) =
    get_associated_components(sys, plant; component_type = HydroGen)
# A RenewablePowerPlant groups generators and storage alike, so it takes no type filter.
_group_members(sys::System, plant::RenewablePowerPlant) =
    get_associated_components(sys, plant)
_group_members(sys::System, plant::CombinedCycleFractional) =
    get_associated_components(sys, plant; component_type = ThermalGen)

function _get_components_in_group(sys::System, plant::PowerPlant, group_number::Int)
    group_map = _group_map(plant)
    if !haskey(group_map, group_number)
        throw(
            IS.ArgumentError(
                "$(_group_label(plant)) $group_number does not exist in plant $(get_name(plant))",
            ),
        )
    end
    ids = group_map[group_number]
    return filter(c -> IS.get_id(c) in ids, _group_members(sys, plant))
end

function _attach_to_group!(sys::System, component, plant::PowerPlant, group_number::Int)
    id = IS.get_id(component)
    if _in_group_map(_group_map(plant), id)
        throw(
            IS.ArgumentError(
                "$(get_name(component)) is already part of plant $(get_name(plant))",
            ),
        )
    end
    IS.add_supplemental_attribute!(sys.data, component, plant)
    _push_group_index!(component, plant, group_number)
    return
end

function _detach_from_group!(sys::System, component, plant::PowerPlant)
    if !_is_member(component, plant)
        throw(
            IS.ArgumentError(
                "$(get_name(component)) is not part of plant $(get_name(plant))",
            ),
        )
    end
    IS.remove_supplemental_attribute!(sys.data, component, plant)
    _forget_member!(plant, IS.get_id(component))
    return
end

_is_member(component, plant::PowerPlant) =
    _in_group_map(_group_map(plant), IS.get_id(component))

function _is_member(component, plant::CombinedCycleBlock)
    id = IS.get_id(component)
    return _in_group_map(plant.hrsg_ct_map, id) || _in_group_map(plant.hrsg_ca_map, id)
end

function _is_member(component, plant::HybridPowerPlant)
    return any(p -> p === plant, get_supplemental_attributes(HybridPowerPlant, component))
end

"""Drop the id of a removed member from the group maps of `plant`."""
function _forget_member!(plant::PowerPlant, id::Int)
    group_map = _group_map(plant)
    _drop_from_group_map!(group_map, id, _group_indices(group_map, id))
    _drop_unit_group!(plant, id)
    return
end

function _forget_member!(plant::CombinedCycleBlock, id::Int)
    _drop_from_group_map!(plant.hrsg_ct_map, id, _group_indices(plant.hrsg_ct_map, id))
    _drop_from_group_map!(plant.hrsg_ca_map, id, _group_indices(plant.hrsg_ca_map, id))
    delete!(plant.duct_firing, id)
    return
end

_forget_member!(::HybridPowerPlant, ::Int) = nothing

"""Only a `HydroPowerPlant` carries unit groups."""
_drop_unit_group!(::PowerPlant, ::Int) = nothing

function _drop_unit_group!(plant::HydroPowerPlant, id::Int)
    unit_group_map = get_unit_group_map(plant)
    _drop_from_group_map!(unit_group_map, id, _group_indices(unit_group_map, id))
    return
end

"""
    get_components_in_shaft(sys::System, plant::ThermalPowerPlant, shaft_number::Int)

Get all thermal generators connected to a specific shaft in a [`ThermalPowerPlant`](@ref).

# Arguments
- `sys::System`: The system containing the components
- `plant::ThermalPowerPlant`: The thermal power plant
- `shaft_number::Int`: The shaft number to query

# Returns
- `Vector{ThermalGen}`: Vector of thermal generators on the specified shaft

# Throws
- `ArgumentError`: If the shaft number does not exist in the plant
"""
get_components_in_shaft(sys::System, plant::ThermalPowerPlant, shaft_number::Int) =
    _get_components_in_group(sys, plant, shaft_number)

"""
    get_components_in_penstock(sys::System, plant::HydroPowerPlant, penstock_number::Int)

Get all hydro generators connected to a specific penstock in a [`HydroPowerPlant`](@ref).

# Arguments
- `sys::System`: The system containing the components
- `plant::HydroPowerPlant`: The hydro power plant
- `penstock_number::Int`: The penstock number to query

# Returns
- `Vector{Union{HydroTurbine, HydroPumpTurbine}}`: Vector of hydro generators on the specified penstock

# Throws
- `ArgumentError`: If the penstock number does not exist in the plant
"""
get_components_in_penstock(sys::System, plant::HydroPowerPlant, penstock_number::Int) =
    _get_components_in_group(sys, plant, penstock_number)

"""
    get_components_in_unit_group(sys::System, plant::HydroPowerPlant, group_number::Int)

Get all hydro turbines in a specific unit group of a [`HydroPowerPlant`](@ref), in
priority order (the order they were added with [`set_unit_group!`](@ref)).

A unit group is a set of identical units that share their reservoirs.

# Arguments
- `sys::System`: The system containing the components
- `plant::HydroPowerPlant`: The hydro power plant
- `group_number::Int`: The unit group number to query

# Returns
- `Vector{HydroTurbine}`: Vector of hydro turbines in the specified unit group

# Throws
- `ArgumentError`: If the unit group number does not exist in the plant
- `ArgumentError`: If the unit group lists an id that is not a hydro turbine of the plant
"""
function get_components_in_unit_group(
    sys::System,
    plant::HydroPowerPlant,
    group_number::Int,
)
    unit_group_map = get_unit_group_map(plant)
    if !haskey(unit_group_map, group_number)
        throw(
            IS.ArgumentError(
                "Unit group $group_number does not exist in plant $(get_name(plant))",
            ),
        )
    end
    members = Dict{Int, HydroTurbine}(
        IS.get_id(c) => c for
        c in get_associated_components(sys, plant; component_type = HydroTurbine)
    )
    ids = unit_group_map[group_number]
    for id in ids
        if !haskey(members, id)
            throw(
                IS.ArgumentError(
                    "Unit group $group_number of plant $(get_name(plant)) lists unit id $id, which is not a HydroTurbine attached to that plant",
                ),
            )
        end
    end
    return [members[id] for id in ids]
end

"""
    get_components_in_pcc(sys::System, plant::RenewablePowerPlant, pcc_number::Int)

Get all renewable generators and storage devices connected to a specific PCC in a [`RenewablePowerPlant`](@ref).

# Arguments
- `sys::System`: The system containing the components
- `plant::RenewablePowerPlant`: The renewable power plant
- `pcc_number::Int`: The PCC (point of common coupling) number to query

# Returns
- `Vector{Union{RenewableGen, EnergyReservoirStorage}}`: Vector of components on the specified PCC

# Throws
- `ArgumentError`: If the PCC number does not exist in the plant
"""
get_components_in_pcc(sys::System, plant::RenewablePowerPlant, pcc_number::Int) =
    _get_components_in_group(sys, plant, pcc_number)

"""No group index: the plain attribute path (`EmissionsData`, `GeographicInfo`, the
`Outage` types, ...) needs no map update."""
_push_group_index!(::Any, ::SupplementalAttribute, ::Nothing) = nothing

_push_group_index!(component, attribute::ThermalPowerPlant, group_index::Integer) =
    _push_to_group_map!(attribute.shaft_map, IS.get_id(component), group_index)
_push_group_index!(component, attribute::HydroPowerPlant, group_index::Integer) =
    _push_to_group_map!(attribute.penstock_map, IS.get_id(component), group_index)
_push_group_index!(component, attribute::RenewablePowerPlant, group_index::Integer) =
    _push_to_group_map!(attribute.pcc_map, IS.get_id(component), group_index)
"""A hybrid plant keeps no group map: every member shares its one interconnection."""
_push_group_index!(::Any, ::HybridPowerPlant, ::Integer) = nothing
_push_group_index!(component, attribute::CombinedCycleFractional, group_index::Integer) =
    _push_to_group_map!(
        attribute.operation_exclusion_map,
        IS.get_id(component),
        group_index,
    )

"""A CT/CA's HRSG map is chosen by the component's prime mover type."""
function _push_group_index!(
    component::ThermalGen,
    attribute::CombinedCycleBlock,
    group_index::Integer,
)
    id = IS.get_id(component)
    prime_mover = get_prime_mover_type(component)
    if prime_mover == PrimeMovers.CT
        hrsgs = _group_indices(attribute.hrsg_ct_map, id)
        if !isempty(hrsgs)
            throw(
                IS.ArgumentError(
                    "CT $(get_name(component)) already feeds HRSG $(only(hrsgs)) of block " *
                    "$(get_name(attribute)); each CT feeds a single HRSG",
                ),
            )
        end
        _push_to_group_map!(attribute.hrsg_ct_map, id, group_index)
    elseif prime_mover == PrimeMovers.CA
        _push_to_group_map!(attribute.hrsg_ca_map, id, group_index)
    else
        throw(
            IS.ArgumentError(
                "Invalid prime mover type $prime_mover for generator $(get_name(component)). Only CT and CA generators can be added to a CombinedCycleBlock.",
            ),
        )
    end
    return nothing
end

"""Loud fallback: a `group_index` on an attribute type with no group-index dispatch is a
caller bug, not something to attach without recording it."""
function _push_group_index!(::Any, attribute::SupplementalAttribute, group_index::Integer)
    error(
        "$(nameof(typeof(attribute))) carries group_index=$group_index but has no " *
        "group-index dispatch — only ThermalPowerPlant, HydroPowerPlant, " *
        "RenewablePowerPlant, HybridPowerPlant, CombinedCycleBlock, and CombinedCycleFractional accept one",
    )
end

"""
    add_supplemental_attribute!(sys::System, component::ThermalGen, attribute::ThermalPowerPlant; shaft_number::Int)

Add a thermal generator to a [`ThermalPowerPlant`](@ref) by associating it with a shaft number.
This attaches the plant as a supplemental attribute to the generator and records the
generator's id in the plant's shaft map.

# Arguments
- `sys::System`: The system containing the generator
- `component::ThermalGen`: The thermal generator to add to the plant
- `attribute::ThermalPowerPlant`: The thermal power plant
- `shaft_number::Int`: The shaft number to associate with the generator
"""
add_supplemental_attribute!(
    sys::System,
    component::ThermalGen,
    attribute::ThermalPowerPlant;
    shaft_number::Int,
) = _attach_to_group!(sys, component, attribute, shaft_number)

"""
    add_supplemental_attribute!(sys::System, component::Union{HydroPumpTurbine, HydroTurbine}, attribute::HydroPowerPlant; penstock_number::Int)

Add a hydro generator to a [`HydroPowerPlant`](@ref) by associating it with a penstock number.
This attaches the plant as a supplemental attribute to the generator and records the
generator's id in the plant's penstock map.

# Arguments
- `sys::System`: The system containing the generator
- `component::Union{HydroPumpTurbine, HydroTurbine}`: The hydro generator to add to the plant
- `attribute::HydroPowerPlant`: The hydro power plant
- `penstock_number::Int`: The penstock number to associate with the generator
"""
add_supplemental_attribute!(
    sys::System,
    component::Union{HydroPumpTurbine, HydroTurbine},
    attribute::HydroPowerPlant,
    penstock_number::Int,
) = _attach_to_group!(sys, component, attribute, penstock_number)

"""
    add_supplemental_attribute!(sys::System, component::HydroDispatch, attribute::HydroPowerPlant, args...; kwargs...)

Error-throwing overload. HydroDispatch is not supported in a HydroPowerPlant.
"""
function add_supplemental_attribute!(
    ::System,
    ::HydroDispatch,
    ::HydroPowerPlant,
    args...;
    kwargs...,
)
    throw(
        IS.ArgumentError(
            "HydroDispatch is not supported in a HydroPowerPlant. Consider using HydroTurbine instead.",
        ),
    )
end

"""
    add_supplemental_attribute!(sys::System, component::Union{RenewableGen, EnergyReservoirStorage}, attribute::RenewablePowerPlant; pcc_number::Int=1)

Add a renewable generator or storage to a [`RenewablePowerPlant`](@ref) by associating it with a PCC number.
This attaches the plant as a supplemental attribute to the generator and records the
generator's id in the plant's PCC map.

# Arguments
- `sys::System`: The system containing the generator
- `component::Union{RenewableGen, EnergyReservoirStorage}`: The renewable generator or storage to add to the plant
- `attribute::RenewablePowerPlant`: The renewable power plant
- `pcc_number::Int`: (default: 1) The PCC (point of common coupling) number to associate with the generator
"""
add_supplemental_attribute!(
    sys::System,
    component::Union{RenewableGen, EnergyReservoirStorage},
    attribute::RenewablePowerPlant,
    pcc_number::Int,
) = _attach_to_group!(sys, component, attribute, pcc_number)

"""
    add_supplemental_attribute!(sys::System, component::Component, attribute::HybridPowerPlant)

Add a thermal unit, renewable unit, storage, or load to a [`HybridPowerPlant`](@ref).
The bus of the plant must be attached to `sys`. A component belongs to one hybrid plant at most.

# Arguments
- `sys::System`: The system containing the component
- `component::Component`: The thermal unit, renewable unit, storage, or load to add
- `attribute::HybridPowerPlant`: The hybrid power plant

# Throws
- `ArgumentError`: If the component is of another type
- `ArgumentError`: If the bus of the plant is not attached to `sys`
- `ArgumentError`: If the component is already in a hybrid plant
"""
function add_supplemental_attribute!(
    sys::System,
    component::Component,
    attribute::HybridPowerPlant,
)
    _check_attachable(sys, component, attribute, nothing)
    for existing in get_supplemental_attributes(HybridPowerPlant, component)
        throw(
            IS.ArgumentError(
                "$(get_name(component)) is already part of hybrid plant $(get_name(existing))",
            ),
        )
    end
    return IS.add_supplemental_attribute!(sys.data, component, attribute)
end

"""
    remove_supplemental_attribute!(sys::System, component::Union{ThermalGen, ElectricLoad, Storage, RenewableGen}, attribute::HybridPowerPlant)

Remove a member from a [`HybridPowerPlant`](@ref).
"""
remove_supplemental_attribute!(
    sys::System,
    component::Union{ThermalGen, ElectricLoad, Storage, RenewableGen},
    attribute::HybridPowerPlant,
) = _detach_from_group!(sys, component, attribute)

_check_hybrid_group(::HybridPowerPlant, ::Nothing) = nothing
function _check_hybrid_group(plant::HybridPowerPlant, group_indices::Vector{Int})
    if group_indices != [1]
        throw(
            IS.ArgumentError(
                "HybridPowerPlant $(get_name(plant)) has one group, 1; got group indices $group_indices",
            ),
        )
    end
    return
end

function _check_hybrid_member(
    sys::System,
    ::Union{ThermalGen, RenewableGen, Storage, ElectricLoad},
    plant::HybridPowerPlant,
)
    throw_if_not_attached(get_bus(plant), sys)
    return
end

function _check_hybrid_member(::System, component::Component, ::HybridPowerPlant)
    throw(
        IS.ArgumentError(
            "$(nameof(typeof(component))) $(get_name(component)) is not supported in a HybridPowerPlant. Members are thermal units, renewable units, storage, and loads.",
        ),
    )
end

"""
The checks that both attach paths run before they attach: `add_supplemental_attribute!` and
the document import. Most attributes need none.
"""
_check_attachable(::System, ::Any, ::SupplementalAttribute, ::Any) = nothing

function _check_attachable(
    sys::System,
    component::Component,
    plant::HybridPowerPlant,
    group_indices,
)
    _check_hybrid_group(plant, group_indices)
    _check_hybrid_member(sys, component, plant)
    return
end

"""
Throws ArgumentError if the bus of a [`HybridPowerPlant`](@ref) is not attached to `sys`.
"""
function check_hybrid_plant_buses(sys::System)
    for plant in get_supplemental_attributes(HybridPowerPlant, sys)
        bus = get_bus(plant)
        if !is_attached(bus, sys)
            throw(
                IS.ArgumentError(
                    "The bus $(get_name(bus)) of HybridPowerPlant $(get_name(plant)) is not attached to the system",
                ),
            )
        end
    end
    return
end

"""
A component belongs to one hybrid plant at most. The document import checks it after it
attaches every attribute, because it cannot read the stored associations before.
"""
function _check_hybrid_memberships(sys::System)
    owners = Dict{Int, String}()
    for plant in get_supplemental_attributes(HybridPowerPlant, sys)
        for member in get_associated_components(sys, plant)
            id = IS.get_id(member)
            if haskey(owners, id)
                throw(
                    IS.ArgumentError(
                        "$(get_name(member)) is part of hybrid plants $(owners[id]) and $(get_name(plant))",
                    ),
                )
            end
            owners[id] = get_name(plant)
        end
    end
    return
end

"""
    remove_supplemental_attribute!(sys::System, component::ThermalGen, attribute::ThermalPowerPlant)

Remove a thermal generator from a [`ThermalPowerPlant`](@ref).
This removes the plant as a supplemental attribute from the generator and removes the
generator's id from the plant's shaft map.

# Arguments
- `sys::System`: The system containing the generator
- `component::ThermalGen`: The thermal generator to remove from the plant
- `attribute::ThermalPowerPlant`: The thermal power plant
"""
remove_supplemental_attribute!(
    sys::System,
    component::ThermalGen,
    attribute::ThermalPowerPlant,
) = _detach_from_group!(sys, component, attribute)

"""
    remove_supplemental_attribute!(sys::System, component::Union{HydroPumpTurbine, HydroTurbine}, attribute::HydroPowerPlant)

Remove a hydro generator from a [`HydroPowerPlant`](@ref).
This removes the plant as a supplemental attribute from the generator and removes the
generator's id from the plant's penstock map.

# Arguments
- `sys::System`: The system containing the generator
- `component::Union{HydroPumpTurbine, HydroTurbine}`: The hydro generator to remove from the plant
- `attribute::HydroPowerPlant`: The hydro power plant
"""
remove_supplemental_attribute!(
    sys::System,
    component::Union{HydroPumpTurbine, HydroTurbine},
    attribute::HydroPowerPlant,
) = _detach_from_group!(sys, component, attribute)

"""
    set_unit_group!(sys::System, component::HydroTurbine, plant::HydroPowerPlant, group_number::Int)

Add a [`HydroTurbine`](@ref) to a unit group of a [`HydroPowerPlant`](@ref).

A unit group is a set of identical units that share their reservoirs. PowerSystems does
not check either condition; an operations formulation that uses the groups does.

The turbine must already be attached to the plant on a penstock, and a turbine belongs to
at most one unit group.

Units are appended to the group, so **call order is priority order**: the first turbine
set on a group has the highest priority, the next one the second highest, and so on.
The priority is the commitment priority, used only when the formulation enforces a
commitment order.

# Arguments
- `sys::System`: The system containing the turbine
- `component::HydroTurbine`: The hydro turbine to add to the unit group
- `plant::HydroPowerPlant`: The hydro power plant
- `group_number::Int`: The unit group number, created if it does not exist

# Throws
- `ArgumentError`: If the turbine is not attached to the plant
- `ArgumentError`: If the turbine is already in a unit group of the plant
"""
function set_unit_group!(
    ::System,
    component::HydroTurbine,
    plant::HydroPowerPlant,
    group_number::Int,
)
    id = IS.get_id(component)
    if isempty(_group_indices(get_penstock_map(plant), id))
        throw(
            IS.ArgumentError(
                "$(get_name(component)) is not part of plant $(get_name(plant)); attach it to a penstock before setting its unit group",
            ),
        )
    end
    unit_group_map = get_unit_group_map(plant)
    existing_groups = _group_indices(unit_group_map, id)
    if !isempty(existing_groups)
        throw(
            IS.ArgumentError(
                "$(get_name(component)) is already in unit group $(only(existing_groups)) of plant $(get_name(plant))",
            ),
        )
    end
    _push_to_group_map!(unit_group_map, id, group_number)
    return
end

"""
    remove_supplemental_attribute!(sys::System, component::Union{RenewableGen, EnergyReservoirStorage}, attribute::RenewablePowerPlant)

Remove a renewable generator or storage from a [`RenewablePowerPlant`](@ref).
This removes the plant as a supplemental attribute from the generator and removes the
generator's id from the plant's PCC map.

# Arguments
- `sys::System`: The system containing the generator
- `component::Union{RenewableGen, EnergyReservoirStorage}`: The renewable generator or storage to remove from the plant
- `attribute::RenewablePowerPlant`: The renewable power plant
"""
remove_supplemental_attribute!(
    sys::System,
    component::Union{RenewableGen, EnergyReservoirStorage},
    attribute::RenewablePowerPlant,
) = _detach_from_group!(sys, component, attribute)

"""
    add_supplemental_attribute!(sys::System, component::ThermalGen, attribute::CombinedCycleBlock; hrsg_number::Int)

Add a thermal generator to a [`CombinedCycleBlock`](@ref) by associating it with an HRSG number.
Only generators with CT (combustion turbine as HRSG input) or CA (combined cycle steam part as HRSG output)
prime mover types can be added. A CT feeds a single HRSG, so adding it to a second HRSG of the
same block throws; a CA can be added to several HRSGs.

# Arguments
- `sys::System`: The system containing the generator
- `component::ThermalGen`: The thermal generator to add to the block (must have prime mover type CT or CA)
- `attribute::CombinedCycleBlock`: The combined cycle block
- `hrsg_number::Int`: The HRSG number to associate with the generator
"""
function add_supplemental_attribute!(
    sys::System,
    component::ThermalGen,
    attribute::CombinedCycleBlock;
    hrsg_number::Int,
)
    id = IS.get_id(component)
    ct_hrsgs = _group_indices(attribute.hrsg_ct_map, id)
    ca_hrsgs = _group_indices(attribute.hrsg_ca_map, id)
    if hrsg_number in ct_hrsgs || hrsg_number in ca_hrsgs
        throw(
            IS.ArgumentError(
                "Generator $(get_name(component)) is already part of block $(get_name(attribute)) with $(hrsg_number)",
            ),
        )
    end
    # _push_group_index! owns the CT/CA prime-mover validation, so it runs first: a
    # rejected generator must not leave an association behind.
    _push_group_index!(component, attribute, hrsg_number)
    # IS holds a single association per (component, attribute) pair, so a CT or CA
    # already feeding one HRSG must not be attached again when it feeds a second.
    if isempty(ct_hrsgs) && isempty(ca_hrsgs)
        IS.add_supplemental_attribute!(sys.data, component, attribute)
    end
    return
end

"""
    remove_supplemental_attribute!(sys::System, component::ThermalGen, attribute::CombinedCycleBlock)

Remove a thermal generator from a [`CombinedCycleBlock`](@ref).
This removes the block as a supplemental attribute from the generator and removes the
generator's id from the block's HRSG maps.

# Arguments
- `sys::System`: The system containing the generator
- `component::ThermalGen`: The thermal generator to remove from the block
- `attribute::CombinedCycleBlock`: The combined cycle block
"""
remove_supplemental_attribute!(
    sys::System,
    component::ThermalGen,
    attribute::CombinedCycleBlock,
) = _detach_from_group!(sys, component, attribute)

"""
    add_supplemental_attribute!(sys::System, component::ThermalGen, attribute::CombinedCycleFractional; exclusion_group::Int)

Add a thermal generator to a [`CombinedCycleFractional`](@ref) by associating it with an exclusion group number.
Only generators with CC (combined cycle) prime mover type can be added.

# Arguments
- `sys::System`: The system containing the generator
- `component::ThermalGen`: The thermal generator to add to the plant (must have prime mover type CC)
- `attribute::CombinedCycleFractional`: The combined cycle fractional plant
- `exclusion_group::Int`: The exclusion group number to associate with the generator
"""
function add_supplemental_attribute!(
    sys::System,
    component::ThermalGen,
    attribute::CombinedCycleFractional;
    exclusion_group::Int,
)
    id = IS.get_id(component)
    existing_groups = _group_indices(attribute.operation_exclusion_map, id)
    if !isempty(existing_groups)
        throw(
            IS.ArgumentError(
                "Generator $(get_name(component)) is already part of plant $(get_name(attribute)) \
                under exclusion group $(only(existing_groups))",
            ),
        )
    end
    prime_mover = get_prime_mover_type(component)
    if prime_mover != PrimeMovers.CC
        throw(
            IS.ArgumentError(
                "Invalid prime mover type $prime_mover for generator $(get_name(component)). Only CC generators can be added to a CombinedCycleFractional.",
            ),
        )
    end
    IS.add_supplemental_attribute!(sys.data, component, attribute)
    _push_group_index!(component, attribute, exclusion_group)
    return
end

"""
    remove_supplemental_attribute!(sys::System, component::ThermalGen, attribute::CombinedCycleFractional)

Remove a thermal generator from a [`CombinedCycleFractional`](@ref).
This removes the plant as a supplemental attribute from the generator and removes the
generator's id from the plant's exclusion maps.

# Arguments
- `sys::System`: The system containing the generator
- `component::ThermalGen`: The thermal generator to remove from the plant
- `attribute::CombinedCycleFractional`: The combined cycle fractional plant
"""
remove_supplemental_attribute!(
    sys::System,
    component::ThermalGen,
    attribute::CombinedCycleFractional,
) = _detach_from_group!(sys, component, attribute)

"""
    get_components_in_exclusion_group(sys::System, plant::CombinedCycleFractional, exclusion_group::Int)

Get all thermal generators in a specific exclusion group of a [`CombinedCycleFractional`](@ref).

# Arguments
- `sys::System`: The system containing the components
- `plant::CombinedCycleFractional`: The combined cycle fractional plant
- `exclusion_group::Int`: The exclusion group number to query

# Returns
- `Vector{ThermalGen}`: Vector of thermal generators in the specified exclusion group

# Throws
- `ArgumentError`: If the exclusion group does not exist in the plant
"""
get_components_in_exclusion_group(
    sys::System,
    plant::CombinedCycleFractional,
    exclusion_group::Int,
) = _get_components_in_group(sys, plant, exclusion_group)
