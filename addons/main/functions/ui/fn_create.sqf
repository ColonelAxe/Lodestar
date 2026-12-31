// Creates one control on the display's own grid and remembers its layer.
// [display, layer, class, [x, y, w, h], group (optional)]
params ["_display", "_layer", "_class", "_rect", ["_group", controlNull]];
([_display, _layer] call LODESTAR_fnc_partGrid) params ["_x0", "_y0", "_uw", "_uh"];
_rect params ["_x", "_y", "_w", "_h"];

private _control = if (isNull _group) then {
    _display ctrlCreate [_class, -1]
} else {
    // Positions inside a group count from the corner of that group.
    _x0 = 0;
    _y0 = 0;
    _display ctrlCreate [_class, -1, _group]
};
_control ctrlSetPosition [_x0 + _x * _uw, _y0 + _y * _uh, _w * _uw, _h * _uh];
_control ctrlCommit 0;
if (isNull _group) then {
    (_display getVariable "LODESTAR_layers") getOrDefault [_layer, [], true] pushBack _control;
};
_control
