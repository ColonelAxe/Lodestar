#include "..\..\shared.hpp"
// Server only, every second: the starts that have to be looked at, and timers that end.
{
    _y params ["_side", "_record"];
    if (_record select REC_KIND == "TIMER" && {!(_x in LODESTAR_timersEnded)}) then {
        (_record select REC_DATA) params ["_label", "", "_end"];
        if (CBA_missionTime >= _end) then {
            LODESTAR_timersEnded pushBack _x;
            ["TIMER", _label, _side] call LODESTAR_fnc_kitEvent;
        };
    };
} forEach +LODESTAR_store;

{
    if (_x getVariable ["LODESTAR_happened", false] && {_x getVariable ["LODESTAR_whenRepeat", 0] == 0}) then {continue};
    private _logic = _x;
    private _number = _logic getVariable ["LODESTAR_whenNumber", 50];
    private _side = [_logic getVariable ["LODESTAR_whenSide", 0]] call LODESTAR_fnc_kitSide;
    private _now = switch (_logic getVariable ["LODESTAR_when", 0]) do {
        case 0: {(call LODESTAR_fnc_players) findIf {alive _x && {side group _x == _side} && {_x distance2D _logic < _number}} >= 0};
        case 1: {CBA_missionTime - (_logic getVariable ["LODESTAR_since", 0]) >= _number};
        case 2: {
            private _things = (synchronizedObjects _logic) select {!(_x isKindOf "Logic") && {!(_x isKindOf "EmptyDetector")}};
            private _people = [];
            {if (_x isKindOf "CAManBase") then {_people append (_x getVariable ["LODESTAR_mates", units group _x])} else {_people pushBack _x}} forEach _things;
            // The group is written down at the start, because the dead leave it.
            {if (_x isKindOf "CAManBase" && {isNil {_x getVariable "LODESTAR_mates"}}) then {_x setVariable ["LODESTAR_mates", units group _x]}} forEach _things;
            if (_people isNotEqualTo []) then {_logic setVariable ["LODESTAR_had", true]};
            _logic getVariable ["LODESTAR_had", false] && {_people findIf {alive _x} < 0}
        };
        case 3: {(_logic getVariable ["LODESTAR_triggers", []]) findIf {triggerActivated _x} >= 0};
        case 4: {[_side] call LODESTAR_fnc_threat >= (1 max _number min 3)};
        default {false};
    };
    // Something that stays true counts once, until it has been false again.
    private _before = _logic getVariable ["LODESTAR_was", false];
    _logic setVariable ["LODESTAR_was", _now];
    if (_now && {!_before}) then {
        _logic setVariable ["LODESTAR_since", CBA_missionTime];
        [_logic] call LODESTAR_fnc_kitFire;
    };
} forEach (missionNamespace getVariable ["LODESTAR_whens", []]);
