// Server only. What Zeus asks for: [unit, action, values].
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_action", "", [""]], ["_values", [], [[]]]];
if (isNull _unit || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}}) exitWith {};
// Only for whoever is Zeus.
if (isNull getAssignedCuratorLogic _unit) exitWith {};
// A frame later it counts as the server's own work, which is what lets it make posts and cameras.
[LODESTAR_fnc_zeusDo, [_unit, _action, _values]] call CBA_fnc_execNextFrame;
