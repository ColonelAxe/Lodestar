#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// A small map in the corner that takes the mouse for a moment: draw, place, change and remove. See fn_mapEdit.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
_data set ["tool", "SELECT"];
[_display, "page", [0, 0, _w, _h], [SCREEN,0.94], [OUTLINE,1], [0,0,0,0]] call LODESTAR_fnc_panel;
private _rect = [1, 9.8, _w - 2, _h - 14];
private _map = [_display, "page", _rect, true] call LODESTAR_fnc_newMap;
_data set ["map", _map];
_map setVariable ["LODESTAR_showMe", true];
_map setVariable ["LODESTAR_symbolSize", 24];
_map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
[_map] call LODESTAR_fnc_mapEdit;
[_map, getPosVisual vehicle player, ["cockpitMetres"] call LODESTAR_fnc_pref, true] call LODESTAR_fnc_setMapView;
_data set ["hint", [_display, "page", [1.5, _h - 3.8, _w - 3, 3.2], "", 2.3, [ICE,1]] call LODESTAR_fnc_text];

_data set ["buttons", {
    params ["_display"];
    [_display, "buttons"] call LODESTAR_fnc_clear;
    private _data = _display getVariable "LODESTAR_data";
    private _tool = _data get "tool";
    (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w"];
    private _bw = (_w - 2 - 6 * 0.6) / 7;
    {
        _x params ["_label", "_code"];
        [_display, "buttons", [1 + _forEachIndex * (_bw + 0.6), 1, _bw, 4.6], _label, {
            params ["_code", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            if (_code == "DONE") exitWith {_display closeDisplay 2};
            if ("form" in _data) then {[_display] call (_data get "closeForm")};
            private _map = _data get "map";
            if (_code == "CENTER") exitWith {[_map, getPosVisual vehicle player, ([_map] call LODESTAR_fnc_getMapView) select 1] call LODESTAR_fnc_setMapView};
            _map setVariable ["LODESTAR_sketch", []];
            _map setVariable ["LODESTAR_clicked", []];
            _data set ["tool", _code];
            [_display] call (_data get "buttons");
        }, _code, switch (true) do {case (_code == _tool): {"ACTIVE"}; case (_code == "DONE"): {"GOLD"}; default {"NORMAL"}}, "", 2.2] call LODESTAR_fnc_button;
    } forEach [["Select", "SELECT"], ["Draw", "DRAW"], ["Path", "PATH"], ["Marker", "MARKER"], ["Erase", "ERASE"], ["Center", "CENTER"], ["Done", "DONE"]];
    [_display, "buttons", [1, 6.4, _w - 2], ["ink"] call LODESTAR_fnc_pref, {
        params ["_control"];
        [{
            params ["_choice", "_display"];
            if (isNull _display) exitWith {};
            ["ink", _choice select 1] call LODESTAR_fnc_setPref;
            [_display] call ((_display getVariable "LODESTAR_data") get "buttons");
        }, [_control getVariable "LODESTAR_pick", ctrlParent _control]] call CBA_fnc_execNextFrame;
    }, count (call LODESTAR_fnc_colours)] call LODESTAR_fnc_inks;
    (_data get "hint") ctrlSetText (switch (_tool) do {
        case "DRAW": {"Hold the left button and draw."};
        case "PATH": {"Click the points, double click the last one. Or draw it."};
        case "MARKER": {"Click where the marker goes."};
        case "ERASE": {"Click a marker or line to remove it."};
        default {"Double click: marker. Ctrl and drag: draw. Delete: remove."};
    });
}];
[_display] call (_data get "buttons");
