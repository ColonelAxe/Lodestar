#include "..\..\theme.hpp"
// Builds the walking display once. Layers: visor, compass, tracker, squad, toast.
params ["_display"];
uiNamespace setVariable ["LODESTAR_hud", _display];
private _uh = safeZoneH / 100;
private _uw = _uh * 0.75;
private _w = safeZoneW / _uw;
_display setVariable ["LODESTAR_grid", [safeZoneX, safeZoneY, _uw, _uh, _w, 100]];
_display setVariable ["LODESTAR_layers", createHashMap];
// The game draws its own GPS panel at the bottom left; the tracker moves beside it.
private _aside = missionNamespace getVariable ["LODESTAR_aside", 0];
_display setVariable ["LODESTAR_aside", _aside];
[_display, ["compass", "health", "path", "toast", "status", "landing", "tracker", "radio", "squad", "weapon", "grenades", "speed", "height"] apply {[_x, _x]}] call LODESTAR_fnc_moveParts;
private _lines = ["lines"] call LODESTAR_fnc_pref;
private _parts = createHashMap;
_display setVariable ["LODESTAR_parts", _parts];

private _visor = [_display, "visor", "LODESTAR_Picture", [0, 0, _w, 100]] call LODESTAR_fnc_create;
_visor ctrlSetText UI(visor);

// Compass: 13 marks slide along the arc, one for each 10 degrees.
private _middle = _w / 2;
private _arc = [_display, "compass", "LODESTAR_Picture", [_middle - 32, 4, 64, 8]] call LODESTAR_fnc_create;
_arc ctrlSetText UI(compass);
private _needle = [_display, "compass", "LODESTAR_PictureKeep", [_middle - 1.2, 2.2, 2.4, 2.4]] call LODESTAR_fnc_create;
_needle ctrlSetText UI(chevron);
_needle ctrlSetTextColor [GOLD,1];
private _marks = [];
for "_i" from 0 to 12 do {
    private _tick = [_display, "compass", "LODESTAR_Fill", [0, 0, 0.25, 1.6]] call LODESTAR_fnc_create;
    _tick ctrlSetBackgroundColor [ICE,0.9];
    private _text = [_display, "compass", [0, 0, 8, 3], "", 2.6, [ICE,1], "CENTER", true] call LODESTAR_fnc_text;
    _marks pushBack [_tick, _text];
};
_parts set ["marks", _marks];

// Tracker: friends and reported contacts around the player.
// Always the standard Arma map, which reads best this small. North up, like the game's own; fn_drawMap puts the people on it.
private _range = ["range"] call LODESTAR_fnc_pref;
_parts set ["trackerMaps", [_display, "tracker", [8.2 + _aside, 65.2, 25.6], 2 * _range / 0.84, 18, true] call LODESTAR_fnc_roundMap];
_parts set ["trackerRange", _range];
_parts set ["grid", [_display, "tracker", [34 + _aside, 83, 26, 3.2], "", 2.7, [ICE,1], "LEFT", true] call LODESTAR_fnc_text];
_parts set ["range", [_display, "tracker", [34 + _aside, 86, 26, 3], "", 2.3, [ICE,1]] call LODESTAR_fnc_text];

// Your health: one wide bar at the top, or marks under the compass.
if (_lines) then {
    private _frame = [_display, "health", "LODESTAR_Picture", [_middle - 30, 4, 60, 8]] call LODESTAR_fnc_create;
    _frame ctrlSetText UI(bar_frame);
    _frame ctrlSetTextColor [PALE,0.9];
    _parts set ["healthBar", [UI(bar_left), UI(bar_fill), UI(bar_right)] apply {
        private _piece = [_display, "health", "LODESTAR_Picture", [_middle, 5.6, 2, 3.6]] call LODESTAR_fnc_create;
        _piece ctrlSetText _x;
        _piece
    }];
};
private _marks = [];
for "_i" from 0 to ([19, -1] select _lines) do {
    private _mark = [_display, "health", "LODESTAR_Picture", [_middle - 20 + _i * 2, 14.2, 2.1, 1.5]] call LODESTAR_fnc_create;
    _mark ctrlSetText UI(health);
    _marks pushBack _mark;
};
_parts set ["healthMarks", _marks];
_parts set ["healthText", [_display, "health", [_middle - 15, [15.9, 10.8] select _lines, 30, 3], "", 2.4, [HOSTILE,1], "CENTER", true] call LODESTAR_fnc_text];

// Timers and the threat level, one line each.
private _rects = [call LODESTAR_fnc_layoutMode, _w] call LODESTAR_fnc_layout;
(_rects get "status" select 4) params ["_sx", "_sy"];
_parts set ["status", [0, 1, 2] apply {[_display, "status", [_sx, _sy + _x * 3.2, 34, 3], "", 2.6, [ICE,1], "LEFT", true] call LODESTAR_fnc_text}];

// The landing zone, above the cockpit map.
private _land = [];
if ("landing" in _rects) then {
    (_rects get "landing" select 4) params ["_lx", "_ly"];
    _land = [0, 1, 2, 3, 4] apply {[_display, "landing", [_lx, _ly + _x * 3.3, 38, 3.2], "", [2.4, 2.9] select (_x == 0), [ICE,1], "RIGHT", true] call LODESTAR_fnc_text};
};
_parts set ["landing", _land];

// The next point of your flight path: in words, and its direction on the compass.
_parts set ["next", [_display, "path", [_middle - 25, 18.6, 50, 3.2], "", 2.6, [GOLD,1], "CENTER", true] call LODESTAR_fnc_text];
private _way = [_display, "compass", "LODESTAR_PictureKeep", [0, 0, 2.4, 2.4]] call LODESTAR_fnc_create;
_way ctrlSetText UI(diamond);
_way ctrlSetTextColor [GOLD,1];
_way ctrlShow false;
_parts set ["way", _way];

// Flying: speed and height together at the far left. The middle stays free for the aircraft's own display, such as OPTRE's.
// Text only, so nothing of the view is lost.
private _number = {
    params ["_layer", "_y", "_unit"];
    private _x = 8;
    private _big = [_display, _layer, [_x, _y, 13, 6], "", 5.2, [ICE,1], "RIGHT", true] call LODESTAR_fnc_text;
    [_display, _layer, [_x + 13, _y + 2, 14, 3.4], _unit, 2.4, [ICE,1]] call LODESTAR_fnc_text;
    private _small = [_display, _layer, [_x + 13, _y + 4.8, 19, 3.2], "", 2.3, [HOLO,1], "LEFT", true] call LODESTAR_fnc_text;
    [_big, _small]
};
(["speed", 25, "km/h"] call _number) params ["_speed", "_climb"];
(["height", 34.5, "m"] call _number) params ["_height", "_sea"];
_parts set ["flight", [_speed, _height, _sea, _climb]];

// Weapon, at the top right: rounds large, the rest around it.
if (_lines) then {
    call LODESTAR_fnc_weaponLines;
} else {
    private _wx = _w - 49;
    private _wy = [6, 11] select (["gameInfo"] call LODESTAR_fnc_pref); // lower when the game's own panel stays
    [_display, "weapon", [_wx, _wy, 37, 14.5], [SCREEN,0.55], [OUTLINE,0.8], [0,0,0,0]] call LODESTAR_fnc_panel;
    private _name = [_display, "weapon", [_wx + 1, _wy + 0.4, 35, 3.2], "", 2.4, [ICE,1], "RIGHT", true] call LODESTAR_fnc_text;
    private _count = [_display, "weapon", [_wx + 1, _wy + 3.2, 12, 7], "", 6.4, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
    private _spare = [_display, "weapon", [_wx + 13, _wy + 3.8, 23, 3], "", 2.4, [ICE,1], "RIGHT"] call LODESTAR_fnc_text;
    private _throw = [_display, "weapon", [_wx + 13, _wy + 6.6, 23, 3], "", 2.4, [ICE,1], "RIGHT"] call LODESTAR_fnc_text;
    private _bar = [];
    for "_i" from 0 to 14 do {
        private _mark = [_display, "weapon", "LODESTAR_Picture", [_wx + 1.6 + _i * 2.25, _wy + 9.9, 2.3, 1.3]] call LODESTAR_fnc_create;
        _mark ctrlSetText UI(health);
        _bar pushBack _mark;
    };
    private _mode = [_display, "weapon", [_wx + 1, _wy + 11.2, 35, 3], "", 2.2, [ICE,1], "RIGHT"] call LODESTAR_fnc_text;
    _parts set ["weapon", [_name, _count, _spare, _mode, _throw, _bar]];
};

// Radios, the first at the bottom, above the grid.
private _radios = [];
for "_i" from 0 to 2 do {
    _radios pushBack ([_display, "radio", [34 + _aside, 79 - _i * 3.3, 44, 3], "", 2.4, [HOLO,1], "LEFT", true] call LODESTAR_fnc_text);
};
_parts set ["radio", _radios];

// Squad: name, six health marks and a state, up to eight people.
private _rows = [];
for "_i" from 0 to 7 do {
    private _y = 86.5 - _i * 3.4;
    private _name = [_display, "squad", [_w - 55, _y, 19, 3], "", 2.5, [ICE,1], "RIGHT", true] call LODESTAR_fnc_text;
    private _marks = [];
    for "_j" from 0 to 5 do {
        private _mark = [_display, "squad", "LODESTAR_Picture", [_w - 35 + _j * 1.9, _y + 0.8, 1.9, 1.5]] call LODESTAR_fnc_create;
        _mark ctrlSetText UI(health);
        _marks pushBack _mark;
    };
    private _state = [_display, "squad", [_w - 23, _y, 10, 3], "", 2.3, [ICE,1]] call LODESTAR_fnc_text;
    _rows pushBack [_name, _marks, _state];
};
_parts set ["squad", _rows];
