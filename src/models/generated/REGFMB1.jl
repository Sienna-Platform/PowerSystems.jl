#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct REGFMB1 <: DynamicInjection
        name::String
        wFlag::Bool
        VdrpFlag::Bool
        QVFlag::Bool
        PQFlag::Bool
        FFlag::Bool
        ESFlag::Bool
        Re::Float64
        XL::Float64
        mq::Float64
        kpv::Float64
        kiv::Float64
        mp::Float64
        dw_lim::MinMax
        kpPLL::Float64
        kiPLL::Float64
        dwPLL_lim::MinMax
        Tp::Float64
        H::Float64
        D1::Float64
        D2::Float64
        wD::Float64
        ImaxSS::Float64
        kf::Float64
        kI::Float64
        ImaxF::Float64
        TPf::Float64
        TQf::Float64
        TVf::Float64
        TIf::Float64
        Ke::Float64
        VPLLfrz::Float64
        P_ref::Float64
        V_ref::Float64
        Q_ref::Float64
        frequency_ref::Float64
        base_power::Float64
        ext::Dict{String, Any}
        states::Vector{Symbol}
        n_states::Int
        internal::InfrastructureSystemsInternal
    end

WECC generic model of a grid-forming inverter with virtual synchronous machine control (REGFM_B1), UNIFI-2024-6-1: a voltage source behind an impedance, with a swing equation, a PLL as the reference of its angle, limits of the active and reactive current in steady state, and a transient current limit. Positive sequence only. <https://www.osti.gov/servlets/purl/2376832>

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `wFlag::Bool`: Input of the P-f droop. `true`: frequency of the PLL. `false`: virtual speed
- `VdrpFlag::Bool`: Input of the Q-V droop. `true`: reactive current. `false`: reactive power
- `QVFlag::Bool`: `true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power. No effect with `VdrpFlag = true`
- `PQFlag::Bool`: Priority in the steady-state current limit. `true`: active current. `false`: reactive current
- `FFlag::Bool`: `true`: the P-f droop is on
- `ESFlag::Bool`: `true`: energy storage, which can take active power from the network
- `Re::Float64`: Coupling resistance (pu), validation range: `(0, nothing)`
- `XL::Float64`: Coupling reactance, above zero (pu), validation range: `(0, nothing)`
- `mq::Float64`: Q-V droop gain. With `VdrpFlag = true` it is a virtual impedance (pu)
- `kpv::Float64`: Proportional gain of the voltage controller (pu), validation range: `(0, nothing)`
- `kiv::Float64`: Integral gain of the voltage controller, above zero (pu/s), validation range: `(0, nothing)`
- `mp::Float64`: P-f droop gain, above zero with `FFlag = true` (pu), validation range: `(0, nothing)`
- `dw_lim::MinMax`: Limits of the deviation of the virtual speed, below and above zero (pu)
- `kpPLL::Float64`: Proportional gain of the PLL, above zero (pu), validation range: `(0, nothing)`
- `kiPLL::Float64`: Integral gain of the PLL (pu/s), validation range: `(0, nothing)`
- `dwPLL_lim::MinMax`: Limits of the frequency deviation of the PLL, below and above zero (pu)
- `Tp::Float64`: Time constant of the P-f droop (s), validation range: `(0, nothing)`
- `H::Float64`: Inertia constant, above zero (s), validation range: `(0, nothing)`
- `D1::Float64`: Damping (pu), validation range: `(0, nothing)`
- `D2::Float64`: Transient damping (pu), validation range: `(0, nothing)`
- `wD::Float64`: Corner of the transient damping. At zero, `D2` is a permanent damping (1/s), validation range: `(0, nothing)`
- `ImaxSS::Float64`: Current limit in steady state. Zero or less means `1/XL` (pu)
- `kf::Float64`: Part of `ImaxSS` for the current with priority. Zero means 1, validation range: `(0, 1)`
- `kI::Float64`: Integral gain of the active current limit, above zero (pu/s), validation range: `(0, nothing)`
- `ImaxF::Float64`: Transient current limit. Zero means no limit (pu), validation range: `(0, nothing)`
- `TPf::Float64`: Time constant of the active power measurement filter (s), validation range: `(0, nothing)`
- `TQf::Float64`: Time constant of the reactive power measurement filter (s), validation range: `(0, nothing)`
- `TVf::Float64`: Time constant of the voltage measurement filter. The simulation uses at least 0.001 s (s), validation range: `(0, nothing)`
- `TIf::Float64`: Time constant of the current measurement filter. The simulation uses at least 0.001 s (s), validation range: `(0, nothing)`
- `Ke::Float64`: Factor of the limit of negative active current, validation range: `(0, 1)`
- `VPLLfrz::Float64`: Voltage below which the PLL holds its states. Zero or less means never (pu)
- `P_ref::Float64`: (default: `1.0`) Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `V_ref::Float64`: (default: `1.0`) Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu), validation range: `(0, nothing)`
- `Q_ref::Float64`: (default: `0.0`) Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `frequency_ref::Float64`: (default: `DEFAULT_SYSTEM_FREQUENCY`) Rated frequency (Hz). Must equal the system frequency, validation range: `(0, nothing)`
- `base_power::Float64`: (default: `100.0`) Base power (MVA) of all per unit values. It is that of the static injection device after they are attached
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of REGFMB1 are:
	Pinv,
	Idinv,
	Iqinv,
	Qinv,
	Vinv,
	ΔP,
	ω_m,
	x_D2,
	δ_IT,
	x_E,
	x_PLL,
	δ_PLL,
	δ_ITmax,
	δ_ITmin
- `n_states::Int`: (**Do not modify.**) REGFMB1 has 14 states
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct REGFMB1 <: DynamicInjection
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Input of the P-f droop. `true`: frequency of the PLL. `false`: virtual speed"
    wFlag::Bool
    "Input of the Q-V droop. `true`: reactive current. `false`: reactive power"
    VdrpFlag::Bool
    "`true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power. No effect with `VdrpFlag = true`"
    QVFlag::Bool
    "Priority in the steady-state current limit. `true`: active current. `false`: reactive current"
    PQFlag::Bool
    "`true`: the P-f droop is on"
    FFlag::Bool
    "`true`: energy storage, which can take active power from the network"
    ESFlag::Bool
    "Coupling resistance (pu)"
    Re::Float64
    "Coupling reactance, above zero (pu)"
    XL::Float64
    "Q-V droop gain. With `VdrpFlag = true` it is a virtual impedance (pu)"
    mq::Float64
    "Proportional gain of the voltage controller (pu)"
    kpv::Float64
    "Integral gain of the voltage controller, above zero (pu/s)"
    kiv::Float64
    "P-f droop gain, above zero with `FFlag = true` (pu)"
    mp::Float64
    "Limits of the deviation of the virtual speed, below and above zero (pu)"
    dw_lim::MinMax
    "Proportional gain of the PLL, above zero (pu)"
    kpPLL::Float64
    "Integral gain of the PLL (pu/s)"
    kiPLL::Float64
    "Limits of the frequency deviation of the PLL, below and above zero (pu)"
    dwPLL_lim::MinMax
    "Time constant of the P-f droop (s)"
    Tp::Float64
    "Inertia constant, above zero (s)"
    H::Float64
    "Damping (pu)"
    D1::Float64
    "Transient damping (pu)"
    D2::Float64
    "Corner of the transient damping. At zero, `D2` is a permanent damping (1/s)"
    wD::Float64
    "Current limit in steady state. Zero or less means `1/XL` (pu)"
    ImaxSS::Float64
    "Part of `ImaxSS` for the current with priority. Zero means 1"
    kf::Float64
    "Integral gain of the active current limit, above zero (pu/s)"
    kI::Float64
    "Transient current limit. Zero means no limit (pu)"
    ImaxF::Float64
    "Time constant of the active power measurement filter (s)"
    TPf::Float64
    "Time constant of the reactive power measurement filter (s)"
    TQf::Float64
    "Time constant of the voltage measurement filter. The simulation uses at least 0.001 s (s)"
    TVf::Float64
    "Time constant of the current measurement filter. The simulation uses at least 0.001 s (s)"
    TIf::Float64
    "Factor of the limit of negative active current"
    Ke::Float64
    "Voltage below which the PLL holds its states. Zero or less means never (pu)"
    VPLLfrz::Float64
    "Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    P_ref::Float64
    "Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    V_ref::Float64
    "Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)"
    Q_ref::Float64
    "Rated frequency (Hz). Must equal the system frequency"
    frequency_ref::Float64
    "Base power (MVA) of all per unit values. It is that of the static injection device after they are attached"
    base_power::Float64
    "An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation."
    ext::Dict{String, Any}
    "(**Do not modify.**) The [states](@ref S) of REGFMB1 are:
	Pinv,
	Idinv,
	Iqinv,
	Qinv,
	Vinv,
	ΔP,
	ω_m,
	x_D2,
	δ_IT,
	x_E,
	x_PLL,
	δ_PLL,
	δ_ITmax,
	δ_ITmin"
    states::Vector{Symbol}
    "(**Do not modify.**) REGFMB1 has 14 states"
    n_states::Int
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function REGFMB1(name, wFlag, VdrpFlag, QVFlag, PQFlag, FFlag, ESFlag, Re, XL, mq, kpv, kiv, mp, dw_lim, kpPLL, kiPLL, dwPLL_lim, Tp, H, D1, D2, wD, ImaxSS, kf, kI, ImaxF, TPf, TQf, TVf, TIf, Ke, VPLLfrz, P_ref=1.0, V_ref=1.0, Q_ref=0.0, frequency_ref=DEFAULT_SYSTEM_FREQUENCY, base_power=100.0, ext=Dict{String, Any}(), )
    REGFMB1(name, wFlag, VdrpFlag, QVFlag, PQFlag, FFlag, ESFlag, Re, XL, mq, kpv, kiv, mp, dw_lim, kpPLL, kiPLL, dwPLL_lim, Tp, H, D1, D2, wD, ImaxSS, kf, kI, ImaxF, TPf, TQf, TVf, TIf, Ke, VPLLfrz, P_ref, V_ref, Q_ref, frequency_ref, base_power, ext, [:Pinv, :Idinv, :Iqinv, :Qinv, :Vinv, :ΔP, :ω_m, :x_D2, :δ_IT, :x_E, :x_PLL, :δ_PLL, :δ_ITmax, :δ_ITmin], 14, InfrastructureSystemsInternal(), )
end

function REGFMB1(; name, wFlag, VdrpFlag, QVFlag, PQFlag, FFlag, ESFlag, Re, XL, mq, kpv, kiv, mp, dw_lim, kpPLL, kiPLL, dwPLL_lim, Tp, H, D1, D2, wD, ImaxSS, kf, kI, ImaxF, TPf, TQf, TVf, TIf, Ke, VPLLfrz, P_ref=1.0, V_ref=1.0, Q_ref=0.0, frequency_ref=DEFAULT_SYSTEM_FREQUENCY, base_power=100.0, ext=Dict{String, Any}(), states=[:Pinv, :Idinv, :Iqinv, :Qinv, :Vinv, :ΔP, :ω_m, :x_D2, :δ_IT, :x_E, :x_PLL, :δ_PLL, :δ_ITmax, :δ_ITmin], n_states=14, internal=InfrastructureSystemsInternal(), )
    REGFMB1(name, wFlag, VdrpFlag, QVFlag, PQFlag, FFlag, ESFlag, Re, XL, mq, kpv, kiv, mp, dw_lim, kpPLL, kiPLL, dwPLL_lim, Tp, H, D1, D2, wD, ImaxSS, kf, kI, ImaxF, TPf, TQf, TVf, TIf, Ke, VPLLfrz, P_ref, V_ref, Q_ref, frequency_ref, base_power, ext, states, n_states, internal, )
end

# Constructor for demo purposes; non-functional.
function REGFMB1(::Nothing)
    REGFMB1(;
        name="init",
        wFlag=false,
        VdrpFlag=false,
        QVFlag=false,
        PQFlag=false,
        FFlag=false,
        ESFlag=false,
        Re=0,
        XL=0,
        mq=0,
        kpv=0,
        kiv=0,
        mp=0,
        dw_lim=(min=0.0, max=0.0),
        kpPLL=0,
        kiPLL=0,
        dwPLL_lim=(min=0.0, max=0.0),
        Tp=0,
        H=0,
        D1=0,
        D2=0,
        wD=0,
        ImaxSS=0,
        kf=0,
        kI=0,
        ImaxF=0,
        TPf=0,
        TQf=0,
        TVf=0,
        TIf=0,
        Ke=0,
        VPLLfrz=0,
        P_ref=0,
        V_ref=0,
        Q_ref=0,
        frequency_ref=0,
        base_power=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`REGFMB1`](@ref) `name`."""
get_name(value::REGFMB1) = value.name
"""Get [`REGFMB1`](@ref) `wFlag`."""
get_wFlag(value::REGFMB1) = value.wFlag
"""Get [`REGFMB1`](@ref) `VdrpFlag`."""
get_VdrpFlag(value::REGFMB1) = value.VdrpFlag
"""Get [`REGFMB1`](@ref) `QVFlag`."""
get_QVFlag(value::REGFMB1) = value.QVFlag
"""Get [`REGFMB1`](@ref) `PQFlag`."""
get_PQFlag(value::REGFMB1) = value.PQFlag
"""Get [`REGFMB1`](@ref) `FFlag`."""
get_FFlag(value::REGFMB1) = value.FFlag
"""Get [`REGFMB1`](@ref) `ESFlag`."""
get_ESFlag(value::REGFMB1) = value.ESFlag
"""Get [`REGFMB1`](@ref) `Re`."""
get_Re(value::REGFMB1) = value.Re
"""Get [`REGFMB1`](@ref) `XL`."""
get_XL(value::REGFMB1) = value.XL
"""Get [`REGFMB1`](@ref) `mq`."""
get_mq(value::REGFMB1) = value.mq
"""Get [`REGFMB1`](@ref) `kpv`."""
get_kpv(value::REGFMB1) = value.kpv
"""Get [`REGFMB1`](@ref) `kiv`."""
get_kiv(value::REGFMB1) = value.kiv
"""Get [`REGFMB1`](@ref) `mp`."""
get_mp(value::REGFMB1) = value.mp
"""Get [`REGFMB1`](@ref) `dw_lim`."""
get_dw_lim(value::REGFMB1) = value.dw_lim
"""Get [`REGFMB1`](@ref) `kpPLL`."""
get_kpPLL(value::REGFMB1) = value.kpPLL
"""Get [`REGFMB1`](@ref) `kiPLL`."""
get_kiPLL(value::REGFMB1) = value.kiPLL
"""Get [`REGFMB1`](@ref) `dwPLL_lim`."""
get_dwPLL_lim(value::REGFMB1) = value.dwPLL_lim
"""Get [`REGFMB1`](@ref) `Tp`."""
get_Tp(value::REGFMB1) = value.Tp
"""Get [`REGFMB1`](@ref) `H`."""
get_H(value::REGFMB1) = value.H
"""Get [`REGFMB1`](@ref) `D1`."""
get_D1(value::REGFMB1) = value.D1
"""Get [`REGFMB1`](@ref) `D2`."""
get_D2(value::REGFMB1) = value.D2
"""Get [`REGFMB1`](@ref) `wD`."""
get_wD(value::REGFMB1) = value.wD
"""Get [`REGFMB1`](@ref) `ImaxSS`."""
get_ImaxSS(value::REGFMB1) = value.ImaxSS
"""Get [`REGFMB1`](@ref) `kf`."""
get_kf(value::REGFMB1) = value.kf
"""Get [`REGFMB1`](@ref) `kI`."""
get_kI(value::REGFMB1) = value.kI
"""Get [`REGFMB1`](@ref) `ImaxF`."""
get_ImaxF(value::REGFMB1) = value.ImaxF
"""Get [`REGFMB1`](@ref) `TPf`."""
get_TPf(value::REGFMB1) = value.TPf
"""Get [`REGFMB1`](@ref) `TQf`."""
get_TQf(value::REGFMB1) = value.TQf
"""Get [`REGFMB1`](@ref) `TVf`."""
get_TVf(value::REGFMB1) = value.TVf
"""Get [`REGFMB1`](@ref) `TIf`."""
get_TIf(value::REGFMB1) = value.TIf
"""Get [`REGFMB1`](@ref) `Ke`."""
get_Ke(value::REGFMB1) = value.Ke
"""Get [`REGFMB1`](@ref) `VPLLfrz`."""
get_VPLLfrz(value::REGFMB1) = value.VPLLfrz
"""Get [`REGFMB1`](@ref) `P_ref`."""
get_P_ref(value::REGFMB1) = value.P_ref
"""Get [`REGFMB1`](@ref) `V_ref`."""
get_V_ref(value::REGFMB1) = value.V_ref
"""Get [`REGFMB1`](@ref) `Q_ref`."""
get_Q_ref(value::REGFMB1) = value.Q_ref
"""Get [`REGFMB1`](@ref) `frequency_ref`."""
get_frequency_ref(value::REGFMB1) = value.frequency_ref

_get_base_power(value::REGFMB1) = value.base_power
"""Get [`REGFMB1`](@ref) `ext`."""
get_ext(value::REGFMB1) = value.ext
"""Get [`REGFMB1`](@ref) `states`."""
get_states(value::REGFMB1) = value.states
"""Get [`REGFMB1`](@ref) `n_states`."""
get_n_states(value::REGFMB1) = value.n_states
"""Get [`REGFMB1`](@ref) `internal`."""
get_internal(value::REGFMB1) = value.internal

"""Set [`REGFMB1`](@ref) `wFlag`."""
set_wFlag!(value::REGFMB1, val) = value.wFlag = val
"""Set [`REGFMB1`](@ref) `VdrpFlag`."""
set_VdrpFlag!(value::REGFMB1, val) = value.VdrpFlag = val
"""Set [`REGFMB1`](@ref) `QVFlag`."""
set_QVFlag!(value::REGFMB1, val) = value.QVFlag = val
"""Set [`REGFMB1`](@ref) `PQFlag`."""
set_PQFlag!(value::REGFMB1, val) = value.PQFlag = val
"""Set [`REGFMB1`](@ref) `FFlag`."""
set_FFlag!(value::REGFMB1, val) = value.FFlag = val
"""Set [`REGFMB1`](@ref) `ESFlag`."""
set_ESFlag!(value::REGFMB1, val) = value.ESFlag = val
"""Set [`REGFMB1`](@ref) `Re`."""
set_Re!(value::REGFMB1, val) = value.Re = val
"""Set [`REGFMB1`](@ref) `XL`."""
set_XL!(value::REGFMB1, val) = value.XL = val
"""Set [`REGFMB1`](@ref) `mq`."""
set_mq!(value::REGFMB1, val) = value.mq = val
"""Set [`REGFMB1`](@ref) `kpv`."""
set_kpv!(value::REGFMB1, val) = value.kpv = val
"""Set [`REGFMB1`](@ref) `kiv`."""
set_kiv!(value::REGFMB1, val) = value.kiv = val
"""Set [`REGFMB1`](@ref) `mp`."""
set_mp!(value::REGFMB1, val) = value.mp = val
"""Set [`REGFMB1`](@ref) `dw_lim`."""
set_dw_lim!(value::REGFMB1, val) = value.dw_lim = val
"""Set [`REGFMB1`](@ref) `kpPLL`."""
set_kpPLL!(value::REGFMB1, val) = value.kpPLL = val
"""Set [`REGFMB1`](@ref) `kiPLL`."""
set_kiPLL!(value::REGFMB1, val) = value.kiPLL = val
"""Set [`REGFMB1`](@ref) `dwPLL_lim`."""
set_dwPLL_lim!(value::REGFMB1, val) = value.dwPLL_lim = val
"""Set [`REGFMB1`](@ref) `Tp`."""
set_Tp!(value::REGFMB1, val) = value.Tp = val
"""Set [`REGFMB1`](@ref) `H`."""
set_H!(value::REGFMB1, val) = value.H = val
"""Set [`REGFMB1`](@ref) `D1`."""
set_D1!(value::REGFMB1, val) = value.D1 = val
"""Set [`REGFMB1`](@ref) `D2`."""
set_D2!(value::REGFMB1, val) = value.D2 = val
"""Set [`REGFMB1`](@ref) `wD`."""
set_wD!(value::REGFMB1, val) = value.wD = val
"""Set [`REGFMB1`](@ref) `ImaxSS`."""
set_ImaxSS!(value::REGFMB1, val) = value.ImaxSS = val
"""Set [`REGFMB1`](@ref) `kf`."""
set_kf!(value::REGFMB1, val) = value.kf = val
"""Set [`REGFMB1`](@ref) `kI`."""
set_kI!(value::REGFMB1, val) = value.kI = val
"""Set [`REGFMB1`](@ref) `ImaxF`."""
set_ImaxF!(value::REGFMB1, val) = value.ImaxF = val
"""Set [`REGFMB1`](@ref) `TPf`."""
set_TPf!(value::REGFMB1, val) = value.TPf = val
"""Set [`REGFMB1`](@ref) `TQf`."""
set_TQf!(value::REGFMB1, val) = value.TQf = val
"""Set [`REGFMB1`](@ref) `TVf`."""
set_TVf!(value::REGFMB1, val) = value.TVf = val
"""Set [`REGFMB1`](@ref) `TIf`."""
set_TIf!(value::REGFMB1, val) = value.TIf = val
"""Set [`REGFMB1`](@ref) `Ke`."""
set_Ke!(value::REGFMB1, val) = value.Ke = val
"""Set [`REGFMB1`](@ref) `VPLLfrz`."""
set_VPLLfrz!(value::REGFMB1, val) = value.VPLLfrz = val
"""Set [`REGFMB1`](@ref) `P_ref`."""
set_P_ref!(value::REGFMB1, val) = value.P_ref = val
"""Set [`REGFMB1`](@ref) `V_ref`."""
set_V_ref!(value::REGFMB1, val) = value.V_ref = val
"""Set [`REGFMB1`](@ref) `Q_ref`."""
set_Q_ref!(value::REGFMB1, val) = value.Q_ref = val
"""Set [`REGFMB1`](@ref) `frequency_ref`."""
set_frequency_ref!(value::REGFMB1, val) = value.frequency_ref = val
"""Set [`REGFMB1`](@ref) `ext`."""
set_ext!(value::REGFMB1, val) = value.ext = val



function from_openapi(po::PD.REGFMB1, refs::OpenAPIRefs)
    return REGFMB1(;
        name = _wire_required(po.name, "REGFMB1", "name"),
        wFlag = _wire_required(po.wflag, "REGFMB1", "wFlag"),
        VdrpFlag = _wire_required(po.vdrpflag, "REGFMB1", "VdrpFlag"),
        QVFlag = _wire_required(po.qvflag, "REGFMB1", "QVFlag"),
        PQFlag = _wire_required(po.pqflag, "REGFMB1", "PQFlag"),
        FFlag = _wire_required(po.fflag, "REGFMB1", "FFlag"),
        ESFlag = _wire_required(po.esflag, "REGFMB1", "ESFlag"),
        Re = _wire_required(po.re, "REGFMB1", "Re"),
        XL = _wire_required(po.xl, "REGFMB1", "XL"),
        mq = _wire_required(po.mq, "REGFMB1", "mq"),
        kpv = _wire_required(po.kpv, "REGFMB1", "kpv"),
        kiv = _wire_required(po.kiv, "REGFMB1", "kiv"),
        mp = _wire_required(po.mp, "REGFMB1", "mp"),
        dw_lim = _or_default(po.dw_lim, nothing),
        kpPLL = _wire_required(po.kppll, "REGFMB1", "kpPLL"),
        kiPLL = _wire_required(po.kipll, "REGFMB1", "kiPLL"),
        dwPLL_lim = _or_default(po.dwpll_lim, nothing),
        Tp = _wire_required(po.tp, "REGFMB1", "Tp"),
        H = _wire_required(po.h, "REGFMB1", "H"),
        D1 = _wire_required(po.d1, "REGFMB1", "D1"),
        D2 = _wire_required(po.d2, "REGFMB1", "D2"),
        wD = _wire_required(po.wd, "REGFMB1", "wD"),
        ImaxSS = _wire_required(po.imaxss, "REGFMB1", "ImaxSS"),
        kf = _wire_required(po.kf, "REGFMB1", "kf"),
        kI = _wire_required(po.ki, "REGFMB1", "kI"),
        ImaxF = _wire_required(po.imaxf, "REGFMB1", "ImaxF"),
        TPf = _wire_required(po.tpf, "REGFMB1", "TPf"),
        TQf = _wire_required(po.tqf, "REGFMB1", "TQf"),
        TVf = _wire_required(po.tvf, "REGFMB1", "TVf"),
        TIf = _wire_required(po.tif, "REGFMB1", "TIf"),
        Ke = _wire_required(po.ke, "REGFMB1", "Ke"),
        VPLLfrz = _wire_required(po.vpllfrz, "REGFMB1", "VPLLfrz"),
        P_ref = _or_default(po.p_ref, 1.0),
        V_ref = _or_default(po.v_ref, 1.0),
        Q_ref = _or_default(po.q_ref, 0.0),
        frequency_ref = _or_default(po.frequency_ref, DEFAULT_SYSTEM_FREQUENCY),
        base_power = _or_default(po.base_power, 100.0),
    )
end

function to_openapi(value::REGFMB1, refs::OpenAPIRefs)
    return PD.REGFMB1(;
        id = component_id(refs, value),
        name = get_name(value),
        wflag = get_wFlag(value),
        vdrpflag = get_VdrpFlag(value),
        qvflag = get_QVFlag(value),
        pqflag = get_PQFlag(value),
        fflag = get_FFlag(value),
        esflag = get_ESFlag(value),
        re = get_Re(value),
        xl = get_XL(value),
        mq = get_mq(value),
        kpv = get_kpv(value),
        kiv = get_kiv(value),
        mp = get_mp(value),
        dw_lim = _minmax_po(get_dw_lim(value)),
        kppll = get_kpPLL(value),
        kipll = get_kiPLL(value),
        dwpll_lim = _minmax_po(get_dwPLL_lim(value)),
        tp = get_Tp(value),
        h = get_H(value),
        d1 = get_D1(value),
        d2 = get_D2(value),
        wd = get_wD(value),
        imaxss = get_ImaxSS(value),
        kf = get_kf(value),
        ki = get_kI(value),
        imaxf = get_ImaxF(value),
        tpf = get_TPf(value),
        tqf = get_TQf(value),
        tvf = get_TVf(value),
        tif = get_TIf(value),
        ke = get_Ke(value),
        vpllfrz = get_VPLLfrz(value),
        p_ref = get_P_ref(value),
        v_ref = get_V_ref(value),
        q_ref = get_Q_ref(value),
        frequency_ref = get_frequency_ref(value),
        base_power = _get_base_power(value),
    )
end
