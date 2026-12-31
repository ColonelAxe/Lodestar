#include "..\..\shared.hpp"
// Turns a piece of terrain into lines above a table: [object, centre, metres, size, lift].
// Returns [lines, frame, code data for placing symbols]. A line is [from, to, colour, width], in AGL positions.
#define STEPS 26
params ["_object", "_centre", "_metres", "_size", "_lift", ["_offset", [0, 0]]];
private _base = _object modelToWorldWorld (_offset + [0]);
_base set [2, (getPosASL _object select 2) + _lift];
private _heading = getDir _object;
private _scale = _size / _metres;

private _heights = [];
private _low = 1e6;
private _high = -1e6;
for "_row" from 0 to STEPS do {
    private _line = [];
    for "_column" from 0 to STEPS do {
        private _height = getTerrainHeightASL [
            (_centre select 0) + (_column / STEPS - 0.5) * _metres,
            (_centre select 1) + (_row / STEPS - 0.5) * _metres
        ] max 0; // the sea is flat
        _low = _low min _height;
        _high = _high max _height;
        _line pushBack _height;
    };
    _heights pushBack _line;
};
// Hills are drawn up to three times as tall, but never taller than a third of the table.
private _rise = (_scale * 3) min (_size * 0.33 / (1 max (_high - _low)));

private _place = {
    // Terrain offset from the centre, in metres, and height above the lowest point, to a spot above the table.
    params ["_east", "_north", "_up"];
    private _x = _east * _scale;
    private _y = _north * _scale;
    ASLToAGL [
        (_base select 0) + _x * cos _heading + _y * sin _heading,
        (_base select 1) - _x * sin _heading + _y * cos _heading,
        (_base select 2) + 0.03 + _up * _rise
    ]
};

// Deep colours: daylight washes pale lines out to white.
private _colour = {
    private _light = (_this - _low) / (1 max (_high - _low));
    [0.02 + 0.1 * _light, 0.22 + 0.33 * _light, 0.75 + 0.25 * _light, 0.75 + 0.25 * _light]
};
private _lines = [];
{
    private _row = _forEachIndex;
    private _north = (_row / STEPS - 0.5) * _metres;
    private _previous = [];
    {
        private _point = [(_forEachIndex / STEPS - 0.5) * _metres, _north, _x - _low] call _place;
        if (_previous isNotEqualTo []) then {
            _lines pushBack [_previous, _point, _x call _colour, 4];
        };
        _previous = _point;
    } forEach _x;
} forEach _heights;

// Every other line the other way, so it reads as ground from the side too.
for "_column" from 0 to STEPS step 2 do {
    private _east = (_column / STEPS - 0.5) * _metres;
    private _previous = [];
    {
        private _height = _x select _column;
        private _point = [_east, (_forEachIndex / STEPS - 0.5) * _metres, _height - _low] call _place;
        if (_previous isNotEqualTo []) then {_lines pushBack [_previous, _point, _height call _colour, 4]};
        _previous = _point;
    } forEach _heights;
};

private _half = _metres / 2;
private _corners = [[-_half, -_half, 0], [_half, -_half, 0], [_half, _half, 0], [-_half, _half, 0]] apply {_x call _place};
private _frame = [];
for "_i" from 0 to 3 do {_frame pushBack [_corners select _i, _corners select ((_i + 1) % 4), [0.05, 0.5, 1, 1], 7]};
[_lines, _frame, [_base, _heading, _scale, _rise, _low]]
