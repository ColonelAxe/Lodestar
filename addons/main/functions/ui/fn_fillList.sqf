#include "..\..\theme.hpp"
// Shows [left text, right text, data, colour] rows in a list. Existing plates are changed in place,
// so nothing flickers and the scroll position stays.
#define ROW_HEIGHT 5
#define ROW_STEP 5
params ["_list", "_rows", ["_chosen", ""]];
private _state = [_rows, _chosen];
if (isNull _list || {_state isEqualTo (_list getVariable "LODESTAR_rows")}) exitWith {};
_list setVariable ["LODESTAR_rows", _state];

private _display = ctrlParent _list;
private _plates = _list getVariable "LODESTAR_plates";
private _width = (_list getVariable "LODESTAR_width") - 1.6; // room for the scroll bar
private _height = (_list getVariable "LODESTAR_size") * ((_display getVariable "LODESTAR_grid") select 3);

private _regrow = count _plates != count _rows;
while {count _plates > count _rows} do {
    {{ctrlDelete _x} forEach _x} forEach (_plates deleteAt (count _plates - 1));
};
while {count _plates < count _rows} do {
    private _top = count _plates * ROW_STEP;
    private _add = {
        params ["_class", "_rect", ["_text", ""]];
        private _control = [_display, "", _class, _rect, _list] call LODESTAR_fnc_create;
        if (_text != "") then {_control ctrlSetText _text};
        _control
    };
    private _fill = [["LODESTAR_Fill", [0, _top, _width, ROW_HEIGHT]] call _add];
    private _edges = [["LODESTAR_Fill", [0.8, _top + ROW_HEIGHT - 0.12, _width - 0.8, 0.12]] call _add];
    private _words = [
        ["LODESTAR_Text", [0.8, _top, _width - 1.6, ROW_HEIGHT]] call _add,
        ["LODESTAR_TextRight", [_width * 0.55, _top, _width * 0.45 - 0.8, ROW_HEIGHT]] call _add
    ];
    _words select 0 ctrlSetFont FONT_TITLE;
    _words select 0 ctrlSetFontHeight _height;
    _words select 1 ctrlSetFontHeight (_height * 0.88);
    private _button = ["LODESTAR_Button", [0, _top, _width, ROW_HEIGHT]] call _add;
    _button setVariable ["LODESTAR_list", _list];
    _button ctrlAddEventHandler ["ButtonClick", {
        params ["_button"];
        [{
            params ["_list", "_data", "_display"];
            if (!isNull _list) then {[_data, _display] call (_list getVariable "LODESTAR_do")};
        }, [_button getVariable "LODESTAR_list", _button getVariable "LODESTAR_data", ctrlParent _button]] call CBA_fnc_execNextFrame;
    }];
    _plates pushBack [_fill, _edges, _words, [_button]];
};

{
    _x params ["_left", "_right", "_data", ["_colour", [ICE,1]]];
    (_plates select _forEachIndex) params ["_fill", "_edges", "_words", "_button"];
    private _on = _data == _chosen;
    private _line = [[OUTLINE,1], [ROW,1]] select _on;
    _fill select 0 ctrlSetBackgroundColor ([[RAISED,1], [ROW,1]] select _on);
    {_x ctrlSetBackgroundColor _line} forEach _edges;
    _words params ["_leftText", "_rightText"];
    _leftText ctrlSetText _left;
    _leftText ctrlSetTextColor ([_colour, [ROW_TEXT,1]] select _on);
    _rightText ctrlSetText _right;
    _rightText ctrlSetTextColor ([[ICE_DIM,1], [ROW_TEXT,1]] select _on);
    _button select 0 setVariable ["LODESTAR_data", _data];
} forEach _rows;
// The list as a whole has round corners.
if (_regrow) then {
    {ctrlDelete _x} forEach (_list getVariable "LODESTAR_ends");
    _list setVariable ["LODESTAR_ends", if (_rows isEqualTo []) then {[]} else {
        [_display, "", [0, 0, _width, count _rows * ROW_STEP], 1.2, _list getVariable "LODESTAR_behind", _list] call LODESTAR_fnc_corners
    }];
};
