#include "..\..\shared.hpp"
// Server only. A late joiner, or someone who changed side, gets everything their side already knows.
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]]];
if (isNull _unit || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}}) exitWith {};
private _side = side group _unit;
private _known = [];
{
    _y params ["_recordSide", "_record"];
    if (_record select REC_KIND == "TIMER" && {_record select REC_DATA select 2 < CBA_missionTime}) then {continue};
    if (_recordSide == _side && {[_unit, _record] call LODESTAR_fnc_canSee}) then {_known pushBack ([_record] call LODESTAR_fnc_outgoing)};
} forEach LODESTAR_store;
if (_known isNotEqualTo []) then {[_known, "SYNC"] remoteExecCall ["LODESTAR_fnc_receive", _unit]};
