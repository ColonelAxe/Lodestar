#include "..\..\theme.hpp"
// Zeus: a fixed camera at this place. Data: place, heading.
params ["_display", "_data"];
{if !(_x select 0 in _data) then {_data set _x}} forEach [["name", "Fixed camera"], ["side", 0], ["height", 4], ["tilt", -15]];
_data set ["draw", {
    params ["_display"];
    private _data = _display getVariable "LODESTAR_data";
    if ("edit" in _data) then {_data set ["name", ctrlText (_data get "edit")]};
    [_display, "page"] call LODESTAR_fnc_clear;
    (_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
    [_display, "page", [3, 9, _w - 6, 3.6], "New fixed camera", 3.2, [GOLD,1], "LEFT", true] call LODESTAR_fnc_text;
    {[_display, "page", [3, 14.5 + _forEachIndex * 7, 26, 4.6], _x, 2.9, [ICE,1], "LEFT", true] call LODESTAR_fnc_text} forEach ["Name", "Who can watch it", "Height", "Looks to", "Tilt"];
    [_display, "page", [30, 14.4, _w - 33.8, 5], [FIELD,1]] call LODESTAR_fnc_panel;
    private _edit = [_display, "page", "LODESTAR_Edit", [30.6, 14.7, _w - 35, 4.4]] call LODESTAR_fnc_create;
    _edit ctrlSetFontHeight (2.8 * _uh);
    _edit ctrlSetText (_data get "name");
    _data set ["edit", _edit];
    private _set = {
        params ["_pick", "_display"];
        private _data = _display getVariable "LODESTAR_data";
        _data set _pick;
        [_display] call (_data get "draw");
    };
    private _bw = (_w - 33) / 5;
    {[_display, "page", [30 + _forEachIndex * _bw, 21.5, _bw - 0.8, 4.8], _x, _set, ["side", _forEachIndex], ["NORMAL", "ACTIVE"] select (_data get "side" == _forEachIndex), "", 2.5] call LODESTAR_fnc_button} forEach ["Everyone", "BLUFOR", "OPFOR", "Independent", "Civilian"];
    private _heading = _data get "heading";
    {
        _x params ["_words", "_less", "_more"];
        private _y = 28.5 + _forEachIndex * 7;
        [_display, "page", [30, _y, 12, 4.8], ["Lower", "Left", "Down"] select _forEachIndex, _set, _less, "NORMAL", "", 2.5] call LODESTAR_fnc_button;
        [_display, "page", [43, _y, 18, 4.8], _words, 2.9, [ICE,1], "CENTER", true] call LODESTAR_fnc_text;
        [_display, "page", [62, _y, 12, 4.8], ["Higher", "Right", "Up"] select _forEachIndex, _set, _more, "NORMAL", "", 2.5] call LODESTAR_fnc_button;
    } forEach [
        [format ["%1 m", _data get "height"], ["height", 1 max ((_data get "height") - 1)], ["height", 50 min ((_data get "height") + 1)]],
        [format ["%1°", _heading], ["heading", (_heading + 345) % 360], ["heading", (_heading + 15) % 360]],
        [format ["%1°", _data get "tilt"], ["tilt", -85 max ((_data get "tilt") - 5)], ["tilt", 30 min ((_data get "tilt") + 5)]]
    ];
    private _near = (missionNamespace getVariable ["LODESTAR_cameras", []]) select {!isNull (_x select 0) && {(_x select 0) distance2D (_data get "place") < 10}};
    if (_near isNotEqualTo []) then {
        [_display, "page", [3, _h - 8, 40, 5.5], format ["Remove %1", _near select 0 select 1], {
            params ["_mark", "_display"];
            [player, "CAMERA_REMOVE", [_mark]] remoteExecCall ["LODESTAR_fnc_zeus", 2];
            _display closeDisplay 2;
        }, _near select 0 select 0] call LODESTAR_fnc_button;
    };
    [_display, "page", [_w - 25, _h - 8, 22, 5.5], "Place it", {
        params ["", "_display"];
        private _data = _display getVariable "LODESTAR_data";
        [player, "CAMERA", [ctrlText (_data get "edit"), _data get "side", _data get "place", _data get "heading", _data get "height", _data get "tilt"]] remoteExecCall ["LODESTAR_fnc_zeus", 2];
        _display closeDisplay 2;
    }, [], "GOLD"] call LODESTAR_fnc_button;
}];
[_display] call (_data get "draw");
