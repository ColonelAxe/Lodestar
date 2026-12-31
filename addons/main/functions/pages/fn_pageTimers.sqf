#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Countdowns that run on every screen at once. Data: words (the label), ours (only your own group), chosen.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
if !("ours" in _data) then {_data set ["ours", false]};
private _left = _w * 0.44;
_data set ["big", [_display, "page", [2, 7.4, _left, 9], "", 8, [ICE,1], "LEFT", true] call LODESTAR_fnc_text];
_data set ["below", [_display, "page", [2, 16.6, _left, 4], "", 2.7, [ICE_DIM,1]] call LODESTAR_fnc_text];
_data set ["list", [_display, "page", [2, 22, _left, _h - 30], {
    params ["_id", "_display"];
    (_display getVariable "LODESTAR_data") set ["chosen", _id];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];
[_display, "page", [2, _h - 7, _left, 5], "Stop this timer", {
    params ["", "_display"];
    private _id = (_display getVariable "LODESTAR_data") getOrDefault ["chosen", ""];
    if (_id != "") then {["REMOVE", [parseNumber _id]] call LODESTAR_fnc_send};
}] call LODESTAR_fnc_button;

private _px = _left + 4;
private _pw = _w - _px - 2;
[_display, "page", [_px, 8, _pw, _h - 10], [RAISED,1]] call LODESTAR_fnc_panel;
[_display, "page", [_px + 1.5, 9, _pw - 3, 4], "New timer", 3.2, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
[_display, "page", [_px + 2, 14, _pw - 4, 5], [FIELD,1]] call LODESTAR_fnc_panel;
private _edit = [_display, "page", "LODESTAR_Edit", [_px + 2.5, 14.3, _pw - 5, 4.4]] call LODESTAR_fnc_create;
_edit ctrlSetText (_data getOrDefault ["words", "Breach"]);
_edit ctrlSetTooltip "What happens when it ends";
_data set ["edit", _edit];
private _bw = (_pw - 4) / 4;
{
    [_display, "page", [_px + 2 + _forEachIndex * _bw, 20, _bw - 0.6, 4.4], _x, {
        params ["_words", "_display"];
        ((_display getVariable "LODESTAR_data") get "edit") ctrlSetText _words;
    }, _x, "NORMAL", "", 2.3] call LODESTAR_fnc_button;
} forEach ["Breach", "Move", "Airstrike", "Extract"];
_data set ["whom", {
    params ["_display"];
    [_display, "whom"] call LODESTAR_fnc_clear;
    private _data = _display getVariable "LODESTAR_data";
    (_data get "place") params ["_px", "_pw"];
    {
        _x params ["_label", "_ours"];
        [_display, "whom", [_px + 2 + _forEachIndex * (_pw - 4) / 2, 27, (_pw - 4) / 2 - 0.6, 4.6], _label, {
            params ["_ours", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            _data set ["ours", _ours];
            [_display] call (_data get "whom");
        }, _ours, ["NORMAL", "ACTIVE"] select (_ours isEqualTo (_data get "ours"))] call LODESTAR_fnc_button;
    } forEach [["For everyone", false], ["Only my group", true]];
}];
_data set ["place", [_px, _pw]];
[_display] call (_data get "whom");
private _bh = ((_h - 42) / 3) min 8;
private _tw = (_pw - 4) / 3;
[_display, "page", [_px + 1.5, 33, _pw - 3, 3.4], "Press a time to start", 2.5, [ICE_DIM,1]] call LODESTAR_fnc_text;
{
    _x params ["_label", "_seconds"];
    [_display, "page", [_px + 2 + (_forEachIndex % 3) * _tw, 37 + floor (_forEachIndex / 3) * _bh, _tw - 0.6, _bh - 0.6], _label, {
        params ["_seconds", "_display"];
        private _data = _display getVariable "LODESTAR_data";
        ["TIMER", [ctrlText (_data get "edit"), _seconds, _data get "ours"]] call LODESTAR_fnc_send;
    }, _seconds] call LODESTAR_fnc_button;
} forEach [["10 s", 10], ["20 s", 20], ["30 s", 30], ["1 min", 60], ["2 min", 120], ["5 min", 300], ["10 min", 600], ["15 min", 900], ["30 min", 1800]];

_display setVariable ["LODESTAR_refresh", {
    params ["", "_data"];
    private _timers = (call LODESTAR_fnc_timers) select {_x select 0 > -6};
    private _chosen = _data getOrDefault ["chosen", ""];
    if (_timers findIf {str (_x select 2) == _chosen} < 0) then {
        _chosen = if (_timers isEqualTo []) then {""} else {str (_timers select 0 select 2)};
        _data set ["chosen", _chosen];
    };
    [_data get "list", _timers apply {
        _x params ["_left", "_label", "_id", "_ours"];
        [_label + (["", ", my group"] select _ours), if (_left <= 0) then {"Now"} else {[_left] call LODESTAR_fnc_clock}, str _id, [[ICE,1], [GOLD,1]] select (_left <= 10)]
    }, _chosen] call LODESTAR_fnc_fillList;
    private _index = _timers findIf {str (_x select 2) == _chosen};
    private _big = _data get "big";
    private _below = _data get "below";
    if (_index < 0) exitWith {
        _big ctrlSetText "0:00";
        _big ctrlSetTextColor [ICE_DIM,0.6];
        _below ctrlSetText "No timer is running";
    };
    (_timers select _index) params ["_left", "_label", "_id"];
    _big ctrlSetText (if (_left <= 0) then {"Now"} else {[_left] call LODESTAR_fnc_clock});
    _big ctrlSetTextColor ([[ICE,1], [GOLD,1]] select (_left <= 10));
    _below ctrlSetText format ["%1, from %2", _label, LODESTAR_records get _id select REC_AUTHOR];
}];
