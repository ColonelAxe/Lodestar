#include "..\..\shared.hpp"
// Server only. Someone fell: it counts in the campaigns that run. [unit]
params ["_unit"];
if !(_unit isKindOf "CAManBase") exitWith {};
private _theirs = side group _unit;
private _changed = false;
{
    if (_x select WAR_ON) then {
        private _side = [_x select WAR_SIDE] call LODESTAR_fnc_sideOf;
        private _own = _theirs == _side;
        if (_own || {_theirs in [west, east, independent] && {_side getFriend _theirs < 0.6}}) then {
            private _entry = [_x] call LODESTAR_fnc_warStart;
            if (_entry isEqualTo []) then {continue};
            private _what = [OP_KILLS, OP_LOSSES] select _own;
            _entry set [_what, (_entry select _what) + 1];
            // Players are remembered by name.
            if (_own && {isPlayer _unit}) then {
                private _fallen = _x select WAR_FALLEN;
                _fallen pushBack [[_unit] call LODESTAR_fnc_callsign, _entry select 0, mapGridPosition _unit];
                if (count _fallen > MAX_FALLEN) then {_fallen deleteAt 0};
            };
            _changed = true;
        };
    };
} forEach LODESTAR_wars;
// Many can fall at once, so this goes out with the next round instead of every time.
if (_changed) then {LODESTAR_warPending = true};
