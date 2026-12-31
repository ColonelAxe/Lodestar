#include "..\..\shared.hpp"
// Server only. Writes down where someone is and which enemies they can see: [unit]
params ["_unit"];
if (isNull _unit || {!alive _unit}) exitWith {};
private _tape = _unit getVariable ["LODESTAR_tape", []];
// After a respawn the new body starts a new tape.
if (_tape isEqualTo [] || {_tape select 0 != _unit}) then {
    _tape = [_unit, [], [], sideUnknown, "", ""];
    _unit setVariable ["LODESTAR_tape", _tape];
};
_tape params ["", "_samples", "_seen"];
private _now = CBA_missionTime;
private _side = side group _unit;
_tape set [3, _side];
_tape set [4, groupId group _unit];
_tape set [5, [_unit] call LODESTAR_fnc_callsign];
(getPosASL _unit) params ["_x1", "_y1"];
_samples pushBack [_now, round _x1, round _y1, round getDir vehicle _unit, round (10 * (1 - damage _unit))];
private _first = _now - 60 * (missionNamespace getVariable ["LODESTAR_blackBoxMinutes", 3]);
while {_samples select 0 select 0 < _first} do {_samples deleteAt 0};
while {_seen isNotEqualTo [] && {_seen select 0 select 0 < _first}} do {_seen deleteAt 0};

// Looking around costs more, so only every other time.
if (count _samples % 2 == 0 || {count _seen >= 40}) exitWith {};
private _eye = eyePos _unit;
private _look = eyeDirection _unit;
private _checked = 0;
{
    private _thing = _x;
    if (_checked >= 8) exitWith {};
    private _theirs = side group ((crew _thing) param [0, _thing]);
    if (alive _thing && {_theirs in [west, east, independent]} && {_side getFriend _theirs < 0.6}) then {
        private _middle = (getPosASL _thing) vectorAdd [0, 0, 1];
        if ((_eye vectorFromTo _middle) vectorDotProduct _look > 0.6 && {_seen findIf {_x select 4 == _thing && {_now - (_x select 0) < 20}} < 0}) then {
            _checked = _checked + 1;
            if ([vehicle _unit, "VIEW", _thing] checkVisibility [_eye, _middle] > 0.3) then {
                private _type = switch (true) do {
                    case (_thing isKindOf "CAManBase"): {"infantry"};
                    case (_thing isKindOf "Air"): {"air"};
                    case (_thing isKindOf "Tank"): {"armour"};
                    default {"vehicle"};
                };
                _seen pushBack [_now, _type, round (_middle select 0), round (_middle select 1), _thing];
            };
        };
    };
} forEach ((ASLToAGL _eye) nearEntities [["CAManBase", "LandVehicle", "Air"], 300]);
