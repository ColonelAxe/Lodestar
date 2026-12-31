#include "..\..\theme.hpp"
// Rounds the corners of a map or picture by covering them with the colour behind it.
// [display, layer, rect, corner size, colour behind it, group (optional)]
params ["_display", "_layer", "_rect", ["_cut", 1.2], ["_behind", [SCREEN,1]], ["_group", controlNull]];
_rect params ["_x", "_y", "_w", "_h"];
[
    [UI(cut_tl), _x, _y],
    [UI(cut_tr), _x + _w - _cut, _y],
    [UI(cut_bl), _x, _y + _h - _cut],
    [UI(cut_br), _x + _w - _cut, _y + _h - _cut]
] apply {
    _x params ["_picture", "_px", "_py"];
    private _corner = [_display, _layer, "LODESTAR_Picture", [_px, _py, _cut, _cut], _group] call LODESTAR_fnc_create;
    _corner ctrlSetText _picture;
    _corner ctrlSetTextColor _behind;
    _corner
}
