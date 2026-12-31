// Fixed camera module, server only.
params [["_logic", objNull, [objNull]], "", ["_activated", true, [true]]];
if (!isServer || {!_activated} || {isNull _logic}) exitWith {};
private _side = [_logic getVariable ["LODESTAR_cameraSide", 0]] call LODESTAR_fnc_sideOf;
[_logic, _logic getVariable ["LODESTAR_cameraName", ""], _side, _logic getVariable ["LODESTAR_cameraPitch", -10]] call LODESTAR_fnc_createCamera;
