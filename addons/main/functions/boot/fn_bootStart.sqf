#include "..\..\theme.hpp"
// Plays the start-up on an open device, then opens the page: [display, page, page data, what]
// What: "DEVICE", or the clock of a command post panel.
// If the device was closed halfway, it carries on from where the clock is now. One frame handler, gone when it ends or closes.
params ["_display", "_page", "_data", "_key"];
[_display] call LODESTAR_fnc_bootClear;
// Until the page opens, the start-up has the whole lit part of the screen, the bar with the clock too.
private _bar = 3.2;
private _grid = _display getVariable "LODESTAR_grid";
_grid params ["_x0", "_y0", "_uw", "_uh", "_w", "_h"];
_h = _h + _bar;
_display setVariable ["LODESTAR_pageGrid", _grid];
_display setVariable ["LODESTAR_grid", [_x0, _y0 - _bar * _uh, _uw, _uh, _w, _h]];
private _theme = call LODESTAR_fnc_bootTheme;
private _post = if (_key == "DEVICE") then {[]} else {LODESTAR_posts select (_data get "post")};
private _lines = +([["POST", "DEVICE"] select (_key == "DEVICE")] call LODESTAR_fnc_bootChecks);
private _words = _theme getOrDefault ["words", createHashMap];
{_x set [1, _words getOrDefault [_x select 1, _x select 1]]} forEach _lines;

// What happens when: [time, name, argument]
private _cues = [[0, "POWER"], [0.2, "LOGO"], [0.4, "NAME", 0], [0.55, "NAME", 1], [0.7, "NAME", 2], [1, "CHECKS"]];
private _step = 1.75 / (count _lines max 1);
{
    _cues pushBack [1.05 + _forEachIndex * _step, "LINE", _forEachIndex];
    if (_x param [3, false]) then {_cues pushBack [1.05 + (_forEachIndex + 0.35) * _step, "CONNECT", _forEachIndex]};
    _cues pushBack [1.05 + (_forEachIndex + 0.8) * _step, "STATE", _forEachIndex];
} forEach _lines;
_cues pushBack [2.85, "ONLINE"];
if (LODESTAR_bootLogin) then {
    _cues pushBack [3.15, "LOGIN"];
    {_cues pushBack [3.22 + _forEachIndex * 0.06, "FIELD", _x]} forEach (if (_post isEqualTo []) then {call LODESTAR_fnc_bootIdentity} else {[_post] call LODESTAR_fnc_bootPostFacts});
    _cues append [[3.75, "CONFIRMED"], [3.9, "GRANTED"]];
};

private _boot = createHashMapFromArray [["theme", _theme], ["lines", _lines], ["cues", _cues], ["next", 0], ["then", [_page, _data]], ["key", _key], ["post", _post], ["step", _step], ["typing", []], ["states", []], ["fields", 0], ["shown", ""], ["done", 0], ["offline", false], ["bar", controlNull], ["scan", controlNull], ["sweep", controlNull], ["percent", controlNull], ["clock", controlNull]];
_display setVariable ["LODESTAR_boot", _boot];

// Black glass over the whole lit part of the screen.
private _glass = [_display, "boot", "LODESTAR_Fill", [0, 0, _w, _h]] call LODESTAR_fnc_create;
_glass ctrlSetBackgroundColor ((_theme get "back") + [1]);
// A soft glow in the middle, as if the screen lights up.
private _glow = [_display, "boot", "LODESTAR_Picture", [0, 0, _w, _h]] call LODESTAR_fnc_create;
_glow ctrlSetText UI(boot_glow);
_glow ctrlSetTextColor ((_theme get "panel") + [1]);
_glow ctrlSetFade 1;
_glow ctrlCommit 0;
_boot set ["glow", _glow];
[_display, "boot", [_w - 10.6, 1.6, 8.6, 4.6], "Close", {(_this select 1) closeDisplay 2}] call LODESTAR_fnc_button;

if (!(_display getVariable ["LODESTAR_bootKeys", false])) then {
    _display setVariable ["LODESTAR_bootKeys", true];
    _display displayAddEventHandler ["KeyDown", {
        params ["_display", "_key"];
        private _boot = _display getVariable ["LODESTAR_boot", createHashMap];
        // Space and both Enter keys. Escape still closes the device.
        if (count _boot == 0 || {!(_key in [57, 28, 156])}) exitWith {false};
        [_display] call LODESTAR_fnc_bootSkip;
        true
    }];
};
_boot set ["handler", [{_this call LODESTAR_fnc_bootFrame}, 0, _display] call CBA_fnc_addPerFrameHandler];
