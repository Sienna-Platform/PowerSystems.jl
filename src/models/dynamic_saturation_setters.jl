# Setters of the saturation data. The generated setters would keep the old `saturation_coeffs`.

for (types, fields, get_coeffs) in (
    (
        (
            ESDC1A,
            ESDC2A,
            IEEET1,
            ESAC1A,
            EXAC1A,
            EXAC1,
            EXAC2,
            ESAC6A,
            ESAC8B,
            EXPIC1,
            ESAC7C,
            REXS,
        ),
        (:E_sat, :Se),
        get_avr_saturation,
    ),
    ((GENTPJ,), (:Se,), get_quadratic_saturation),
    ((GENQEC,), (:sat_flag, :Se), get_genqec_saturation),
)
    for type in types, (k, field) in enumerate(fields)
        setter = Symbol(:set_, field, :!)
        @eval begin
            """Set [`$($type)`](@ref) `$($(QuoteNode(field)))` and update the saturation coefficients."""
            function $setter(value::$type, val)
                new_val = convert(fieldtype($type, $(QuoteNode(field))), val)
                data = Base.setindex(getfield.(Ref(value), $fields), new_val, $k)
                # Inconsistent data gives an error here, before a change
                value.saturation_coeffs = $get_coeffs(data...)
                value.$field = new_val
                return val
            end
        end
    end
end

for (type, get_coeffs) in (
    (RoundRotorQuadratic, get_quadratic_saturation),
    (RoundRotorExponential, get_exponential_saturation),
    (SalientPoleQuadratic, get_quadratic_saturation),
    (SalientPoleExponential, get_exponential_saturation),
)
    base_type = fieldtype(type, :base_machine)
    @eval begin
        """Set `Se` of a [`$($type)`](@ref) and update the saturation coefficients."""
        function set_Se!(value::$type, val)
            new_val = convert(Tuple{Float64, Float64}, val)
            value.saturation_coeffs = $get_coeffs(new_val)
            set_Se!(value.base_machine, new_val)
            return val
        end

        """Set the base machine of a [`$($type)`](@ref) and update the saturation coefficients."""
        function set_base_machine!(value::$type, val::$base_type)
            value.saturation_coeffs = $get_coeffs(get_Se(val))
            value.base_machine = val
            return val
        end
    end
end
