#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// The motion sensors of your side on a map: [map, symbol size, text shadow]
params ["_map", "_size", "_shadow"];
private _range = missionNamespace getVariable ["LODESTAR_sensorRange", 50];
{
    _x params ["_object", "_name", "", "_alert", "_what", "_record"];
    private _place = getPosVisual _object;
    private _colour = [[HOLO,1], [HOSTILE,1]] select _alert;
    _map drawEllipse [_place, _range, _range, 0, _colour, ""];
    if (_alert) then {
        private _age = CBA_missionTime - (_record param [6, 0]);
        private _pulse = _size * (1.1 + (_age % 1));
        _map drawIcon [UI(ping), [HOSTILE,1.2 - (_age % 1)], _place, _pulse, _pulse, 0];
    };
    _map drawIcon [UI(icon_sensors), _colour, _place, _size * 0.75, _size * 0.75, 0, ["", format ["%1: %2", _name, _what]] select _alert, _shadow, 0.048, FONT_TEXT, "right"];
} forEach call LODESTAR_fnc_sensors;
