#include "..\..\theme.hpp"
// A flat surface with four smooth round corners and no outline. Returns its parts, so a button can change their colour.
// [display, layer, rect, fill, colour that matters (optional), unused, corner size]
// A colour other than the plain grey becomes a bar along the left side.
params ["_display", "_layer", "_rect", ["_fill", [RAISED,1]], ["_line", [OUTLINE,1]], ["_behind", [SCREEN,1]], ["_cut", 1.2]];
([_display, _layer] call LODESTAR_fnc_partGrid) params ["_x0", "_y0", "_uw", "_uh"];
// On whole pixels, so every edge is sharp and the parts meet without a seam.
private _snapX = {(round ((_x0 + _this * _uw - safeZoneX) / pixelW) * pixelW + safeZoneX - _x0) / _uw};
private _snapY = {(round ((_y0 + _this * _uh - safeZoneY) / pixelH) * pixelH + safeZoneY - _y0) / _uh};
_rect params ["_left", "_top", "_w", "_h"];
private _right = (_left + _w) call _snapX;
private _bottom = (_top + _h) call _snapY;
_left = _left call _snapX;
_top = _top call _snapY;
_cut = _cut min (_h / 2) min (_w / 2);
private _x1 = (_left + _cut) call _snapX;
private _x2 = (_right - _cut) call _snapX;
private _y1 = (_top + _cut) call _snapY;
private _y2 = (_bottom - _cut) call _snapY;

// Parts of a solid surface overlap by one pixel, so no hairline shows between them.
private _px = [0, pixelW / _uw] select ((_fill select 3) in [0, 1]);
private _py = [0, pixelH / _uh] select ((_fill select 3) in [0, 1]);
private _parts = [];
{
    private _plate = [_display, _layer, "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
    _plate ctrlSetBackgroundColor _fill;
    _parts pushBack _plate;
} forEach [
    [_x1 - _px, _top, _x2 - _x1 + 2 * _px, _y1 - _top + _py],
    [_left, _y1 - _py, _right - _left, _y2 - _y1 + 2 * _py],
    [_x1 - _px, _y2 - _py, _x2 - _x1 + 2 * _px, _bottom - _y2 + _py]
];
{
    _x params ["_picture", "_place"];
    private _corner = [_display, _layer, "LODESTAR_Picture", _place] call LODESTAR_fnc_create;
    _corner ctrlSetText _picture;
    _corner ctrlSetTextColor _fill;
    _parts pushBack _corner;
} forEach [
    [UI(fill_tl), [_left, _top, _x1 - _left, _y1 - _top]],
    [UI(fill_tr), [_x2, _top, _right - _x2, _y1 - _top]],
    [UI(fill_bl), [_left, _y2, _x1 - _left, _bottom - _y2]],
    [UI(fill_br), [_x2, _y2, _right - _x2, _bottom - _y2]]
];
if !((_line select [0, 3]) in [[OUTLINE], [HOLO], _fill select [0, 3]]) then {
    private _bar = [_display, _layer, "LODESTAR_Fill", [_left, _y1, 0.4, _y2 - _y1]] call LODESTAR_fnc_create;
    _bar ctrlSetBackgroundColor _line;
};
_parts
