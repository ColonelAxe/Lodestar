#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// The start page of the wrist terminal: where you are, your order, the newest message and your squad at a glance.
// Everything else is one press away, on the row of apps or behind All apps.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
_data set ["follow", true]; // fn_followFrame keeps the map on you
private _left = 50;
private _x = _left + 4;
private _side = _w - _x - 2;
private _bottom = _h - 12;

// The map. A click opens it in Holocom, the wheel zooms.
private _map = [_display, "page", [2, 8, _left, _bottom - 15.4]] call LODESTAR_fnc_newMap;
_data set ["map", _map];
_map setVariable ["LODESTAR_showMe", true];
_map setVariable ["LODESTAR_symbolSize", 28];
_map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
_map ctrlAddEventHandler ["MouseButtonClick", {
    params ["_map", "_button"];
    if (_button != 0) exitWith {};
    [{
        params ["_view", "_display"];
        if (!isNull _display) then {[_display, "HOLOCOM", createHashMapFromArray [["view", _view]]] call LODESTAR_fnc_showPage};
    }, [[_map] call LODESTAR_fnc_getMapView, ctrlParent _map]] call CBA_fnc_execNextFrame;
}];
(_data getOrDefault ["view", [[], 600]]) params ["", "_metres"];
[_map, getPosWorld player select [0, 2], _metres, true] call LODESTAR_fnc_setMapView;

// The newest message: press it to answer.
private _reply = [_display, "page", [_x, 23, _side, 11.4], "", {
    params ["", "_display"];
    private _channel = (_display getVariable "LODESTAR_data") getOrDefault ["last", "ALL"];
    [_display, "COMMS", createHashMapFromArray [["channel", _channel]]] call LODESTAR_fnc_showPage;
}] call LODESTAR_fnc_button;
_reply ctrlSetTooltip "Open this conversation";
_data set ["from", [_display, "page", [_x + 1, 23.5, _side - 2, 3.4], "", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text];
_data set ["words", [_display, "page", [_x + 1, 27, _side - 2, 6.8], "", 2.7, [ICE,1], "MULTI"] call LODESTAR_fnc_text];
// Your squad, three people. The worst off come first.
private _rows = [];
for "_i" from 0 to 2 do {
    private _y = 35.4 + _i * 3.8;
    _rows pushBack [
        [_display, "page", [_x, _y, _side - 15, 3.6], "", 2.6, [ICE,1]] call LODESTAR_fnc_text,
        [_display, "page", [_x + _side - 16, _y, 16, 3.6], "", 2.4, [ICE_DIM,1], "RIGHT"] call LODESTAR_fnc_text
    ];
};
_data set ["squad", _rows];

// Two things you report without looking for them.
private _half = (_left - 1.2) / 2;
[_display, "page", [2, _bottom - 6.2, _half, 5], "Contact", {
    [_this select 1, "HOLOCOM", createHashMapFromArray [["mode", "CONTACT"]]] call LODESTAR_fnc_showPage;
}, [], "NORMAL", UI(icon_contact)] call LODESTAR_fnc_button;
[_display, "page", [3.2 + _half, _bottom - 6.2, _half, 5], "Send my position", {
    ["MESSAGE", ["GROUP", group player, "My position.", getPosWorld player select [0, 2]]] call LODESTAR_fnc_send;
}, [], "NORMAL", UI(icon_marker), 2.5] call LODESTAR_fnc_button;

// The apps you need most. The rest is behind the squares at the top.
private _width = (_w - 4) / 5;
{
    _x params ["_page", "_name", "_icon"];
    private _x0 = 2 + _forEachIndex * _width;
    private _button = [_display, "page", [_x0 + 1, _bottom, _width - 2, 11], "", {
        params ["_page", "_display"];
        [_display, _page] call LODESTAR_fnc_showPage;
    }, _page, "PLAIN"] call LODESTAR_fnc_button;
    _button ctrlSetTooltip _name;
    private _picture = [_display, "page", "LODESTAR_PictureKeep", [_x0 + _width / 2 - 3.3, _bottom + 0.6, 6.6, 6.6]] call LODESTAR_fnc_create;
    _picture ctrlSetText _icon;
    _data set [_page, [_display, "page", [_x0, _bottom + 7.5, _width, 3.2], _name, 2.4, [ICE,1], "CENTER", true] call LODESTAR_fnc_text];
} forEach [
    ["COMMS", "Comms", UI(app_comms)],
    ["REPORTS", "Reports", UI(app_reports)],
    ["DRONES", "Drones", UI(app_drones)],
    ["CAMERAS", "Cameras", UI(app_cameras)],
    ["VEHICLES", "Vehicles", UI(app_vehicles)]
];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    // Your newest open order, or what to do without one. Drawn again only when it changes.
    private _orders = ["ORDER"] call LODESTAR_fnc_records select {_x select REC_DATA select 0 == group player && {_x select REC_DATA select ORDER_STATE != "DONE"}};
    private _state = if (_orders isEqualTo []) then {[-1, ""]} else {[_orders select -1 select REC_ID, _orders select -1 select REC_DATA select ORDER_STATE]};
    if (_state isNotEqualTo (_data getOrDefault ["order", []])) then {
        _data set ["order", _state];
        [_display, "order"] call LODESTAR_fnc_clear;
        (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w"];
        private _x = 54;
        private _side = _w - _x - 2;
        _state params ["_id", "_step"];
        [_display, "order", [_x, 8, _side, 14], [RAISED,1], [[OUTLINE,1], [GOLD,1]] select (_step == "NEW")] call LODESTAR_fnc_panel;
        if (_id < 0) exitWith {
            [_display, "order", [_x + 1, 8.8, _side - 2, 4], "No orders", 3, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
            _data set ["way", [_display, "order", [_x + 1, 13, _side - 2, 3.6], "New ones show up here.", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text];
        };
        private _content = _orders select -1 select REC_DATA;
        [_display, "order", [_x + 1, 8.6, _side - 2, 4], format ["%1, grid %2", _content select 2, mapGridPosition (_content select 3)], 3, [GOLD,1], "LEFT", true] call LODESTAR_fnc_text;
        _data set ["way", [_display, "order", [_x + 1, 12.4, _side - 2, 3.4], "", 2.4, [ICE,1]] call LODESTAR_fnc_text];
        private _half = (_side - 3) / 2;
        [_display, "order", [_x + 1, 16.8, _half, 4.4], ["Done", "Accept"] select (_step == "NEW"), {
            params ["_arguments"];
            ["ORDER_STATE", _arguments] call LODESTAR_fnc_send;
        }, [_id, ["DONE", "ACCEPTED"] select (_step == "NEW")], ["NORMAL", "GOLD"] select (_step == "NEW")] call LODESTAR_fnc_button;
        [_display, "order", [_x + 2 + _half, 16.8, _half, 4.4], "On the map", {
            params ["_place", "_display"];
            [_display, "HOLOCOM", createHashMapFromArray [["view", [_place, 600]], ["spot", _place]]] call LODESTAR_fnc_showPage;
        }, _content select 3] call LODESTAR_fnc_button;
    };
    if (_orders isNotEqualTo []) then {
        private _place = _orders select -1 select REC_DATA select 3;
        private _note = _orders select -1 select REC_DATA select 4;
        (_data get "way") ctrlSetText format ["%1 m, %2°%3", round (player distance2D _place), round (player getDir _place), ["", format ["  %1", _note]] select (_note != "")];
    };

    // Only conversations you are in reach this machine.
    private _messages = ["MESSAGE"] call LODESTAR_fnc_records select {_x select REC_DATA select 4 != getPlayerUID player};
    if (_messages isEqualTo []) then {
        (_data get "from") ctrlSetText "Messages";
        (_data get "words") ctrlSetText "Nothing new.";
    } else {
        private _newest = _messages select -1;
        private _channel = [_newest] call LODESTAR_fnc_channelOf;
        _data set ["last", _channel];
        private _text = _newest select REC_DATA select 2;
        (_data get "from") ctrlSetText format ["%1, %2", _newest select REC_AUTHOR, _newest select REC_TIME];
        (_data get "from") ctrlSetTextColor ([[ICE_DIM,1], [GOLD,1]] select (_channel in LODESTAR_unread));
        (_data get "words") ctrlSetText (if (count _text > 58) then {(_text select [0, 56]) + "..."} else {_text});
    };

    private _people = (units group player - [player]) apply {
        ([_x] call LODESTAR_fnc_health) params ["_health", "_down"];
        [[_health, -1] select _down, _x]
    };
    _people = [_people, [], {_x select 0}, "ASCEND"] call BIS_fnc_sortBy;
    {
        _x params ["_name", "_how"];
        if (_forEachIndex >= count _people) then {
            _name ctrlSetText (["", "Nobody else in your group"] select (_forEachIndex == 0 && {_people isEqualTo []}));
            _how ctrlSetText "";
        } else {
            (_people select _forEachIndex) params ["_health", "_unit"];
            private _more = count _people - count (_data get "squad");
            private _bad = _health < 0.75;
            _name ctrlSetText (if (_forEachIndex == 2 && {_more > 0}) then {format ["%1, and %2 more", [_unit] call LODESTAR_fnc_callsign, _more]} else {[_unit] call LODESTAR_fnc_callsign});
            _how ctrlSetText (switch (true) do {
                case (!alive _unit): {"Dead"};
                case (_health < 0): {"Down"};
                case (_bad): {"Hurt"};
                default {format ["%1 m", round (player distance _unit)]};
            });
            _how ctrlSetTextColor ([[ICE_DIM,1], [HOSTILE,1]] select _bad);
        };
    } forEach (_data get "squad");

    private _unread = 0;
    {_unread = _unread + _y} forEach LODESTAR_unread;
    (_data get "COMMS") ctrlSetText (["Comms", format ["Comms, %1 new", _unread]] select (_unread > 0));
    (_data get "COMMS") ctrlSetTextColor ([[ICE,1], [GOLD,1]] select (_unread > 0));
}];
