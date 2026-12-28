#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct LimitedPLL <: ReferenceFrameRotation
        kp_pll::Float64
        ki_pll::Float64
        dw_lim::MinMax
        V_frz::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
    end

Phase-Locked Loop (PLL) with limits of its frequency, which holds its angle at low voltage (WECC model REGFM_B1, UNIFI-2024-6-1, Figure 4). <https://www.osti.gov/servlets/purl/2376832>

# Arguments
- `kp_pll::Float64`: Proportional gain, above zero (pu), validation range: `(0, nothing)`
- `ki_pll::Float64`: Integral gain (pu/s), validation range: `(0, nothing)`
- `dw_lim::MinMax`: Limits of the frequency deviation, below and above zero (pu)
- `V_frz::Float64`: Voltage below which the input is zero and the angle stops. Zero or less means never (pu)
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of the LimitedPLL are:
	ε_pll: Integrator state of the PI controller,
	θ_pll: Phase angle displacement in the PLL SRF
- `n_states::Int`: (**Do not modify.**) LimitedPLL has two states
"""
mutable struct LimitedPLL <: ReferenceFrameRotation
    "Proportional gain, above zero (pu)"
    kp_pll::Float64
    "Integral gain (pu/s)"
    ki_pll::Float64
    "Limits of the frequency deviation, below and above zero (pu)"
    dw_lim::MinMax
    "Voltage below which the input is zero and the angle stops. Zero or less means never (pu)"
    V_frz::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of the LimitedPLL are:
	ε_pll: Integrator state of the PI controller,
	θ_pll: Phase angle displacement in the PLL SRF"
    states::Vector{Symbol}
    "(**Do not modify.**) LimitedPLL has two states"
    n_states::Int
end

function LimitedPLL(kp_pll, ki_pll, dw_lim, V_frz, ext=Dict{String, Any}(), )
    LimitedPLL(kp_pll, ki_pll, dw_lim, V_frz, ext, [:ε_pll, :θ_pll], 2, )
end

function LimitedPLL(; kp_pll, ki_pll, dw_lim, V_frz, ext=Dict{String, Any}(), states=[:ε_pll, :θ_pll], n_states=2, )
    LimitedPLL(kp_pll, ki_pll, dw_lim, V_frz, ext, states, n_states, )
end

# Constructor for demo purposes; non-functional.
function LimitedPLL(::Nothing)
    LimitedPLL(;
        kp_pll=0,
        ki_pll=0,
        dw_lim=(min=0.0, max=0.0),
        V_frz=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`LimitedPLL`](@ref) `kp_pll`."""
get_kp_pll(value::LimitedPLL) = value.kp_pll
"""Get [`LimitedPLL`](@ref) `ki_pll`."""
get_ki_pll(value::LimitedPLL) = value.ki_pll
"""Get [`LimitedPLL`](@ref) `dw_lim`."""
get_dw_lim(value::LimitedPLL) = value.dw_lim
"""Get [`LimitedPLL`](@ref) `V_frz`."""
get_V_frz(value::LimitedPLL) = value.V_frz
"""Get [`LimitedPLL`](@ref) `ext`."""
get_ext(value::LimitedPLL) = value.ext
"""Get [`LimitedPLL`](@ref) `states`."""
get_states(value::LimitedPLL) = value.states
"""Get [`LimitedPLL`](@ref) `n_states`."""
get_n_states(value::LimitedPLL) = value.n_states

"""Set [`LimitedPLL`](@ref) `kp_pll`."""
set_kp_pll!(value::LimitedPLL, val) = value.kp_pll = val
"""Set [`LimitedPLL`](@ref) `ki_pll`."""
set_ki_pll!(value::LimitedPLL, val) = value.ki_pll = val
"""Set [`LimitedPLL`](@ref) `dw_lim`."""
set_dw_lim!(value::LimitedPLL, val) = value.dw_lim = val
"""Set [`LimitedPLL`](@ref) `V_frz`."""
set_V_frz!(value::LimitedPLL, val) = value.V_frz = val
"""Set [`LimitedPLL`](@ref) `ext`."""
set_ext!(value::LimitedPLL, val) = value.ext = val



function from_openapi(po::PD.LimitedPLL, refs::OpenAPIRefs)
    return LimitedPLL(;
        kp_pll = _wire_required(po.kp_pll, "LimitedPLL", "kp_pll"),
        ki_pll = _wire_required(po.ki_pll, "LimitedPLL", "ki_pll"),
        dw_lim = _or_default(po.dw_lim, nothing),
        V_frz = _wire_required(po.v_frz, "LimitedPLL", "V_frz"),
    )
end

function to_openapi(value::LimitedPLL, refs::OpenAPIRefs)
    return PD.LimitedPLL(;
        id = component_id(refs, value),
        kp_pll = get_kp_pll(value),
        ki_pll = get_ki_pll(value),
        dw_lim = _minmax_po(get_dw_lim(value)),
        v_frz = get_V_frz(value),
    )
end
