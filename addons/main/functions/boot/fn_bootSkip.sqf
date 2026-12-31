// Ends the start-up early, if that is allowed. Not while the device is without power.
params ["_display"];
private _key = (_display getVariable ["LODESTAR_boot", createHashMap]) getOrDefault ["key", "DEVICE"];
if (!LODESTAR_bootSkipOn || {([_key] call LODESTAR_fnc_bootTime) select 0 < 0}) exitWith {};
[_display] call LODESTAR_fnc_bootEnd;
