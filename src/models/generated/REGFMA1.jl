#=
This file is auto-generated. Do not edit.
=#

#! format: off

"""
    mutable struct REGFMA1 <: DynamicInjection
        name::String
        TPf::Float64
        TQf::Float64
        TVf::Float64
        XL::Float64
        ImaxF::Float64
        E_lim::MinMax
        P_lim::MinMax
        Q_lim::MinMax
        mp::Float64
        mq::Float64
        kpv::Float64
        kiv::Float64
        kppmax::Float64
        kipmax::Float64
        kpqmax::Float64
        kiqmax::Float64
        VFlag::Bool
        QVFlag::Bool
        Re::Float64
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

WECC generic model of a grid-forming inverter with droop control (REGFM_A1), PNNL-35110: a voltage source behind a reactance, with P-f and Q-V droop, power limits and a transient current limit. Positive sequence only. <https://www.osti.gov/servlets/purl/2229442>

# Arguments
- `name::String`: Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name
- `TPf::Float64`: Time constant of the active power measurement filter (s), validation range: `(0, nothing)`
- `TQf::Float64`: Time constant of the reactive power measurement filter (s), validation range: `(0, nothing)`
- `TVf::Float64`: Time constant of the voltage measurement filter (s), validation range: `(0, nothing)`
- `XL::Float64`: Coupling reactance, above zero (pu), validation range: `(0, nothing)`
- `ImaxF::Float64`: Maximum transient output current. Zero means no limit (pu), validation range: `(0, nothing)`
- `E_lim::MinMax`: Limits of the internal voltage `(Emin, Emax)` (pu)
- `P_lim::MinMax`: Active power limits `(Pmin, Pmax)`. `Pmin` is negative for storage (pu)
- `Q_lim::MinMax`: Reactive power limits `(Qmin, Qmax)` (pu)
- `mp::Float64`: P-f droop gain (pu), validation range: `(0, nothing)`
- `mq::Float64`: Q-V droop gain (pu), validation range: `(0, nothing)`
- `kpv::Float64`: Proportional gain of the voltage controller (pu), validation range: `(0, nothing)`
- `kiv::Float64`: Integral gain of the voltage controller, above zero (pu/s), validation range: `(0, nothing)`
- `kppmax::Float64`: Proportional gain of the active power limit controllers (pu), validation range: `(0, nothing)`
- `kipmax::Float64`: Integral gain of the active power limit controllers (pu/s), validation range: `(0, nothing)`
- `kpqmax::Float64`: Proportional gain of the reactive power limit controllers. Its usual value depends on `VFlag` (pu), validation range: `(0, nothing)`
- `kiqmax::Float64`: Integral gain of the reactive power limit controllers. Its usual value depends on `VFlag` (pu/s), validation range: `(0, nothing)`
- `VFlag::Bool`: `true`: control the terminal voltage. `false`: the droop sets the internal voltage
- `QVFlag::Bool`: `true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power
- `Re::Float64`: (default: `0.0`) Coupling resistance (pu), validation range: `(0, nothing)`
- `P_ref::Float64`: (default: `1.0`) Active power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `V_ref::Float64`: (default: `1.0`) Voltage reference, set by the initialization of PowerSimulationsDynamics.jl (pu), validation range: `(0, nothing)`
- `Q_ref::Float64`: (default: `0.0`) Reactive power reference, set by the initialization of PowerSimulationsDynamics.jl (pu)
- `frequency_ref::Float64`: (default: `DEFAULT_SYSTEM_FREQUENCY`) Rated frequency (Hz). Must equal the system frequency, validation range: `(0, nothing)`
- `base_power::Float64`: (default: `100.0`) Base power (MVA) of all per unit values. It is that of the static injection device after they are attached
- `ext::Dict{String, Any}`: (default: `Dict{String, Any}()`) An [*ext*ra dictionary](@ref additional_fields) for users to add metadata that are not used in simulation.
- `states::Vector{Symbol}`: (**Do not modify.**) The [states](@ref S) of REGFMA1 depend on `VFlag`
- `n_states::Int`: (**Do not modify.**) The number of states of REGFMA1 depends on `VFlag`
- `internal::InfrastructureSystemsInternal`: (**Do not modify.**) PowerSystems.jl internal reference
"""
mutable struct REGFMA1 <: DynamicInjection
    "Name of the component. Components of the same type (e.g., `PowerLoad`) must have unique names, but components of different types (e.g., `PowerLoad` and `ACBus`) can have the same name"
    name::String
    "Time constant of the active power measurement filter (s)"
    TPf::Float64
    "Time constant of the reactive power measurement filter (s)"
    TQf::Float64
    "Time constant of the voltage measurement filter (s)"
    TVf::Float64
    "Coupling reactance, above zero (pu)"
    XL::Float64
    "Maximum transient output current. Zero means no limit (pu)"
    ImaxF::Float64
    "Limits of the internal voltage `(Emin, Emax)` (pu)"
    E_lim::MinMax
    "Active power limits `(Pmin, Pmax)`. `Pmin` is negative for storage (pu)"
    P_lim::MinMax
    "Reactive power limits `(Qmin, Qmax)` (pu)"
    Q_lim::MinMax
    "P-f droop gain (pu)"
    mp::Float64
    "Q-V droop gain (pu)"
    mq::Float64
    "Proportional gain of the voltage controller (pu)"
    kpv::Float64
    "Integral gain of the voltage controller, above zero (pu/s)"
    kiv::Float64
    "Proportional gain of the active power limit controllers (pu)"
    kppmax::Float64
    "Integral gain of the active power limit controllers (pu/s)"
    kipmax::Float64
    "Proportional gain of the reactive power limit controllers. Its usual value depends on `VFlag` (pu)"
    kpqmax::Float64
    "Integral gain of the reactive power limit controllers. Its usual value depends on `VFlag` (pu/s)"
    kiqmax::Float64
    "`true`: control the terminal voltage. `false`: the droop sets the internal voltage"
    VFlag::Bool
    "`true`: the plant control moves `V_ref`, and `Q_ref` starts at zero. `false`: it moves `Q_ref`, which starts at the reactive power"
    QVFlag::Bool
    "Coupling resistance (pu)"
    Re::Float64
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
    "(**Do not modify.**) The [states](@ref S) of REGFMA1 depend on `VFlag`"
    states::Vector{Symbol}
    "(**Do not modify.**) The number of states of REGFMA1 depends on `VFlag`"
    n_states::Int
    "(**Do not modify.**) PowerSystems.jl internal reference"
    internal::InfrastructureSystemsInternal
end

function REGFMA1(name, TPf, TQf, TVf, XL, ImaxF, E_lim, P_lim, Q_lim, mp, mq, kpv, kiv, kppmax, kipmax, kpqmax, kiqmax, VFlag, QVFlag, Re=0.0, P_ref=1.0, V_ref=1.0, Q_ref=0.0, frequency_ref=DEFAULT_SYSTEM_FREQUENCY, base_power=100.0, ext=Dict{String, Any}(), )
    REGFMA1(name, TPf, TQf, TVf, XL, ImaxF, E_lim, P_lim, Q_lim, mp, mq, kpv, kiv, kppmax, kipmax, kpqmax, kiqmax, VFlag, QVFlag, Re, P_ref, V_ref, Q_ref, frequency_ref, base_power, ext, PowerSystems.get_REGFMA1_states(VFlag)[1], PowerSystems.get_REGFMA1_states(VFlag)[2], InfrastructureSystemsInternal(), )
end

function REGFMA1(; name, TPf, TQf, TVf, XL, ImaxF, E_lim, P_lim, Q_lim, mp, mq, kpv, kiv, kppmax, kipmax, kpqmax, kiqmax, VFlag, QVFlag, Re=0.0, P_ref=1.0, V_ref=1.0, Q_ref=0.0, frequency_ref=DEFAULT_SYSTEM_FREQUENCY, base_power=100.0, ext=Dict{String, Any}(), states=PowerSystems.get_REGFMA1_states(VFlag)[1], n_states=PowerSystems.get_REGFMA1_states(VFlag)[2], internal=InfrastructureSystemsInternal(), )
    REGFMA1(name, TPf, TQf, TVf, XL, ImaxF, E_lim, P_lim, Q_lim, mp, mq, kpv, kiv, kppmax, kipmax, kpqmax, kiqmax, VFlag, QVFlag, Re, P_ref, V_ref, Q_ref, frequency_ref, base_power, ext, states, n_states, internal, )
end

# Constructor for demo purposes; non-functional.
function REGFMA1(::Nothing)
    REGFMA1(;
        name="init",
        TPf=0,
        TQf=0,
        TVf=0,
        XL=0,
        ImaxF=0,
        E_lim=(min=0.0, max=0.0),
        P_lim=(min=0.0, max=0.0),
        Q_lim=(min=0.0, max=0.0),
        mp=0,
        mq=0,
        kpv=0,
        kiv=0,
        kppmax=0,
        kipmax=0,
        kpqmax=0,
        kiqmax=0,
        VFlag=false,
        QVFlag=false,
        Re=0,
        P_ref=0,
        V_ref=0,
        Q_ref=0,
        frequency_ref=0,
        base_power=0,
        ext=Dict{String, Any}(),
    )
end

"""Get [`REGFMA1`](@ref) `name`."""
get_name(value::REGFMA1) = value.name
"""Get [`REGFMA1`](@ref) `TPf`."""
get_TPf(value::REGFMA1) = value.TPf
"""Get [`REGFMA1`](@ref) `TQf`."""
get_TQf(value::REGFMA1) = value.TQf
"""Get [`REGFMA1`](@ref) `TVf`."""
get_TVf(value::REGFMA1) = value.TVf
"""Get [`REGFMA1`](@ref) `XL`."""
get_XL(value::REGFMA1) = value.XL
"""Get [`REGFMA1`](@ref) `ImaxF`."""
get_ImaxF(value::REGFMA1) = value.ImaxF
"""Get [`REGFMA1`](@ref) `E_lim`."""
get_E_lim(value::REGFMA1) = value.E_lim
"""Get [`REGFMA1`](@ref) `P_lim`."""
get_P_lim(value::REGFMA1) = value.P_lim
"""Get [`REGFMA1`](@ref) `Q_lim`."""
get_Q_lim(value::REGFMA1) = value.Q_lim
"""Get [`REGFMA1`](@ref) `mp`."""
get_mp(value::REGFMA1) = value.mp
"""Get [`REGFMA1`](@ref) `mq`."""
get_mq(value::REGFMA1) = value.mq
"""Get [`REGFMA1`](@ref) `kpv`."""
get_kpv(value::REGFMA1) = value.kpv
"""Get [`REGFMA1`](@ref) `kiv`."""
get_kiv(value::REGFMA1) = value.kiv
"""Get [`REGFMA1`](@ref) `kppmax`."""
get_kppmax(value::REGFMA1) = value.kppmax
"""Get [`REGFMA1`](@ref) `kipmax`."""
get_kipmax(value::REGFMA1) = value.kipmax
"""Get [`REGFMA1`](@ref) `kpqmax`."""
get_kpqmax(value::REGFMA1) = value.kpqmax
"""Get [`REGFMA1`](@ref) `kiqmax`."""
get_kiqmax(value::REGFMA1) = value.kiqmax
"""Get [`REGFMA1`](@ref) `VFlag`."""
get_VFlag(value::REGFMA1) = value.VFlag
"""Get [`REGFMA1`](@ref) `QVFlag`."""
get_QVFlag(value::REGFMA1) = value.QVFlag
"""Get [`REGFMA1`](@ref) `Re`."""
get_Re(value::REGFMA1) = value.Re
"""Get [`REGFMA1`](@ref) `P_ref`."""
get_P_ref(value::REGFMA1) = value.P_ref
"""Get [`REGFMA1`](@ref) `V_ref`."""
get_V_ref(value::REGFMA1) = value.V_ref
"""Get [`REGFMA1`](@ref) `Q_ref`."""
get_Q_ref(value::REGFMA1) = value.Q_ref
"""Get [`REGFMA1`](@ref) `frequency_ref`."""
get_frequency_ref(value::REGFMA1) = value.frequency_ref

_get_base_power(value::REGFMA1) = value.base_power
"""Get [`REGFMA1`](@ref) `ext`."""
get_ext(value::REGFMA1) = value.ext
"""Get [`REGFMA1`](@ref) `states`."""
get_states(value::REGFMA1) = value.states
"""Get [`REGFMA1`](@ref) `n_states`."""
get_n_states(value::REGFMA1) = value.n_states
"""Get [`REGFMA1`](@ref) `internal`."""
get_internal(value::REGFMA1) = value.internal

"""Set [`REGFMA1`](@ref) `TPf`."""
set_TPf!(value::REGFMA1, val) = value.TPf = val
"""Set [`REGFMA1`](@ref) `TQf`."""
set_TQf!(value::REGFMA1, val) = value.TQf = val
"""Set [`REGFMA1`](@ref) `TVf`."""
set_TVf!(value::REGFMA1, val) = value.TVf = val
"""Set [`REGFMA1`](@ref) `XL`."""
set_XL!(value::REGFMA1, val) = value.XL = val
"""Set [`REGFMA1`](@ref) `ImaxF`."""
set_ImaxF!(value::REGFMA1, val) = value.ImaxF = val
"""Set [`REGFMA1`](@ref) `E_lim`."""
set_E_lim!(value::REGFMA1, val) = value.E_lim = val
"""Set [`REGFMA1`](@ref) `P_lim`."""
set_P_lim!(value::REGFMA1, val) = value.P_lim = val
"""Set [`REGFMA1`](@ref) `Q_lim`."""
set_Q_lim!(value::REGFMA1, val) = value.Q_lim = val
"""Set [`REGFMA1`](@ref) `mp`."""
set_mp!(value::REGFMA1, val) = value.mp = val
"""Set [`REGFMA1`](@ref) `mq`."""
set_mq!(value::REGFMA1, val) = value.mq = val
"""Set [`REGFMA1`](@ref) `kpv`."""
set_kpv!(value::REGFMA1, val) = value.kpv = val
"""Set [`REGFMA1`](@ref) `kiv`."""
set_kiv!(value::REGFMA1, val) = value.kiv = val
"""Set [`REGFMA1`](@ref) `kppmax`."""
set_kppmax!(value::REGFMA1, val) = value.kppmax = val
"""Set [`REGFMA1`](@ref) `kipmax`."""
set_kipmax!(value::REGFMA1, val) = value.kipmax = val
"""Set [`REGFMA1`](@ref) `kpqmax`."""
set_kpqmax!(value::REGFMA1, val) = value.kpqmax = val
"""Set [`REGFMA1`](@ref) `kiqmax`."""
set_kiqmax!(value::REGFMA1, val) = value.kiqmax = val
"""Set [`REGFMA1`](@ref) `QVFlag`."""
set_QVFlag!(value::REGFMA1, val) = value.QVFlag = val
"""Set [`REGFMA1`](@ref) `Re`."""
set_Re!(value::REGFMA1, val) = value.Re = val
"""Set [`REGFMA1`](@ref) `P_ref`."""
set_P_ref!(value::REGFMA1, val) = value.P_ref = val
"""Set [`REGFMA1`](@ref) `V_ref`."""
set_V_ref!(value::REGFMA1, val) = value.V_ref = val
"""Set [`REGFMA1`](@ref) `Q_ref`."""
set_Q_ref!(value::REGFMA1, val) = value.Q_ref = val
"""Set [`REGFMA1`](@ref) `frequency_ref`."""
set_frequency_ref!(value::REGFMA1, val) = value.frequency_ref = val
"""Set [`REGFMA1`](@ref) `ext`."""
set_ext!(value::REGFMA1, val) = value.ext = val



function from_openapi(po::PD.REGFMA1, refs::OpenAPIRefs)
    return REGFMA1(;
        name = _wire_required(po.name, "REGFMA1", "name"),
        TPf = _wire_required(po.tpf, "REGFMA1", "TPf"),
        TQf = _wire_required(po.tqf, "REGFMA1", "TQf"),
        TVf = _wire_required(po.tvf, "REGFMA1", "TVf"),
        XL = _wire_required(po.xl, "REGFMA1", "XL"),
        ImaxF = _wire_required(po.imaxf, "REGFMA1", "ImaxF"),
        E_lim = _or_default(po.e_lim, nothing),
        P_lim = _or_default(po.p_lim, nothing),
        Q_lim = _or_default(po.q_lim, nothing),
        mp = _wire_required(po.mp, "REGFMA1", "mp"),
        mq = _wire_required(po.mq, "REGFMA1", "mq"),
        kpv = _wire_required(po.kpv, "REGFMA1", "kpv"),
        kiv = _wire_required(po.kiv, "REGFMA1", "kiv"),
        kppmax = _wire_required(po.kppmax, "REGFMA1", "kppmax"),
        kipmax = _wire_required(po.kipmax, "REGFMA1", "kipmax"),
        kpqmax = _wire_required(po.kpqmax, "REGFMA1", "kpqmax"),
        kiqmax = _wire_required(po.kiqmax, "REGFMA1", "kiqmax"),
        VFlag = _wire_required(po.vflag, "REGFMA1", "VFlag"),
        QVFlag = _wire_required(po.qvflag, "REGFMA1", "QVFlag"),
        Re = _or_default(po.re, 0.0),
        P_ref = _or_default(po.p_ref, 1.0),
        V_ref = _or_default(po.v_ref, 1.0),
        Q_ref = _or_default(po.q_ref, 0.0),
        frequency_ref = _or_default(po.frequency_ref, DEFAULT_SYSTEM_FREQUENCY),
        base_power = _or_default(po.base_power, 100.0),
    )
end

function to_openapi(value::REGFMA1, refs::OpenAPIRefs)
    return PD.REGFMA1(;
        id = component_id(refs, value),
        name = get_name(value),
        tpf = get_TPf(value),
        tqf = get_TQf(value),
        tvf = get_TVf(value),
        xl = get_XL(value),
        imaxf = get_ImaxF(value),
        e_lim = _minmax_po(get_E_lim(value)),
        p_lim = _minmax_po(get_P_lim(value)),
        q_lim = _minmax_po(get_Q_lim(value)),
        mp = get_mp(value),
        mq = get_mq(value),
        kpv = get_kpv(value),
        kiv = get_kiv(value),
        kppmax = get_kppmax(value),
        kipmax = get_kipmax(value),
        kpqmax = get_kpqmax(value),
        kiqmax = get_kiqmax(value),
        vflag = get_VFlag(value),
        qvflag = get_QVFlag(value),
        re = get_Re(value),
        p_ref = get_P_ref(value),
        v_ref = get_V_ref(value),
        q_ref = get_Q_ref(value),
        frequency_ref = get_frequency_ref(value),
        base_power = _get_base_power(value),
    )
end
