#include "..\..\theme.hpp"
// Health in the thin line style: one bar with pointed ends that shrinks to its middle. [display, health from 0 to 1, colour]
params ["_display", "_health", "_colour"];
(_display getVariable "LODESTAR_parts" get "healthBar") params ["_left", "_fill", "_right"];
([_display, "health"] call LODESTAR_fnc_partGrid) params ["_x0", "_y0", "_uw", "_uh", "_w"];
private _half = 1.6 + 17.9 * _health;
{
    _x params ["_part", "_x", "_width"];
    _part ctrlSetPosition [_x0 + (_w / 2 + _x) * _uw, _y0 + 5.6 * _uh, _width * _uw, 3.6 * _uh];
    _part ctrlSetTextColor (if (_health > 0) then {_colour} else {[0,0,0,0]});
    _part ctrlCommit 0.3;
} forEach [[_left, -_half - 2, 2], [_fill, -_half, 2 * _half], [_right, _half, 2]];
