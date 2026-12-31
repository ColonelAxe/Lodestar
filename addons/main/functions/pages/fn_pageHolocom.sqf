#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Data: selected (group), record (number, or -1), mode (UNIT, ORDER, CONTACT, MARKER, DRAW, PING), and what the open form holds.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
private _side = _w * 0.3;
private _mapWidth = _w - _side - 5;
_data merge [createHashMapFromArray [["record", -1], ["peek", false], ["markerType", "point"], ["colour", "gold"], ["shape", "line"], ["category", 0], ["direction", 0], ["editing", -1]], false];

_data set ["info", [_display, "page", [34, 2, 0 max (_w - 72), 4], "", 2.4, [ICE_DIM,1], "RIGHT"] call LODESTAR_fnc_text];
(_data get "info") ctrlShow (_w > 100); // no room on the handheld
if !("mode" in _data) then {_data set ["mode", "UNIT"]};
if !("selected" in _data) then {_data set ["selected", group player]};

[_display, "page", [_w - 24.6, 1.6, 11, 4.6], "Full map", {
    params ["", "_display"];
    ["wideMap", !(["wideMap"] call LODESTAR_fnc_pref)] call LODESTAR_fnc_setPref;
    (_display getVariable "LODESTAR_data") set ["peek", false];
    [_display] call LODESTAR_fnc_holocomSide;
}, [], "NORMAL", "", 2.4] call LODESTAR_fnc_button;

[_display, "page", [_w - 36.4, 1.6, 11, 4.6], ["Arma map", "Holo map"] select (["armaMap"] call LODESTAR_fnc_pref), {
    params ["", "_display"];
    ["armaMap", !(["armaMap"] call LODESTAR_fnc_pref)] call LODESTAR_fnc_setPref;
    private _data = _display getVariable "LODESTAR_data";
    private _again = createHashMapFromArray [["selected", _data get "selected"], ["view", [_data get "map"] call LODESTAR_fnc_getMapView], ["spot", _data getOrDefault ["spot", []]]];
    [_display, "HOLOCOM", _again] call LODESTAR_fnc_showPage;
}, [], "NORMAL", "", 2.4] call LODESTAR_fnc_button;

private _border = [_display, "page", "LODESTAR_Fill", [1.8, 7.8, _mapWidth + 0.4, _h - 16.6]] call LODESTAR_fnc_create;
_border ctrlSetBackgroundColor [SCREEN,1];
_data set ["border", _border];
private _map = [_display, "page", [2, 8, _mapWidth, _h - 17]] call LODESTAR_fnc_newMap;
_data set ["map", _map];
_map setVariable ["LODESTAR_showMe", true];
// A place someone sent: a ring marks it, with its grid.
_map setVariable ["LODESTAR_spot", _data getOrDefault ["spot", []]];
_map setVariable ["LODESTAR_selected", _data get "selected"];
_map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
_map ctrlAddEventHandler ["MouseButtonClick", {_this call LODESTAR_fnc_holocomClick}];
_map ctrlAddEventHandler ["MouseButtonDown", {["MouseButtonDown", _this] call LODESTAR_fnc_holocomDraw}];
_map ctrlAddEventHandler ["MouseMoving", {["MouseMoving", _this] call LODESTAR_fnc_holocomDraw}];
_map ctrlAddEventHandler ["MouseButtonUp", {["MouseButtonUp", _this] call LODESTAR_fnc_holocomDraw}];
[_map] call LODESTAR_fnc_mapEdit;
private _view = _data getOrDefault ["view", missionNamespace getVariable ["LODESTAR_lastView", [getPosWorld player select [0, 2], 1500]]];
[_map, _view select 0, _view select 1, true] call LODESTAR_fnc_setMapView;

[_display, "corners", [2, 8, _mapWidth, _h - 17]] call LODESTAR_fnc_corners;
_data set ["widths", [_mapWidth, _w - 4]];
// Gives the map the whole screen, or makes room for the column beside it.
_data set ["layout", {
    params ["_display", "_data", "_full"];
    private _width = _data get "widths" select _full;
    if ((_data get "toolArgs" select 1) == _width) exitWith {};
    (_display getVariable "LODESTAR_grid") params ["", "", "_uw", "", "", "_h"];
    private _map = _data get "map";
    private _view = [_map] call LODESTAR_fnc_getMapView;
    {
        _x params ["_control", "_newWidth"];
        private _rect = ctrlPosition _control;
        _rect set [2, _newWidth * _uw];
        _control ctrlSetPosition _rect;
        _control ctrlCommit 0;
    } forEach [[_data get "border", _width + 0.4], [_map, _width]];
    [_map, _view select 0, _view select 1, true] call LODESTAR_fnc_setMapView;
    [_display, "corners"] call LODESTAR_fnc_clear;
    [_display, "corners", [2, 8, _width, _h - 17]] call LODESTAR_fnc_corners;
    _data get "toolArgs" set [1, _width];
    ([_display, _data] + (_data get "toolArgs")) call (_data get "showTools");
}];

// Tools under the map.
private _tools = [
    ["CENTER", "Center", UI(icon_center)],
    ["ORDER", "Order", UI(icon_order)],
    ["CONTACT", "Contact", UI(icon_contact)],
    ["MARKER", "Marker", UI(icon_marker)],
    ["DRAW", "Draw", UI(icon_draw)],
    ["PING", "Ping", UI(icon_ping)]
];
_data set ["showTools", {
    params ["_display", "_data", "_tools", "_mapWidth", "_y"];
    [_display, "tools"] call LODESTAR_fnc_clear;
    private _bw = (_mapWidth - 5) / 6;
    {
        _x params ["_tool", "_label", "_icon"];
        [_display, "tools", [2 + _forEachIndex * (_bw + 1), _y, _bw, 6], _label, {
            params ["_tool", "_display"];
            [_display, _tool] call LODESTAR_fnc_holocomTool;
        }, _tool, ["NORMAL", "ACTIVE"] select (_data get "mode" == _tool), ["", _icon] select (_bw > 10), [2.5, 2.2] select (_bw < 13)] call LODESTAR_fnc_button;
    } forEach _tools;
}];
_data set ["toolArgs", [_tools, _mapWidth, _h - 8]];
([_display, _data] + (_data get "toolArgs")) call (_data get "showTools");

_data set ["listTitle", [_display, "page", [_w - _side - 1, 7.5, _side - 1, 4], "Your units", 2.9, [ICE,1], "LEFT", true] call LODESTAR_fnc_text];
private _listHeight = _h * ([0.32, 0.22] select (_display getVariable "LODESTAR_kind" == "HANDHELD"));
private _list = [_display, "page", [_w - _side - 1, 11.5, _side - 1, _listHeight], {
    params ["_name", "_display"];
    private _data = _display getVariable "LODESTAR_data";
    private _index = LODESTAR_tracks findIf {_x select TRK_NAME == _name};
    if (_index < 0) exitWith {};
    private _track = LODESTAR_tracks select _index;
    _data set ["selected", _track select TRK_GROUP];
    _data set ["record", -1];
    (_data get "map") setVariable ["LODESTAR_selected", _track select TRK_GROUP];
    [_data get "map", getPosVisual (_track select TRK_VEHICLE), ([_data get "map"] call LODESTAR_fnc_getMapView) select 1] call LODESTAR_fnc_setMapView;
    [_display] call LODESTAR_fnc_holocomSide;
}] call LODESTAR_fnc_list;
_data set ["list", _list];
_data set ["sideRect", [_w - _side - 1, 13 + _listHeight, _side - 1, _h - 15 - _listHeight]];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _ready = 0;
    private _total = 0;
    {
        _ready = _ready + (_x select TRK_READY);
        _total = _total + (_x select TRK_TOTAL);
    } forEach LODESTAR_tracks;
    (_data get "info") ctrlSetText format ["%1 groups, %2 of %3 ready", count LODESTAR_tracks, _ready, _total];

    private _selected = _data get "selected";
    if (isNull _selected) then {_selected = group player; _data set ["selected", _selected]};
    [_data get "list", LODESTAR_tracks apply {
        [_x select TRK_NAME, _x select TRK_STATUS, _x select TRK_NAME, [[ICE,1], [HOSTILE,1]] select (_x select TRK_STATUS in ["In contact", "Down"])]
    }, groupId _selected] call LODESTAR_fnc_fillList;

    private _view = [_data get "map"] call LODESTAR_fnc_getMapView;
    if (_view select 1 > 1) then {LODESTAR_lastView = _view};
    if (_data get "mode" == "DRAW") then {
        private _lines = count (["LINE"] call LODESTAR_fnc_records);
        if (_lines != _data getOrDefault ["lines", -1]) then {_data set ["lines", _lines]; [_display] call LODESTAR_fnc_holocomSide};
    };
    if (_data get "mode" == "UNIT") then {[_display, true] call LODESTAR_fnc_holocomSide};
}];
[_display] call LODESTAR_fnc_holocomSide;
