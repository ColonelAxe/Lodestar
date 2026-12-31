#include "..\..\shared.hpp"
// Server only. A place changes hands: [side, name, position, radius, state]. State "" takes it off the campaign.
// Mission makers can call this too. Returns true when something changed.
params [["_side", west, [west]], ["_name", "", [""]], ["_position", [], [[]]], ["_radius", 200, [0]], ["_state", "", [""]]];
if (!isServer || {!(_state in ["", "OURS", "CONTESTED", "ENEMY"])} || {count _position < 2} || {_name == ""}) exitWith {false};
private _war = [_side] call LODESTAR_fnc_war;
if (_war isEqualTo []) exitWith {false};
private _entry = [_war] call LODESTAR_fnc_warStart;
if (_entry isEqualTo []) exitWith {false};
private _zones = [_war] call LODESTAR_fnc_warPlaces;
private _index = _zones findIf {_x select 1 distance2D _position < 20};
if (_index >= 0 && {_zones select _index select 3 == _state}) exitWith {false};
if (_index < 0 && {_state == "" || {count _zones >= MAX_ZONES}}) exitWith {false};
if (_state == "") then {
    _zones deleteAt _index;
} else {
    private _zone = [_name select [0, 30], [round (_position select 0), round (_position select 1)], 50 max _radius min 1000, _state, _entry select 0];
    if (_index < 0) then {_zones pushBack _zone} else {_zones set [_index, _zone]};
    private _changes = _entry select OP_CHANGES;
    private _before = _changes findIf {_x select 0 == _zone select 0};
    if (_before >= 0) then {_changes deleteAt _before};
    _changes pushBack [_zone select 0, _state];
};
call LODESTAR_fnc_warShare;
if (_state == "OURS") then {["PLACE", _name, _side] call LODESTAR_fnc_kitEvent};
true
