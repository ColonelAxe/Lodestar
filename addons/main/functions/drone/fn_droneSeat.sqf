// The crew member in a seat of a drone: [drone, "DRIVER" or "GUNNER"]. objNull when that seat isn't there.
params ["_drone", "_role"];
private _unit = [gunner _drone, driver _drone] select (_role == "DRIVER");
if (!alive _unit || {_role == "GUNNER" && {_unit == driver _drone}}) exitWith {objNull};
_unit
