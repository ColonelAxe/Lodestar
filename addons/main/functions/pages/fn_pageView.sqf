#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Move and zoom the map of one command post screen. Data: post, selected.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
private _number = _data getOrDefault ["field", 0];
private _screen = LODESTAR_posts select (_data get "post") select POST_SCREENS select (_data get "selected");
private _name = _screen select SCR_NAME;
_screen = [_screen, _number] call LODESTAR_fnc_field;
if (_screen isEqualTo []) exitWith {[_display] call LODESTAR_fnc_goBack};

[_display, "page", [42, 2, _w - 52, 4], format ["%1. Drag to move, scroll to zoom.", _name], 2.7, [ICE_DIM,1], "RIGHT"] call LODESTAR_fnc_text;
private _border = [_display, "page", "LODESTAR_Fill", [1.8, 7.8, _w - 3.6, _h - 16.6]] call LODESTAR_fnc_create;
_border ctrlSetBackgroundColor [SCREEN,1];
private _map = [_display, "page", [2, 8, _w - 4, _h - 17]] call LODESTAR_fnc_newMap;
_data set ["map", _map];
_map setVariable ["LODESTAR_showMe", true];
_map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
[_map, _screen select SCR_CENTRE, _screen select SCR_METRES, true] call LODESTAR_fnc_setMapView;

[_display, "page", [2, 8, _w - 4, _h - 17]] call LODESTAR_fnc_corners;

private _back = {[_this select 1] call LODESTAR_fnc_goBack};
_data set ["back", _back];
[_display, "page", [2, _h - 8, 26, 5.6], "Show this view", {
    params ["", "_display"];
    private _data = _display getVariable "LODESTAR_data";
    ([_data get "map"] call LODESTAR_fnc_getMapView) params ["_centre", "_metres"];
    [player, _data get "post", "VIEW", _data get "selected", [_centre select 0, _centre select 1, _metres], _data getOrDefault ["field", 0]] remoteExecCall ["LODESTAR_fnc_request", 2];
    _this call (_data get "back");
}, [], "GOLD"] call LODESTAR_fnc_button;
[_display, "page", [30, _h - 8, 22, 5.6], "Center on me", {
    private _map = ((_this select 1) getVariable "LODESTAR_data") get "map";
    [_map, getPosVisual player, ([_map] call LODESTAR_fnc_getMapView) select 1] call LODESTAR_fnc_setMapView;
}] call LODESTAR_fnc_button;
[_display, "page", [54, _h - 8, 18, 5.6], "Cancel", _back] call LODESTAR_fnc_button;

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _reason = [player, LODESTAR_posts select (_data get "post")] call LODESTAR_fnc_canUse;
    if (_reason != "") then {
        _display closeDisplay 2;
        hint _reason;
    };
}];
