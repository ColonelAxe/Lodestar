#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Orders, contacts, markers and lines, newest first. Data: chosen (record number as text).
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
private _left = _w * 0.5;

_data set ["list", [_display, "page", [2, 8, _left, _h - 10], {
    params ["_id", "_display"];
    (_display getVariable "LODESTAR_data") set ["chosen", _id];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];
_data set ["rect", [_left + 4, 8, _w - _left - 6, _h - 10]];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _records = ["ORDER", "CONTACT", "MARKER", "LINE", "PHOTO", "BLACKBOX"] call LODESTAR_fnc_records;
    reverse _records;
    private _chosen = _data getOrDefault ["chosen", ""];
    if (_records findIf {str (_x select REC_ID) == _chosen} < 0) then {
        _chosen = if (_records isEqualTo []) then {""} else {str (_records select 0 select REC_ID)};
        _data set ["chosen", _chosen];
    };
    private _stateText = createHashMapFromArray [["NEW", "Sent"], ["ACCEPTED", "Accepted"], ["DONE", "Done"]];
    [_data get "list", _records apply {
        private _content = _x select REC_DATA;
        private _id = str (_x select REC_ID);
        switch (_x select REC_KIND) do {
            case "ORDER": {[format ["%1: %2", _content select 1, _content select 2], _stateText get (_content select ORDER_STATE), _id, [GOLD,1]]};
            case "CONTACT": {[format ["Contact: %1 %2", _content select 2, _content select 0], _x select REC_TIME, _id, [HOSTILE,1]]};
            case "BLACKBOX": {[format ["Black box: %1", _content select 0], _content select 5, _id, [1,0.6,0.25,1]]};
            default {[([_x] call LODESTAR_fnc_recordInfo) select 0, _x select REC_AUTHOR, _id]};
        }
    }, _chosen] call LODESTAR_fnc_fillList;

    private _index = _records findIf {str (_x select REC_ID) == _chosen};
    private _shown = [_chosen, if (_index < 0) then {[]} else {+(_records select _index select REC_DATA)}, (missionNamespace getVariable ["LODESTAR_replays", []]) apply {_x select 1}, (missionNamespace getVariable ["LODESTAR_posts", []]) findIf {([player, _x] call LODESTAR_fnc_canUse) == ""}];
    if (_shown isEqualTo (_data getOrDefault ["shown", 0])) exitWith {};
    _data set ["shown", _shown];

    [_display, "side"] call LODESTAR_fnc_clear;
    (_data get "rect") params ["_left", "_top", "_width", "_height"];
    [_display, "side", _data get "rect", [RAISED,1]] call LODESTAR_fnc_panel;
    if (_index < 0) exitWith {
        [_display, "side", [_left + 2, _top + 2, _width - 4, 10], "Orders, contact reports, markers and lines from your side appear here.", 2.8, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
    };

    private _record = _records select _index;
    private _content = _record select REC_DATA;
    private _kind = _record select REC_KIND;
    ([_record] call LODESTAR_fnc_recordInfo) params ["_title", "_lines", "_position"];
    [_display, "side", [_left + 1.5, _top + 1, _width - 3, 5], _title, 3.6, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
    [_display, "side", [_left + 1.5, _top + 7, _width - 3, 24], _lines joinString endl, 2.8, [ICE,1], "MULTI"] call LODESTAR_fnc_text;

    private _buttons = [["Show on map", {
        params ["_position", "_display"];
        [_display, "HOLOCOM", createHashMapFromArray [["view", [_position, 800]], ["spot", _position]]] call LODESTAR_fnc_showPage;
    }, _position, "GOLD"]];
    private _id = _record select REC_ID;
    private _ours = group player in [_record select REC_GROUP, _content select 0];
    if (_kind == "PHOTO" || {_kind == "CONTACT" && {_content param [4, []] isNotEqualTo []}}) then {
        _buttons pushBack ["See the photo", {
            params ["_id", "_display"];
            [_display, "PHOTOS", createHashMapFromArray [["photo", format ["R%1", _id]]]] call LODESTAR_fnc_showPage;
        }, _id, "NORMAL"];
    };
    if (_kind == "BLACKBOX") then {
        // The map button plays it there. At a command post it can play on the 3D table too.
        _buttons set [0, ["Play on the map", {
            params ["_what", "_display"];
            _what params ["_id", "_position"];
            LODESTAR_tapeShown = [_id, CBA_missionTime];
            [_display, "HOLOCOM", createHashMapFromArray [["view", [_position, 500]]]] call LODESTAR_fnc_showPage;
        }, [_id, _position], "GOLD"]];
        private _post = (missionNamespace getVariable ["LODESTAR_posts", []]) findIf {_x select POST_NAME != "" && {([player, _x] call LODESTAR_fnc_canUse) == ""} && {(_x select POST_SCREENS) findIf {_x select SCR_SURFACE == TABLE_SURFACE} >= 0}};
        if (_post >= 0) then {
            private _playing = (missionNamespace getVariable ["LODESTAR_replays", []]) findIf {_x select 0 == _post && {_x select 1 == _id}} >= 0;
            _buttons pushBack [["Play on the holo table", "Stop the holo table"] select _playing, {
                [player, _this select 0 select 0, _this select 0 select 1] remoteExecCall ["LODESTAR_fnc_tapeRequest", 2];
            }, [["PLAY", _id], ["STOP", _post]] select _playing, ["NORMAL", "ACTIVE"] select _playing];
        };
    };
    if (_kind == "ORDER" && {_ours}) then {
        private _state = _content select ORDER_STATE;
        if (_state == "NEW" && {_content select 0 == group player}) then {
            _buttons pushBack ["Accept order", {["ORDER_STATE", [_this select 0, "ACCEPTED"]] call LODESTAR_fnc_send}, _id, "NORMAL"];
        };
        if (_state != "DONE") then {
            _buttons pushBack ["Mark as done", {["ORDER_STATE", [_this select 0, "DONE"]] call LODESTAR_fnc_send}, _id, "NORMAL"];
        };
    };
    if ([player] call LODESTAR_fnc_isLeader || {_record select REC_GROUP == group player}) then {
        _buttons pushBack ["Remove for everyone", {["REMOVE", [_this select 0]] call LODESTAR_fnc_send}, _id, "NORMAL"];
    };
    {
        _x params ["_label", "_code", "_argument", "_style"];
        [_display, "side", [_left + 2, _top + _height - 7 - _forEachIndex * 6, _width - 4, 5], _label, _code, _argument, _style] call LODESTAR_fnc_button;
    } forEach _buttons;
}];
