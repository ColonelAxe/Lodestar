#include "..\..\theme.hpp"
// Every frame: the parts that must move smoothly, compass and speed and height. The maps follow in fn_followFrame.
if !(missionNamespace getVariable ["LODESTAR_hudOn", false]) exitWith {};
private _display = uiNamespace getVariable ["LODESTAR_hud", displayNull];
if (isNull _display) exitWith {};
private _parts = _display getVariable "LODESTAR_parts";
([_display, "compass"] call LODESTAR_fnc_partGrid) params ["_x0", "_y0", "_uw", "_uh", "_w"];
private _look = getCameraViewDirection player;
private _heading = ((_look select 0) atan2 (_look select 1) + 360) % 360;

private _compass = _parts getOrDefault ["show_compass", false];
if (_compass) then {
    private _first = floor (_heading / 10) * 10 - 60;
    {
        _x params ["_tick", "_text"];
        private _degrees = _first + _forEachIndex * 10;
        private _off = (_degrees - _heading) / 64; // -1 to 1 across the arc
        private _visible = abs _off <= 0.95;
        _tick ctrlShow _visible;
        _text ctrlShow _visible;
        if (_visible) then {
            private _x = _w / 2 + _off * 31;
            private _y = 5 + 5.75 * _off * _off;
            _degrees = (_degrees + 720) % 360;
            private _major = _degrees % 30 == 0;
            _tick ctrlSetPosition [_x0 + (_x - 0.12) * _uw, _y0 + _y * _uh, 0.25 * _uw, ([1, 1.8] select _major) * _uh];
            _tick ctrlCommit 0;
            _text ctrlSetPosition [_x0 + (_x - 4) * _uw, _y0 + (_y + 1.9) * _uh];
            _text ctrlCommit 0;
            _text ctrlSetText (if (!_major) then {""} else {
                switch (_degrees) do {
                    case 0: {"N"};
                    case 90: {"E"};
                    case 180: {"S"};
                    case 270: {"W"};
                    default {str _degrees};
                }
            });
        };
    } forEach (_parts get "marks");
};

private _way = _parts get "way";
if (LODESTAR_nav isEqualTo [] || {!_compass}) then {_way ctrlShow false} else {
    private _off = -0.95 max ((((LODESTAR_nav select 4) - _heading + 540) % 360 - 180) / 64) min 0.95;
    _way ctrlSetPosition [_x0 + (_w / 2 + _off * 31 - 1.2) * _uw, _y0 + (3.2 + 5.75 * _off * _off) * _uh];
    _way ctrlCommit 0;
    _way ctrlShow true;
};
if (LODESTAR_flightOn && {_parts getOrDefault ["show_speed", false] || {_parts getOrDefault ["show_height", false]}}) then {[_display] call LODESTAR_fnc_flightFrame};

// Every shot shows at once.
if (_parts getOrDefault ["show_weapon", false]) then {
    private _state = (weaponState player) select [0, 5];
    if (_state isNotEqualTo (_display getVariable ["LODESTAR_weapon", 0])) then {
        _display setVariable ["LODESTAR_weapon", _state];
        call LODESTAR_fnc_hudWeapon;
    };
};
