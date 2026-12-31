// Draws a shared line, arrow or area: [map, points, colour, shape, thick].
params ["_map", "_points", "_colour", ["_shape", "line"], ["_thick", true]];
if (count _points < 2) exitWith {};
private _metres = ((_map ctrlMapScreenToWorld [0, 0]) distance2D (_map ctrlMapScreenToWorld [0, pixelH])) max 0.01; // one pixel
private _path = [_points, _points + [_points select 0]] select (_shape == "area" && {count _points > 2});
private _parts = [];
for "_i" from 1 to (count _path - 1) do {_parts pushBack [_path select (_i - 1), _path select _i]};
if (_shape == "arrow") then {
    private _tip = _path select -1;
    private _back = _tip getDir (_path select -2);
    {_parts pushBack [_tip, _tip getPos [_metres * 18, _back + _x]]} forEach [-32, 32];
};

private _width = [3, 6] select _thick;
{_map drawLine [_x select 0, _x select 1, _colour, _width]} forEach _parts;
