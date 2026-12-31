#include "..\..\theme.hpp"
// The strip at the bottom while you control a drone. It belongs to the drone, so it is there with the visor off too.
params ["_display"];
uiNamespace setVariable ["LODESTAR_droneStrip", _display];
private _uh = safeZoneH / 100;
private _uw = _uh * 0.75;
private _w = safeZoneW / _uw;
_display setVariable ["LODESTAR_grid", [safeZoneX, safeZoneY, _uw, _uh, _w, 100]];
_display setVariable ["LODESTAR_layers", createHashMap];
private _back = [_display, "strip", "LODESTAR_Fill", [_w / 2 - 44, 90, 88, 8]] call LODESTAR_fnc_create;
_back ctrlSetBackgroundColor [SCREEN,0.6];
_display setVariable ["LODESTAR_words", [
    [_display, "strip", [_w / 2 - 43, 90.4, 86, 3.8], "", 2.7, [HOLO,1], "CENTER", true] call LODESTAR_fnc_text,
    [_display, "strip", [_w / 2 - 43, 94, 86, 3.6], "", 2.4, [ICE,1], "CENTER"] call LODESTAR_fnc_text
]];
