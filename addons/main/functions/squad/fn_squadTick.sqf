#include "..\..\shared.hpp"
// Server only, every two seconds: which squads are where they were sent?
if (LODESTAR_squads isEqualTo []) exitWith {};
LODESTAR_squads = LODESTAR_squads select {call {
    _x params ["_id", "_side", "_group", "_since"];
    private _record = (LODESTAR_store getOrDefault [_id, [sideUnknown, []]]) select 1;
    if (_record isEqualTo [] || {_record select REC_DATA select ORDER_STATE == "DONE"}) exitWith {false};
    private _alive = units _group select {alive _x};
    if (_alive isEqualTo []) exitWith {
        // Nobody is left to carry it out.
        LODESTAR_store deleteAt _id;
        [_side, _record, "REMOVE"] call LODESTAR_fnc_tellSide;
        false
    };
    (_record select REC_DATA) params ["", "", "_task", "_position"];
    private _first = _alive select 0;
    private _close = switch (true) do {
        case (vehicle _first isKindOf "Air"): {300};
        case (!isNull objectParent _first): {60};
        default {30};
    };
    if (_first distance2D _position > _close) exitWith {
        _x set [3, -1];
        true
    };
    if (_since < 0) then {
        _since = CBA_missionTime;
        _x set [3, _since];
    };
    // An attack is only over when it has been quiet for a while.
    if (_task == "Attack" && {behaviour _first == "COMBAT"}) exitWith {
        _x set [3, CBA_missionTime];
        true
    };
    if (CBA_missionTime - _since < ([0, 20] select (_task == "Attack"))) exitWith {true};
    _record select REC_DATA set [ORDER_STATE, "DONE"];
    [_side, _record, "STATE"] call LODESTAR_fnc_tellSide;
    ["ORDER", groupId _group, _side] call LODESTAR_fnc_kitEvent;
    false
}};
