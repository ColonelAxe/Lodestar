#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Command post controls. Data: post (id), selected (screen number), field (part of that screen).
params ["_display", "_data"];
if !("selected" in _data) then {_data set ["selected", 0]};
if !("field" in _data) then {_data set ["field", 0]};
_data set ["shown", 0];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
_data set ["title", [_display, "page", [40, 2, _w - 60, 4], "", 2.6, [ICE_DIM,1], "RIGHT"] call LODESTAR_fnc_text];
[_display, "head", [_w - 18.6, 1.6, 10.2, 4.6], "Restart", {[_this select 1, "RESTART"] call (((_this select 1) getVariable "LODESTAR_data") get "ask")}] call LODESTAR_fnc_button;
private _side = _w * 0.3;
_data set ["sideRect", [_w - _side - 1, 8, _side - 1, _h - 10]];

_data set ["ask", {
    // [action, value] to the server, for the chosen screen.
    params ["_display", "_action", ["_value", []]];
    private _data = _display getVariable "LODESTAR_data";
    [player, _data get "post", _action, _data get "selected", _value, _data get "field"] remoteExecCall ["LODESTAR_fnc_request", 2];
}];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _post = LODESTAR_posts param [_data get "post", []];
    private _reason = if (_post isEqualTo []) then {"This command post is gone."} else {[player, _post] call LODESTAR_fnc_canUse};
    if (_reason != "") exitWith {
        _display closeDisplay 2;
        hint _reason;
    };
    private _screens = _post select POST_SCREENS;
    private _total = count _screens;
    private _selected = _data get "selected";
    if (_selected >= _total) then {_selected = 0; _data set ["selected", 0]};
    // 3D tables come first, so they are never hidden behind "More screens".
    private _order = [];
    {if (_x select SCR_SURFACE == TABLE_SURFACE) then {_order pushBack _forEachIndex}} forEach _screens;
    {if (_x select SCR_SURFACE != TABLE_SURFACE) then {_order pushBack _forEachIndex}} forEach _screens;
    _data set ["order", _order];
    private _first = floor ((_order find _selected) / 4) * 4;
    private _screen = _screens select _selected;
    private _field = _data get "field";
    private _slot = [_screen, _field] call LODESTAR_fnc_field;
    if (_slot isEqualTo []) then {_field = 0; _slot = _screen; _data set ["field", 0]};
    (_data get "title") ctrlSetText format ["%1, %2 %3", _post select POST_NAME, _total, ["screens", "screen"] select (_total == 1)];

    // The choices for this screen, kept up to date while drones and cameras come and go.
    private _isTable = _screen select SCR_SURFACE == TABLE_SURFACE;
    private _sources = if (_isTable) then {[]} else {
        // Shared photos after the cameras. The server looks up the view by number.
        (call LODESTAR_fnc_sources) + (((call LODESTAR_fnc_photos) select {_x select 4 isNotEqualTo []}) select [0, 12] apply {
            _x params ["", "_title", "_who", "_photo", "_record"];
            ["PHOTO", objNull, format ["%1, %2 (%3)", _title, _who, _record select REC_ID], _photo select 4, [_record select REC_ID]]
        })
    };
    _data set ["sources", _sources];

    // Rebuild the page only when the shared state changed, so nothing flickers.
    private _threat = [] call LODESTAR_fnc_threat;
    private _state = [_threat, _selected, _field, _screens apply {[(_x select SCR_FIELDS) apply {[_x select SCR_CONTENT, _x select SCR_SOURCE]}, _x select SCR_CONTENT, _x select SCR_SOURCE, _x select SCR_SURFACE, _x select SCR_NAME, alive (_x select SCR_OBJECT)]}];
    if (_state isNotEqualTo (_data get "shown")) then {
        _data set ["shown", _state];
        [_display, "tiles"] call LODESTAR_fnc_clear;
        [_display, "side"] call LODESTAR_fnc_clear;
        (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
        (_data get "sideRect") params ["_sx", "_sy", "_sw", "_sh"];
        private _tw = (_sx - 7) / 2;
        private _th = (_h - 24) / 2;
        private _tiles = [];
        // The threat level of your whole side. Every screen, tablet and visor takes its colour.
        [_display, "tiles", [2, 7, 14, 4.2], "Threat level", 2.6, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        private _step = (_sx - 31) / 4;
        for "_level" from 0 to 3 do {
            ([_level] call LODESTAR_fnc_threatLook) params ["_label", "_colour"];
            private _spot = [16 + _level * _step, 7, _step - 0.8, 4.2];
            [_display, "tiles", _spot, _label, {
                params ["_level", "_display"];
                [_display, "THREAT", [_level]] call ((_display getVariable "LODESTAR_data") get "ask");
            }, _level, ["NORMAL", "ACTIVE"] select (_level == _threat), "", 2.4] call LODESTAR_fnc_button;
            private _mark = [_display, "tiles", "LODESTAR_Fill", [(_spot select 0) + 1.2, 10.5, (_spot select 2) - 2.4, 0.4]] call LODESTAR_fnc_create;
            _mark ctrlSetBackgroundColor _colour;
        };
        [_display, "tiles", [_sx - 14, 7, 12, 4.2], "Timers", {[_this select 1, "TIMERS"] call LODESTAR_fnc_showPage}, [], "NORMAL", "", 2.4] call LODESTAR_fnc_button;

        for "_tile" from 0 to 3 do {
            if (_first + _tile >= _total) then {break};
            private _index = _order select (_first + _tile);
            (_screens select _index) params ["_object", "_surface", "_name", "_content", "", "", "_source"];
            private _tx = 2 + (_tile % 2) * (_tw + 2);
            private _ty = 12 + floor (_tile / 2) * (_th + 1.6);
            private _chosen = _index == _selected;
            private _working = !isNull _object && {alive _object || {_surface == TABLE_SURFACE}};
            [_display, "tiles", [_tx, _ty, _tw, _th], [[RAISED,1], [ROW,1]] select _chosen] call LODESTAR_fnc_panel;
            // The tile is split like the real screen. Every field can be pressed.
            private _fields = [_screens select _index] + (_screens select _index select SCR_FIELDS);
            private _rects = [count _fields, _tx + 1, _ty + 1, _tw - 2, _th - 5.4, 0.8, 0.8] call LODESTAR_fnc_fieldRects;
            {
                private _part = _x select SCR_CONTENT;
                private _rect = _rects select _forEachIndex;
                _rect params ["_fx", "_fy", "_fw", "_fh"];
                private _back = [_display, "tiles", "LODESTAR_Fill", _rect] call LODESTAR_fnc_create;
                private _view = controlNull;
                private _press = {
                    params ["_control"];
                    [{
                        params ["_display", "_index", "_field"];
                        if (isNull _display) exitWith {};
                        private _data = _display getVariable "LODESTAR_data";
                        _data set ["selected", _index];
                        _data set ["field", _field];
                        call LODESTAR_fnc_refreshDevice;
                    }, [ctrlParent _control] + (_control getVariable "LODESTAR_field")] call CBA_fnc_execNextFrame;
                };
                if (_working && {_part == "MAP"}) then {
                    _view = [_display, "tiles", _rect] call LODESTAR_fnc_newMap;
                    _view setVariable ["LODESTAR_symbolSize", [18, 13] select (count _fields > 1)];
                    _view setVariable ["LODESTAR_field", [_index, _forEachIndex]];
                    _view ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
                    // A map takes the click before a button under it.
                    _view ctrlAddEventHandler ["MouseButtonDown", _press];
                } else {
                    if (_working && {_part == "CAMERA"}) then {
                        _view = [_display, "tiles", "LODESTAR_Picture", _rect] call LODESTAR_fnc_create;
                    } else {
                        private _side = 12 min (_fh * 0.7);
                        private _emblem = [_display, "tiles", "LODESTAR_PictureKeep", [_fx + _fw / 2 - _side / 2, _fy + _fh / 2 - _side / 2, _side, _side]] call LODESTAR_fnc_create;
                        _emblem ctrlSetText (switch (_part) do {case "RADIO": {UI(icon_radio)}; case "VEHICLES": {UI(icon_vehicles)}; default {UI(start_logo)}});
                    };
                    private _button = [_display, "tiles", "LODESTAR_Button", _rect] call LODESTAR_fnc_create;
                    _button setVariable ["LODESTAR_field", [_index, _forEachIndex]];
                    _button ctrlAddEventHandler ["ButtonClick", _press];
                };
                private _picked = _chosen && {_forEachIndex == _field};
                if (count _fields > 1) then {
                    private _tag = [_display, "tiles", [_fx, _fy, 3, 3], "ABCD" select [_forEachIndex, 1], 2.3, [[ICE,1], [ROW_TEXT,1]] select _picked, "CENTER", true] call LODESTAR_fnc_text;
                    _tag ctrlSetBackgroundColor ([[SCREEN,0.9], [ROW,1]] select _picked);
                    if (_picked) then {
                        {
                            private _edge = [_display, "tiles", "LODESTAR_Fill", _x] call LODESTAR_fnc_create;
                            _edge ctrlSetBackgroundColor [ROW,1];
                        } forEach [[_fx, _fy, _fw, 0.4], [_fx, _fy + _fh - 0.4, _fw, 0.4], [_fx, _fy, 0.5, _fh], [_fx + _fw - 0.5, _fy, 0.5, _fh]];
                    };
                } else {
                    if (!isNull _view) then {
                        [_display, "tiles", _rect, 1.2, [[RAISED,1], [ROW,1]] select _chosen] call LODESTAR_fnc_corners;
                    };
                };
                _tiles pushBack [_index, _forEachIndex, _part, _view];
            } forEach _fields;
            private _ink = [[ICE,1], [ROW_TEXT,1]] select _chosen;
            private _what = switch (true) do {
                case (!_working): {"Not working"};
                case (count _fields > 1): {format ["%1 fields", count _fields]};
                case (_surface == TABLE_SURFACE): {["Off", "On"] select (_content == "MAP")};
                case (_content == "MAP"): {"Shared map"};
                case (_content == "CAMERA"): {_source select SRC_LABEL};
                case (_content == "RADIO"): {"Radio nets"};
                case (_content == "VEHICLES"): {"Vehicle status"};
                default {"Standby"};
            };
            [_display, "tiles", [_tx + 1.4, _ty + _th - 4.3, _tw * 0.45, 4], [_name, format ["%1. %2", (_name splitString " ") select -1, getText (configOf _object >> "displayName")]] select (_surface != TABLE_SURFACE), 2.4, _ink, "LEFT", true] call LODESTAR_fnc_text;
            [_display, "tiles", [_tx + _tw * 0.45, _ty + _th - 4.3, _tw * 0.55 - 1.4, 4], _what, 2.4, _ink, "RIGHT"] call LODESTAR_fnc_text;
            private _button = [_display, "tiles", "LODESTAR_Button", [_tx, _ty + _th - 4.4, _tw, 4.4]] call LODESTAR_fnc_create;
            _button setVariable ["LODESTAR_index", _index];
            _button ctrlAddEventHandler ["ButtonClick", {
                params ["_button"];
                [{
                    params ["_display", "_index"];
                    if (isNull _display) exitWith {};
                    private _data = _display getVariable "LODESTAR_data";
                    _data set ["selected", _index];
                    _data set ["field", 0];
                    call LODESTAR_fnc_refreshDevice;
                }, [ctrlParent _button, _button getVariable "LODESTAR_index"]] call CBA_fnc_execNextFrame;
            }];
        };
        _data set ["tiles", _tiles];

        // Buttons for all screens at once.
        private _bw = (_sx - 5) / 4 - 1;
        {
            _x params ["_label", "_code", "_style"];
            [_display, "tiles", [2 + _forEachIndex * (_bw + 1), _h - 7, _bw, 5], _label, _code, [], _style, "", 2.4] call LODESTAR_fnc_button;
        } forEach [
            ["Same map on all", {[_this select 1, "ALL_MAP"] call (((_this select 1) getVariable "LODESTAR_data") get "ask")}, "NORMAL"],
            ["All to standby", {[_this select 1, "ALL_STANDBY"] call (((_this select 1) getVariable "LODESTAR_data") get "ask")}, "NORMAL"],
            ["Show numbers", {
                params ["", "_display"];
                // Step out for a moment: the numbers float over the real screens, then the panel comes back.
                private _data = _display getVariable "LODESTAR_data";
                private _again = createHashMapFromArray [["post", _data get "post"], ["selected", _data get "selected"], ["field", _data get "field"]];
                LODESTAR_identify = [_data get "post", diag_tickTime + 6];
                _display closeDisplay 2;
                [{
                    params ["_again"];
                    if (isNull (uiNamespace getVariable ["LODESTAR_device", displayNull]) && {([player, LODESTAR_posts select (_again get "post")] call LODESTAR_fnc_canUse) == ""}) then {
                        ["CONSOLE", _again] call LODESTAR_fnc_openDevice;
                    };
                }, [_again], 5] call CBA_fnc_waitAndExecute;
            }, "NORMAL"],
            [["More screens", format ["%1 more", _total - 4]] select (_total > 4), {
                params ["", "_display"];
                private _data = _display getVariable "LODESTAR_data";
                private _order = _data get "order";
                private _next = (floor ((_order find (_data get "selected")) / 4) + 1) * 4;
                _data set ["selected", _order select ([0, _next] select (_next < count _order))];
                _data set ["field", 0];
                call LODESTAR_fnc_refreshDevice;
            }, ["OFF", "NORMAL"] select (_total > 4)]
        ];

        // What the chosen screen shows.
        _screen params ["_object", "", "_name"];
        private _content = _slot select SCR_CONTENT;
        private _split = count (_screen select SCR_FIELDS) + 1;
        [_display, "side", [_sx, _sy, _sw, _sh], [RAISED,1]] call LODESTAR_fnc_panel;
        [_display, "side", [_sx + 1.5, _sy + 1, _sw - 3, 4], (if (_split > 1) then {format ["%1, field %2", _name, "ABCD" select [_field, 1]]} else {[format ["%1 shows", _name], _name] select _isTable}), 3.2, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        _data set ["list", [_display, "side", [_sx + 2, _sy + 6, _sw - 4, _sh - ([40.5, 32] select _isTable)], {
            params ["_choice", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            private _ask = _data get "ask";
            if (_choice in ["MAP", "STANDBY", "RADIO", "VEHICLES"]) exitWith {[_display, _choice] call _ask};
            private _index = (_data get "sources") findIf {_x select SRC_LABEL == _choice};
            if (_index >= 0) then {[_display, "CAMERA", _data get "sources" select _index] call _ask};
        }, 2.6, [RAISED,1]] call LODESTAR_fnc_list];

        private _row = _sy + _sh - 24.5;
        if (!_isTable) then {
            [_display, "side", [_sx + 1.5, _row - 8.8, _sw - 3, 3], "Fields on this screen", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
            {
                [_display, "side", [_sx + 2 + _forEachIndex * ((_sw - 4) / 3), _row - 5.6, (_sw - 4) / 3 - 0.6, 4.4], str _x, {
                    params ["_count", "_display"];
                    [_display, "FIELDS", [_count]] call ((_display getVariable "LODESTAR_data") get "ask");
                }, _x, ["NORMAL", "ACTIVE"] select (_split == _x), "", 2.4] call LODESTAR_fnc_button;
            } forEach [1, 2, 4];
        };
        if (_content == "CAMERA") then {
            private _vision = _slot select SCR_SOURCE select SRC_VISION;
            {
                [_display, "side", [_sx + 2 + _forEachIndex * ((_sw - 4) / 3), _row, (_sw - 4) / 3 - 0.6, 4.4], _x, {
                    params ["_vision", "_display"];
                    [_display, "VISION", [_vision]] call ((_display getVariable "LODESTAR_data") get "ask");
                }, _forEachIndex, ["NORMAL", "ACTIVE"] select (_vision == _forEachIndex), "", 2.3] call LODESTAR_fnc_button;
            } forEach ["Normal", "Night", "Thermal"];
        };
        if (_isTable) then {
            [_display, "side", [_sx + 1.5, _row - 1, _sw - 3, 3], "Fit the picture to the table", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
            {
                _x params ["_label", "_change"];
                [_display, "side", [_sx + 2 + (_forEachIndex % 2) * ((_sw - 4) / 2), _row + 2.4 + floor (_forEachIndex / 2) * 5, (_sw - 4) / 2 - 0.6, 4.4], _label, {
                    params ["_change", "_display"];
                    [_display, "TABLE", _change] call ((_display getVariable "LODESTAR_data") get "ask");
                }, _change, "NORMAL", "", 2.4] call LODESTAR_fnc_button;
            } forEach [["Bigger", [0.1, 0]], ["Smaller", [-0.1, 0]], ["Higher", [0, 0.05]], ["Lower", [0, -0.05]]];
        };
        if (!_isTable && {count getObjectTextures _object > 1}) then {
            [_display, "side", [_sx + 1.5, _row + 5.6, _sw - 3, 3], "Picture on the wrong part?", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
            [_display, "side", [_sx + 2, _row + 9, _sw - 4, 4.6], "Try another part", {
                [_this select 1, "SURFACE"] call (((_this select 1) getVariable "LODESTAR_data") get "ask");
            }] call LODESTAR_fnc_button;
        };
        [_display, "side", [_sx + 2, _sy + _sh - 7.5, _sw - 4, 5.5], "Move and zoom this map", {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            [_display, "VIEW", createHashMapFromArray [["post", _data get "post"], ["selected", _data get "selected"], ["field", _data get "field"]]] call LODESTAR_fnc_showPage;
        }, [], "GOLD"] call LODESTAR_fnc_button;
    };

    // Live parts, every time.
    private _content = _slot select SCR_CONTENT;
    private _rows = [[["Shared map", "", "MAP"], ["Standby", "", "STANDBY"]], [["3D map on", "", "MAP"], ["Off", "", "STANDBY"]]] select _isTable;
    if (!_isTable) then {_rows insert [1, [["Radio nets", "", "RADIO"], ["Vehicle status", "", "VEHICLES"]]]};
    {_rows pushBack [_x select SRC_LABEL, ["Live", "Photo"] select (_x select SRC_KIND == "PHOTO"), _x select SRC_LABEL]} forEach _sources;
    [_data get "list", _rows, if (_content == "CAMERA") then {_slot select SCR_SOURCE select SRC_LABEL} else {_content}] call LODESTAR_fnc_fillList;
    {
        _x params ["_index", "_number", "_content", "_view"];
        private _screen = [_screens select _index, _number] call LODESTAR_fnc_field;
        if (!isNull _view) then {
            if (_content == "MAP") then {
                [_view, _screen select SCR_CENTRE, _screen select SCR_METRES] call LODESTAR_fnc_setMapView;
            } else {
                private _texture = ((_screen select SCR_SOURCE) call LODESTAR_fnc_feed) select 0;
                _view ctrlShow (_texture != "");
                if (_texture != "" && {ctrlText _view != _texture}) then {_view ctrlSetText _texture};
            };
        };
    } forEach (_data get "tiles");
}];
