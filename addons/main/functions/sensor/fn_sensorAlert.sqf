// Server only. Tells a side that something moves: [sensor, people, vehicles]
params ["_sensor", "_people", "_vehicles"];
_sensor params ["_object", "_side", "_name", ["_group", grpNull]];
private _what = [];
if (_people > 0) then {_what pushBack format ["%1 on foot", _people]};
if (_vehicles > 0) then {_what pushBack ([format ["%1 vehicles", _vehicles], "1 vehicle"] select (_vehicles == 1))};
private _record = [LODESTAR_nextRecord, "ALERT", [dayTime, "HH:MM"] call BIS_fnc_timeToString, _name, grpNull, [_name, (getPosATL _object) select [0, 2], _what joinString ", ", _group]];
LODESTAR_nextRecord = LODESTAR_nextRecord + 1;
private _to = (call LODESTAR_fnc_players) select {side group _x == _side};
if (hasInterface && {player in _to}) then {
    _to = _to - [player];
    [LODESTAR_fnc_receive, [_record, "NEW"]] call CBA_fnc_execNextFrame;
};
if (_to isNotEqualTo []) then {[_record, "NEW"] remoteExecCall ["LODESTAR_fnc_receive", _to]};
["SENSOR", _name, _side] call LODESTAR_fnc_kitEvent;
