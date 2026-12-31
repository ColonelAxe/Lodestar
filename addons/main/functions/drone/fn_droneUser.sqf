// The player who controls a seat of a drone, also through the game's own UAV terminal: [drone, role]
params ["_drone", "_role"];
private _now = UAVControl _drone;
private _index = _now findIf {_x isEqualTo _role};
private _user = if (_index > 0) then {_now select (_index - 1)} else {objNull};
if (isNull _user) then {_user = _drone getVariable ["LODESTAR_" + _role, objNull]};
if (alive _user) then {_user} else {objNull}
