# Specifying the type of...

Some fields in PowerSystems.jl are specified with an option from a pre-defined list
(Specified with [`IS.scoped_enums`](https://sienna-platform.github.io/InfrastructureSystems.jl/stable/InfrastructureSystems/#InfrastructureSystems.@scoped_enum-Tuple%7BAny,%20Vararg%7BAny,%20N%7D%20where%20N%7D)).

Example syntax:

```
set_fuel!(gen, ThermalFuels.COAL)
```

These predefined lists are below:

## [AC Buses](@id acbustypes_list)

`ACBusTypes` categorize buses for modeling activities and denote which quantities are specified
for load flow calculations. `ACBusTypes` has the options:

| Name       | Description                                                |
|:---------- |:---------------------------------------------------------- |
| `ISOLATED` | Disconnected from network                                  |
| `PQ`       | Active and reactive power defined (load bus)               |
| `PV`       | Active power and voltage magnitude defined (generator bus) |
| `REF`      | Reference bus (θ = 0)                                      |
| `SLACK`    | Slack bus                                                  |

## [Prime Movers](@id pm_list)

Each generator contains a field for `prime_mover::PrimeMovers`, based on the options in
[EIA form 923](https://www.eia.gov/survey/form/eia_923/instructions.pdf).
`PrimeMovers` has the options:

| Name  | Description                                                                                            |
|:----- |:------------------------------------------------------------------------------------------------------ |
| `BA`  | Energy Storage, Battery                                                                                |
| `BT`  | Turbines Used in a Binary Cycle (including those used for geothermal applications)                     |
| `CA`  | Combined-Cycle – Steam Part                                                                            |
| `CC`  | Combined-Cycle - Aggregated Plant *augmentation of EIA                                                 |
| `CE`  | Energy Storage, Compressed Air                                                                         |
| `CP`  | Energy Storage, Concentrated Solar Power                                                               |
| `CS`  | Combined-Cycle Single-Shaft Combustion turbine and steam turbine share a single generator              |
| `CT`  | Combined-Cycle Combustion Turbine Part                                                                 |
| `ES`  | Energy Storage, Other                                                                                  |
| `FC`  | Fuel Cell                                                                                              |
| `FW`  | Energy Storage, Flywheel                                                                               |
| `GT`  | Combustion (Gas) Turbine (including jet engine design)                                                 |
| `HA`  | Hydrokinetic, Axial Flow Turbine                                                                       |
| `HB`  | Hydrokinetic, Wave Buoy                                                                                |
| `HK`  | Hydrokinetic, Other                                                                                    |
| `HY`  | Hydraulic Turbine (including turbines associated with delivery of water by pipeline)                   |
| `IC`  | Internal Combustion (diesel, piston, reciprocating) Engine                                             |
| `PS`  | Energy Storage, Reversible Hydraulic Turbine (Pumped Storage)                                          |
| `OT`  | Other                                                                                                  |
| `ST`  | Steam Turbine (including nuclear, geothermal and solar steam; does not include combined-cycle turbine) |
| `PVe` | Photovoltaic \(*Note*: renaming from EIA PV to PVe to avoid conflict with `ACBusType.PV`\)             |
| `WT`  | Wind Turbine, Onshore                                                                                  |
| `WS`  | Wind Turbine, Offshore                                                                                 |

## [Fuels for Thermal Generators](@id tf_list)

Each [`ThermalGen`](@ref) generator has a field for `fuel::ThermalFuels` where `ThermalFuels`
are intended to reflect the options in the
[Aggregated Fuel Codes](https://www.eia.gov/survey/form/eia_923/instructions.pdf) from the
EIA Annual Energy Review. `ThermalFuels` has the options:

| Name                                                                                                                               | EIA Fuel Code | Description                                                                                                                         |
|:---------------------------------------------------------------------------------------------------------------------------------- |:------------- |:----------------------------------------------------------------------------------------------------------------------------------- |
| `ANTHRACITE_COAL`                                                                                                                  | ANT           | Anthracite Coal                                                                                                                     |
| `BITUMINOUS_COAL`                                                                                                                  | BIT           | Bituminous Coal                                                                                                                     |
| `LIGNITE_COAL`                                                                                                                     | LIG           | Lignite Coal                                                                                                                        |
| `SUBBITUMINOUS_COAL`                                                                                                               | SUB           | Subbituminous Coal                                                                                                                  |
| `WASTE_COAL`                                                                                                                       | WC            | Waste/Other Coal (including anthracite culm, bituminous gob, fine coal, lignite waste, waste coal)                                  |
| `REFINED_COAL`                                                                                                                     | RC            | Refined Coal (A coal product that improves heat content and reduces emissions. Excludes coal processed by coal preparation plants.) |
| `SYNTHESIS_GAS_COAL`                                                                                                               | SGC           | Coal-Derived Synthesis Gas                                                                                                          |
| `DISTILLATE_FUEL_OIL`                                                                                                              | DFO           | Distillate Fuel Oil (including diesel, No. 1, No. 2, and No. 4 fuel oils)                                                           |
| `JET_FUEL`                                                                                                                         | JF            | Jet Fuel                                                                                                                            |
| `KEROSENE`                                                                                                                         | KER           | Kerosene                                                                                                                            |
| `PETROLEUM_COKE`                                                                                                                   | PC            | Petroleum Coke                                                                                                                      |
| `RESIDUAL_FUEL_OIL`                                                                                                                | RFO           | Residual Fuel Oil (including No. 5 and No. 6 fuel oils, and bunker C fuel oil)                                                      |
| `PROPANE`                                                                                                                          | PG            | Propane, gaseous                                                                                                                    |
| `SYNTHESIS_GAS_PETROLEUM_COKE`                                                                                                     | SGP           | Petroleum Coke Derived Synthesis Gas                                                                                                |
| `WASTE_OIL`                                                                                                                        | WO            | Waste/Other Oil (including crude oil, liquid butane, liquid propane, naphtha, oil waste, re-refined motor oil, sludge oil, tar oil) |
| `BLAST_FURNACE_GAS`                                                                                                                | BFG           | Blast Furnace Gas                                                                                                                   |
| `NATURAL_GAS`                                                                                                                      | NG            | Natural Gas                                                                                                                         |
| `OTHER_GAS`                                                                                                                        | OG            | Other Gas                                                                                                                           |
| `AG_BYPRODUCT`                                                                                                                     | AB            | Agricultural By-products                                                                                                            |
| `MUNICIPAL_WASTE`                                                                                                                  | MSW           | Municipal Solid Waste                                                                                                               |
| `OTHER_BIOMASS_SOLIDS`                                                                                                             | OBS           | Other Biomass Solids                                                                                                                |
| `WOOD_WASTE_SOLIDS`                                                                                                                | WDS           | Wood/Wood Waste Solids (including paper, pellets, railroad ties, utility poles, wood chips, bark, and wood waste solids)            |
| `OTHER_BIOMASS_LIQUIDS`                                                                                                            | OBL           | Other Biomass Liquids                                                                                                               |
| `SLUDGE_WASTE`                                                                                                                     | SLW           | Sludge Waste                                                                                                                        |
| `BLACK_LIQUOR`                                                                                                                     | BLQ           | Black Liquor                                                                                                                        |
| `WOOD_WASTE_LIQUIDS`                                                                                                               | WDL           | Wood Waste Liquids excluding Black Liquor (includes red liquor, sludge wood, spent sulfite liquor, and other wood-based liquids)    |
| `LANDFILL_GAS`                                                                                                                     | LFG           | Landfill Gas                                                                                                                        |
| `OTHER_BIOMASS_GAS`                                                                                                                | OBG           | Other Biomass Gas (includes digester gas, methane, and other biomass gasses)                                                        |
| `NUCLEAR`                                                                                                                          | NUC           | Nuclear Uranium, Plutonium, Thorium                                                                                                 |
| `WASTE_HEAT`                                                                                                                       | WH            | Waste heat not directly attributed to a fuel source                                                                                 |
| `TIRE_DERIVED_FUEL`                                                                                                                | TDF           | Tire-derived Fuels                                                                                                                  |
| `COAL`*                                                                                                                            | N/A           | General Coal Fuels                                                                                                                  |
| `Geothermal`*                                                                                                                      | GEO           | Geothermal Fuels                                                                                                                    |
| `OTHER`                                                                                                                            | OTH           | Other type of fuel                                                                                                                  |
| *Asterisk denotes fuel codes not directly from the current EIA 923 form but kept for compatibility with older versions of the form |               |                                                                                                                                     |

## [Energy Inputs](@id energyinput_list)

An [`EnergyInputCurve`](@ref) states what the device takes in through its
`energy_input_type` field, an `EnergyInputType`:

| Name   | Description                                                                              |
|:------ |:---------------------------------------------------------------------------------------- |
| `FUEL` | Fuel the device burns (the default)                                                      |
| `HEAT` | Heat the device receives, such as a steam turbine fed by a heat recovery steam generator |

## [Operational States](@id opstate_list)

Each committable [`ThermalGen`](@ref) generator, as well as [`HydroDispatch`](@ref),
[`HydroTurbine`](@ref), and [`HydroPumpTurbine`](@ref), has a field
for `status::OperationalStates`, the operating state of the unit.
`OperationalStates` values are mutually exclusive:

| Name       | Description                                                                                                                             |
|:---------- |:--------------------------------------------------------------------------------------------------------------------------------------- |
| `OFFLINE`  | Shut down and not synchronized; in service, so it can be committed if its commitment mode allows it, and it can supply offline reserves |
| `ONLINE`   | Synchronized and able to produce                                                                                                        |
| `STARTUP`  | In its start-up sequence                                                                                                                |
| `SHUTDOWN` | In its shut-down sequence                                                                                                               |
| `OUT`      | Out of service: no power and no reserves, whatever its commitment mode                                                                  |

The `status` field is the state before the first time step, so `OUT` there means that the unit
starts off; it does not keep the unit out. A `status` time series with `OUT` steps does that.
`available = false` leaves the component out of the model.

[`HydroPumpTurbine`](@ref) keeps its pumping/generating mode in a separate
`operating_mode::HydroPumpTurbineStatus` field, listed [here](@ref pumpturbine_list); `status`
there is the same lifecycle as everywhere else.

## [Pumped-Storage Operating Modes](@id pumpturbine_list)

Each [`HydroPumpTurbine`](@ref) has a field for `operating_mode::HydroPumpTurbineStatus`, the
mode the unit runs in. The sign of the value is the direction of net active power.
`HydroPumpTurbineStatus` has the options:

| Name   | Value | Description                                     |
|:------ |:----- |:----------------------------------------------- |
| `OFF`  | 0     | Idle, neither generating nor pumping            |
| `GEN`  | 1     | Generating (turbine operation)                  |
| `PUMP` | -1    | Pumping, consuming active power to store energy |

## [Commitment Modes](@id commit_list)

Each committable [`ThermalGen`](@ref) generator, as well as [`HydroTurbine`](@ref) and
[`HydroPumpTurbine`](@ref), has a field for `commitment_mode::CommitmentModes`, what the
scheduling process may do with the unit, orthogonal to `OperationalStates`. A unit that is
`OUT` is off in every mode. `CommitmentModes` has the options:

| Name              | Description                                                                                            |
|:----------------- |:------------------------------------------------------------------------------------------------------ |
| `UNCOMMITTED`     | Not committed yet; the scheduling process may commit it                                                |
| `COMMITTED`       | On, committed by the scheduling process (a planning model's commitment decision or a cleared schedule) |
| `SELF_SCHEDULED`  | On, scheduled by its owner rather than by the scheduling process                                       |
| `RELIABILITY`     | On, committed by the system operator for reliability rather than by the scheduling process             |
| `MUST_RUN`        | On, required to run by contract or operating constraint                                                |
| `NOT_COMMITTABLE` | Off, and the scheduling process may not commit it; it can still supply offline reserves                |

## [Energy Storage](@id storagetech_list)

`StorageTech` defines the storage technology used in an energy [`Storage`](@ref) system, based
on the options in [EIA form 923](https://www.eia.gov/survey/form/eia_923/instructions.pdf).
`StorageTech` has the options:

| Name          | Description                   |
|:------------- |:----------------------------- |
| `PTES`        | Pumped thermal energy storage |
| `LIB`         | LiON Battery                  |
| `LAB`         | Lead Acid Battery             |
| `FLWB`        | Redox Flow Battery            |
| `SIB`         | Sodium Ion Battery            |
| `ZIB`         | Zinc Ion Battery              |
| `HGS`         | Hydrogen Gas Storage          |
| `LAES`        | Liquid Air Storage            |
| `OTHER_CHEM`  | Other Chemical Storage        |
| `OTHER_MECH`  | Other Mechanical Storage      |
| `OTHER_THERM` | Other Thermal Storage         |

## [Hydro Reservoir Units](@id hydroreservoir_list)

`ReservoirDataType` specifies which units of measurement for a
[`HydroReservoir`](@ref)'s `level`-related parameters (e.g., `level_targets`,
`storage_level_limits`). It defines the units used to perform energy balance
calculations for a [`HydroReservoir`](@ref) and affects how the totals and targets are calculated.
The user is responsible for correctly managing data conversions when switching between
the different alternatives of `ReservoirDataType`, which has the options:

| Name            | Units | Description                                                                                                                                                              |
|:--------------- |:----- |:------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `USABLE_VOLUME` | m^3   | The volume of water that can be stored for levels between the penstock intake and the top reservoir level                                                                |
| `TOTAL_VOLUME`  | m^3   | The total volume of the reservoir considering a total depletion of the water levels. This unit system usually requires the specification of a valid minimum volume level |
| `HEAD`          | m     | The difference in elevations between the top water levels. It requires a valid conversion constant to go from head to potential energy stored.                           |
| `ENERGY`        | MWh   | Uses energy units in MWh to approximate the water storage as a generic energy reservoir.                                                                                 |

## [Facts Control Devices](@id factsmodes_list)

`FACTSOperationModes` define the operation modes of a [`FACTSControlDevice`](@ref).
`FACTSOperationModes` has the options:

| Name  | Description                                                                                     |
|:----- |:----------------------------------------------------------------------------------------------- |
| `OOS` | Out-Of-Service (i.e., Series and Shunt links open)                                              |
| `NML` | Normal mode of operation, where Series and Shunt links are operating                            |
| `BYP` | Series link is bypassed (i.e., like a zero impedance line) and Shunt link operates as a STATCOM |

## [Load Conformity](@id loadconform_list)

`LoadConformity` defines whether a load is
[conforming or non-nonforming](@ref conf_loads). `LoadConformity` has the options:

| Name             | Description                                                       |
|:---------------- |:----------------------------------------------------------------- |
| `NON_CONFORMING` | Non-conforming load                                               |
| `CONFORMING`     | Conforming load                                                   |
| `UNDEFINED`      | Undefined or unknown whether load is conforming or non-conforming |

## [Tranformer Control Objectives](@id xtf_crtl)

`TransformerControlObjective` is used to select the control objective for a transformer's
tap changer, which can be used to determine the tap position during power flow calculations.

| Name                                    | Description                                                               |
|:--------------------------------------- |:------------------------------------------------------------------------- |
| `UNDEFINED`                             | Undefined                                                                 |
| `VOLTAGE_DISABLED`                      | Has voltage control capabilities, which are disabled                      |
| `REACTIVE_POWER_FLOW_DISABLED`          | Has reactive power flow control capabilities, which are disabled          |
| `ACTIVE_POWER_FLOW_DISABLED`            | Has active power flow control capabilities, which are disabled            |
| `CONTROL_OF_DC_LINE_DISABLED`           | Has capabilities to control a DC line quantity, which are disabled        |
| `ASYMMETRIC_ACTIVE_POWER_FLOW_DISABLED` | Has asymmetric active power flow control capabilities, which are disabled |
| `FIXED`                                 | Fixed tap and fixed phase shift                                           |
| `VOLTAGE`                               | Voltage control                                                           |
| `REACTIVE_POWER_FLOW`                   | Reactive power flow control                                               |
| `ACTIVE_POWER_FLOW`                     | Active power flow control                                                 |
| `CONTROL_OF_DC_LINE`                    | Control of a DC line quantity                                             |
| `ASYMMETRIC_ACTIVE_POWER_FLOW`          | Asymmetric active power flow control                                      |

## [Transformer Regulation Orientations](@id xtf_regulation_orientation)

`TransformerRegulationOrientation` states on which side of the `arc` of a
[`TransformerCircuit`](@ref) the tap adjustment treats the regulated bus. It applies only
when `regulated_bus` is not an end of the `arc`.

| Name        | Description                                                            |
|:----------- |:---------------------------------------------------------------------- |
| `UNDEFINED` | The regulated bus is an end of the `arc`, or there is no regulated bus |
| `FROM`      | Adjust the tap as if the regulated bus is on the `from` side           |
| `TO`        | Adjust the tap as if the regulated bus is on the `to` side             |

## [LCC Control Modes](@id lcc_control_mode)

`LCCControlMode` selects which schedule a `TwoTerminalLCCLine` holds (PSS/E `MDC`). The
mode names the populated setpoint; the other setpoint is `nothing`.

| Name      | Description                                                           |
|:--------- |:--------------------------------------------------------------------- |
| `BLOCKED` | The line is blocked and holds no schedule                             |
| `POWER`   | The line holds a power schedule in `power_transfer_setpoint` (MW)     |
| `CURRENT` | The line holds a current schedule in `current_transfer_setpoint` (kA) |

## [Market Bid Curve Styles](@id curvestyles_list)

`CurveStyles` is the curve-clearing style of a [`MarketBidCost`](@ref) or
[`MarketBidTimeSeriesCost`](@ref), the quantity structure of the bid. `FIXED` is mutually
exclusive with linear interpolation (`incremental_slope`/`decremental_slope`) and requires a
single-segment offer curve. `MarketBidCost` checks the segment count at construction.
`MarketBidTimeSeriesCost` holds time series keys, so it does not check it at construction;
the rule is enforced when the curves are resolved with a `start_time`. `CurveStyles` has the
options:

| Name       | Description                                             |
|:---------- |:------------------------------------------------------- |
| `VARIABLE` | Continuous quantity with one or more segments (default) |
| `FIXED`    | All-or-nothing block with a single segment              |

## [Market Bid Multi-Step Blocks](@id curvemultistep_list)

`CurveMultiStep` is the multi-step block indicator of a [`MarketBidCost`](@ref) or
[`MarketBidTimeSeriesCost`](@ref), the time structure of the bid counted in model steps so
it applies at any resolution. It is independent of `CurveStyles`: the two switches compose.
`CurveMultiStep` has the options:

| Name          | Description                                                      |
|:------------- |:---------------------------------------------------------------- |
| `SINGLE_STEP` | Each step of the bid clears independently (default)              |
| `MULTI_STEP`  | The bid must be awarded as one block across every step it covers |

## [Dynamic States](@id states_list)

`StateTypes` are used to denote the type of dynamic equation a specific [state](@ref S) is subject
to in [`PowerSimulationsDynamics.jl`](https://sienna-platform.github.io/PowerSimulationsDynamics.jl/stable/).
`StateTypes` has the options:

| Name           | Description                                                                      |
|:-------------- |:-------------------------------------------------------------------------------- |
| `Differential` | State evolves over time via a differential equation ``\dot{x} = f(x)``           |
| `Algebraic`    | State evolves over time by satisfying an algebraic equation ``0 = g(x)``         |
| `Hybrid`       | Depending on specific parameters, the state can be `Differential` or `Algebraic` |

## [Angle Units](@id angleunits_list)

`AngleUnits` can be specified in:

| Name      |
|:--------- |
| `DEGREES` |
| `RADIANS` |

## [Motor Load Technologies](@id motor_list)

| Name           |
|:-------------- |
| `INDUCTION`    |
| `SYNCHRONOUS`  |
| `UNDETERMINED` |
