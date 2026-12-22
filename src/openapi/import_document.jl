# Hand-written (not generated): the document-level OpenAPI import path. Builds a `System`
# from an already-`JSON.parsefile`'d document by driving the per-component `from_openapi`
# methods (generated in `src/models/generated/`, hand-written in `src/openapi/import_handwritten.jl`)
# in dependency order, then attaches reserve membership, time series, and (where a
# converter exists) supplemental attributes.
#
# The export direction (`to_openapi(sys; ...)`) mirrors this file in src/openapi/export_document.jl.

# ── Dependency-ordered component pass ───────────────────────────────────────────
"""
Topology first, then arcs and branches, then injectors, then reserves. `TransformerCircuit` is
the one `addable = false` entry — a `DeviceParameter` embedded in `TwoWindingTransformer.circuit`
or one of `ThreeWindingTransformer.{primary,secondary,tertiary}_circuit`, never a
standalone System component, but still registered in `OpenAPIRefs` so the transformer
that references it can resolve it.
`TransmissionInterface` (an `OperationalPolicy`) is placed after them: its members come from
`service_associations` rows and are set before the interface is added.
"""
const DOCUMENT_PLAN = [
    (po_type = PO.Area, psy_type = Area, key = "Area", addable = true),
    (po_type = PO.LoadZone, psy_type = LoadZone, key = "LoadZone", addable = true),
    (po_type = PO.ACBus, psy_type = ACBus, key = "ACBus", addable = true),
    (po_type = PO.DCBus, psy_type = DCBus, key = "DCBus", addable = true),
    (po_type = PO.Arc, psy_type = Arc, key = "Arc", addable = true),
    (po_type = PO.Line, psy_type = Line, key = "Line", addable = true),
    (
        po_type = PO.GenericArcImpedance, psy_type = GenericArcImpedance,
        key = "GenericArcImpedance", addable = true,
    ),
    (
        po_type = PO.DiscreteControlledACBranch, psy_type = DiscreteControlledACBranch,
        key = "DiscreteControlledACBranch", addable = true,
    ),
    (
        po_type = PO.SeriesCompensator, psy_type = SeriesCompensator,
        key = "SeriesCompensator", addable = true,
    ),
    (
        po_type = PO.TransformerCircuit, psy_type = TransformerCircuit,
        key = "TransformerCircuit", addable = false,
    ),
    (
        po_type = PO.TwoWindingTransformer, psy_type = TwoWindingTransformer,
        key = "TwoWindingTransformer", addable = true,
    ),
    (
        po_type = PO.ThreeWindingTransformer, psy_type = ThreeWindingTransformer,
        key = "ThreeWindingTransformer", addable = true,
    ),
    # After Area: its only references are `from_area`/`to_area`.
    (
        po_type = PO.AreaInterchange, psy_type = AreaInterchange,
        key = "AreaInterchange",
        addable = true,
    ),
    (
        po_type = PO.ThermalStandard, psy_type = ThermalStandard,
        key = "ThermalStandard",
        addable = true,
    ),
    (
        po_type = PO.ThermalMultiStart, psy_type = ThermalMultiStart,
        key = "ThermalMultiStart",
        addable = true,
    ),
    (
        po_type = PO.LogicalGenerationUnit, psy_type = LogicalGenerationUnit,
        key = "LogicalGenerationUnit", addable = true,
    ),
    (po_type = PO.PowerLoad, psy_type = PowerLoad, key = "PowerLoad", addable = true),
    (
        po_type = PO.StandardLoad,
        psy_type = StandardLoad,
        key = "StandardLoad",
        addable = true,
    ),
    (
        po_type = PO.InterruptiblePowerLoad, psy_type = InterruptiblePowerLoad,
        key = "InterruptiblePowerLoad", addable = true,
    ),
    (
        po_type = PO.InterruptibleStandardLoad, psy_type = InterruptibleStandardLoad,
        key = "InterruptibleStandardLoad", addable = true,
    ),
    (
        po_type = PO.ShiftablePowerLoad, psy_type = ShiftablePowerLoad,
        key = "ShiftablePowerLoad", addable = true,
    ),
    (po_type = PO.MotorLoad, psy_type = MotorLoad, key = "MotorLoad", addable = true),
    (po_type = PO.Source, psy_type = Source, key = "Source", addable = true),
    (
        po_type = PO.InterconnectingConverter, psy_type = InterconnectingConverter,
        key = "InterconnectingConverter", addable = true,
    ),
    (
        po_type = PO.ExponentialLoad, psy_type = ExponentialLoad,
        key = "ExponentialLoad", addable = true,
    ),
    (
        po_type = PO.FixedAdmittance, psy_type = FixedAdmittance,
        key = "FixedAdmittance",
        addable = true,
    ),
    (
        po_type = PO.SwitchedAdmittance, psy_type = SwitchedAdmittance,
        key = "SwitchedAdmittance",
        addable = true,
    ),
    (
        po_type = PO.FACTSControlDevice, psy_type = FACTSControlDevice,
        key = "FACTSControlDevice",
        addable = true,
    ),
    (
        po_type = PO.HydroTurbine, psy_type = HydroTurbine, key = "HydroTurbine",
        addable = true,
    ),
    (
        po_type = PO.HydroDispatch, psy_type = HydroDispatch, key = "HydroDispatch",
        addable = true,
    ),
    (
        po_type = PO.HydroPumpTurbine, psy_type = HydroPumpTurbine,
        key = "HydroPumpTurbine", addable = true,
    ),
    # After BOTH `HydroUnit` subtypes: `upstream_turbines`/`downstream_turbines` resolve
    # through `_hydro_units`, so a reservoir pointing at a pump turbine cannot be converted
    # before `HydroPumpTurbine` is registered.
    (
        po_type = PO.HydroReservoir, psy_type = HydroReservoir, key = "HydroReservoir",
        addable = true,
    ),
    (
        po_type = PO.RenewableDispatch, psy_type = RenewableDispatch,
        key = "RenewableDispatch", addable = true,
    ),
    (
        po_type = PO.RenewableNonDispatch, psy_type = RenewableNonDispatch,
        key = "RenewableNonDispatch", addable = true,
    ),
    (
        po_type = PO.SynchronousCondenser, psy_type = SynchronousCondenser,
        key = "SynchronousCondenser", addable = true,
    ),
    (
        po_type = PO.EnergyReservoirStorage, psy_type = EnergyReservoirStorage,
        key = "EnergyReservoirStorage", addable = true,
    ),
    (
        po_type = PO.TwoTerminalGenericHVDCLine, psy_type = TwoTerminalGenericHVDCLine,
        key = "TwoTerminalGenericHVDCLine", addable = true,
    ),
    (
        po_type = PO.TModelHVDCLine, psy_type = TModelHVDCLine, key = "TModelHVDCLine",
        addable = true,
    ),
    (
        po_type = PO.TwoTerminalLCCLine, psy_type = TwoTerminalLCCLine,
        key = "TwoTerminalLCCLine", addable = true,
    ),
    (
        po_type = PO.TwoTerminalVSCLine, psy_type = TwoTerminalVSCLine,
        key = "TwoTerminalVSCLine", addable = true,
    ),
    (
        po_type = PO.OnlineReserve, psy_type = OnlineReserve, key = "OnlineReserve",
        addable = true,
    ),
    (
        po_type = PO.OfflineReserve, psy_type = OfflineReserve, key = "OfflineReserve",
        addable = true,
    ),
    (
        po_type = PO.GroupReserve, psy_type = GroupReserve, key = "GroupReserve",
        addable = true,
    ),
    (
        po_type = PO.TransmissionInterface, psy_type = TransmissionInterface,
        key = "TransmissionInterface", addable = true,
    ),
    (
        po_type = PO.MutuallyExclusiveUnits, psy_type = MutuallyExclusiveUnits,
        key = "MutuallyExclusiveUnits", addable = true,
    ),
    # After the reserves it regulates; membership arrives as service_associations rows.
    (po_type = PO.AGC, psy_type = AGC, key = "AGC", addable = true),
    # Hub membership (member buses) arrives as trading_hub_associations rows, the same
    # shape as service membership above.
    (po_type = PO.TradingHub, psy_type = TradingHub, key = "TradingHub", addable = true),
    # After every settlement-point candidate (Area, LoadZone, ACBus) and TradingHub: a
    # VirtualParticipant's `settlement_point` and hub membership both resolve by reference.
    (
        po_type = PO.VirtualParticipant, psy_type = VirtualParticipant,
        key = "VirtualParticipant", addable = true,
    ),
    # After every Topology candidate (Area, LoadZone, ACBus, DCBus, Arc) and TradingHub: a
    # PointToPointBid's `from`/`to` terminals resolve by reference to either.
    (
        po_type = PO.PointToPointBid, psy_type = PointToPointBid,
        key = "PointToPointBid", addable = true,
    ),
]

"""
`DOCUMENT_PLAN`'s document-facing key must be unique — two entries sharing a key would make
[`_check_no_unconverted_component_types`](@ref)'s membership test and the dependency-ordered
component pass ambiguous about which converter owns that key. Checked with `allunique` before
being wrapped in a `Set` (rather than letting the `Set` construction silently collapse a
duplicate) so a future entry that copy-pastes an existing key errors, naming the offender,
instead of quietly losing one type's converter.
"""
function _document_plan_keys(plan)
    keys_in_order = [p.key for p in plan]
    if !allunique(keys_in_order)
        duplicate = first(k for k in keys_in_order if count(==(k), keys_in_order) > 1)
        error(
            "DOCUMENT_PLAN: duplicate key \"$duplicate\" — every entry must have a unique " *
            "document-facing key",
        )
    end
    return Set(keys_in_order)
end

const DOCUMENT_PLAN_KEYS = _document_plan_keys(DOCUMENT_PLAN)

"""
The dynamics function block types, base machines before the saturation machines that name
them. Derived from the type hierarchy, not listed: a new block type is converted (or fails
loudly for lack of a converter) with no edit here. `DynamicGenerator` and `DynamicInverter`
are parametric, so `get_all_concrete_subtypes` omits them; they are named in
[`DYNAMIC_INJECTION_TYPES`](@ref).
"""
const DYNAMIC_BLOCK_TYPES = let types = IS.get_all_concrete_subtypes(DynamicComponent)
    vcat(
        filter(T -> !hasfield(T, :base_machine), types),
        filter(T -> hasfield(T, :base_machine), types),
    )
end

"""The dynamic injection types: the two parametric ones plus every concrete leaf."""
const DYNAMIC_INJECTION_TYPES = vcat(
    [DynamicGenerator, DynamicInverter],
    IS.get_all_concrete_subtypes(DynamicInjection),
)

"""Document keys of every dynamics type, which share their PSY type's name."""
const DYNAMICS_PLAN_KEYS = Set(
    string(nameof(T)) for
    T in Iterators.flatten((DYNAMIC_BLOCK_TYPES, DYNAMIC_INJECTION_TYPES))
)

# `from_openapi` dispatches on the PO type alone, so `psy_type` no longer reaches the
# import call — its only remaining consumer is the `is_document_exportable` loop below.
# Nothing at run time would notice an entry naming the wrong one, so the pairing is checked
# in `test_openapi_document.jl` ("DOCUMENT_PLAN: converters match the declared pair"): both
# that the converters exist in both directions and that `from_openapi` on the `po_type`
# actually returns the `psy_type`.
#
# That check is deliberately a test rather than a load-time assertion. `generate_structs`
# runs inside `PowerSystems`, so an assertion that fires on stale generated code would make
# the module unloadable and take regeneration — the only way to fix it — down with it.

"""
Whether a component type can be written to an OpenAPI document.

`false` for everything by default, and `true` only for the types [`DOCUMENT_PLAN`](@ref) names —
the methods below are generated from that list, so adding a converter there is the single edit
that makes a type exportable.

A trait rather than a membership test against a list of types, so the check dispatches and stays
extensible: a package adding its own converter adds its own method.

Used by [`warn_unexportable_components`](@ref) on the export path. Dynamic injections are
exportable, with their function blocks: see [`DYNAMIC_INJECTION_TYPES`](@ref).
"""
is_document_exportable(::Component) = false
is_document_exportable(::DynamicInjection) = true

for (_po_type, psy_type, _key, _addable) in DOCUMENT_PLAN
    @eval is_document_exportable(::$psy_type) = true
end

"""Error, naming every offending type, when the document declares a component type with
no registered `from_openapi` converter — psy6 forbids silently skipping unconverted
types."""
function _check_no_unconverted_component_types(components::AbstractDict)
    unconverted = sort([
        k for k in keys(components) if
        !(k in DOCUMENT_PLAN_KEYS) && !(k in DYNAMICS_PLAN_KEYS)
    ])
    isempty(unconverted) || error(
        "from_openapi(System, doc): document declares component type(s) with no " *
        "registered from_openapi converter: $(join(unconverted, ", ")) — every " *
        "component type present in the document must be converted, not skipped",
    )
    return nothing
end

# ── document `ext` ──────────────────────────────────────────────────────────────
# `doc.ext[component_id]` is a producer-side escape hatch for source columns no schema field
# claims. It is merged onto the constructed component's own `ext` dict rather than validated
# against an allow-list — the data survives the import, and whether a column deserves a real
# schema field is a producer-side/schema question, not an import-time error.
#
# `Arc`/`TransformerCircuit`/`TransmissionInterface` carry no `ext` field at all (mirroring the
# same exception on the export side, `_collect_dropped_ext!` in export_document.jl) — nothing
# to merge into, so those overloads are no-ops rather than an error about a missing getter.

_merge_doc_ext!(::Arc, ::AbstractDict) = nothing
_merge_doc_ext!(::TransformerCircuit, ::AbstractDict) = nothing
_merge_doc_ext!(::TransmissionInterface, ::AbstractDict) = nothing
function _merge_doc_ext!(component, extras::AbstractDict)
    ext = get_ext(component)
    for (k, v) in extras
        ext[k] = v
    end
    return nothing
end

# ── service membership dispatch ─────────────────────────────────────────────────
# (device-first `add_service!`, not re-adding the service). Service membership is a row in
# its own `service_associations` table; `load_supplemental_attribute_associations!` in
# `sqlite_load.jl` is what routes a row here. The membership dispatch itself stays dispatch
# rather than an `attribute_type` string comparison.

_prepare_document_component!(::Any, ::Any, ::OpenAPIRefs, ::PC.SystemDocument) = nothing

"""Turn the wire `direction_mapping` (member name => direction) into member id => direction."""
function _direction_mapping_from_names(tx::TransmissionInterface, props::AbstractDict)
    mapping = Dict{Int, Int}()
    for (name, direction) in props
        matches = [m for m in get_branches(tx) if get_name(m) == name]
        if length(matches) != 1
            throw(
                ArgumentError(
                    "TransmissionInterface $(get_name(tx)): direction_mapping key \"$(name)\" matches $(length(matches)) member branches. It must match exactly one.",
                ),
            )
        end
        mapping[IS.get_id(only(matches))] = direction
    end
    return mapping
end

"""Set the interface's members from its `service_associations` rows before the interface is
added, so the addition check sees them. The rows are replayed later and skipped."""
function _prepare_document_component!(
    tx::TransmissionInterface,
    po::PO.TransmissionInterface,
    refs::OpenAPIRefs,
    doc::PC.SystemDocument,
)
    members = Branch[]
    for row in doc.service_associations
        if Int(row.service_id) != Int(po.id)
            continue
        end
        entity_id = Int(row.entity_id)
        if !has_ref(refs, entity_id)
            error(
                "TransmissionInterface $(po.name): service_associations row names " *
                "entity_id=$entity_id, which is not loaded before the interface",
            )
        end
        push!(members, refs[entity_id])
    end
    set_branches!(tx, members)
    set_direction_mapping!(
        tx,
        _direction_mapping_from_names(tx, po.direction_mapping.additional_properties),
    )
    return
end

"""Device contributing to a (non-group) reserve: attach via
the System-aware 3-arg `add_service!`, which validates both sides are already attached."""
_attach_service_membership!(entity::Device, service::Service, sys::System) =
    add_service!(entity, service, sys)

"""Service (e.g. an `OnlineReserve`) contributing to a `GroupReserve`: `add_service!` has
no overload for `GroupReserve`, so membership is recorded by pushing onto
`contributing_services` directly, mirroring the reference prototype."""
function _attach_service_membership!(entity::Service, group::GroupReserve, ::System)
    push!(get_contributing_services(group), entity)
    return nothing
end

"""Reserve regulated by an `AGC`: same shape as `GroupReserve` above — `add_service!` has no
overload for it either, and `AGC.reserves` has no schema field precisely because this
membership is a `service_associations` row rather than an inline array."""
function _attach_service_membership!(entity::Reserve, agc::AGC, ::System)
    push!(get_reserves(agc), entity)
    return nothing
end

"""Branch row of a `TransmissionInterface`: `_prepare_document_component!` already attached it."""
_attach_service_membership!(::Branch, ::TransmissionInterface, ::System) = nothing

function _attach_service_membership!(entity, service, ::System)
    error(
        "from_openapi(System, doc): unmapped service membership pair — entity=" *
        "$(typeof(entity)) service=$(typeof(service))",
    )
end

# ── trading hub membership dispatch ─────────────────────────────────────────────
# Hub membership arrives as rows in the document's own `trading_hub_associations` table
# rather than an inline array on `TradingHub`, so each `entity_id` is attached by type here.

"""Attach a member bus to `hub`."""
function _attach_trading_hub_membership!(entity::ACBus, hub::TradingHub, sys::System)
    throw_if_not_attached(entity, sys)
    throw_if_not_attached(hub, sys)
    add_hub_bus_internal!(hub, entity)
    return nothing
end

"""Record `entity` as settling at `hub`."""
function _attach_trading_hub_membership!(
    entity::VirtualParticipant,
    hub::TradingHub,
    ::System,
)
    add_trading_hub_internal!(entity, hub)
    return nothing
end

function _attach_trading_hub_membership!(entity, hub, ::System)
    error(
        "from_openapi(System, doc): unmapped trading hub membership pair — entity=" *
        "$(typeof(entity)) hub=$(typeof(hub))",
    )
end

# ── Supplemental attributes ─────────────────────────────────────────────────────
# Per-type converters below exist for every attribute PSY hand-writes a constructor for
# AND that has a PO analogue: EmissionsData, GeometricDistributionForcedOutage,
# FixedForcedOutage, PlannedOutage, ThermalPowerPlant, HydroPowerPlant,
# RenewablePowerPlant, CombinedCycleBlock, CombinedCycleFractional, ImpedanceCorrectionData,
# and the Core GeographicInfo. `Substation`'s converter pair lives next to its hand-written
# struct in `src/substation.jl`.
#
# Same shape as the generated converters: dispatch on the concrete PO value, not on a target
# `::Type` or an `attribute_type` string — the document's flat `supplemental_attributes`
# array carries no per-row type, but `PowerCoreOpenAPIModels` has already resolved each row
# through `SupplementalAttributeAssociation.attribute_type` and its type registry, so the
# type is known here and Julia's dispatch replaces what used to be a parallel string table
# in this file. None of these embed unit-converted fields, so unlike the per-component
# converters they take no `::ComponentBaseUnit`/`::NaturalUnit` marker argument. Every method
# takes `refs` so the attribute walk (`load_supplemental_attribute_associations!` in
# sqlite_load.jl) can call one
# signature uniformly; only the three `Outage` types read it, to resolve document-id
# `monitored_components` into the UUIDs PSY stores.

_monitored_id(component::Component) = IS.get_id(component)
_monitored_id(interchange::AreaInterchange) = _throw_monitored_interchange(interchange)

"""Resolve document ids to UUIDs for an `Outage`'s `monitored_components`; an
absent/omitted field means none declared and maps to an empty vector, matching the PSY
constructors' own default — not an error to guard against."""
function _monitored_component_uuids(refs::OpenAPIRefs, ids::Union{Nothing, IC.Absent})
    return Int[]
end
function _monitored_component_uuids(refs::OpenAPIRefs, ids)
    return Int[_monitored_id(refs[Int(id)]) for id in ids]
end

function from_openapi(po::PO.EmissionsData, ::OpenAPIRefs)
    return EmissionsData(;
        name = po.name,
        pollutant = PollutantType.Value(po.pollutant.value),
        emission_rate = convert_cost(po.emission_rate),
        basis = EmissionBasis.Value(po.basis.value),
        start_up_adder = _or_default(po.start_up_adder, 0.0),
        mass_unit = MassUnit.Value(po.mass_unit.value),
        energy_unit = EnergyUnit.Value(po.energy_unit.value),
        gwp = _or_default(po.gwp, 1.0),
        available = po.available,
    )
end

function from_openapi(po::PO.GeometricDistributionForcedOutage, refs::OpenAPIRefs)
    return GeometricDistributionForcedOutage(;
        mean_time_to_recovery = po.mean_time_to_recovery,
        outage_transition_probability = po.outage_transition_probability,
        monitored_components = _monitored_component_uuids(refs, po.monitored_components),
        identifier = _or_default(po.identifier, nothing),
    )
end

function from_openapi(po::PO.PlannedOutage, refs::OpenAPIRefs)
    return PlannedOutage(;
        outage_schedule = po.outage_schedule,
        identifier = _or_default(po.identifier, nothing),
    )
end

function from_openapi(po::PO.FixedForcedOutage, refs::OpenAPIRefs)
    return FixedForcedOutage(;
        outage_status = po.outage_status,
        monitored_components = _monitored_component_uuids(refs, po.monitored_components),
        identifier = _or_default(po.identifier, nothing),
    )
end

from_openapi(po::PO.ThermalPowerPlant, ::OpenAPIRefs) =
    ThermalPowerPlant(; name = po.name)
"""An omitted or null `unit_group_map` means no unit groups."""
_unit_group_map(::Union{Nothing, IC.Absent}) = Dict{String, Vector{Int}}()
_unit_group_map(po::PO.HydroPowerPlantUnitGroupMap) = po.additional_properties

# The penstock map starts empty and is filled by the PlantAssociation rows; the unit
# group map arrives whole, string-keyed, and the constructor parses it.
function from_openapi(po::PO.HydroPowerPlant, ::OpenAPIRefs)
    return HydroPowerPlant(
        po.name,
        Dict{String, Vector{Int}}(),
        _unit_group_map(po.unit_group_map),
        InfrastructureSystemsInternal(),
    )
end
from_openapi(po::PO.RenewablePowerPlant, ::OpenAPIRefs) =
    RenewablePowerPlant(; name = po.name)

# The plant carries no `power_units` or `base_power`: its interconnection fields are in
# natural units on the wire and in the struct. Members arrive as `PlantAssociation` rows.
function from_openapi(po::PO.HybridPowerPlant, refs::OpenAPIRefs)
    return HybridPowerPlant(;
        name = po.name,
        bus = resolve_ref(refs, po.bus, ACBus),
        operation_cost = _optional_curve(po.operation_cost),
        interconnection_rating = _or_default(po.interconnection_rating, nothing),
        input_active_power_limits = _or_default(po.input_active_power_limits, nothing),
        output_active_power_limits = _or_default(po.output_active_power_limits, nothing),
        reactive_power_limits = _or_default(po.reactive_power_limits, nothing),
        interconnection_efficiency = _or_default(po.interconnection_efficiency, nothing),
    )
end

function from_openapi(po::PO.CombinedCycleBlock, refs::OpenAPIRefs)
    return CombinedCycleBlock(;
        name = po.name,
        configuration = CombinedCycleConfiguration.Value(po.configuration.value),
        heat_recovery_to_steam_factor = po.heat_recovery_to_steam_factor,
        hrsg_heat_loss = _hrsg_heat_loss_from_wire(po.hrsg_heat_loss),
        duct_firing = _duct_firing_from_openapi(po.name, po.duct_firing, refs),
    )
end

_hrsg_heat_loss_from_wire(::Union{Nothing, IC.Absent}) = _zero_hrsg_heat_loss()

function _hrsg_heat_loss_from_wire(curve::PC.HeatLossCurve)
    return HeatLossCurve(
        _hvdc_loss_curve(_unwrap_oneof(curve.value_curve)),
        _power_units_marker("HeatLossCurve", "", curve.power_units),
        _energy_unit_from_wire(_ENERGY_INPUT_QUANTITY_FROM_WIRE, curve.energy_input_units),
    )
end

_duct_firing_from_openapi(::String, ::Union{Nothing, IC.Absent}, ::OpenAPIRefs) =
    Dict{Int, DuctFiring}()

# Components are imported under their document ids, so `unit_id` is the steam turbine's IS id.
function _duct_firing_from_openapi(
    block_name::String,
    rows::Vector{PO.DuctFiring},
    refs::OpenAPIRefs,
)
    duct_firing = Dict{Int, DuctFiring}()
    for row in rows
        unit_id = Int(row.unit_id)
        has_ref(refs, unit_id) || error(
            "from_openapi: duct firing of block $block_name names unresolved unit_id=$unit_id",
        )
        haskey(duct_firing, unit_id) && error(
            "from_openapi: block $block_name has more than one duct firing for unit_id=$unit_id",
        )
        duct_firing[unit_id] = DuctFiring(;
            active_power_limits = _from_wire(row.active_power_limits),
            energy_input_curve = convert_cost(row.energy_input_curve, get_store(refs)),
        )
    end
    return duct_firing
end

"""Checks that need the plant associations, so they run after
`load_supplemental_attribute_associations!`. They apply to the plant types that have such a
rule; every other attribute passes."""
_finish_plant_import!(::OpenAPIRefs, po) = nothing

function _finish_plant_import!(refs::OpenAPIRefs, po::PO.CombinedCycleBlock)
    block = refs[Int(po.id)]
    for unit_id in keys(get_duct_firing(block))
        _check_duct_firing_unit(block, unit_id, "from_openapi")
    end
    return nothing
end

function _finish_plant_import!(refs::OpenAPIRefs, po::PO.HydroPowerPlant)
    plant = refs[Int(po.id)]
    seen = Set{Int}()
    for (group, ids) in get_unit_group_map(plant), id in ids
        _is_penstock_turbine(refs, plant, id) || error(
            "from_openapi: unit group $group of plant $(get_name(plant)) names id $id, " *
            "which is not a HydroTurbine on a penstock of the plant",
        )
        id in seen && error(
            "from_openapi: plant $(get_name(plant)) names turbine id $id in more than one " *
            "unit group position; a turbine belongs to at most one unit group",
        )
        push!(seen, id)
    end
    return nothing
end

function _is_penstock_turbine(refs::OpenAPIRefs, plant::HydroPowerPlant, id::Int)
    has_ref(refs, id) || return false
    _is_hydro_turbine(refs[id]) || return false
    return _in_group_map(get_penstock_map(plant), id)
end
_is_hydro_turbine(::HydroTurbine) = true
_is_hydro_turbine(_) = false

function from_openapi(po::PO.CombinedCycleFractional, ::OpenAPIRefs)
    return CombinedCycleFractional(;
        name = po.name,
        configuration = CombinedCycleConfiguration.Value(po.configuration.value),
    )
end

# `GeographicInfo` and `DataSource` are InfrastructureSystems types and their converters live
# there, taking no `OpenAPIRefs` — that registry carries the System's computational
# `base_power`, which IS has no notion of. These two methods only reconcile the arity the
# attribute walk calls with, so IS stays the single owner of the field mapping.
from_openapi(po::IC.GeographicInfo, ::OpenAPIRefs) = from_openapi(po)
from_openapi(po::IC.DataSource, ::OpenAPIRefs) = from_openapi(po)

"""`table_number`/`transformer_winding`/`transformer_control_mode` carry no unit-bearing
fields — a row number and two enum discriminators. The correction curves reuse
`convert_cost`, the same PO->PSY `PiecewiseLinearData` converter cost curves use; the one
`transformer_control_mode` does not select is absent on the wire and `nothing` here."""
_optional_curve(::Union{Nothing, IC.Absent}) = nothing
_optional_curve(curve) = convert_cost(curve)

from_openapi(po::PO.ImpedanceCorrectionData, ::OpenAPIRefs) =
    ImpedanceCorrectionData(;
        table_number = po.table_number,
        tap_ratio_correction_curve = _optional_curve(po.tap_ratio_correction_curve),
        phase_angle_correction_curve = _optional_curve(po.phase_angle_correction_curve),
        transformer_winding = WindingCategory.Value(po.transformer_winding.value),
        transformer_control_mode = ImpedanceCorrectionTransformerControlMode.Value(
            po.transformer_control_mode.value,
        ),
    )

"""Loud fallback for the 2-arg supplemental-attribute shape: a PO attribute type with no
converter is a gap to close, not a row to skip."""
function from_openapi(po, ::OpenAPIRefs)
    error(
        "from_openapi(System, doc): no supplemental attribute converter for " *
        "$(nameof(typeof(po))) — every attribute in the document must be converted, " *
        "not skipped",
    )
end

# ── attribute attach ────────────────────────────────────────────────────────────
# An adopted sidecar already carries every association row the document names, so those pairs
# only need attaching; a hand-built document (or one augmented with an attribute the sidecar
# never saw) carries none, so those pairs need writing. Which case a row falls in is read
# from `stored_pairs` rather than from a caller-supplied mode flag.

"""No group index: the plain attribute path needs no map update."""
_push_group_indices!(component, attribute, ::Nothing) =
    _push_group_index!(component, attribute, nothing)

"""One or more group indices: record each on whichever forward map the attribute's type
carries."""
function _push_group_indices!(component, attribute, group_indices::Vector{Int})
    for group_index in group_indices
        _push_group_index!(component, attribute, group_index)
    end
    return nothing
end

"""
Attach `attribute` to `component`, recording `group_indices` on whichever forward map the
attribute's type carries (a no-op for the plain attribute types, whose `group_indices` is
`nothing`). A plant-family attribute can carry several indices for one `(component, attribute)`
pair — a CT/CA feeding more than one HRSG group, for instance — so every index in
`group_indices` is pushed.

`stored_pairs` holds the `(component_id, attribute_id)` pairs the store already has; a pair
written here is added to it.
"""
function _attach_attribute!(
    sys::System,
    stored_pairs::Set{Tuple{Int, Int}},
    component,
    attribute,
    group_indices,
)
    _check_attachable(sys, component, attribute, group_indices)
    pair = (IS.get_id(component), IS.get_id(attribute))
    if pair in stored_pairs
        IS.attach_supplemental_attribute!(
            sys.data, component, attribute; allow_existing_time_series = true,
        )
    else
        IS.add_supplemental_attribute!(sys.data, component, attribute)
        push!(stored_pairs, pair)
    end
    _push_group_indices!(component, attribute, group_indices)
    return nothing
end

# ── dynamics ────────────────────────────────────────────────────────────────────
# Blocks and injections convert before the static devices, into `refs` only: an injection
# cannot join the System until the static device that names it in `dynamic_injector` is
# attached. `_attach_dynamic_injector!` then adds it, from the main component pass.

"""Convert every dynamics function block and injection in `doc` and register each in `refs`
under its document id. Nothing is added to a System here."""
function _convert_dynamics!(refs::OpenAPIRefs, doc::PC.SystemDocument)
    for psy_type in Iterators.flatten((DYNAMIC_BLOCK_TYPES, DYNAMIC_INJECTION_TYPES))
        for po in PC.get_components(doc, string(nameof(psy_type)))
            component = from_openapi(po, refs)
            extras = get(doc.ext, Int(po.id), nothing)
            isnothing(extras) || _merge_doc_ext!(component, extras)
            refs[Int(po.id)] = component
        end
    end
    return nothing
end

"""The `dynamic_injector` a static device's wire type carries; `nothing` for a type with no
such property."""
function _po_dynamic_injector(po)
    if hasproperty(po, :dynamic_injector)
        return po.dynamic_injector
    end
    return nothing
end

"""No injector named: nothing to attach."""
_attach_dynamic_injector!(::System, ::OpenAPIRefs, ::Set{Int}, static, ::Nothing) = nothing
_attach_dynamic_injector!(::System, ::OpenAPIRefs, ::Set{Int}, static, ::IC.Absent) =
    nothing

"""
Attach the injection `id` names to `static`, which is already in `sys`.

`add_component!` resets the injection's `base_power` to the static device's, since PSY holds
one base for both. A document stating two bases cannot be represented, so it is refused
rather than imported with function block values on the wrong base.
"""
function _attach_dynamic_injector!(
    sys::System,
    refs::OpenAPIRefs,
    attached::Set{Int},
    static,
    id::Integer,
)
    dyn = resolve_ref(refs, id, DynamicInjection)
    static_base = _get_base_power(static)
    if !isapprox(get_base_power(dyn), static_base)
        error(
            "from_openapi(System, doc): dynamic injection id=$id " *
            "\"$(get_name(dyn))\" has base_power=$(get_base_power(dyn)) but its static " *
            "device has base_power=$static_base; PowerSystems holds one base for both",
        )
    end
    IS.set_id!(dyn, Int(id))
    add_component!(sys, dyn, static)
    push!(attached, Int(id))
    return nothing
end

"""Error, naming each, when the document holds an injection no static device names."""
function _check_all_dynamic_injections_attached(
    doc::PC.SystemDocument,
    attached::Set{Int},
)
    orphans = String[]
    for psy_type in DYNAMIC_INJECTION_TYPES
        for po in PC.get_components(doc, string(nameof(psy_type)))
            Int(po.id) in attached || push!(orphans, "$(nameof(psy_type)) id=$(po.id)")
        end
    end
    isempty(orphans) || error(
        "from_openapi(System, doc): dynamic injection(s) $(join(orphans, ", ")) named by " *
        "no static device in `dynamic_injector`",
    )
    return nothing
end

# ── Document-level entry point ──────────────────────────────────────────────────

"""Apply one optional document metadata field, dispatching on presence rather than
branching: a field the document omits leaves `System`'s own value untouched."""
_apply_metadata_field!(::Any, ::System, ::Nothing) = nothing
_apply_metadata_field!(setter, sys::System, value) = setter(sys, value)

"""
Carry the document's system-level metadata onto `sys`.

Only `name` and `description` are applied here (`base_power` is a `from_openapi` kwarg, not a
document field). `frequency` cannot be — `System` is immutable and takes it at construction —
so [`_system_with_sidecar`](@ref) applies it there, via [`_frequency_kwarg`](@ref).

`supplied` is the set of keywords the caller passed; a field named in it is left alone, so a
caller's `name = ...` is not silently overwritten by the document's.
"""
function _apply_document_metadata!(sys::System, doc::PC.SystemDocument, supplied)
    :name in supplied || _apply_metadata_field!(set_name!, sys, PC.get_name(doc))
    :description in supplied ||
        _apply_metadata_field!(set_description!, sys, PC.get_description(doc))
    return nothing
end

"""
The `frequency = ...` keyword the document asks for, as a `NamedTuple` to splat into
`System`'s constructor — empty when the document names none.

`System` is immutable, so frequency can only be applied at construction. Empty when the
document names none, so a document without the field cannot reset a 50 Hz system to the
default. A caller's own `frequency` wins, being merged after this one.
"""
_frequency_kwarg(::Nothing) = (;)
_frequency_kwarg(value) = (; frequency = Float64(value))

"""
$(TYPEDSIGNATURES)

Build a `System` from a `PowerCoreOpenAPIModels.SystemDocument`.

Takes the typed container, not JSON: reading a file belongs to
`PowerCoreOpenAPIModels.read_document`, which [`from_file`](@ref) drives.

Converts every component in dependency order ([`DOCUMENT_PLAN`](@ref), verified against
dependency order), then runs [`resolve_deferred_refs!`](@ref) once to patch in any
component→component reference a converter deferred rather than resolve on that first pass (a
forward or same-type reference — e.g. a cascading `HydroReservoir` chain — see
[`OpenAPIRefs`](@ref)). It then attaches supplemental attributes from
`supplemental_attribute_associations`
(plus `plant_associations`/`combined_cycle_associations` for the plant-family ones) and
reserve membership from `service_associations`, and — when `time_series_storage_path` is
given — adopts the HDF5 sidecar as the System's own time series store.

Time-series rows are reconciled against whatever the sidecar brought, by
[`_load_time_series_associations!`](@ref).

Errors loudly, naming the offending type, id or field, rather than silently skipping
malformed input.

`base_power` is the `System`'s own computational base (MVA); every component is
self-interpretable via its own `power_units`/`base_power`. It defaults to the same `100.0`
`System`'s own constructor defaults to.

A caller's `name`, `description` or `frequency` outranks the document's; every other
document field is applied unconditionally.

`system_kwargs` pass straight through to the fresh `System(base_power; system_kwargs...)`
this builds (e.g. `time_series_in_memory`, `time_series_directory`, `time_series_read_only`,
`runchecks` — `System`'s own `SYSTEM_KWARGS`); an unsupported key still errors, from
`System`'s own constructor.
"""
function from_openapi(
    ::Type{System},
    doc::PC.SystemDocument;
    base_power::Float64 = 100.0,
    time_series_storage_path = nothing,
    system_kwargs...,
)
    _check_no_unconverted_component_types(doc.components)

    sys = _system_with_sidecar(base_power, doc, time_series_storage_path; system_kwargs...)
    # The store holds an open file handle; a failed import must close it, or the next open of
    # the same file is refused.
    try
        _import_document!(
            sys,
            doc,
            base_power,
            time_series_storage_path,
            keys(system_kwargs),
        )
    catch
        IS.close!(IS.get_data_store(sys.data))
        rethrow()
    end
    return sys
end

"""Fill `sys` from `doc`: the document metadata, the time series rows, the components, and
the associations."""
function _import_document!(
    sys::System,
    doc::PC.SystemDocument,
    base_power::Float64,
    time_series_storage_path,
    caller_keys,
)
    _apply_document_metadata!(sys, doc, caller_keys)

    store = _import_store(sys, doc, time_series_storage_path)
    _load_time_series_associations!(sys, doc, store)
    refs = OpenAPIRefs(base_power; store = store)

    # Bound for the whole component pass: a `MarketBidTimeSeriesCost`/time-series-backed
    # `EnergyInputCurve` reaches `convert_cost` several frames below a GENERATED per-device
    # `from_openapi` method (`src/generate_structs.jl`'s `expr = "convert_cost(po.$po_name)::$bare"`),
    # whose call site is fixed at one positional argument — regenerating every device
    # converter to thread a store through is out of scope here. `_with_import_store` makes
    # the adopted store reachable from there via `_current_import_store()` instead. Hand-written
    # converters that DO receive `refs` (e.g. `Source`) resolve the store from `get_store(refs)`
    # directly and never need this ambient path.
    attached = Set{Int}()
    _with_import_store(store) do
        _convert_dynamics!(refs, doc)
        for (_po_type, psy_type, key, addable) in DOCUMENT_PLAN
            for po in PC.get_components(doc, key)
                component = from_openapi(po, refs)
                _prepare_document_component!(component, po, refs, doc)
                extras = get(doc.ext, Int(po.id), nothing)
                isnothing(extras) || _merge_doc_ext!(component, extras)
                if addable
                    # Before adding, not after: `IS.assign_id!` keeps an id that is already set
                    # and only draws from the counter for an unassigned one. This is what makes
                    # the adopted sidecar's owner ids resolve — they are these same document ids.
                    IS.set_id!(component, Int(po.id))
                    add_component!(sys, component)
                    _attach_dynamic_injector!(
                        sys, refs, attached, component, _po_dynamic_injector(po),
                    )
                end
                refs[Int(po.id)] = component
            end
        end

        resolve_deferred_refs!(refs)
        _check_all_dynamic_injections_attached(doc, attached)

        _load_market_bid_service_offers!(refs, doc)
    end

    load_supplemental_attribute_associations!(sys, refs, doc)
    _load_service_offers!(refs, doc.supplemental_attributes)
    for po in doc.supplemental_attributes
        _finish_plant_import!(refs, _unwrap_oneof(po))
    end
    _check_all_time_series_labels(sys)
    return
end

"""
Replay the document's `time_series_associations` rows into an empty catalog, or validate them
against one the store already brought — which depends on what the sidecar carried, not on which
form wrote it. An adopted sidecar's catalog is authoritative and is checked against the document by
`PC.validate_time_series_catalog`.

Runs before the component pass: a `MarketBidTimeSeriesCost` or time-series `EnergyInputCurve` resolves
its `association_id` against the store while its owner is being built.
"""
_load_time_series_associations!(::System, ::PC.SystemDocument, ::Nothing) = nothing

function _load_time_series_associations!(sys::System, doc::PC.SystemDocument, store)
    isempty(doc.time_series_associations) && return nothing
    if _catalog_is_authoritative(store)
        catalog = IS.openapi_time_series_association_json(sys.data)
        return PC.validate_time_series_catalog(doc, catalog)
    end
    IS.import_time_series_association_rows!(store, PC.time_series_association_json(doc))
    return nothing
end

"""
The adopted sidecar's store, which resolves a cost's `association_id`, or `nothing` when the
document names no series at all.
"""
_import_store(sys::System, ::PC.SystemDocument, ::AbstractString) =
    IS.get_data_store(sys.data)

function _import_store(::System, doc::PC.SystemDocument, ::Nothing)
    isempty(doc.time_series_associations) && return nothing
    throw(
        IS.DataFormatError(
            "from_openapi: the document carries $(length(doc.time_series_associations)) " *
            "time series association row(s) but no time_series_storage_path was given — " *
            "pass the path to the sidecar the document names",
        ),
    )
end

"""Whether the store already has association rows, which then outrank the document's."""
_catalog_is_authoritative(store) = !iszero(IS.get_num_time_series(store))

"""
A `System` whose time series store is the document's InfraStore sidecar, adopted rather than
replayed. Without a sidecar this is just `System(base_power; system_kwargs...)`.

`time_series_read_only` and `time_series_directory` are read from `system_kwargs` (and left in
place for `System` itself) because they govern how the store is opened: a read-only open
attaches the file directly, while a writable one takes a working copy so adding series cannot
corrupt the document's sidecar. The adopted store's `supplemental_attribute_associations` rows
are left as they are — `load_supplemental_attribute_associations!` reads them.
"""
function _system_with_sidecar(
    base_power,
    doc::PC.SystemDocument,
    time_series_storage_path;
    system_kwargs...,
)
    # The document's own frequency first, the caller's keywords second, so an explicit
    # `frequency =` still wins. This is the only place it can be applied: `System` is
    # immutable and takes it at construction.
    kwargs = (; _frequency_kwarg(PC.get_frequency(doc))..., system_kwargs...)
    isnothing(time_series_storage_path) && return System(base_power; kwargs...)
    isfile(time_series_storage_path) || error(
        "from_openapi(System, doc): time_series_storage_path " *
        "\"$time_series_storage_path\" does not exist",
    )
    read_only = get(kwargs, :time_series_read_only, false)
    directory = get(kwargs, :time_series_directory, nothing)
    store = IS.open_deserialized_infrastore_store(
        String(time_series_storage_path), directory, read_only,
    )
    try
        return _system_on_store(store, read_only, base_power; kwargs...)
    catch
        IS.close!(store)
        rethrow()
    end
end

function _system_on_store(store, read_only::Bool, base_power; kwargs...)
    attribute_manager = IS.SupplementalAttributeManager(store)
    # Positional: IS's keyword `SystemData` constructor opens its own store and cannot adopt
    # one. `1` is `next_id`; every id in the document is set explicitly, and `assign_id!`
    # advances the counter past each one as components and attributes are adopted.
    data = IS.SystemData(
        IS.read_validation_descriptor(POWER_SYSTEM_STRUCT_DESCRIPTOR_FILE),
        IS.TimeSeriesManager(; data_store = store, read_only = read_only),
        1,
        Dict{String, Set{Int}}(),
        attribute_manager,
        IS.InfrastructureSystemsInternal(),
    )
    return System(data, base_power; kwargs...)
end

"""`ancillary_service_offers` ids off an ALREADY-UNWRAPPED wire operation cost that
carries them (`MarketBidCost`, `MarketBidTimeSeriesCost`), or `nothing` for any other cost —
dispatch rather than an `isa` chain, so a cost type this document names but that carries no
such field (everything else) is a one-line no-op instead of a branch to maintain."""
_ancillary_service_offer_ids(po_cost::PC.MarketBidCost) = po_cost.ancillary_service_offers
_ancillary_service_offer_ids(po_cost::PC.MarketBidTimeSeriesCost) =
    po_cost.ancillary_service_offers
_ancillary_service_offer_ids(po_cost) = nothing

"""
Resolve each imported `MarketBidCost`/`MarketBidTimeSeriesCost`'s `ancillary_service_offers`
ids to the now-imported `Service` objects. `convert_cost(::PC.MarketBidCost)` and
`convert_cost(::PC.MarketBidTimeSeriesCost, store)` both leave the vector empty because
services may not exist yet when the carrying device converts; this runs after the full
component pass. Errors on an unresolved id rather than dropping the offer.

`po.operation_cost` is `_unwrap_oneof`'d first: a document read straight off JSON (any real
`from_file` call) carries the oneOf WRAPPER (e.g. `PO.ThermalStandardOperationCost`) here,
not the bare concrete cost `to_openapi`'s own in-memory construction path hands back — the
same reason every other oneOf field in this file is unwrapped before use.
"""
function _load_market_bid_service_offers!(refs::OpenAPIRefs, doc::PC.SystemDocument)
    for po_components in values(doc.components)
        _load_service_offers!(refs, po_components)
    end
    return nothing
end

function _load_service_offers!(refs::OpenAPIRefs, po_items::AbstractVector)
    for po in po_items
        hasproperty(po, :operation_cost) || continue
        po_cost = _unwrap_oneof(po.operation_cost)
        ids = _ancillary_service_offer_ids(po_cost)
        (isnothing(ids) || isempty(ids)) && continue
        component = refs.by_id[Int(po.id)]
        offers = get_ancillary_service_offers(get_operation_cost(component))
        for id in ids
            service = get(refs.by_id, Int(id), nothing)
            isnothing(service) && throw(
                IS.DataFormatError(
                    "$(nameof(typeof(po_cost))) on component id=$(po.id) " *
                    "offers into unresolved component id=$id",
                ),
            )
            push!(offers, service)
        end
    end
    return nothing
end
