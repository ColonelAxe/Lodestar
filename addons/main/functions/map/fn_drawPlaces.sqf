#include "..\..\theme.hpp"
// Place names in light text on the dark map. The game writes its own in black, whatever colours a map asks for.
// [map, how many metres its height covers]
params ["_map", "_metres"];
if (isNil "LODESTAR_places") then {
    private _middle = [worldSize / 2, worldSize / 2];
    LODESTAR_places = [];
    {
        _x params ["_types", "_upTo", "_height"];
        {
            if (text _x != "") then {LODESTAR_places pushBack [text _x, (locationPosition _x) select [0, 2], _upTo, _height]};
        } forEach nearestLocations [_middle, _types, worldSize];
    } forEach [
        [["NameCityCapital", "NameCity"], 1e9, 0.06],
        [["NameVillage", "Airport"], 12000, 0.052],
        [["NameLocal", "NameMarine"], 5000, 0.045]
    ];
};
{
    _x params ["_name", "_place", "_upTo", "_height"];
    // Just above the game's own name, and only when there is room for it.
    if (_metres < _upTo) then {
        _map drawIcon ["#(argb,8,8,3)color(0,0,0,0)", [ICE,1], [_place select 0, (_place select 1) + _metres * 0.02], 0, 0, 0, _name, 2, _height, FONT_TITLE, "center"];
    };
} forEach LODESTAR_places;
