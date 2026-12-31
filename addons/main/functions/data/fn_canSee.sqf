#include "..\..\shared.hpp"
// May this unit read this record? Side is checked by the caller.
params ["_unit", "_record"];
if (_record select REC_KIND == "TIMER") exitWith {
    private _for = _record select REC_DATA select 3;
    isNull _for || {group _unit == _for}
};
if (_record select REC_KIND != "MESSAGE") exitWith {true};
(_record select REC_DATA) params ["_channel", "_target"];
switch (_channel) do {
    case "ALL": {true};
    case "LEADERS": {[_unit] call LODESTAR_fnc_isLeader || {group _unit == _record select REC_GROUP}};
    case "PLAYER": {getPlayerUID _unit in [_target, _record select REC_DATA select 4]};
    default {group _unit in [_target, _record select REC_GROUP]};
}
