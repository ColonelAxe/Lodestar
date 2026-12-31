// Server only. Sets the threat level of a side: [side, level from 0 to 3, who]. Mission makers can call it too.
if (!isServer || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != 2}}) exitWith {};
params [["_side", west, [west]], ["_level", 0, [0]], ["_who", "", [""]]];
private _all = missionNamespace getVariable ["LODESTAR_threats", createHashMap];
_all set [str _side, [0 max round _level min 3, _who]];
LODESTAR_threats = _all;
publicVariable "LODESTAR_threats"; // late joiners get it by themselves
