// A tool button on the map page, or a form that closes itself: [display, tool].
params ["_display", "_tool"];
private _data = _display getVariable "LODESTAR_data";
private _map = _data get "map";

if (_tool == "CENTER") exitWith {
    [_map, getPosVisual vehicle player, ([_map] call LODESTAR_fnc_getMapView) select 1] call LODESTAR_fnc_setMapView;
};
// Pressing the same tool again puts it away.
if (_data get "mode" == _tool) then {_tool = "UNIT"};
_data set ["mode", _tool];
_data set ["record", -1];
_data set ["peek", false];
_data set ["editing", -1];
_data set ["direction", 0];
_data set ["position", []];
_data set ["note", ""];
_data set ["task", "Move"];
_data set ["type", "infantry"];
_data set ["strength", "1 to 4"];
_map setVariable ["LODESTAR_mark", []];
_map setVariable ["LODESTAR_markFrom", grpNull];
_map setVariable ["LODESTAR_sketch", []];
_map setVariable ["LODESTAR_style", ["gold", "line", "", 0]];
([_display, _data] + (_data get "toolArgs")) call (_data get "showTools");
[_display] call LODESTAR_fnc_holocomSide;
