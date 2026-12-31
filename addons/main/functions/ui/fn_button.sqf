#include "..\..\theme.hpp"
// [display, layer, rect, text, code, arguments, style, icon]. The code receives [arguments, display].
// Styles: NORMAL, GOLD (main action), ACTIVE (chosen), OFF (can't be used now), PLAIN (no surface until you point at it).
// With an icon and no text the icon stands in the middle; say what it does with ctrlSetTooltip.
params ["_display", "_layer", "_rect", "_text", "_code", ["_arguments", []], ["_style", "NORMAL"], ["_icon", ""], ["_size", 2.7], ["_cut", 1.2]];
_rect params ["_x", "_y", "_w", "_h"];
([
    [[RAISED_OVER,1], [0.255,0.278,0.302,1], [ICE,1]],
    [[GOLD,1], [0.92,0.71,0.35,1], [DARK_TEXT,1]],
    [[ROW,1], [0.216,0.451,0.659,1], [ROW_TEXT,1]],
    [[FIELD,1], [FIELD,1], [ICE_DIM,0.45]],
    [[RAISED_OVER,0], [RAISED_OVER,1], [ICE,1]]
] select ((["NORMAL", "GOLD", "ACTIVE", "OFF", "PLAIN"] find _style) max 0)) params ["_fill", "_over", "_ink"];

private _parts = [_display, _layer, _rect, _fill, [OUTLINE,1], [SCREEN,1], _cut] call LODESTAR_fnc_panel;
private _icons = [3.2, 2.5] select (_w < 13);
if (_icon != "") then {
    private _picture = [_display, _layer, "LODESTAR_PictureKeep", [[_x + 0.8, _x + _w / 2 - _icons / 2] select (_text == ""), _y + _h / 2 - _icons / 2, _icons, _icons]] call LODESTAR_fnc_create;
    _picture ctrlSetText _icon;
    _picture ctrlSetTextColor _ink;
};
private _button = [_display, _layer, "LODESTAR_Button", _rect] call LODESTAR_fnc_create;
_button ctrlSetText ((["", "     "] select (_icon != "" && {_text != ""})) + _text);
_button ctrlSetTextColor _ink;
_button ctrlSetFontHeight (_size * ((_display getVariable "LODESTAR_grid") select 3));
_button ctrlEnable (_style != "OFF");
// The whole surface lights up under the mouse, corners included.
_button setVariable ["LODESTAR_look", [_parts, _fill, _over]];
{
    _button ctrlAddEventHandler [_x, format ["[_this select 0, %1] call LODESTAR_fnc_buttonOver", _forEachIndex + 1]];
} forEach ["MouseExit", "MouseEnter"];
_button setVariable ["LODESTAR_do", [_code, _arguments]];
_button ctrlAddEventHandler ["ButtonClick", {
    params ["_control"];
    // Wait a frame: the code may delete this very button.
    [{
        params ["_do", "_display"];
        if (!isNull _display) then {[_do select 1, _display] call (_do select 0)};
    }, [_control getVariable "LODESTAR_do", ctrlParent _control]] call CBA_fnc_execNextFrame;
}];
_button
