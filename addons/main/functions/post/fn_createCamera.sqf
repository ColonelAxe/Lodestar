// Server only: [object, name, side or sideUnknown for everyone, tilt in degrees] call LODESTAR_fnc_createCamera
// The picture is taken from the exact position and direction of the object.
params [["_object", objNull, [objNull]], ["_name", "", [""]], ["_side", sideUnknown, [sideUnknown]], ["_pitch", -10, [0]]];
if (!isServer || {isRemoteExecuted} || {isNull _object}) exitWith {};
if (isNil "LODESTAR_cameras") then {LODESTAR_cameras = []};
if (_name == "") then {_name = "Fixed camera"};
_object setVariable ["LODESTAR_pitch", -89 max _pitch min 89, true];
LODESTAR_cameras pushBack [_object, _name, _side];
publicVariable "LODESTAR_cameras";
