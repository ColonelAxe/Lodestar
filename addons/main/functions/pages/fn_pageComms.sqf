#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Data: channel ("ALL", "LEADERS", a group's name, or "@" and a player's id), focus (start typing at once).
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
if !("channel" in _data) then {_data set ["channel", "ALL"]};
private _left = _w * 0.28;

private _list = [_display, "page", [2, 8, _left, _h - 10], {
    params ["_channel", "_display"];
    (_display getVariable "LODESTAR_data") set ["channel", _channel];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list;
_data set ["list", _list];

private _x = _left + 4;
private _width = _w - _x - 2;
_data set ["title", [_display, "page", [_x, 7.6, _width, 4], "", 3.2, [ICE,1], "LEFT", true] call LODESTAR_fnc_text];
[_display, "page", [_x, 12, _width, _h - 27], [RAISED,1]] call LODESTAR_fnc_panel;
private _scroll = [_display, "page", "LODESTAR_Scroll", [_x + 1, 12.8, _width - 1.6, _h - 28.6]] call LODESTAR_fnc_create;
_data set ["scroll", _scroll];
_data set ["width", _width - 4];
_data set ["bubbles", []];

// One press sends these.
private _bw = (_width - 3.2) / 5;
{
    private _quick = _x;
    _quick params ["_label", "_text"];
    [_display, "page", [_left + 4 + _forEachIndex * (_bw + 0.8), _h - 13.8, _bw, 4.6], _label, {
        params ["_text", "_display"];
        [_display, _text] call ((_display getVariable "LODESTAR_data") get "send");
    }, _text, "NORMAL", "", 2.3] call LODESTAR_fnc_button;
} forEach [["Copy", "Copy."], ["Moving", "Moving."], ["In position", "In position."], ["Need help", "Need help here."], ["My position", "My position."]];

[_display, "page", [_x, _h - 8, _width - 14, 5.4], [FIELD,1]] call LODESTAR_fnc_panel;
private _edit = [_display, "page", "LODESTAR_Edit", [_x + 0.6, _h - 7.6, _width - 15.2, 4.6]] call LODESTAR_fnc_create;
_edit ctrlSetFontHeight (2.8 * _uh);
_edit ctrlSetText (_data getOrDefault ["draft", ""]);
_data set ["edit", _edit];
// [display, ready-made text]. Without a text it sends what was typed.
_data set ["send", {
    params ["_display", ["_quick", ""]];
    private _data = _display getVariable "LODESTAR_data";
    private _edit = _data get "edit";
    private _channel = _data get "channel";
    private _text = [_quick, (ctrlText _edit) trim [" ", 0]] select (_quick == "");
    if (_text == "") exitWith {};
    private _target = grpNull;
    if (_channel select [0, 1] == "@") then {
        _target = _channel select [1, 100];
        _channel = "PLAYER";
    };
    if !(_channel in ["ALL", "LEADERS", "PLAYER"]) then {
        private _index = LODESTAR_tracks findIf {_x select TRK_NAME == _channel};
        if (_index >= 0) then {_target = LODESTAR_tracks select _index select TRK_GROUP};
        _channel = "GROUP";
    };
    if (_channel == "GROUP" && {isNull _target}) exitWith {hint "That group is no longer there."};
    // These two only help with a place on the map.
    private _position = [[], getPosWorld player select [0, 2]] select (_quick in ["Need help here.", "My position."]);
    ["MESSAGE", [_channel, _target, _text, _position]] call LODESTAR_fnc_send;
    if (_quick == "") then {_edit ctrlSetText ""};
}];
if (_data getOrDefault ["focus", false]) then {ctrlSetFocus _edit};
_edit ctrlAddEventHandler ["KeyDown", {
    params ["_control", "_key"];
    if !(_key in [28, 156]) exitWith {false}; // Enter
    [ctrlParent _control] call ((ctrlParent _control getVariable "LODESTAR_data") get "send");
    true
}];
[_display, "page", [_w - 14, _h - 8, 12, 5.4], "Send", {
    params ["", "_display"];
    [_display] call ((_display getVariable "LODESTAR_data") get "send");
}, [], "GOLD"] call LODESTAR_fnc_button;

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _channel = _data get "channel";
    LODESTAR_unread deleteAt _channel;

    private _badge = {
        private _count = LODESTAR_unread getOrDefault [_this, 0];
        ["", format ["%1 new", _count]] select (_count > 0)
    };
    private _own = groupId group player;
    private _rows = [["Everyone", "ALL" call _badge, "ALL"], ["Leaders", "LEADERS" call _badge, "LEADERS"], [_own + " (you)", _own call _badge, _own]];
    {
        private _name = _x select TRK_NAME;
        if (_name != _own && {_x select TRK_SYMBOL != "drone"}) then {_rows pushBack [_name, _name call _badge, _name]};
    } forEach LODESTAR_tracks;
    // People on your side, for a private message.
    private _names = createHashMap;
    {
        private _id = "@" + getPlayerUID _x;
        _names set [_id, [_x] call LODESTAR_fnc_callsign];
        if (_x != player) then {_rows pushBack [[_x] call LODESTAR_fnc_callsign, _id call _badge, _id, [HOLO,1]]};
    } forEach ((call LODESTAR_fnc_players) select {side group _x == side group player});
    [_data get "list", _rows, _channel] call LODESTAR_fnc_fillList;

    (_data get "title") ctrlSetText (switch (_channel) do {
        case "ALL": {"Everyone on your side"};
        case "LEADERS": {"Group leaders"};
        default {[_channel, format ["%1, private", _names getOrDefault [_channel, "Left the game"]]] select (_channel select [0, 1] == "@")};
    });
    LODESTAR_lastChannel = _channel;

    // A hologram call with the person in this conversation. Hang up is there in every conversation.
    private _mine = call LODESTAR_fnc_callMine;
    private _button = switch (true) do {
        case (_mine isNotEqualTo [] && {_mine select CALL_STATE == "RING"} && {_mine select CALL_WHO != player}): {["Answer", "ANSWER", _mine select CALL_ID, "GOLD"]};
        case (_mine isNotEqualTo []): {["Hang up", "END", _mine select CALL_ID, "ACTIVE"]};
        case (_channel select [0, 1] == "@" && {_channel in _names}): {["Hologram call", "CALL", _channel, "NORMAL"]};
        default {[]};
    };
    if (_button isNotEqualTo (_data getOrDefault ["call", 0])) then {
        _data set ["call", _button];
        [_display, "call"] call LODESTAR_fnc_clear;
        if (_button isNotEqualTo []) then {
            _button params ["_words", "_action", "_id", "_style"];
            (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w"];
            [_display, "call", [_w - 21, 7.2, 19, 4.4], _words, {
                params ["_arguments"];
                _arguments params ["_action", "_id"];
                if (_action == "ANSWER") exitWith {call LODESTAR_fnc_callAnswer};
                if (_action == "CALL") then {
                    private _players = (call LODESTAR_fnc_players) select {"@" + getPlayerUID _x == _id};
                    _id = _players param [0, objNull];
                };
                [_action, _id] call LODESTAR_fnc_callAsk;
            }, [_action, _id], _style, "", 2.5] call LODESTAR_fnc_button;
        };
    };

    private _messages = ["MESSAGE"] call LODESTAR_fnc_records select {[_x] call LODESTAR_fnc_channelOf == _channel};
    private _state = [_channel, _messages apply {_x select REC_ID}];
    if (_state isEqualTo (_data getOrDefault ["shown", []])) exitWith {};
    _data set ["shown", _state];

    {{ctrlDelete _x} forEach _x} forEach (_data get "bubbles");
    private _bubbles = [];
    (_display getVariable "LODESTAR_grid") params ["", "", "", "_uh"];
    private _scroll = _data get "scroll";
    private _width = _data get "width";
    private _me = getPlayerUID player;
    private _y = 0;
    if (_messages isEqualTo []) then {
        private _empty = [_display, "", "LODESTAR_Text", [0, 0, _width, 4], _scroll] call LODESTAR_fnc_create;
        _empty ctrlSetFontHeight (2.8 * _uh);
        _empty ctrlSetTextColor [ICE_DIM,1];
        _empty ctrlSetText "No messages here yet.";
        _bubbles pushBack [_empty];
    };
    // Yours on the right, the others on the left. The newest 40 are enough to scroll through.
    {
        (_x select REC_DATA) params ["", "", "_words", "_position", "_from"];
        private _mine = _from == _me;
        private _bw = _width * 0.8;
        private _bx = [0, _width - _bw] select _mine;
        private _paint = [[RAISED_OVER,1], [ROW,1]] select _mine;
        private _back = [_display, "", "LODESTAR_Fill", [_bx, _y, _bw, 4], _scroll] call LODESTAR_fnc_create;
        _back ctrlSetBackgroundColor _paint;

        // Built with "text", so nothing a player types is read as formatting.
        private _name = text format ["%1, %2", [_x select REC_AUTHOR, "You"] select _mine, _x select REC_TIME];
        _name setAttributes ["color", ["#9aa4a6", "#c9dcec"] select _mine];
        private _parts = [_name, lineBreak, text _words];
        private _body = [_display, "", "LODESTAR_Structured", [_bx + 1, _y + 0.5, _bw - 2, 4], _scroll] call LODESTAR_fnc_create;
        _body ctrlSetFontHeight (2.7 * _uh);
        _body ctrlSetStructuredText composeText _parts;
        private _tall = (ctrlTextHeight _body) / _uh;
        // A shared place gets its own button under the words.
        private _extra = [0, 5] select (_position isNotEqualTo []);
        {
            _x params ["_control", "_height"];
            private _rect = ctrlPosition _control;
            _rect set [3, _height * _uh];
            _control ctrlSetPosition _rect;
            _control ctrlCommit 0;
        } forEach [[_back, _tall + 1 + _extra], [_body, _tall]];
        private _controls = [_back, _body] + ([_display, "", [_bx, _y, _bw, _tall + 1 + _extra], 1.2, [RAISED,1], _scroll] call LODESTAR_fnc_corners);
        if (_position isNotEqualTo []) then {
            private _place = [_bx + 1, _y + _tall + 0.8, _bw - 2, 4.2];
            private _plate = [_display, "", "LODESTAR_Fill", _place, _scroll] call LODESTAR_fnc_create;
            _plate ctrlSetBackgroundColor [SCREEN,0.55];
            _controls pushBack _plate;
            _controls append ([_display, "", _place, 1, _paint, _scroll] call LODESTAR_fnc_corners);
            private _button = [_display, "", "LODESTAR_Button", _place, _scroll] call LODESTAR_fnc_create;
            _button ctrlSetText format ["Show grid %1 on the map", mapGridPosition _position];
            _button ctrlSetTextColor [ICE,1];
            _button ctrlSetFontHeight (2.5 * _uh);
            _button setVariable ["LODESTAR_place", _position];
            _button ctrlAddEventHandler ["ButtonClick", {
                params ["_control"];
                [{
                    params ["_position", "_display"];
                    if (!isNull _display) then {[_display, "HOLOCOM", createHashMapFromArray [["view", [_position, 600]], ["spot", _position]]] call LODESTAR_fnc_showPage};
                }, [_control getVariable "LODESTAR_place", ctrlParent _control]] call CBA_fnc_execNextFrame;
            }];
            _controls pushBack _button;
        };
        _bubbles pushBack _controls;
        _y = _y + _tall + _extra + 1.8;
    } forEach (_messages select [(count _messages - 40) max 0, 40]);
    _data set ["bubbles", _bubbles];
    // The new height counts from the next frame.
    [{if (!isNull _this) then {_this ctrlSetScrollValues [1, -1]}}, _scroll] call CBA_fnc_execNextFrame;
}];
