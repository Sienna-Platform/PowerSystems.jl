# Two concrete types under an abstract `U` can share a name. Only a label with that name is
# ambiguous, so the error happens only when the labels ask for it.
function _component_ids_by_name(sys::System, ::Type{U}) where {U <: Component}
    ids = Dict{String, Int}()
    duplicates = Set{String}()
    for c in get_components(U, sys)
        name = get_name(c)
        if haskey(ids, name)
            push!(duplicates, name)
        end
        ids[name] = IS.get_id(c)
    end
    return (ids, duplicates)
end

function _check_unambiguous(::Type{U}, labels::Vector{String}, duplicates) where {U}
    ambiguous = String[]
    for label in labels
        if label in duplicates
            push!(ambiguous, label)
        end
    end
    if !isempty(ambiguous)
        error(
            "$U: component names $ambiguous belong to more than one component type under $U",
        )
    end
    return
end

const _MAX_LISTED_LABELS = 10

function _label_list(labels::Vector{String})
    shown = join(repr.(first(labels, _MAX_LISTED_LABELS)), ", ")
    if length(labels) > _MAX_LISTED_LABELS
        return "$shown, and $(length(labels) - _MAX_LISTED_LABELS) more"
    end
    return shown
end

"""
Resolve component names to component ids and component names. Throw an `ArgumentError` that
lists the unmatched labels if a label matches no component of type `U`. A type whose labels
are not component names needs its own method that returns no ids.
"""
function IS.resolve_ids_and_names(
    sys::System,
    ::Type{U},
    labels::Vector{String},
) where {U <: Component}
    (ids, duplicates) = _component_ids_by_name(sys, U)
    _check_unambiguous(U, labels, duplicates)
    unresolved = String[]
    for label in labels
        if !haskey(ids, label)
            push!(unresolved, label)
        end
    end
    if !isempty(unresolved)
        throw(
            ArgumentError(
                "$U: labels match no component name: $(_label_list(unresolved))",
            ),
        )
    end
    resolved = Vector{Int}(undef, length(labels))
    for (i, label) in enumerate(labels)
        resolved[i] = ids[label]
    end
    return (resolved, labels)
end

"""
Resolve bus labels to bus ids and bus names. A bus label can be a bus number or a bus name. The method returns bus names. Throw an `ArgumentError` if a label
matches no bus of type `U`. Throw an error if a bus number or a bus name is not unique.
"""
function IS.resolve_ids_and_names(
    sys::System,
    ::Type{U},
    labels::Vector{String},
) where {U <: Bus}
    by_number = Dict{String, Bus}()
    by_name = Dict{String, Bus}()
    for bus in get_components(U, sys)
        number = string(get_number(bus))
        name = get_name(bus)
        if haskey(by_number, number)
            error(
                "Duplicate bus number $number under $U in the system (type $(typeof(bus)))",
            )
        end
        if haskey(by_name, name)
            error(
                "Duplicate bus name \"$name\" under $U in the system (type $(typeof(bus)))",
            )
        end
        by_number[number] = bus
        by_name[name] = bus
    end
    for (key, bus) in by_number
        if haskey(by_name, key) && by_name[key] !== bus
            error(
                "Bus label \"$key\" is the number of bus \"$(get_name(bus))\" and the name of another bus",
            )
        end
    end
    unresolved = String[]
    for label in labels
        if !haskey(by_number, label) && !haskey(by_name, label)
            push!(unresolved, label)
        end
    end
    if !isempty(unresolved)
        throw(
            ArgumentError(
                "$U: bus labels $unresolved match no bus number or bus name",
            ),
        )
    end
    ids = Vector{Int}(undef, length(labels))
    names = Vector{String}(undef, length(labels))
    for (i, label) in enumerate(labels)
        if haskey(by_number, label)
            bus = by_number[label]
        else
            bus = by_name[label]
        end
        ids[i] = IS.get_id(bus)
        names[i] = get_name(bus)
    end
    return (ids, names)
end

"""
Return no ids and the labels: service labels do not resolve to ids.
"""
function IS.resolve_ids_and_names(
    ::System,
    ::Type{<:Service},
    labels::Vector{String},
)
    return (Int[], labels)
end

"""
Return no ids and the labels: system labels do not resolve to ids.
"""
function IS.resolve_ids_and_names(
    ::System,
    ::Type{System},
    labels::Vector{String},
)
    return (Int[], labels)
end

"""
Return no ids and the labels: the labels of a three-winding transformer axis name windings
(`<name>_winding_<n>`) or parallel groups, not components.
"""
function IS.resolve_ids_and_names(
    ::System,
    ::Type{<:ThreeWindingTransformer},
    labels::Vector{String},
)
    return (Int[], labels)
end
