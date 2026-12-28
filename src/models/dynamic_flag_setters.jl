# Setters of the fields that select the states. The generated setters would keep the old states.

for (type, fields, get_new_states) in (
    (DEGOV1, (:droop_flag,), x -> get_degov1_states(x.droop_flag)),
    (HYG3, (:PID_Flag,), x -> get_HYG3_states(x.PID_Flag)),
    (RECurrentControlB, (:Q_Flag,), x -> (get_REControlB_states(x.Q_Flag), 2)),
    (RECurrentControlD, (:Q_Flag,), x -> get_RECurrentControlD_states(x.Q_Flag)),
    (
        ActiveRenewableControllerAB,
        (:Freq_Flag, :Plant_Flag),
        x -> get_activeRETypeAB_states(x.Freq_Flag, x.Plant_Flag),
    ),
    (
        ReactiveRenewableControllerAB,
        (:Ref_Flag, :PF_Flag, :V_Flag, :Plant_Flag),
        x -> get_reactiveRETypeAB_states(x.Ref_Flag, x.PF_Flag, x.V_Flag, x.Plant_Flag),
    ),
    (
        ActiveRenewableControllerAD,
        (:dP_lim, :Plant_Flag, :Freq_Flag),
        x -> get_activeRETypeAD_states(x.dP_lim, x.Plant_Flag, x.Freq_Flag),
    ),
    (
        ReactiveRenewableControllerAD,
        (:PF_Flag, :V_Flag, :Plant_Flag, :Ref_Flag),
        x -> get_reactiveRETypeAD_states(x.PF_Flag, x.V_Flag, x.Plant_Flag, x.Ref_Flag),
    ),
    (
        RenewableEnergyConverterTypeC,
        (:Rrpwr, :Iqr_lims),
        x -> get_RenewableEnergyConverterTypeC_states(x.Rrpwr, x.Iqr_lims),
    ),
    (
        GridFormingVoltageControllerA,
        (:VFlag,),
        x -> get_GridFormingVoltageControllerA_states(x.VFlag),
    ),
    (
        ActiveOuterBESSController,
        (:FL_P, :K_d, :dP_lim),
        x -> get_activeBESS_states(x.FL_P, x.K_d, x.dP_lim),
    ),
    (ReactiveOuterBESSController, (:FL_Q,), x -> get_reactiveBESS_states(x.FL_Q)),
    (
        AggregateDistributedGenerationA,
        (:Freq_Flag,),
        x -> get_AggregateDistributedGenerationA_states(x.Freq_Flag),
    ),
    (GenericDER, (:Qref_Flag,), x -> get_GenericDER_states(x.Qref_Flag)),
)
    for field in fields
        setter = Symbol(:set_, field, :!)
        @eval begin
            """Set [`$($type)`](@ref) `$($(QuoteNode(field)))` and update the states."""
            function $setter(value::$type, val)
                value.$field = val
                value.states, value.n_states = $get_new_states(value)
                return val
            end
        end
    end
end

"""Set `thetap` (degrees) and `thetap_rad` of an exciter with a compound source."""
function set_thetap!(value::Union{ESST3A, ESST4B, ESST4C, ESAC7C}, val)
    value.thetap = val
    value.thetap_rad = deg2rad(val)
    return val
end
