#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Every frame while a tape plays: the last minutes of someone on a 3D table. [data, start, placing, centre, metres, size]
params ["_data", "_start", "_placing", "_centre", "_metres", "_size"];
_data params ["_name", "", "_samples", "_seen"];
_placing params ["_base", "_heading", "_scale", "_rise", "_low"];
private _spot = {
    params ["_east", "_north", ["_up", 0]];
    private _x1 = (_east - (_centre select 0)) * _scale;
    private _y1 = (_north - (_centre select 1)) * _scale;
    ASLToAGL [
        (_base select 0) + _x1 * cos _heading + _y1 * sin _heading,
        (_base select 1) - _x1 * sin _heading + _y1 * cos _heading,
        (_base select 2) + 0.035 + ((getTerrainHeightASL [_east, _north] max 0) - _low) * _rise + _up
    ]
};
private _now = [_samples, _start] call LODESTAR_fnc_tapeNow;
([_samples, _now] call LODESTAR_fnc_tapeAt) params ["_x0", "_y0", "_direction", "_health"];
// The way they came: bright where they have been, faint where they still go, red where they were hit.
private _from = [];
private _before = 10;
{
    _x params ["_second", "_east", "_north", "", "_left"];
    private _to = [_east, _north] call _spot;
    if (_from isNotEqualTo [] && {_from distance _to > 0.002}) then {
        drawLine3D [_from, _to, if (_second > _now) then {[GOLD,0.25]} else {[[GOLD,1], [HOSTILE,1]] select (_left < _before)}, 6];
    };
    _from = _to;
    _before = _left;
} forEach _samples;
{
    _x params ["_second", "_type", "_east", "_north"];
    if (_second <= _now) then {
        private _foot = [_east, _north] call _spot;
        private _top = [_east, _north, _size * 0.08] call _spot;
        private _new = _now - _second < 15; // about two seconds of watching
        drawLine3D [_foot, _top, [HOSTILE,1], 4];
        drawIcon3D [format ["\x\lodestar\addons\main\ui\hostile_%1_ca.paa", _type], [1,1,1,[0.55, 1] select _new], _top, 0.7, 0.7, 0, ["", "Seen"] select _new, 2, 0.026, FONT_TEXT, "right"];
        // What they looked at, for a moment.
        if (_new) then {drawLine3D [[_x0, _y0, _size * 0.03] call _spot, _top, [HOSTILE,0.5], 3]};
    };
} forEach _seen;
private _foot = [_x0, _y0] call _spot;
private _head = [_x0, _y0, _size * 0.1] call _spot;
private _ended = _now >= 0;
private _colour = [[GOLD,1], [HOSTILE,1]] select (_ended || {_health < 5});
drawLine3D [_foot, _head, _colour, 8];
private _far = _metres * 0.05;
if (!_ended) then {drawLine3D [_head, [_x0 + _far * sin _direction, _y0 + _far * cos _direction, _size * 0.1] call _spot, _colour, 5]};
drawIcon3D [UI(diamond), _colour, _head, 0.6, 0.6, 0, if (_ended) then {format ["%1 fell here", _name]} else {format ["%1, %2 before", _name, [-_now] call LODESTAR_fnc_clock]}, 2, 0.032, FONT_TEXT, "right"];
