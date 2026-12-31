#include "..\..\theme.hpp"
// Builds the cockpit screen, always in the look of the game's own map: a small moving map that stays in view while you drive or fly.
params ["_display"];
uiNamespace setVariable ["LODESTAR_cockpit", _display];
private _uh = safeZoneH / 100;
private _uw = _uh * 0.75;
private _sw = safeZoneW / _uw;
_display setVariable ["LODESTAR_grid", [safeZoneX, safeZoneY, _uw, _uh, _sw, 100]];
_display setVariable ["LODESTAR_layers", createHashMap];
// Its place and size come from the layout, see fn_layoutParts.
[_display, [["page", "cockpit"]]] call LODESTAR_fnc_moveParts;
private _x = _sw - 46 - LODESTAR_asideRight;
private _y = 51;
private _parts = createHashMap;
_parts set ["maps", [_display, "page", [_x + 5, _y, 28], ["cockpitMetres"] call LODESTAR_fnc_pref, 20] call LODESTAR_fnc_roundMap];
_parts set ["name", [_display, "page", [_x, _y + 28.4, 38, 3.4], "", 2.5, [GOLD,1], "CENTER", true] call LODESTAR_fnc_text];
_parts set ["next", [_display, "page", [_x, _y + 31.8, 38, 3.4], "", 2.5, [ICE,1], "CENTER", true] call LODESTAR_fnc_text];
_parts set ["state", [_display, "page", [_x, _y + 35.2, 38, 3.4], "", 2.3, [ICE,1], "CENTER"] call LODESTAR_fnc_text];
_display setVariable ["LODESTAR_parts", _parts];
