// Gives the parts of a new visor display their own grid: [display, [[layer, part], ...]]
params ["_display", "_layers"];
(_display getVariable "LODESTAR_grid") params ["_x0", "_y0", "_uw", "_uh", "_w", "_h"];
private _layout = [call LODESTAR_fnc_layoutMode, _w] call LODESTAR_fnc_layout;
private _moved = createHashMap;
{
    _x params ["_layer", "_part"];
    if (_part in _layout) then {
        (_layout get _part) params ["_left", "_top", "_size", "", "_rect"];
        _moved set [_layer, [_x0 + (_left - _size * (_rect select 0)) * _uw, _y0 + (_top - _size * (_rect select 1)) * _uh, _uw * _size, _uh * _size, _w, _h]];
    };
} forEach _layers;
_display setVariable ["LODESTAR_moved", _moved];
