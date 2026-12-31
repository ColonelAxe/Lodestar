#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Every frame: the ground of the campaign on a 3D table. [placing, centre, metres, size]
params ["_placing", "_centre", "_metres", "_size"];
private _war = [] call LODESTAR_fnc_war;
if (_war isEqualTo []) exitWith {};
_placing params ["_base", "_heading", "_scale", "_rise", "_low"];
private _half = _metres / 2;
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
private _on = {abs ((_this select 0) - (_centre select 0)) < _half && {abs ((_this select 1) - (_centre select 1)) < _half}};
{
    _x params ["_name", "_place", "_radius", "_state"];
    if (_place call _on) then {
        private _colour = ([_state] call LODESTAR_fnc_warLook) select 1;
        // On a table that shows the whole map a town would be a dot, so the ring keeps a size you can see.
        private _round = _radius max (_metres * 0.025);
        private _last = [];
        for "_i" from 0 to 20 do {
            private _east = (_place select 0) + _round * sin (_i * 18);
            private _north = (_place select 1) + _round * cos (_i * 18);
            if !([_east, _north] call _on) then {_last = []; continue};
            private _point = [_east, _north] call _spot;
            if (_last isNotEqualTo []) then {drawLine3D [_last, _point, _colour, 7]};
            _last = _point;
        };
        private _top = [_place select 0, _place select 1, _size * 0.05] call _spot;
        drawLine3D [_place call _spot, _top, _colour, 5];
        drawIcon3D ["", _colour, _top, 0, 0, 0, _name, 2, 0.026, FONT_TEXT, "center"];
    };
} forEach ([_war] call LODESTAR_fnc_warPlaces);
(_war select WAR_NEXT) params ["_text", "_world", "_place"];
if (_text != "" && {_world == worldName} && {_place isNotEqualTo []} && {_place call _on}) then {
    private _top = [_place select 0, _place select 1, _size * (0.16 + 0.01 * sin (diag_tickTime * 200))] call _spot;
    drawLine3D [_place call _spot, _top, [GOLD,1], 7];
    drawIcon3D [UI(target), [GOLD,1], _top, 1, 1, 0, format ["Next: %1", _text], 2, 0.032, FONT_TITLE, "right"];
};
