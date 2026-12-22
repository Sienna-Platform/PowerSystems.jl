# Public API Reference

## Modeling

```@autodocs
Modules = [PowerSystems]
Pages   = ["PowerSystems.jl",
           "branches.jl",
           "components.jl",
           "injection.jl",
           "devices.jl",
           "loads.jl",
           "supplemental_constructors",
           "generation.jl",
           "reserves.jl",
           "storage.jl",
           "services.jl",
           "operational_policies.jl",
           "transmission_interface.jl",
           "mutually_exclusive_units.jl",
           "topological_elements.jl",
           "dynamic_models.jl",
           "static_models.jl",
           "subsystems.jl",
           "dynamic_models.jl",
           "operational_cost.jl",
           "cost_function_timeseries.jl",
           "definitions.jl",
           "transformer_circuits.jl",
           "TransformerCircuit.jl",
           "market_components.jl",
           "trading_hub.jl",
           "virtual_participant.jl"
           ]
Public = true
Private = false
```

## Supplemental Attributes

```@autodocs
Modules = [PowerSystems]
Pages   = ["outages.jl",
           "contingencies.jl",
           "impedance_correction.jl",
           "plant_attribute.jl",
           "emissions_data.jl",
           "substation.jl"
           ]
Public = true
Private = false
```

<!--
Documenter applies a block's `Filter` to every documented binding in `Modules`
before narrowing by `Pages`, so every `Modules = [IS]` filter below sees IS's
`const … = Union{…}` aliases (e.g. `TimeSeriesValueCurve`) as well as non-type
constants. `nameof` has no method for a `Union` (or a `String`), so each filter
below that calls `nameof` must first restrict `t` to the kinds `nameof` accepts:
`DataType`, `UnionAll`, or `Function`.
-->

```@autodocs
Modules = [IS]
Pages   = ["geographic_supplemental_attribute.jl"
        ]
Order = [:type, :function]
Filter = t -> (t isa DataType || t isa UnionAll || t isa Function) && nameof(t) in names(PowerSystems)
```

## Operating Costs

```@autodocs
Modules = [IS]
Pages   = ["production_variable_cost_curve.jl",
            "cost_aliases.jl",
            "value_curve.jl",
           ]
Order = [:type, :function]
Filter = t -> (t isa DataType || t isa UnionAll || t isa Function) && nameof(t) in names(PowerSystems)
```

## Time Series

```@autodocs
Modules = [IS]
Pages   = ["abstract_time_series.jl",
           "deterministic.jl",
           "deterministic_single_time_series.jl",
           "probabilistic.jl",
           "scenarios.jl",
           "static_time_series.jl",
           "single_time_series.jl",
           "forecasts.jl",
           ]
Order = [:type, :function]
Filter = t -> (t isa DataType || t isa UnionAll || t isa Function) && nameof(t) in names(PowerSystems)
```

```@autodocs
Modules = [IS]
Pages   = ["time_series_cache.jl",
            "time_series_interface.jl",
            "time_series_structs.jl",
            "store.jl",
            "time_series_parser.jl",
            "infrastore.jl",
            "utils/print.jl"]
Order = [:type, :function]
Filter = t -> (t isa DataType || t isa UnionAll || t isa Function) && nameof(t) in names(PowerSystems)
```

```@docs
get_time_series_conversion_factor
get_time_series_quantity
```

## System

```@autodocs
Modules = [PowerSystems]
Pages   = ["get_components_interface.jl", "base.jl"]
Public = true
Private = false
Filter = t -> t ∈ [System]
```

```@autodocs
Modules = [PowerSystems]
Pages   = ["get_components_interface.jl", "base.jl"]
Public = true
Private = false
Filter = t -> t ∉ [System]
```

```@autodocs
Modules = [PowerSystems]
Pages   = ["utils/print.jl",
           "utils/generate_struct_files.jl"]
Public = true
Private = false
Filter = t -> t ∉ [System]
```

## Advanced Component Selection

The primary way to retrieve components in PowerSystems.jl is with the [`get_components`](@ref) and similar `get_*` methods above. The following `ComponentSelector` interface offers advanced, repeatable component selection primarily for multi-scenario post-processing analytics. See [`PowerAnalytics.jl`](https://sienna-platform.github.io/PowerAnalytics.jl/stable/).

```@autodocs
Modules = [IS]
Pages   = ["component_selector.jl"]
Filter  = t -> (t isa DataType || t isa UnionAll || t isa Function) && nameof(t) in names(PowerSystems) && getproperty(PowerSystems, nameof(t)) === t && !(nameof(t) in [:SingularComponentSelector, :PluralComponentSelector, :DynamicallyGroupedComponentSelector, :subtype_to_string, :component_to_qualified_string])
```

```@autodocs
Modules = [PowerSystems]
Pages   = ["component_selector_interface.jl"]
Public  = true
Private = false
```

```@autodocs
Modules = [IS]
Pages   = ["component_selector.jl"]
Filter  = t -> (t isa DataType || t isa UnionAll || t isa Function) && nameof(t) in names(PowerSystems) && getproperty(PowerSystems, nameof(t)) === t && (nameof(t) in [:SingularComponentSelector, :PluralComponentSelector, :DynamicallyGroupedComponentSelector, :subtype_to_string, :component_to_qualified_string])
```

## Additional Component Methods

```@autodocs
Modules = [PowerSystems]
Pages   = ["supplemental_accessors.jl",
           "supplemental_setters.jl"]
Public = true
Private = false
```

## Units

```@autodocs
Modules = [PowerSystems]
Pages   = ["units/conversions.jl"]
Public = true
Private = false
```

## Serialization

```@autodocs
Modules = [PowerSystems]
Pages   = ["openapi/file_io.jl", "openapi/refs.jl", "openapi/export_document.jl",
           "openapi/import_document.jl"]
Public = true
Private = false
```

## [Deprecated Methods](@id deprecated)

```@autodocs
Modules = [PowerSystems]
Pages   = ["deprecated.jl"]
Public = true
Private = false
```

## Parsing

```@autodocs
Modules = [PowerSystems]
Pages = ["parsers/power_system_table_data.jl",
         "parsers/power_models_data.jl",
         "parsers/TAMU_data.jl",
         "parsers/psse_dynamic_data.jl",
         "parsers/pm_io/common.jl",
         "parsers/im_io/matlab.jl"]
Public = true
Private = false
Filter = t -> t ∉ [System]
```

## [Logging](@id logging)

```@autodocs
Modules = [PowerSystems]
Pages = ["utils/logging.jl"]
Public = true
Private = false
```
