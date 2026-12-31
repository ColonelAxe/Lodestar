#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Every frame: the 3D tables near the player.
// Keeps in LODESTAR_picks what stands on them, so you can point at it: [kind, group, name, position, spot ASL, table size].
LODESTAR_picks = [];
if (LODESTAR_tables isEqualTo [] || {isNull player}) exitWith {};
{
    _x params ["_distance", "_index", "_post"];
    private _screen = _post select POST_SCREENS select _index;
    _screen params ["_object", "", "", "", "_centre", "_metres", "", "_size", "_lift", "", ["_offset", [0, 0]]];
    private _side = _post select POST_SIDE;
    if (isNull _object || {_side != sideUnknown && {side group player != _side}}) then {continue};

    // The terrain is worked out once per view, then only drawn.
    private _view = [_centre, _metres, _size, _lift, getPosASL _object, getDir _object, _offset];
    private _cache = _object getVariable ["LODESTAR_table", [[], []]];
    if ((_cache select 0) isNotEqualTo _view) then {
        _cache = [_view, [_object, _centre, _metres, _size, _lift, _offset] call LODESTAR_fnc_tableLines];
        _object setVariable ["LODESTAR_table", _cache];
    };
    (_cache select 1) params ["_lines", "_frame", "_placing"];
    {drawLine3D _x} forEach _frame;
    if (_distance < 8) then {
        {drawLine3D _x} forEach _lines;
    } else {
        // Farther away, half the lines look the same.
        {if (floor (_forEachIndex / 26) % 2 == 0) then {drawLine3D _x}} forEach _lines;
    };

    _placing params ["_base", "_heading", "_scale", "_rise", "_low"];
    private _half = _metres / 2;
    private _cos = cos _heading;
    private _sin = sin _heading;
    // Things close together get their names at different heights, so each one can be read.
    private _names = [];
    private _stack = {
        params ["_spot"];
        private _near = {_x distance2D _spot < _size * 0.22} count _names;
        _names pushBack _spot;
        (_near min 5) * _size * 0.09
    };
    private _ends = []; // where the newest symbol stands
    private _symbol = {
        params ["_position", "_icon", "_name", "_colour", "_lift", ["_tint", [1,1,1,1]], ["_kind", ""], ["_group", grpNull]];
        private _east = (_position select 0) - (_centre select 0);
        private _north = (_position select 1) - (_centre select 1);
        _ends = [];
        if (abs _east > _half || {abs _north > _half}) exitWith {};
        private _x = _east * _scale;
        private _y = _north * _scale;
        private _ground = [
            (_base select 0) + _x * _cos + _y * _sin,
            (_base select 1) - _x * _sin + _y * _cos,
            (_base select 2) + 0.03 + ((getTerrainHeightASL _position max 0) - _low) * _rise
        ];
        _ends = _ground;
        private _top = _ground vectorAdd [0, 0, _lift + ([_ground] call _stack)];
        drawLine3D [ASLToAGL _ground, ASLToAGL _top, _colour, 4];
        drawIcon3D [_icon, _tint, ASLToAGL _top, 0.8, 0.8, 0, _name, 2, 0.028, FONT_TEXT, "right"];
        if (_kind != "") then {LODESTAR_picks pushBack [_kind, _group, _name, _position select [0, 2], _top, _size]};
    };
    // While a black box plays, the table shows that and nothing else.
    private _replay = (missionNamespace getVariable ["LODESTAR_replays", []]) findIf {_x select 0 == _post select POST_ID};
    if (_replay >= 0) then {
        (LODESTAR_replays select _replay) params ["", "_id", "_start"];
        private _record = LODESTAR_records getOrDefault [_id, []];
        if (_record isNotEqualTo []) then {[_record select REC_DATA, _start, _placing, _centre, _metres, _size] call LODESTAR_fnc_drawTape};
        continue;
    };
    [_placing, _centre, _metres, _size] call LODESTAR_fnc_drawWar;
    // Vehicles stand on the table as small models. Aircraft hang above the ground, higher when they fly higher.
    private _holos = ["holos"] call LODESTAR_fnc_pref;
    // Vehicles close together step aside, so each one can be seen. A thin line leads to the real spot.
    private _length = _size * 0.11;
    private _spots = [];
    private _free = {
        params ["_want"];
        private _found = _want;
        for "_i" from 0 to 24 do {
            private _ring = ceil (_i / 8);
            _found = _want vectorAdd [sin (_i * 45 + _ring * 20) * _ring * _length, cos (_i * 45 + _ring * 20) * _ring * _length, 0];
            if (_spots findIf {_x distance2D _found < _length * 0.95} < 0) exitWith {};
        };
        _spots pushBack _found;
        _found
    };
    private _model = {
        params ["_vehicle", "_name", ["_group", grpNull]];
        private _position = getPosASLVisual _vehicle;
        private _east = (_position select 0) - (_centre select 0);
        private _north = (_position select 1) - (_centre select 1);
        if (abs _east > _half || {abs _north > _half}) exitWith {true}; // off the table: draw nothing
        private _x = _east * _scale;
        private _y = _north * _scale;
        private _surface = getTerrainHeightASL _position max 0;
        private _ground = [
            (_base select 0) + _x * _cos + _y * _sin,
            (_base select 1) - _x * _sin + _y * _cos,
            (_base select 2) + 0.03 + (_surface - _low) * _rise
        ];
        private _above = (_position select 2) - _surface;
        private _lift = if (_above > 5) then {_size * (0.05 + 0.2 * (_above / 500 min 1))} else {0};
        private _place = ([_ground] call _free) vectorAdd [0, 0, _lift];
        if !([_object, _vehicle, _place, getDirVisual _vehicle + _heading, _length] call LODESTAR_fnc_drawHolo) exitWith {false};
        if (_lift > 0 || {_place distance2D _ground > 0.01}) then {drawLine3D [ASLToAGL _ground, ASLToAGL _place, [FRIENDLY,0.7], 4]};
        if (_name != "") then {
            LODESTAR_picks pushBack ["SQUAD", _group, _name, _position select [0, 2], _place, _size];
            drawIcon3D ["", [1,1,1,1], ASLToAGL (_place vectorAdd [0, 0, _size * 0.07]), 0, 0, 0, _name, 2, 0.028, FONT_TEXT, "center"];
        };
        true
    };
    {
        _x params ["_name", "_group", "_vehicle", "_type", "", "", "", "_shape"];
        if (!isNull _vehicle && {!_holos || {_shape == ""} || {!([_vehicle, _name, _group] call _model)}}) then {
            private _drawn = _shape != "" && {["shapes"] call LODESTAR_fnc_pref};
            private _icon = format ["\x\lodestar\addons\main\ui\%1_%2_ca.paa", ["friend", "veh"] select _drawn, [_type, _shape] select _drawn];
            [getPosASLVisual _vehicle, _icon, _name, [FRIENDLY,1], _size * 0.14, [[1,1,1,1], [FRIENDLY,1]] select _drawn, "SQUAD", _group] call _symbol;
        };
    } forEach LODESTAR_tracks;
    if (_holos) then {
        {if (!isNull (_x select 0)) then {[_x select 0, ""] call _model}} forEach LODESTAR_vehicles;
    };
    {
        private _data = _x select REC_DATA;
        switch (_x select REC_KIND) do {
            case "CONTACT": {
                [_data select 1, format ["\x\lodestar\addons\main\ui\hostile_%1_ca.paa", _data select 0], _data select 2, [HOSTILE,1], _size * 0.14, [1,1,1,1], "CONTACT"] call _symbol;
            };
            case "ALERT": {
                [_data select 1, UI(ping), _data select 0, [HOSTILE,1], _size * 0.14, [HOSTILE,1], "CONTACT"] call _symbol;
            };
            case "MARKER": {
                private _colour = (_data select 2) call LODESTAR_fnc_colour;
                [_data select 1, (_data select 0) call LODESTAR_fnc_markerIcon, _data select 3, _colour, _size * 0.12, _colour] call _symbol;
            };
            case "ORDER": {
                if (_data select ORDER_STATE != "DONE") then {[_data select 3, UI(order), _data select 2, [GOLD,1], _size * 0.18] call _symbol;
                    // A line from the squad to where it goes.
                    private _going = LODESTAR_picks findIf {_x select 0 == "SQUAD" && {_x select 1 == _data select 0}};
                    private _to = _ends;
                    if (_going >= 0 && {_to isNotEqualTo []}) then {drawLine3D [ASLToAGL (LODESTAR_picks select _going select 4), ASLToAGL _to, [GOLD,0.7], 4]};
                };
            };
        };
    } forEach values LODESTAR_records;
} forEach LODESTAR_tables;
