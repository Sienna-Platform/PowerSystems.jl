abstract type InverterComponent <: DynamicComponent end

"""
    mutable struct DynamicInverter{
        C <: Converter,
        AP <: ActivePowerControl,
        RP <: ReactivePowerControl,
        IC <: InnerControl,
        DC <: DCSource,
        RF <: ReferenceFrameRotation,
        F <: Filter,
        CL <: Union{Nothing, CurrentLimitation},
    } <: DynamicInjection
        name::String
        frequency_ref::Float64
        converter::C
        active_power_control::AP
        reactive_power_control::RP
        inner_control::IC
        dc_source::DC
        reference_frame_rotation::RF
        filter::F
        current_limitation::CL
        base_power::Float64
        n_states::Int
        states::Vector{Symbol}
        ext::Dict{String, Any}
        internal::InfrastructureSystemsInternal
    end

A dynamic inverter with the necessary data for modeling the dynamic response of an inverter
in a phasor or electromagnetic transient simulation.

A dynamic inverter has 7 components: a [`Converter`](@ref), an [`ActivePowerControl`](@ref),
a [`ReactivePowerControl`](@ref), an [`InnerControl`](@ref), a [`DCSource`](@ref),
a [`ReferenceFrameRotation`](@ref) and a [`Filter`](@ref). A
[`CurrentLimitation`](@ref) is optional.

It must be attached to a
[`StaticInjection`](@ref) device using [`add_component!`](@ref add_component!(
    sys::System,
    dyn_injector::DynamicInjection,
    static_injector::StaticInjection;
    kwargs...,
)), which contains all the rest of the generator's data that isn't specific to its dynamic
response.

# Arguments
- `name::String`: Name of inverter.
- `frequency_ref::Float64`: Frequency reference set-point in Hz. Usually equal to the system frequency.
- `converter <: Converter`: Converter model for the PWM transformation.
- `active_power_control <: ActivePowerControl`: Outer-loop active power control model.
- `reactive_power_control <: ReactivePowerControl`: Outer-loop reactive power control model.
- `inner_control <: InnerControl`: An [InnerControl](@ref) controller model.
- `dc_source <: DCSource`: [DCSource](@ref) model.
- `reference_frame_rotation <: ReferenceFrameRotation`: a [`ReferenceFrameRotation`](@ref) (typically a PLL) model.
- `filter <: Filter`: [Filter](@ref) model.
- `current_limitation <: Union{nothing, CurrentLimitation}`: (default: nothing) Inner control [`CurrentLimitation`](@ref) model.
- `base_power::Float64`: (default: `100.0`) Base power of the unit (MVA) for [per unitization](@ref per_unit). Although this has a default, in almost all cases `base_power` should be updated to equal the `base_power` field of the [`StaticInjection`](@ref) device that this dynamic generator will be attached to.
- `n_states::Int`: (**Do not modify.**)  Number of states (will depend on the inputs above).
- `states::Vector{Symbol}`: (**Do not modify.**) Vector of states (will depend on the inputs above).
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct DynamicInverter{
    C <: Converter,
    AP <: ActivePowerControl,
    RP <: ReactivePowerControl,
    IC <: InnerControl,
    DC <: DCSource,
    RF <: ReferenceFrameRotation,
    F <: Filter,
    CL <: Union{Nothing, CurrentLimitation},
} <: DynamicInjection
    name::String
    frequency_ref::Float64
    converter::C
    active_power_control::AP
    reactive_power_control::RP
    inner_control::IC
    dc_source::DC
    reference_frame_rotation::RF
    filter::F
    current_limitation::CL
    base_power::Float64
    n_states::Int
    states::Vector{Symbol}
    ext::Dict{String, Any}
    internal::InfrastructureSystemsInternal
end

function DynamicInverter(
    name::String,
    frequency_ref::Float64,
    converter::C,
    active_power_control::AP,
    reactive_power_control::RP,
    inner_control::IC,
    dc_source::DC,
    reference_frame_rotation::RF,
    filter::F,
    current_limitation::CL = nothing,
    base_power::Float64 = 100.0,
    ext::Dict{String, Any} = Dict{String, Any}(),
) where {
    C <: Converter,
    AP <: ActivePowerControl,
    RP <: ReactivePowerControl,
    IC <: InnerControl,
    DC <: DCSource,
    RF <: ReferenceFrameRotation,
    F <: Filter,
    CL <: Union{Nothing, CurrentLimitation},
}
    n_states = _calc_n_states(
        converter,
        active_power_control,
        reactive_power_control,
        inner_control,
        dc_source,
        reference_frame_rotation,
        filter,
    )
    states = _calc_states(
        converter,
        active_power_control,
        reactive_power_control,
        inner_control,
        dc_source,
        reference_frame_rotation,
        filter,
    )

    return DynamicInverter{C, AP, RP, IC, DC, RF, F, CL}(
        name,
        frequency_ref,
        converter,
        active_power_control,
        reactive_power_control,
        inner_control,
        dc_source,
        reference_frame_rotation,
        filter,
        current_limitation,
        base_power,
        n_states,
        states,
        ext,
        InfrastructureSystemsInternal(),
    )
end

function DynamicInverter(;
    name::String,
    frequency_ref::Float64,
    converter::C,
    active_power_control::AP,
    reactive_power_control::RP,
    inner_control::IC,
    dc_source::DC,
    reference_frame_rotation::RF,
    filter::F,
    current_limitation::CL = nothing,
    base_power::Float64 = 100.0,
    n_states = _calc_n_states(
        converter,
        active_power_control,
        reactive_power_control,
        inner_control,
        dc_source,
        reference_frame_rotation,
        filter,
    ),
    states = _calc_states(
        converter,
        active_power_control,
        reactive_power_control,
        inner_control,
        dc_source,
        reference_frame_rotation,
        filter,
    ),
    ext::Dict{String, Any} = Dict{String, Any}(),
    internal = IS.InfrastructureSystemsInternal(),
) where {
    C <: Converter,
    AP <: ActivePowerControl,
    RP <: ReactivePowerControl,
    IC <: InnerControl,
    DC <: DCSource,
    RF <: ReferenceFrameRotation,
    F <: Filter,
    CL <: Union{Nothing, CurrentLimitation},
}
    return DynamicInverter(
        name,
        frequency_ref,
        converter,
        active_power_control,
        reactive_power_control,
        inner_control,
        dc_source,
        reference_frame_rotation,
        filter,
        current_limitation,
        base_power,
        n_states,
        states,
        ext,
        internal,
    )
end

get_name(device::DynamicInverter) = device.name
"""Get the frequency reference of a [`DynamicInverter`](@ref) in Hz."""
get_frequency_ref(device::DynamicInverter) = device.frequency_ref
get_ext(device::DynamicInverter) = device.ext
# Computed from the components, so a change of one of their flags is seen
get_states(device::DynamicInverter) = _calc_states(
    get_converter(device),
    get_active_power_control(device),
    get_reactive_power_control(device),
    get_inner_control(device),
    get_dc_source(device),
    get_reference_frame_rotation(device),
    get_filter(device),
)
get_n_states(device::DynamicInverter) = _calc_n_states(
    get_converter(device),
    get_active_power_control(device),
    get_reactive_power_control(device),
    get_inner_control(device),
    get_dc_source(device),
    get_reference_frame_rotation(device),
    get_filter(device),
)
"""Set the frequency reference of a [`DynamicInverter`](@ref) in Hz."""
set_frequency_ref!(device::DynamicInverter, val) = device.frequency_ref = val
"""
Set the [`CurrentLimitation`](@ref) component of a [`DynamicInverter`](@ref). The new value must
have the type of the present one, which is a type parameter of the inverter.
"""
set_current_limitation!(device::DynamicInverter, val) = device.current_limitation = val
"""Get the [`Converter`](@ref) component of a [`DynamicInverter`](@ref)."""
get_converter(device::DynamicInverter) = device.converter
"""Get the [`ActivePowerControl`](@ref) component of a [`DynamicInverter`](@ref)."""
get_active_power_control(device::DynamicInverter) = device.active_power_control
"""Get the [`ReactivePowerControl`](@ref) component of a [`DynamicInverter`](@ref)."""
get_reactive_power_control(device::DynamicInverter) = device.reactive_power_control
"""Get the [`InnerControl`](@ref) component of a [`DynamicInverter`](@ref)."""
get_inner_control(device::DynamicInverter) = device.inner_control
"""Get the [`DCSource`](@ref) component of a [`DynamicInverter`](@ref)."""
get_dc_source(device::DynamicInverter) = device.dc_source
"""Get the [`ReferenceFrameRotation`](@ref) component of a [`DynamicInverter`](@ref)."""
get_reference_frame_rotation(device::DynamicInverter) = device.reference_frame_rotation
"""Get the [`Filter`](@ref) component of a [`DynamicInverter`](@ref)."""
get_filter(device::DynamicInverter) = device.filter
"""Get the [`CurrentLimitation`](@ref) component of a [`DynamicInverter`](@ref)."""
get_current_limitation(device::DynamicInverter) = device.current_limitation
_get_base_power(device::DynamicInverter) = device.base_power
get_internal(device::DynamicInverter) = device.internal
get_P_ref(value::DynamicInverter) = get_P_ref(get_active_power_control(value))
get_V_ref(value::DynamicInverter) = get_V_ref(get_reactive_power_control(value))

function _calc_n_states(
    converter,
    active_power_control,
    reactive_power_control,
    inner_control,
    dc_source,
    reference_frame_rotation,
    filter,
)
    return converter.n_states +
           active_power_control.n_states +
           reactive_power_control.n_states +
           inner_control.n_states +
           dc_source.n_states +
           reference_frame_rotation.n_states +
           filter.n_states
end

function _calc_states(
    converter,
    active_power_control,
    reactive_power_control,
    inner_control,
    dc_source,
    reference_frame_rotation,
    filter,
)
    return vcat(
        converter.states,
        active_power_control.states,
        reactive_power_control.states,
        inner_control.states,
        dc_source.states,
        reference_frame_rotation.states,
        filter.states,
    )
end

function get_REControlB_states(Q_Flag::Bool)
    if Q_Flag
        return [:Vt_filt, :ξ_icv]
    else
        return [:Vt_filt, :I_icv]
    end
end

function get_activeRETypeAB_states(Freq_Flag::Bool, Plant_Flag::Bool = true)
    if Plant_Flag && Freq_Flag
        return [:p_flt, :ξ_P, :p_ext, :p_ord], 4
    else
        return [:p_ord], 1
    end
end

function get_reactiveRETypeAB_states(
    Ref_Flag::Bool,
    PF_Flag::Bool,
    V_Flag::Bool,
    Plant_Flag::Bool = true,
)
    states = Symbol[]
    if PF_Flag
        push!(states, :pr_flt)
    elseif Plant_Flag
        append!(states, [Ref_Flag ? :V_cflt : :q_flt, :ξq_oc, :q_LL])
    end
    V_Flag && push!(states, :ξ_Q)
    return states, length(states)
end

_has_ramp_limit(limits) = limits.max < 99.0 || limits.min > -99.0

function get_RenewableEnergyConverterTypeC_states(Rrpwr, Iqr_lims)
    states = [:Vmeas, :ξ_Ip, :ξ_Iq, :Ed, :Eq, :ξ_pll, :δ_pll, :Ip, :Iq]
    Rrpwr < 99.0 && push!(states, :Ip_rl)
    _has_ramp_limit(Iqr_lims) && push!(states, :Iq_rl)
    return states, length(states)
end

function get_GridFormingVoltageControllerA_states(VFlag::Bool)
    states = VFlag ? [:Vt_filt, :x_E] : [:Vt_filt]
    return states, length(states)
end

function get_activeRETypeAD_states(dP_lim, Plant_Flag::Bool, Freq_Flag::Bool)
    states = Plant_Flag && Freq_Flag ? [:p_flt, :ξ_P, :p_ext] : Symbol[]
    push!(states, :P_ord)
    _has_ramp_limit(dP_lim) && push!(states, :P_rl)
    return states, length(states)
end

function get_reactiveRETypeAD_states(
    PF_Flag::Bool,
    V_Flag::Bool,
    Plant_Flag::Bool,
    Ref_Flag::Bool,
)
    states = Symbol[]
    if Plant_Flag && !PF_Flag
        append!(states, [Ref_Flag ? :V_cflt : :q_flt, :ξq_oc, :q_LL])
    end
    V_Flag && push!(states, :ξ_Q)
    PF_Flag && push!(states, :P_filt)
    return states, length(states)
end

function get_RECurrentControlD_states(Q_Flag::Bool)
    states = Q_Flag ? [:Vt_filt, :V_cmp, :ξ_icv] : [:Vt_filt, :I_icv]
    return states, length(states)
end

function get_activeBESS_states(FL_P::Int, K_d, dP_lim)
    FL_P in 0:3 || error("Unsupported value of FL_P: $FL_P. Use 0, 1, 2 or 3.")
    states = Symbol[]
    _has_ramp_limit(dP_lim) && push!(states, :P_rl)
    FL_P > 0 && push!(states, :Δf_m)
    FL_P in (1, 3) && append!(states, [:x_w, :x_l, :x_lg])
    FL_P in (2, 3) && iszero(K_d) && push!(states, :x_i)
    return states, length(states)
end

function get_reactiveBESS_states(FL_Q::Int)
    FL_Q in 0:2 || error("Unsupported value of FL_Q: $FL_Q. Use 0, 1 or 2.")
    states = [[:V_m], [:V_m, :P_m], [:V_m, :x_vr]][FL_Q + 1]
    return states, length(states)
end
