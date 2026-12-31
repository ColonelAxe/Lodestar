#include "..\..\theme.hpp"
// One moment of the start-up: [display, state, name, argument, late]. Late ones come without fading or sound.
params ["_display", "_boot", "_name", "_argument", "_late"];
(_display getVariable "LODESTAR_grid") params ["_x0", "_y0", "_uw", "_uh", "_w", "_h"];
private _theme = _boot get "theme";
private _post = _boot get "post";
private _colour = {params ["_key", ["_alpha", 1]]; (_theme get _key) + [_alpha]};
private _layer = {(_display getVariable "LODESTAR_layers") getOrDefault [_this, []]};
private _appear = {
    params ["_controls", "_seconds"];
    if (!_late) then {[_controls, _seconds * LODESTAR_bootLength / 5] call LODESTAR_fnc_fadeIn};
};
private _sound = {
    if (!_late && {LODESTAR_bootSound} && {["sound"] call LODESTAR_fnc_pref} && {_theme get "sounds" select _this != ""}) then {playSound (_theme get "sounds" select _this)};
};
// Lets a text appear letter by letter, in this many seconds of the sequence.
private _type = {
    params ["_control", "_text", "_seconds", ["_from", _boot get "cues" select ((_boot get "next") - 1) select 0]];
    if (_late) exitWith {_control ctrlSetText _text};
    _control ctrlSetText "";
    (_boot get "typing") pushBack [_control, _text, _from, _seconds];
};
private _count = count (_boot get "lines");
private _rowHeight = (_h - 25.5) / (_count max 10);
private _size = 2.1 min (_rowHeight * 0.62);

switch (_name) do {
    case "POWER": {
        [_display, "bootTitle"] call LODESTAR_fnc_clear;
        _boot set ["shown", ""];
        // A faint grid behind everything.
        private _grid = [];
        private _new = [];
        for "_i" from 1 to 9 do {_grid pushBack [_i * _w / 10, 2.2, 0.1, _h - 4.4]};
        for "_i" from 1 to 6 do {_grid pushBack [0, 2.2 + _i * (_h - 4.4) / 7, _w, 0.12]};
        {
            private _part = [_display, "boot", "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
            _part ctrlSetBackgroundColor (["line", 0.16] call _colour);
            _new pushBack _part;
        } forEach _grid;
        if (LODESTAR_bootScan) then {
            private _scan = [_display, "boot", "LODESTAR_Fill", [0, 0, _w, 0.5]] call LODESTAR_fnc_create;
            _scan ctrlSetBackgroundColor (["bright", 0.14] call _colour);
            _boot set ["scan", _scan];
        };
        [_new, 0.5] call _appear;
        private _glow = _boot get "glow";
        _glow ctrlSetFade 0;
        _glow ctrlCommit ([0.7 * LODESTAR_bootLength / 5, 0] select _late);
        // Small numbers in the corners: what this is, where it is, and a number of its own.
        private _node = 0;
        {_node = (_node * 31 + _x) % 65536} forEach toArray (if (_post isEqualTo []) then {name player} else {_post select 1});
        private _hex = "";
        for "_i" from 1 to 4 do {
            _hex = ("0123456789ABCDEF" select [_node % 16, 1]) + _hex;
            _node = floor (_node / 16);
        };
        private _code = if (_post isEqualTo []) then {["LS-TAB", "LS-WRT"] select (_display getVariable "LODESTAR_kind" == "HANDHELD")} else {format ["LS-CP-%1", (_post select 0) + 1]};
        [_display, "boot", [4, _h - 2.8, 40, 2.4], format ["%1  GRID %2", _code, mapGridPosition player], 1.4, "dim" call _colour] call LODESTAR_fnc_bootText;
        [_display, "boot", [_w - 34, _h - 2.8, 30, 2.4], format ["NODE %1", _hex], 1.4, "dim" call _colour, "RIGHT"] call LODESTAR_fnc_bootText;
        if (LODESTAR_bootSkipOn) then {
            [_display, "boot", [_w - 20, 1.6, 8.6, 4.6], "Skip", {[_this select 1] call LODESTAR_fnc_bootSkip}] call LODESTAR_fnc_button;
        };
        0 call _sound;
    };
    case "LOGO": {
        private _logo = [_display, "bootTitle", "LODESTAR_PictureKeep", [_w / 2 - 20, _h / 2 - 29.5, 40, 30]] call LODESTAR_fnc_create;
        _logo ctrlSetText (_theme get "logo");
        [[_logo], 0.4] call _appear;
    };
    case "NAME": {
        switch (_argument) do {
            case 0: {[[[_display, "bootTitle", _theme, "owner", _w / 2, _h / 2 + 3, 3.4, "ink" call _colour, "CENTER"] call LODESTAR_fnc_bootTitle], 0.25] call _appear};
            case 1: {[[[_display, "bootTitle", _theme, "system", _w / 2, _h / 2 + 7.4, 5.2, "bright" call _colour, "CENTER"] call LODESTAR_fnc_bootTitle], 0.25] call _appear};
            default {[[_display, "bootTitle", [2, _h / 2 + 13.6, _w - 4, 3], _theme get "build", 1.9, "dim" call _colour, "CENTER"] call LODESTAR_fnc_bootText, _theme get "build", 0.2] call _type};
        };
    };
    case "CHECKS": {
        [_display, "bootTitle"] call LODESTAR_fnc_clear;
        _boot set ["typing", []];
        private _logo = [_display, "bootChecks", "LODESTAR_PictureKeep", [3.6, 1.4, 8, 6]] call LODESTAR_fnc_create;
        _logo ctrlSetText (_theme get "logo");
        [_display, "bootChecks", _theme, "systemLeft", 12.5, 1.7, 3.6, "ink" call _colour] call LODESTAR_fnc_bootTitle;
        [_display, "bootChecks", [12.5, 5.2, _w - 34, 2.6], _theme get "build", 1.6, "dim" call _colour] call LODESTAR_fnc_bootText;
        {
            private _line = [_display, "bootChecks", "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
            _line ctrlSetBackgroundColor (["line", 0.8] call _colour);
        } forEach [[4, 8.8, _w - 8, 0.16], [4, _h - 10, _w - 8, 0.16], [4, _h - 7.8, _w - 8, 0.16], [4, _h - 10, 0.12, 2.3], [_w - 4.12, _h - 10, 0.12, 2.3]];
        private _bar = [_display, "bootChecks", "LODESTAR_Fill", [4.4, _h - 9.5, 0, 1.2]] call LODESTAR_fnc_create;
        _bar ctrlSetBackgroundColor (["bright", 0.9] call _colour);
        _boot set ["bar", _bar];
        _boot set ["percent", [_display, "bootChecks", [4, _h - 7, _w / 2 - 4, 3], "100%  10/10 CHECKS", 1.8, "dim" call _colour] call LODESTAR_fnc_bootText];
    };
    case "LINE": {
        private _y = 10 + _argument * _rowHeight;
        private _text = format ["> %1...", _boot get "lines" select _argument select 1];
        [[_display, "bootChecks", [4, _y, _w * 0.56, 3], _text, _size, "ink" call _colour] call LODESTAR_fnc_bootText, _text, 0.35 * (_boot get "step")] call _type;
        (_boot get "states") set [_argument, [_display, "bootChecks", [_w - 28, _y, 24, 3], "[CONNECTING]", _size, "dim" call _colour, "RIGHT"] call LODESTAR_fnc_bootText];
        (_boot get "states" select _argument) ctrlSetText "";
    };
    case "CONNECT": {
        (_boot get "states" select _argument) ctrlSetText "[CONNECTING]";
    };
    case "STATE": {
        private _line = _boot get "lines" select _argument;
        ([_line, _boot get "key", _post] call LODESTAR_fnc_bootState) params ["_state", "_note", "_ink"];
        private _control = _boot get "states" select _argument;
        _control ctrlSetText format ["[%1]", _state];
        _control ctrlSetTextColor (_ink call _colour);
        _boot set ["done", _argument + 1];
        if (_line select 0 == "satcom" && {_state in ["OFFLINE", "FAILED", "UNAVAILABLE"]}) then {_boot set ["offline", true]};
        if (_note != "") then {
            [_display, "bootChecks", [_w - 50, 10 + _argument * _rowHeight, 24, 3], toUpperANSI _note, _size * 0.8, "dim" call _colour, "RIGHT"] call LODESTAR_fnc_bootText;
        };
    };
    case "ONLINE": {
        [_display, "bootChecks", _theme, "online", _w - 4, _h - 7.2, 3.4, "good" call _colour, "RIGHT"] call LODESTAR_fnc_bootTitle;
        private _warning = switch (true) do {
            case (_boot get "offline"): {"WARNING: OPERATING IN OFFLINE MODE"};
            case (LODESTAR_bootClocks getOrDefault [_boot get "key", [0, 0, false, ""]] select 3 == "EMP"): {"WARNING: RECOVERED FROM POWER LOSS"};
            default {""};
        };
        if (_warning != "") then {
            [_display, "bootChecks", [4, _h - 13.6, _w - 8, 3], _warning, 1.8, "warn" call _colour] call LODESTAR_fnc_bootText;
        };
        1 call _sound;
    };
    case "LOGIN": {
        [_display, "bootChecks"] call LODESTAR_fnc_clear;
        _boot set ["typing", []];
        private _left = _w / 2 - 43;
        private _top = _h / 2 - 21;
        [_display, "bootLogin", [_left, _top, 86, 42], "panel" call _colour] call LODESTAR_fnc_panel;
        [_display, "bootLogin", _theme, ["post", "login"] select (_post isEqualTo []), _left + 3, _top + 1.9, 3.6, "ink" call _colour] call LODESTAR_fnc_bootTitle;
        {
            private _line = [_display, "bootLogin", "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
            _line ctrlSetBackgroundColor ("line" call _colour);
        } forEach [[_left + 3, _top + 6.4, 80, 0.16], [_left + 3, _top + 34, 80, 0.16]];
        // A soldier for a device, the command post sign for a post.
        private _back = [_display, "bootLogin", "LODESTAR_Fill", [_left + 3, _top + 8.4, 24, 22]] call LODESTAR_fnc_create;
        _back ctrlSetBackgroundColor ("back" call _colour);
        private _portrait = [_display, "bootLogin", "LODESTAR_PictureKeep", [[_left + 3, _top + 8.4, 24, 22], [_left + 6, _top + 10.4, 18, 18]] select (_post isNotEqualTo [])] call LODESTAR_fnc_create;
        _portrait ctrlSetText ([UI(boot_person), UI(icon_posts)] select (_post isNotEqualTo []));
        _portrait ctrlSetTextColor ("line" call _colour);
        ["bootLogin" call _layer, 0.12] call _appear;
        private _sweep = [_display, "bootLogin", "LODESTAR_Fill", [_left + 3, _top + 8.4, 24, 0.3]] call LODESTAR_fnc_create;
        _sweep ctrlSetBackgroundColor ("bright" call _colour);
        _boot set ["sweep", _sweep];
    };
    case "FIELD": {
        private _left = _w / 2 - 43;
        private _y = _h / 2 - 12.8 + (_boot get "fields") * 3.4;
        _boot set ["fields", (_boot get "fields") + 1];
        _argument params ["_label", "_value"];
        [_display, "bootLogin", [_left + 30, _y, 18, 3], _label, 1.7, "dim" call _colour] call LODESTAR_fnc_bootText;
        [[_display, "bootLogin", [_left + 47, _y, 37, 3], _value, 1.9, (["ink", "good"] select (_label == "STATUS")) call _colour] call LODESTAR_fnc_bootText, _value, 0.12] call _type;
    };
    case "CONFIRMED": {
        [_display, "bootLogin", [_w / 2 - 40, _h / 2 + 15, 40, 4], ["POST CONFIRMED", "IDENTITY CONFIRMED"] select (_post isEqualTo []), 2, "good" call _colour] call LODESTAR_fnc_bootText;
    };
    case "GRANTED": {
        [_display, "bootLogin", [_w / 2, _h / 2 + 15, 40, 4], "ACCESS GRANTED", 2.4, "good" call _colour, "RIGHT"] call LODESTAR_fnc_bootText;
        2 call _sound;
    };
};
