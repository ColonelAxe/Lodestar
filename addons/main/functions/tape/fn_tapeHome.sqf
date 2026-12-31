#include "..\..\shared.hpp"
// The nearest command post where a unit can have a recorder read: [name, position], or [] when there is none.
params ["_unit"];
private _side = side group _unit;
private _best = [];
private _least = 1e9;
{
    if (_x select POST_NAME != "" && {_x select POST_SIDE in [sideUnknown, _side]}) then {
        private _name = _x select POST_NAME;
        {
            if (alive _x && {_unit distance _x < _least}) then {
                _least = _unit distance _x;
                _best = [_name, getPosATL _x];
            };
        } forEach (_x select POST_OBJECTS);
    };
} forEach (missionNamespace getVariable ["LODESTAR_posts", []]);
_best
