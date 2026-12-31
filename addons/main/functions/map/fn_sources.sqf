#include "..\..\shared.hpp"
// Every camera this player's side can watch: [[kind, object, label, vision], ...]
private _side = side group player;
private _sources = [];
{
    if (alive _x && {side _x == _side}) then {
        _sources pushBack ["DRONE", _x, format ["Drone, %1", groupId group _x], 0];
    };
} forEach allUnitsUAV;
{
    private _unit = _x;
    if (alive _unit && {side group _unit == _side} && {!unitIsUAV vehicle _unit}) then {
        _sources pushBack ["HELMET", _unit, format ["Helmet, %1", [_unit] call LODESTAR_fnc_callsign], 0];
    };
} forEach ((call LODESTAR_fnc_players) + (allGroups select {side _x == _side} apply {leader _x}) call {_this arrayIntersect _this});
{
    _x params ["_object", "_name", "_cameraSide"];
    if (!isNull _object && {_cameraSide in [sideUnknown, _side]}) then {
        _sources pushBack ["FIXED", _object, _name, 0];
    };
} forEach (missionNamespace getVariable ["LODESTAR_cameras", []]);

// Two sources with one name would look the same in a list.
private _labels = [];
{
    private _label = _x select SRC_LABEL;
    private _number = 2;
    while {_x select SRC_LABEL in _labels} do {
        _x set [SRC_LABEL, format ["%1 (%2)", _label, _number]];
        _number = _number + 1;
    };
    _labels pushBack (_x select SRC_LABEL);
} forEach _sources;
_sources
