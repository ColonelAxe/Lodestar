#include "..\..\shared.hpp"
// Server only, every ten seconds: places change hands when only one side is left there, and changes are saved.
{
    private _war = _x;
    if (!(_war select WAR_ON) || {LODESTAR_warNow getOrDefault [_war select WAR_ID, []] isEqualTo ["OUT"]}) then {continue};
    private _side = [_war select WAR_SIDE] call LODESTAR_fnc_sideOf;
    {
        _x params ["_name", "_centre", "_radius", "_state"];
        private _people = (allUnits inAreaArray [_centre + [0], _radius, _radius]) select {alive _x && {lifeState _x != "INCAPACITATED"} && {(getPosATL _x) select 2 < 30}};
        private _ours = {side group _x == _side} count _people;
        private _players = {side group _x == _side && {isPlayer _x}} count _people;
        private _enemies = {private _theirs = side group _x; _theirs in [west, east, independent] && {_side getFriend _theirs < 0.6}} count _people;
        private _next = switch (true) do {
            case (_state != "OURS" && {_players > 0} && {_enemies == 0}): {"OURS"};
            case (_state == "OURS" && {_ours == 0} && {_enemies > 2}): {"CONTESTED"};
            default {""};
        };
        private _key = format ["%1 %2", _war select WAR_ID, _name];
        if (_next == "") then {LODESTAR_warHeld deleteAt _key; continue};
        private _count = (LODESTAR_warHeld getOrDefault [_key, 0]) + 1;
        LODESTAR_warHeld set [_key, _count];
        // A minute long, so driving through is not enough.
        if (_count >= 6) then {
            LODESTAR_warHeld deleteAt _key;
            [_side, _name, _centre, _radius, _next] call LODESTAR_fnc_warZone;
        };
    } forEach +([_war] call LODESTAR_fnc_warPlaces);
} forEach LODESTAR_wars;
if (LODESTAR_warPending) then {
    LODESTAR_warPending = false;
    call LODESTAR_fnc_warShare;
};
if (CBA_missionTime > LODESTAR_warSaveAt) then {
    LODESTAR_warSaveAt = CBA_missionTime + 30;
    call LODESTAR_fnc_warSave;
};
