#include "..\..\theme.hpp"
// Thin line style: one mark for each round in the magazine, in up to three rows. [display, rounds, full magazine, colour]
params ["_display", "_rounds", "_full", "_colour"];
private _parts = _display getVariable "LODESTAR_parts";
(_parts get "weapon") params ["", "", "", "_mode", "", "_marks"];
// A belt has more rounds than there is room for. Then a mark stands for several.
private _each = ceil (_full / count _marks) max 1;
private _total = ceil (_full / _each);
private _lit = ceil (_rounds / _each);
if (_parts getOrDefault ["markTotal", -1] != _total) then {
    _parts set ["markTotal", _total];
    ([_display, "weapon"] call LODESTAR_fnc_partGrid) params ["_x0", "_y0", "_uw", "_uh", "_w"];
    private _rows = ceil (_total / 20) max 1;
    private _columns = ceil (_total / _rows) max 1;
    private _top = (_parts get "weaponTop") + 11;
    {
        private _column = _forEachIndex % _columns;
        _x ctrlSetPosition [_x0 + (_w - 11.4 - (_columns - _column) * 1.75) * _uw, _y0 + (_top + floor (_forEachIndex / _columns) * 2.2) * _uh];
        _x ctrlCommit 0;
    } forEach _marks;
    _mode ctrlSetPosition [_x0 + (_w - 46) * _uw, _y0 + (_top + _rows * 2.2) * _uh];
    _mode ctrlCommit 0;
};
{
    _x ctrlSetTextColor (switch (true) do {
        case (_forEachIndex < _lit): {_colour};
        case (_forEachIndex < _total): {[PALE,0.22]};
        default {[0,0,0,0]};
    });
} forEach _marks;
