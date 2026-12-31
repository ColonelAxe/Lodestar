#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// The command posts of this mission. Controls open only when you stand at one.
params ["_display", "_data"];
_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
    private _posts = (missionNamespace getVariable ["LODESTAR_posts", []]) select {_x select POST_NAME != ""};
    private _rows = _posts apply {
        private _objects = (_x select POST_OBJECTS) select {!isNull _x};
        private _distance = selectMin (_objects apply {round ((player distance _x) / 10) * 10});
        private _reason = [player, _x] call LODESTAR_fnc_canUse;
        [_x select POST_ID, _x select POST_NAME, count (_x select POST_SCREENS), if (_objects isEqualTo []) then {-1} else {_distance}, _reason, call {
            // What the call button does here: [words, action, number, style]
            private _post = _x;
            private _calls = missionNamespace getVariable ["LODESTAR_calls", []];
            private _index = _calls findIf {(_x select CALL_POST) isEqualTo (_post select POST_ID)};
            private _there = [player, _post] call LODESTAR_fnc_callAt;
            if (_index < 0) exitWith {["Call", "CALL", _post select POST_ID, ["NORMAL", "OFF"] select (_there || {!(_post select POST_SIDE in [sideUnknown, side group player])})]};
            (_calls select _index) params ["_number", "_who", "", "_state"];
            if (_there && {_state == "RING"} && {_who != player}) exitWith {["Answer", "ANSWER", _number, "GOLD"]};
            if (_there || {_who == player}) exitWith {["Hang up", "END", _number, "ACTIVE"]};
            ["In a call", "", -1, "OFF"]
        }]
    };
    if (_rows isEqualTo (_data getOrDefault ["shown", 0])) exitWith {};
    _data set ["shown", _rows];
    [_display, "page"] call LODESTAR_fnc_clear;
    if (_rows isEqualTo []) exitWith {
        [_display, "page", [4, 14, _w - 8, 12], "There is no command post in this mission. Mission makers and Zeus can add one with the module Lodestar, Command post.", 3, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
    };
    {
        _x params ["_id", "_name", "_screens", "_distance", "_reason", "_call"];
        private _top = 9 + _forEachIndex * 8;
        if (_top > _h - 9) then {break};
        [_display, "page", [2, _top, _w - 4, 7]] call LODESTAR_fnc_panel;
        [_display, "page", [4, _top + 0.4, _w - 44, 3.4], _name, 3, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        [_display, "page", [4, _top + 3.4, _w - 38, 3], format ["%1 screens, %2", _screens, if (_reason == "") then {"you are here"} else {if (_distance < 0) then {_reason} else {format ["%1 m away. %2", _distance, _reason]}}], 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
        _call params ["_words", "_action", "_number", "_style"];
        [_display, "page", [_w - 30, _top + 1, 11.4, 5], _words, {
            params ["_what"];
            _what params ["_action", "_number"];
            if (_action == "ANSWER") then {call LODESTAR_fnc_callAnswer} else {[_action, _number] call LODESTAR_fnc_callAsk};
        }, [_action, _number], _style] call LODESTAR_fnc_button;
        [_display, "page", [_w - 18, _top + 1, 14, 5], "Open", {
            params ["_id", "_display"];
            [_display, "CONSOLE", createHashMapFromArray [["post", _id]]] call LODESTAR_fnc_showPage;
        }, _id, ["OFF", "GOLD"] select (_reason == "" && {_screens > 0})] call LODESTAR_fnc_button;
    } forEach _rows;
    [_display, "page", [4, _h - 7, _w - 8, 4], "Call: you appear there as a hologram. Speak over your radio. To call a player, pick a name in Comms.", 2.2, [ICE_DIM,1]] call LODESTAR_fnc_text;
}];
