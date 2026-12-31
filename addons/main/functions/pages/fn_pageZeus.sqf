#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Zeus: a new command post, or the one that stands here. Data: place, heading.
params ["_display", "_data"];
private _place = _data get "place";
// The post whose equipment is closest, within 12 metres.
private _near = -1;
private _best = 12;
{
    private _id = _x select POST_ID;
    {
        private _distance = _x distance ASLToAGL _place;
        if (!isNull _x && {_distance < _best}) then {_best = _distance; _near = _id};
    } forEach (_x select POST_OBJECTS);
} forEach (missionNamespace getVariable ["LODESTAR_posts", []]);
_data set ["near", _near];
private _post = if (_near < 0) then {[]} else {LODESTAR_posts select _near};
{if !(_x select 0 in _data) then {_data set _x}} forEach [
    ["name", _post param [POST_NAME, "Command post"]],
    ["side", ([sideUnknown, west, east, independent, civilian] find (_post param [POST_SIDE, sideUnknown])) max 0],
    ["fresh", true], ["screens", 2], ["table", true]
];
_data set ["draw", {
    params ["_display"];
    private _data = _display getVariable "LODESTAR_data";
    if ("edit" in _data) then {_data set ["name", ctrlText (_data get "edit")]};
    [_display, "page"] call LODESTAR_fnc_clear;
    (_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
    private _change = _data get "near" >= 0;
    private _label = {params ["_y", "_text"]; [_display, "page", [3, _y, 26, 4.6], _text, 2.9, [ICE,1], "LEFT", true] call LODESTAR_fnc_text};
    private _choices = {
        // [top, name of the choice, [[value, words], ...]]
        params ["_y", "_key", "_options"];
        private _bw = (_w - 33) / count _options;
        {
            _x params ["_value", "_words"];
            [_display, "page", [30 + _forEachIndex * _bw, _y, _bw - 0.8, 4.8], _words, {
                params ["_pick", "_display"];
                private _data = _display getVariable "LODESTAR_data";
                _data set _pick;
                [_display] call (_data get "draw");
            }, [_key, _value], ["NORMAL", "ACTIVE"] select (_data get _key isEqualTo _value), "", 2.5] call LODESTAR_fnc_button;
        } forEach _options;
    };
    [_display, "page", [3, 9, _w - 6, 3.6], ["New command post", format ["Change %1", _data get "name"]] select _change, 3.2, [GOLD,1], "LEFT", true] call LODESTAR_fnc_text;
    [14.5, "Name"] call _label;
    [_display, "page", [30, 14.4, _w - 33.8, 5], [FIELD,1]] call LODESTAR_fnc_panel;
    private _edit = [_display, "page", "LODESTAR_Edit", [30.6, 14.7, _w - 35, 4.4]] call LODESTAR_fnc_create;
    _edit ctrlSetFontHeight (2.8 * _uh);
    _edit ctrlSetText (_data get "name");
    _data set ["edit", _edit];
    [21.5, "Who can use it"] call _label;
    [21.5, "side", [[0, "Everyone"], [1, "BLUFOR"], [2, "OPFOR"], [3, "Independent"], [4, "Civilian"]]] call _choices;
    if (!_change) then {
        [28.5, "Equipment"] call _label;
        [28.5, "fresh", [[true, "New equipment"], [false, "What stands here"]]] call _choices;
        if (_data get "fresh") then {
            [35.5, "Screens"] call _label;
            [35.5, "screens", [[1, "1"], [2, "2"], [3, "3"], [4, "4"]]] call _choices;
            [42.5, "3D table"] call _label;
            [42.5, "table", [[true, "With"], [false, "Without"]]] call _choices;
        } else {
            [_display, "page", [30, 35.5, _w - 33, 9], "Uses the laptops, screens and holo tables within 10 metres of the module.", 2.6, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
        };
    };
    private _send = {
        params ["_action", "_display"];
        private _data = _display getVariable "LODESTAR_data";
        private _values = switch (_action) do {
            case "NEW": {[ctrlText (_data get "edit"), _data get "side", _data get "place", _data get "heading", _data get "fresh", _data get "screens", _data get "table"]};
            case "CHANGE": {[_data get "near", ctrlText (_data get "edit"), _data get "side"]};
            default {[_data get "near"]};
        };
        [player, _action, _values] remoteExecCall ["LODESTAR_fnc_zeus", 2];
        _display closeDisplay 2;
    };
    if (_change) then {
        [_display, "page", [_w - 25, _h - 8, 22, 5.5], "Save", _send, "CHANGE", "GOLD"] call LODESTAR_fnc_button;
        [_display, "page", [3, _h - 8, 30, 5.5], "Remove command post", _send, "REMOVE"] call LODESTAR_fnc_button;
    } else {
        [_display, "page", [_w - 25, _h - 8, 22, 5.5], "Set it up", _send, "NEW", "GOLD"] call LODESTAR_fnc_button;
    };
}];
[_display] call (_data get "draw");
