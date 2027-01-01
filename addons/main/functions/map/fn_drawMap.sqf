#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Draw event of every Lodestar map, and of the normal game map, which only gets what players put on it.
params ["_map"];
private _normal = _map getVariable ["LODESTAR_normalMap", false];
if (_normal && {!(missionNamespace getVariable ["LODESTAR_showOnMap", false])}) exitWith {};
private _segments = 0;
// On the game's light map the names get a dark edge, and friendly shapes a darker blue.
private _light = _normal || {_map getVariable ["LODESTAR_light", false]};
private _shadow = [0, 2] select _light;
private _friend = [[FRIENDLY,1], [0,0.3,0.62,1]] select _light;
private _selected = _map getVariable ["LODESTAR_selected", grpNull];
private _size = _map getVariable ["LODESTAR_symbolSize", 34];

{
    (_x select REC_DATA) params ["_first", "_second", "_third", "_position", "", "_state"];
    switch (_x select REC_KIND) do {
        case "LINE": {
            _segments = _segments + count _first;
            [_map, _first, (_x select REC_DATA param [1, "gold"]) call LODESTAR_fnc_colour, _x select REC_DATA param [2, "line"], _segments < 2000] call LODESTAR_fnc_drawShape;
            if (_x select REC_DATA param [2, "line"] == "route") then {
                private _ink = (_x select REC_DATA param [1, "gold"]) call LODESTAR_fnc_colour;
                {_map drawIcon [UI(diamond), _ink, _x, 15, 15, 0, str (_forEachIndex + 1), 2, 0.05, FONT_TITLE, "right"]} forEach _first;
            };
        };
        case "MARKER": {
            _map drawIcon [_first call LODESTAR_fnc_markerIcon, _third call LODESTAR_fnc_colour, _second, _size, _size, _x select REC_DATA param [4, 0], _position, 1, 0.052, FONT_TITLE, "right"];
        };
        case "ORDER": {
            if (_state != "DONE") then {
                if (!isNull _first) then {_map drawLine [getPosVisual vehicle leader _first, _position, [GOLD,0.8]]};
                _map drawIcon [UI(target), [1,1,1,1], _position, _size * 1.9, _size * 1.9, 0, format ["%1, %2", _third, _second], _shadow, 0.052, FONT_TEXT, "right"];
                _map drawIcon [UI(order), [1,1,1,1], _position, _size * 0.8, _size * 0.8, 0];
            };
        };
        case "CONTACT": {
            _map drawIcon [
                format ["\x\lodestar\addons\main\ui\hostile_%1_ca.paa", _first], [1,1,1,1], _second, _size, _size, 0,
                format ["%1, %2", _third, _x select REC_TIME], _shadow, 0.048, FONT_TEXT, "right"
            ];
        };
        case "PHOTO": {
            _map drawIcon [UI(icon_photos), [HOLO,1], _second, _size * 0.8, _size * 0.8, 0];
            _map drawArrow [_second, _second vectorAdd ((_x select REC_DATA select 2) vectorMultiply 60), [HOLO,1]];
        };
        case "PING": {
            private _age = CBA_missionTime - (_x param [6, 0]);
            private _pulse = _size * (1 + (_age % 1));
            _map drawIcon [UI(ping), [HOLO,1.2 - (_age % 1)], _first, _pulse, _pulse, 0, _x select REC_AUTHOR, _shadow, 0.052, FONT_TEXT, "right"];
        };
    };
} forEach values LODESTAR_records;

[_map, _size, _shadow] call LODESTAR_fnc_drawSensors;
if (_normal) exitWith {};
if !(_map getVariable ["LODESTAR_tracker", false]) then {
    [_map, _size, _shadow] call LODESTAR_fnc_drawWarMap;
    [_map, _size, _shadow] call LODESTAR_fnc_drawTapeMap;
};

private _metres = ([_map] call LODESTAR_fnc_getMapView) select 1;
if (!_light) then {[_map, _metres] call LODESTAR_fnc_drawPlaces};

private _tracker = _map getVariable ["LODESTAR_tracker", false];
if (_tracker) then {
    // The visor's small map: everyone close by. Farther than the range: on the edge, so the direction still shows.
    (getPosVisual vehicle player) params ["_east", "_north"];
    private _reach = 0.94 * (["range"] call LODESTAR_fnc_pref);
    {
        _x params ["_target", "_colour", "_picture"];
        private _isUnit = _target isEqualType objNull;
        if (_isUnit && {_light}) then {_colour = _friend};
        (if (_isUnit) then {getPosVisual _target} else {_target}) params ["_x1", "_y1"];
        private _away = [_x1 - _east, _y1 - _north, 0];
        if (vectorMagnitude _away > _reach) then {_away = (vectorNormalized _away) vectorMultiply _reach};
        private _place = [_east + (_away select 0), _north + (_away select 1)];
        _map drawIcon [format ["\x\lodestar\addons\main\ui\%1_ca.paa", _picture], _colour, _place, 16, 16, if (_isUnit) then {getDirVisual _target} else {0}];
    } forEach LODESTAR_blips;
};
private _gold = [GOLD,1];
private _showMe = _map getVariable ["LODESTAR_showMe", false];
private _arrow = true; // your own vehicle in gold replaces the arrow
private _tracks = [LODESTAR_tracks, []] select _tracker;
// Your own unit and the selected one go first, so they keep their symbol.
private _mine = group player;
_tracks = (_tracks select {(_x select TRK_GROUP) in [_mine, _selected]}) + (_tracks select {!((_x select TRK_GROUP) in [_mine, _selected])});
private _near = _metres / ((ctrlPosition _map select 3) max 0.01) * safeZoneH * _size * 0.0009;
private _spots = [];
private _piles = [];
{
    private _vehicle = _x select TRK_VEHICLE;
    private _place = getPosVisual _vehicle;
    private _on = if (isNull _vehicle || {(_x select TRK_GROUP) in [_mine, _selected]}) then {-1} else {_spots findIf {_x distance2D _place < _near}};
    if (_on >= 0) then {_piles set [_on, (_piles select _on) + 1]};
    // A piled one keeps its row but counts as nowhere, so nothing piles up on it.
    _spots pushBack ([_place, [-1e6, -1e6, 0]] select (_on >= 0 || {isNull _vehicle}));
    _piles pushBack ([0, -1] select (_on >= 0));
} forEach _tracks;
// The Star Wars pictures have more in them: a bit larger, and a lighter ink so the lines show.
private _pale = [_friend, [0.32, 0.53, 0.74, 1]] select _light;
private _shapes = !_tracker && {["shapes"] call LODESTAR_fnc_pref};
{
    _x params ["_name", "_group", "_vehicle", "_symbol", "", "", "", "_shape"];
    if (!isNull _vehicle) then {
        private _position = getPosVisual _vehicle;
        // Units on top of each other share one symbol: the first one's, with how many more there are.
        private _others = _piles select _forEachIndex;
        if (_others < 0) then {continue};
        if (_others > 0) then {_name = format ["%1 +%2", _name, _others]};
        if (_group == _selected) then {_map drawIcon [UI(bracket), [GOLD,1], _position, _size * 1.7, _size * 1.7, 0]};
        if (_shapes && {_shape != ""}) then {
            private _own = _showMe && {_vehicle == objectParent player};
            if (_own) then {_arrow = false};
            private _wars = _shape select [0, 3] == "sw_";
            private _big = _size * ([1.3, 1.65] select _wars);
            _map drawIcon [format ["\x\lodestar\addons\main\ui\veh_%1_ca.paa", _shape], [[_friend, _pale] select _wars, _gold] select _own, _position, _big, _big, getDirVisual _vehicle, _name, [0, _shadow] select _own, 0.052, FONT_TEXT, "right"];
        } else {
            _map drawIcon [format ["\x\lodestar\addons\main\ui\friend_%1_ca.paa", _symbol], [1,1,1,1], _position, _size, _size, 0, _name, _shadow, 0.052, FONT_TEXT, "right"];
        };
    };
} forEach _tracks;
// The other vehicles of those groups, without a name.
if (_shapes) then {
    {
        _x params ["_vehicle", "_shape"];
        if (!isNull _vehicle && {private _place = getPosVisual _vehicle; _spots findIf {_x distance2D _place < _near} < 0}) then {
            private _wars = _shape select [0, 3] == "sw_";
            private _big = _size * ([1.1, 1.45] select _wars);
            _map drawIcon [format ["\x\lodestar\addons\main\ui\veh_%1_ca.paa", _shape], [_friend, _pale] select _wars, getPosVisual _vehicle, _big, _big, getDirVisual _vehicle];
        };
    } forEach LODESTAR_vehicles;
};

// The landing zone, for whoever set it.
if (_showMe && {LODESTAR_zone isNotEqualTo []}) then {
    LODESTAR_zone params ["_zone", "_round", "_check"];
    private _ink = [[GOOD,1], [GOLD,1], [HOSTILE,1]] select (_check select 0);
    _map drawEllipse [_zone, _round, _round, 0, _ink, ""];
    _map drawIcon [UI(mark_landing), _ink, _zone, _size, _size, 0, "Landing zone", _shadow, 0.052, FONT_TITLE, "right"];
};

// You, the way to the next point of your flight path, and the line being drawn right now.
if (_showMe) then {
    if (LODESTAR_nav isNotEqualTo []) then {
        LODESTAR_nav params ["_next"];
        _map drawLine [getPosVisual vehicle player, _next, [GOLD,1], 4];
        _map drawIcon [UI(target), [GOLD,1], _next, _size * 1.3, _size * 1.3, 0];
    };
    if (_arrow) then {_map drawIcon [UI(arrow), [GOLD,1], getPosVisual vehicle player, 26, 26, getDirVisual vehicle player]};
};
(_map getVariable ["LODESTAR_style", ["gold", "line", "", 0]]) params ["_colour", "_shape", "_marker", "_direction"];
private _spot = _map getVariable ["LODESTAR_spot", []];
if (_spot isNotEqualTo []) then {
    private _pulse = _size * (1.4 + (diag_tickTime % 1) * 0.6);
    _map drawIcon [UI(ping), [GOLD,1], _spot, _pulse, _pulse, 0, if (_map getVariable ["LODESTAR_hook", false]) then {
        // Measuring: how far, which way.
        _map drawLine [getPosVisual vehicle player, _spot, [[ICE,0.8], [0.1,0.2,0.3,0.9]] select _light, 3];
        format ["%1 km, %2°, grid %3", ((player distance2D _spot) / 1000) toFixed 1, [player getDir _spot] call LODESTAR_fnc_degrees, mapGridPosition _spot]
    } else {format ["Grid %1", mapGridPosition _spot]}, 2, 0.052, FONT_TITLE, "right"];
};
private _sketch = _map getVariable ["LODESTAR_sketch", []];
if (_sketch isNotEqualTo []) then {
    [_map, _sketch, _colour call LODESTAR_fnc_colour, _shape] call LODESTAR_fnc_drawShape;
    if (count _sketch < 40) then {{_map drawIcon [UI(diamond), [ICE,1], _x, 9, 9, 0]} forEach _sketch};
};
private _mark = _map getVariable ["LODESTAR_mark", []];
if (_mark isNotEqualTo []) then {
    if (_marker == "") then {
        _map drawIcon [UI(order), [1,1,1,1], _mark, 30, 30, 0];
    } else {
        _map drawIcon [_marker call LODESTAR_fnc_markerIcon, _colour call LODESTAR_fnc_colour, _mark, _size, _size, _direction];
    };
    private _first = _map getVariable ["LODESTAR_markFrom", grpNull];
    if (!isNull _first) then {_map drawLine [getPosVisual vehicle leader _first, _mark, [GOLD,1]]};
};
