#include "..\..\shared.hpp"
// Server only. A recorder is read out for the whole side: [box, who brought it]
params ["_box", "_unit"];
private _id = _box select BOX_ID;
private _tape = LODESTAR_tapes getOrDefault [_id, []];
if (_tape isEqualTo []) exitWith {};
LODESTAR_tapes deleteAt _id;
LODESTAR_boxes = LODESTAR_boxes select {_x select BOX_ID != _id};
publicVariable "LODESTAR_boxes";
private _side = side group _unit;
private _record = [LODESTAR_nextRecord, "BLACKBOX", [dayTime, "HH:MM"] call BIS_fnc_timeToString, [_unit] call LODESTAR_fnc_callsign, group _unit, _tape select 0];
LODESTAR_nextRecord = LODESTAR_nextRecord + 1;
LODESTAR_store set [_record select REC_ID, [_side, _record, objNull]];
[_side, _record] call LODESTAR_fnc_tellSide;
// The newest twelve are kept.
private _ids = keys LODESTAR_store select {
    (LODESTAR_store get _x) params ["_theirs", "_other"];
    _theirs == _side && {_other select REC_KIND == "BLACKBOX"}
};
if (count _ids > 12) then {
    _ids sort true;
    [_side, (LODESTAR_store deleteAt (_ids select 0)) select 1, "REMOVE"] call LODESTAR_fnc_tellSide;
};
["BOX", _tape select 0 select 0, _side] call LODESTAR_fnc_kitEvent;
