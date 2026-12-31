// The visor as this player arranged it: name -> [x, y, size, hidden, default rect, label]. [layout, width in grid units]
params ["_mode", "_w"];
private _saved = [[_mode] call LODESTAR_fnc_layoutKey] call LODESTAR_fnc_pref;
private _all = createHashMap;
{
    _x params ["_name", "_label", "_rect", "_hidden", ["_start", []]]; // the start place can have a size too
    (_saved getOrDefault [_name, []]) params [["_x1", -1], ["_y1", -1], ["_size", _start param [2, 1]], ["_hide", _hidden]];
    _rect params ["_x0", "_y0", "_pw", "_ph"];
    // Saved across the width of the screen as a share, so another resolution keeps the arrangement.
    private _place = if (_x1 < 0) then {[_start, [_x0, _y0]] select (_start isEqualTo [])} else {[_x1 * _w, _y1]};
    // Never out of view.
    _all set [_name, [0 max (_place select 0) min ((_w - _pw * _size) max 0), 0 max (_place select 1) min ((100 - _ph * _size) max 0), _size, _hide, _rect, _label]];
} forEach (_this call LODESTAR_fnc_layoutParts);
_all
