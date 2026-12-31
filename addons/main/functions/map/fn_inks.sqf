#include "..\..\theme.hpp"
// Every colour as a small square, eight in a row: [display, layer, [x, y, width], chosen one, what a click runs]
params ["_display", "_layer", "_place", "_chosen", "_pick", ["_columns", 8]];
_place params ["_left", "_top", "_w"];
private _cw = _w / _columns;
{
    private _on = _chosen == _x;
    private _rect = [_left + (_forEachIndex % _columns) * _cw, _top + floor (_forEachIndex / _columns) * 3, _cw - 0.5, 2.6];
    private _back = [_display, _layer, "LODESTAR_Fill", _rect] call LODESTAR_fnc_create;
    _back ctrlSetBackgroundColor ([[OUTLINE,0.8], [ROW,1]] select _on);
    _rect params ["_sx", "_sy", "_sw", "_sh"];
    private _edge = [0.15, 0.6] select _on;
    private _fill = [_display, _layer, "LODESTAR_Fill", [_sx + _edge, _sy + _edge, _sw - _edge * 2, _sh - _edge * 2]] call LODESTAR_fnc_create;
    _fill ctrlSetBackgroundColor (_x call LODESTAR_fnc_colour);
    private _button = [_display, _layer, "LODESTAR_Button", _rect] call LODESTAR_fnc_create;
    _button setVariable ["LODESTAR_pick", ["colour", _x]];
    _button ctrlAddEventHandler ["ButtonClick", _pick];
} forEach (call LODESTAR_fnc_colours);
