// Player side: a notice or the alarm, from the server. [title, text, kind]
params ["_title", ["_text", ""], ["_kind", "order"]];
if (!hasInterface || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != 2}}) exitWith {};
if (_kind == "ALARM") exitWith {playSound "LODESTAR_threat"};
// Without a device it still has to reach the player.
if ([player] call LODESTAR_fnc_deviceKind == "") exitWith {systemChat format ["%1: %2", _title, _text]};
[_title, _text, _kind] call LODESTAR_fnc_toast;
