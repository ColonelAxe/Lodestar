#include "..\..\theme.hpp"
params ["_display", "_data"];
_data set ["draw", {
    params ["_display"];
    [_display, "page"] call LODESTAR_fnc_clear;
    (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
    private _data = _display getVariable "LODESTAR_data";
    private _tab = _data getOrDefault ["tab", "SHOW"];
    {
        _x params ["_key", "_label"];
        [_display, "page", [2 + _forEachIndex * 27, 8.4, 26, 4.6], _label, {
            params ["_key", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            _data set ["tab", _key];
            [_display] call (_data get "draw");
        }, _key, ["NORMAL", "ACTIVE"] select (_tab == _key)] call LODESTAR_fnc_button;
    } forEach [["SHOW", "Visor"], ["MORE", "Map and flight"], ["YOU", "Callsign and keys"]];
    if (_tab == "YOU") exitWith {[_display, _data] call (_data get "drawYou")};
    private _cw = (_w - 6) / 2;
    private _step = 9.2 min ((_h - 16) / 6);
    private _small = _step < 8.5;
    {
        _x params ["_pref", "_label", "_help"];
        private _value = [_pref] call LODESTAR_fnc_pref;
        private _x0 = 2 + (_forEachIndex % 2) * (_cw + 2);
        private _y0 = 14.4 + floor (_forEachIndex / 2) * _step;
        [_display, "page", [_x0, _y0, _cw, _step - 1]] call LODESTAR_fnc_panel;
        [_display, "page", [_x0 + 1.5, _y0 + ([0.8, 0.2] select _small), _cw - 18, 3.6], _label, 2.9, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        [_display, "page", [_x0 + 1.5, _y0 + ([4, 3.1] select _small), _cw - 15.5, 3], _help, 2.2, [ICE_DIM,1]] call LODESTAR_fnc_text;
        private _shown = switch (true) do {
            case (_value isEqualType true): {["Off", "On"] select _value};
            case (_value isEqualType ""): {["Automatic", "In use", "Not used"] select (["auto", "on", "off"] find _value)};
            default {format ["%1 m", _value]};
        };
        // On and off is a switch; anything else is a button that shows the choice.
        private _switch = _value isEqualType true;
        private _place = [_x0 + _cw - 14, _y0 + (_step - 1 - 4.6) / 2, 12, 4.6];
        if (_switch) then {_place = [_x0 + _cw - 9.6, _y0 + (_step - 1 - 4) / 2, 7.6, 4]};
        private _button = [_display, "page", _place, ["", _shown] select !_switch, {
            params ["_pref", "_display"];
            private _value = [_pref] call LODESTAR_fnc_pref;
            private _next = if (_value isEqualType true) then {!_value} else {
                private _all = [[100, 250, 500, 1000], ["auto", "on", "off"]] select (_value isEqualType "");
                _all select (((_all find _value) + 1) % count _all)
            };
            [_pref, _next] call LODESTAR_fnc_setPref;
            [_display] call ((_display getVariable "LODESTAR_data") get "draw");
        }, _pref, ["NORMAL", "ACTIVE"] select (_value isEqualTo true), "", 2.7, [1.2, 2] select _switch] call LODESTAR_fnc_button;
        _button ctrlSetTooltip format ["%1: %2", _label, toLowerANSI _shown];
        if (_switch) then {
            private _knob = [_display, "page", "LODESTAR_PictureKeep", [(_place select 0) + ([0.5, 4.1] select _value), (_place select 1) + 0.5, 3, 3]] call LODESTAR_fnc_create;
            _knob ctrlSetText UI(badge);
            _knob ctrlSetTextColor ([[ICE_DIM,1], [ICE,1]] select _value);
        };
    } forEach ([[
        ["hud", "Lodestar HUD", "Off hides all of it, notices too"],
        ["visr", "OPTRE's VISR", ["Not seen now", "Seen: ours leaves out the same parts"] select LODESTAR_visrOn],
        ["lines", "Thin line style", "Off: the style with panels"],
        [["visor", "visorLine"] select (["lines"] call LODESTAR_fnc_pref), "Visor edge", "Gold line around your view"],
        ["names", "Names and markers", "Floating names and objectives"],
        ["range", "Small map range", "How much of the map it shows"],
        ["gameInfo", "Arma's weapon panel", "Keep it when ours is shown"]
    ], [
        ["sound", "Sounds", "Messages, orders, contacts"],
        ["armaMap", "Arma map look", "For Holocom and Flight"],
        ["shapes", "Vehicle shapes", "Off: NATO symbols on the map"],
        ["holos", "Vehicle holograms", "Small models on 3D tables"],
        ["flight", "Flight display", "Speed and height, far left"],
        ["cockpit", "Cockpit screen", "Small moving map in vehicles"]
    ]] select (_tab == "MORE"));
    if (_tab == "MORE") then {
        [_display, "page", [2, 14.4 + 3 * _step, _cw, _step - 1], "Restart Lodestar", {["MANUAL"] call LODESTAR_fnc_reboot}, [], "NORMAL"] call LODESTAR_fnc_button;
    };
    if (_tab == "SHOW") then {
        // The free place after the last switch. Here the player shows, hides and moves the parts.
        [_display, "page", [4 + _cw, 14.4 + 3 * _step, _cw, _step - 1], "Show, hide and move HUD parts", {
            params ["", "_display"];
            _display closeDisplay 2;
            [{["LAYOUT"] call LODESTAR_fnc_openDevice}, [], 0.1] call CBA_fnc_waitAndExecute;
        }, [], "GOLD"] call LODESTAR_fnc_button;
    };
}];
_data set ["drawYou", {
    params ["_display", "_data"];
    (_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w"];
    private _leader = [player] call LODESTAR_fnc_isLeader;
    private _y = 15.5;
    {
        _x params ["_key", "_label", "_help", "_value", "_code", "_usable", "_button"];
        [_display, "page", [2, _y, _w - 4, 4], _label, 2.9, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        [_display, "page", [2, _y + 9.4, _w - 4, 3], _help, 2.3, [ICE_DIM,1]] call LODESTAR_fnc_text;
        [_display, "page", [2, _y + 4, _w - 20, 5], [FIELD,1]] call LODESTAR_fnc_panel;
        private _edit = [_display, "page", "LODESTAR_Edit", [2.6, _y + 4.3, _w - 21.2, 4.4]] call LODESTAR_fnc_create;
        _edit ctrlSetFontHeight (2.8 * _uh);
        _edit ctrlSetText _value;
        _edit ctrlEnable _usable;
        _data set [_key, _edit];
        [_display, "page", [_w - 16, _y + 4, 14, 5], _button, _code, _key, ["OFF", "GOLD"] select _usable] call LODESTAR_fnc_button;
        _y = _y + 14;
    } forEach [
        ["ownEdit", "Your callsign", "Shown to everyone in chat, on the map, the squad list and helmet cameras. Kept for every mission. Empty: your name.", ["callsign"] call LODESTAR_fnc_pref, {
            params ["_key", "_display"];
            private _edit = (_display getVariable "LODESTAR_data") get _key;
            private _name = [ctrlText _edit] call LODESTAR_fnc_cleanName;
            _edit ctrlSetText _name;
            ["callsign", _name] call LODESTAR_fnc_setPref;
            LODESTAR_nextCallsign = 0; // the next tick sends it
            hint (if (_name == "") then {"You are shown with your own name again."} else {format ["Your callsign is now %1.", _name]});
        }, true, "Save"],
        ["groupEdit", "Group callsign", ["Only the group leader can change this.", "Changes the group's name for everyone, also outside Lodestar. For this mission."] select _leader, groupId group player, {
            params ["_key", "_display"];
            private _edit = (_display getVariable "LODESTAR_data") get _key;
            ["GROUP_NAME", [ctrlText _edit]] call LODESTAR_fnc_send;
        }, _leader, "Save group"]
    ];
    private _keys = format ["Open: %1.  Walking display: %2.  Accept order: %3.  Tracker range: %4.  Chat: %5.  Cockpit screen: %6, zoom %7 and %8, next point %9.  Quick map to draw on: %10.  HUD layout: %11.",
        ["LODESTAR_open"] call LODESTAR_fnc_keyText, ["LODESTAR_hud"] call LODESTAR_fnc_keyText,
        ["LODESTAR_accept"] call LODESTAR_fnc_keyText, ["LODESTAR_range"] call LODESTAR_fnc_keyText, ["LODESTAR_chat"] call LODESTAR_fnc_keyText,
        ["LODESTAR_cockpitKey"] call LODESTAR_fnc_keyText, ["LODESTAR_zoomIn"] call LODESTAR_fnc_keyText, ["LODESTAR_zoomOut"] call LODESTAR_fnc_keyText, ["LODESTAR_nextPoint"] call LODESTAR_fnc_keyText, ["LODESTAR_editMap"] call LODESTAR_fnc_keyText, ["LODESTAR_layout"] call LODESTAR_fnc_keyText];
    [_display, "page", [2, _y, _w - 4, 14], _keys + " Change them under Options, Controls, Configure Addons.", 2.6, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
}];
[_display] call (_data get "draw");
