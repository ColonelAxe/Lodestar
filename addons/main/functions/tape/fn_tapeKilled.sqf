#include "..\..\shared.hpp"
// Server only. Someone fell: their tape stops, and waits to be found. [unit, killer, who fired]
params ["_unit", ["_killer", objNull], ["_shooter", objNull]];
private _tape = _unit getVariable ["LODESTAR_tape", []];
if (_tape isEqualTo [] || {_tape select 0 != _unit}) exitWith {};
_unit setVariable ["LODESTAR_tape", []];
_tape params ["", "_samples", "_seen", "_side", "_group", "_name"];
if (count _samples < 3) exitWith {};
private _end = CBA_missionTime;
(getPosASL _unit) params ["_x1", "_y1"];
_samples pushBack [_end, round _x1, round _y1, round getDir vehicle _unit, 0];
if (isNull _shooter) then {_shooter = _killer};
private _shot = if (isNull _shooter || {_shooter == _unit} || {_shooter == vehicle _unit}) then {-1} else {round ((_unit getDir _shooter) / 45) * 45 % 360};

// The same enemy seen twice keeps one number.
private _things = [];
{_things pushBackUnique (_x select 4)} forEach _seen;

LODESTAR_boxCount = LODESTAR_boxCount + 1;
LODESTAR_tapes set [LODESTAR_boxCount, [
    [
        _name, _group,
        _samples apply {[round (10 * ((_x select 0) - _end)) / 10] + (_x select [1, 4])},
        _seen apply {[round (10 * ((_x select 0) - _end)) / 10] + (_x select [1, 3]) + [_things find (_x select 4)]},
        _shot, [dayTime, "HH:MM"] call BIS_fnc_timeToString
    ],
    getPosATL _unit, CBA_missionTime
]];
LODESTAR_boxes pushBack [LODESTAR_boxCount, _unit, _name, _side, objNull];
while {count LODESTAR_boxes > MAX_BOXES} do {
    private _old = LODESTAR_boxes deleteAt 0;
    LODESTAR_tapes deleteAt (_old select BOX_ID);
    if ((_old select BOX_OBJECT) isKindOf "LODESTAR_PropRecorder") then {deleteVehicle (_old select BOX_OBJECT)};
};
publicVariable "LODESTAR_boxes";
diag_log text format ["[Lodestar] Recorder %1 of %2 stopped, %3 points, %4 enemies seen.", LODESTAR_boxCount, _name, count _samples, count _seen];
