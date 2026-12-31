// Server only. A player finished hacking: [unit, number]
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_id", -1, [0]]];
if (isNull _unit || {!alive _unit} || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}}) exitWith {};
private _hack = (missionNamespace getVariable ["LODESTAR_hacks", []]) param [_id, []];
if (_hack isEqualTo []) exitWith {};
_hack params ["", "_object", "", "", "_side", "_device", "_done"];
if (_done || {isNull _object} || {_unit distance _object > 8}) exitWith {};
if (_side > 0 && {side group _unit != [_side] call LODESTAR_fnc_sideOf}) exitWith {};
if (_device && {[_unit] call LODESTAR_fnc_deviceKind == ""}) exitWith {};
_hack set [6, true];
publicVariable "LODESTAR_hacks";
diag_log text format ["[Lodestar] %1 hacked by %2.", typeOf _object, name _unit];
private _then = LODESTAR_hackThens select _id;
if (_then isEqualType {}) then {[_object, _unit] call _then} else {[_then] call LODESTAR_fnc_kitFire};
