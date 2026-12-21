"""
    get_members(tx::TransmissionInterface)

Return the member branches of the interface.
"""
get_members(tx::TransmissionInterface) = get_branches(tx)

_is_area_interchange(::Branch) = false
_is_area_interchange(::AreaInterchange) = true

function _check_interface_branch_mix(tx::TransmissionInterface, branches)
    n_area = count(_is_area_interchange, branches)
    if n_area > 0 && n_area < length(branches)
        throw(
            ArgumentError(
                "TransmissionInterface $(get_name(tx)) cannot mix AreaInterchange with other branch types.",
            ),
        )
    end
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
the branch is already a member, or if the new member list mixes [`AreaInterchange`](@ref) with
other branch types.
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
    if any(b -> IS.get_id(b) == IS.get_id(branch), get_branches(tx))
        throw(
            ArgumentError(
                "branch $(get_name(branch)) is already a member of TransmissionInterface $(get_name(tx))",
            ),
        )
    end
    _check_interface_branch_mix(tx, vcat(get_branches(tx), branch))
    push!(get_branches(tx), branch)
    return
end
