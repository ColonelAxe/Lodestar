#include "..\..\shared.hpp"
// Rebuilds the list of friendly groups this player may see.
private _side = side group player;
private _showAll = missionNamespace getVariable ["LODESTAR_trackAll", true];
private _tracks = [];
LODESTAR_vehicles = [];
{
    private _group = _x;
    private _units = units _group select {alive _x};
    if (_units isEqualTo []) then {continue};

    private _leader = leader _group;
    if (!alive _leader) then {_leader = _units select 0};
    private _vehicle = vehicle _leader;
    private _mounted = _vehicle != _leader;
    if (!_showAll && {!_mounted} && {_group != group player} && {_units findIf {[_x] call LODESTAR_fnc_deviceKind != ""} < 0}) then {continue};

    private _symbol = switch (true) do {
        case (unitIsUAV _vehicle): {"drone"};
        case (_vehicle isKindOf "Air"): {"air"};
        case (_vehicle isKindOf "Tank" || {_vehicle isKindOf "Wheeled_APC_F"}): {"armour"};
        case (_vehicle isKindOf "Ship"): {"ship"};
        case (_vehicle isKindOf "LandVehicle"): {"vehicle"};
        default {"infantry"};
    };
    private _ready = {lifeState _x != "INCAPACITATED" && {!(_x getVariable ["ACE_isUnconscious", false])}} count _units;
    private _status = switch (true) do {
        case (_ready == 0): {"Down"};
        case (behaviour _leader == "COMBAT"): {"In contact"};
        case (speed _vehicle > 2): {"Moving"};
        default {"Holding"};
    };
    _tracks pushBack [groupId _group, _group, _vehicle, _symbol, _status, _ready, count _units, ["", [_vehicle] call LODESTAR_fnc_vehicleShape] select _mounted];
    private _others = (_units apply {objectParent _x}) - [objNull, _vehicle];
    {
        private _shape = [_x] call LODESTAR_fnc_vehicleShape;
        if (_shape != "") then {LODESTAR_vehicles pushBack [_x, _shape]};
    } forEach (_others arrayIntersect _others);
} forEach (allGroups select {side _x == _side});

_tracks sort true;
// Own group first.
private _own = _tracks findIf {_x select TRK_GROUP == group player};
if (_own > 0) then {_tracks = [_tracks deleteAt _own] + _tracks};
LODESTAR_tracks = _tracks;
