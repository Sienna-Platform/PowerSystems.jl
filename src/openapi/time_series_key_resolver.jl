"""
Resolves the `association_id` a document's cost names to its `TimeSeriesKey`. Subtypes
implement `_resolve_time_series_key(resolver, association_id)`, which throws `ArgumentError`
for an id it does not know.
"""
abstract type TimeSeriesKeyResolver end

"""Resolves association ids against the catalog of a time series store."""
struct StoreKeyResolver <: TimeSeriesKeyResolver
    store::IS.Store
end

"""Resolves association ids against a document's own `time_series_associations` rows."""
struct DocumentKeyResolver <: TimeSeriesKeyResolver
    keys::Dict{Int64, IS.TimeSeriesKey}
end

"""A resolver with no rows: every id is unknown to it."""
DocumentKeyResolver() = DocumentKeyResolver(Dict{Int64, IS.TimeSeriesKey}())

"""One key per `time_series_associations` row of `doc`. A repeated `association_id` throws
`IS.DataFormatError`."""
function DocumentKeyResolver(doc::PC.SystemDocument)
    keys = Dict{Int64, IS.TimeSeriesKey}()
    for row in doc.time_series_associations
        key = IS.time_series_key_from_openapi(_unwrap_oneof(row))
        id = IS.get_association_id(key)
        haskey(keys, id) && throw(
            IS.DataFormatError(
                "time_series_associations: association_id=$id appears in more than one row",
            ),
        )
        keys[id] = key
    end
    return DocumentKeyResolver(keys)
end

_resolve_time_series_key(resolver::StoreKeyResolver, association_id::Integer) =
    IS.get_time_series_key(resolver.store, association_id)

function _resolve_time_series_key(resolver::DocumentKeyResolver, association_id::Integer)
    return get(resolver.keys, Int64(association_id)) do
        throw(
            ArgumentError(
                "association_id=$association_id: no row of the document's " *
                "time_series_associations carries this id",
            ),
        )
    end
end
