#include "..\..\theme.hpp"
// Weapon and grenades in the thin line style. Called by fn_hudCreate, which gives _display, _parts and _w.
private _x = _w - 46;
private _y = 7 + ([0, 5] select (["gameInfo"] call LODESTAR_fnc_pref));
private _name = [_display, "weapon", [_x, _y, 35, 3], "", 2.2, [PALE,1], "RIGHT", true] call LODESTAR_fnc_text;
private _picture = [_display, "weapon", "LODESTAR_PictureKeep", [_x, _y + 2.6, 18, 8]] call LODESTAR_fnc_create;
private _count = [_display, "weapon", [_x + 20, _y + 2.6, 15, 6], "", 5.6, [PALE,1], "RIGHT", true] call LODESTAR_fnc_text;
private _spare = [_display, "weapon", [_x + 17, _y + 8, 18, 2.8], "", 2.1, [PALE,1], "RIGHT"] call LODESTAR_fnc_text;
private _marks = [];
for "_i" from 1 to 60 do {
    private _mark = [_display, "weapon", "LODESTAR_Picture", [_x, _y + 11, 1.3, 1.9]] call LODESTAR_fnc_create;
    _mark ctrlSetText UI(round);
    _marks pushBack _mark;
};
private _mode = [_display, "weapon", [_x, _y + 17.6, 35, 2.8], "", 2.1, [PALE,1], "RIGHT"] call LODESTAR_fnc_text;
_parts set ["weaponTop", _y];
_parts set ["weaponPicture", _picture];

private _icon = [_display, "grenades", "LODESTAR_PictureKeep", [17, 10, 6, 6.6]] call LODESTAR_fnc_create;
_icon ctrlSetText UI(grenade);
_icon ctrlSetTextColor [PALE,1];
private _throw = [_display, "grenades", [23, 10, 8, 5], "", 4.4, [PALE,1], "LEFT", true] call LODESTAR_fnc_text;
_parts set ["throwName", [_display, "grenades", [23, 14.2, 20, 2.8], "", 2.1, [PALE,1]] call LODESTAR_fnc_text];
_parts set ["weapon", [_name, _count, _spare, _mode, _throw, _marks]];
