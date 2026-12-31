// Sends a drone from this player's page: [drone, "SEND" or "HEIGHT", place, height]
params ["_drone", "_what", ["_place", [0, 0]], ["_height", 100]];
private _problem = [player, _drone] call LODESTAR_fnc_droneAllowed;
if (_problem != "") exitWith {hint _problem};
private _user = [_drone, "DRIVER"] call LODESTAR_fnc_droneUser;
if (!isNull _user) exitWith {hint format ["%1 flies it now, so it can't be sent.", [_user] call LODESTAR_fnc_callsign]};
[player, _drone, _what, _place, _height] remoteExecCall ["LODESTAR_fnc_droneOrder", 2];
playSound "LODESTAR_accept";
