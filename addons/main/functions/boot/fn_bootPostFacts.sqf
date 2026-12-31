#include "..\..\shared.hpp"
// What a command post shows where a device shows the soldier: [[label, value], ...]
params ["_post"];
private _screens = _post select POST_SCREENS;
private _tables = {_x select SCR_SURFACE == TABLE_SURFACE} count _screens;
[
    ["POST", _post select POST_NAME],
    ["SIDE", switch (_post select POST_SIDE) do {case west: {"BLUFOR"}; case east: {"OPFOR"}; case independent: {"INDEPENDENT"}; case civilian: {"CIVILIAN"}; default {"ALL SIDES"}}],
    ["GRID", mapGridPosition ((_post select POST_OBJECTS) param [0, player])],
    ["DISPLAYS", format ["%1 flat, %2 3D", count _screens - _tables, _tables]],
    ["OPERATOR", format ["%1, %2", [player] call LODESTAR_fnc_callsign, groupId group player]],
    ["CLEARANCE", call LODESTAR_fnc_bootClearance],
    ["STATUS", "ACTIVE"]
] apply {[_x select 0, toUpperANSI (_x select 1)]}
