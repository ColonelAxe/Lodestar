#include "..\..\theme.hpp"
// Boxes around the parts, and the bar with buttons. [display, only this part]
params ["_display", ["_only", ""]];
private _data = _display getVariable "LODESTAR_data";
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w"];
private _layout = _data getOrDefault ["layout", createHashMap];
if (_only == "") then {
    [_display] call LODESTAR_fnc_clear;
    _layout = [LODESTAR_layoutPreview, _w] call LODESTAR_fnc_layout;
    _data set ["layout", _layout];
};
private _selected = _data get "selected";
{
    (_layout get _x) params ["_left", "_top", "_size", "_hidden", "_rect", "_label"];
    [_display, _x] call LODESTAR_fnc_clear;
    private _pw = (_rect select 2) * _size;
    private _ph = (_rect select 3) * _size;
    private _colour = switch (true) do {
        case (_x == _selected): {[GOLD,1]};
        case (_hidden): {[ICE_DIM,0.6]};
        default {[HOLO,1]};
    };
    private _part = _x;
    private _fill = [_display, _part, "LODESTAR_Fill", [_left, _top, _pw, _ph]] call LODESTAR_fnc_create;
    _fill ctrlSetBackgroundColor [SCREEN, [0.25, 0.1] select _hidden];
    {
        private _line = [_display, _part, "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
        _line ctrlSetBackgroundColor _colour;
    } forEach [[_left, _top, _pw, 0.25], [_left, _top + _ph - 0.25, _pw, 0.25], [_left, _top, 0.25, _ph], [_left + _pw - 0.25, _top, 0.25, _ph]];
    if (_part == _selected) then {
        // Pull this corner to resize.
        private _corner = [_display, _part, "LODESTAR_Fill", [_left + _pw - 2, _top + _ph - 2, 2, 2]] call LODESTAR_fnc_create;
        _corner ctrlSetBackgroundColor _colour;
    };
    // The name stands beside the part, on the side where the screen has more room, so it covers nothing of it.
    private _tagWidth = count _label * 1.1 + 3 + ([0, 8] select _hidden);
    private _tagLeft = [_left - _tagWidth, _left + _pw] select (_left + _pw / 2 < _w / 3);
    _tagLeft = 0 max _tagLeft min (_w - _tagWidth);
    private _tag = [_display, _part, "LODESTAR_Fill", [_tagLeft, _top, _tagWidth, 2.8]] call LODESTAR_fnc_create;
    _tag ctrlSetBackgroundColor _colour;
    [_display, _part, [_tagLeft + 0.4, _top, 40, 2.8], _label + (["", ", hidden"] select _hidden), 2.1, [DARK_TEXT,1], "LEFT", true] call LODESTAR_fnc_text;
} forEach ([[_only], keys _layout] select (_only == ""));
if (_only != "") exitWith {};

(_data get "bar") params ["_bx", "_y"];
private _x0 = _bx + 25;
[_display, "bar", [_bx, _y, 72, 22], [SCREEN,0.96], [HOLO,1], [0,0,0,0]] call LODESTAR_fnc_panel;
[_display, "bar", [_bx + 1.5, _y + 0.8, 20, 4], "HUD layout", 3, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
{
    _x params ["_mode", "_label"];
    [_display, "bar", [_x0 + _forEachIndex * 15.6, _y + 0.9, 15, 4.4], _label, {
        params ["_mode", "_display"];
        LODESTAR_layoutPreview = _mode;
        (_display getVariable "LODESTAR_data") set ["selected", ""];
        call LODESTAR_fnc_hudTick;
        [_display] call LODESTAR_fnc_layoutDraw;
    }, _mode, ["NORMAL", "ACTIVE"] select (LODESTAR_layoutPreview == _mode), "", 2.3] call LODESTAR_fnc_button;
} forEach [["FOOT", "On foot"], ["DRIVE", "In a vehicle"], ["FLY", "Flying"]];
private _chosen = _layout getOrDefault [_selected, []];
[_display, "bar", [_bx + 1.5, _y + 6.2, 69, 3.4], if (_chosen isEqualTo []) then {
    "Drag a part to move it. Click one to resize or hide it."
} else {
    format ["%1, size %2%3. Pull its corner or turn the mouse wheel.", _chosen select 5, round (100 * (_chosen select 2)), "%"]
}, 2.4, [[GOLD,1], [ICE_DIM,1]] select (_chosen isEqualTo [])] call LODESTAR_fnc_text;
private _style = ["NORMAL", "OFF"] select (_chosen isEqualTo []);
{
    _x params ["_label", "_change"];
    [_display, "bar", [_x0 - 23.5 + _forEachIndex * 17.4, _y + 10.4, 16.8, 4.6], _label, {
        params ["_change", "_display"];
        [_display, _change] call LODESTAR_fnc_layoutSet;
    }, _change, _style, "", 2.4] call LODESTAR_fnc_button;
} forEach [["Smaller", "SMALLER"], ["Bigger", "BIGGER"], [["Hide", "Show"] select (_chosen param [3, false]), "HIDE"], ["Reset this part", "RESET"]];
[_display, "bar", [_bx + 1.5, _y + 16, 25, 4.8], "Reset this layout", {
    params ["", "_display"];
    [_display, "RESET_ALL"] call LODESTAR_fnc_layoutSet;
}, [], "NORMAL", "", 2.4] call LODESTAR_fnc_button;
private _lines = ["lines"] call LODESTAR_fnc_pref;
[_display, "bar", [_bx + 27.6, _y + 16, 25, 4.8], ["Style: panels", "Style: thin lines"] select _lines, {
    params ["_lines", "_display"];
    (_display getVariable "LODESTAR_data") set ["selected", ""];
    ["lines", !_lines] call LODESTAR_fnc_setPref; // also draws the visor again
    [_display] call LODESTAR_fnc_layoutDraw;
}, _lines, "NORMAL", "", 2.4] call LODESTAR_fnc_button;
[_display, "bar", [_bx + 53.7, _y + 16, 16.8, 4.8], "Done", {(_this select 1) closeDisplay 2}, [], "GOLD"] call LODESTAR_fnc_button;
