#include "..\..\theme.hpp"
// A scrolling list of plates to choose from: [display, layer, rect, code, text size, colour behind the list].
// The code receives [chosen data, display]. LODESTAR_fnc_fillList puts the rows in.
params ["_display", "_layer", "_rect", "_code", ["_size", 2.7], ["_behind", [SCREEN,1]]];
private _list = [_display, _layer, "LODESTAR_Scroll", _rect] call LODESTAR_fnc_create;
_list setVariable ["LODESTAR_do", _code];
_list setVariable ["LODESTAR_size", _size];
_list setVariable ["LODESTAR_width", _rect select 2];
_list setVariable ["LODESTAR_plates", []];
_list setVariable ["LODESTAR_rows", []];
_list setVariable ["LODESTAR_behind", _behind];
_list setVariable ["LODESTAR_ends", []];
_list
