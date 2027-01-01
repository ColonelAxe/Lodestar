#include "..\..\shared.hpp"
// Draws the start-up on one real screen: [its display, post, screen number]. The first screen with a map lists the checks.
params ["_display", "_post", "_index"];
private _key = [_post, "SCREENS"] call LODESTAR_fnc_postKey;
([_key] call LODESTAR_fnc_bootTime) params ["_time"];
private _theme = call LODESTAR_fnc_bootTheme;
private _ink = {(_theme get _this) + [1]};
private _screens = _post select POST_SCREENS;
private _main = (_screens findIf {_x select SCR_SURFACE != TABLE_SURFACE && {_x select SCR_CONTENT != "STANDBY"}}) max 0;
private _list = _index == _main && {_time >= 1};
private _set = {
    params ["_idc", "_show", ["_text", ""], ["_colour", []]];
    private _control = _display displayCtrl _idc;
    _control ctrlShow _show;
    if (_text != "") then {_control ctrlSetText _text};
    if (_colour isNotEqualTo []) then {_control ctrlSetTextColor _colour};
};
(_display displayCtrl BOOT_BACK) ctrlSetBackgroundColor ("back" call _ink);
[BOOT_BACK, true] call _set;
[BOOT_LOGO, _time >= 0.2 && !_list, _theme get "logo"] call _set;

// The line under the logo, and the one under that.
private _title = _theme get "owner";
private _titleInk = "ink";
private _sub = _theme get "system";
private _subInk = "bright";
if (_time < 0) then {
    _title = "SYSTEM OFFLINE";
    _titleInk = "warn";
    _sub = format ["RESTART IN %1 S", ceil -_time];
    _subInk = "warn";
};
if (_time >= 1) then {
    _title = toUpperANSI (_screens select _index select SCR_NAME);
    _sub = format ["LINKING TO %1", toUpperANSI (_post select POST_NAME)];
};
if (_time >= 2.85) then {
    _sub = "SIGNAL ONLINE";
    _subInk = "good";
};
[BOOT_TITLE, !_list && {_time < 0 || {_time >= 0.4}}, _title, _titleInk call _ink] call _set;
[BOOT_SUB, !_list && {_time < 0 || {_time >= 0.6}}, _sub, _subInk call _ink] call _set;

private _lines = ["POST"] call LODESTAR_fnc_bootChecks;
private _words = _theme getOrDefault ["words", createHashMap];
private _step = 1.75 / (count _lines max 1);
for "_i" from 0 to 11 do {
    private _at = 1.05 + _i * _step;
    private _shown = _list && {_i < count _lines} && {_time >= _at};
    [BOOT_LINE + _i, _shown, if (_shown) then {private _text = _lines select _i select 1; format ["> %1...", _words getOrDefault [_text, _text]]} else {""}, "ink" call _ink] call _set;
    if (_shown && {_time >= _at + 0.65 * _step}) then {
        ([_lines select _i, _key, _post] call LODESTAR_fnc_bootState) params ["_state", "_note", "_colour"];
        [BOOT_STATE + _i, true, format ["%1  [%2]", toUpperANSI _note, _state], _colour call _ink] call _set;
    } else {
        [BOOT_STATE + _i, false] call _set;
    };
};
private _part = 0 max ((_time - 1.05) / 1.75) min 1;
private _bar = _display displayCtrl BOOT_BAR;
_bar ctrlSetBackgroundColor ("bright" call _ink);
(_display getVariable ["LODESTAR_part", [0, 0, 1, 1]]) params ["_px", "_py", "_pw", "_ph"];
_bar ctrlSetPosition [_px + 0.05 * _pw, _py + 0.835 * _ph, 0.9 * _part * _pw, 0.018 * _ph];
_bar ctrlCommit 0;
[BOOT_BAR, _time >= 1] call _set;
