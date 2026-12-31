// What a map control shows now: [centre, height in metres].
params ["_map"];
// Just made or resized: it can't be measured yet, so this is the view it is about to get.
private _wanted = _map getVariable ["LODESTAR_wanted", []];
if (_wanted isNotEqualTo []) exitWith {[(_wanted select 0) select [0, 2], _wanted select 1]};
(ctrlPosition _map) params ["_x", "_y", "_w", "_h"];
private _top = _map ctrlMapScreenToWorld [_x + _w / 2, _y];
private _bottom = _map ctrlMapScreenToWorld [_x + _w / 2, _y + _h];
private _centre = _map ctrlMapScreenToWorld [_x + _w / 2, _y + _h / 2];
[[_centre select 0, _centre select 1], _top distance2D _bottom]
