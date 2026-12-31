#include "..\..\theme.hpp"
// Names on a photo, where those things stood: [display, layer, [left, top, width, height], seen]
params ["_display", "_layer", "_rect", "_seen"];
_rect params ["_x0", "_y0", "_w", "_h"];
private _taken = [];
{
    _x params ["_name", "_across", "_down", "_metres"];
    private _x = _x0 + _across * _w;
    private _y = _y0 + _down * _h;
    // Close by looks bigger.
    private _size = 2 max (60 / (_metres max 1)) min 7;
    {
        private _line = [_display, _layer, "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
        _line ctrlSetBackgroundColor [GOLD,0.9];
    } forEach [[_x - _size / 2, _y - _size / 2, _size * 0.3, 0.2], [_x - _size / 2, _y - _size / 2, 0.2, _size * 0.3], [_x + _size * 0.2, _y + _size / 2, _size * 0.3 + 0.2, 0.2], [_x + _size / 2, _y + _size * 0.2, 0.2, _size * 0.3]];
    private _text = format ["%1, %2 m", _name, _metres];
    private _wide = 1.2 * count _text;
    private _left = if (_across > 0.7) then {_x - _size / 2 - _wide} else {_x + _size / 2 + 0.4};
    // Names that would lie on top of each other go one below the other.
    private _row = _y - 1.4;
    while {_taken findIf {abs ((_x select 2) - _row) < 2.7 && {_left < _x select 1} && {_left + _wide > _x select 0}} >= 0} do {_row = _row + 2.8};
    _taken pushBack [_left, _left + _wide, _row];
    if (_row > _y0 + _h - 2.8) then {continue};
    private _tag = [_display, _layer, [_left, _row, _wide, 2.8], _text, 2.1, [GOLD,1], ["LEFT", "RIGHT"] select (_across > 0.7), true] call LODESTAR_fnc_text;
    _tag ctrlSetBackgroundColor [SCREEN,0.5];
} forEach _seen;
