#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// The motion sensors of your side, and a button to put one down. Data: chosen (name).
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
private _left = _w * 0.5;
_data set ["list", [_display, "page", [2, 8, _left, _h - 10], {
    params ["_name", "_display"];
    (_display getVariable "LODESTAR_data") set ["chosen", _name];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];
_data set ["rect", [_left + 4, 8, _w - _left - 6, _h - 10]];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _sensors = call LODESTAR_fnc_sensors;
    private _chosen = _data getOrDefault ["chosen", ""];
    if (_sensors findIf {_x select 1 == _chosen} < 0) then {
        _chosen = (_sensors param [0, [objNull, ""]]) select 1;
        _data set ["chosen", _chosen];
    };
    [_data get "list", _sensors apply {
        _x params ["", "_name", "_metres", "_alert", "_what"];
        [_name, if (_alert) then {_what} else {format ["Quiet, %1 m away", _metres]}, _name, [[ICE,1], [HOSTILE,1]] select _alert]
    }, _chosen] call LODESTAR_fnc_fillList;
    private _carried = {_x == "LODESTAR_Sensor"} count items player;
    private _sensor = _sensors param [_sensors findIf {_x select 1 == _chosen}, []];
    private _shown = [_carried, _chosen, _sensor param [4, ""]];
    if (_shown isEqualTo (_data getOrDefault ["shown", 0])) exitWith {};
    _data set ["shown", _shown];
    [_display, "side"] call LODESTAR_fnc_clear;
    (_data get "rect") params ["_left", "_top", "_width", "_height"];
    [_display, "side", _data get "rect", [RAISED,1]] call LODESTAR_fnc_panel;
    [_display, "side", [_left + 1.5, _top + 1, _width - 3, 5], [_chosen, "Motion sensors"] select (_chosen == ""), 3.4, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
    private _words = if (_sensor isEqualTo []) then {[]} else {
        [format ["Grid %1", mapGridPosition (_sensor select 0)], if (_sensor select 3) then {format ["Movement: %1", _sensor select 4]} else {"Nothing moves"}, ""]
    };
    _words append [
        format ["A sensor feels enemies that walk or drive within %1 metres and warns the command post. Whoever crawls gets past it.", round (missionNamespace getVariable ["LODESTAR_sensorRange", 50])], "",
        format ["You carry %1.", ["none", str _carried] select (_carried > 0)]
    ];
    [_display, "side", [_left + 1.5, _top + 7, _width - 3, _height - 21], _words joinString endl, 2.7, [ICE,1], "MULTI"] call LODESTAR_fnc_text;
    [_display, "side", [_left + 2, _top + _height - 13, _width - 4, 5], "Show on map", {
        params ["_sensor", "_display"];
        private _position = (getPosVisual (_sensor select 0)) select [0, 2];
        [_display, "HOLOCOM", createHashMapFromArray [["view", [_position, 500]], ["spot", _position]]] call LODESTAR_fnc_showPage;
    }, _sensor, ["NORMAL", "OFF"] select (_sensor isEqualTo [])] call LODESTAR_fnc_button;
    [_display, "side", [_left + 2, _top + _height - 7, _width - 4, 5], "Place one where I look", {
        (_this select 1) closeDisplay 2;
        ["LODESTAR_Sensor"] call LODESTAR_fnc_putDown;
    }, [], ["OFF", "GOLD"] select (_carried > 0 && {isNull objectParent player})] call LODESTAR_fnc_button;
}];
