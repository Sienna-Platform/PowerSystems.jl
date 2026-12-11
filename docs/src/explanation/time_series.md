# [Time Series Data](@id ts_data)

## Categories of Time Series

The bulk of the data in many power system models is time series data. Given the potential
complexity, `PowerSystems.jl` has a set of definitions to organize this data and
enable consistent modeling.

`PowerSystems.jl` supports two categories of time series data depending on the
process to obtain the data and its interpretation:

  - [Static Time Series Data](@ref)
  - [Forecasts](@ref)

These categories are are all subtypes of `TimeSeriesData` and fall within this time series
type hierarchy:

```@repl
using PowerSystems #hide
import TypeTree: tt #hide
docs_dir = joinpath(pkgdir(PowerSystems), "docs", "src", "tutorials", "utils"); #hide
include(joinpath(docs_dir, "docs_utils.jl")); #hide
print(join(tt(TimeSeriesData), "")) #hide
```

### Static Time Series Data

A static time series data is a single column of data where each time period has a single
value assigned to a component field, such as its maximum active power. This data commonly
is obtained from historical information or the realization of a time-varying quantity.

Static time series usually comes in the following format, with a set [resolution](@ref R)
between the time-stamps:

| DateTime            | Value |
|:------------------- |:-----:|
| 2020-09-01T00:00:00 | 100.0 |
| 2020-09-01T01:00:00 | 101.0 |
| 2020-09-01T02:00:00 | 99.0  |

This example is a 1-hour resolution static time-series.

In PowerSystems, a static time series is represented using [`SingleTimeSeries`](@ref).

### Forecasts

A forecast time series includes predicted values of a time-varying quantity that commonly
includes a look-ahead window and can have multiple data values representing each time
period. This data is used in simulation with receding horizons or data generated from
forecasting algorithms.

Key forecast format parameters are the forecast [resolution](@ref R), the
[interval](@ref I) of time between forecast [initial times](@ref I), and the number of
[forecast windows](@ref F) (or forecasted values) in the forecast [horizon](@ref H).

Forecast data usually comes in the following format, where a column represents the time
stamp associated with the [initial time](@ref I) of the forecast, and the remaining columns
represent the forecasted values at each step in the forecast [horizon](@ref H).

| DateTime            | 0     | 1     | 2     | 3    | 4     | 5     | 6     | 7     |
|:------------------- |:-----:|:-----:|:-----:|:----:|:-----:|:-----:|:-----:|:----- |
| 2020-09-01T00:00:00 | 100.0 | 101.0 | 101.3 | 90.0 | 98.0  | 87.0  | 88.0  | 67.0  |
| 2020-09-01T01:00:00 | 101.0 | 101.3 | 99.0  | 98.0 | 88.9  | 88.3  | 67.1  | 89.4  |
| 2020-09-01T02:00:00 | 99.0  | 67.0  | 89.0  | 99.9 | 100.0 | 101.0 | 112.0 | 101.3 |

This example forecast has a [interval](@ref I) of 1 hour and a [horizon](@ref H) of 8.

PowerSystems defines the following Julia structs to represent forecasts:

  - [`Deterministic`](@ref): Point forecast without any uncertainty representation.
  - [`Probabilistic`](@ref): Stores a discretized cumulative distribution functions
    (CDFs) or probability distribution functions (PDFs) at each time step in the
    look-ahead window.
  - [`Scenarios`](@ref): Stores a set of probable trajectories for forecasted quantity
    with equal probability.

## Multiple Forecast Intervals

PowerSystems supports attaching multiple forecast groups to the same component, where each
group shares the same name and resolution but differs by [interval](@ref I). This is useful
when a component needs forecasts updated at different frequencies — for example, an
hourly-updated forecast and a daily-updated forecast for the same quantity.

Use [`transform_single_time_series!`](@ref) with `delete_existing = false` to create
multiple [`DeterministicSingleTimeSeries`](@ref) transforms from the same
[`SingleTimeSeries`](@ref), each with a different interval:

```julia
# Create a 30-minute interval forecast
transform_single_time_series!(sys, Hour(1), Minute(30); delete_existing = false)
# Create a 1-hour interval forecast from the same underlying data
transform_single_time_series!(sys, Hour(1), Hour(1); delete_existing = false)
```

When multiple forecasts share the same name and resolution, you must specify the `interval`
keyword argument to disambiguate retrieval and removal:

```julia
# Retrieve a specific interval's forecast
ts = get_time_series(DeterministicSingleTimeSeries, component, "max_active_power";
    interval = Minute(30))

# Query forecast parameters for a specific interval
get_forecast_horizon(sys; interval = Minute(30))
get_forecast_initial_times(sys; interval = Hour(1))

# Remove only one interval's forecasts
remove_time_series!(sys, DeterministicSingleTimeSeries, component, "max_active_power";
    interval = Minute(30))
```

Omitting `interval` when multiple intervals exist for the same name will raise an
`ArgumentError`.

## Reading by Timestamp

[`get_time_series_array`](@ref) and its variants are *series-oriented*: they return one
component's whole array. Simulations need the transpose — every component's value at one
timestamp, then the next — and cannot afford to hold every array in memory to get it.

PowerSystems provides two *cross-sectional* readers for this. Build one once against a
filter, then drive it forward through time:

  - [`build_static_time_series_reader`](@ref) covers [`SingleTimeSeries`](@ref). Series
    sharing an element type are packed into one columnar group and served by a single
    storage read per timestamp.
  - [`build_forecast_reader`](@ref) covers forecasts, returning each component's window.
    Components whose forecasts are backed by the same array collapse into a single *slot*
    and are read once per timestamp regardless of how many reference it — which is the
    common case after [`transform_single_time_series!`](@ref).

Each read touches only the values for the requested timestamp, so cost scales with the
fleet's cross-section rather than with the length of its history.

See [Read Time Series Data by Timestamp](@ref read_ts_by_timestamp).

## Data Storage

By default PowerSystems stores time series data on disk, as an HDF5 file with a sidecar
SQLite catalog. This prevents
large datasets from overwhelming system memory. Refer to this
[page](https://sienna-platform.github.io/InfrastructureSystems.jl/stable/dev_guide/time_series/#Data-Format)
for details on how the time series data is stored.

Time series data stores actual component values (for instance MW). A series is not scaled
on retrieval: the values you read back are the values that were stored.

A series declares what its values mean through `units`, `quantity_kind`, and `unit_system`,
alongside `data` and the `name` identifying the `Component` field it describes. For example:
to describe the maximum active power capability of a renewable generator, create a
`SingleTimeSeries` named `"max_active_power"` whose `TimeArray` already holds that
generator's power values. A normalized profile must therefore be multiplied by the
component's field value before it is stored, rather than at retrieval.

### Converting units on read

The unit-taking methods of [`get_time_series_values`](@ref) and
[`get_time_series_array`](@ref) convert a labeled series to the units the caller asks for.
Every such conversion is a single linear factor per series, the one
[`get_time_series_conversion_factor`](@ref) returns: the converted values are the stored
values times that factor.

Code that reads many series at once relies on this. The timestamp readers return stored
values, and an optimization model computes each series' factor once when it builds and
folds it into a parameter multiplier, rather than scaling every value at every step. A
conversion that is not a factor, such as a unit with an offset (°C), would break that
fold, so adding one to the time series quantity vocabulary needs a design review first.

Examples of how to create and add time series to system can be found in the
[Add Time Series Example](https://sienna-platform.github.io/PowerSystems.jl/stable/tutorials/add_forecasts/)
