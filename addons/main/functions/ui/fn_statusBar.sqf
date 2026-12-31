#include "..\..\theme.hpp"
// Fills in the bar at the top of a device: the time in the mission, the threat level, your name and your grid. [display]
params ["_display"];
private _bar = _display getVariable ["LODESTAR_status", []];
if (_bar isEqualTo []) exitWith {};
_bar params ["_tint", "_clock", "_threat", "_who"];
private _level = [] call LODESTAR_fnc_threat;
([_level] call LODESTAR_fnc_threatLook) params ["_label", "_colour"];
_tint ctrlSetBackgroundColor ([[SCREEN,1], _colour] select (_level > 0));
private _ink = [[ICE,1], [DARK_TEXT,1]] select (_level > 0);
{_x ctrlSetTextColor _ink} forEach [_clock, _threat];
_who ctrlSetTextColor ([[ICE_DIM,1], _ink] select (_level > 0));
_clock ctrlSetText ([dayTime, "HH:MM"] call BIS_fnc_timeToString);
_threat ctrlSetText (if (_level > 0) then {format ["Threat level: %1", toLowerANSI _label]} else {""});
_who ctrlSetText format ["%1, %2   Grid %3", [player] call LODESTAR_fnc_callsign, groupId group player, mapGridPosition player];
