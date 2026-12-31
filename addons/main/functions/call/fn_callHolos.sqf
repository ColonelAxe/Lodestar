#include "..\..\shared.hpp"
// Every hologram that should stand somewhere now: [[key, person, place ASL, heading, side that sees it, beside whom], ...]
// A call between two players has two of them: each sees the other.
private _holos = [];
{
    _x params ["_id", "_who", "_target", "_state", "_place", "_heading", "", ["_back", []]];
    if (_state != "LIVE" || {isNull _who}) then {continue};
    if (_target isEqualType objNull) then {
        if (isNull _target) then {continue};
        if (isNull objectParent _target) then {_holos pushBack [_id, _who, _place, _heading, side group _target, _target]};
        if (_back isNotEqualTo [] && {isNull objectParent _who}) then {_holos pushBack [_id + 0.5, _target, _back select 0, _back select 1, side group _who, _who]};
    } else {
        _holos pushBack [_id, _who, _place, _heading, LODESTAR_posts select _target select POST_SIDE, objNull];
    };
} forEach (missionNamespace getVariable ["LODESTAR_calls", []]);
_holos
