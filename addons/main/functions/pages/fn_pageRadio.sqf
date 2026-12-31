#include "..\..\theme.hpp"
// Every radio you carry with its channels, the one in use lit up.
params ["_display"];
_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _radios = (call LODESTAR_fnc_radios) select [0, 4];
    if (_radios isEqualTo (_data getOrDefault ["shown", 0])) exitWith {};
    _data set ["shown", _radios];
    [_display, "page"] call LODESTAR_fnc_clear;
    (_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
    if (_radios isEqualTo []) exitWith {
        private _why = switch (true) do {
            case (!isNil "TFAR_fnc_radiosList" && {!isMultiplayer}): {"TFAR switches itself off in singleplayer. Start the mission in multiplayer to see your channels."};
            case (!isNil "TFAR_fnc_radiosList" || {!isNil "acre_api_fnc_getCurrentRadioList"}): {"You carry no radio."};
            default {"Your radios show here when TFAR or ACRE is loaded."};
        };
        [_display, "page", [2, 10, _w - 4, 4], _why, 2.7, [ICE_DIM,1]] call LODESTAR_fnc_text;
    };
    private _cw = (_w - 4 - 2 * (count _radios - 1)) / count _radios;
    _cw = _cw min (_w * 0.42);
    private _step = 4.8 min ((_h - 24) / 9);
    {
        _x params ["_name", "_now", "_channels"];
        private _x0 = 2 + _forEachIndex * (_cw + 2);
        [_display, "page", [_x0, 9, _cw, _h - 11], [RAISED,1]] call LODESTAR_fnc_panel;
        [_display, "page", [_x0 + 1.5, 10, _cw - 3, 4], _name, [2.9, 2.3] select (_cw < 28), [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        [_display, "page", [_x0 + 1.5, 14, _cw - 3, 4], ["", _now] call LODESTAR_fnc_radioLine, [2.7, 2.2] select (_cw < 28), [GOLD,1]] call LODESTAR_fnc_text;
        {
            _x params ["_number", "_net", "_state"];
            private _y0 = 19.5 + _forEachIndex * _step;
            private _on = _state == "ACTIVE";
            private _plate = [_display, "page", "LODESTAR_Fill", [_x0 + 1.5, _y0, _cw - 3, _step - 0.5]] call LODESTAR_fnc_create;
            _plate ctrlSetBackgroundColor ([[SCREEN,0.7], [ROW,1]] select _on);
            private _ink = [[ICE,1], [ROW_TEXT,1]] select _on;
            [_display, "page", [_x0 + 2.2, _y0, _cw * 0.4, _step - 0.5], format [["CH %1", "CH %1, second"] select (_state == "EXTRA"), _number], 2.3, _ink, "LEFT", true] call LODESTAR_fnc_text;
            [_display, "page", [_x0 + _cw * 0.3, _y0, _cw * 0.7 - 2.2, _step - 0.5], _net, 2.3, _ink, "RIGHT"] call LODESTAR_fnc_text;
        } forEach _channels;
    } forEach _radios;
}];
