#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Fuel, damage and ammo of every vehicle of your side. Data: chosen (number in the list as text).
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
private _left = _w * 0.5;
_data set ["list", [_display, "page", [2, 8, _left, _h - 10], {
    params ["_key", "_display"];
    private _data = _display getVariable "LODESTAR_data";
    _data set ["vehicle", (_data get "fleet") param [parseNumber _key, objNull]];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];
_data set ["rect", [_left + 4, 8, _w - _left - 6, _h - 10]];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _fleet = call LODESTAR_fnc_fleet;
    _data set ["fleet", _fleet];
    private _vehicle = _data getOrDefault ["vehicle", objNull];
    if !(_vehicle in _fleet) then {_vehicle = _fleet param [0, objNull]};
    _data set ["vehicle", _vehicle];
    private _states = _fleet apply {[_x] call LODESTAR_fnc_vehicleState};
    private _index = _fleet find _vehicle;
    [_data get "list", _states apply {[_x select 0, _x select 5, str (_states find _x), _x select 6]}, str _index] call LODESTAR_fnc_fillList;

    private _state = _states param [_index, []];
    if (_state isEqualTo (_data getOrDefault ["shown", 0])) exitWith {};
    _data set ["shown", _state];
    [_display, "side"] call LODESTAR_fnc_clear;
    (_data get "rect") params ["_left", "_top", "_width", "_height"];
    [_display, "side", _data get "rect", [RAISED,1]] call LODESTAR_fnc_panel;
    if (_state isEqualTo []) exitWith {
        [_display, "side", [_left + 2, _top + 2, _width - 4, 10], "The vehicles of your side appear here.", 2.8, [ICE_DIM,1], "MULTI"] call LODESTAR_fnc_text;
    };
    _state params ["_name", "_fuel", "_hull", "_ammo", "_crew", "_word", "_colour", "_broken", "_weapons"];
    [_display, "side", [_left + 1.5, _top + 1, _width - 3, 4.4], _name, 3, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
    [_display, "side", [_left + 1.5, _top + 5.2, _width - 3, 3.6], format ["%1, %2 inside, grid %3", _word, _crew, mapGridPosition _vehicle], 2.6, _colour] call LODESTAR_fnc_text;
    // Three bars.
    {
        _x params ["_label", "_value"];
        private _y = _top + 9.6 + _forEachIndex * 4.6;
        [_display, "side", [_left + 1.5, _y, 8, 3.6], _label, 2.6, [ICE,1]] call LODESTAR_fnc_text;
        private _room = _width - 20;
        [_display, "side", [_left + 9.5, _y + 1, _room, 1.6], [SCREEN,1], [OUTLINE,1], [SCREEN,1], 0.8] call LODESTAR_fnc_panel;
        if (_value > 0) then {
            [_display, "side", [_left + 9.5, _y + 1, 1.6 max (_room * (_value min 1)), 1.6], switch (true) do {
                case (_value < 0.25): {[HOSTILE,1]};
                case (_value < 0.5): {[GOLD,1]};
                default {[HOLO,1]};
            }, [OUTLINE,1], [SCREEN,1], 0.8] call LODESTAR_fnc_panel;
        };
        [_display, "side", [_left + _width - 10, _y, 8.5, 3.6], if (_value < 0) then {"None"} else {format ["%1%2", round (_value * 100), "%"]}, 2.6, [ICE,1], "RIGHT", true] call LODESTAR_fnc_text;
    } forEach [["Fuel", _fuel], ["Hull", _hull], ["Ammo", _ammo]];
    private _rows = [];
    if (_broken isNotEqualTo []) then {_rows pushBack [format ["Broken: %1", _broken joinString ", "], "", [HOSTILE,1]]};
    {_rows pushBack [_x select 0, format ["%1 of %2", _x select 1, _x select 2], [ICE_DIM,1]]} forEach _weapons;
    private _y = _top + 24;
    {
        _x params ["_label", "_count", "_ink"];
        private _wide = [0, 16] select (_count != "");
        [_display, "side", [_left + 1.5, _y + _forEachIndex * 3.3, _width - 3 - _wide, 3.2], _label, 2.4, _ink] call LODESTAR_fnc_text;
        if (_count != "") then {[_display, "side", [_left + _width - 17.5, _y + _forEachIndex * 3.3, 16, 3.2], _count, 2.4, [ICE,1], "RIGHT"] call LODESTAR_fnc_text};
    } forEach (_rows select [0, floor ((_height - 24 - 8) / 3.3)]);
    [_display, "side", [_left + 2, _top + _height - 7, _width - 4, 5], "Show on map", {
        params ["_vehicle", "_display"];
        private _position = (getPosVisual _vehicle) select [0, 2];
        [_display, "HOLOCOM", createHashMapFromArray [["view", [_position, 800]], ["spot", _position]]] call LODESTAR_fnc_showPage;
    }, _vehicle, "GOLD"] call LODESTAR_fnc_button;
}];
