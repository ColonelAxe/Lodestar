#include "..\..\theme.hpp"
// What a pilot needs to know about the landing zone: [[text, colour], ...], or [] without one.
if (LODESTAR_zone isEqualTo []) exitWith {[]};
LODESTAR_zone params ["_place", "_round", "_check", "_better"];
_check params ["_verdict", "_slope", "_things", "_water"];
private _vehicle = vehicle player;
private _colour = [[GOOD,1], [GOLD,1], [HOSTILE,1]] select _verdict;
private _lines = [[format ["Landing zone: %1", ["clear", "tight", "not safe"] select _verdict], _colour]];

private _far = _vehicle distance2D _place;
private _above = round ((getPosASLVisual _vehicle select 2) - (getTerrainHeightASL _place max 0));
_lines pushBack [format ["%1, %2°, %3 m above it", if (_far < 1000) then {format ["%1 m", round (_far / 10) * 10]} else {format ["%1 km", (_far / 1000) toFixed 1]}, [_vehicle getDir _place] call LODESTAR_fnc_degrees, _above], [ICE,1]];

// Wind blows towards its vector. Pilots want to know where it comes from, and land against it.
private _speed = vectorMagnitude wind;
_lines pushBack (if (_speed < 1) then {["No wind", [ICE,1]]} else {
    private _from = ((-(wind select 0)) atan2 (-(wind select 1)) + 360) % 360;
    private _turn = (_from - getDirVisual _vehicle + 540) % 360 - 180;
    private _word = switch (true) do {
        case (abs _turn < 30): {"ahead"};
        case (abs _turn > 150): {"behind"};
        case (_turn < 0): {"the left"};
        default {"the right"};
    };
    [format ["Wind %1 m/s from %2, land %3°", round _speed, _word, [_from] call LODESTAR_fnc_degrees], [[ICE,1], [GOLD,1]] select (_speed > 10 || {abs _turn > 100 && {_speed > 4}})]
});

private _directions = ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"];
private _where = {_directions select (round (_this / 45) % 8)};
switch (true) do {
    case (_water): {_lines pushBack ["Water", _colour]};
    case (_things isNotEqualTo []): {
        (_things select 0) params ["_metres", "_name", "_tall", "_spot"];
        _lines pushBack [format ["%1 %2 m %3, %4 m high%5", _name, _metres, (_place getDir _spot) call _where, _tall, ["", format [", %1 more", count _things - 1]] select (count _things > 1)], _colour];
    };
    case (_slope > 7): {_lines pushBack [format ["Slope %1°", round _slope], _colour]};
};
private _sink = -(velocity _vehicle select 2);
if (_above < 60 && {_far < 300} && {_sink > 4}) then {
    _lines pushBack [format ["Too fast down: %1 m/s", round _sink], [HOSTILE,1]];
} else {
    if (_better isNotEqualTo [] && {_verdict > 0}) then {_lines pushBack [format ["Clear ground %1 m %2", _better select 0, (_better select 1) call _where], [GOOD,1]]};
};
_lines
