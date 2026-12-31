// Is there room to land? [place, radius] gives [0 clear, 1 tight or 2 not safe, slope in degrees, obstacles, on water]
// Obstacles, nearest first: [[metres from the middle, name, height, place], ...]
params ["_place", "_round"];
_place = _place select [0, 2];
// The steepest line through the middle, out of four.
private _heights = [0, 1, 2, 3, 4, 5, 6, 7] apply {getTerrainHeightASL (_place getPos [_round, _x * 45])};
private _slope = 0;
for "_i" from 0 to 3 do {_slope = _slope max (abs ((_heights select _i) - (_heights select (_i + 4))) atan2 (2 * _round))};
private _found = [];
private _add = {
    params ["_thing", "_name"];
    if (isNull _thing || {isObjectHidden _thing} || {_thing == vehicle player} || {_found findIf {_x select 4 == _thing} >= 0}) exitWith {};
    (0 boundingBoxReal _thing) params ["_low", "_high"];
    private _tall = (_high select 2) - (_low select 2);
    if (_tall < 0.6) exitWith {};
    // To its nearest edge, more or less. A tree counts from its trunk with a bit of crown.
    private _half = if (_name == "Tree") then {1.5} else {(((_high select 0) - (_low select 0)) min ((_high select 1) - (_low select 1))) / 2};
    _found pushBack [0 max (round ((_thing distance2D _place) - _half)), _name, round _tall, getPosVisual _thing, _thing];
};
{
    _x params ["_types", "_name"];
    {[_x, _name] call _add} forEach nearestTerrainObjects [_place, _types, _round * 1.7, false, true];
} forEach [
    [["TREE", "SMALL TREE"], "Tree"], [["HOUSE", "BUILDING", "CHURCH", "CHAPEL", "RUIN", "BUNKER", "FORTRESS", "HOSPITAL", "TRANSMITTER", "WATERTOWER", "LIGHTHOUSE", "STACK"], "Building"],
    [["POWER LINES", "POWERWIND", "POWERSOLAR"], "Power line"], [["ROCK", "ROCKS"], "Rock"], [["WALL", "FENCE"], "Wall"]
];
{
    _x params ["_type", "_name"];
    {
        if (!(_x isKindOf "HeliH") && {!(_x isKindOf "CAManBase")}) then {[_x, _name] call _add};
    } forEach nearestObjects [_place, [_type], _round * 1.7];
} forEach [["LandVehicle", "Vehicle"], ["Air", "Aircraft"], ["House", "Building"], ["Strategic", "Object"], ["NonStrategic", "Object"]];
_found sort true;
private _water = surfaceIsWater _place;
private _nearest = (_found param [0, [1e9]]) select 0;
private _verdict = switch (true) do {
    case (_water || {_slope > 12} || {_nearest < _round}): {2};
    case (_slope > 7 || {_found isNotEqualTo []}): {1};
    default {0};
};
[_verdict, _slope, _found apply {_x select [0, 4]}, _water]
