#include "..\..\shared.hpp"
// Twice a second: a body or box close by that holds a recorder gets the action to take it.
{
    _x params ["_id", "_object", "_name"];
    if (!isNull _object && {player distance _object < 15} && {_object getVariable ["LODESTAR_boxAction", -1] != _id}) then {
        _object setVariable ["LODESTAR_boxAction", _id];
        _object addAction [
            format ["<t color='#d9a03e'>Take the recorder of %1</t>", _name],
            {[player, "TAKE", _this select 3] remoteExecCall ["LODESTAR_fnc_tapeRequest", 2]; playSound "LODESTAR_click"},
            _id, 8, true, true, "",
            format ["isNull objectParent _this && {LODESTAR_boxes findIf {_x select 0 == %1 && {(_x select 1) == _target}} >= 0}", _id], 4
        ];
    };
} forEach (missionNamespace getVariable ["LODESTAR_boxes", []]);
