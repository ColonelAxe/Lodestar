#include "..\..\theme.hpp"
// [display, layer, rect, text, size, colour, align, bold]. Align: LEFT, RIGHT, CENTER or MULTI for several lines.
params ["_display", "_layer", "_rect", "_text", ["_size", 2.7], ["_colour", [ICE,1]], ["_align", "LEFT"], ["_bold", false]];
private _class = (["LODESTAR_Text", "LODESTAR_HudText"] select (_display in [uiNamespace getVariable ["LODESTAR_hud", displayNull], uiNamespace getVariable ["LODESTAR_cockpit", displayNull]])) + (["", "Right", "Center", "Multi"] select ((["LEFT", "RIGHT", "CENTER", "MULTI"] find _align) max 0));
private _control = [_display, _layer, _class, _rect] call LODESTAR_fnc_create;
_control ctrlSetFont ([FONT_TEXT, FONT_TITLE] select _bold);
_control ctrlSetFontHeight (_size * (([_display, _layer] call LODESTAR_fnc_partGrid) select 3));
_control ctrlSetTextColor _colour;
_control ctrlSetText _text;
_control
