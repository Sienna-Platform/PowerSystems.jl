"""
    get_members(tx::TransmissionInterface)

Return the member branches of the interface.
"""
get_members(tx::TransmissionInterface) = get_branches(tx)

_check_interface_member(::TransmissionInterface, ::Branch) = nothing
function _check_interface_member(tx::TransmissionInterface, interchange::AreaInterchange)
    throw(
        ArgumentError(
            "TransmissionInterface $(get_name(tx)) cannot hold $(summary(interchange)). To limit the net interchange of areas, use a NetInterchangeLimit.",
        ),
    )
end

function _check_interface_members(tx::TransmissionInterface, branches)
    foreach(branch -> _check_interface_member(tx, branch), branches)
    return
end

function _check_direction_mapping(tx::TransmissionInterface)
    ids = Set(IS.get_id(b) for b in get_branches(tx))
    for (id, direction) in get_direction_mapping(tx)
        if !(id in ids)
            throw(
                ArgumentError(
                    "direction_mapping of TransmissionInterface $(get_name(tx)) names the id $(id), which is not the id of a member branch.",
                ),
            )
        end
        if direction != 1 && direction != -1
            throw(
                ArgumentError(
                    "direction_mapping of TransmissionInterface $(get_name(tx)) gives the member id $(id) the direction $(direction). Use 1 or -1.",
                ),
            )
        end
    end
    return
end

"""
Add `branch` to the members of `tx`. Both must be attached to `sys`. Throws `ArgumentError` if
the branch is already a member, or if it is an [`AreaInterchange`](@ref).
"""
function add_member!(sys::System, tx::TransmissionInterface, branch::Branch)
    throw_if_not_attached(tx, sys)
    throw_if_not_attached(branch, sys)
    _check_subsystem_assignments(
        sys,
        tx,
        branch,
        "A policy must be assigned to the same subsystems as its members.";
        symmetric_diff = true,
    )
    if has_member(tx, branch)
        throw(
            ArgumentError(
                "branch $(get_name(branch)) is already a member of TransmissionInterface $(get_name(tx))",
            ),
        )
    end
    _check_interface_member(tx, branch)
    push!(get_branches(tx), branch)
    return
end

"""
Remove `branch` from the members of `tx`, together with its entry in the direction mapping.
`tx` must be attached to `sys`. Throws `ArgumentError` if the branch is not a member.
"""
function remove_member!(sys::System, tx::TransmissionInterface, branch::Branch)
    throw_if_not_attached(tx, sys)
    if !has_member(tx, branch)
        throw(
            ArgumentError(
                "branch $(get_name(branch)) is not a member of TransmissionInterface $(get_name(tx))",
            ),
        )
    end
    id = IS.get_id(branch)
    filter!(member -> IS.get_id(member) != id, get_branches(tx))
    delete!(get_direction_mapping(tx), id)
    return
end
