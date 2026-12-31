// 3D command table module, server only. A command post nearby takes it over; otherwise it becomes its own post.
params [["_logic", objNull, [objNull]], "", ["_activated", true, [true]]];
if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

[{
    params ["_logic"];
    if (isNull _logic || {_logic getVariable ["LODESTAR_taken", false]}) exitWith {};
    _logic setVariable ["LODESTAR_taken", true];
    ["3D command table", sideUnknown, [], [_logic]] call LODESTAR_fnc_createPost;
}, [_logic], 3] call CBA_fnc_waitAndExecute;
