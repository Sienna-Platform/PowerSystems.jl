# Two concrete types under an abstract `U` can share a name. Only a label with that name is
# ambiguous, so the error happens only when the labels ask for it.
function _ids_by_name(entities)
    ids = Dict{String, Int}()
    duplicates = Set{String}()
    for entity in entities
        name = get_name(entity)
        if haskey(ids, name)
            push!(duplicates, name)
        end
        ids[name] = IS.get_id(entity)
    end
    return (ids, duplicates)
end

function _check_unambiguous(
    ::Type{U},
    labels::Vector{String},
    duplicates,
    noun::String,
) where {U}
    ambiguous = String[]
    for label in labels
        if label in duplicates
            push!(ambiguous, label)
        end
    end
    if !isempty(ambiguous)
        error("$U: $noun names $ambiguous belong to more than one $noun type under $U")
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

function _resolve_by_name(
    ::Type{U},
    entities,
    labels::Vector{String},
    noun::String,
) where {U}
    (ids, duplicates) = _ids_by_name(entities)
    _check_unambiguous(U, labels, duplicates, noun)
    unresolved = String[]
    for label in labels
        if !haskey(ids, label)
            push!(unresolved, label)
        end
    end
    if !isempty(unresolved)
        throw(
            ArgumentError(
                "$U: labels match no $noun name: $(_label_list(unresolved))",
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
Resolve component names to component ids and component names. Throw an `ArgumentError` that
lists the unmatched labels if a label matches no component of type `U`. A type whose rows are not
entities has no method.
"""
function IS.resolve_ids_and_names(
    sys::System,
    ::Type{U},
    labels::Vector{String},
) where {U <: Component}
    return _resolve_by_name(U, get_components(U, sys), labels, "component")
end

"""
The label of a power plant is its name.
"""
IS.output_label(plant::PowerPlant) = get_name(plant)

"""
Resolve power plant names to plant ids and plant names. Throw an `ArgumentError` that lists
the unmatched labels if a label matches no plant of type `U`. Throw an error if a label names
plants of more than one concrete type under `U`.
"""
function IS.resolve_ids_and_names(
    sys::System,
    ::Type{U},
    labels::Vector{String},
) where {U <: PowerPlant}
    return _resolve_by_name(U, get_supplemental_attributes(U, sys), labels, "plant")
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
The label of an outage is its id as a string.
"""
IS.output_label(outage::UnplannedOutage) = string(IS.get_id(outage))

"""
Resolve outage labels to outage ids and outage labels. An outage label is the outage id as a
string. Throw an `ArgumentError` that lists the unmatched labels if a label matches no outage
of type `U`.
"""
function IS.resolve_ids_and_names(
    sys::System,
    ::Type{U},
    labels::Vector{String},
) where {U <: UnplannedOutage}
    ids = Dict{String, Int}()
    for outage in get_supplemental_attributes(U, sys)
        ids[IS.output_label(outage)] = IS.get_id(outage)
    end
    unresolved = String[]
    for label in labels
        if !haskey(ids, label)
            push!(unresolved, label)
        end
    end
    if !isempty(unresolved)
        throw(
            ArgumentError(
                "$U: labels match no outage id: $(_label_list(unresolved))",
            ),
        )
    end
    resolved = Vector{Int}(undef, length(labels))
    for (i, label) in enumerate(labels)
        resolved[i] = ids[label]
    end
    return (resolved, labels)
end
