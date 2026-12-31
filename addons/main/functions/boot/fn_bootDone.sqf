// This one doesn't have to start up any more: [what] call LODESTAR_fnc_bootDone
params ["_key"];
LODESTAR_bootClocks set [_key, [-1, 0, false, "", createHashMap]];
