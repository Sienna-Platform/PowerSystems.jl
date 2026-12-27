
"""
PSY-owned struct code generator (forked from InfrastructureSystems.jl's
`generate_structs.jl`). Self-contained: it emits Julia source as text and declares its own
imports, so it has no dependency on PowerSystems' own types. `generate_structs`/
`test_generated_structs` are dev-tool entry points, not part of PSY's public `get_*`/
`set_*` surface — call them module-qualified, `PowerSystems.StructGeneration.generate_structs(...)`,
never exported from `PowerSystems`.
"""
module StructGeneration

import JSON
import InfrastructureSystems
const IS = InfrastructureSystems
const MU = IS.Mustache
import InfrastructureSystems: DataFormatError

# Convertible fields also get fallback accessor methods for the calls that omit the
# units — a one-argument getter, and setters taking an untagged number or an
# all-untagged compound. They route to `_units_arg_required`/`_units_tag_required`
# (hand-written, `src/models/components.jl`), which name the accessor, the field and
# the units that would have worked. Without them, `get_active_power(gen)` and
# `set_active_power!(gen, 1)` raise bare `MethodError`s that list signatures but never
# say what a valid unit is.
const STRUCT_TEMPLATE = """
#=
This file is auto-generated. Do not edit.
=#

#! format: off

\"\"\"
    mutable struct {{struct_name}}{{#parametric}}{T <: {{parametric}}}{{/parametric}} <: {{supertype}}
        {{#parameters}}
        {{name}}::{{{data_type}}}
        {{/parameters}}
    end

{{#docstring}}{{{docstring}}}{{/docstring}}

# Arguments
{{#parameters}}
- `{{name}}::{{{data_type}}}`:{{#default}} (default: `{{{default}}}`){{/default}}{{#comment}} {{{comment}}}{{/comment}}{{#valid_range}}, validation range: `{{{valid_range}}}`{{/valid_range}}
{{/parameters}}
{{#has_conversion}}
- `input_basis`: (keyword constructor only, required) `u\"CU\"` or `u\"NU\"`, the units of bare numbers on unit-bearing fields. Tagged values (`50.0u"MW"`) keep their own units
{{/has_conversion}}
\"\"\"
mutable struct {{struct_name}}{{#parametric}}{T <: {{parametric}}}{{/parametric}} <: {{supertype}}
    {{#parameters}}
    {{#comment}}"{{{comment}}}"\n    {{/comment}}{{name}}::{{{data_type}}}
    {{/parameters}}
    {{#inner_constructor_check}}

    function {{struct_name}}({{#parameters}}{{name}}, {{/parameters}})
        ({{#parameters}}{{name}}, {{/parameters}}) = {{inner_constructor_check}}(
            {{#parameters}}
            {{name}},
            {{/parameters}}
        )
        new({{#parameters}}{{name}}, {{/parameters}})
    end
    {{/inner_constructor_check}}
end

{{#needs_positional_constructor}}
function {{constructor_func}}({{#parameters}}{{^internal_default}}{{name}}{{#default}}={{{default}}}{{/default}}, {{/internal_default}}{{/parameters}}){{{closing_constructor_text}}}
    {{constructor_func}}({{#parameters}}{{#internal_default}}{{{internal_default}}}{{/internal_default}}{{^internal_default}}{{name}}{{/internal_default}}, {{/parameters}})
end
{{/needs_positional_constructor}}

{{^has_conversion}}
function {{constructor_func}}(; {{#parameters}}{{name}}{{#kwarg_value}}{{{kwarg_value}}}{{/kwarg_value}}, {{/parameters}}){{{closing_constructor_text}}}
    {{constructor_func}}({{#parameters}}{{name}}, {{/parameters}})
end
{{/has_conversion}}
{{#has_conversion}}
function {{constructor_func}}(; {{#parameters}}{{name}}{{#kwarg_value}}{{{kwarg_value}}}{{/kwarg_value}}, {{/parameters}}input_basis::Unitful.Units, ){{{closing_constructor_text}}}
    value = {{constructor_func}}({{#parameters}}{{#converts}}_placeholder({{name}}){{/converts}}{{^converts}}{{name}}{{/converts}}, {{/parameters}})
    {{#conversion_setters}}
    {{setter}}(value, _tag({{name}}, input_basis, Val({{conversion_unit}})))
    {{/conversion_setters}}
    return value
end
_takes_input_basis(::Type{<:{{struct_name}}}) = true
{{/has_conversion}}

{{#has_null_values}}
# Constructor for demo purposes; non-functional.
function {{constructor_func}}(::Nothing){{{closing_constructor_text}}}
    {{constructor_func}}(;
        {{#parameters}}
        {{^internal_default}}
        {{name}}={{#quotes}}"{{null_value}}"{{/quotes}}{{^quotes}}{{null_value}}{{/quotes}},
        {{/internal_default}}
        {{/parameters}}
        {{#has_conversion}}
        input_basis=u"CU",
        {{/has_conversion}}
    )
end

{{/has_null_values}}
{{#accessors}}
{{#needs_conversion}}
{{#create_docstring}}\"\"\"Get [`{{struct_name}}`](@ref) `{{name}}` as a bare number in the requested `units` (e.g. `u\"SU\"`, `u\"CU\"`, `u\"NU\"`, `u\"MW\"`). For the unit-bearing value see [`{{accessor}}_unitful`](@ref).\"\"\"{{/create_docstring}}
{{accessor}}(value::{{struct_name}}, units) = InfrastructureSystems._strip_units(get_value(value, Val(:{{name}}), Val({{conversion_unit}}), units))
{{#create_docstring}}\"\"\"Get [`{{struct_name}}`](@ref) `{{name}}` as a unit-bearing quantity in the requested `units` (e.g. `u\"SU\"`, `u\"CU\"`, `u\"MW\"`). For a bare number see [`{{accessor}}`](@ref).\"\"\"{{/create_docstring}}
{{accessor}}_unitful(value::{{struct_name}}, units) = get_value(value, Val(:{{name}}), Val({{conversion_unit}}), units)
{{accessor}}(value::{{struct_name}}) = _units_arg_required({{accessor}}, value, :{{name}}, Val({{conversion_unit}}))
{{accessor}}_unitful(value::{{struct_name}}) = _units_arg_required({{accessor}}_unitful, value, :{{name}}, Val({{conversion_unit}}))
InfrastructureSystems.display_units_arg(::typeof({{accessor}}), ::{{units_type_sig}}){{#units_bound}} where {T <: {{units_bound}}}{{/units_bound}} = {{{display_units}}}
InfrastructureSystems.display_units_arg(::typeof({{accessor}}_unitful), ::{{units_type_sig}}){{#units_bound}} where {T <: {{units_bound}}}{{/units_bound}} = {{{display_units}}}
{{/needs_conversion}}
{{^needs_conversion}}
{{#create_docstring}}\"\"\"Get [`{{struct_name}}`](@ref) `{{name}}`.\"\"\"{{/create_docstring}}
{{accessor}}(value::{{struct_name}}) = value.{{name}}
{{/needs_conversion}}
{{/accessors}}

{{#setters}}
{{#needs_conversion}}
{{#create_docstring}}\"\"\"Set [`{{struct_name}}`](@ref) `{{name}}`.\"\"\"{{/create_docstring}}
{{setter}}(value::{{struct_name}}, val) = value.{{name}} = set_value(value, Val(:{{name}}), val, Val({{conversion_unit}}))
{{setter}}(value::{{struct_name}}, val::_UntaggedNumber) = _units_tag_required({{setter}}, value, :{{name}}, Val({{conversion_unit}}), val)
{{#compound_untagged}}
{{setter}}(value::{{struct_name}}, val::{{{compound_untagged}}}) = _units_tag_required({{setter}}, value, :{{name}}, Val({{conversion_unit}}), val)
{{/compound_untagged}}
{{/needs_conversion}}
{{^needs_conversion}}
{{#create_docstring}}\"\"\"Set [`{{struct_name}}`](@ref) `{{name}}`.\"\"\"{{/create_docstring}}
{{setter}}(value::{{struct_name}}, val) = value.{{name}} = val
{{/needs_conversion}}
{{/setters}}

{{#custom_code}}
{{{custom_code}}}
{{/custom_code}}

{{#openapi_type}}
{{#openapi_dynamic}}
{{! A dynamics type carries no unit-bearing field and no `power_units`, so one method per
    direction serves both unit systems. }}
function from_openapi(po::{{{openapi_po_type}}}, refs::OpenAPIRefs)
    return {{struct_name}}(;
        {{#openapi_kwargs_device}}
        {{name}} = {{{expr}}},
        {{/openapi_kwargs_device}}
    )
end

function to_openapi(value::{{struct_name}}, refs::OpenAPIRefs)
    return {{{openapi_po_type}}}(;
        {{#openapi_export_kwargs_device}}
        {{name}} = {{{expr}}},
        {{/openapi_export_kwargs_device}}
    )
end
{{/openapi_dynamic}}
{{^openapi_dynamic}}
function from_openapi(po::{{{openapi_po_type}}}, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return {{struct_name}}(;
        {{#openapi_kwargs_device}}
        {{name}} = {{{expr}}},
        {{/openapi_kwargs_device}}
        {{#has_conversion}}
        input_basis = u"CU",
        {{/has_conversion}}
    )
end

function from_openapi(po::{{{openapi_po_type}}}, refs::OpenAPIRefs, ::NaturalUnit)
    return {{struct_name}}(;
        {{#openapi_kwargs_natural}}
        {{name}} = {{{expr}}},
        {{/openapi_kwargs_natural}}
        {{#has_conversion}}
        input_basis = u"CU",
        {{/has_conversion}}
    )
end

{{! `exclude_openapi_import_selector` (struct-level, like the field-level
    `exclude_getter`/`exclude_setter`) means "the plain 2-argument selector is
    hand-written elsewhere", not "there is none" -- see the market components in
    import_handwritten.jl, whose wire basis is natural units rather than the
    component base defaulted to below. Emitting both would be a duplicate
    definition, which precompilation rejects. }}
{{^exclude_openapi_import_selector}}
{{#has_power_units}}
function from_openapi(po::{{{openapi_po_type}}}, refs::OpenAPIRefs)
    return from_openapi(po, refs, _power_units_marker("{{struct_name}}", po.id, po.power_units))
end
{{/has_power_units}}
{{^has_power_units}}
function from_openapi(po::{{{openapi_po_type}}}, refs::OpenAPIRefs)
    return from_openapi(po, refs, CU)
end
{{/has_power_units}}
{{/exclude_openapi_import_selector}}

function to_openapi(value::{{struct_name}}, refs::OpenAPIRefs, ::ComponentBaseUnit)
    return PO.{{struct_name}}(;
        {{#openapi_export_kwargs_device}}
        {{name}} = {{{expr}}},
        {{/openapi_export_kwargs_device}}
    )
end

function to_openapi(value::{{struct_name}}, refs::OpenAPIRefs, ::NaturalUnit)
    return PO.{{struct_name}}(;
        {{#openapi_export_kwargs_natural}}
        {{name}} = {{{expr}}},
        {{/openapi_export_kwargs_natural}}
    )
end
{{/openapi_dynamic}}
{{/openapi_type}}
"""

# ──────────────────────────────────────────────────────────────────────────────────────
# OpenAPI converter generation, both directions.
#
# A descriptor entry carrying a top-level `openapi_type` key gets `from_openapi` and
# `to_openapi` methods appended to its generated file, one per unit system
# (`ComponentBaseUnit` pass-through, `NaturalUnit` with conversion arithmetic
# inlined, using the same `IS.RelativeUnits` singleton markers as the rest of PSY's
# explicit-units engine). `from_openapi` builds a PSY component from a PO (OpenAPI model)
# struct's fields; `to_openapi` builds a PO struct from the PSY component's `get_*`
# accessors — the same field classification run in the opposite direction. The generic
# `from_openapi`/`to_openapi` functions, `OpenAPIRefs`, `convert_cost`/
# `convert_cost_to_openapi`, and the PO/PC modules are all defined in PowerSystems, not
# here — this generator only emits methods that compile against them.
#
# `from_openapi` dispatches on the PO type. It does not take the PSY type as a leading
# `::Type{...}`: the PO type already determines it (the mapping is one-to-one across every
# `DOCUMENT_PLAN` entry, asserted by the "converters match the declared pair" testset in
# test_openapi_document.jl), so the argument
# was redundant, and for the three reserve types — whose PSY types are `UnionAll` — it did
# not pin the return type either. Naming `PO` here costs the generator nothing: the export
# half already emits `PO.<struct_name>` constructors, and `PowerSystems` declares `const
# PO` before the generated files are included.
#
# A descriptor entry without `openapi_type` never reaches any function below — every one
# is only called from `compute_openapi_converter!`/`compute_openapi_export_converter!`,
# themselves only called when `haskey(item, "openapi_type")`.
# ──────────────────────────────────────────────────────────────────────────────────────

# `reserves` is AGC's regulated-reserve list: like `services`, it is membership, carried by
# the document's `service_associations` rows and filled in by the association loader — never
# an inline field on one side. `buses` and `trading_hubs` are TradingHub's and
# VirtualParticipant's analogous membership lists, carried by `trading_hub_associations`
# instead.
const OPENAPI_SKIP_FIELDS = Set([
    "ext",
    "internal",
    "services",
    "dynamic_injector",
    "reserves",
    "buses",
    "trading_hubs",
])
# Abstract reference types that are not themselves generated structs: `bare in struct_names`
# misses them, so without this the classifier falls through to `:enum`.
const OPENAPI_REFERENCE_TYPES = Set(["Topology", "Component"])
const OPENAPI_SCALAR_TYPES = Set(["Float64", "Int", "Int32", "Int64", "String", "Bool"])
const OPENAPI_COMPOUND_MEMBERS = Dict(
    "MinMax" => ("min", "max"),
    "UpDown" => ("up", "down"),
    "FromTo" => ("from", "to"),
    "InOut" => ("in", "out"),
    "FromTo_ToFrom" => ("from_to", "to_from"),
    "OperationalFlowLimit" => ("from_to", "to_from"),
    "StartUpShutDown" => ("startup", "shutdown"),
    "StartUpStages" => ("hot", "warm", "cold"),
    "TurbinePump" => ("turbine", "pump"),
)
# The three power tokens share one per-unit base (S_base) and so one conversion
# rule; they differ only in the natural unit the units engine prints them as.
"""
Which **per-unit base** anchors a field's natural-units conversion on the wire -- not
which physical dimension it has. `:power` means "scale by S_base", `:impedance` by
Z_base, `:admittance` by Y_base. `:voltage` is a pass-through: voltages are pu on the wire
in both document forms, and V_base is the same in CU and SU.

A rate is `:power` for exactly this reason: `pu/min -> MW/min` is a multiplication by
`base_power`, the same arithmetic as `pu -> MW`, because there is no time *base* to
scale by -- the time denominator rides along untouched.
"""
const OPENAPI_CONVERSION_BASES = Dict(
    ":mw" => :power,
    ":mvar" => :power,
    ":mva" => :power,
    ":mw_per_minute" => :power,
    ":ohm" => :impedance,
    ":siemens" => :admittance,
    ":kv" => :voltage,
)

"""
Export-direction PO constructor helpers for each compound alias (`src/openapi/
export_generated_types.jl`), keyed by `(required, optional, required_scaled,
optional_scaled)`. A `nothing` entry means no such helper exists — `PowerSystems`
has never needed one for that combination — so a struct that would require it raises
in [`openapi_export_compound_exprs`](@ref) rather than emitting a call to a function
that does not exist.
"""
const OPENAPI_EXPORT_COMPOUND_CTORS = Dict(
    "MinMax" => (
        required = "_minmax_po", optional = "_minmax_po_optional",
        required_scaled = "_minmax_po_scaled",
        optional_scaled = "_minmax_po_scaled_optional",
    ),
    "UpDown" => (
        required = "_updown_po", optional = "_updown_po_optional",
        required_scaled = nothing, optional_scaled = "_updown_po_scaled_optional",
    ),
    "FromTo_ToFrom" => (
        required = "_fromto_tofrom_po", optional = nothing,
        required_scaled = "_fromto_tofrom_po_scaled", optional_scaled = nothing,
    ),
    "OperationalFlowLimit" => (
        required = nothing, optional = "_operational_flow_limit_po_optional",
        required_scaled = nothing,
        optional_scaled = "_operational_flow_limit_po_scaled_optional",
    ),
    "StartUpShutDown" => (
        required = nothing, optional = "_startup_shutdown_po_optional",
        required_scaled = nothing,
        optional_scaled = "_startup_shutdown_po_scaled_optional",
    ),
    "StartUpStages" => (
        required = nothing, optional = "_startup_stages_po_optional",
        required_scaled = nothing, optional_scaled = nothing,
    ),
    # `HydroPumpTurbine`'s three `TurbinePump` fields (efficiency, transition_time,
    # minimum_time) are all required and none carry a conversion, so only the plain
    # constructor exists.
    "TurbinePump" => (
        required = "_turbinepump_po", optional = nothing,
        required_scaled = nothing, optional_scaled = nothing,
    ),
)

"""Split `Union{Nothing, X}` into `(X, true)`; any other type string is `(type, false)`."""
function openapi_strip_nullable(data_type::AbstractString)
    m = match(r"^Union\{Nothing,\s*(.+)\}$", data_type)
    if isnothing(m)
        return (data_type, false)
    end
    return (String(m.captures[1]), true)
end

"""
Classify one field's role in an OpenAPI converter. Returns `(kind, bare, nullable)` with
`kind` one of `:skip`, `:cost`, `:scalar`, `:compound`, `:wire`, `:reference`, `:enum`.

Raises `DataFormatError` — never returns a partial/guessed classification — when `bare`
is neither a scalar, a known compound alias, a component struct defined in this same
descriptor, nor a plausible bare enum type identifier (e.g. `Complex{Float64}`,
`Tuple{...}`, a `Union` of concrete curve types all fail this last check).
"""
function openapi_classify_field(struct_name, field, struct_names)
    name = field["name"]
    # A field computed by the constructor (`internal_default`) is derived, never on the wire.
    if name in OPENAPI_SKIP_FIELDS || haskey(field, "internal_default")
        return (:skip, field["data_type"], false)
    end
    if name in ("operation_cost", "spread_bid")
        return (:cost, field["data_type"], false)
    end
    bare, nullable = openapi_strip_nullable(field["data_type"])
    if bare in OPENAPI_SCALAR_TYPES
        return (:scalar, bare, nullable)
    end
    if haskey(OPENAPI_COMPOUND_MEMBERS, bare)
        return (:compound, bare, nullable)
    end
    # Tuples, `NamedTuple`s and vectors: the wire spells them as arrays or point structs.
    if occursin(r"^(Tuple|NamedTuple|Vector)\{", bare)
        return (:wire, bare, nullable)
    end
    if bare in struct_names || bare in OPENAPI_REFERENCE_TYPES
        return (:reference, bare, nullable)
    end
    # `Name.Value`: an `IS.@scoped_enum` is an `EnumX` module `Name` whose type is
    # `Name.Value`.
    if !occursin(r"^[A-Za-z_][A-Za-z0-9_]*(\.Value)?$", bare)
        throw(
            DataFormatError(
                "openapi_type=$struct_name field=$name data_type=$(field["data_type"]) " *
                "has no determinable OpenAPI converter kind (not scalar, compound, a " *
                "component reference, or a plausible scoped-enum type name)",
            ),
        )
    end
    return (:enum, bare, nullable)
end

"""
The generated OpenAPI wrapper type for an enum field, defaulting to the PSY enum's own name.

The two names agree for 28 of the 35 enum fields with generated converters. They diverge
where the schemas name the enum differently from PSY (`ACBusTypes` → `ACBusType`) or where
the property's enum is declared inline rather than as a shared definition, so the generator
names it `<Owner><Property>` (`MotorLoadTechnology` → `MotorLoadMotorTechnology`). A field
whose names differ carries an explicit `openapi_enum` in the descriptor.

Not derivable: neither divergence follows a rule, and this generator reads only the
descriptor -- it has no access to SiennaSchemas or to the generated packages. A wrong or
missing override is not silent, though: it surfaces as an `UndefVarError` the first time
PowerSystems precompiles against the generated packages.
"""
function openapi_enum_po_type(field, bare)
    # `bare` is the PSY *type* (`ACBusTypes.Value`); the PO wrapper is named for the enum
    # itself, so the default drops the `.Value` that `@scoped_enum`'s module namespace
    # adds.
    return get(field, "openapi_enum", replace(bare, r"\.Value$" => ""))
end

"""Whether a `:cost`-kind field's declared PSY type carries its own OpenAPI `oneOf` wrapper —
true for the abstract `"OperationalCost"` or a `Union` of concrete cost types, false when the
field is already one concrete cost struct."""
openapi_cost_needs_wrapper(bare) = bare == "OperationalCost" || startswith(bare, "Union{")

"""The OpenAPI `oneOf` wrapper type name for a `:cost`-kind field that needs one:
`<StructName><PascalCase(field_name)>`, e.g. `operation_cost` -> `OperationCost`."""
function openapi_cost_po_type(struct_name, field_name)
    return struct_name * join(uppercasefirst.(split(field_name, "_")))
end

"""
Validate a field's optional `openapi_unit` override. Only `"pu"` is recognized: it means
the OpenAPI document already carries this field per-unit (its schema `x-unit` is `pu`, not
a natural unit), so a `conversion_unit`-driven division/multiplication would double-convert
it — e.g. `Line.r`/`x`/`b`/`g`, which carry `needs_conversion` + `:ohm`/`:siemens` for PSY's
own SU/CU accessor machinery, but are pu in the document. SiennaSchemas' parity checker is
the intended place to cross-check `"pu"` against the schema's declared `x-unit`; this
generator only recognizes the one value and raises on anything else — never guesses.

Returns `true` when the override applies (skip the conversion arithmetic in both unit-system
methods), `false` when the key is absent. Runs — and can raise — regardless of the field's
converter `kind`; only `:scalar`/`:compound` fields act on a `true` result.
"""
function openapi_validate_unit_override(struct_name, field)
    if !haskey(field, "openapi_unit")
        return false
    end
    value = field["openapi_unit"]
    if value != "pu"
        throw(
            DataFormatError(
                "struct=$struct_name field=$(field["name"]) has unmapped " *
                "openapi_unit=$value (only \"pu\" is supported)",
            ),
        )
    end
    return true
end

"""
`openapi_unit` and `openapi_export_base_kind` are only meaningful on a struct carrying
`openapi_type` — nothing reads them otherwise, so either is stray descriptor noise rather
than a silent no-op. Runs for every item, regardless of annotation; only raises when one of
these (brand new, opt-in) keys is actually present, so an unannotated entry without them is
untouched.
"""
function openapi_check_no_orphan_unit!(item)
    if haskey(item, "openapi_type")
        return nothing
    end
    struct_name = item["struct_name"]
    if haskey(item, "openapi_export_base_kind")
        throw(
            DataFormatError(
                "struct=$struct_name has openapi_export_base_kind=" *
                "$(item["openapi_export_base_kind"]) but no openapi_type; " *
                "openapi_export_base_kind is only meaningful on an annotated struct",
            ),
        )
    end
    for field in item["fields"]
        if haskey(field, "openapi_unit")
            throw(
                DataFormatError(
                    "struct=$struct_name field=$(field["name"]) has openapi_unit=" *
                    "$(field["openapi_unit"]) but the struct has no openapi_type; " *
                    "openapi_unit is only meaningful on an annotated struct",
                ),
            )
        end
    end
    return nothing
end

"""
Classify the natural-units conversion rule for a scalar/compound field from the existing
`needs_conversion` + `conversion_unit` descriptor keys. Returns `:none`, `:power`,
`:impedance`, `:admittance`, or `:voltage` (pass-through, see `OPENAPI_CONVERSION_BASES`).
"""
function openapi_natural_conversion(struct_name, field)
    if !get(field, "needs_conversion", false)
        return :none
    end
    conversion_unit = get(field, "conversion_unit", nothing)
    kind = get(OPENAPI_CONVERSION_BASES, conversion_unit, nothing)
    if isnothing(kind)
        throw(
            DataFormatError(
                "openapi_type=$struct_name field=$(field["name"]) has needs_conversion=true " *
                "with an unmapped conversion_unit=$conversion_unit",
            ),
        )
    end
    return kind
end

"""
Whether an annotated struct has at least one field in the `:power` conversion family
(`needs_conversion=true` with `conversion_unit` one of `:mw`/`:mvar`/`:mva` — the wire's
`power_units` discriminator only ever governs that family, never `:ohm`/`:siemens`
impedance/admittance fields). Determines whether the generated PO struct carries a
`power_units` member: mechanically derived from the descriptor rather than a maintained
list, so it can never drift from the fields that are actually emitted.
"""
function openapi_has_power_units(item)
    for field in item["fields"]
        get(field, "needs_conversion", false) || continue
        get(field, "conversion_unit", nothing) in
        (":mw", ":mvar", ":mva", ":mw_per_minute") && return true
    end
    return false
end

"""
S_base/Z_base source expressions for the conversion arithmetic, requiring the struct's
own `base_power`/`base_voltage` fields (`S_base = po.base_power`;
`Z_base = V_base^2 / S_base`). Resolving `V_base` through a component reference
(e.g. `Line` → its arc's from-bus) is not implemented in this generator pass; raise
rather than guess.
"""
function openapi_base_exprs(struct_name, field_name, conversion, field_names)
    if conversion == :power
        if !("base_power" in field_names)
            throw(
                DataFormatError(
                    "openapi_type=$struct_name field=$field_name needs S_base for a " *
                    ":power conversion but the struct has no base_power field",
                ),
            )
        end
        return (s_base = "po.base_power", z_base = nothing)
    end
    if conversion in (:impedance, :admittance)
        if !("base_power" in field_names) || !("base_voltage" in field_names)
            throw(
                DataFormatError(
                    "openapi_type=$struct_name field=$field_name needs V_base/S_base for " *
                    "a $conversion conversion but the struct has no base_voltage/base_power " *
                    "field on itself; resolving V_base through a component reference is " *
                    "not implemented in this generator pass",
                ),
            )
        end
        return (s_base = "po.base_power", z_base = "(po.base_voltage^2 / po.base_power)")
    end
    return (s_base = nothing, z_base = nothing)
end

"""Operator and base expression for one `conversion` kind: power divides by S_base,
impedance divides by Z_base, admittance multiplies by Z_base."""
function openapi_conversion_op_base(conversion, bases)
    if conversion == :power
        return ("/", bases.s_base)
    end
    if conversion == :impedance
        return ("/", bases.z_base)
    end
    return ("*", bases.z_base)
end

"""
The name this field carries on the PO side, which is its PSY name unless the descriptor
states otherwise with `openapi_name`.

The two diverge when PSY names a field differently from the schema. The override lives on
the field rather than being inferred, so the mapping is stated once, in the descriptor, and
any divergence is declared rather than guessed.
"""
openapi_po_field_name(field) = get(field, "openapi_name", field["name"])

"""
Give every field of an `openapi_dynamic` struct its lower-cased name as `openapi_name`, unless
the descriptor already states one. The dynamics SDK spells each property in lower case.
"""
function openapi_default_dynamic_names!(item)
    if !get(item, "openapi_dynamic", false)
        return nothing
    end
    for field in item["fields"]
        get!(field, "openapi_name", lowercase(field["name"]))
    end
    return nothing
end

"""Emit the `_or_default` call that falls back to `default_expr` when the wire value is
absent. The guard is dispatch on `Union{Nothing, IC.Absent}` inside the helper, not a type
check at the call site: `Absent` is a distinct sentinel from `Nothing`, and dispatch keeps
each emitted expression a plain call the compiler can specialize."""
function openapi_default_wrap(field_name, default_expr)
    return "_or_default(po.$field_name, $default_expr)"
end

"""`openapi_default_wrap` for a field the natural-units method rescales: the helper applies
`op(value, base)` only when the value is present, so the arithmetic never sees the sentinel
and the default is returned unscaled."""
function openapi_default_wrap_scaled(field_name, default_expr, op, base)
    return "_or_default(po.$field_name, $default_expr, ($op), $base)"
end

"""Component-base is always pass-through; only the natural-units expression varies with
`conversion`. Every optional-by-omission field needs an Absent guard — a descriptor
`default` supplies the fallback value; a nullable field with no default falls back to
`nothing` instead."""
function openapi_scalar_exprs(field_name, conversion, nullable, bases, default_expr)
    fallback = if !isnothing(default_expr)
        default_expr
    elseif nullable
        "nothing"
    else
        nothing
    end
    device = "po.$field_name"
    if !isnothing(fallback)
        device = openapi_default_wrap(field_name, fallback)
    end
    if conversion in (:none, :voltage)
        return (device, device)
    end
    op, base = openapi_conversion_op_base(conversion, bases)
    scaled = "po.$field_name $op $base"
    if !isnothing(fallback)
        scaled = openapi_default_wrap_scaled(field_name, fallback, op, base)
    end
    return (device, scaled)
end

"""Compound fields always get member-rebuilt in both methods — the PO struct's compound
type is never PSY's `NamedTuple` alias, so even component-base is not a bare `po.<name>`
passthrough (mirrors `minmax`/`updown`/`fromto` in the reference).

The rebuild goes through `_or_default` (`src/openapi/import_generated_types.jl`) rather
than inline `po.<name>.<m>` member access: the PO struct declares every compound field as
bare `Any`, so inline access is a dynamic `getproperty` chain. `_from_wire` dispatches on
the wire struct once and reads concrete fields after that, so every alias in
[`OPENAPI_COMPOUND_MEMBERS`](@ref) needs a `_from_wire` method. Absent decodes to
`nothing`, which absorbs the nothing-guard a nullable compound used to need in *both*
directions, so `nullable` does not change the emitted expression."""
function openapi_compound_exprs(field_name, bare, members, conversion, nullable, bases)
    device = openapi_default_wrap(field_name, "nothing")
    if conversion in (:none, :voltage)
        return (device, device)
    end
    op, base = openapi_conversion_op_base(conversion, bases)
    return (device, openapi_default_wrap_scaled(field_name, "nothing", op, base))
end

"""
Compute and attach the OpenAPI import-direction converter data for one annotated
descriptor entry (mutates `item`). Only called when `haskey(item, "openapi_type")`; a
descriptor entry without that key never reaches this function.
"""
function compute_openapi_converter!(item, struct_names)
    struct_name = item["struct_name"]
    if haskey(item, "parametric")
        throw(
            DataFormatError(
                "openapi_type=$struct_name is parametric ($(item["parametric"])); " *
                "parametric OpenAPI converters are not implemented in this generator pass",
            ),
        )
    end
    field_names = Set(f["name"] for f in item["fields"])
    kwargs_device = Vector{Dict{String, String}}()
    kwargs_natural = Vector{Dict{String, String}}()

    for field in item["fields"]
        name = field["name"]
        po_name = openapi_po_field_name(field)
        kind, bare, nullable = openapi_classify_field(struct_name, field, struct_names)
        pu_override = openapi_validate_unit_override(struct_name, field)
        if kind == :skip
            continue
        end
        if kind == :cost
            # `convert_cost` has 20-odd return types and the PO cost is a `oneOf` wrapper
            # whose `.value` is `Any`, so the call infers as `Any`. The descriptor states
            # the field's PSY type — assert it, so the constructor is handed something
            # bounded and a cost that converts to the wrong family fails here.
            # A field typed as one concrete cost struct carries no `oneOf` wrapper on the PO
            # side; `.value` only applies when `openapi_cost_needs_wrapper` says it wraps.
            po_cost = if openapi_cost_needs_wrapper(bare)
                "po.$po_name.value"
            else
                "po.$po_name"
            end
            expr = "convert_cost($po_cost)::$bare"
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if kind == :reference
            # `resolve_ref`, not `refs[...]`: a schema-optional reference the document omits
            # arrives as `nothing`, and indexing cannot express that (`refs[nothing]` is a
            # MethodError). The helper returns `nothing` for an absent reference and still
            # errors on one that names an unregistered id. The third argument is the PSY
            # type the descriptor declares, which `refs`' `Dict{Int, Any}` cannot supply.
            expr = "resolve_ref(refs, po.$po_name, $bare)"
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if kind == :enum
            # `@scoped_enum` types construct straight from a string (`ACBusTypes.Value("PV")`);
            # each enum-constrained schema field is its own wrapper struct, so `.value`
            # unwraps it. A field with a descriptor `default` is optional-by-omission on
            # the wire despite being PSY-required, so it falls back to that default rather
            # than dereferencing Absent's `.value`.
            present = "$bare(po.$po_name.value)"
            expr = if haskey(field, "default")
                openapi_default_wrap(po_name, field["default"])
            else
                present
            end
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if kind == :wire
            # The target type is the descriptor's own, so `_wire_to_psy` dispatches on it and
            # on the wire value; a default covers a schema-optional field.
            args = "$bare, po.$po_name"
            if haskey(field, "default")
                args *= ", $(field["default"])"
            end
            expr = "_wire_to_psy($args)"
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        conversion = if pu_override
            :none
        else
            openapi_natural_conversion(struct_name, field)
        end
        bases = openapi_base_exprs(struct_name, name, conversion, field_names)
        if kind == :scalar
            device, natural = openapi_scalar_exprs(
                po_name, conversion, nullable, bases, get(field, "default", nothing),
            )
            if get(item, "openapi_dynamic", false) && !haskey(field, "default") &&
               !nullable
                # A schema-optional property the struct requires has no value to fall back
                # to: absent is an error naming the field.
                device = "_wire_required(po.$po_name, \"$struct_name\", \"$name\")"
                natural = device
            end
        else
            members = OPENAPI_COMPOUND_MEMBERS[bare]
            device, natural =
                openapi_compound_exprs(po_name, bare, members, conversion, nullable, bases)
            # A dynamic block is in one unit system, so its default needs no rescale
            if get(item, "openapi_dynamic", false) && haskey(field, "default")
                device = openapi_default_wrap(po_name, field["default"])
                natural = device
            end
        end
        push!(kwargs_device, Dict("name" => name, "expr" => device))
        push!(kwargs_natural, Dict("name" => name, "expr" => natural))
    end

    po_module = "PO"
    if get(item, "openapi_dynamic", false)
        po_module = "PD"
    end
    item["openapi_po_type"] = po_module * "." * item["openapi_type"]
    item["openapi_kwargs_device"] = kwargs_device
    item["openapi_kwargs_natural"] = kwargs_natural
    return nothing
end

# ──────────────────────────────────────────────────────────────────────────────────────
# OpenAPI export-direction (`to_openapi`) converter generation — the inverse of
# `compute_openapi_converter!` above. Shares its field classification
# (`openapi_classify_field`), unit-override validation (`openapi_validate_unit_override`),
# natural-units conversion rule (`openapi_natural_conversion`), and compound-member table
# (`OPENAPI_COMPOUND_MEMBERS`), so a field's role can never disagree between directions.
# Builds a PO struct from the PSY component's own `get_*` accessors rather than a PSY
# component from a PO struct's fields, and multiplies by the S_base/Z_base anchor where
# `from_openapi` divides.
# ──────────────────────────────────────────────────────────────────────────────────────

"""
Where an exported struct reads its S_base anchor, and which unit system it requests the
convertible field in. Every annotated struct reads its own `_get_base_power` in device
units (`CU`) — the default, `openapi_export_base_kind` absent or `"device"`. A struct whose
`base_power_kind` (`src/models/components.jl`) is `SystemBasePower` is the exception: its own
`base_power` field is not the per-unit anchor for a directly-constructed, unattached
component (`add_component!` is what keeps it synced to the system base), so it must read the
document-level anchor instead (`get_base_power(refs)`, unit system `SU`) — set
`openapi_export_base_kind: "system"` on that struct's descriptor entry to opt in.
"""
function openapi_export_base_source(item)
    kind = get(item, "openapi_export_base_kind", "device")
    if kind == "device"
        return (unit_arg = "CU", base_expr = "_get_base_power(value)")
    end
    if kind == "system"
        return (unit_arg = "SU", base_expr = "get_base_power(refs)")
    end
    throw(
        DataFormatError(
            "openapi_type=$(item["struct_name"]) has unmapped openapi_export_base_kind=" *
            "$kind (only \"device\" or \"system\" are supported)",
        ),
    )
end

"""
The `display_units_arg` trait's right-hand side for one field, as an emitted expression:
the descriptor's `display_units` (default `SU`) as a `u"..."` unit. A rate field's names a
time as well (`SU/minute`).
"""
display_units_expr(field) = "u\"$(get(field, "display_units", "SU"))\""

"""
The unit argument the export-direction getter is called with for one field.

Per *field*, not per struct: every convertible field on a struct reads the same base
(`base_source.unit_arg`), but a rate field's getter rejects a bare marker -- it must be
told the time its stored value is denominated in.
"""
function openapi_export_field_unit_arg(field, base_source)
    if get(field, "conversion_unit", nothing) == ":mw_per_minute"
        return "u\"$(base_source.unit_arg)/minute\""
    end
    return "u\"$(base_source.unit_arg)\""
end

"""The PSY-side accessor name for one field: the public `get_X`, unless the descriptor
marks the field `exclude_getter`, in which case only the internal `_get_X` exists."""
function openapi_export_getter_name(field)
    if get(field, "exclude_getter", false)
        return "_get_" * field["name"]
    end
    return "get_" * field["name"]
end

"""
S_base/Z_base source expressions for the export-direction conversion arithmetic — mirrors
`openapi_base_exprs`, reading the PSY component's own getters (`base_source.base_expr` for
S_base, `get_base_voltage(value)` for V_base) instead of the PO struct's raw fields. Raises
under the same conditions as the import side: `:power` needs `base_power` on the struct;
`:impedance`/`:admittance` also need `base_voltage`.
"""
function openapi_export_base_exprs(
    struct_name,
    field_name,
    conversion,
    field_names,
    base_source,
)
    if conversion == :power
        if !("base_power" in field_names)
            throw(
                DataFormatError(
                    "openapi_type=$struct_name field=$field_name needs S_base for a " *
                    ":power export conversion but the struct has no base_power field",
                ),
            )
        end
        return (s_base = base_source.base_expr, z_base = nothing)
    end
    if conversion in (:impedance, :admittance)
        if !("base_power" in field_names) || !("base_voltage" in field_names)
            throw(
                DataFormatError(
                    "openapi_type=$struct_name field=$field_name needs V_base/S_base for " *
                    "a $conversion export conversion but the struct has no base_voltage/" *
                    "base_power field on itself; resolving V_base through a component " *
                    "reference is not implemented in this generator pass",
                ),
            )
        end
        z_base = "(get_base_voltage(value)^2 / $(base_source.base_expr))"
        return (s_base = base_source.base_expr, z_base = z_base)
    end
    return (s_base = nothing, z_base = nothing)
end

"""Operator and base expression for one `conversion` kind, export direction — the inverse
of `openapi_conversion_op_base`: power and impedance multiply (device pu * base = natural
value, undoing the import side's divide), admittance divides (undoing import's multiply)."""
function openapi_export_conversion_op_base(conversion, bases)
    if conversion == :power
        return ("*", bases.s_base)
    end
    if conversion == :impedance
        return ("*", bases.z_base)
    end
    return ("/", bases.z_base)
end

"""Component-base/natural-units export expressions for one non-`base_power` scalar field.
Device is `get_X(value)` with no conversion, or `get_X(value, unit_arg)` under a real
conversion; natural additionally combines with the S_base/Z_base anchor and is otherwise
identical to device (mirrors `openapi_scalar_exprs`, inverted). A nullable field with no
conversion wraps through `_optional_to_wire` (nothing → `IC.ABSENT`); one with a real
conversion scales through `_scale_optional_po`, which only multiplies — so a nullable field
under `:admittance` (a divide) raises rather than guessing; no annotated struct today has
one. An `openapi_required_nullable` field is required by the schema yet accepts `null`, so
`nothing` goes on the wire as `null` and is never replaced by `IC.ABSENT`."""
function openapi_export_scalar_exprs(
    struct_name,
    field_name,
    conversion,
    nullable,
    getter,
    bases,
    unit_arg;
    required_nullable::Bool = false,
)
    if conversion in (:none, :voltage)
        # A `:voltage` getter still needs its units argument; the value is not rescaled.
        device = conversion == :none ? "$getter(value)" : "$getter(value, $unit_arg)"
        if !nullable || required_nullable
            return (device, device)
        end
        expr = "_optional_to_wire($device)"
        return (expr, expr)
    end
    device = "$getter(value, $unit_arg)"
    op, base = openapi_export_conversion_op_base(conversion, bases)
    if !nullable
        return (device, "$device $op $base")
    end
    if required_nullable && op == "*"
        return (device, "_scale_nullable_po($device, $base)")
    end
    if op != "*"
        throw(
            DataFormatError(
                "openapi_type=$struct_name field=$field_name is a nullable scalar with a " *
                "$conversion export conversion (a divide); not implemented in this " *
                "generator's export pass — _scale_optional_po only multiplies",
            ),
        )
    end
    return (device, "_scale_optional_po($device, $base)")
end

"""The PO constructor to call for a compound field in the COMPONENT_BASE method: the
`optional` variant when the field is nullable, `required` otherwise."""
function openapi_export_compound_ctor_device(ctors, nullable)
    if nullable
        return ctors.optional
    end
    return ctors.required
end

"""The PO constructor to call for a compound field in the NATURAL_UNITS method: same as
COMPONENT_BASE when there is no conversion to apply, otherwise the `_scaled` sibling."""
function openapi_export_compound_ctor_natural(ctors, nullable, conversion)
    if conversion == :none
        return openapi_export_compound_ctor_device(ctors, nullable)
    end
    if nullable
        return ctors.optional_scaled
    end
    return ctors.required_scaled
end

"""Component-base/natural-units export expressions for one compound field (mirrors
`openapi_compound_exprs`, inverted). Every `_scaled`/`_scaled_optional` compound helper in
`src/openapi/export_generated_types.jl` only multiplies, so `:power`/`:impedance` (both
multiply on export) are implemented but `:admittance` (a divide) raises — no annotated
struct today has an admittance compound field. Only the compound aliases with a matching
entry in [`OPENAPI_EXPORT_COMPOUND_CTORS`](@ref) are supported; both raise rather than
guess."""
function openapi_export_compound_exprs(
    struct_name,
    field_name,
    bare,
    conversion,
    nullable,
    getter,
    bases,
    unit_arg,
)
    if conversion == :admittance
        throw(
            DataFormatError(
                "openapi_type=$struct_name field=$field_name is a compound field with a " *
                ":admittance export conversion (a divide); not implemented in this " *
                "generator's export pass — the compound PO constructors only multiply",
            ),
        )
    end
    ctors = get(OPENAPI_EXPORT_COMPOUND_CTORS, bare, nothing)
    if isnothing(ctors)
        throw(
            DataFormatError(
                "openapi_type=$struct_name field=$field_name has compound type $bare with " *
                "no export converter helper registered in OPENAPI_EXPORT_COMPOUND_CTORS",
            ),
        )
    end
    device_ctor = openapi_export_compound_ctor_device(ctors, nullable)
    if conversion == :voltage
        device = "$device_ctor($getter(value, $unit_arg))"
        return (device, device)
    end
    natural_ctor = openapi_export_compound_ctor_natural(ctors, nullable, conversion)
    if isnothing(device_ctor) || isnothing(natural_ctor)
        variant = "required"
        if nullable
            variant = "optional"
        end
        throw(
            DataFormatError(
                "openapi_type=$struct_name field=$field_name has no $variant export " *
                "converter for compound type $bare with conversion=$conversion",
            ),
        )
    end
    if conversion == :none
        device_getter = "$getter(value)"
        device = "$device_ctor($device_getter)"
        return (device, device)
    end
    device_getter = "$getter(value, $unit_arg)"
    device = "$device_ctor($device_getter)"
    _, base = openapi_export_conversion_op_base(conversion, bases)
    natural = "$natural_ctor($device_getter, $base)"
    return (device, natural)
end

"""
Compute and attach the OpenAPI export-direction converter data for one annotated
descriptor entry (mutates `item`). Only called when `haskey(item, "openapi_type")`.
"""
function compute_openapi_export_converter!(item, struct_names)
    struct_name = item["struct_name"]
    if haskey(item, "parametric")
        throw(
            DataFormatError(
                "openapi_type=$struct_name is parametric ($(item["parametric"])); " *
                "parametric OpenAPI export converters are not implemented in this " *
                "generator pass",
            ),
        )
    end
    field_names = Set(f["name"] for f in item["fields"])
    kwargs_device = Vector{Dict{String, String}}()
    kwargs_natural = Vector{Dict{String, String}}()
    # `id` is not a descriptor field — it is the reflexive lookup registered by the document
    # walk before `to_openapi` is ever called (see the header comment in `src/openapi/
    # export_generated_types.jl`) — so it is prepended directly rather than discovered by
    # iterating `item["fields"]`.
    push!(kwargs_device, Dict("name" => "id", "expr" => "component_id(refs, value)"))
    push!(kwargs_natural, Dict("name" => "id", "expr" => "component_id(refs, value)"))
    base_source = nothing

    for field in item["fields"]
        # The emitted kwarg is the PO field name, which `openapi_name` may override.
        name = openapi_po_field_name(field)
        kind, bare, nullable = openapi_classify_field(struct_name, field, struct_names)
        pu_override = openapi_validate_unit_override(struct_name, field)
        if kind == :skip
            continue
        end
        if kind == :cost
            getter = "$(openapi_export_getter_name(field))(value)"
            inner = "convert_cost_to_openapi($getter)"
            # A field typed as one concrete cost struct is already the PO field's declared
            # type; `openapi_cost_needs_wrapper` says when wrapping applies instead.
            expr = if openapi_cost_needs_wrapper(bare)
                po_type = openapi_cost_po_type(struct_name, field["name"])
                "PO.$po_type($inner)"
            else
                inner
            end
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if kind == :reference
            getter = "$(openapi_export_getter_name(field))(value)"
            if nullable
                expr = "_component_id_optional(refs, $getter)"
            else
                expr = "component_id(refs, $getter)"
            end
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if kind == :enum
            # `string` on a `@scoped_enum` yields the document's exact spelling, which the
            # PO wrapper then validates against the schema's allowed values — the inverse of
            # the import direction's `EnumType(po.field.value)`.
            po_enum = openapi_enum_po_type(field, bare)
            expr = "PO.$po_enum(string($(openapi_export_getter_name(field))(value)))"
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if kind == :wire
            getter = "$(openapi_export_getter_name(field))(value)"
            expr = "_psy_to_wire($getter)"
            if haskey(field, "openapi_wire")
                expr = "_psy_to_wire($(field["openapi_wire"]), $getter)"
            end
            push!(kwargs_device, Dict("name" => name, "expr" => expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => expr))
            continue
        end
        if name == "base_power" && !get(item, "openapi_dynamic", false)
            if isnothing(base_source)
                base_source = openapi_export_base_source(item)
            end
            push!(kwargs_device, Dict("name" => name, "expr" => base_source.base_expr))
            push!(kwargs_natural, Dict("name" => name, "expr" => base_source.base_expr))
            continue
        end
        conversion = if pu_override
            :none
        else
            openapi_natural_conversion(struct_name, field)
        end
        bases = (s_base = nothing, z_base = nothing)
        unit_arg = nothing
        if conversion != :none
            if isnothing(base_source)
                base_source = openapi_export_base_source(item)
            end
            unit_arg = openapi_export_field_unit_arg(field, base_source)
            bases = openapi_export_base_exprs(
                struct_name,
                name,
                conversion,
                field_names,
                base_source,
            )
        end
        getter = openapi_export_getter_name(field)
        if kind == :scalar
            device, natural = openapi_export_scalar_exprs(
                struct_name, name, conversion, nullable, getter, bases, unit_arg;
                required_nullable = get(field, "openapi_required_nullable", false),
            )
        else
            device, natural = openapi_export_compound_exprs(
                struct_name, name, bare, conversion, nullable, getter, bases, unit_arg,
            )
        end
        push!(kwargs_device, Dict("name" => name, "expr" => device))
        push!(kwargs_natural, Dict("name" => name, "expr" => natural))
    end

    if get(item, "has_power_units", false)
        # `_power_units_string` returns the `IC.UnitSystem` wrapper the document wants, so
        # there is nothing to wrap here.
        push!(
            kwargs_device,
            Dict("name" => "power_units", "expr" => "_power_units_string(CU)"),
        )
        push!(
            kwargs_natural,
            Dict("name" => "power_units", "expr" => "_power_units_string(NU)"),
        )
    end

    item["openapi_export_kwargs_device"] = kwargs_device
    item["openapi_export_kwargs_natural"] = kwargs_natural
    return nothing
end

"""The element names of each compound field type, matching the `set_value` methods in
`src/models/components.jl`. A convertible field of one of these types accepts a
`NamedTuple` value; every other convertible field is scalar and does not."""
const COMPOUND_FIELD_KEYS = Dict(
    "MinMax" => "(:min, :max)",
    "UpDown" => "(:up, :down)",
    "FromTo" => "(:from, :to)",
    "FromTo_ToFrom" => "(:from_to, :to_from)",
    "StartUpShutDown" => "(:startup, :shutdown)",
)

"""The `NamedTuple` signature whose elements are all untagged numbers, for a convertible
field of a compound type — the setter fallback that reports the missing units. Returns an
empty string for a scalar field, so no `NamedTuple` method is emitted for one."""
function compound_untagged_signature(data_type::AbstractString)
    base_type = replace(data_type, r"^Union\{Nothing, *(.*)\}$" => s"\1")
    keys = get(COMPOUND_FIELD_KEYS, base_type, nothing)
    isnothing(keys) && return ""
    return "NamedTuple{$keys, <:Tuple{Vararg{_UntaggedNumber}}}"
end

function read_json_data(filename::String)
    return open(filename) do io
        data = JSON.parse(io; dicttype = Dict{String, Any})
        if data isa Array
            return data
        elseif data isa Dict && haskey(data, "auto_generated_structs")
            return data["auto_generated_structs"]
        else
            throw(DataFormatError("$filename has invalid format"))
        end
    end
end

function generate_structs(directory, data::Vector; print_results = true)
    struct_names = Vector{String}()
    unique_accessor_functions = Set{String}()
    unique_setter_functions = Set{String}()
    openapi_struct_names = Set(it["struct_name"] for it in data)

    for item in data
        openapi_check_no_orphan_unit!(item)
        has_internal = false
        accessors = Vector{Dict}()
        setters = Vector{Dict}()
        item["has_null_values"] = true
        has_non_default_values = false

        item["constructor_func"] = item["struct_name"]
        item["closing_constructor_text"] = ""
        if haskey(item, "parametric")
            item["constructor_func"] *= "{T}"
            item["closing_constructor_text"] = " where T <: $(item["parametric"])"
        end

        parameters = Vector{Dict}()
        conversion_setters = Vector{Dict}()
        for field in item["fields"]
            param = field
            param["struct_name"] = item["struct_name"]
            param["converts"] = get(param, "needs_conversion", false)
            if haskey(param, "valid_range")
                if typeof(param["valid_range"]) == Dict{String, Any}
                    min = param["valid_range"]["min"]
                    max = param["valid_range"]["max"]
                    param["valid_range"] = "($min, $max)"
                elseif typeof(param["valid_range"]) == String
                    param["valid_range"] = param["valid_range"]
                end
            end
            if haskey(param, "default")
                param["default"] = string(param["default"])
            end
            push!(parameters, param)

            # Allow accessor functions to be re-implemented from another module.
            # If this key is defined then the accessor function will not be exported.
            # Example:  get_name is defined in InfrastructureSystems and re-implemented in
            # PowerSystems.
            if haskey(param, "accessor_module")
                accessor_module = param["accessor_module"] * "."
                create_docstring = false
            else
                accessor_module = ""
                create_docstring = true
            end
            accessor_name = accessor_module * "get_" * param["name"]
            setter_name = accessor_module * "set_" * param["name"] * "!"
            conversion_unit = get(param, "conversion_unit", "nothing")
            include_getter = !get(param, "exclude_getter", false)
            if include_getter
                push!(
                    accessors,
                    Dict(
                        "name" => param["name"],
                        "accessor" => accessor_name,
                        "create_docstring" => create_docstring,
                        "needs_conversion" => get(param, "needs_conversion", false),
                        "conversion_unit" => conversion_unit,
                        # Units argument used when displaying the field (tables, REPL);
                        # override per field in the descriptor with "display_units".
                        "display_units" => display_units_expr(param),
                        # The units trait dispatches on the component's concrete
                        # type, so parametric structs need the `Type{Name{T}} where`
                        # form (`Type{Name}` is the UnionAll and never matches a
                        # concrete `Name{...}`); concrete structs use the exact form.
                        "units_type_sig" => if haskey(item, "parametric")
                            "Type{$(item["struct_name"]){T}}"
                        else
                            "Type{$(item["struct_name"])}"
                        end,
                        # The bound is substituted inside a literal `where {T <: …}`
                        # template fragment (values get HTML-escaped; literals don't).
                        "units_bound" => get(item, "parametric", false),
                    ),
                )
            else
                internal_name = "_get_" * param["name"]
                push!(
                    accessors,
                    Dict(
                        "name" => param["name"],
                        "accessor" => internal_name,
                        "create_docstring" => false,
                        "needs_conversion" => false,
                        "conversion_unit" => "nothing",
                    ),
                )
            end
            # No generated `set_base_power!`: moving a base under stored per-unit values
            # changes what they mean. The hand-written one points to `rebase_component!`.
            include_setter =
                !get(param, "exclude_setter", false) && param["name"] != "base_power"
            # The kwarg constructor calls these, so `exclude_setter` needs a hand-written one.
            if param["converts"]
                push!(
                    conversion_setters,
                    Dict(
                        "name" => param["name"],
                        "setter" => setter_name,
                        "conversion_unit" => conversion_unit,
                    ),
                )
            end
            if include_setter
                push!(
                    setters,
                    Dict(
                        "name" => param["name"],
                        "setter" => setter_name,
                        "data_type" => param["data_type"],
                        "create_docstring" => create_docstring,
                        "needs_conversion" => get(param, "needs_conversion", false),
                        "conversion_unit" => conversion_unit,
                        "compound_untagged" => compound_untagged_signature(
                            param["data_type"],
                        ),
                    ),
                )
            end
            if field["name"] != "internal" && accessor_module == ""
                # exclude_getter/exclude_setter mean "hand-written elsewhere" (e.g.
                # unit-aware accessors with different signatures), not "nonexistent" —
                # always export the public name.
                push!(unique_accessor_functions, accessor_name)
                push!(unique_setter_functions, setter_name)
                # Export the `_unitful` companion only when the getter is actually
                # generated. `exclude_getter` fields emit only the private `_get_X`
                # (needs_conversion forced false) and have both `get_X` and
                # `get_X_unitful` hand-written, so exporting on needs_conversion alone
                # would export a symbol this generator never defined.
                if include_getter && get(param, "needs_conversion", false)
                    push!(unique_accessor_functions, accessor_name * "_unitful")
                end
            end

            param["kwarg_value"] = ""
            if !isnothing(get(param, "default", nothing))
                param["kwarg_value"] = "=" * param["default"]
            elseif !isnothing(get(param, "internal_default", nothing))
                param["kwarg_value"] = "=" * string(param["internal_default"])
                has_internal = true
                continue
            else
                has_non_default_values = true
            end

            # This controls whether a demo constructor will be generated.
            if isnothing(get(param, "null_value", nothing)) &&
               isnothing(get(param, "default", nothing))
                item["has_null_values"] = false
            else
                if isnothing(get(param, "null_value", nothing))
                    item["null_value"] = param["default"]
                end
                if param["data_type"] == "String"
                    param["quotes"] = true
                end
            end
        end

        item["parameters"] = parameters
        item["conversion_setters"] = conversion_setters
        item["has_conversion"] = !isempty(conversion_setters)
        item["accessors"] = accessors
        item["setters"] = setters
        # If all parameters have defaults then the positional constructor will
        # collide with the kwarg constructor.
        item["needs_positional_constructor"] = has_internal && has_non_default_values

        if haskey(item, "openapi_type")
            openapi_default_dynamic_names!(item)
            item["has_power_units"] = openapi_has_power_units(item)
            compute_openapi_converter!(item, openapi_struct_names)
            compute_openapi_export_converter!(item, openapi_struct_names)
        end

        filename = joinpath(directory, item["struct_name"] * ".jl")
        open(filename, "w") do io
            write(io, strip(MU.render(STRUCT_TEMPLATE, item)))
            write(io, "\n")
            push!(struct_names, item["struct_name"])
        end

        if print_results
            println("Wrote $filename")
        end
    end

    accessors = sort!(collect(unique_accessor_functions))
    setters = sort!(collect(unique_setter_functions))
    filename = joinpath(directory, "includes.jl")
    open(filename, "w") do io
        for name in struct_names
            write(io, "include(\"$name.jl\")\n")
        end
        write(io, "\n")

        for accessor in accessors
            write(io, "export $accessor\n")
        end
        for setter in setters
            write(io, "export $setter\n")
        end
        if print_results
            println("Wrote $filename")
        end
    end
end

function generate_structs(
    input_file::AbstractString,
    output_directory::AbstractString;
    print_results = true,
)
    # Include each generated file.
    if !isdir(output_directory)
        mkdir(output_directory)
    end

    data = read_json_data(input_file)
    generate_structs(output_directory, data; print_results = print_results)
    return
end

"""
Return true if the structs defined in `existing_dir` match structs freshly generated from
`descriptor_file`.
"""
function test_generated_structs(descriptor_file, existing_dir)
    output_dir = mktempdir()

    generate_structs(descriptor_file, output_dir; print_results = false)

    matched = true
    for (file1, file2) in zip(readdir(output_dir), readdir(existing_dir))
        path1 = joinpath(output_dir, file1)
        path2 = joinpath(existing_dir, file2)
        for (line1, line2) in zip(readlines(path1), readlines(path2))
            # Note: must strip the line endings.
            line1 = strip(line1)
            line2 = strip(line2)
            if line1 != line2
                @error "Generated structs do not match descriptor file" file1 line1 line2
                matched = false
                # Every line will now fail. Trying to use system utilities like diff didn't
                # work well across platforms.
                break
            end
        end
    end

    rm(output_dir; recursive = true)
    return matched
end

end # module StructGeneration
