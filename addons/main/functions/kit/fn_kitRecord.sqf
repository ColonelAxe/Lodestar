#include "..\..\shared.hpp"
// Server only. The mission itself shares something with a side: [side, kind, data, from]. Gives the record.
params ["_side", "_kind", "_data", ["_from", "Command"]];
private _record = [LODESTAR_nextRecord, _kind, [dayTime, "HH:MM"] call BIS_fnc_timeToString, _from, grpNull, _data];
LODESTAR_nextRecord = LODESTAR_nextRecord + 1;
LODESTAR_store set [_record select REC_ID, [_side, _record, objNull]];
[_side, _record] call LODESTAR_fnc_tellSide;
_record
