# Export-direction helpers shared by the generated `to_openapi` methods (emitted by
# `compute_openapi_export_converter!` in src/generate_structs.jl) and by export_handwritten.jl.

# ── Compound-field helpers (component-base pu) ──
#
# These fields are schema-optional-by-omission, not nullable — encoding `nothing` fails
# schema validation, so a missing PSY-side value emits `IC.ABSENT` instead.

_minmax_po(nt) = IC.MinMax(; min = nt.min, max = nt.max)
_minmax_po_optional(::Nothing) = IC.ABSENT
_minmax_po_optional(nt) = _minmax_po(nt)
_minmax_po_scaled(nt, base) = IC.MinMax(; min = nt.min * base, max = nt.max * base)
_minmax_po_scaled_optional(::Nothing, base) = IC.ABSENT
_minmax_po_scaled_optional(nt, base) = _minmax_po_scaled(nt, base)

_updown_po_optional(::Nothing) = IC.ABSENT
_updown_po_optional(nt) = IC.UpDown(; up = nt.up, down = nt.down)
_updown_po_scaled_optional(::Nothing, base) = IC.ABSENT
_updown_po_scaled_optional(nt, base) = IC.UpDown(; up = nt.up * base, down = nt.down * base)

_operational_flow_limit_po_optional(::Nothing) = IC.ABSENT
_operational_flow_limit_po_optional(nt) =
    _operational_flow_limit_po_scaled_optional(nt, 1.0)
_operational_flow_limit_po_scaled_optional(::Nothing, base) = IC.ABSENT
_operational_flow_limit_po_scaled_optional(nt, base) = PC.OperationalFlowLimit(;
    from_to_min = nt.from_to.min * base,
    from_to_max = nt.from_to.max * base,
    to_from_min = nt.to_from.min * base,
    to_from_max = nt.to_from.max * base,
)

_startup_shutdown_po_optional(::Nothing) = IC.ABSENT
_startup_shutdown_po_optional(nt) =
    PC.StartUpShutDown(; startup = nt.startup, shutdown = nt.shutdown)
_startup_shutdown_po_scaled_optional(::Nothing, base) = IC.ABSENT
_startup_shutdown_po_scaled_optional(nt, base) =
    PC.StartUpShutDown(; startup = nt.startup * base, shutdown = nt.shutdown * base)

_startup_stages_po_optional(::Nothing) = IC.ABSENT
_startup_stages_po_optional(nt) = PC.StartUpStages(;
    startup_stages_type = "STAGES",
    hot = nt.hot,
    warm = nt.warm,
    cold = nt.cold,
)

_turbinepump_po(nt) = PC.TurbinePump(; turbine = nt.turbine, pump = nt.pump)

_fromto_po(nt) = IC.FromTo(; from = nt.from, to = nt.to)
_fromto_tofrom_po(nt) = IC.FromToToFrom(; from_to = nt.from_to, to_from = nt.to_from)
_fromto_tofrom_po_scaled(nt, base) =
    IC.FromToToFrom(; from_to = nt.from_to * base, to_from = nt.to_from * base)
_inout_po(nt) = IC.InOut(; in = nt.in, out = nt.out)
_inout_po_optional(::Nothing) = IC.ABSENT
_inout_po_optional(nt) = _inout_po(nt)
# Inverse of the import side's `_complex_number` (import_handwritten.jl).
_complex_number_po(c) = IC.ComplexNumber(; real = real(c), imag = imag(c))

_scale_optional_po(::Nothing, base) = IC.ABSENT
_scale_optional_po(v, base) = v * base
# A required-but-nullable wire field takes `null`, not an absent key.
_scale_nullable_po(::Nothing, base) = nothing
_scale_nullable_po(v, base) = v * base

"""`component_id`, but tolerant of a `nothing` field (e.g. `ACBus.area`/`load_zone`) —
emits `IC.ABSENT` rather than `nothing`."""
_component_id_optional(::OpenAPIRefs, ::Nothing) = IC.ABSENT
_component_id_optional(refs::OpenAPIRefs, component) = component_id(refs, component)

# Scoped enums convert directly (`EnumType(s)` in, `string(e)` out — see `@scoped_enum` in
# IS), so no enum tables exist anywhere in the converters. `_invert` remains for the
# genuinely non-enum string maps (`RESERVE_DIRECTION`, a string → type-parameter table),
# whose reverse direction is derived from the forward table rather than hand-written again,
# so the two cannot drift.
_invert(d) = Dict(v => k for (k, v) in d)

# ── dynamics wire shapes (inverse of `_wire_to_psy` in import_generated_types.jl) ──
_updown_po(nt) = IC.UpDown(; up = nt.up, down = nt.down)

_psy_to_wire(x::NTuple{N, Float64}) where {N} = Float64[x...]
_psy_to_wire(x::Vector{Float64}) = copy(x)
_psy_to_wire(x::Vector{IS.XY_COORDS}) =
    [IC.TwoDimensionalFunctionPoint(; x = p.x, y = p.y) for p in x]
_psy_to_wire(x::Vector{Tuple{Float64, Float64}}) = [Float64[p...] for p in x]
_psy_to_wire(::Type{PC.DbdPnts}, x::Tuple{Float64, Float64}) =
    PC.DbdPnts(; dbd1 = x[1], dbd2 = x[2])
_psy_to_wire(::Type{PC.FdbdPnts}, x::Tuple{Float64, Float64}) =
    PC.FdbdPnts(; fdbd1 = x[1], fdbd2 = x[2])
_psy_to_wire(x::NamedTuple{(:fdbd1, :fdbd2)}) =
    PC.FdbdPnts(; fdbd1 = x.fdbd1, fdbd2 = x.fdbd2)
_psy_to_wire(x::NamedTuple{(:V1, :V2, :V3, :V4)}) =
    PD.VoltVarPnts(; v1 = x.V1, v2 = x.V2, v3 = x.V3, v4 = x.V4)
_psy_to_wire(x::NamedTuple{(:vrt1, :vrt2, :vrt3, :vrt4, :vrt5)}) =
    PD.VoltageRideThroughPnts(;
        vrt1 = x.vrt1, vrt2 = x.vrt2, vrt3 = x.vrt3, vrt4 = x.vrt4, vrt5 = x.vrt5,
    )
_psy_to_wire(x::NamedTuple{(:tvrt1, :tvrt2, :tvrt3)}) =
    PD.VoltageRideThroughTimePnts(; tvrt1 = x.tvrt1, tvrt2 = x.tvrt2, tvrt3 = x.tvrt3)
_psy_to_wire(x::NamedTuple{(:frt1, :frt2, :frt3, :frt4)}) = PD.FrequencyRideThroughPnts(;
    frt1 = x.frt1, frt2 = x.frt2, frt3 = x.frt3, frt4 = x.frt4,
)
_psy_to_wire(x::NamedTuple{(:tfrt1, :tfrt2)}) =
    PD.FrequencyRideThroughTimePnts(; tfrt1 = x.tfrt1, tfrt2 = x.tfrt2)
