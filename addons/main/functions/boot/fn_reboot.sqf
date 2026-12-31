// Restarts this player's device: [reason, seconds without power] call LODESTAR_fnc_reboot
// "MANUAL" always plays the sequence. Any other reason, such as "EMP", follows the player's settings.
// From a mission, on the server: ["EMP", 10] remoteExecCall ["LODESTAR_fnc_reboot", _playersHit];
params [["_reason", "EMP", [""]], ["_off", 0, [0]]];
if (!hasInterface || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != 2}}) exitWith {}; // players can't do this to each other
["DEVICE", _off, LODESTAR_bootOn || {_reason == "MANUAL"}, _reason] call LODESTAR_fnc_bootClock;
LODESTAR_bootUnit = player;

private _display = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (isNull _display) exitWith {};
private _kind = _display getVariable ["LODESTAR_kind", ""];
if (_kind == "QUICK") exitWith {_display closeDisplay 2};
// Zeus, the layout editor and the panel of a command post are not this device.
if (_kind in ["ZEUS", "LAYOUT", "POST"]) exitWith {};
[_display, ["", "HOME"] select (_reason == "MANUAL"), createHashMap, "DEVICE"] call LODESTAR_fnc_bootAgain;
