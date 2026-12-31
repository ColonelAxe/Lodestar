#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// The panel beside the map: unit details, or the form of the chosen tool.
// [display, only when the shown details changed]
params ["_display", ["_onlyChanges", false]];
private _data = _display getVariable "LODESTAR_data";
private _mode = _data get "mode";
private _group = _data get "selected";
(_data get "sideRect") params ["_left", "_top", "_w", "_h"];
// The handheld has no room for a form under the unit list, so the form takes the whole column.
private _wholeColumn = _mode in ["MARKER", "DRAW"] || {_mode != "UNIT" && {_display getVariable "LODESTAR_kind" == "HANDHELD"}};
private _record = LODESTAR_records getOrDefault [_data get "record", []];
private _full = ["wideMap"] call LODESTAR_fnc_pref && {_mode == "UNIT"} && {!(_data get "peek")};
[_display, _data, _full] call (_data get "layout");
if (_wholeColumn) then {
    _h = _top + _h - 7.5;
    _top = 7.5;
};
{_x ctrlShow !(_wholeColumn || _full)} forEach [_data get "list", _data get "listTitle"];

// Work out the details first, so an unchanged panel is not rebuilt.
private _index = LODESTAR_tracks findIf {_x select TRK_GROUP == _group};
private _lines = [];
private _title = "No unit selected";
if (_index >= 0) then {
    (LODESTAR_tracks select _index) params ["_name", "", "_vehicle", "_symbol", "_status", "_ready", "_total"];
    _title = _name;
    private _leader = leader _group;
    private _what = if (_symbol == "infantry") then {"Infantry"} else {getText (configOf _vehicle >> "displayName")};
    _lines = [
        format ["%1, %2 %3", _what, _total, ["people", "person"] select (_total == 1)],
        ["Uncrewed", format ["Led by %1 %2", [rank _leader, "displayName"] call BIS_fnc_rankParams, [_leader] call LODESTAR_fnc_callsign]] select (_symbol != "drone"),
        format ["Grid %1", mapGridPosition _vehicle],
        format ["%1 ready, %2 down", _ready, _total - _ready],
        format ["%1, %2 m from you", _status, round ((player distance _vehicle) / 10) * 10]
    ];
};
private _info = [];
if (_record isNotEqualTo []) then {
    _info = [_record] call LODESTAR_fnc_recordInfo;
    _title = _info select 0;
    _lines = _info select 1;
};
private _shown = [_mode, _title, _lines, _data get "record", _full];
if (_onlyChanges && {_shown isEqualTo (_data getOrDefault ["shown", []])}) exitWith {};
_data set ["shown", _shown];

// Keep what was typed when a form is redrawn.
private _edit = _data getOrDefault ["edit", controlNull];
if (!isNull _edit) then {_data set ["note", ctrlText _edit]};
_data set ["edit", controlNull];
private _grid = _data getOrDefault ["markerGrid", controlNull];
if (!isNull _grid) then {_data set ["gridScroll", (ctrlScrollValues _grid) select 0]};
[_display, "side"] call LODESTAR_fnc_clear;
if (_full) exitWith {};
[_display, "side", [_left, _top, _w, _h], [RAISED,1]] call LODESTAR_fnc_panel;

private _half = (_w - 5) / 2;
private _bottom = _top + _h - 7;
private _heading = {
    [_display, "side", [_left + 1.5, _top + 1, _w - 3, 4], _this, 3.3, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
};
private _noteBox = {
    params ["_row", "_hint"];
    [_display, "side", [_left + 1.5, _row, _w - 3, 3], _hint, 2.3, [ICE_DIM,1]] call LODESTAR_fnc_text;
    [_display, "side", [_left + 2, _row + 3, _w - 4, 4.2], [FIELD,1]] call LODESTAR_fnc_panel;
    private _box = [_display, "side", "LODESTAR_Edit", [_left + 2.4, _row + 3.2, _w - 4.8, 3.8]] call LODESTAR_fnc_create;
    _box ctrlSetFontHeight (2.6 * ((_display getVariable "LODESTAR_grid") select 3));
    _box ctrlSetText (_data getOrDefault ["note", ""]);
    _data set ["edit", _box];
};
// A block of choices, two or three in a row. Remembers the choice under _key.
private _choices = {
    params ["_row", "_key", "_options", "_columns"];
    private _cw = (_w - 4 - (_columns - 1) * 0.8) / _columns;
    {
        _x params ["_value", "_label"];
        [_display, "side", [_left + 2 + (_forEachIndex % _columns) * (_cw + 0.8), _row + floor (_forEachIndex / _columns) * 4.4, _cw, 4], _label, {
            params ["_choice", "_display"];
            (_display getVariable "LODESTAR_data") set _choice;
            [_display] call LODESTAR_fnc_holocomSide;
        }, [_key, _value], ["NORMAL", "ACTIVE"] select (_data get _key == _value), "", 2.3] call LODESTAR_fnc_button;
    } forEach _options;
};
private _swatches = {
    params ["_row"];
    [_display, "side", [_left + 2, _row, _w - 4], _data get "colour", _pick] call LODESTAR_fnc_inks;
};
private _pick = {
    params ["_control"];
    [{
        params ["_choice", "_display"];
        if (isNull _display) exitWith {};
        (_display getVariable "LODESTAR_data") set _choice;
        [_display] call LODESTAR_fnc_holocomSide;
    }, [_control getVariable "LODESTAR_pick", ctrlParent _control]] call CBA_fnc_execNextFrame;
};
private _position = _data getOrDefault ["position", []];
(_data get "map") setVariable ["LODESTAR_style", [_data get "colour", _data get "shape", ["", _data get "markerType"] select (_mode == "MARKER"), _data get "direction"]];
private _cancel = {
    [_display, "side", [_left + 3 + _half, _bottom, _half, 5], "Cancel", {
        params ["", "_display"];
        [_display, (_display getVariable "LODESTAR_data") get "mode"] call LODESTAR_fnc_holocomTool;
    }] call LODESTAR_fnc_button;
};

switch (_mode) do {
    case "ORDER": {
        (format ["Order %1", _title]) call _heading;
        private _allowed = [player] call LODESTAR_fnc_isLeader || {missionNamespace getVariable ["LODESTAR_ordersByAll", false]};
        [_display, "side", [_left + 1.5, _top + 4.6, _w - 3, 3], switch (true) do {
            case (!_allowed): {"Only group leaders can give orders."};
            case (_position isEqualTo []): {"Click the map to place it."};
            default {format ["At grid %1", mapGridPosition _position]};
        }, 2.4, [GOLD,1]] call LODESTAR_fnc_text;
        [_top + 8, "task", ["Move", "Attack", "Defend", "Recon", "Regroup"] apply {[_x, _x]}, 3] call _choices;
        [_top + 16.8, "Add a line, if you want"] call _noteBox;
        [_display, "side", [_left + 2, _bottom, _half, 5], "Give order", {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            ["ORDER", [_data get "selected", _data get "task", _data get "position", ctrlText (_data get "edit")]] call LODESTAR_fnc_send;
            [_display, "ORDER"] call LODESTAR_fnc_holocomTool;
        }, [], ["OFF", "GOLD"] select (_allowed && {_position isNotEqualTo []} && {_index >= 0})] call LODESTAR_fnc_button;
        call _cancel;
    };
    case "CONTACT": {
        "Report contact" call _heading;
        [_display, "side", [_left + 1.5, _top + 4.6, _w - 3, 3], if (_position isEqualTo []) then {"Click the map to place it."} else {format ["At grid %1", mapGridPosition _position]}, 2.4, [GOLD,1]] call LODESTAR_fnc_text;
        [_top + 7.6, "type", [["infantry", "Infantry"], ["vehicle", "Vehicle"], ["armour", "Armour"], ["air", "Aircraft"], ["static", "Emplaced"], ["unknown", "Unknown"]], [3, 2] select _wholeColumn] call _choices;
        [_top + ([16.6, 21] select _wholeColumn), "strength", [["1 to 4", "1 to 4"], ["5 to 12", "5 to 12"], ["13 or more", "13+"]], 3] call _choices;
        [_top + ([20.6, 25.2] select _wholeColumn), "Add a line, if you want"] call _noteBox;
        [_display, "side", [_left + 2, _bottom, _half, 5], "Send", {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            ["CONTACT", [_data get "type", _data get "position", _data get "strength", ctrlText (_data get "edit")]] call LODESTAR_fnc_send;
            [_display, "CONTACT"] call LODESTAR_fnc_holocomTool;
        }, [], ["GOLD", "OFF"] select (_position isEqualTo [])] call LODESTAR_fnc_button;
        call _cancel;
    };
    case "MARKER": {
        private _editing = _data get "editing";
        (["New marker", "Edit marker"] select (_editing >= 0)) call _heading;
        private _type = _data get "markerType";
        private _name = _type call LODESTAR_fnc_markerName;
        [_display, "side", [_left + 1.5, _top + 4.6, _w - 3, 3], if (_position isEqualTo []) then {format ["%1. Click the map.", _name]} else {format ["%1, grid %2", _name, mapGridPosition _position]}, 2.4, [GOLD,1]] call LODESTAR_fnc_text;

        // Category, with a button to either side.
        private _all = call LODESTAR_fnc_markers;
        private _category = _data get "category";
        private _step = {
            params ["_new", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            _data set ["category", _new];
            _data set ["markerGrid", controlNull];
            _data set ["gridScroll", 0];
            [_display] call LODESTAR_fnc_holocomSide;
        };
        [_display, "side", [_left + 2, _top + 8, 4.4, 4.2], "<", _step, (_category - 1 + count _all) % count _all] call LODESTAR_fnc_button;
        [_display, "side", [_left + _w - 6.4, _top + 8, 4.4, 4.2], ">", _step, (_category + 1) % count _all] call LODESTAR_fnc_button;
        [_display, "side", [_left + 6.6, _top + 8, _w - 13.2, 4.2], _all select _category select 0, 2.6, [ICE,1], "CENTER", true] call LODESTAR_fnc_text;

        // All markers of that category. The name shows when the mouse rests on one.
        private _colourRow = _top + _h - 24.6;
        private _scroll = [_display, "side", "LODESTAR_Scroll", [_left + 2, _top + 13, _w - 3, _colourRow - _top - 13.6]] call LODESTAR_fnc_create;
        _data set ["markerGrid", _scroll];
        private _cw = (_w - 5) / 5;
        {
            _x params ["_class", "_label", "_icon"];
            private _rect = [(_forEachIndex % 5) * _cw, floor (_forEachIndex / 5) * 4.8, _cw - 0.5, 4.4];
            private _on = _class == _type;
            private _back = [_display, "", "LODESTAR_Fill", _rect, _scroll] call LODESTAR_fnc_create;
            _back ctrlSetBackgroundColor ([[RAISED_OVER,1], [ROW,1]] select _on);
            private _picture = [_display, "", "LODESTAR_PictureKeep", [_rect select 0, (_rect select 1) + 0.4, _rect select 2, 3.6], _scroll] call LODESTAR_fnc_create;
            _picture ctrlSetText _icon;
            _picture ctrlSetTextColor ([[ICE,1], [ROW_TEXT,1]] select _on);
            private _button = [_display, "", "LODESTAR_Button", _rect, _scroll] call LODESTAR_fnc_create;
            _button ctrlSetTooltip _label;
            _button setVariable ["LODESTAR_pick", ["markerType", _class]];
            _button ctrlAddEventHandler ["ButtonClick", _pick];
        } forEach (_all select _category select 1);
        _scroll ctrlSetScrollValues [_data getOrDefault ["gridScroll", 0], -1];

        [_colourRow] call _swatches;
        [_colourRow + 9.4, "Text beside it, if you want"] call _noteBox;
        private _third = (_w - 5.6) / 3;
        [_display, "side", [_left + 2, _bottom, _third, 5], "Turn", {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            _data set ["direction", ((_data get "direction") + 45) % 360];
            [_display] call LODESTAR_fnc_holocomSide;
        }, [], "NORMAL", "", 2.4] call LODESTAR_fnc_button;
        [_display, "side", [_left + 2.8 + _third, _bottom, _third, 5], "Close", {
            params ["", "_display"];
            [_display, "MARKER"] call LODESTAR_fnc_holocomTool;
        }, [], "NORMAL", "", 2.4] call LODESTAR_fnc_button;
        [_display, "side", [_left + 3.6 + _third * 2, _bottom, _third, 5], ["Place", "Save"] select (_editing >= 0), {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            private _marker = [_data get "markerType", _data get "position", _data get "colour", ctrlText (_data get "edit"), _data get "direction"];
            private _editing = _data get "editing";
            if (_editing >= 0) exitWith {
                ["MARKER_EDIT", [_editing] + _marker] call LODESTAR_fnc_send;
                [_display, "MARKER"] call LODESTAR_fnc_holocomTool;
            };
            ["MARKER", _marker] call LODESTAR_fnc_send;
            // Stay in the menu, ready for the next one.
            (_data get "edit") ctrlSetText "";
            _data set ["position", []];
            (_data get "map") setVariable ["LODESTAR_mark", []];
            [_display] call LODESTAR_fnc_holocomSide;
        }, [], ["GOLD", "OFF"] select (_position isEqualTo []), "", 2.4] call LODESTAR_fnc_button;
    };
    case "DRAW": {
        "Draw" call _heading;
        private _points = count ((_data get "map") getVariable ["LODESTAR_sketch", []]);
        [_display, "side", [_left + 1.5, _top + 5.5, _w - 3, 9], "Hold the left button and draw. Or click points, then Share.", 2.5, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
        [_top + 13, "shape", [["line", "Line"], ["arrow", "Arrow"], ["area", "Area"], ["route", "Path"]], 4] call _choices;
        [_top + 18.4] call _swatches;
        private _mine = ["LINE"] call LODESTAR_fnc_records select {_x select REC_GROUP == group player && {_x select REC_AUTHOR == [player] call LODESTAR_fnc_callsign}};
        private _line = if (_points > 0 || {_mine isEqualTo []}) then {-1} else {_mine select -1 select REC_ID};
        [_display, "side", [_left + 2, _top + 29, _w - 4, 4.6], ["Remove my last line", "Remove last point"] select (_points > 0), {
            params ["_line", "_display"];
            if (_line >= 0) exitWith {["REMOVE", [_line]] call LODESTAR_fnc_send};
            private _map = (_display getVariable "LODESTAR_data") get "map";
            private _sketch = +(_map getVariable ["LODESTAR_sketch", []]);
            _sketch deleteAt (count _sketch - 1);
            _map setVariable ["LODESTAR_sketch", _sketch];
            [_display] call LODESTAR_fnc_holocomSide;
        }, _line, ["NORMAL", "OFF"] select (_points == 0 && {_line < 0})] call LODESTAR_fnc_button;
        [_display, "side", [_left + 2, _bottom, _half, 5], "Share", {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            private _map = _data get "map";
            ["LINE", [_map getVariable ["LODESTAR_sketch", []], _data get "colour", _data get "shape"]] call LODESTAR_fnc_send;
            [_display, "DRAW"] call LODESTAR_fnc_holocomTool;
        }, [], ["GOLD", "OFF"] select (_points < 2)] call LODESTAR_fnc_button;
        call _cancel;
    };
    case "PING": {
        "Ping" call _heading;
        [_display, "side", [_left + 1.5, _top + 5.5, _w - 3, 9], "Click the map to point something out to your side. It fades after 20 seconds.", 2.5, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
        call _cancel;
    };
    default {
        _title call _heading;
        {
            [_display, "side", [_left + 1.5, _top + 5.4 + _forEachIndex * 3.4, _w - 3, 3.4], _x, 2.6, [[ICE,1], [ICE_DIM,1]] select (_forEachIndex == 0)] call LODESTAR_fnc_text;
        } forEach _lines;
        if (_record isNotEqualTo []) exitWith {
            if (_record select REC_KIND == "LINE" && {_record select REC_DATA param [2, "line"] == "route"}) then {
                private _on = LODESTAR_route == _record select REC_ID;
                [_display, "side", [_left + 3 + _half, _bottom, _half, 5], ["Follow", "Stop"] select _on, {
                    params ["_id", "_display"];
                    [[_id, -1] select (LODESTAR_route == _id)] call LODESTAR_fnc_setRoute;
                    [_display] call LODESTAR_fnc_holocomSide;
                }, _record select REC_ID, "GOLD"] call LODESTAR_fnc_button;
            };
            if ([player] call LODESTAR_fnc_isLeader || {_record select REC_GROUP == group player}) then {
                [_display, "side", [_left + 2, _bottom, _half, 5], "Remove", {
                    params ["_id", "_display"];
                    ["REMOVE", [_id]] call LODESTAR_fnc_send;
                    private _data = _display getVariable "LODESTAR_data";
                    _data set ["record", -1];
                    _data set ["peek", false];
                    [_display] call LODESTAR_fnc_holocomSide;
                }, _record select REC_ID] call LODESTAR_fnc_button;
                if (_record select REC_KIND == "MARKER") then {
                    [_display, "side", [_left + 3 + _half, _bottom, _half, 5], "Edit", {
                        params ["_record", "_display"];
                        [_display, "MARKER"] call LODESTAR_fnc_holocomTool;
                        private _data = _display getVariable "LODESTAR_data";
                        (_record select REC_DATA) params ["_type", "_position", "_colour", "_label", "_direction"];
                        {_data set _x} forEach [["editing", _record select REC_ID], ["markerType", _type], ["position", _position], ["colour", _colour], ["note", _label], ["direction", _direction]];
                        private _category = (call LODESTAR_fnc_markers) findIf {(_x select 1) findIf {_x select 0 == _type} >= 0};
                        _data set ["category", _category max 0];
                        (_data get "map") setVariable ["LODESTAR_mark", _position];
                        _data set ["edit", controlNull];
                        [_display] call LODESTAR_fnc_holocomSide;
                    }, _record, "GOLD"] call LODESTAR_fnc_button;
                };
            };
        };
        // The vehicle's shape, large.
        if (_index >= 0 && {LODESTAR_tracks select _index select TRK_SHAPE != ""}) then {
            private _picture = [_display, "side", "LODESTAR_PictureKeep", [_left + _w - 10.5, _top + 1, 9, 7]] call LODESTAR_fnc_create;
            _picture ctrlSetText format ["\x\lodestar\addons\main\ui\veh_%1_ca.paa", LODESTAR_tracks select _index select TRK_SHAPE];
            _picture ctrlSetTextColor [HOLO,1];
        };
        [_display, "side", [_left + 2, _bottom, _half, 5], "Give order", {[_this select 1, "ORDER"] call LODESTAR_fnc_holocomTool}, [], ["OFF", "GOLD"] select (_index >= 0), "", [2.7, 2.3] select (_half < 12)] call LODESTAR_fnc_button;
        [_display, "side", [_left + 3 + _half, _bottom, _half, 5], "Message", {
            params ["_channel", "_display"];
            [_display, "COMMS", createHashMapFromArray [["channel", _channel]]] call LODESTAR_fnc_showPage;
        }, _title, ["OFF", "NORMAL"] select (_index >= 0)] call LODESTAR_fnc_button;
    };
};
