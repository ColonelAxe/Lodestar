#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// A small window over the map to make or change a marker: [map, position, its record or []]
params ["_map", "_position", ["_record", []]];
private _display = ctrlParent _map;
private _data = _display getVariable "LODESTAR_data";
private _form = createHashMapFromArray [["id", -1], ["position", _position], ["type", ["markerType"] call LODESTAR_fnc_pref], ["colour", ["ink"] call LODESTAR_fnc_pref], ["text", ""], ["direction", 0], ["category", 0], ["scroll", 0]];
if (_record isNotEqualTo []) then {
    (_record select REC_DATA) params ["_type", "_place", "_colour", "_text", ["_direction", 0]];
    _form merge [createHashMapFromArray [["id", _record select REC_ID], ["position", _place], ["type", _type], ["colour", _colour], ["text", _text], ["direction", _direction]], true];
};
private _type = _form get "type";
_form set ["category", 0 max (call LODESTAR_fnc_markers findIf {(_x select 1) findIf {_x select 0 == _type} >= 0})];
_data set ["form", _form];
// Can't take a click or come to the front while the window is open.
_map ctrlEnable false;

_data set ["closeForm", {
    params ["_display"];
    private _data = _display getVariable "LODESTAR_data";
    private _map = _data get "map";
    _data deleteAt "form";
    [_display, "form"] call LODESTAR_fnc_clear;
    _map setVariable ["LODESTAR_mark", []];
    _map setVariable ["LODESTAR_drew", diag_tickTime];
    _map ctrlEnable true;
}];
_data set ["drawForm", {
    params ["_display"];
    private _data = _display getVariable "LODESTAR_data";
    private _map = _data get "map";
    private _form = _data get "form";
    if (!isNull (_form getOrDefault ["edit", controlNull])) then {
        _form set ["text", ctrlText (_form get "edit")];
        _form set ["scroll", (ctrlScrollValues (_form get "grid")) select 0];
    };
    [_display, "form"] call LODESTAR_fnc_clear;
    (_display getVariable "LODESTAR_grid") params ["_x0", "_y0", "_uw", "_uh"];
    (ctrlPosition _map) params ["_mx", "_my", "_mw", "_mh"];
    private _w = 40;
    private _h = 38;
    // Over the half of the map where the marker is not.
    private _spot = _map ctrlMapWorldToScreen (_form get "position");
    private _x = (_mx - _x0) / _uw + ([1, _mw / _uw - _w - 1] select (_spot select 0 < _mx + _mw / 2));
    private _y = (_my - _y0) / _uh + 1;
    _map setVariable ["LODESTAR_style", [_form get "colour", "line", _form get "type", _form get "direction"]];
    _map setVariable ["LODESTAR_mark", _form get "position"];
    [_display, "form", [_x, _y, _w, _h], [SCREEN,0.97], [HOLO,1], [0,0,0,0]] call LODESTAR_fnc_panel;
    private _old = _form get "id" >= 0;
    private _set = {
        params ["_choice", "_display"];
        private _data = _display getVariable "LODESTAR_data";
        (_data get "form") set _choice;
        [_display] call (_data get "drawForm");
    };
    [_display, "form", [_x + 1.5, _y + 0.6, _w - 3, 3.6], format ["%1, grid %2", ["New marker", "Change marker"] select _old, mapGridPosition (_form get "position")], 2.6, [GOLD,1], "LEFT", true] call LODESTAR_fnc_text;

    // Marker sets, with a button to either side.
    private _all = call LODESTAR_fnc_markers;
    private _category = _form get "category";
    [_display, "form", [_x + 1.5, _y + 4.6, 4.4, 4], "<", _set, ["category", (_category - 1 + count _all) % count _all]] call LODESTAR_fnc_button;
    [_display, "form", [_x + _w - 5.9, _y + 4.6, 4.4, 4], ">", _set, ["category", (_category + 1) % count _all]] call LODESTAR_fnc_button;
    [_display, "form", [_x + 6, _y + 4.6, _w - 12, 4], _all select _category select 0, 2.5, [ICE,1], "CENTER", true] call LODESTAR_fnc_text;
    private _scroll = [_display, "form", "LODESTAR_Scroll", [_x + 1.5, _y + 9.2, _w - 2.5, 10]] call LODESTAR_fnc_create;
    _form set ["grid", _scroll];
    private _pick = {
        params ["_control"];
        [{
            params ["_choice", "_display"];
            if (isNull _display || {!("form" in (_display getVariable "LODESTAR_data"))}) exitWith {};
            private _data = _display getVariable "LODESTAR_data";
            (_data get "form") set _choice;
            [_display] call (_data get "drawForm");
        }, [_control getVariable "LODESTAR_pick", ctrlParent _control]] call CBA_fnc_execNextFrame;
    };
    private _cw = (_w - 5) / 8;
    {
        _x params ["_class", "_label", "_icon"];
        private _rect = [(_forEachIndex % 8) * _cw, floor (_forEachIndex / 8) * 4.8, _cw - 0.4, 4.4];
        private _on = _class == _form get "type";
        private _back = [_display, "", "LODESTAR_Fill", _rect, _scroll] call LODESTAR_fnc_create;
        _back ctrlSetBackgroundColor ([[RAISED_OVER,1], [ROW,1]] select _on);
        private _picture = [_display, "", "LODESTAR_PictureKeep", [_rect select 0, (_rect select 1) + 0.5, _rect select 2, 3.4], _scroll] call LODESTAR_fnc_create;
        _picture ctrlSetText _icon;
        _picture ctrlSetTextColor ([[ICE,1], [ROW_TEXT,1]] select _on);
        private _button = [_display, "", "LODESTAR_Button", _rect, _scroll] call LODESTAR_fnc_create;
        _button ctrlSetTooltip _label;
        _button setVariable ["LODESTAR_pick", ["type", _class]];
        _button ctrlAddEventHandler ["ButtonClick", _pick];
    } forEach (_all select _category select 1);
    _scroll ctrlSetScrollValues [_form get "scroll", -1];
    [_display, "form", [_x + 1.5, _y + 20, _w - 3], _form get "colour", _pick] call LODESTAR_fnc_inks;

    [_display, "form", [_x + 1.5, _y + 26.4, 6, 4], "Text", 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
    [_display, "form", [_x + 7.5, _y + 26.4, _w - 9, 4], [FIELD,1]] call LODESTAR_fnc_panel;
    private _edit = [_display, "form", "LODESTAR_Edit", [_x + 8, _y + 26.6, _w - 10, 3.6]] call LODESTAR_fnc_create;
    _edit ctrlSetFontHeight (2.5 * _uh);
    _edit ctrlSetText (_form get "text");
    _form set ["edit", _edit];
    ctrlSetFocus _edit;

    private _bw = (_w - 5.4) / 4;
    private _left = _x + 1.5;
    {
        [_display, "form", [_left + _forEachIndex * (_bw + 0.8), _y + 32, _bw, 4.8], _x select 0, _x select 1, _x select 2, _x select 3, "", 2.3] call LODESTAR_fnc_button;
    } forEach [
        [["Place", "Save"] select _old, {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            private _form = _data get "form";
            private _marker = [_form get "type", _form get "position", _form get "colour", ctrlText (_form get "edit"), _form get "direction"];
            if (_form get "id" >= 0) then {
                ["MARKER_EDIT", [_form get "id"] + _marker] call LODESTAR_fnc_send;
            } else {
                ["markerType", _form get "type"] call LODESTAR_fnc_setPref;
                ["MARKER", _marker] call LODESTAR_fnc_send;
            };
            [_display] call (_data get "closeForm");
        }, [], "GOLD"],
        ["Turn", _set, ["direction", ((_form get "direction") + 45) % 360], "NORMAL"],
        ["Delete", {
            params ["", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            ["REMOVE", [_data get "form" get "id"]] call LODESTAR_fnc_send;
            [_display] call (_data get "closeForm");
        }, [], ["OFF", "NORMAL"] select _old],
        ["Cancel", {
            params ["", "_display"];
            [_display] call ((_display getVariable "LODESTAR_data") get "closeForm");
        }, [], "NORMAL"]
    ];
}];
[_display] call (_data get "drawForm");
