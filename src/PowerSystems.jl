"""
Module for constructing self-contained power system objects.
"""
module PowerSystems

#################################################################################
# Exports

export System
export Topology
export Bus
export ACBus
export DCBus
export Arc
export AggregationTopology
export Area
export LoadZone
export AreaInterchange
export get_aggregation_topology_accessor
export SupplementalAttribute
export GeographicInfo
export DataSource
export DataFormatError
export get_geo_json
export get_organization
export get_retrieved_at
export get_published_at
export get_dataset
export get_url
export get_version
export get_confidence
export get_recorded_by
export get_fields
export get_extra
export PowerPlant
export ThermalPowerPlant
export CombinedCycleBlock
export DuctFiring
export CombinedCycleFractional
export CombinedCycleConfiguration
export Substation
export get_grounding_resistance
export HydroPowerPlant
export RenewablePowerPlant
export get_shaft_map
export get_reverse_shaft_map
export get_components_in_shaft
export get_configuration
export get_heat_recovery_to_steam_factor
export get_penstock_map
export get_reverse_penstock_map
export get_components_in_penstock
export get_unit_group_map
export get_reverse_unit_group_map
export get_components_in_unit_group
export set_unit_group!
export get_hrsg_ct_map
export get_hrsg_ca_map
export get_hrsg_heat_loss
export get_duct_firing
export has_duct_firing
export set_duct_firing!
export get_energy_input_curve
export get_ct_hrsg_map
export get_ca_hrsg_map
export get_pcc_map
export get_reverse_pcc_map
export get_interconnection_rating
export get_input_active_power_limits
export get_output_active_power_limits
export get_interconnection_efficiency
export get_components_in_pcc
export get_operation_exclusion_map
export get_inverse_operation_exclusion_map
export get_components_in_exclusion_group
export get_variable
export set_variable!
export get_variable_operation_cost
export set_variable_operation_cost!
export Component
export Device
export get_max_active_power
export get_max_reactive_power
export get_high_voltage
export get_low_voltage
export Branch
export StaticInjection
export DiscreteControlledACBranch
export SeriesCompensator
export ACBranch
export ACTransmission
export TwoWindingTransformer
export ThreeWindingTransformer
export TwoTerminalHVDC
export Line
export GenericArcImpedance
export DCBranch
export TwoTerminalGenericHVDCLine
export TwoTerminalVSCLine
export TwoTerminalLCCLine
export TModelHVDCLine
export FACTSControlDevice
export SynchronousCondenser

# from IS function_data.jl
export FunctionData
export LinearFunctionData
export QuadraticFunctionData
export PiecewiseLinearData
export PiecewiseStepData
export get_proportional_term
export get_quadratic_term
export get_constant_term
export get_slopes
export get_average_rates
export get_x_lengths
export is_convex
export is_concave
export get_points
export get_x_coords
export get_y_coords

# from IS value_curve.jl, cost_aliases.jl, and production_variable_cost_curve.jl
export ValueCurve
export InputOutputCurve, IncrementalCurve, AverageRateCurve
export LinearCurve, QuadraticCurve
export PiecewisePointCurve, PiecewiseIncrementalCurve, PiecewiseAverageCurve
export ProductionVariableCostCurve, CostCurve, EnergyInputCurve, EnergyInputType
export LossCurve, AnyLossCurve, CurrentLossCurve, HeatLossCurve
export get_function_data, get_initial_input, get_input_at_zero
export get_value_curve, get_power_units

export OperationalCost,
    OfferCurveCost, MarketBidCost, MarketBidTimeSeriesCost, LoadCost, StorageCost,
    ImportExportCost, ImportExportTimeSeriesCost
export HydroGenerationCost, RenewableGenerationCost, ThermalGenerationCost
export HydroReservoirCost
export get_energy_input_cost,
    get_energy_input_cost_time_series, set_energy_input_cost!, get_vom_cost
export get_energy_input_units, get_energy_input_cost_units, get_energy_input_type
export get_x_units, get_y_units
export is_market_bid_curve, make_market_bid_curve, make_market_bid_ts_curve
export make_import_curve, make_export_curve, make_import_export_ts_curve
export TimeSeriesLinearCurve, TimeSeriesQuadraticCurve, TimeSeriesPiecewisePointCurve
export TimeSeriesPiecewiseIncrementalCurve, TimeSeriesPiecewiseAverageCurve
export get_minimum_energy_offer, set_minimum_energy_offer!, get_start_up, set_start_up!
export set_shut_down!
export get_curtailment_cost
export set_curtailment_cost!
export get_fixed
export set_fixed!
export get_charge_variable_cost, set_charge_variable_cost!
export get_discharge_variable_cost, set_discharge_variable_cost!
export get_energy_shortage_cost, set_energy_shortage_cost!
export get_energy_surplus_cost, set_energy_surplus_cost!
export get_level_shortage_cost, set_level_shortage_cost!
export get_level_surplus_cost, set_level_surplus_cost!
export get_spillage_cost, set_spillage_cost!

export Generator
export HydroGen
export HydroDispatch
export HydroTurbine
export HydroReservoir
export HydroPumpTurbine
export InterconnectingConverter

export RenewableGen
export RenewableNonDispatch
export RenewableDispatch

export ThermalGen
export ThermalStandard
export ThermalMultiStart
export LogicalGenerationUnit

export ElectricLoad
export StaticLoad
export PowerLoad
export StandardLoad
export FixedAdmittance
export SwitchedAdmittance
export ControllableLoad
export InterruptiblePowerLoad
export InterruptibleStandardLoad
export ShiftablePowerLoad
export ExponentialLoad
export MotorLoad
export LoadConformity

export Storage
export EnergyReservoirStorage

export DynamicComponent
export DynamicInjection
export DynamicGenerator

export DynamicInverter
export HybridPowerPlant

export GenericDER
export AggregateDistributedGenerationA
export SingleCageInductionMachine
export SimplifiedSingleCageInductionMachine
export ActiveConstantPowerLoad
export DynamicExponentialLoad

#ExcitationSystemDynamics Exports
export ExcitationSystemDynamics
export AVRFixed
export AVRSimple
export AVRTypeI
export AVRTypeII
export IEEET1
export ESDC1A
export ESDC2A
export ESAC1A
export ESAC6A
export ESAC8B
export EXAC1
export EXAC1A
export EXAC2
export EXPIC1
export ESST1A
export ESST4B
export ESST3A
export ESAC7C
export ESST4C
export REXS
export ST6B
export SCRX
export SEXS
export ST8C

#SynchronousMachineDynamics Exports
export SynchronousMachineDynamics
export BaseMachine
export RoundRotorMachine
export SalientPoleMachine
export RoundRotorQuadratic
export SalientPoleQuadratic
export RoundRotorExponential
export SalientPoleExponential
export OneDOneQMachine
export SauerPaiMachine
export MarconatoMachine
export SimpleMarconatoMachine
export AndersonFouadMachine
export SimpleAFMachine
export FullMachine
export SimpleFullMachine
export GENTPJ
export GENQEC

#PowerSystemStabilizerDynamics Exports
export PowerSystemStabilizerDynamics
export PSSFixed
export PSSSimple
export IEEEST
export STAB1
export PSS2A
export PSS2B
export PSS2C
export CSVGN1

#Shaft Exports
export Shaft
export SingleMass
export FiveMassShaft

#TG Exports
export TurbineGovernorDynamics
export TGFixed
export TGTypeI
export TGTypeII
export GasTG
export GeneralGovModel
export HydroTurbineGov
export IEEETurbineGov1
export SteamTurbineGov1
export DEGOV
export DEGOV1
export PIDGOV
export WPIDHY
export TGSimple
export GGOV3
export HYG3
export HYGOV4
export HYGOVR

# Converter Exports
export Converter
export AverageConverter
export RenewableEnergyConverterTypeC
export GridFormingConverter
export RenewableEnergyConverterTypeA
export RenewableEnergyVoltageConverterTypeA

# DC Source Exports
export DCSource
export FixedDCSource
export ZeroOrderBESS

# Filter Exports
export Filter
export LCLFilter
export LCFilter
export RLFilter

# ReferenceFrameRotation Exports
export ReferenceFrameRotation
export KauraPLL
export ReducedOrderPLL
export LimitedPLL
export FixedFrequency

# Outer Control Exports
export ActivePowerControl
export ReactivePowerControl
export VirtualInertia
export ReactivePowerDroop
export ActivePowerDroop
export ActivePowerPI
export ReactivePowerPI
export ActiveVirtualOscillator
export ReactiveVirtualOscillator
export ActiveRenewableControllerAB
export ReactiveRenewableControllerAB
export ActiveRenewableControllerAD
export ReactiveRenewableControllerAD
export ActiveOuterBESSController
export ReactiveOuterBESSController
export ActiveGridFormingControllerA
export ActiveGridFormingControllerB
export ReactiveGridFormingControllerA
export ReactiveGridFormingControllerB

# InnerControl Export
export InnerControl
export VoltageModeControl
export CurrentModeControl
export RECurrentControlB
export RECurrentControlD
export GridFormingVoltageControllerA
export GridFormingVoltageControllerB

# CurrentLimitation Export
export CurrentLimitation
export MagnitudeOutputCurrentLimiter
export InstantaneousOutputCurrentLimiter
export PriorityOutputCurrentLimiter
export SaturationOutputCurrentLimiter
export HybridOutputCurrentLimiter

export Source
export PeriodicVariableSource

export Contingency

# Outages
export Outage
export UnplannedOutage
export GeometricDistributionForcedOutage
export PlannedOutage
export FixedForcedOutage

export get_mean_time_to_recovery
export get_outage_transition_probability
export get_outage_schedule
export get_monitored_components
export get_identifier
export set_monitored_components!
export clear_monitored_components!
export add_monitored_component!
export add_monitored_components!
export remove_monitored_component!
export remove_monitored_components!

# Impedance Correction Data
export ImpedanceCorrectionData
export WindingCategory
export ImpedanceCorrectionTransformerControlMode

export get_table_number
export get_tap_ratio_correction_curve
export get_phase_angle_correction_curve
export get_transformer_winding
export get_transformer_control_mode

# Emissions Data
export EmissionsData
export PollutantType
export EmissionBasis
export MassUnit
export EnergyUnit
export get_pollutant
export get_emission_rate
export get_basis
export get_start_up_adder
export get_mass_unit
export get_energy_unit
export get_gwp
export set_emission_rate!
export set_start_up_adder!
export set_gwp!
export set_pollutant!
export set_mass_unit!
export set_basis!
export set_energy_unit!
export set_basis_and_energy_unit!

export Service
export MarketComponent
export MarketTransaction
export TradingHub
export VirtualParticipant
export PointToPointBid
export AbstractReserve
export Reserve
export ReserveDirection
export ReserveUp
export ReserveDown
export ReserveSymmetric
export AGC
export OnlineReserve
export OfflineReserve
export GroupReserve
export has_demand_curve
export get_time_frame
export set_time_frame!
export get_requirement
export get_requirement_unitful
export set_requirement!
export get_sustained_time
export set_sustained_time!
export get_max_output_fraction
export set_max_output_fraction!
export get_max_participation_factor
export set_max_participation_factor!
export get_deployed_fraction
export set_deployed_fraction!
export get_contributing_services
export set_contributing_services!
export TransmissionInterface

export AngleUnits
export ACBusTypes
export CurveStyles
export CurveMultiStep
export FACTSOperationModes
export VSCDCControlModes
export VSCACControlModes
export LCCControlMode
export FACTSShuntControlType
export SwitchedAdmittanceControlMode
export SynchronousCondenserControlMode
export DiscreteControlledBranchStatus
export DiscreteControlledBranchType
export PrimeMovers
export ThermalFuels
export OperationalStates
export CommitmentModes
export StorageTech
export HydroPumpTurbineStatus
export StateTypes
export ReservoirDataType
export MotorLoadTechnology
export HydroTurbineType
export ReservoirLocation

# from IS time_series_structs.jl, time_series_cache.jl
export TimeSeriesKey
export TimeSeriesMetadata
export TimeSeriesCounts
export ForecastCache
export StaticTimeSeriesCache
export ForecastReader
export ForecastReaderEntry
export StaticTimeSeriesReader
export StaticTimeSeriesReaderEntry
# from IS time_series_metadata_store.jl and defined for System in base.jl
export get_static_time_series_summary_table
export get_forecast_summary_table
# from IS time_series_parser.jl
export NormalizationFactor
export NormalizationTypes
# from IS forecasts.jl
export Forecast
export AbstractDeterministic
export TimeSeriesData # abstract_time_series.jl
export StaticTimeSeries # static_time_series.jl
export Deterministic # deterministic.jl
export Probabilistic # Probabilistic.jl
export SingleTimeSeries # Single_Time_Series.jl
export NonSequentialTimeSeries # non_sequential_time_series.jl
export DeterministicSingleTimeSeries # deterministic_single_time_series.jl
export Scenarios # scenarios.jl

export get_dynamic_components

export time_series_transaction
export add_time_series!
export remove_time_series!
export check_time_series_consistency
export clear_time_series!
export compact_time_series!
export copy_time_series!
export add_component!
export add_components!
export replace_dynamic_injector!
export remove_component!
export remove_components!
export clear_components!
export add_service!
export remove_service!
export clear_services!
export get_services
export has_service
export add_trading_hub!
export has_trading_hub
export remove_trading_hub!
export clear_trading_hubs!
export get_contributing_virtuals
export remove_turbine!
export clear_turbines!
export has_upstream_turbine
export has_downstream_turbine
export has_time_series
export get_buses
export is_component_in_aggregation_topology
export get_components_in_aggregation_topology
export get_aggregation_topology_mapping
export get_contributing_devices
export set_upstream_turbine!
export set_downstream_turbine!
export get_connected_head_reservoirs
export get_connected_tail_reservoirs
export get_contributing_device_mapping
export get_contributing_reserve_mapping
export get_turbine_head_reservoirs_mapping
export get_turbine_tail_reservoirs_mapping
export ServiceContributingDevices
export ServiceContributingDevicesKey
export ServiceContributingDevicesMapping
export TurbineConnectedDevices
export TurbineConnectedDevicesKey
export TurbineConnectedDevicesMapping
export get_component
export get_components
export get_num_components
export get_associated_components
export get_associated_buses
export show_components
export show_component
export show_device_parameter
export get_components_by_name
export get_available
export set_available!
export get_available_component
export get_available_components
export get_existing_device_types
export get_existing_component_types
export get_forecast_horizon
export get_forecast_initial_timestamp
export get_forecast_interval
export get_forecast_window_count
export add_supplemental_attribute!
export remove_supplemental_attribute!
export remove_supplemental_attributes!
export get_component_supplemental_attribute_pairs
export get_supplemental_attribute
export get_supplemental_attributes
export get_associated_supplemental_attributes
export has_supplemental_attributes
export iterate_supplemental_attributes
export begin_supplemental_attributes_update
export get_time_series
export get_time_series_type
export get_time_series_array
export get_time_series_resolutions
export supports_time_series
export supports_supplemental_attributes
export supports_active_power
export supports_reactive_power
export supports_voltage_control
export get_time_series_timestamps
export get_time_series_values
export get_time_series_conversion_factor
export get_time_series_quantity
export get_time_series_counts
export get_time_series_hash
export get_time_series_array_groups
export build_forecast_reader
export read_forecast_window!
export get_forecast_window
export get_forecast_reader_timeline
export get_forecast_reader_entries
export get_num_forecast_slots
export build_static_time_series_reader
export read_static_time_series_values!
export get_static_time_series_value
export get_static_time_series_reader_grid
export get_static_time_series_reader_entries
export get_num_static_time_series_groups
export get_scenario_count
export get_percentiles
export get_next_time_series_array!
export get_next_time
export reset!
export get_horizon
export get_forecast_initial_times
export list_time_series_metadata
export get_time_series_metadata
export get_time_series_key
export get_association_id
export show_time_series
export get_resolution
export get_data
export iterate_components
export get_time_series_multiple
export get_variable_cost
export get_incremental_variable_cost, get_decremental_variable_cost
export get_minimum_energy_offer
export get_start_up
export get_shut_down
export get_incremental_offer_curves, set_incremental_offer_curves!
export get_decremental_offer_curves, set_decremental_offer_curves!
export get_ancillary_service_offers, set_ancillary_service_offers!
export get_incremental_slope, set_incremental_slope!
export get_decremental_slope, set_decremental_slope!
export get_curve_style, set_curve_style!
export get_curve_multistep, set_curve_multistep!
export get_time_series_keys
export get_import_offer_curves, set_import_offer_curves!
export get_export_offer_curves, set_export_offer_curves!
export get_import_variable_cost, get_export_variable_cost
export get_energy_import_weekly_limit, set_energy_import_weekly_limit!
export get_energy_export_weekly_limit, set_energy_export_weekly_limit!
export get_services_bid
export set_variable_cost!
export set_incremental_variable_cost!, set_decremental_variable_cost!
export set_import_variable_cost!, set_export_variable_cost!
export set_service_bid!
export set_hub_bid!
export iterate_windows
export get_window
export transform_single_time_series!
export sanitize_component!
export validate_component
export validate_component_with_system
export get_compression_settings
export CompressionSettings
export CompressionTypes

#export make_time_series
export get_bus_numbers
export set_bus_number!
export get_name
export set_name!
export get_component_ids
export get_system_uuid
export get_description
export set_description!
export get_frequency
export get_frequency_droop
export serialize
export deserialize
export clear_ext!
export convert_component!
export set_area!
export set_load_zone!
export get_synchronous_machine_dynamics
export get_shaft
export get_excitation_system_dynamics
export get_turbine_governor_dynamics
export get_power_system_stabilizer_dynamics
export get_converter
export get_active_power_control
export get_reactive_power_control
export get_inner_control
export get_dc_source
export get_reference_frame_rotation
export get_current_limitation
export set_current_limitation!
export set_frequency_ref!
export get_R_comp, set_R_comp!, get_X_comp, set_X_comp!
export get_filter
export get_V_ref
export get_P_ref
export get_saturation_coeffs
export get_runchecks
export get_from_to_flow_limit
export get_to_from_flow_limit
export get_min_active_power_flow_limit
export get_max_active_power_flow_limit

# Subsystems
export add_subsystem!
export get_subsystems
export get_num_subsystems
export remove_subsystem!
export add_component_to_subsystem!
export get_subsystem_components
export remove_component_from_subsystem!
export remove_component_from_subsystems!
export has_component
export has_components
export get_assigned_subsystems
export has_subsystems
export is_assigned_to_subsystem
export from_subsystem
export filter_components_by_subsystem!

export set_runchecks!
export check
export check_component
export check_components
export check_ac_transmission_rate_values

# From IS logging.jl
export configure_logging
export open_file_logger
export make_logging_config_file
export MultiLogger
export LogEventTracker
export StructField
export StructDefinition
export UnitSystem # internal.jl
# Unit types for explicit units in getters/setters.
# Natural units are Unitful's `u"..."` string macro (`u"MW"`, `u"kV"`, `u"Ω"`,
# `u"S"`, and PSY's own `u"MVA"`/`u"MVAr"`); re-exporting `@u_str` means `using
# PowerSystems` is enough to write them without also importing Unitful.
# `PerUnit` carries the generic `u"CU"`/`u"SU"`/`u"NU"`: Unitful's `u"..."` only finds
# unit modules bound by name in the caller, so re-exporting it is what makes them work
# after `using PowerSystems`. `CommodityUnits` does the same for `u"USD"`/`u"MMBtu"`.
export @u_str, PerUnit, CommodityUnits
# Unit-system markers: cost curves' `U` parameter and the OpenAPI export mode.
export CU, SU, NU, ComponentBaseUnit, SystemBaseUnit, NaturalUnit
export AbstractRelativeUnit
export UnitCategory, AbstractPowerCategory,
    ActivePowerCategory, ReactivePowerCategory, ApparentPowerCategory,
    ImpedanceCategory, AdmittanceCategory,
    VoltageCategory, CurrentCategory
export ACTIVE_POWER, REACTIVE_POWER, APPARENT_POWER
export IMPEDANCE, ADMITTANCE, VOLTAGE, CURRENT
export natural_unit, base_value, system_base_value, convert_units
export convert_power_units
# Hand-written unit-bearing companion for the `exclude_getter` `base_power`
# descriptor entry (its bare-number counterpart gets exported via
# generated/includes.jl). `base_power_12`/`_23`/`_31` on `ThreeWindingTransformer`
# are plain (non-unit-converting) fields with no `_unitful` companion; their bare
# getters/setters are exported via generated/includes.jl.
export get_base_power_unitful
export rebase_component!
export get_base_voltage_unitful

# ComponentSelector
export ComponentSelector
export SingularComponentSelector
export PluralComponentSelector
export DynamicallyGroupedComponentSelector
export subtype_to_string
export component_to_qualified_string
export make_selector
export rebuild_selector
export get_groups
export get_available_groups

# exports to make parsers/ work in PSB
export MinMax
export GeneratorCostModels
export TransformerControlObjective
export TransformerRegulationOrientation
export TwoWindingTransformerShuntLocation
export ThreeWindingTransformerShuntLocation
export get_limits
export TransformerCircuit
export is_phase_shifting
export get_circuits
export has_control
export supports_services

# OpenAPI serde
export from_openapi
export to_openapi
export from_file
export to_file

#################################################################################
# Imports

import Base: @kwdef
import Unicode: normalize
import Logging
import Dates
import TimeSeries
import JSON
import Base.to_index
import PrettyTables
import Unitful
import InfrastructureCoreOpenAPIModels
import PowerCoreOpenAPIModels
import PowerOperationsOpenAPIModels
import PowerDynamicsOpenAPIModels
import InfrastructureTimeSeriesOpenAPIModels
import OpenAPI
const IC = InfrastructureCoreOpenAPIModels
const PC = PowerCoreOpenAPIModels
const PO = PowerOperationsOpenAPIModels
const PD = PowerDynamicsOpenAPIModels
const PTS = InfrastructureTimeSeriesOpenAPIModels
using Unitful: @u_str, @unit, Quantity, Units, uconvert, ustrip

# Unit-system markers live in IS; PSY re-exports them for downstream packages.
# `get_value`/`set_value` are IS's units-interface generics: PSY EXTENDS them
# (adds the power-domain methods) rather than defining its own functions.
import InfrastructureSystems:
    AbstractRelativeUnit,
    ComponentBaseUnit,
    SystemBaseUnit,
    NaturalUnit,
    PerUnit,
    CommodityUnits,
    CU,
    SU,
    NU,
    get_value,
    set_value
using InfrastructureSystems.CommodityUnits: USD, MMBtu

# Import InfrastructureSystems both as full module name (needed for internal macros like @forward)
# and with alias for convenient usage throughout the codebase
import InfrastructureSystems
import InfrastructureSystems as IS
import InfrastructureSystems:
    Components,
    TimeSeriesData,
    StaticTimeSeries,
    Forecast,
    AbstractDeterministic,
    Deterministic,
    Probabilistic,
    SingleTimeSeries,
    NonSequentialTimeSeries,
    DeterministicSingleTimeSeries,
    Scenarios,
    ForecastCache,
    StaticTimeSeriesCache,
    ForecastReader,
    ForecastReaderEntry,
    StaticTimeSeriesReader,
    StaticTimeSeriesReaderEntry,
    TimeSeriesKey,
    TimeSeriesMetadata,
    TimeSeriesCounts,
    InfrastructureSystemsComponent,
    InfrastructureSystemsType,
    InfrastructureSystemsInternal,
    SupplementalAttribute,
    DeviceParameter,
    FlattenIteratorWrapper,
    LazyDictFromIterator,
    DataFormatError,
    InvalidRange,
    InvalidValue,
    GeographicInfo,
    DataSource,
    from_openapi,
    to_openapi,
    get_geo_json,
    get_organization,
    get_retrieved_at,
    get_published_at,
    get_dataset,
    get_url,
    get_version,
    get_confidence,
    get_recorded_by,
    get_fields,
    get_extra,
    copy_time_series!,
    get_available,
    set_available!,
    get_limits,
    get_count,
    get_data,
    get_horizon,
    get_resolution,
    get_window,
    get_name,
    get_num_components,
    get_component_ids,
    get_supplemental_attribute,
    get_supplemental_attributes,
    set_name!,
    get_internal,
    iterate_windows,
    get_time_series,
    add_time_series!,
    has_time_series,
    get_time_series_type,
    get_time_series_array,
    get_time_series_timestamps,
    get_time_series_values,
    list_time_series_metadata,
    get_time_series_metadata,
    get_time_series_key,
    get_association_id,
    get_time_series_hash,
    read_forecast_window!,
    get_forecast_window,
    get_forecast_reader_timeline,
    get_forecast_reader_entries,
    get_num_forecast_slots,
    read_static_time_series_values!,
    get_static_time_series_value,
    get_static_time_series_reader_grid,
    get_static_time_series_reader_entries,
    get_num_static_time_series_groups,
    show_time_series,
    get_scenario_count, # Scenario Forecast Exports
    get_percentiles, # Probabilistic Forecast Exports
    get_next_time_series_array!,
    get_next_time,
    reset!,
    has_supplemental_attributes,
    get_base_value,
    set_base_value!,
    serialize,
    deserialize,
    get_time_series_multiple,
    compare_values,
    CompressionSettings,
    CompressionTypes,
    NormalizationFactor,
    NormalizationTypes,
    UnitSystem,
    LOG_GROUP_PARSING,
    open_file_logger,
    make_logging_config_file,
    MultiLogger,
    LogEventTracker,
    StructField,
    StructDefinition,
    FunctionData,
    LinearFunctionData,
    QuadraticFunctionData,
    PiecewiseLinearData,
    PiecewiseStepData,
    get_proportional_term,
    get_quadratic_term,
    get_constant_term,
    get_slopes,
    running_sum,
    get_x_lengths,
    is_convex,
    is_concave,
    get_points,  # TODO possible rename to disambiguate from geographical information
    get_x_coords,
    get_y_coords,
    get_raw_data_type,
    supports_time_series,
    supports_supplemental_attributes,
    fast_deepcopy_system,
    ComponentSelector,
    SingularComponentSelector,
    PluralComponentSelector,
    DynamicallyGroupedComponentSelector,
    NameComponentSelector,
    ListComponentSelector,
    TypeComponentSelector,
    FilterComponentSelector,
    RegroupedComponentSelector,
    component_to_qualified_string,
    subtype_to_string,
    COMPONENT_NAME_DELIMITER,
    make_selector,
    rebuild_selector

import InfrastructureSystems:
    ValueCurve,
    InputOutputCurve,
    IncrementalCurve,
    AverageRateCurve,
    LinearCurve,
    QuadraticCurve,
    LossCurve,
    AnyLossCurve,
    CurrentLossCurve,
    HeatLossCurve,
    PiecewisePointCurve,
    PiecewiseIncrementalCurve,
    PiecewiseAverageCurve,
    TimeSeriesInputOutputCurve,
    TimeSeriesIncrementalCurve,
    TimeSeriesAverageRateCurve,
    TimeSeriesFunctionData,
    StaticFunctionData,
    TimeSeriesLinearCurve,
    TimeSeriesQuadraticCurve,
    TimeSeriesPiecewisePointCurve,
    TimeSeriesPiecewiseIncrementalCurve,
    TimeSeriesPiecewiseAverageCurve,
    get_function_data,
    get_initial_input,
    get_input_at_zero,
    get_average_rates,
    ProductionVariableCostCurve,
    CostCurve,
    EnergyInputCurve,
    EnergyInputType,
    get_value_curve,
    get_vom_cost,
    get_startup_energy_input_offtake,
    get_power_units,
    get_energy_input_cost,
    get_energy_input_units,
    get_energy_input_cost_units,
    get_energy_input_type,
    get_x_units,
    get_y_units,
    get_energy_input_cost_time_series,
    convert_power_units

#################################################################################

using DocStringExtensions

@template (FUNCTIONS, METHODS) = """
                                 $(TYPEDSIGNATURES)
                                 $(DOCSTRING)
                                 """

#################################################################################
# Includes

# PSY's own struct code generator (forked from InfrastructureSystems.jl). Self-contained
# submodule — declares its own imports, emits Julia source as text, needs nothing from
# PSY's types below, so it is included first. Call site: `StructGeneration.generate_structs`.
include("generate_structs.jl")

"""
Supertype for all PowerSystems components.
All subtypes must include a InfrastructureSystemsInternal member.
Subtypes should call InfrastructureSystemsInternal() by default, but also must
provide a constructor that allows existing values to be deserialized.
"""
abstract type Component <: IS.InfrastructureSystemsComponent end

""" Supertype for "devices" (bus, line, etc.) """
abstract type Device <: Component end

"""
All PowerSystems [Device](@ref) types support time series. This can be overridden for 
custom component types that do not support time series.
"""
supports_time_series(::Device) = true
"""
All PowerSystems [Device](@ref) types support supplemental attributes. This can be overridden for 
custom component types that do not support supplemental attributes.
"""
supports_supplemental_attributes(::Device) = true

# Include utilities
include("utils/logging.jl")
include("utils/IO/base_checks.jl")

# Units machinery (formerly PowerSystemsUnits.jl)
include("units/types.jl")
include("units/conversions.jl")
include("units/serialization.jl")

include("definitions.jl")
include("models/static_models.jl")
include("models/dynamic_models.jl")
include("models/injection.jl")

# PowerSystems models
include("models/topological_elements.jl")
include("models/branches.jl")
#include("models/network.jl")

# Static types
include("models/services.jl")
include("models/market_components.jl")
include("models/reserves.jl")
include("models/generation.jl")
include("models/storage.jl")
include("models/loads.jl")
include("models/dynamic_generator_components.jl")
include("models/dynamic_inverter_components.jl")

# Costs
include("models/cost_functions/operational_cost.jl")
include("models/cost_functions/OfferCurveCost.jl")
include("models/cost_functions/MarketBidCost.jl")
include("models/cost_functions/MarketBidTimeSeriesCost.jl")
include("models/cost_functions/ImportExportCost.jl")
include("models/cost_functions/ImportExportTimeSeriesCost.jl")
include("models/cost_functions/HydroGenerationCost.jl")
include("models/cost_functions/LoadCost.jl")
include("models/cost_functions/RenewableGenerationCost.jl")
include("models/cost_functions/StorageCost.jl")
include("models/cost_functions/ThermalGenerationCost.jl")
include("models/cost_functions/HydroReservoirCost.jl")
include("models/cost_functions/time_series_keys.jl")

# OpenAPI serde: hand-written pieces the generated from_openapi/to_openapi methods
# build on. Must precede the generated includes. The rest of src/openapi/ is included
# further down, after base.jl defines `System`.
include("openapi/refs.jl")
include("openapi/cost_conversion.jl")
include("openapi/import_generated_types.jl")

# Include all auto-generated structs.
include("models/generated/includes.jl")

# Hand-written OpenAPI converters for types the generator cannot reach: abstract-typed
# references (Arc), fields with no device-level base_power (Line,
# TwoTerminalGenericHVDCLine), unclassifiable field kinds (TwoWindingTransformer.magnetizing_shunt,
# EnergyReservoirStorage.efficiency, HydroReservoir's Vector{HydroUnit}/Vector{Device}
# fields), semantic
# (not unit) conversions (HydroReservoir), and the parametric reserves (OnlineReserve/
# OfflineReserve/GroupReserve). Included after generated/includes.jl so those struct
# types exist.
include("openapi/import_handwritten.jl")

# Hand-written methods on the generated `TransformerCircuit` type; included after
# generated/includes.jl so the type is defined.
include("models/transformer_circuits.jl")

# Hand-written methods on the generated market types; included after
# generated/includes.jl so the types are defined. Their `MarketComponent`/
# `MarketTransaction` supertypes stay in models/market_components.jl, which
# generated/includes.jl needs in scope.
include("models/trading_hub.jl")
include("models/virtual_participant.jl")
include("models/point_to_point_bid.jl")

#Methods for devices
include("models/components.jl")
include("models/devices.jl")

# Dynamic Composed types
include("models/dynamic_generator.jl")
include("models/dynamic_inverter.jl")
include("models/dynamic_loads.jl")
include("models/dynamic_machines.jl")
include("models/dynamic_flag_setters.jl")
include("models/RoundRotorExponential.jl")
include("models/RoundRotorQuadratic.jl")
include("models/SalientPoleExponential.jl")
include("models/SalientPoleQuadratic.jl")
include("models/dynamic_saturation_setters.jl")

include("impedance_correction.jl")
include("models/supplemental_constructors.jl")
include("models/supplemental_accessors.jl")
include("models/supplemental_setters.jl")

# Supplemental attributes
include("contingencies.jl")
include("outages.jl")
include("emissions_data.jl")

# Definitions of PowerSystem
include("base.jl")
include("time_series_units.jl")

include("plant_attribute.jl")

# OpenAPI import must follow the supplemental-attribute constructors it calls (outages.jl,
# emissions_data.jl, plant_attribute.jl); export must follow every component type it reads.
include("openapi/import_document.jl")
include("openapi/sqlite_load.jl")
include("openapi/export_cost_conversion.jl")
include("openapi/export_generated_types.jl")
include("openapi/export_handwritten.jl")
include("openapi/export_document.jl")
include("openapi/dynamics.jl")
include("openapi/file_io.jl")

include("substation.jl")
include("subsystems.jl")
include("component_selector.jl")
include("get_components_interface.jl")
include("component_selector_interface.jl")
include("resolve_ids_and_names.jl")

#Data Checks
include("utils/IO/system_checks.jl")
include("utils/IO/branchdata_checks.jl")
include("utils/IO/hydrodata_checks.jl")

# cost function TimeSeries convertion
include("models/cost_function_timeseries.jl")

#Conversions
include("utils/conversion.jl")

# Better printing
include("utils/print.jl")
include("utils/print_pt.jl")

include("utils/enums_conversion.jl")
include("models/serialization.jl")

function __init__()
    Unitful.register(PowerSystems)
    return
end

end # module
