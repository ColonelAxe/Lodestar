#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Every frame, right after the tables are drawn: what do you point at on a 3D table within reach?
// LODESTAR_aim becomes [] or [kind, group, name, position, spot ASL, size]. Kind: SQUAD, CONTACT, PLACE or WATER.
LODESTAR_aim = [];
if (LODESTAR_picks isEqualTo [] && {isNull LODESTAR_squad}) exitWith {};
private _who = missionNamespace getVariable ["LODESTAR_tableOrders", 2];
private _near = LODESTAR_tables select {_x select 0 < 5 && {([player, _x select 2] call LODESTAR_fnc_canUse) == ""}};
if (_near isEqualTo [] || {!isNull objectParent player} || {dialog} || {visibleMap} || {cameraOn != player} || {_who == 0} || {_who == 1 && {!([player] call LODESTAR_fnc_isLeader)}}) exitWith {LODESTAR_squad = grpNull};
if (!isNull LODESTAR_squad && {units LODESTAR_squad findIf {alive _x} < 0}) then {LODESTAR_squad = grpNull};

private _from = AGLToASL positionCameraToWorld [0, 0, 0];
private _look = _from vectorFromTo AGLToASL positionCameraToWorld [0, 0, 1];

// A symbol close to the middle of your view goes first: squads, and enemies once a squad is chosen.
private _best = 0.9982; // within about 3.5 degrees
{
    _x params ["_kind", "_group", "_name", "_position", "_spot", "_size"];
    if (_kind == "SQUAD" && {_group in [group player, LODESTAR_squad]}) then {continue};
    if (_kind == "CONTACT" && {isNull LODESTAR_squad}) then {continue};
    if (_from vectorDistance _spot > 5) then {continue};
    private _along = _look vectorDotProduct (_from vectorFromTo _spot);
    if (_along > _best) then {
        _best = _along;
        LODESTAR_aim = +_x;
    };
} forEach LODESTAR_picks;

// Otherwise the ground you point at, once a squad is chosen.
if (LODESTAR_aim isEqualTo [] && {!isNull LODESTAR_squad} && {_look select 2 < -0.03}) then {
    {
        _x params ["", "_index", "_post"];
        private _screen = _post select POST_SCREENS select _index;
        private _cache = (_screen select SCR_OBJECT) getVariable ["LODESTAR_table", [[], []]];
        if (_cache select 0 isEqualTo []) then {continue};
        (_cache select 1 select 2) params ["_base", "_heading", "_scale", "_rise", "_low"];
        private _metres = _screen select SCR_METRES;
        private _size = _screen select SCR_SIZE;
        private _centre = _screen select SCR_CENTRE;
        private _floor = (_base select 2) + 0.03;
        // From above the highest hill down to the lowest ground, in small steps.
        private _start = 0 max ((_floor + _size * 0.34 - (_from select 2)) / (_look select 2));
        private _end = 6 min ((_floor - 0.005 - (_from select 2)) / (_look select 2));
        if (_end <= _start) then {continue};
        private _step = ((_end - _start) / 40) max 0.01;
        for "_far" from _start to (_end + _step) step _step do {
            private _spot = _from vectorAdd (_look vectorMultiply (_far min _end));
            private _dx = (_spot select 0) - (_base select 0);
            private _dy = (_spot select 1) - (_base select 1);
            private _east = (_dx * cos _heading - _dy * sin _heading) / _scale;
            private _north = (_dx * sin _heading + _dy * cos _heading) / _scale;
            if (abs _east > _metres / 2 || {abs _north > _metres / 2}) then {continue};
            private _position = [(_centre select 0) + _east, (_centre select 1) + _north];
            private _ground = _floor + ((getTerrainHeightASL _position max 0) - _low) * _rise;
            if (_spot select 2 <= _ground) exitWith {
                _spot set [2, _ground];
                private _wet = surfaceIsWater _position && {!(vehicle leader LODESTAR_squad isKindOf "Air")} && {!(vehicle leader LODESTAR_squad isKindOf "Ship")};
                LODESTAR_aim = [["PLACE", "WATER"] select _wet, grpNull, "", _position, _spot, _size];
            };
        };
        if (LODESTAR_aim isNotEqualTo []) exitWith {};
    } forEach _near;
};

// What you see of it.
private _ring = {
    params ["_spot", "_round", "_colour"];
    private _points = [];
    for "_i" from 0 to 12 do {_points pushBack ASLToAGL (_spot vectorAdd [_round * sin (_i * 30), _round * cos (_i * 30), 0.004])};
    for "_i" from 0 to 11 do {drawLine3D [_points select _i, _points select (_i + 1), _colour, 5]};
};
private _chosen = LODESTAR_picks findIf {_x select 0 == "SQUAD" && {_x select 1 == LODESTAR_squad} && {!isNull LODESTAR_squad}};
if (_chosen >= 0) then {
    (LODESTAR_picks select _chosen) params ["", "", "", "", "_spot", "_size"];
    [_spot, _size * 0.05, [GOLD,1]] call _ring;
    [_spot, _size * 0.06, [GOLD,0.6]] call _ring;
};
if (LODESTAR_aim isEqualTo []) exitWith {};
LODESTAR_aim params ["_kind", "_group", "_name", "_position", "_spot", "_size"];
private _colour = [[GOLD,1], [HOSTILE,1]] select (_kind in ["CONTACT", "WATER"]);
[_spot, _size * 0.045, _colour] call _ring;
private _text = switch (_kind) do {
    case "SQUAD": {_name};
    case "WATER": {"Water"};
    default {
        private _far = leader LODESTAR_squad distance2D _position;
        format ["%1 %2, %3", ["Move to", "Attack"] select (_kind == "CONTACT"), mapGridPosition _position, if (_far < 1000) then {format ["%1 m", round (_far / 10) * 10]} else {format ["%1 km", (_far / 1000) toFixed 1]}]
    };
};
if (_kind != "SQUAD") then {
    drawIcon3D ["", _colour, ASLToAGL (_spot vectorAdd [0, 0, _size * 0.07]), 0, 0, 0, _text, 2, 0.032, FONT_TEXT, "center"];
    if (_chosen >= 0 && {_kind != "WATER"}) then {drawLine3D [ASLToAGL (LODESTAR_picks select _chosen select 4), ASLToAGL (_spot vectorAdd [0, 0, 0.01]), [GOLD,0.9], 5]};
};
