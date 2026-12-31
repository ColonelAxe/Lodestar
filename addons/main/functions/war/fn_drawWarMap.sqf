#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// The ground of the campaign on a map: [map, symbol size, shadow]
params ["_map", "_size", "_shadow"];
private _war = [] call LODESTAR_fnc_war;
if (_war isEqualTo []) exitWith {};
{
    _x params ["_name", "_centre", "_radius", "_state"];
    ([_state] call LODESTAR_fnc_warLook) params ["_word", "_colour"];
    private _soft = _colour select [0, 3];
    _map drawEllipse [_centre, _radius, _radius, 0, _soft + [0.16], "#(rgb,8,8,3)color(1,1,1,1)"];
    _map drawEllipse [_centre, _radius, _radius, 0, _colour, ""];
    _map drawIcon ["#(argb,8,8,3)color(0,0,0,0)", _colour, [_centre select 0, (_centre select 1) - _radius], 0, 0, 0, _word, _shadow, 0.045, FONT_TEXT, "center"];
} forEach ([_war] call LODESTAR_fnc_warPlaces);
(_war select WAR_NEXT) params ["_text", "_world", "_place"];
if (_text != "" && {_world == worldName} && {_place isNotEqualTo []}) then {
    private _pulse = _size * (1.5 + 0.3 * sin (diag_tickTime * 200));
    _map drawIcon [UI(target), [GOLD,1], _place, _pulse, _pulse, 0];
    // The words go above the ring of the place, clear of its name.
    private _zones = [_war] call LODESTAR_fnc_warPlaces;
    private _index = _zones findIf {_x select 1 distance2D _place < 20};
    private _above = if (_index < 0) then {0} else {(_zones select _index select 2) * 1.12};
    _map drawIcon ["#(argb,8,8,3)color(0,0,0,0)", [GOLD,1], [_place select 0, (_place select 1) + _above], 0, 0, 0, format ["Next: %1", _text], _shadow, 0.052, FONT_TITLE, "center"];
};
